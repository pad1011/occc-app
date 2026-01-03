import Foundation

struct EmergencyStatus: Codable, Sendable {
    let active: Bool
    let level: EmergencyLevel?
    let title: String?
    let message: String?
    let updatedAt: Date?
}

enum EmergencyLevel: String, Codable, Sendable {
    case info
    case warning
    case critical
}

struct EmergencyResource: Identifiable, Codable, Sendable {
    let id: String
    let title: String
    let description: String?
    let phone: String?
    let url: String?
}
