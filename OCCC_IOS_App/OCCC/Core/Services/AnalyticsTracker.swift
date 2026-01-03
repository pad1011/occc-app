import Foundation

@MainActor
protocol AnalyticsTracking {
    func track(event: AnalyticsEvent)
}

enum AnalyticsEvent {
    case screenView(name: String)
    case tap(name: String, properties: [String: String] = [:])
    case search(query: String)
    case error(name: String, message: String)

    var name: String {
        switch self {
        case .screenView(let name):
            return "screen_view_\(name)"
        case .tap(let name, _):
            return "tap_\(name)"
        case .search:
            return "search"
        case .error(let name, _):
            return "error_\(name)"
        }
    }

    var properties: [String: String] {
        switch self {
        case .screenView(let name):
            return ["screen": name]
        case .tap(_, let properties):
            return properties
        case .search(let query):
            return ["query": query]
        case .error(_, let message):
            return ["message": message]
        }
    }
}

@MainActor
final class AnalyticsTracker: AnalyticsTracking, ObservableObject {
    static let shared = AnalyticsTracker()

    func track(event: AnalyticsEvent) {
        // Stub for demo; wire to analytics SDK during backend integration.
        #if DEBUG
        print("[Analytics] \(event.name): \(event.properties)")
        #endif
    }
}
