import AppIntents
import SwiftUI

// MARK: - App Shortcuts Provider
@available(iOS 16.0, *)
struct OCCCShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GetDirectionsIntent(),
            phrases: [
                "Get directions to \(.applicationName)",
                "Navigate to \(.applicationName)",
                "Take me to \(.applicationName)"
            ],
            shortTitle: "Get Directions",
            systemImageName: "map.fill"
        )

        AppShortcut(
            intent: ViewEventsIntent(),
            phrases: [
                "Show \(.applicationName) events",
                "What's happening at \(.applicationName)",
                "Events at \(.applicationName)"
            ],
            shortTitle: "View Events",
            systemImageName: "calendar"
        )

        AppShortcut(
            intent: GetParkingInfoIntent(),
            phrases: [
                "Parking at \(.applicationName)",
                "Where to park at \(.applicationName)",
                "Parking info for \(.applicationName)"
            ],
            shortTitle: "Parking Info",
            systemImageName: "car.fill"
        )

        AppShortcut(
            intent: FindLocationIntent(),
            phrases: [
                "Find \(\.$locationType) at \(.applicationName)",
                "Where is \(\.$locationType) at \(.applicationName)"
            ],
            shortTitle: "Find Location",
            systemImageName: "mappin.circle.fill"
        )

        AppShortcut(
            intent: GetContactInfoIntent(),
            phrases: [
                "Contact \(.applicationName)",
                "Call \(.applicationName)",
                "Phone number for \(.applicationName)"
            ],
            shortTitle: "Contact OCCC",
            systemImageName: "phone.fill"
        )
    }
}

// MARK: - Get Directions Intent
@available(iOS 16.0, *)
struct GetDirectionsIntent: AppIntent {
    static var title: LocalizedStringResource = "Get Directions to OCCC"
    static var description = IntentDescription("Opens Maps with directions to the Orange County Convention Center")

    @Parameter(title: "Building", default: .west)
    var building: OCCCBuilding

    static var parameterSummary: some ParameterSummary {
        Summary("Get directions to \(\.$building)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let address: String
        switch building {
        case .west:
            address = "9800 International Drive, Orlando, FL"
        case .north:
            address = "9400 Universal Boulevard, Orlando, FL"
        case .south:
            address = "9899 International Drive, Orlando, FL"
        }

        let encodedAddress = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "maps://?daddr=\(encodedAddress)") {
            await UIApplication.shared.open(url)
            return .result(dialog: "Opening directions to the \(building.rawValue) Building")
        }

        return .result(dialog: "Could not open Maps")
    }
}

// MARK: - View Events Intent
@available(iOS 16.0, *)
struct ViewEventsIntent: AppIntent {
    static var title: LocalizedStringResource = "View OCCC Events"
    static var description = IntentDescription("Shows current and upcoming events at the Orange County Convention Center")

    @Parameter(title: "Time Period", default: .today)
    var timePeriod: EventTimePeriod

    static var parameterSummary: some ParameterSummary {
        Summary("Show \(\.$timePeriod) events")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        // In a real implementation, this would fetch from the API
        let eventSummary: String
        switch timePeriod {
        case .today:
            eventSummary = "Today at OCCC: Check the app for current events and sessions happening now."
        case .thisWeek:
            eventSummary = "This week at OCCC: Multiple events are scheduled. Open the app to see the full calendar."
        case .upcoming:
            eventSummary = "Upcoming at OCCC: View all scheduled conventions, trade shows, and events in the app."
        }

        return .result(dialog: "\(eventSummary)")
    }
}

// MARK: - Get Parking Info Intent
@available(iOS 16.0, *)
struct GetParkingInfoIntent: AppIntent {
    static var title: LocalizedStringResource = "Get OCCC Parking Info"
    static var description = IntentDescription("Provides parking information for the Orange County Convention Center")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let parkingInfo = """
        OCCC Parking Info:
        • Standard: $21.30
        • Oversized: $42.60
        • Cashless facility (cards & mobile pay accepted)
        • EV charging available (free, parking rates apply)
        • 3-hour max at EV stations
        """

        return .result(dialog: "\(parkingInfo)")
    }
}

