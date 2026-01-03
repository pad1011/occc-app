import Foundation

struct Route: Identifiable, Sendable {
    let id = UUID()
    let steps: [RouteStep]
    let totalDistance: Double // in meters
    let estimatedTime: TimeInterval // in seconds
    let isAccessible: Bool

    var formattedDistance: String {
        if totalDistance < 1000 {
            return String(format: "%.0f ft", totalDistance * 3.28084)
        } else {
            return String(format: "%.1f mi", totalDistance * 0.000621371)
        }
    }

    var formattedTime: String {
        let minutes = Int(estimatedTime / 60)
        if minutes < 1 {
            return "< 1 min"
        } else if minutes == 1 {
            return "1 min"
        } else {
            return "\(minutes) mins"
        }
    }
}

struct RouteStep: Identifiable, Sendable {
    let id = UUID()
    let instruction: String
    let direction: Direction
    let distance: Double
    let floor: FloorLevel?
    let coordinate: Coordinate
    let stepType: StepType

    var iconName: String {
        switch direction {
        case .straight: return "arrow.up"
        case .left: return "arrow.turn.up.left"
        case .right: return "arrow.turn.up.right"
        case .slightLeft: return "arrow.up.left"
        case .slightRight: return "arrow.up.right"
        case .uTurn: return "arrow.uturn.down"
        case .arrive: return "mappin.circle.fill"
        case .depart: return "location.fill"
        }
    }
}

enum Direction: String, Codable, Sendable {
    case straight
    case left
    case right
    case slightLeft
    case slightRight
    case uTurn
    case arrive
    case depart

    var displayText: String {
        switch self {
        case .straight: return "Continue straight"
        case .left: return "Turn left"
        case .right: return "Turn right"
        case .slightLeft: return "Bear left"
        case .slightRight: return "Bear right"
        case .uTurn: return "Make a U-turn"
        case .arrive: return "Arrive at"
        case .depart: return "Start from"
        }
    }
}

enum StepType: String, Codable, Sendable {
    case walk
    case elevator
    case escalator
    case stairs
    case entrance

    var displayText: String {
        switch self {
        case .walk: return "Walk"
        case .elevator: return "Take elevator"
        case .escalator: return "Take escalator"
        case .stairs: return "Take stairs"
        case .entrance: return "Enter through"
        }
    }
}

// MARK: - Route Options
struct RouteOptions: Sendable {
    var preferAccessible: Bool = false
    var avoidStairs: Bool = false
    var avoidEscalators: Bool = false
    var avoidOutdoors: Bool = false

    static let `default` = RouteOptions()

    static let accessible = RouteOptions(
        preferAccessible: true,
        avoidStairs: true,
        avoidEscalators: true
    )
}
