import EventKit
import SwiftUI

/// Manages calendar integration using EventKit.
/// Provides functionality to add OCCC events to the user's calendar.
@MainActor
class CalendarManager: ObservableObject {
    static let shared = CalendarManager()

    private let eventStore = EKEventStore()

    @Published var authorizationStatus: EKAuthorizationStatus = .notDetermined
    @Published var lastError: CalendarError?

    enum CalendarError: LocalizedError {
        case accessDenied
        case accessRestricted
        case saveFailed(String)
        case eventNotFound

        var errorDescription: String? {
            switch self {
            case .accessDenied:
                return "Calendar access was denied. Please enable calendar access in Settings."
            case .accessRestricted:
                return "Calendar access is restricted on this device."
            case .saveFailed(let message):
                return "Failed to save event: \(message)"
            case .eventNotFound:
                return "The event could not be found."
            }
        }
    }

    private init() {
        updateAuthorizationStatus()
    }

    // MARK: - Authorization

    /// Updates the current authorization status
    func updateAuthorizationStatus() {
        if #available(iOS 17.0, *) {
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
        } else {
            authorizationStatus = EKEventStore.authorizationStatus(for: .event)
        }
    }

    /// Requests calendar access from the user
    func requestAccess() async -> Bool {
        do {
            if #available(iOS 17.0, *) {
                let granted = try await eventStore.requestFullAccessToEvents()
                await MainActor.run {
                    updateAuthorizationStatus()
                }
                return granted
            } else {
                let granted = try await eventStore.requestAccess(to: .event)
                await MainActor.run {
                    updateAuthorizationStatus()
                }
                return granted
            }
        } catch {
            await MainActor.run {
                lastError = .accessDenied
                updateAuthorizationStatus()
            }
            return false
        }
    }

    /// Checks if calendar access is authorized
    var isAuthorized: Bool {
        if #available(iOS 17.0, *) {
            return authorizationStatus == .fullAccess
        } else {
            return authorizationStatus == .authorized
        }
    }

    // MARK: - Add Event to Calendar

    /// Adds an OCCC Event to the user's default calendar
    /// - Parameter event: The OCCC Event to add
    /// - Returns: True if the event was successfully added
    @discardableResult
    func addToCalendar(_ event: Event) async -> Bool {
        // Request access if needed
        if !isAuthorized {
            let granted = await requestAccess()
            if !granted {
                return false
            }
        }

        // Create calendar event
        let calendarEvent = EKEvent(eventStore: eventStore)
        calendarEvent.title = event.title
        calendarEvent.startDate = event.startDate
        calendarEvent.endDate = event.endDate
        calendarEvent.location = formatLocation(event.location)
        calendarEvent.notes = formatNotes(event)
        calendarEvent.calendar = eventStore.defaultCalendarForNewEvents

        // Add URL if available
        if let websiteURL = event.websiteURL {
            calendarEvent.url = websiteURL
        }

        // Add alert 1 hour before
        let alarm = EKAlarm(relativeOffset: -3600) // 1 hour before
        calendarEvent.addAlarm(alarm)

        // Save the event
        do {
            try eventStore.save(calendarEvent, span: .thisEvent)
            HapticManager.shared.success()
            return true
        } catch {
            await MainActor.run {
                lastError = .saveFailed(error.localizedDescription)
            }
            HapticManager.shared.error()
            return false
        }
    }

    /// Checks if an event already exists in the calendar (by title and date)
    func eventExists(_ event: Event) -> Bool {
        guard isAuthorized else { return false }

        let predicate = eventStore.predicateForEvents(
            withStart: event.startDate,
            end: event.endDate,
            calendars: nil
        )

        let existingEvents = eventStore.events(matching: predicate)
        return existingEvents.contains { $0.title == event.title }
    }

    // MARK: - Google Calendar URL

    /// Generates a Google Calendar add event URL
    func googleCalendarURL(for event: Event) -> URL? {
        var components = URLComponents(string: "https://calendar.google.com/calendar/render")

        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withYear, .withMonth, .withDay, .withTime, .withTimeZone]

        // Google Calendar uses a specific date format
        let googleDateFormatter = DateFormatter()
        googleDateFormatter.dateFormat = "yyyyMMdd'T'HHmmss"
        googleDateFormatter.timeZone = TimeZone.current

        let startDateString = googleDateFormatter.string(from: event.startDate)
        let endDateString = googleDateFormatter.string(from: event.endDate)

        var queryItems = [
            URLQueryItem(name: "action", value: "TEMPLATE"),
            URLQueryItem(name: "text", value: event.title),
            URLQueryItem(name: "dates", value: "\(startDateString)/\(endDateString)"),
            URLQueryItem(name: "location", value: formatLocation(event.location))
        ]

        if let description = event.description {
            queryItems.append(URLQueryItem(name: "details", value: description))
        }

        components?.queryItems = queryItems
        return components?.url
    }

    /// Generates an Outlook Calendar URL
    func outlookCalendarURL(for event: Event) -> URL? {
        var components = URLComponents(string: "https://outlook.live.com/calendar/0/deeplink/compose")

        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime]

        var queryItems = [
            URLQueryItem(name: "subject", value: event.title),
            URLQueryItem(name: "startdt", value: dateFormatter.string(from: event.startDate)),
            URLQueryItem(name: "enddt", value: dateFormatter.string(from: event.endDate)),
            URLQueryItem(name: "location", value: formatLocation(event.location)),
            URLQueryItem(name: "path", value: "/calendar/action/compose"),
            URLQueryItem(name: "rru", value: "addevent")
        ]

        if let description = event.description {
            queryItems.append(URLQueryItem(name: "body", value: description))
        }

        components?.queryItems = queryItems
        return components?.url
    }

    // MARK: - Helpers

    private func formatLocation(_ location: EventLocation) -> String {
        var parts: [String] = [location.displayName]
        if let roomCode = location.roomCode {
            parts.append("Room \(roomCode)")
        }
        parts.append("Orange County Convention Center, Orlando, FL")
        return parts.joined(separator: ", ")
    }

    private func formatNotes(_ event: Event) -> String {
        var notes: [String] = []

        if let description = event.description {
            notes.append(description)
        }

        notes.append("")
        notes.append("📍 Location: \(event.location.displayName)")

        if let roomCode = event.location.roomCode {
            notes.append("🚪 Room: \(roomCode)")
        }

        if let websiteURL = event.websiteURL {
            notes.append("")
            notes.append("🔗 Website: \(websiteURL.absoluteString)")
        }

        notes.append("")
        notes.append("Added from OCCC App")

        return notes.joined(separator: "\n")
    }
}

