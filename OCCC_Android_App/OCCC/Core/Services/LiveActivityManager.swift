import Foundation
import ActivityKit
import SwiftUI

// MARK: - Live Activity Attributes

/// Attributes for OCCC Event Live Activities (shown in Dynamic Island)
@available(iOS 16.1, *)
struct OCCCEventActivityAttributes: ActivityAttributes {
    /// Static content that doesn't change during the activity
    public struct ContentState: Codable, Hashable {
        var eventStatus: EventStatus
        var currentLocation: String?
        var nextSessionTitle: String?
        var nextSessionTime: Date?
        var attendeeCount: Int?

        enum EventStatus: String, Codable, Hashable {
            case upcoming = "upcoming"
            case inProgress = "in_progress"
            case breakTime = "break"
            case ending = "ending"
            case ended = "ended"
        }
    }

    /// Event details (static for the duration of the activity)
    var eventId: String
    var eventTitle: String
    var eventLocation: String
    var startTime: Date
    var endTime: Date
    var eventIcon: String // SF Symbol name
}

/// Attributes for OCCC Navigation Live Activities
@available(iOS 16.1, *)
struct OCCCNavigationActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var currentStep: String
        var nextStep: String?
        var distanceRemaining: String
        var estimatedArrival: Date
        var progressPercentage: Double
    }

    var destinationName: String
    var destinationType: String // "room", "restroom", "dining", etc.
    var destinationIcon: String
}

/// Attributes for OCCC Parking Live Activities
@available(iOS 16.1, *)
struct OCCCParkingActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var timeParked: TimeInterval
        var estimatedCost: Double
        var lotStatus: LotStatus

        enum LotStatus: String, Codable, Hashable {
            case available = "available"
            case filling = "filling"
            case full = "full"
        }
    }

    var lotName: String
    var vehicleLocation: String // e.g., "Level 2, Section B"
    var entryTime: Date
}

// MARK: - Live Activity Manager

/// Manages Live Activities for the OCCC app
/// Live Activities appear in Dynamic Island and Lock Screen
@available(iOS 16.2, *)
@MainActor
final class LiveActivityManager: ObservableObject {
    static let shared = LiveActivityManager()

    @Published private(set) var activeEventActivity: Activity<OCCCEventActivityAttributes>?
    @Published private(set) var activeNavigationActivity: Activity<OCCCNavigationActivityAttributes>?
    @Published private(set) var activeParkingActivity: Activity<OCCCParkingActivityAttributes>?
    @Published private(set) var isSupported: Bool = false
    private let apiClient = APIClient()

    private init() {
        checkSupport()
    }

    // MARK: - Support Check

    private func checkSupport() {
        isSupported = ActivityAuthorizationInfo().areActivitiesEnabled
    }

    /// Check if Live Activities are enabled
    var areActivitiesEnabled: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    // MARK: - Event Live Activities

    /// Start a Live Activity for an event
    /// - Parameters:
    ///   - eventId: Unique identifier for the event
    ///   - title: Event title
    ///   - location: Event location (e.g., "West Hall A")
    ///   - startTime: Event start time
    ///   - endTime: Event end time
    ///   - icon: SF Symbol name for the event type
    func startEventActivity(
        eventId: String,
        title: String,
        location: String,
        startTime: Date,
        endTime: Date,
        icon: String = "calendar.badge.clock"
    ) async throws {
        guard isSupported else {
            throw LiveActivityError.notSupported
        }

        // End any existing event activity
        if let existing = activeEventActivity {
            await existing.end(nil, dismissalPolicy: .immediate)
        }

        let attributes = OCCCEventActivityAttributes(
            eventId: eventId,
            eventTitle: title,
            eventLocation: location,
            startTime: startTime,
            endTime: endTime,
            eventIcon: icon
        )

        let initialState = OCCCEventActivityAttributes.ContentState(
            eventStatus: Date() < startTime ? .upcoming : .inProgress,
            currentLocation: location,
            nextSessionTitle: nil,
            nextSessionTime: nil,
            attendeeCount: nil
        )

        let content = ActivityContent(state: initialState, staleDate: endTime)

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: .token // Enable push updates
            )
            activeEventActivity = activity