// MARK: - Find Location Intent
@available(iOS 16.0, *)
struct FindLocationIntent: AppIntent {
    static var title: LocalizedStringResource = "Find Location at OCCC"
    static var description = IntentDescription("Helps find a specific location within the Orange County Convention Center")

    @Parameter(title: "Location Type")
    var locationType: OCCCLocationType

    static var parameterSummary: some ParameterSummary {
        Summary("Find \(\.$locationType) at OCCC")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let locationInfo: String

        switch locationType {
        case .restrooms:
            locationInfo = "Restrooms are located throughout all concourses. Look for the restroom icons on the map, or ask any staff member for the nearest location."
        case .food:
            locationInfo = "Dining options are available in all concourses with 60+ food concepts. Major food courts are located in the West, North, and South lobbies."
        case .firstAid:
            locationInfo = "First Aid stations (Med 1-8) are located throughout the campus. West Building has Med 1-4, North-South has Med 5-8. For emergencies, dial 911."
        case .atm:
            locationInfo = "ATMs are located in the North, South, and West concourse lobbies."
        case .guestServices:
            locationInfo = "Guest Services desks are located in each building lobby. They can help with directions, lost & found, and general questions."
        case .fedexOffice:
            locationInfo = "FedEx Office is located in both the West Concourse and North/South Concourse for printing, shipping, and business services."
        }

        return .result(dialog: "\(locationInfo)")
    }
}

// MARK: - Get Contact Info Intent
@available(iOS 16.0, *)
struct GetContactInfoIntent: AppIntent {
    static var title: LocalizedStringResource = "Get OCCC Contact Info"
    static var description = IntentDescription("Provides contact information for the Orange County Convention Center")

    @Parameter(title: "Action", default: .showInfo)
    var action: ContactAction

    static var parameterSummary: some ParameterSummary {
        Summary("Contact OCCC: \(\.$action)")
    }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        switch action {
        case .showInfo:
            let info = """
            OCCC Contact Info:
            • Main: (407) 685-9800
            • Toll-Free: (800) 345-9845
            • Security: (407) 685-1119
            • Email: info@occc.net
            • Web: www.occc.net
            """
            return .result(dialog: "\(info)")

        case .callMain:
            let info = "The main OCCC number is (407) 685-9800. You can say 'Hey Siri, call 407-685-9800' to dial."
            return .result(dialog: "\(info)")

        case .callSecurity:
            let info = "OCCC Security is (407) 685-1119. For emergencies, dial 911."
            return .result(dialog: "\(info)")
        }
    }
}

// MARK: - App Enums for Intents
@available(iOS 16.0, *)
enum OCCCBuilding: String, AppEnum {
    case west = "West"
    case north = "North"
    case south = "South"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Building"

    static var caseDisplayRepresentations: [OCCCBuilding: DisplayRepresentation] = [
        .west: "West Building",
        .north: "North Concourse",
        .south: "South Concourse"
    ]
}

@available(iOS 16.0, *)
enum EventTimePeriod: String, AppEnum {
    case today = "Today"
    case thisWeek = "This Week"
    case upcoming = "Upcoming"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Time Period"

    static var caseDisplayRepresentations: [EventTimePeriod: DisplayRepresentation] = [
        .today: "Today",
        .thisWeek: "This Week",
        .upcoming: "Upcoming"
    ]
}

@available(iOS 16.0, *)
enum ContactAction: String, AppEnum {
    case showInfo = "Show Info"
    case callMain = "Call Main Line"
    case callSecurity = "Call Security"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Action"

    static var caseDisplayRepresentations: [ContactAction: DisplayRepresentation] = [
        .showInfo: "Show Contact Info",
        .callMain: "Call Main Line",
        .callSecurity: "Call Security"
    ]
}

@available(iOS 16.0, *)
enum OCCCLocationType: String, AppEnum {
    case restrooms = "Restrooms"
    case food = "Food"
    case firstAid = "First Aid"
    case atm = "ATM"
    case guestServices = "Guest Services"
    case fedexOffice = "FedEx Office"

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Location Type"

