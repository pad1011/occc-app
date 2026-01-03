import Foundation

// MARK: - Event Repository Implementation
actor EventRepository: EventRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let cacheService: CacheServiceProtocol
    private let networkMonitor: NetworkMonitor

    // Cache keys for persistent storage
    private enum CacheKeys {
        static func events(dateRange: DateRange) -> String {
            "cached_events_\(dateRange.start.timeIntervalSince1970)_\(dateRange.end.timeIntervalSince1970)"
        }
        static func event(id: String) -> String { "cached_event_\(id)" }
        static let featuredEvents = "cached_featured_events"
        static func searchResults(query: String) -> String { "cached_search_\(query.lowercased())" }
    }

    init(apiClient: APIClientProtocol, cacheService: CacheServiceProtocol, networkMonitor: NetworkMonitor) {
        self.apiClient = apiClient
        self.cacheService = cacheService
        self.networkMonitor = networkMonitor
    }

    func fetchEvents(dateRange: DateRange, categories: [String]?) async throws -> [Event] {
        let cacheKey = CacheKeys.events(dateRange: dateRange)

        if !FeatureFlags.isEnabled(.liveEvents) {
            var sampleEvents = getSampleEvents().filter { event in
                event.startDate >= dateRange.start && event.startDate <= dateRange.end
            }
            if let categories = categories, !categories.isEmpty {
                let categorySet = Set(categories.map { $0.lowercased() })
                sampleEvents = sampleEvents.filter { event in
                    event.categories.contains { categorySet.contains($0.lowercased()) }
                }
            }
            return sampleEvents
        }

        // Check if we're offline first
        let monitor = networkMonitor
        let isConnected = await monitor.isConnected

        if !isConnected {
            // Try cache first when offline
            if let cachedEvents: [Event] = await cacheService.get(key: cacheKey) {
                print("[EventRepository] Returning cached events (offline)")
                return cachedEvents
            }

            // Try sample events
            let sampleEvents = getSampleEvents().filter { event in
                event.startDate >= dateRange.start && event.startDate <= dateRange.end
            }
            if !sampleEvents.isEmpty {
                return sampleEvents
            }

            throw DataError.offline(cachedData: false)
        }

        do {
            let endpoint = EventsEndpoint(type: .fetchEvents(dateRange: dateRange, categories: categories))
            let response: EventsResponse = try await apiClient.request(endpoint)
            let events = response.events.map { $0.toDomain() }

            // Cache successful response for offline use (24 hour expiration)
            await cacheService.set(events, key: cacheKey, expiration: 60 * 60 * 24)

            return events
        } catch let apiError as APIError {
            // Try to return cached data first
            if let cachedEvents: [Event] = await cacheService.get(key: cacheKey) {
                print("[EventRepository] Returning cached events due to error: \(apiError)")
                return cachedEvents
            }

            // Fall back to sample events only as last resort
            let sampleEvents = getSampleEvents().filter { event in
                event.startDate >= dateRange.start && event.startDate <= dateRange.end
            }

            if !sampleEvents.isEmpty {
                print("[EventRepository] Returning sample events due to error: \(apiError)")
                return sampleEvents
            }

            // Convert APIError to DataError
            throw DataError.from(apiError)
        } catch {
            throw DataError.unknown(underlying: error)
        }
    }

    func getEvent(id: String) async throws -> Event {
        let cacheKey = CacheKeys.event(id: id)

        if !FeatureFlags.isEnabled(.liveEvents) {
            if let sampleEvent = getSampleEvents().first(where: { $0.id == id }) {
                return sampleEvent
            }
            throw APIError.noData
        }

        do {
            let endpoint = EventsEndpoint(type: .eventDetail(id: id))
            let dto: EventDTO = try await apiClient.request(endpoint)
            let event = dto.toDomain()

            // Cache for offline use
            await cacheService.set(event, key: cacheKey, expiration: 60 * 60 * 24)

            return event
        } catch {
            // Try cached event
            if let cachedEvent: Event = await cacheService.get(key: cacheKey) {
                return cachedEvent
            }

            // Try sample data
            if let sampleEvent = getSampleEvents().first(where: { $0.id == id }) {
                return sampleEvent
            }

            throw APIError.noData
        }
    }

    func searchEvents(query: String) async throws -> [Event] {
        let cacheKey = CacheKeys.searchResults(query: query)

        if !FeatureFlags.isEnabled(.liveEvents) {
            let lowercasedQuery = query.lowercased()
            return getSampleEvents().filter { event in
                event.title.lowercased().contains(lowercasedQuery) ||
                (event.description?.lowercased().contains(lowercasedQuery) ?? false)
            }
        }

        do {
            let endpoint = EventsEndpoint(type: .search(query: query))
            let response: EventsResponse = try await apiClient.request(endpoint)
            let events = response.events.map { $0.toDomain() }

            // Cache search results (shorter expiration - 1 hour)
            await cacheService.set(events, key: cacheKey, expiration: 60 * 60)

            return events
        } catch {
            // Try cached search results
            if let cachedResults: [Event] = await cacheService.get(key: cacheKey) {
                return cachedResults
            }

            // Fall back to local search in sample/cached data
            let lowercasedQuery = query.lowercased()
            return getSampleEvents().filter { event in
                event.title.lowercased().contains(lowercasedQuery) ||
                (event.description?.lowercased().contains(lowercasedQuery) ?? false)
            }
        }
    }

    func getFeaturedEvents() async throws -> [Event] {
        let cacheKey = CacheKeys.featuredEvents

        if !FeatureFlags.isEnabled(.liveEvents) {
            return getSampleEvents().filter { $0.isFeatured }
        }

        do {
            let endpoint = EventsEndpoint(type: .featured)
            let response: EventsResponse = try await apiClient.request(endpoint)
            let events = response.events.map { $0.toDomain() }

            // Cache featured events
            await cacheService.set(events, key: cacheKey, expiration: 60 * 60 * 24)

            return events
        } catch {
            // Try cached featured events
            if let cachedEvents: [Event] = await cacheService.get(key: cacheKey) {
                return cachedEvents
            }

            // Fall back to sample featured events
            return getSampleEvents().filter { $0.isFeatured }
        }
    }

    // Sample events for demonstration and offline use
    private func getSampleEvents() -> [Event] {
        let calendar = Calendar.current
        let today = Date()

        var events: [Event] = []

        // MegaCon Orlando
        if let startDate = calendar.date(byAdding: .day, value: 5, to: today),
           let endDate = calendar.date(byAdding: .day, value: 8, to: today) {
            events.append(Event(
                id: "megacon_2024",
                title: "MegaCon Orlando",
                description: "The largest comics, sci-fi, horror, anime, and gaming event in the Southeast. Features celebrity guests, artists, cosplay, and more.",
                startDate: startDate,
                endDate: endDate,
                location: EventLocation(building: .west, roomCode: nil, displayName: "West Building - Halls A-D"),
                imageURL: nil,
                websiteURL: URL(string: "https://megaconorlando.com"),
                categories: ["Convention", "Entertainment"],
                isFeatured: true
            ))
        }

        // IAAPA Expo
        if let startDate = calendar.date(byAdding: .day, value: 14, to: today),
           let endDate = calendar.date(byAdding: .day, value: 17, to: today) {
            events.append(Event(
                id: "iaapa_expo",
                title: "IAAPA Expo",
                description: "The global attractions industry's premier event, featuring the latest innovations in theme parks, attractions, and family entertainment.",
                startDate: startDate,
                endDate: endDate,
                location: EventLocation(building: .north, roomCode: nil, displayName: "North-South Building"),
                imageURL: nil,
                websiteURL: URL(string: "https://www.iaapa.org/expos/iaapa-expo"),
                categories: ["Trade Show", "Attractions"],
                isFeatured: true
            ))
        }

        // Orlando Home Show
        if let startDate = calendar.date(byAdding: .day, value: 21, to: today),
           let endDate = calendar.date(byAdding: .day, value: 22, to: today) {
            events.append(Event(
                id: "home_show",
                title: "Orlando Home & Garden Show",
                description: "Central Florida's largest home improvement event featuring hundreds of exhibitors, expert seminars, and product demonstrations.",
                startDate: startDate,
                endDate: endDate,
                location: EventLocation(building: .south, roomCode: nil, displayName: "South Concourse"),
                imageURL: nil,
                websiteURL: URL(string: "https://orlandohomeshow.com"),
                categories: ["Consumer Show", "Home"],
                isFeatured: false
            ))
        }

        // Tech Summit
        if let startDate = calendar.date(byAdding: .day, value: 30, to: today),
           let endDate = calendar.date(byAdding: .day, value: 32, to: today) {
            events.append(Event(
                id: "tech_summit",
                title: "Central Florida Tech Summit",
                description: "Annual technology conference bringing together innovators, startups, and enterprise leaders to explore emerging technologies.",
                startDate: startDate,
                endDate: endDate,
                location: EventLocation(building: .west, roomCode: "W320", displayName: "West Building - Chapin Theater"),
                imageURL: nil,
                websiteURL: nil,
                categories: ["Conference", "Technology"],
                isFeatured: false
            ))
        }

        // Medical Conference
        if let startDate = calendar.date(byAdding: .day, value: 45, to: today),
           let endDate = calendar.date(byAdding: .day, value: 48, to: today) {
            events.append(Event(
                id: "medical_conf",
                title: "Healthcare Innovation Summit",
                description: "Leading healthcare professionals gather to discuss the latest advancements in medical technology, patient care, and health systems.",
                startDate: startDate,
                endDate: endDate,
                location: EventLocation(building: .north, roomCode: nil, displayName: "North Concourse - Halls A-B"),
                imageURL: nil,
                websiteURL: nil,
                categories: ["Conference", "Healthcare"],
                isFeatured: true
            ))
        }

        // Boat Show
        if let startDate = calendar.date(byAdding: .day, value: 60, to: today),
           let endDate = calendar.date(byAdding: .day, value: 63, to: today) {
            events.append(Event(
                id: "boat_show",
                title: "Orlando Boat Show",
                description: "Florida's premier boat show featuring the latest boats, yachts, marine accessories, and water sports equipment.",
                startDate: startDate,
                endDate: endDate,
                location: EventLocation(building: .west, roomCode: nil, displayName: "West Building - Halls C-D"),
                imageURL: nil,
                websiteURL: nil,
                categories: ["Consumer Show", "Marine"],
                isFeatured: false
            ))
        }

        return events
    }
}

