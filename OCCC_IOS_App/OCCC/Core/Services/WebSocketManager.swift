import Foundation
import Combine

// MARK: - WebSocket Manager
/// Manages WebSocket connections for real-time updates (alerts, parking, events)
@MainActor
class WebSocketManager: ObservableObject {
    static let shared = WebSocketManager()

    // MARK: - Published Properties
    @Published private(set) var isConnected: Bool = false
    @Published private(set) var connectionState: ConnectionState = .disconnected
    @Published private(set) var lastAlert: RealtimeAlert?
    @Published private(set) var parkingStatus: ParkingRealtimeStatus?

    // MARK: - Connection State
    enum ConnectionState: Equatable {
        case disconnected
        case connecting
        case connected
        case reconnecting(attempt: Int)
        case failed(reason: String)
    }

    // MARK: - Private Properties
    private var alertsWebSocket: URLSessionWebSocketTask?
    private var parkingWebSocket: URLSessionWebSocketTask?
    private let session: URLSession
    private var reconnectTimer: Timer?
    private var pingTimer: Timer?
    private var reconnectAttempts = 0
    private let maxReconnectAttempts = 5
    private let reconnectDelay: TimeInterval = 3.0

    private var cancellables = Set<AnyCancellable>()

    // MARK: - URLs
    private let alertsURL = AppEnvironment.webSocketBaseURL.appendingPathComponent("alerts")
    private let parkingURL = AppEnvironment.webSocketBaseURL.appendingPathComponent("parking")

    // MARK: - Initialization
    private init() {
        let config = URLSessionConfiguration.default
        config.waitsForConnectivity = true
        session = URLSession(configuration: config)

        setupNetworkMonitoring()
    }

    // MARK: - Network Monitoring
    private func setupNetworkMonitoring() {
        NotificationCenter.default.publisher(for: .networkStatusChanged)
            .sink { [weak self] notification in
                guard let isConnected = notification.userInfo?["isConnected"] as? Bool else { return }
                if isConnected {
                    Task { @MainActor in
                        self?.reconnectIfNeeded()
                    }
                } else {
                    Task { @MainActor in
                        self?.handleDisconnection()
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Connection Management

    /// Connect to all WebSocket channels
    func connect() {
        guard connectionState == .disconnected || connectionState == .failed(reason: "") else { return }

        connectionState = .connecting
        connectToAlerts()
        connectToParking()
        startPingTimer()
    }

    /// Disconnect from all WebSocket channels
    func disconnect() {
        stopPingTimer()
        stopReconnectTimer()

        alertsWebSocket?.cancel(with: .goingAway, reason: nil)
        parkingWebSocket?.cancel(with: .goingAway, reason: nil)

        alertsWebSocket = nil
        parkingWebSocket = nil

        connectionState = .disconnected
        isConnected = false
    }

    // MARK: - Alerts WebSocket

    private func connectToAlerts() {
        var request = URLRequest(url: alertsURL)
        request.timeoutInterval = 30

        // Add auth token if available
        if let token = AuthTokenManager.shared.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        alertsWebSocket = session.webSocketTask(with: request)
        alertsWebSocket?.resume()

        receiveAlertMessages()
    }

    private func receiveAlertMessages() {
        alertsWebSocket?.receive { [weak self] result in
            Task { @MainActor in
                switch result {
                case .success(let message):
                    self?.handleAlertMessage(message)
                    self?.receiveAlertMessages() // Continue receiving
                case .failure(let error):
                    print("WebSocketManager: Alerts receive error - \(error.localizedDescription)")
                    self?.handleDisconnection()
                }
            }
        }
    }

    private func handleAlertMessage(_ message: URLSessionWebSocketTask.Message) {
        switch message {
        case .string(let text):
            if let data = text.data(using: .utf8),
               let alert = try? JSONDecoder().decode(RealtimeAlert.self, from: data) {
                lastAlert = alert
                NotificationCenter.default.post(
                    name: .realtimeAlertReceived,
                    object: nil,
                    userInfo: ["alert": alert]
                )
            }
        case .data(let data):
            if let alert = try? JSONDecoder().decode(RealtimeAlert.self, from: data) {
                lastAlert = alert
                NotificationCenter.default.post(
                    name: .realtimeAlertReceived,
                    object: nil,
                    userInfo: ["alert": alert]
                )
            }
        @unknown default:
            break
        }
    }

    // MARK: - Parking WebSocket

    private func connectToParking() {
        var request = URLRequest(url: parkingURL)
        request.timeoutInterval = 30

        if let token = AuthTokenManager.shared.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        parkingWebSocket = session.webSocketTask(with: request)
        parkingWebSocket?.resume()

        receiveParkingMessages()
        updateConnectionState()
    }

    private func receiveParkingMessages() {
        parkingWebSocket?.receive { [weak self] result in
            Task { @MainActor in
                switch result {
                case .success(let message):
                    self?.handleParkingMessage(message)
                    self?.receiveParkingMessages() // Continue receiving
                case .failure(let error):
                    print("WebSocketManager: Parking receive error - \(error.localizedDescription)")
                    self?.handleDisconnection()
                }
            }
        }
    }

    private func handleParkingMessage(_ message: URLSessionWebSocketTask.Message) {
        switch message {
        case .string(let text):
            if let data = text.data(using: .utf8),
               let status = try? JSONDecoder().decode(ParkingRealtimeStatus.self, from: data) {
                parkingStatus = status
                NotificationCenter.default.post(
                    name: .parkingStatusUpdated,
                    object: nil,
                    userInfo: ["status": status]
                )
            }
        case .data(let data):
            if let status = try? JSONDecoder().decode(ParkingRealtimeStatus.self, from: data) {
                parkingStatus = status
                NotificationCenter.default.post(
                    name: .parkingStatusUpdated,
                    object: nil,
                    userInfo: ["status": status]
                )
            }
        @unknown default:
            break
        }
    }

    // MARK: - Connection State Management

    private func updateConnectionState() {
        let alertsConnected = alertsWebSocket?.state == .running
        let parkingConnected = parkingWebSocket?.state == .running

        if alertsConnected || parkingConnected {
            connectionState = .connected
            isConnected = true
            reconnectAttempts = 0
        }
    }

    private func handleDisconnection() {
        isConnected = false

        if reconnectAttempts < maxReconnectAttempts {
            reconnectAttempts += 1
            connectionState = .reconnecting(attempt: reconnectAttempts)
            scheduleReconnect()
        } else {
            connectionState = .failed(reason: "Max reconnection attempts reached")
        }
    }

    private func reconnectIfNeeded() {
        guard !isConnected else { return }
        reconnectAttempts = 0
        connect()
    }

    // MARK: - Timers

    private func startPingTimer() {
        pingTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.sendPing()
            }
        }
    }

    private func stopPingTimer() {
        pingTimer?.invalidate()
        pingTimer = nil
    }

    private func sendPing() {
        alertsWebSocket?.sendPing { [weak self] error in
            if let error = error {
                print("WebSocketManager: Ping failed - \(error.localizedDescription)")
                Task { @MainActor in
                    self?.handleDisconnection()
                }
            }
        }

        parkingWebSocket?.sendPing { [weak self] error in
            if let error = error {
                print("WebSocketManager: Parking ping failed - \(error.localizedDescription)")
                Task { @MainActor in
                    self?.handleDisconnection()
                }
            }
        }
    }

    private func scheduleReconnect() {
        stopReconnectTimer()

        let delay = reconnectDelay * pow(2.0, Double(reconnectAttempts - 1)) // Exponential backoff
        reconnectTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.connect()
            }
        }
    }

