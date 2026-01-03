import SwiftUI

// MARK: - Deep Link Manager
/// Manages Universal Links and custom URL schemes for the OCCC app.
/// Handles deep linking to events, maps, services, and other app sections.
@MainActor
class DeepLinkManager: ObservableObject {
    static let shared = DeepLinkManager()

    /// The pending deep link destination to navigate to
    @Published var pendingDestination: DeepLinkDestination?

    /// Whether a deep link is being processed
    @Published var isProcessing: Bool = false

    private init() {}

    // MARK: - URL Handling

    /// Handles incoming URLs from Universal Links or custom URL schemes
    /// - Parameter url: The URL to handle
    /// - Returns: True if the URL was handled, false otherwise
    @discardableResult
    func handleURL(_ url: URL) -> Bool {
        isProcessing = true
        defer { isProcessing = false }

        print("DeepLinkManager: Handling URL - \(url.absoluteString)")

        // Handle Universal Links (https://occc.net/app/...)
        if let host = url.host, AppEnvironment.universalLinkHosts.contains(host) {
            return handleUniversalLink(url)
        }

        // Handle custom URL scheme (occc://...)
        if url.scheme == "occc" {
            return handleCustomScheme(url)
        }

        return false
    }

    // MARK: - Universal Links

    /// Handles Universal Links from occc.net domain
    private func handleUniversalLink(_ url: URL) -> Bool {
        let pathComponents = url.pathComponents.filter { $0 != "/" }

        // Expected format: https://occc.net/app/{section}/{id}
        // or: https://occc.net/app/{section}
        guard pathComponents.first == "app", pathComponents.count >= 2 else {
            // Not an app deep link, let Safari handle it
            return false
        }

        let section = pathComponents[1].lowercased()
        let identifier = pathComponents.count > 2 ? pathComponents[2] : nil

        return handleDeepLink(section: section, identifier: identifier, queryItems: URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
    }

    // MARK: - Custom URL Scheme

    /// Handles custom URL scheme (occc://)
    private func handleCustomScheme(_ url: URL) -> Bool {
        // Expected format: occc://{section}/{id}?{params}
        // e.g., occc://event/abc123
        // e.g., occc://map?poi=restroom
        // e.g., occc://services/parking

        guard let host = url.host else { return false }

        let section = host.lowercased()
        let identifier = url.pathComponents.filter { $0 != "/" }.first

        return handleDeepLink(section: section, identifier: identifier, queryItems: URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
    }

    // MARK: - Deep Link Processing

    /// Processes the deep link and sets the destination
    private func handleDeepLink(section: String, identifier: String?, queryItems: [URLQueryItem]?) -> Bool {
        let params = queryItems?.reduce(into: [String: String]()) { dict, item in
            dict[item.name] = item.value
        } ?? [:]

        switch section {
        case "event", "events":
            if let eventId = identifier {
                pendingDestination = .event(id: eventId)
            } else {
                pendingDestination = .events
            }
            return true

        case "map":
            if let poiId = identifier ?? params["poi"] {
                pendingDestination = .mapPOI(id: poiId)
            } else if let search = params["search"] {
                pendingDestination = .mapSearch(query: search)
            } else {
                pendingDestination = .map
            }
            return true

        case "service", "services":
            if let serviceId = identifier {
                pendingDestination = .service(id: serviceId)
            } else {
                pendingDestination = .services
            }
            return true

        case "parking":
            pendingDestination = .service(id: "parking")
            return true

        case "dining", "food":
            pendingDestination = .service(id: "dining")
            return true

        case "chat", "sunny":
            pendingDestination = .chat
            return true

        case "notifications":
            pendingDestination = .notifications
            return true

        case "settings":
            pendingDestination = .settings
            return true

        case "home":
            pendingDestination = .home
            return true

        default:
            print("DeepLinkManager: Unknown section - \(section)")
            return false
        }
    }

    // MARK: - Navigation

    /// Navigates to the pending destination using the provided app state
    func navigateToPendingDestination(appState: AppState) {
        guard let destination = pendingDestination else { return }

        HapticManager.shared.buttonTap()

        switch destination {
        case .home:
            appState.selectedTab = .home

        case .events:
            appState.selectedTab = .events

        case .event(let id):
            appState.selectedTab = .events
            // Post notification for EventsView to handle
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                NotificationCenter.default.post(
                    name: NSNotification.Name("showEventDetail"),
                    object: nil,
                    userInfo: ["eventId": id]
                )
            }

        case .map:
            appState.selectedTab = .map

        case .mapPOI(let id):
            guard appState.isFloorPlansEnabled else {
                appState.showFeatureUnavailable(
                    title: "Indoor map details unavailable",
                    message: "POI details are disabled for this release. Use the interactive map to browse locations."
                )
                pendingDestination = nil
                return
            }
            appState.selectedTab = .map
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                NotificationCenter.default.post(
                    name: NSNotification.Name("showMapPOI"),
                    object: nil,
                    userInfo: ["poiId": id]
                )
            }

        case .mapSearch(let query):
            guard appState.isFloorPlansEnabled else {
                appState.showFeatureUnavailable(
                    title: "Indoor map search unavailable",
                    message: "Map search is disabled for this release. Use the interactive map to browse locations."
                )
                pendingDestination = nil
                return
            }
            appState.selectedTab = .map
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                NotificationCenter.default.post(
                    name: NSNotification.Name("mapSearch"),
                    object: nil,
                    userInfo: ["query": query]
                )
            }

        case .services:
            appState.selectedTab = .services

        case .service(let id):
            if let serviceDestination = AppState.ServicesDestination(rawValue: id) {
                appState.navigateToService(serviceDestination)
            } else {
                appState.selectedTab = .services
            }

        case .chat:
            guard appState.isChatEnabled else {
                appState.showFeatureUnavailable(
                    title: "Chat unavailable",
                    message: "Sunny chat is disabled for this release."
                )
                pendingDestination = nil
                return
            }
            // Post notification to open chat
            NotificationCenter.default.post(
                name: NSNotification.Name("openChat"),
                object: nil
            )

        case .notifications:
            NotificationCenter.default.post(
                name: NSNotification.Name("openNotifications"),
                object: nil
            )

        case .settings:
            appState.selectedTab = .more
        }

