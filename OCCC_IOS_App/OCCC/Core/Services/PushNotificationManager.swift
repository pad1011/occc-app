import SwiftUI
import UserNotifications
import UIKit

// MARK: - Push Notification Manager
/// Manages push notifications using APNs (Apple Push Notification service).
/// Handles registration, permission requests, and notification handling.
@MainActor
class PushNotificationManager: NSObject, ObservableObject {
    static let shared = PushNotificationManager()

    @Published var isAuthorized: Bool = false
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    @Published var deviceToken: String?
    @Published var pendingNotification: OCCCNotification?
    @Published var notificationHistory: [OCCCNotification] = []

    private let notificationCenter = UNUserNotificationCenter.current()

    private override init() {
        super.init()
        notificationCenter.delegate = self
        loadSavedDeviceId()
        Task {
            await checkAuthorizationStatus()
        }
    }

    // MARK: - Authorization

    /// Checks the current notification authorization status
    func checkAuthorizationStatus() async {
        let settings = await notificationCenter.notificationSettings()
        await MainActor.run {
            authorizationStatus = settings.authorizationStatus
            isAuthorized = settings.authorizationStatus == .authorized
        }
    }

    /// Requests notification permission from the user
    @discardableResult
    func requestAuthorization() async -> Bool {
        do {
            let options: UNAuthorizationOptions = [.alert, .badge, .sound, .provisional]
            let granted = try await notificationCenter.requestAuthorization(options: options)

            await MainActor.run {
                isAuthorized = granted
                if granted {
                    authorizationStatus = .authorized
                }
            }

            if granted {
                await registerForRemoteNotifications()
            }

            return granted
        } catch {
            print("PushNotificationManager: Authorization error - \(error.localizedDescription)")
            return false
        }
    }

