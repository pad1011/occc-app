import Foundation

// MARK: - Event Repository Protocol
protocol EventRepositoryProtocol {
    func fetchEvents(dateRange: DateRange, categories: [String]?) async throws -> [Event]
    func getEvent(id: String) async throws -> Event
    func searchEvents(query: String) async throws -> [Event]
    func getFeaturedEvents() async throws -> [Event]
}

struct DateRange {
    let start: Date
    let end: Date

    static var thisWeek: DateRange {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .day, value: 7, to: start) ?? start.addingTimeInterval(7 * 24 * 60 * 60)
        return DateRange(start: start, end: end)
    }

    static var thisMonth: DateRange {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.date(byAdding: .month, value: 1, to: start) ?? start.addingTimeInterval(30 * 24 * 60 * 60)
        return DateRange(start: start, end: end)
    }
}

// MARK: - POI Repository Protocol
protocol POIRepositoryProtocol {
    func getAllPOIs() async throws -> [POI]
    func getPOIs(type: POIType) async throws -> [POI]
    func getPOIs(building: Building, floor: FloorLevel?) async throws -> [POI]
    func searchPOIs(query: String) async throws -> [POI]
    func getPOI(id: String) async throws -> POI?

    func getFavorites() async -> [POI]
    func addFavorite(_ poi: POI) async
    func removeFavorite(_ poi: POI) async
    func isFavorite(_ poi: POI) async -> Bool
}

// MARK: - Map Repository Protocol
protocol MapRepositoryProtocol {
    func getCampusMap() async throws -> CampusMap
    func getFloorMap(building: Building, floor: FloorLevel) async throws -> FloorMap
    func getAllFloorMaps() async throws -> [FloorMap]

    func isMapDownloaded(building: Building) -> Bool
    func downloadMap(building: Building) async throws
    func deleteDownloadedMap(building: Building) async throws
    func getDownloadedMapsSize() -> Int64
}

// MARK: - Map Models
struct CampusMap: Codable {
    let bounds: MapBounds
    let buildings: [BuildingOutline]
    let roads: [RoadPath]
    let parkingLots: [ParkingLot]
    let outdoorPOIs: [POI]
}

struct MapBounds: Codable {
    let minX: Double
    let minY: Double
    let maxX: Double
    let maxY: Double

    var width: Double { maxX - minX }
    var height: Double { maxY - minY }
}

struct BuildingOutline: Codable, Identifiable {
    let id: String
    let building: Building
    let polygon: [Coordinate]
    let labelPosition: Coordinate
}

struct RoadPath: Codable, Identifiable {
    let id: String
    let name: String
    let path: [Coordinate]
}

struct ParkingLot: Codable, Identifiable {
    let id: String
    let name: String
    let polygon: [Coordinate]
    let entranceCoordinate: Coordinate
    let hasEVCharging: Bool
}

struct FloorMap: Codable, Identifiable {
    let id: String
    let building: Building
    let floor: FloorLevel
    let bounds: MapBounds
    let rooms: [RoomPolygon]
    let hallways: [HallwayPath]
    let pois: [POI]
    let navigationNodes: [NavigationNode]
    let navigationEdges: [NavigationEdge]
}

struct RoomPolygon: Codable, Identifiable {
    let id: String
    let roomCode: String
    let name: String
    let polygon: [Coordinate]
    let labelPosition: Coordinate
}

struct HallwayPath: Codable, Identifiable {
    let id: String
    let polygon: [Coordinate]
}

struct NavigationNode: Codable, Identifiable {
    let id: String
    let coordinate: Coordinate
    let isAccessible: Bool
    let connectedPOIId: String?
}

struct NavigationEdge: Codable, Identifiable {
    let id: String
    let fromNodeId: String
    let toNodeId: String
    let distance: Double
    let isAccessible: Bool
    let edgeType: EdgeType

    enum EdgeType: String, Codable {
        case walk
        case elevator
        case escalator
        case stairs
    }
}

// MARK: - API Client Protocol
protocol APIClientProtocol {
    func request<T: Codable>(_ endpoint: Endpoint) async throws -> T
}

protocol Endpoint {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var queryItems: [URLQueryItem]? { get }
    var body: Data? { get }
    var cacheKey: String { get }
    var cacheExpiration: TimeInterval { get }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

// MARK: - Cache Service Protocol
protocol CacheServiceProtocol {
    func get<T: Decodable>(key: String) -> T?
    func set<T: Encodable>(_ value: T, key: String, expiration: TimeInterval)
    func remove(key: String)
    func clearAll()
}

// MARK: - Location Service Protocol
protocol LocationServiceProtocol {
    var currentLocation: AsyncStream<IndoorLocation> { get }
    var authorizationStatus: LocationAuthorizationStatus { get }

    func requestAuthorization() async -> Bool
    func startTracking()
    func stopTracking()
}

struct IndoorLocation {
    let coordinate: Coordinate
    let floor: FloorLevel?
    let accuracy: Double
    let timestamp: Date
}

enum LocationAuthorizationStatus {
    case notDetermined
    case restricted
    case denied
    case authorizedWhenInUse
    case authorizedAlways
}