    static var caseDisplayRepresentations: [OCCCLocationType: DisplayRepresentation] = [
        .restrooms: "Restrooms",
        .food: "Food & Dining",
        .firstAid: "First Aid",
        .atm: "ATM",
        .guestServices: "Guest Services",
        .fedexOffice: "FedEx Office"
    ]
}

// MARK: - Shortcuts Settings View
struct SiriShortcutsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "mic.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.purple)

                        Text("Siri Shortcuts")
                            .font(.title2)
                            .fontWeight(.bold)
                    }

                    Text("Use Siri to quickly access OCCC features with your voice.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.purple.opacity(0.1))
                .cornerRadius(16)

                // Available Shortcuts
                VStack(alignment: .leading, spacing: 16) {
                    Text("Available Shortcuts")
                        .font(.headline)

                    ShortcutCard(
                        icon: "map.fill",
                        title: "Get Directions",
                        phrases: ["\"Hey Siri, get directions to OCCC\"", "\"Hey Siri, take me to Orange County Convention Center\""],
                        description: "Opens Apple Maps with turn-by-turn directions"
                    )

                    ShortcutCard(
                        icon: "calendar",
                        title: "View Events",
                        phrases: ["\"Hey Siri, what's happening at OCCC\"", "\"Hey Siri, show OCCC events\""],
                        description: "Shows current and upcoming events"
                    )

                    ShortcutCard(
                        icon: "car.fill",
                        title: "Parking Info",
                        phrases: ["\"Hey Siri, parking at OCCC\"", "\"Hey Siri, where to park at convention center\""],
                        description: "Get parking rates and information"
                    )

                    ShortcutCard(
                        icon: "mappin.circle.fill",
                        title: "Find Location",
                        phrases: ["\"Hey Siri, find restrooms at OCCC\"", "\"Hey Siri, where is food at convention center\""],
                        description: "Get directions to specific locations"
                    )

                    ShortcutCard(
                        icon: "phone.fill",
                        title: "Contact OCCC",
                        phrases: ["\"Hey Siri, contact OCCC\"", "\"Hey Siri, OCCC phone number\""],
                        description: "Get contact information"
                    )
                }

                // Setup Instructions
                VStack(alignment: .leading, spacing: 16) {
                    Text("How to Set Up")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 12) {
                        SetupStep(number: 1, text: "Open the Shortcuts app on your iPhone")
                        SetupStep(number: 2, text: "Tap the Gallery tab at the bottom")
                        SetupStep(number: 3, text: "Search for \"OCCC\" to find available shortcuts")
                        SetupStep(number: 4, text: "Tap a shortcut and add it to your library")
                        SetupStep(number: 5, text: "Say \"Hey Siri\" followed by the shortcut phrase")
                    }
                    .padding()
                    .background(Color.occcLightGray)
                    .cornerRadius(12)
                }

                // Tips
                VStack(alignment: .leading, spacing: 12) {
                    Text("Tips")
                        .font(.headline)

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(.yellow)
                        Text("You can customize phrases by editing shortcuts in the Shortcuts app.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "applewatch")
                            .foregroundColor(.gray)
                        Text("These shortcuts also work on Apple Watch for hands-free access.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "homepod.fill")
                            .foregroundColor(.gray)
                        Text("Use Siri on HomePod to get OCCC info before you leave home.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(12)

                // Open Shortcuts App Button
                Button {
                    if let url = URL(string: "shortcuts://") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack {
                        Image(systemName: "square.grid.2x2.fill")
                        Text("Open Shortcuts App")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.purple)
                    .cornerRadius(12)
                }

                Spacer(minLength: 20)
            }
            .padding()
        }
        .navigationTitle("Siri Shortcuts")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ShortcutCard: View {
    let icon: String
    let title: String
    let phrases: [String]
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(.occcCoral)
                    .frame(width: 30)

                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }

            VStack(alignment: .leading, spacing: 4) {
                ForEach(phrases, id: \.self) { phrase in
                    Text(phrase)
                        .font(.caption)
                        .foregroundColor(.purple)
                        .italic()
                }
            }

            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct SetupStep: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(Color.occcCoral)
                .clipShape(Circle())

            Text(text)
                .font(.subheadline)
        }
    }
}
