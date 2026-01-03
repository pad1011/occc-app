import Foundation
@testable import OCCC

// MARK: - Mock Event Repository
class MockEventRepository: EventRepositoryProtocol {
    var mockEvents: [Event] = MockEventRepository.defaultMockEvents
    var shouldFail = false
    var errorToThrow: Error = APIError.noData

    static let defaultMockEvents: [Event] = [
        Event(
            id: "1",
            title: "Surf Expo January 2026",
            description: "The premier watersports and beach lifestyle marketplace.",
            startDate: Calendar.current.date(from: DateComponents(year: 2026, month: 1, day: 8, hour: 9)) ?? Date(),
            endDate: Calendar.current.date(from: DateComponents(year: 2026, month: 1, day: 10, hour: 17)) ?? Date(),
            location: EventLocation(building: .west, roomCode: "Halls WA-WD", displayName: "West Building - Halls WA-WD"),
            imageURL: URL(string: "https://surfexpo.com/wp-content/uploads/2023/04/SE_logo_Horiz_Primary_Desktop.png"),
            websiteURL: URL(string: "https://surfexpo.com"),
            categories: ["Trade Show", "Lifestyle"],
            isFeatured: true
        ),
        Event(
            id: "2",
            title: "IAAPA Expo 2026",
            description: "The global attractions industry's premier event.",
            startDate: Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 16, hour: 10)) ?? Date(),
            endDate: Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 20, hour: 18)) ?? Date(),
            location: EventLocation(building: .north, roomCode: "Halls NA-NB", displayName: "North/South Building - Halls NA-NB"),
            imageURL: nil,
            websiteURL: URL(string: "https://iaapa.org"),
            categories: ["Entertainment", "Trade Show"],
            isFeatured: true
        ),
        Event(
            id: "3",
            title: "Orlando Boat Show",
            description: "Central Florida's premier boat show.",
            startDate: Calendar.current.date(from: DateComponents(year: 2026, month: 8, day: 21, hour: 10)) ?? Date(),
            endDate: Calendar.current.date(from: DateComponents(year: 2026, month: 8, day: 23, hour: 17)) ?? Date(),
            location: EventLocation(building: .west, roomCode: "Hall WC", displayName: "West Building - Hall WC"),
            imageURL: nil,
            websiteURL: URL(string: "https://orlandoboatshow.com"),
            categories: ["Consumer Show", "Sports"],
            isFeatured: false
        ),
        Event(
            id: "4",
            title: "Megacon Orlando 2026",
            description: "The largest comics, sci-fi, horror, anime, and gaming event in Florida.",
            startDate: Calendar.current.date(from: DateComponents(year: 2026, month: 2, day: 5, hour: 10)) ?? Date(),
            endDate: Calendar.current.date(from: DateComponents(year: 2026, month: 2, day: 8, hour: 17)) ?? Date(),
            location: EventLocation(building: .west, roomCode: "Halls WA-WD", displayName: "West Building"),
            imageURL: nil,
            websiteURL: URL(string: "https://fanexpohq.com/megaconorlando/"),
            categories: ["Convention", "Entertainment"],
            isFeatured: false
        )
    ]

    func fetchEvents(dateRange: DateRange, categories: [String]?) async throws -> [Event] {
        if shouldFail { throw errorToThrow }
        return mockEvents
    }

    func getEvent(id: String) async throws -> Event {
        if shouldFail { throw errorToThrow }
        guard let event = mockEvents.first(where: { $0.id == id }) else {
            throw APIError.noData
        }
        return event
    }

    func searchEvents(query: String) async throws -> [Event] {
        if shouldFail { throw errorToThrow }
        if query.isEmpty { return mockEvents }
        return mockEvents.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    func getFeaturedEvents() async throws -> [Event] {
        if shouldFail { throw errorToThrow }
        return mockEvents.filter { $0.isFeatured }
    }
}