    /// Registers for remote notifications with APNs
    func registerForRemoteNotifications() async {
        await MainActor.run {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }

    /// Called when device token is received from APNs
    func didRegisterForRemoteNotifications(withDeviceToken token: Data) {
        let tokenString = token.map { String(format: "%02.2hhx", $0) }.joined()
        deviceToken = tokenString
        let tokenPrefix = String(tokenString.prefix(8))
        print("PushNotificationManager: Device token received (prefix) - \(tokenPrefix)")

        // TODO: Send device token to your backend server
        Task {
            await sendDeviceTokenToServer(tokenString)
        }
    }

    /// Called when registration fails
    func didFailToRegisterForRemoteNotifications(withError error: Error) {
        print("PushNotificationManager: Registration failed - \(error.localizedDescription)")
    }

    // MARK: - Backend Integration

    @Published private(set) var registeredDeviceId: String?
    @Published var notificationPreferences: NotificationPreferences = .defaults

    private let apiClient = APIClient()
    private let deviceIdKey = "occc_registered_device_id"

    /// Sends the device token to the backend server for push notification targeting
    private func sendDeviceTokenToServer(_ token: String) async {
        do {
            let endpoint = DeviceEndpoint(type: .register(token: token, deviceInfo: .current))
            let response: DeviceRegistrationResponse = try await apiClient.request(endpoint)

            await MainActor.run {
                self.registeredDeviceId = response.deviceId
                self.notificationPreferences = response.preferences
                UserDefaults.standard.set(response.deviceId, forKey: deviceIdKey)
            }

            let deviceIdPrefix = String(response.deviceId.prefix(8))
            print("PushNotificationManager: Device registered (prefix) - \(deviceIdPrefix)")
        } catch {
            print("PushNotificationManager: Failed to register device - \(error.localizedDescription)")
            CrashReportingManager.shared.captureError(error, context: [
                "action": "device_registration",
                "token_prefix": String(token.prefix(8))
            ])
        }
    }

    /// Updates notification preferences on the server
    func updateNotificationPreferences(_ preferences: NotificationPreferences) async throws {
        guard let deviceId = registeredDeviceId ?? UserDefaults.standard.string(forKey: deviceIdKey) else {
            throw PushNotificationError.deviceNotRegistered
        }

        let endpoint = DeviceEndpoint(type: .updatePreferences(deviceId: deviceId, preferences: preferences))
        let _: NotificationPreferences = try await apiClient.request(endpoint)

        await MainActor.run {
            self.notificationPreferences = preferences
        }

        print("PushNotificationManager: Preferences updated successfully")
    }

    /// Unregisters the device from push notifications
    func unregisterDevice() async throws {
        guard let deviceId = registeredDeviceId ?? UserDefaults.standard.string(forKey: deviceIdKey) else {
            return // Already unregistered
        }

        let endpoint = DeviceEndpoint(type: .unregister(deviceId: deviceId))
        let _: EmptyResponse = try await apiClient.request(endpoint)

        await MainActor.run {
            self.registeredDeviceId = nil
            UserDefaults.standard.removeObject(forKey: deviceIdKey)
        }

        print("PushNotificationManager: Device unregistered successfully")
    }

    /// Loads saved device ID on init
    private func loadSavedDeviceId() {
        registeredDeviceId = UserDefaults.standard.string(forKey: deviceIdKey)
    }

    // MARK: - Notification Categories

    /// Registers notification categories and actions
    func registerNotificationCategories() {
        // Event Reminder Category
        let viewEventAction = UNNotificationAction(
            identifier: "VIEW_EVENT",
            title: "View Event",
            options: [.foreground]
        )
        let dismissAction = UNNotificationAction(
            identifier: "DISMISS",
            title: "Dismiss",
            options: [.destructive]
        )
        let eventCategory = UNNotificationCategory(
            identifier: "EVENT_REMINDER",
            actions: [viewEventAction, dismissAction],
            intentIdentifiers: [],
            options: []
        )

        // Parking Alert Category
        let viewParkingAction = UNNotificationAction(
            identifier: "VIEW_PARKING",
            title: "View Parking",
            options: [.foreground]
        )
        let parkingCategory = UNNotificationCategory(
            identifier: "PARKING_ALERT",
            actions: [viewParkingAction, dismissAction],
            intentIdentifiers: [],
            options: []
        )

        // General Announcement Category
        let readMoreAction = UNNotificationAction(
            identifier: "READ_MORE",
            title: "Read More",
            options: [.foreground]
        )
        let announcementCategory = UNNotificationCategory(
            identifier: "ANNOUNCEMENT",
            actions: [readMoreAction, dismissAction],
            intentIdentifiers: [],
            options: []
        )

        // Emergency Alert Category
        let emergencyInfoAction = UNNotificationAction(
            identifier: "EMERGENCY_INFO",
            title: "Get Safety Info",
            options: [.foreground]
        )
        let emergencyCategory = UNNotificationCategory(
            identifier: "EMERGENCY",
            actions: [emergencyInfoAction],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )

        notificationCenter.setNotificationCategories([
            eventCategory,
            parkingCategory,
            announcementCategory,
            emergencyCategory
        ])
    }

    // MARK: - Local Notifications (for testing/demo)

    /// Schedules a local notification for testing purposes
    func scheduleLocalNotification(
        title: String,
        body: String,
        category: String = "ANNOUNCEMENT",
        userInfo: [String: Any] = [:],
        delay: TimeInterval = 5
    ) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = category
        content.userInfo = userInfo

        content.interruptionLevel = .timeSensitive

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )

