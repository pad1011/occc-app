import Foundation

struct POI: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let roomCode: String?
    let description: String?
    let type: POIType
    let location: POILocation
    let amenities: [Amenity]
    let isAccessible: Bool

    var displayTitle: String {
        if let roomCode = roomCode {
            return "\(name) (\(roomCode))"
        }
        return name
    }

    var searchableText: String {
        [name, roomCode, description].compactMap { $0 }.joined(separator: " ").lowercased()
    }
}

struct POILocation: Codable, Hashable, Sendable {
    let building: Building
    let floor: FloorLevel
    let coordinate: Coordinate
}

struct Coordinate: Codable, Hashable, Sendable {
    let x: Double
    let y: Double
    let floor: Int

    static let zero = Coordinate(x: 0, y: 0, floor: 0)
}

enum POIType: String, Codable, CaseIterable, Sendable {
    case room = "room"
    case exhibitHall = "exhibit_hall"
    case restroom = "restroom"
    case restroomAccessible = "restroom_accessible"
    case restroomFamily = "restroom_family"
    case foodCourt = "food_court"
    case restaurant = "restaurant"
    case atm = "atm"
    case elevator = "elevator"
    case escalator = "escalator"
    case stairs = "stairs"
    case entrance = "entrance"
    case parking = "parking"
    case evCharging = "ev_charging"
    case firstAid = "first_aid"
    case information = "information"
    case businessCenter = "business_center"
    case wellnessRoom = "wellness_room"

    var displayName: String {
        switch self {
        case .room: return "Meeting Room"
        case .exhibitHall: return "Exhibit Hall"
        case .restroom: return "Restroom"
        case .restroomAccessible: return "Accessible Restroom"
        case .restroomFamily: return "Family Restroom"
        case .foodCourt: return "Food Court"
        case .restaurant: return "Restaurant"
        case .atm: return "ATM"
        case .elevator: return "Elevator"
        case .escalator: return "Escalator"
        case .stairs: return "Stairs"
        case .entrance: return "Entrance"
        case .parking: return "Parking"
        case .evCharging: return "EV Charging"
        case .firstAid: return "First Aid"
        case .information: return "Information"
        case .businessCenter: return "Business Center"
        case .wellnessRoom: return "Wellness Room"
        }
    }

    var iconName: String {
        switch self {
        case .room: return "door.left.hand.closed"
        case .exhibitHall: return "building.2"
        case .restroom, .restroomAccessible, .restroomFamily: return "figure.stand"
        case .foodCourt, .restaurant: return "fork.knife"
        case .atm: return "banknote"
        case .elevator: return "arrow.up.arrow.down"
        case .escalator: return "stairs"
        case .stairs: return "figure.stairs"
        case .entrance: return "door.left.hand.open"
        case .parking: return "car.fill"
        case .evCharging: return "bolt.car.fill"
        case .firstAid: return "cross.case.fill"
        case .information: return "info.circle.fill"
        case .businessCenter: return "printer.fill"
        case .wellnessRoom: return "heart.fill"
        }
    }

    var category: POICategory {
        switch self {
        case .room, .exhibitHall: return .spaces
        case .restroom, .restroomAccessible, .restroomFamily: return .restrooms
        case .foodCourt, .restaurant: return .dining
        case .atm, .businessCenter: return .services
        case .elevator, .escalator, .stairs: return .navigation
        case .entrance, .parking, .evCharging: return .transportation
        case .firstAid, .information, .wellnessRoom: return .assistance
        }
    }
}

enum POICategory: String, CaseIterable, Sendable {
    case spaces = "Spaces"
    case restrooms = "Restrooms"
    case dining = "Dining"
    case services = "Services"
    case navigation = "Navigation"
    case transportation = "Transportation"
    case assistance = "Assistance"

    var iconName: String {
        switch self {
        case .spaces: return "building.2"
        case .restrooms: return "figure.stand"
        case .dining: return "fork.knife"
        case .services: return "briefcase"
        case .navigation: return "arrow.up.arrow.down"
        case .transportation: return "car.fill"
        case .assistance: return "questionmark.circle"
        }
    }
}

enum Amenity: String, Codable, CaseIterable, Sendable {
    case wifi = "wifi"
    case wheelchair = "wheelchair"
    case hearingLoop = "hearing_loop"
    case babyChanging = "baby_changing"
    case waterFountain = "water_fountain"
    case phoneCharging = "phone_charging"

    var displayName: String {
        switch self {
        case .wifi: return "Wi-Fi"
        case .wheelchair: return "Wheelchair Accessible"
        case .hearingLoop: return "Hearing Loop"
        case .babyChanging: return "Baby Changing"
        case .waterFountain: return "Water Fountain"
        case .phoneCharging: return "Phone Charging"
        }
    }

    var iconName: String {
        switch self {
        case .wifi: return "wifi"
        case .wheelchair: return "figure.roll"
        case .hearingLoop: return "ear"
        case .babyChanging: return "figure.and.child.holdinghands"
        case .waterFountain: return "drop.fill"
        case .phoneCharging: return "battery.100.bolt"
        }
    }
}