// MARK: - SwiftUI View for Calendar Export
struct AddToCalendarButton: View {
    let event: Event
    @StateObject private var calendarManager = CalendarManager.shared
    @State private var showingSuccess = false
    @State private var showingError = false
    @State private var showingOptions = false
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        Button {
            HapticManager.shared.buttonTap()
            showingOptions = true
        } label: {
            HStack {
                Image(systemName: "calendar.badge.plus")
                Text(translationManager.t("Add to Calendar"))
            }
            .font(.subheadline)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                LinearGradient(colors: [.occcOrange, .occcDarkOrange], startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(14)
            .shadow(color: .occcOrange.opacity(0.3), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .confirmationDialog(
            translationManager.t("Add to Calendar"),
            isPresented: $showingOptions,
            titleVisibility: .visible
        ) {
            Button(translationManager.t("Apple Calendar")) {
                Task {
                    let success = await calendarManager.addToCalendar(event)
                    if success {
                        showingSuccess = true
                    } else {
                        showingError = true
                    }
                }
            }

            Button(translationManager.t("Google Calendar")) {
                if let url = calendarManager.googleCalendarURL(for: event) {
                    UIApplication.shared.open(url)
                }
            }

            Button(translationManager.t("Outlook")) {
                if let url = calendarManager.outlookCalendarURL(for: event) {
                    UIApplication.shared.open(url)
                }
            }

            Button(translationManager.t("Cancel"), role: .cancel) {}
        }
        .alert(translationManager.t("Event Added"), isPresented: $showingSuccess) {
            Button(translationManager.t("OK"), role: .cancel) {}
        } message: {
            Text(translationManager.t("The event has been added to your calendar."))
        }
        .alert(translationManager.t("Error"), isPresented: $showingError) {
            Button(translationManager.t("Open Settings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button(translationManager.t("Cancel"), role: .cancel) {}
        } message: {
            Text(calendarManager.lastError?.errorDescription ?? translationManager.t("Failed to add event to calendar."))
        }
    }
}

// MARK: - Compact Calendar Button (for toolbars)
struct CalendarToolbarButton: View {
    let event: Event
    @StateObject private var calendarManager = CalendarManager.shared
    @State private var showingSuccess = false
    @State private var showingError = false
    @State private var showingOptions = false

    var body: some View {
        Button {
            HapticManager.shared.buttonTap()
            showingOptions = true
        } label: {
            Image(systemName: "calendar.badge.plus")
        }
        .confirmationDialog("Add to Calendar", isPresented: $showingOptions, titleVisibility: .visible) {
            Button("Apple Calendar") {
                Task {
                    let success = await calendarManager.addToCalendar(event)
                    if success {
                        showingSuccess = true
                    } else {
                        showingError = true
                    }
                }
            }

            Button("Google Calendar") {
                if let url = calendarManager.googleCalendarURL(for: event) {
                    UIApplication.shared.open(url)
                }
            }

            Button("Outlook") {
                if let url = calendarManager.outlookCalendarURL(for: event) {
                    UIApplication.shared.open(url)
                }
            }

            Button("Cancel", role: .cancel) {}
        }
        .alert("Event Added", isPresented: $showingSuccess) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("The event has been added to your calendar.")
        }
        .alert("Error", isPresented: $showingError) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(calendarManager.lastError?.errorDescription ?? "Failed to add event to calendar.")
        }
    }
}