        try await notificationCenter.add(request)
        HapticManager.shared.success()
    }

    /// Schedules an event reminder notification
    func scheduleEventReminder(
        eventId: String,
        eventTitle: String,
        eventDate: Date,
        location: String,
        reminderTime: TimeInterval = 3600 // 1 hour before
    ) async throws {
        let content = UNMutableNotificationContent()
        content.title = "Event Starting Soon"
        content.body = "\(eventTitle) starts in 1 hour at \(location)"
        content.sound = .default
        content.categoryIdentifier = "EVENT_REMINDER"
        content.userInfo = [
            "eventId": eventId,
            "type": "event_reminder"
        ]

        let triggerDate = eventDate.addingTimeInterval(-reminderTime)
        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: "event_\(eventId)",
            content: content,
            trigger: trigger
        )

        try await notificationCenter.add(request)
    }

    /// Cancels a pending event reminder
    func cancelEventReminder(eventId: String) {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: ["event_\(eventId)"])
    }

    // MARK: - Notification History

    /// Adds a notification to history
    func addToHistory(_ notification: OCCCNotification) {
        notificationHistory.insert(notification, at: 0)

        // Keep only last 50 notifications
        if notificationHistory.count > 50 {
            notificationHistory = Array(notificationHistory.prefix(50))
        }

        // Persist to UserDefaults
        saveNotificationHistory()
    }

    /// Clears notification history
    func clearHistory() {
        notificationHistory.removeAll()
        UserDefaults.standard.removeObject(forKey: "notificationHistory")
    }

    /// Marks a notification as read
    func markAsRead(_ notificationId: String) {
        if let index = notificationHistory.firstIndex(where: { $0.id == notificationId }) {
            notificationHistory[index].isRead = true
            saveNotificationHistory()
        }
    }

    /// Gets unread notification count
    var unreadCount: Int {
        notificationHistory.filter { !$0.isRead }.count
    }

    private func saveNotificationHistory() {
        if let data = try? JSONEncoder().encode(notificationHistory) {
            UserDefaults.standard.set(data, forKey: "notificationHistory")
        }
    }

    private func loadNotificationHistory() {
        if let data = UserDefaults.standard.data(forKey: "notificationHistory"),
           let history = try? JSONDecoder().decode([OCCCNotification].self, from: data) {
            notificationHistory = history
        }
    }

    // MARK: - Badge Management

    /// Updates the app badge count
    func updateBadgeCount(_ count: Int) async {
        await MainActor.run {
            UIApplication.shared.applicationIconBadgeNumber = count
        }
    }

    /// Clears the app badge
    func clearBadge() async {
        await updateBadgeCount(0)
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension PushNotificationManager: UNUserNotificationCenterDelegate {
    /// Called when notification is received while app is in foreground
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let occcNotification = OCCCNotification(from: notification)
        if let occcNotification {
            print("PushNotificationManager: Foreground notification type=\(occcNotification.type.rawValue)")
        } else {
            print("PushNotificationManager: Foreground notification received")
        }

        // Show notification banner even when app is in foreground
        completionHandler([.banner, .sound, .badge])

        // Parse and store notification
        Task { @MainActor in
            if let occcNotification {
                addToHistory(occcNotification)
            }
        }
    }

    /// Called when user interacts with notification
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let actionIdentifier = response.actionIdentifier
        let context = NotificationActionContext(notification: response.notification)

        print("PushNotificationManager: User tapped notification - action: \(actionIdentifier)")

        Task { @MainActor in
            await handleNotificationAction(actionIdentifier, context: context)
        }
        completionHandler()
    }

    /// Handles notification action based on identifier
    @MainActor
    private func handleNotificationAction(_ action: String, context: NotificationActionContext) async {
        switch action {
        case UNNotificationDefaultActionIdentifier:
            // User tapped the notification body
            handleNotificationTap(context)

        case "VIEW_EVENT":
            if let eventId = context.eventId {
                // Navigate to event detail
                NotificationCenter.default.post(
                    name: .navigateToEvent,
                    object: nil,
                    userInfo: ["eventId": eventId]
                )
            }

        case "VIEW_PARKING":
            // Navigate to parking service
            NotificationCenter.default.post(
                name: .navigateToService,
                object: nil,
                userInfo: ["service": "parking"]
            )

        case "READ_MORE", "EMERGENCY_INFO":
            // Open relevant detail view
            handleNotificationTap(context)

        case "DISMISS":
            // Just dismiss, no action needed
            break

        default:
            handleNotificationTap(context)
        }
    }

    @MainActor
    private func handleNotificationTap(_ context: NotificationActionContext) {
        guard let notification = context.notification ?? fallbackNotification(from: context) else {
            if let eventId = context.eventId {
                NotificationCenter.default.post(
                    name: .navigateToEvent,
                    object: nil,
                    userInfo: ["eventId": eventId]
                )
            } else if let service = context.service {
                NotificationCenter.default.post(
                    name: .navigateToService,
                    object: nil,
                    userInfo: ["service": service]
                )
            }
            return
        }

        pendingNotification = notification
        markAsRead(notification.id)

        // Post navigation notification based on type
        switch notification.type {
        case .event:
            if let eventId = notification.data["eventId"] ?? context.eventId {
                NotificationCenter.default.post(
                    name: .navigateToEvent,
                    object: nil,
                    userInfo: ["eventId": eventId]
                )
            }
        case .parking:
            let service = context.service ?? "parking"
            NotificationCenter.default.post(
                name: .navigateToService,
                object: nil,
                userInfo: ["service": service]
            )
        case .announcement, .emergency, .general:
            // Show in-app notification detail
            break
        }
    }

    @MainActor
    private func fallbackNotification(from context: NotificationActionContext) -> OCCCNotification? {
        guard let title = context.data["title"],
              let body = context.data["body"] else {
            return nil
        }
        let type = OCCCNotificationType(rawValue: context.type ?? "") ?? .general
        return OCCCNotification(title: title, body: body, type: type, data: context.data)
    }
}

