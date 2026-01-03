import Foundation

struct Event: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: String
    let description: String?
    let startDate: Date
    let endDate: Date
    let location: EventLocation
    let imageURL: URL?
    let websiteURL: URL?
    let categories: [String]
    let isFeatured: Bool

    var dateRange: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        if Calendar.current.isDate(startDate, inSameDayAs: endDate) {
            return formatter.string(from: startDate)
        } else {
            return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
        }
    }

    var timeRange: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
}

struct EventLocation: Codable, Hashable, Sendable {
    let building: Building
    let roomCode: String?
    let displayName: String
}

enum Building: String, Codable, CaseIterable, Sendable {
    case west = "West"
    case north = "North"
    case south = "South"
    case campus = "Campus"

    var displayName: String {
        switch self {
        case .west: return "West Building"
        case .north: return "North Concourse"
        case .south: return "South Concourse"
        case .campus: return "OCCC Campus"
        }
    }

    var floors: [FloorLevel] {
        switch self {
        case .west: return [.w1, .w2, .w3, .w4]
        case .north: return [.n1, .n2, .n3]
        case .south: return [.s1, .s2]
        case .campus: return []
        }
    }
}

enum FloorLevel: String, Codable, CaseIterable, Sendable {
    case n1 = "N1"
    case n2 = "N2"
    case n3 = "N3"
    case s1 = "S1"
    case s2 = "S2"
    case w1 = "W1"
    case w2 = "W2"
    case w3 = "W3"
    case w4 = "W4"

    var displayName: String {
        switch self {
        case .n1: return "North Level 1"
        case .n2: return "North Level 2"
        case .n3: return "North Level 3"
        case .s1: return "South Level 1"
        case .s2: return "South Level 2"
        case .w1: return "West Level 1"
        case .w2: return "West Level 2"
        case .w3: return "West Level 3"
        case .w4: return "West Level 4"
        }
    }

    var building: Building {
        switch self {
        case .n1, .n2, .n3: return .north
        case .s1, .s2: return .south
        case .w1, .w2, .w3, .w4: return .west
        }
    }
}