    private func stopReconnectTimer() {
        reconnectTimer?.invalidate()
        reconnectTimer = nil
    }

    // MARK: - Send Messages

    /// Subscribe to specific event updates
    func subscribeToEvent(eventId: String) {
        let message = WebSocketMessage(
            type: .subscribe,
            channel: "event",
            payload: ["event_id": eventId]
        )

        sendMessage(message, on: alertsWebSocket)
    }

    /// Unsubscribe from event updates
    func unsubscribeFromEvent(eventId: String) {
        let message = WebSocketMessage(
            type: .unsubscribe,
            channel: "event",
            payload: ["event_id": eventId]
        )

        sendMessage(message, on: alertsWebSocket)
    }

    /// Subscribe to parking lot updates
    func subscribeToParkingLot(lotId: String) {
        let message = WebSocketMessage(
            type: .subscribe,
            channel: "parking",
            payload: ["lot_id": lotId]
        )

        sendMessage(message, on: parkingWebSocket)
    }

    private func sendMessage(_ message: WebSocketMessage, on socket: URLSessionWebSocketTask?) {
        guard let data = try? JSONEncoder().encode(message),
              let string = String(data: data, encoding: .utf8) else { return }

        socket?.send(.string(string)) { error in
            if let error = error {
                print("WebSocketManager: Send error - \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - WebSocket Models

/// Outgoing WebSocket message
struct WebSocketMessage: Codable {
    let type: MessageType
    let channel: String
    let payload: [String: String]

    enum MessageType: String, Codable {
        case subscribe
        case unsubscribe
        case ping
        case pong
    }
}

/// Real-time alert received via WebSocket
struct RealtimeAlert: Codable, Identifiable {
    let id: String
    let type: AlertType
    let title: String
    let message: String
    let severity: Severity
    let timestamp: Date
    let expiresAt: Date?
    let actionUrl: String?
    let affectedAreas: [String]?

    enum AlertType: String, Codable {
        case emergency
        case weather
        case traffic
        case event
        case general
    }

    enum Severity: String, Codable {
        case critical
        case high
        case medium
        case low
        case info
    }
}

/// Real-time parking status update
struct ParkingRealtimeStatus: Codable {
    let lotId: String
    let lotName: String
    let totalSpaces: Int
    let availableSpaces: Int
    let occupancyPercentage: Double
    let status: LotStatus
    let lastUpdated: Date
    let evChargersAvailable: Int?
    let accessibleSpacesAvailable: Int?

    enum LotStatus: String, Codable {
        case open
        case filling
        case almostFull
        case full
        case closed
    }

    var statusColor: String {
        switch status {
        case .open: return "green"
        case .filling: return "yellow"
        case .almostFull: return "orange"
        case .full: return "red"
        case .closed: return "gray"
        }
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let realtimeAlertReceived = Notification.Name("realtimeAlertReceived")
    static let parkingStatusUpdated = Notification.Name("parkingStatusUpdated")
    static let networkStatusChanged = Notification.Name("networkStatusChanged")
}
