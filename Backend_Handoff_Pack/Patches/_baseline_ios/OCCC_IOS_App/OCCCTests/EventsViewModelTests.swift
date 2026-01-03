import XCTest
@testable import OCCC

@MainActor
final class EventsViewModelTests: XCTestCase {
    var sut: EventsViewModel!
    var mockEventRepository: MockEventRepository!

    override func setUp() {
        super.setUp()
        mockEventRepository = MockEventRepository()
        let useCase = FetchEventsUseCase(repository: mockEventRepository)
        sut = EventsViewModel(fetchEventsUseCase: useCase)
    }

    override func tearDown() {
        sut = nil
        mockEventRepository = nil
        super.tearDown()
    }

    // MARK: - loadEvents Tests

    func testLoadEvents_WhenSuccessful_SetsEvents() async {
        // Given
        let expectedEvents = createMockEvents()
        mockEventRepository.mockEvents = expectedEvents

        // When
        await sut.loadEvents()

        // Then
        XCTAssertEqual(sut.events.count, 2)
        XCTAssertEqual(sut.events[0].title, "Test Event 1")
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.error)
    }

    func testLoadEvents_WhenSuccessful_SetsFilteredEvents() async {
        // Given
        let expectedEvents = createMockEvents()
        mockEventRepository.mockEvents = expectedEvents

        // When
        await sut.loadEvents()

        // Then
        XCTAssertEqual(sut.filteredEvents.count, 2)
    }

    func testLoadEvents_WhenNetworkError_SetsError() async {
        // Given
        mockEventRepository.errorToThrow = DataError.network(underlying: nil)

        // When
        await sut.loadEvents()

        // Then
        XCTAssertNotNil(sut.error)
        XCTAssertTrue(sut.hasError)
        XCTAssertFalse(sut.isLoading)
    }

    func testLoadEvents_WhenOfflineWithCachedData_SetsWarning() async {
        // Given
        mockEventRepository.errorToThrow = DataError.offline(cachedData: true)

        // When
        await sut.loadEvents()

        // Then
        XCTAssertNotNil(sut.warningMessage)
    }

    // MARK: - selectDate Tests

    func testSelectDate_UpdatesSelectedDate() {
        // Given
        let newDate = Date().addingTimeInterval(86400)

        // When
        sut.selectDate(newDate)

        // Then
        XCTAssertEqual(sut.selectedDate.timeIntervalSince1970, newDate.timeIntervalSince1970, accuracy: 1)
    }

    // MARK: - retry Tests

    func testRetry_CallsLoadEvents() async {
        // Given
        mockEventRepository.mockEvents = createMockEvents()

        // When
        await sut.retry()

        // Then
        XCTAssertTrue(mockEventRepository.fetchEventsCalled)
    }

    // MARK: - dismissWarning Tests

    func testDismissWarning_ClearsWarningMessage() {
        // Given
        sut.warningMessage = "Test warning"

        // When
        sut.dismissWarning()

        // Then
        XCTAssertNil(sut.warningMessage)
        XCTAssertFalse(sut.showWarningBanner)
    }

    // MARK: - hasError Tests

    func testHasError_WhenErrorAndNoEvents_ReturnsTrue() async {
        // Given
        mockEventRepository.errorToThrow = DataError.network(underlying: nil)

        // When
        await sut.loadEvents()

        // Then
        XCTAssertTrue(sut.hasError)
    }

    func testHasError_WhenErrorButHasEvents_ReturnsFalse() async {
        // Given - first load successfully
        mockEventRepository.mockEvents = createMockEvents()
        await sut.loadEvents()

        // Then set error but keep events
        sut.error = DataError.network(underlying: nil)

        // Then
        XCTAssertFalse(sut.hasError)
    }

    // MARK: - Initial State Tests

    func testInitialState_IsNotLoading() {
        XCTAssertFalse(sut.isLoading)
    }

    func testInitialState_HasNoError() {
        XCTAssertNil(sut.error)
    }

    func testInitialState_EventsAreEmpty() {
        XCTAssertTrue(sut.events.isEmpty)
    }

    // MARK: - Helper Methods

    private func createMockEvents() -> [Event] {
        return [
            Event(
                id: "1",
                title: "Test Event 1",
                description: "Description 1",
                startDate: Date(),
                endDate: Date().addingTimeInterval(3600),
                location: EventLocation(building: .west, roomCode: "W100", displayName: "West Hall"),
                imageURL: nil,
                websiteURL: nil,
                categories: ["Conference"],
                isFeatured: true
            ),
            Event(
                id: "2",
                title: "Test Event 2",
                description: "Description 2",
                startDate: Date().addingTimeInterval(86400),
                endDate: Date().addingTimeInterval(90000),
                location: EventLocation(building: .north, roomCode: nil, displayName: "North Hall"),
                imageURL: nil,
                websiteURL: nil,
                categories: ["Trade Show"],
                isFeatured: false
            )
        ]
    }
}

// MARK: - Mock Event Repository

class MockEventRepository: EventRepositoryProtocol {
    var mockEvents: [Event] = []
    var errorToThrow: Error?
    var fetchEventsCalled = false

    func fetchEvents(dateRange: DateRange, categories: [String]?) async throws -> [Event] {
        fetchEventsCalled = true
        if let error = errorToThrow {
            throw error
        }
        return mockEvents
    }

    func getEvent(id: String) async throws -> Event {
        if let event = mockEvents.first(where: { $0.id == id }) {
            return event
        }
        throw DataError.notFound
    }

    func searchEvents(query: String) async throws -> [Event] {
        return mockEvents.filter { $0.title.contains(query) }
    }

    func getFeaturedEvents() async throws -> [Event] {
        return mockEvents.filter { $0.isFeatured }
    }
}