private struct NotificationActionContext: Sendable {
    let notification: OCCCNotification?
    let eventId: String?
    let service: String?
    let type: String?
    let data: [String: String]

    init(notification: UNNotification) {
        let userInfo = notification.request.content.userInfo
        self.notification = OCCCNotification(from: notification)
        self.data = NotificationActionContext.extractData(userInfo)
        self.type = data["type"]
        self.eventId = data["eventId"]
        self.service = data["service"]
    }

    private static func extractData(_ userInfo: [AnyHashable: Any]) -> [String: String] {
        var extracted: [String: String] = [:]
        for (key, value) in userInfo {
            if let stringKey = key as? String, let stringValue = value as? String {
                extracted[stringKey] = stringValue
            }
        }
        return extracted
    }
}

// MARK: - OCCC Notification Model
struct OCCCNotification: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let title: String
    let body: String
    let type: OCCCNotificationType
    let timestamp: Date
    var isRead: Bool
    let data: [String: String]

    init(
        id: String = UUID().uuidString,
        title: String,
        body: String,
        type: OCCCNotificationType,
        timestamp: Date = Date(),
        isRead: Bool = false,
        data: [String: String] = [:]
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.type = type
        self.timestamp = timestamp
        self.isRead = isRead
        self.data = data
    }

    init?(from notification: UNNotification) {
        let content = notification.request.content
        let userInfo = content.userInfo

        self.id = notification.request.identifier
        self.title = content.title
        self.body = content.body
        self.timestamp = notification.date
        self.isRead = false

        if let typeString = userInfo["type"] as? String,
           let type = OCCCNotificationType(rawValue: typeString) {
            self.type = type
        } else {
            self.type = .general
        }

        var extractedData: [String: String] = [:]
        for (key, value) in userInfo {
            if let stringKey = key as? String, let stringValue = value as? String {
                extractedData[stringKey] = stringValue
            }
        }
        self.data = extractedData
    }

    init?(from userInfo: [AnyHashable: Any]) {
        // Try direct title/body first
        if let directTitle = userInfo["title"] as? String,
           let directBody = userInfo["body"] as? String {
            self.title = directTitle
            self.body = directBody
        } else if let aps = userInfo["aps"] as? [String: Any],
                  let alert = aps["alert"] as? [String: Any] {
            // Try to extract from aps alert
            self.title = alert["title"] as? String ?? "Notification"
            self.body = alert["body"] as? String ?? ""
        } else {
            return nil
        }

        self.id = userInfo["notificationId"] as? String ?? UUID().uuidString
        self.timestamp = Date()
        self.isRead = false

        if let typeString = userInfo["type"] as? String,
           let notificationType = OCCCNotificationType(rawValue: typeString) {
            self.type = notificationType
        } else {
            self.type = .general
        }

        var extractedData: [String: String] = [:]
        for (key, value) in userInfo {
            if let stringKey = key as? String, let stringValue = value as? String {
                extractedData[stringKey] = stringValue
            }
        }
        self.data = extractedData
    }

    var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

enum OCCCNotificationType: String, Codable, Sendable {
    case event = "event"
    case parking = "parking"
    case announcement = "announcement"
    case emergency = "emergency"
    case general = "general"

    var icon: String {
        switch self {
        case .event: return "calendar.badge.clock"
        case .parking: return "car.fill"
        case .announcement: return "megaphone.fill"
        case .emergency: return "exclamationmark.triangle.fill"
        case .general: return "bell.fill"
        }
    }

    var color: Color {
        switch self {
        case .event: return .blue
        case .parking: return .green
        case .announcement: return .occcOrange
        case .emergency: return .red
        case .general: return .gray
        }
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let navigateToEvent = Notification.Name("navigateToEvent")
    static let navigateToService = Notification.Name("navigateToService")
    static let notificationReceived = Notification.Name("notificationReceived")
}

// MARK: - Push Notification Errors
enum PushNotificationError: LocalizedError {
    case deviceNotRegistered
    case preferencesUpdateFailed
    case unregistrationFailed

    var errorDescription: String? {
        switch self {
        case .deviceNotRegistered:
            return "Device is not registered for push notifications"
        case .preferencesUpdateFailed:
            return "Failed to update notification preferences"
        case .unregistrationFailed:
            return "Failed to unregister device"
        }
    }
}

// MARK: - Empty Response
/// Used for API endpoints that return no content
struct EmptyResponse: Codable, Sendable {}