        // Clear pending destination after navigation
        pendingDestination = nil
    }

    /// Clears the pending destination without navigating
    func clearPendingDestination() {
        pendingDestination = nil
    }
}

// MARK: - Deep Link Destination
enum DeepLinkDestination: Equatable {
    case home
    case events
    case event(id: String)
    case map
    case mapPOI(id: String)
    case mapSearch(query: String)
    case services
    case service(id: String)
    case chat
    case notifications
    case settings
}

// MARK: - URL Generation for Sharing
extension DeepLinkManager {
    /// Base URL for Universal Links
    static var baseURL: String {
        AppEnvironment.deepLinkBaseURL.absoluteString
    }

    /// Generates a shareable Universal Link for an event
    static func eventURL(eventId: String) -> URL? {
        URL(string: "\(baseURL)/event/\(eventId)")
    }

    /// Generates a shareable Universal Link for a map location
    static func mapURL(poiId: String? = nil) -> URL? {
        if let poiId = poiId {
            return URL(string: "\(baseURL)/map/\(poiId)")
        }
        return URL(string: "\(baseURL)/map")
    }

    /// Generates a shareable Universal Link for a service
    static func serviceURL(serviceId: String) -> URL? {
        URL(string: "\(baseURL)/services/\(serviceId)")
    }

    /// Generates a custom URL scheme link
    static func customSchemeURL(path: String) -> URL? {
        URL(string: "occc://\(path)")
    }
}

// MARK: - Share Sheet Helper
struct ShareableLink {
    let title: String
    let url: URL
    let description: String?

    /// Creates share items for UIActivityViewController
    var activityItems: [Any] {
        var items: [Any] = []

        if let description = description {
            items.append("\(title)\n\(description)\n\(url.absoluteString)")
        } else {
            items.append("\(title)\n\(url.absoluteString)")
        }

        items.append(url)
        return items
    }
}

// MARK: - SwiftUI Share Button
struct DeepLinkShareButton: View {
    let title: String
    let url: URL
    let description: String?

    @State private var showShareSheet = false

    init(title: String, url: URL, description: String? = nil) {
        self.title = title
        self.url = url
        self.description = description
    }

    var body: some View {
        Button {
            HapticManager.shared.buttonTap()
            showShareSheet = true
        } label: {
            Image(systemName: "square.and.arrow.up")
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: ShareableLink(title: title, url: url, description: description).activityItems)
        }
    }
}

// MARK: - UIKit Share Sheet Wrapper
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