            // Get push token for server updates
            if let pushToken = activity.pushToken {
                let tokenString = pushToken.map { String(format: "%02x", $0) }.joined()
                #if DEBUG
                let tokenPrefix = String(tokenString.prefix(8))
                print("Live Activity push token: \(tokenPrefix)...")
                #endif
                Task {
                    await registerLiveActivityToken(tokenString, eventId: eventId)
                }
            }
        } catch {
            throw LiveActivityError.failedToStart(error.localizedDescription)
        }
    }

    /// Update the current event Live Activity
    func updateEventActivity(
        status: OCCCEventActivityAttributes.ContentState.EventStatus,
        currentLocation: String? = nil,
        nextSession: String? = nil,
        nextSessionTime: Date? = nil,
        attendeeCount: Int? = nil
    ) async {
        guard let activity = activeEventActivity else { return }

        let updatedState = OCCCEventActivityAttributes.ContentState(
            eventStatus: status,
            currentLocation: currentLocation,
            nextSessionTitle: nextSession,
            nextSessionTime: nextSessionTime,
            attendeeCount: attendeeCount
        )

        let content = ActivityContent(
            state: updatedState,
            staleDate: status == .ended ? Date() : nil
        )

        await activity.update(content)

        // End activity if event ended
        if status == .ended {
            await endEventActivity()
        }
    }

    /// End the current event Live Activity
    func endEventActivity() async {
        guard let activity = activeEventActivity else { return }

        let finalState = OCCCEventActivityAttributes.ContentState(
            eventStatus: .ended,
            currentLocation: nil,
            nextSessionTitle: nil,
            nextSessionTime: nil,
            attendeeCount: nil
        )

        let content = ActivityContent(state: finalState, staleDate: Date())

        await activity.end(content, dismissalPolicy: .default)
        activeEventActivity = nil
    }

    private func registerLiveActivityToken(_ token: String, eventId: String) async {
        let deviceId = PushNotificationManager.shared.registeredDeviceId
            ?? UserDefaults.standard.string(forKey: "occc_registered_device_id")

        do {
            let endpoint = LiveActivityEndpoint(type: .register(eventId: eventId, token: token, deviceId: deviceId))
            let _: EmptyResponse = try await apiClient.request(endpoint)
        } catch {
            CrashReportingManager.shared.captureError(error, context: [
                "action": "live_activity_registration",
                "eventId": eventId
            ])
        }
    }

    // MARK: - Navigation Live Activities

    /// Start a Live Activity for navigation
    func startNavigationActivity(
        destination: String,
        type: String,
        icon: String = "location.fill"
    ) async throws {
        guard isSupported else {
            throw LiveActivityError.notSupported
        }

        // End any existing navigation activity
        if let existing = activeNavigationActivity {
            await existing.end(nil, dismissalPolicy: .immediate)
        }

        let attributes = OCCCNavigationActivityAttributes(
            destinationName: destination,
            destinationType: type,
            destinationIcon: icon
        )

        let initialState = OCCCNavigationActivityAttributes.ContentState(
            currentStep: "Starting navigation...",
            nextStep: nil,
            distanceRemaining: "Calculating...",
            estimatedArrival: Date().addingTimeInterval(300),
            progressPercentage: 0
        )

        let content = ActivityContent(state: initialState, staleDate: nil)

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            activeNavigationActivity = activity
        } catch {
            throw LiveActivityError.failedToStart(error.localizedDescription)
        }
    }

    /// Update navigation Live Activity
    func updateNavigationActivity(
        currentStep: String,
        nextStep: String?,
        distance: String,
        eta: Date,
        progress: Double
    ) async {
        guard let activity = activeNavigationActivity else { return }

        let updatedState = OCCCNavigationActivityAttributes.ContentState(
            currentStep: currentStep,
            nextStep: nextStep,
            distanceRemaining: distance,
            estimatedArrival: eta,
            progressPercentage: min(1.0, max(0, progress))
        )

        let content = ActivityContent(state: updatedState, staleDate: nil)
        await activity.update(content)
    }

    /// End navigation Live Activity
    func endNavigationActivity(arrived: Bool = true) async {
        guard let activity = activeNavigationActivity else { return }

        let finalState = OCCCNavigationActivityAttributes.ContentState(
            currentStep: arrived ? "You have arrived!" : "Navigation cancelled",
            nextStep: nil,
            distanceRemaining: "0 ft",
            estimatedArrival: Date(),
            progressPercentage: arrived ? 1.0 : 0
        )

        let content = ActivityContent(state: finalState, staleDate: Date())
        await activity.end(content, dismissalPolicy: arrived ? .default : .immediate)
        activeNavigationActivity = nil
    }

    // MARK: - Parking Live Activities

    /// Start a Live Activity for parking session
    func startParkingActivity(
        lotName: String,
        vehicleLocation: String
    ) async throws {
        guard isSupported else {
            throw LiveActivityError.notSupported
        }

        // End any existing parking activity
        if let existing = activeParkingActivity {
            await existing.end(nil, dismissalPolicy: .immediate)
        }

        let now = Date()
        let attributes = OCCCParkingActivityAttributes(
            lotName: lotName,
            vehicleLocation: vehicleLocation,
            entryTime: now
        )

        let initialState = OCCCParkingActivityAttributes.ContentState(
            timeParked: 0,
            estimatedCost: 20.0, // OCCC flat rate
            lotStatus: .available
        )

        let content = ActivityContent(state: initialState, staleDate: nil)

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            activeParkingActivity = activity
        } catch {
            throw LiveActivityError.failedToStart(error.localizedDescription)
        }
    }

    /// Update parking Live Activity
    func updateParkingActivity(
        timeParked: TimeInterval,
        estimatedCost: Double,
        lotStatus: OCCCParkingActivityAttributes.ContentState.LotStatus
    ) async {
        guard let activity = activeParkingActivity else { return }

        let updatedState = OCCCParkingActivityAttributes.ContentState(
            timeParked: timeParked,
            estimatedCost: estimatedCost,
            lotStatus: lotStatus
        )

        let content = ActivityContent(state: updatedState, staleDate: nil)
        await activity.update(content)
    }

    /// End parking Live Activity
    func endParkingActivity() async {
        guard let activity = activeParkingActivity else { return }

        let finalState = OCCCParkingActivityAttributes.ContentState(
            timeParked: 0,
            estimatedCost: 20.0,
            lotStatus: .available
        )

        let content = ActivityContent(state: finalState, staleDate: Date())
        await activity.end(content, dismissalPolicy: .default)
        activeParkingActivity = nil
    }

    // MARK: - Utility Methods

    /// End all active Live Activities
    func endAllActivities() async {
        await endEventActivity()
        await endNavigationActivity(arrived: false)
        await endParkingActivity()
    }

    /// Get all running OCCC activities
    func getRunningActivities() -> (events: Int, navigation: Int, parking: Int) {
        let eventCount = Activity<OCCCEventActivityAttributes>.activities.count
        let navCount = Activity<OCCCNavigationActivityAttributes>.activities.count
        let parkCount = Activity<OCCCParkingActivityAttributes>.activities.count
        return (eventCount, navCount, parkCount)
    }
}

// MARK: - Errors

enum LiveActivityError: LocalizedError {
    case notSupported
    case failedToStart(String)
    case updateFailed(String)

    var errorDescription: String? {
        switch self {
        case .notSupported:
            return "Live Activities are not supported or enabled on this device."
        case .failedToStart(let message):
            return "Failed to start Live Activity: \(message)"
        case .updateFailed(let message):
            return "Failed to update Live Activity: \(message)"
        }
    }
}

// MARK: - SwiftUI Integration

@available(iOS 16.2, *)
extension View {
    /// Presents a Live Activity for an event when the view appears
    func withEventLiveActivity(
        eventId: String,
        title: String,
        location: String,
        startTime: Date,
        endTime: Date
    ) -> some View {
        self.task {
            do {
                try await LiveActivityManager.shared.startEventActivity(
                    eventId: eventId,
                    title: title,
                    location: location,
                    startTime: startTime,
                    endTime: endTime
                )
            } catch {
                print("Failed to start event Live Activity: \(error)")
            }
        }
        .onDisappear {
            Task {
                await LiveActivityManager.shared.endEventActivity()
            }
        }
    }
}
