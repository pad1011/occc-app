import Foundation

// MARK: - Event Repository Protocol
protocol EventRepositoryProtocol: Sendable {
    func fetchEvents(dateRange: DateRange, categories: [String]?) async throws -> [Event]
    func getEvent(id: String) async throws -> Event
    func searchEvents(query: String) async throws -> [Event]
    func getFeaturedEvents() async throws -> [Event]
}

struct DateRange: Sendable {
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
protocol POIRepositoryProtocol: Sendable {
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
protocol MapRepositoryProtocol: Sendable {
    func getCampusMap() async throws -> CampusMap
    func getFloorMap(building: Building, floor: FloorLevel) async throws -> FloorMap
    func getAllFloorMaps() async throws -> [FloorMap]

    func isMapDownloaded(building: Building) async -> Bool
    func downloadMap(building: Building) async throws
    func deleteDownloadedMap(building: Building) async throws
    func getDownloadedMapsSize() async -> Int64
}

// MARK: - Alerts Repository Protocol
protocol AlertRepositoryProtocol: Sendable {
    func fetchAlerts() async throws -> [OCCCAlert]
}

// MARK: - Weather Repository Protocol
protocol WeatherRepositoryProtocol: Sendable {
    func fetchWeather() async throws -> WeatherResponse
}

// MARK: - Emergency Repository Protocol
protocol EmergencyRepositoryProtocol: Sendable {
    func fetchStatus() async throws -> EmergencyStatus
    func fetchResources() async throws -> [EmergencyResource]
}

// MARK: - Chat Repository Protocol
protocol ChatRepositoryProtocol: Sendable {
    func sendMessage(_ request: ChatRequest) async throws -> ChatResponse
}

// MARK: - Categories Repository Protocol
protocol CategoryRepositoryProtocol: Sendable {
    func fetchCategories() async throws -> [ReportCategory]
}

// MARK: - Reports Repository Protocol
protocol ReportRepositoryProtocol: Sendable {
    func createReport(_ request: ReportCreateRequest, idempotencyKey: String) async throws -> ReportCreateResponse
    func uploadPhoto(reportId: String, photo: ReportPhotoUpload, idempotencyKey: String) async throws
}

// MARK: - User Repository Protocol
protocol UserRepositoryProtocol: Sendable {
    func fetchCurrentUser() async throws -> OCCCUser
}

// MARK: - Map Models
struct CampusMap: Codable, Sendable {
    let bounds: MapBounds
    let buildings: [BuildingOutline]
    let roads: [RoadPath]
    let parkingLots: [ParkingLot]
    let outdoorPOIs: [POI]
}

struct MapBounds: Codable, Sendable {
    let minX: Double
    let minY: Double
    let maxX: Double
    let maxY: Double

    var width: Double { maxX - minX }
    var height: Double { maxY - minY }
}

struct BuildingOutline: Codable, Identifiable, Sendable {
    let id: String
    let building: Building
    let polygon: [Coordinate]
    let labelPosition: Coordinate
}

struct RoadPath: Codable, Identifiable, Sendable {
    let id: String
    let name: String
    let path: [Coordinate]
}

struct ParkingLot: Codable, Identifiable, Sendable {
    let id: String
    let name: String
    let polygon: [Coordinate]
    let entranceCoordinate: Coordinate
    let hasEVCharging: Bool
}

struct FloorMap: Codable, Identifiable, Sendable {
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

struct RoomPolygon: Codable, Identifiable, Sendable {
    let id: String
    let roomCode: String
    let name: String
    let polygon: [Coordinate]
    let labelPosition: Coordinate
}

struct HallwayPath: Codable, Identifiable, Sendable {
    let id: String
    let polygon: [Coordinate]
}

struct NavigationNode: Codable, Identifiable, Sendable {
    let id: String
    let coordinate: Coordinate
    let isAccessible: Bool
    let connectedPOIId: String?
}

struct NavigationEdge: Codable, Identifiable, Sendable {
    let id: String
    let fromNodeId: String
    let toNodeId: String
    let distance: Double
    let isAccessible: Bool
    let edgeType: EdgeType

    enum EdgeType: String, Codable, Sendable {
        case walk
        case elevator
        case escalator
        case stairs
    }
}

// MARK: - API Client Protocol
protocol APIClientProtocol: Sendable {
    func request<T: Codable & Sendable>(_ endpoint: Endpoint) async throws -> T
    func request<T: Codable & Sendable>(_ endpoint: Endpoint, idempotencyKey: String) async throws -> T
}

extension APIClientProtocol {
    func request<T: Codable & Sendable>(_ endpoint: Endpoint, idempotencyKey: String) async throws -> T {
        try await request(endpoint)
    }
}

protocol Endpoint: Sendable {
    var baseURL: URL { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var queryItems: [URLQueryItem]? { get }
    var body: Data? { get }
    var cacheKey: String { get }
    var cacheExpiration: TimeInterval { get }
}

enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

// MARK: - Cache Service Protocol
protocol CacheServiceProtocol: Sendable {
    func get<T: Decodable & Sendable>(key: String) async -> T?
    func set<T: Encodable & Sendable>(_ value: T, key: String, expiration: TimeInterval) async
    func remove(key: String) async
    func clearAll() async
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
