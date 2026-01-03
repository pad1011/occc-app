import Foundation

// MARK: - Fetch Events Use Case
struct FetchEventsUseCase: Sendable {
    private let repository: EventRepositoryProtocol

    init(repository: EventRepositoryProtocol) {
        self.repository = repository
    }

    func execute(dateRange: DateRange = .thisMonth, categories: [String]? = nil) async throws -> [Event] {
        try await repository.fetchEvents(dateRange: dateRange, categories: categories)
    }

    func getFeatured() async throws -> [Event] {
        try await repository.getFeaturedEvents()
    }

    func search(query: String) async throws -> [Event] {
        guard query.count >= 2 else { return [] }
        return try await repository.searchEvents(query: query)
    }
}

// MARK: - Search POI Use Case
struct SearchPOIUseCase: Sendable {
    private let repository: POIRepositoryProtocol

    init(repository: POIRepositoryProtocol) {
        self.repository = repository
    }

    func execute(query: String) async throws -> [POI] {
        guard query.count >= 2 else { return [] }
        return try await repository.searchPOIs(query: query)
    }

    func getByType(_ type: POIType) async throws -> [POI] {
        try await repository.getPOIs(type: type)
    }

    func getByCategory(_ category: POICategory) async throws -> [POI] {
        let allPOIs = try await repository.getAllPOIs()
        return allPOIs.filter { $0.type.category == category }
    }

    func getByLocation(building: Building, floor: FloorLevel?) async throws -> [POI] {
        try await repository.getPOIs(building: building, floor: floor)
    }
}

// MARK: - Calculate Route Use Case
struct CalculateRouteUseCase: Sendable {
    private let mapRepository: MapRepositoryProtocol
    private let pathfindingService: PathfindingServiceProtocol

    init(mapRepository: MapRepositoryProtocol, pathfindingService: PathfindingServiceProtocol) {
        self.mapRepository = mapRepository
        self.pathfindingService = pathfindingService
    }

    func execute(from: Coordinate, to: POI, options: RouteOptions = .default) async throws -> Route? {
        let destination = to.location.coordinate
        return try await pathfindingService.calculateRoute(from: from, to: destination, options: options)
    }

    func execute(from: POI, to: POI, options: RouteOptions = .default) async throws -> Route? {
        let origin = from.location.coordinate
        let destination = to.location.coordinate
        return try await pathfindingService.calculateRoute(from: origin, to: destination, options: options)
    }
}

// MARK: - Download Maps Use Case
struct DownloadMapsUseCase: Sendable {
    private let repository: MapRepositoryProtocol

    init(repository: MapRepositoryProtocol) {
        self.repository = repository
    }

    func downloadAll() async throws {
        for building in Building.allCases where building != .campus {
            if !(await repository.isMapDownloaded(building: building)) {
                try await repository.downloadMap(building: building)
            }
        }
    }

    func download(building: Building) async throws {
        try await repository.downloadMap(building: building)
    }

    func isDownloaded(building: Building) async -> Bool {
        await repository.isMapDownloaded(building: building)
    }

    func getStorageUsed() async -> String {
        let bytes = await repository.getDownloadedMapsSize()
        return ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}

// MARK: - Pathfinding Service Protocol
protocol PathfindingServiceProtocol: Sendable {
    func calculateRoute(from: Coordinate, to: Coordinate, options: RouteOptions) async throws -> Route?
}

// MARK: - Pathfinding Service Implementation
struct PathfindingService: PathfindingServiceProtocol {
    func calculateRoute(from: Coordinate, to: Coordinate, options: RouteOptions) async throws -> Route? {
        // A* pathfinding implementation would go here
        // This is a simplified placeholder
        let distance = sqrt(pow(to.x - from.x, 2) + pow(to.y - from.y, 2))
        let walkingSpeed = 1.4 // meters per second
        let estimatedTime = distance / walkingSpeed

        let steps = [
            RouteStep(
                instruction: "Start from your current location",
                direction: .depart,
                distance: 0,
                floor: FloorLevel.allCases.first { $0.building.floors.contains($0) },
                coordinate: from,
                stepType: .walk
            ),
            RouteStep(
                instruction: "Continue to your destination",
                direction: .straight,
                distance: distance,
                floor: FloorLevel.allCases.first { $0.building.floors.contains($0) },
                coordinate: to,
                stepType: .walk
            ),
            RouteStep(
                instruction: "Arrive at your destination",
                direction: .arrive,
                distance: 0,
                floor: FloorLevel.allCases.first { $0.building.floors.contains($0) },
                coordinate: to,
                stepType: .walk
            )
        ]

        return Route(
            steps: steps,
            totalDistance: distance,
            estimatedTime: estimatedTime,
            isAccessible: options.preferAccessible
        )
    }
}
