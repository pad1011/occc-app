import Foundation

struct OCCCAlert: Identifiable, Codable {
    let id: String
    let title: String
    let message: String
    let type: AlertType
    let priority: AlertPriority
    let createdAt: Date
    let expiresAt: Date?
    let actionURL: URL?

    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
}

enum AlertType: String, Codable {
    case emergency
    case warning
    case info
    case maintenance

    var iconName: String {
        switch self {
        case .emergency: return "exclamationmark.triangle.fill"
        case .warning: return "exclamationmark.circle.fill"
        case .info: return "info.circle.fill"
        case .maintenance: return "wrench.fill"
        }
    }
}

enum AlertPriority: Int, Codable, Comparable {
    case low = 0
    case medium = 1
    case high = 2
    case critical = 3

    static func < (lhs: AlertPriority, rhs: AlertPriority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