// MARK: - Response DTOs
struct EventsResponse: Codable, Sendable {
    let events: [EventDTO]
    let total: Int?
    let page: Int?
    let perPage: Int?
}

struct EventDTO: Codable, Sendable {
    let id: String
    let title: String
    let description: String?
    let startDate: Date
    let endDate: Date
    let location: LocationDTO
    let imageUrl: String?
    let websiteUrl: String?
    let categories: [String]?
    let isFeatured: Bool?

    struct LocationDTO: Codable, Sendable {
        let building: String
        let roomCode: String?
        let displayName: String
    }

    func toDomain() -> Event {
        Event(
            id: id,
            title: title,
            description: description,
            startDate: startDate,
            endDate: endDate,
            location: EventLocation(
                building: Building(rawValue: location.building) ?? .west,
                roomCode: location.roomCode,
                displayName: location.displayName
            ),
            imageURL: imageUrl.flatMap { URL(string: $0) },
            websiteURL: websiteUrl.flatMap { URL(string: $0) },
            categories: categories ?? [],
            isFeatured: isFeatured ?? false
        )
    }
}

// MARK: - POI Repository Implementation
actor POIRepository: POIRepositoryProtocol {
    private let cacheService: CacheServiceProtocol
    private let apiClient: APIClientProtocol
    private var allPOIs: [POI] = []
    private var favorites: Set<String> = []

    init(cacheService: CacheServiceProtocol, apiClient: APIClientProtocol = APIClient()) {
        self.cacheService = cacheService
        self.apiClient = apiClient
        favorites = Self.loadFavorites()
        allPOIs = Self.loadLocalPOIs()
    }

    func getAllPOIs() async throws -> [POI] {
        if shouldUseLiveData() {
            let endpoint = POIEndpoint(type: .list())
            let pois: [POI] = try await apiClient.request(endpoint)
            allPOIs = pois
            return pois
        }
        return allPOIs
    }

    func getPOIs(type: POIType) async throws -> [POI] {
        if shouldUseLiveData() {
            let endpoint = POIEndpoint(type: .list(type: type))
            let pois: [POI] = try await apiClient.request(endpoint)
            allPOIs = pois
            return pois
        }
        return allPOIs.filter { $0.type == type }
    }

    func getPOIs(building: Building, floor: FloorLevel?) async throws -> [POI] {
        if shouldUseLiveData() {
            let endpoint = POIEndpoint(type: .list(building: building, floor: floor))
            let pois: [POI] = try await apiClient.request(endpoint)
            allPOIs = pois
            return pois
        }
        return allPOIs.filter { poi in
            poi.location.building == building &&
            (floor == nil || poi.location.floor == floor)
        }
    }

    func searchPOIs(query: String) async throws -> [POI] {
        if shouldUseLiveData() {
            let endpoint = POIEndpoint(type: .search(query: query))
            return try await apiClient.request(endpoint)
        }
        let lowercasedQuery = query.lowercased()
        return allPOIs.filter { poi in
            poi.searchableText.contains(lowercasedQuery)
        }
    }

    func getPOI(id: String) async throws -> POI? {
        if shouldUseLiveData() {
            let endpoint = POIEndpoint(type: .detail(id: id))
            return try await apiClient.request(endpoint)
        }
        return allPOIs.first { $0.id == id }
    }

    func getFavorites() async -> [POI] {
        if shouldUseLiveData() {
            _ = try? await getAllPOIs()
        }
        return allPOIs.filter { favorites.contains($0.id) }
    }

    func addFavorite(_ poi: POI) async {
        favorites.insert(poi.id)
        saveFavorites()
    }

    func removeFavorite(_ poi: POI) async {
        favorites.remove(poi.id)
        saveFavorites()
    }

    func isFavorite(_ poi: POI) async -> Bool {
        return favorites.contains(poi.id)
    }

    private static func loadFavorites() -> Set<String> {
        if let savedFavorites = UserDefaults.standard.array(forKey: "favorites") as? [String] {
            return Set(savedFavorites)
        }
        return []
    }

    private func saveFavorites() {
        UserDefaults.standard.set(Array(favorites), forKey: "favorites")
    }

    private static func loadLocalPOIs() -> [POI] {
        // Load POIs from bundled JSON file
        // This would be replaced with actual data loading
        generateSamplePOIs()
    }

    private func shouldUseLiveData() -> Bool {
        AppEnvironment.liveDataEnabled && !AppConfig.isDemoMode
    }

    private static func generateSamplePOIs() -> [POI] {
        // Sample POIs for development
        var pois: [POI] = []

        // Chapin Theater
        pois.append(POI(
            id: "chapin_theater",
            name: "Chapin Theater",
            roomCode: "W320",
            description: "Main theater venue for presentations and performances",
            type: .room,
            location: POILocation(
                building: .west,
                floor: .w3,
                coordinate: Coordinate(x: 250, y: 150, floor: 3)
            ),
            amenities: [.wheelchair, .wifi],
            isAccessible: true
        ))

        pois.append(POI(
            id: "chapin_balcony",
            name: "Chapin Theater Balcony",
            roomCode: "W420",
            description: "Upper seating area for Chapin Theater",
            type: .room,
            location: POILocation(
                building: .west,
                floor: .w4,
                coordinate: Coordinate(x: 250, y: 150, floor: 4)
            ),
            amenities: [],
            isAccessible: false
        ))

        // Boardrooms
        pois.append(POI(
            id: "honeybell",
            name: "Honeybell Boardroom",
            roomCode: "W233",
            description: "Executive boardroom",
            type: .room,
            location: POILocation(
                building: .west,
                floor: .w2,
                coordinate: Coordinate(x: 300, y: 200, floor: 2)
            ),
            amenities: [.wifi],
            isAccessible: true
        ))

        // Restrooms
        for floor in FloorLevel.allCases {
            pois.append(POI(
                id: "restroom_\(floor.rawValue)",
                name: "Restroom",
                roomCode: nil,
                description: nil,
                type: .restroom,
                location: POILocation(
                    building: floor.building,
                    floor: floor,
                    coordinate: Coordinate(x: 100, y: 100, floor: 0)
                ),
                amenities: [],
                isAccessible: false
            ))

            pois.append(POI(
                id: "restroom_accessible_\(floor.rawValue)",
                name: "Accessible Restroom",
                roomCode: nil,
                description: nil,
                type: .restroomAccessible,
                location: POILocation(
                    building: floor.building,
                    floor: floor,
                    coordinate: Coordinate(x: 120, y: 100, floor: 0)
                ),
                amenities: [.wheelchair],
                isAccessible: true
            ))
        }

        // Food Courts
        pois.append(POI(
            id: "food_court_west",
            name: "West Food Court",
            roomCode: nil,
            description: "Multiple dining options",
            type: .foodCourt,
            location: POILocation(
                building: .west,
                floor: .w1,
                coordinate: Coordinate(x: 400, y: 300, floor: 1)
            ),
            amenities: [.wifi],
            isAccessible: true
        ))

        // ATMs
        pois.append(POI(
            id: "atm_west",
            name: "ATM",
            roomCode: nil,
            description: "Bank of America ATM",
            type: .atm,
            location: POILocation(
                building: .west,
                floor: .w1,
                coordinate: Coordinate(x: 50, y: 50, floor: 1)
            ),
            amenities: [],
            isAccessible: true
        ))

        // Business Center
        pois.append(POI(
            id: "fedex_west",
            name: "FedEx Office",
            roomCode: nil,
            description: "Printing, shipping, and business services",
            type: .businessCenter,
            location: POILocation(
                building: .west,
                floor: .w1,
                coordinate: Coordinate(x: 200, y: 50, floor: 1)
            ),
            amenities: [.wifi],
            isAccessible: true
        ))

        return pois
    }
}

