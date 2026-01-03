import XCTest
@testable import OCCC

final class EventRepositoryTests: XCTestCase {
    var sut: EventRepository!
    var mockAPIClient: MockAPIClient!
    var mockCacheService: MockCacheService!

    override func setUp() {
        super.setUp()
        mockAPIClient = MockAPIClient()
        mockCacheService = MockCacheService()
        sut = EventRepository(
            apiClient: mockAPIClient,
            cacheService: mockCacheService
        )
    }

    override func tearDown() {
        sut = nil
        mockAPIClient = nil
        mockCacheService = nil
        super.tearDown()
    }

    // MARK: - fetchEvents Tests

    func testFetchEvents_WhenAPISucceeds_ReturnsEvents() async throws {
        // Given
        let expectedEvents = createMockEventDTOs()
        mockAPIClient.mockResponse = EventsResponse(events: expectedEvents, total: 2, page: 1)

        let dateRange = DateRange.thisMonth

        // When
        let events = try await sut.fetchEvents(dateRange: dateRange, categories: nil)

        // Then
        XCTAssertEqual(events.count, 2)
        XCTAssertEqual(events[0].title, "Test Event 1")
        XCTAssertEqual(events[1].title, "Test Event 2")
    }

    func testFetchEvents_WhenAPISucceeds_CachesEvents() async throws {
        // Given
        let expectedEvents = createMockEventDTOs()
        mockAPIClient.mockResponse = EventsResponse(events: expectedEvents, total: 2, page: 1)

        let dateRange = DateRange.thisMonth

        // When
        _ = try await sut.fetchEvents(dateRange: dateRange, categories: nil)

        // Then
        XCTAssertTrue(mockCacheService.setCalled)
    }

    func testFetchEvents_WhenAPIFailsWithCache_ReturnsCachedEvents() async throws {
        // Given
        mockAPIClient.shouldFail = true
        mockAPIClient.errorToThrow = APIError.networkError(NSError(domain: "test", code: -1))

        let cachedEvents = [
            Event(
                id: "cached1",
                title: "Cached Event",
                description: nil,
                startDate: Date(),
                endDate: Date(),
                location: EventLocation(building: .west, roomCode: nil, displayName: "Test"),
                imageURL: nil,
                websiteURL: nil,
                categories: [],
                isFeatured: false
            )
        ]
        mockCacheService.mockCachedValue = cachedEvents

        let dateRange = DateRange.thisMonth

        // When
        let events = try await sut.fetchEvents(dateRange: dateRange, categories: nil)

        // Then
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events[0].id, "cached1")
    }

    func testFetchEvents_WhenAPIFailsNoCache_ReturnsSampleEvents() async throws {
        // Given
        mockAPIClient.shouldFail = true
        mockAPIClient.errorToThrow = APIError.networkError(NSError(domain: "test", code: -1))
        mockCacheService.mockCachedValue = nil as [Event]?

        let dateRange = DateRange.thisMonth

        // When
        let events = try await sut.fetchEvents(dateRange: dateRange, categories: nil)

        // Then
        // Should return sample events from getSampleEvents()
        XCTAssertFalse(events.isEmpty)
    }

    // MARK: - Helper Methods

    private func createMockEventDTOs() -> [EventDTO] {
        return [
            EventDTO(
                id: "1",
                title: "Test Event 1",
                description: "Description 1",
                startDate: Date(),
                endDate: Date().addingTimeInterval(3600),
                location: EventDTO.LocationDTO(building: "west", roomCode: "W100", displayName: "West Hall"),
                imageUrl: nil,
                websiteUrl: nil,
                categories: ["Conference"],
                isFeatured: true
            ),
            EventDTO(
                id: "2",
                title: "Test Event 2",
                description: "Description 2",
                startDate: Date().addingTimeInterval(86400),
                endDate: Date().addingTimeInterval(90000),
                location: EventDTO.LocationDTO(building: "north", roomCode: nil, displayName: "North Hall"),
                imageUrl: nil,
                websiteUrl: nil,
                categories: ["Trade Show"],
                isFeatured: false
            )
        ]
    }
}

// MARK: - Mock Classes

class MockAPIClient: APIClientProtocol {
    var mockResponse: Any?
    var shouldFail = false
    var errorToThrow: Error = APIError.noData

    func request<T: Decodable>(_ endpoint: any Endpoint) async throws -> T {
        if shouldFail {
            throw errorToThrow
        }
        guard let response = mockResponse as? T else {
            throw APIError.noData
        }
        return response
    }
}

class MockCacheService: CacheServiceProtocol {
    var mockCachedValue: Any?
    var setCalled = false
    var removeCalled = false
    var clearCalled = false

    func get<T: Decodable>(key: String) -> T? {
        return mockCachedValue as? T
    }

    func set<T: Encodable>(_ value: T, key: String, expiration: TimeInterval) {
        setCalled = true
        mockCachedValue = value
    }

    func remove(key: String) {
        removeCalled = true
    }

    func clearAll() {
        clearCalled = true
    }
}