// MARK: - Mock POI Repository
class MockPOIRepository: POIRepositoryProtocol {
    var mockPOIs: [POI] = MockPOIRepository.defaultMockPOIs
    var shouldFail = false
    var errorToThrow: Error = APIError.noData
    var favorites: [POI] = []

    static let defaultMockPOIs: [POI] = [
        POI(
            id: "valencia",
            name: "Valencia Ballroom",
            roomCode: "W415",
            description: "A grand ballroom for major plenary sessions and elegant banquets.",
            type: .room,
            location: POILocation(building: .west, floor: .w4, coordinate: Coordinate(x: 100, y: 100, floor: 4)),
            amenities: [.wifi, .wheelchair],
            isAccessible: true
        ),
        POI(
            id: "chapin",
            name: "Linda W. Chapin Theater",
            roomCode: "W320",
            description: "97,000-square-foot multi-purpose theater with 2,643 seats.",
            type: .room,
            location: POILocation(building: .west, floor: .w3, coordinate: Coordinate(x: 150, y: 200, floor: 3)),
            amenities: [.wifi, .wheelchair, .hearingLoop],
            isAccessible: true
        ),
        POI(
            id: "garysain",
            name: "Gary Sain Café",
            roomCode: nil,
            description: "Full-service dining offering a wide variety of fresh concepts.",
            type: .restaurant,
            location: POILocation(building: .west, floor: .w2, coordinate: Coordinate(x: 200, y: 300, floor: 2)),
            amenities: [.wifi, .wheelchair],
            isAccessible: true
        ),
        POI(
            id: "w312",
            name: "Meeting Room W312",
            roomCode: "W312",
            description: "Versatile meeting room equipped for presentations and breakout sessions.",
            type: .room,
            location: POILocation(building: .west, floor: .w3, coordinate: Coordinate(x: 120, y: 250, floor: 3)),
            amenities: [.wifi, .wheelchair],
            isAccessible: true
        ),
        POI(
            id: "med1",
            name: "First Aid - Med 1",
            roomCode: "W240",
            description: "Primary first aid station in the West Building.",
            type: .firstAid,
            location: POILocation(building: .west, floor: .w2, coordinate: Coordinate(x: 300, y: 150, floor: 2)),
            amenities: [.wheelchair],
            isAccessible: true
        ),
        POI(
            id: "atm_lobby",
            name: "ATM - West Lobby",
            roomCode: nil,
            description: "Cash dispenser located in the main West Concourse lobby.",
            type: .atm,
            location: POILocation(building: .west, floor: .w2, coordinate: Coordinate(x: 50, y: 400, floor: 2)),
            amenities: [],
            isAccessible: true
        )
    ]

    func getAllPOIs() async throws -> [POI] {
        if shouldFail { throw errorToThrow }
        return mockPOIs
    }

    func getPOIs(type: POIType) async throws -> [POI] {
        if shouldFail { throw errorToThrow }
        return mockPOIs.filter { $0.type == type }
    }

    func getPOIs(building: Building, floor: FloorLevel?) async throws -> [POI] {
        if shouldFail { throw errorToThrow }
        return mockPOIs.filter { poi in
            if let floor = floor {
                return poi.location.building == building && poi.location.floor == floor
            }
            return poi.location.building == building
        }
    }

    func searchPOIs(query: String) async throws -> [POI] {
        if shouldFail { throw errorToThrow }
        if query.isEmpty { return [] }
        return mockPOIs.filter { $0.searchableText.contains(query.lowercased()) }
    }

    func getPOI(id: String) async throws -> POI? {
        if shouldFail { throw errorToThrow }
        return mockPOIs.first { $0.id == id }
    }

    func getFavorites() async -> [POI] {
        return favorites
    }

    func addFavorite(_ poi: POI) async {
        if !favorites.contains(where: { $0.id == poi.id }) {
            favorites.append(poi)
        }
    }

    func removeFavorite(_ poi: POI) async {
        favorites.removeAll { $0.id == poi.id }
    }

    func isFavorite(_ poi: POI) async -> Bool {
        return favorites.contains { $0.id == poi.id }
    }
}