// MARK: - Map Repository Implementation
actor MapRepository: MapRepositoryProtocol {
    private let cacheService: CacheServiceProtocol
    private let apiClient: APIClientProtocol
    private let fileManager = FileManager.default
    private let documentsDirectory: URL

    init(cacheService: CacheServiceProtocol, apiClient: APIClientProtocol = APIClient()) {
        self.cacheService = cacheService
        self.apiClient = apiClient
        documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
    }

    func getCampusMap() async throws -> CampusMap {
        if shouldUseLiveData() {
            let endpoint = MapEndpoint(type: .campus)
            return try await apiClient.request(endpoint)
        }

        // Load from bundled resources or cache
        return CampusMap(
            bounds: MapBounds(minX: 0, minY: 0, maxX: 1000, maxY: 800),
            buildings: [
                BuildingOutline(
                    id: "north",
                    building: .north,
                    polygon: [
                        Coordinate(x: 300, y: 50, floor: 0),
                        Coordinate(x: 700, y: 50, floor: 0),
                        Coordinate(x: 700, y: 200, floor: 0),
                        Coordinate(x: 300, y: 200, floor: 0)
                    ],
                    labelPosition: Coordinate(x: 500, y: 125, floor: 0)
                ),
                BuildingOutline(
                    id: "south",
                    building: .south,
                    polygon: [
                        Coordinate(x: 300, y: 220, floor: 0),
                        Coordinate(x: 700, y: 220, floor: 0),
                        Coordinate(x: 700, y: 370, floor: 0),
                        Coordinate(x: 300, y: 370, floor: 0)
                    ],
                    labelPosition: Coordinate(x: 500, y: 295, floor: 0)
                ),
                BuildingOutline(
                    id: "west",
                    building: .west,
                    polygon: [
                        Coordinate(x: 50, y: 300, floor: 0),
                        Coordinate(x: 280, y: 300, floor: 0),
                        Coordinate(x: 280, y: 700, floor: 0),
                        Coordinate(x: 50, y: 700, floor: 0)
                    ],
                    labelPosition: Coordinate(x: 165, y: 500, floor: 0)
                )
            ],
            roads: [],
            parkingLots: [
                ParkingLot(
                    id: "parking_west",
                    name: "West Parking",
                    polygon: [],
                    entranceCoordinate: Coordinate(x: 50, y: 750, floor: 0),
                    hasEVCharging: true
                )
            ],
            outdoorPOIs: []
        )
    }

    func getFloorMap(building: Building, floor: FloorLevel) async throws -> FloorMap {
        if shouldUseLiveData() {
            let endpoint = MapEndpoint(type: .floor(building: building, floor: floor))
            return try await apiClient.request(endpoint)
        }

        return FloorMap(
            id: "\(building.rawValue)_\(floor.rawValue)",
            building: building,
            floor: floor,
            bounds: MapBounds(minX: 0, minY: 0, maxX: 500, maxY: 400),
            rooms: [],
            hallways: [],
            pois: [],
            navigationNodes: [],
            navigationEdges: []
        )
    }

    func getAllFloorMaps() async throws -> [FloorMap] {
        var maps: [FloorMap] = []
        for floor in FloorLevel.allCases {
            maps.append(try await getFloorMap(building: floor.building, floor: floor))
        }
        return maps
    }

    func isMapDownloaded(building: Building) async -> Bool {
        let mapFile = documentsDirectory.appendingPathComponent("maps/\(building.rawValue).json")
        return fileManager.fileExists(atPath: mapFile.path)
    }

    func downloadMap(building: Building) async throws {
        // In production, this would download from server
        let mapDirectory = documentsDirectory.appendingPathComponent("maps")
        try? fileManager.createDirectory(at: mapDirectory, withIntermediateDirectories: true)

        // Create placeholder file
        let mapFile = mapDirectory.appendingPathComponent("\(building.rawValue).json")
        try "{}".write(to: mapFile, atomically: true, encoding: .utf8)
    }

    func deleteDownloadedMap(building: Building) async throws {
        let mapFile = documentsDirectory.appendingPathComponent("maps/\(building.rawValue).json")
        try fileManager.removeItem(at: mapFile)
    }

    func getDownloadedMapsSize() async -> Int64 {
        let mapDirectory = documentsDirectory.appendingPathComponent("maps")
        guard let contents = try? fileManager.contentsOfDirectory(
            at: mapDirectory,
            includingPropertiesForKeys: [.fileSizeKey]
        ) else {
            return 0
        }

        return contents.reduce(0) { total, url in
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            return total + Int64(size)
        }
    }

    private func shouldUseLiveData() -> Bool {
        AppEnvironment.liveDataEnabled && !AppConfig.isDemoMode
    }
}

// MARK: - Location Service Implementation
class LocationService: NSObject, LocationServiceProtocol {
    private var locationContinuation: AsyncStream<IndoorLocation>.Continuation?

    var currentLocation: AsyncStream<IndoorLocation> {
        AsyncStream { continuation in
            self.locationContinuation = continuation
        }
    }

    var authorizationStatus: LocationAuthorizationStatus {
        // Return actual authorization status
        .notDetermined
    }

    func requestAuthorization() async -> Bool {
        // Request location authorization
        return false
    }

    func startTracking() {
        // Start BLE beacon scanning for indoor positioning
        // This would integrate with CoreBluetooth and beacon SDK
    }

    func stopTracking() {
        // Stop tracking
        locationContinuation?.finish()
    }
}
