import Foundation

@MainActor
final class DependencyContainer: ObservableObject {
    static let shared = DependencyContainer()

    // MARK: - Services
    private lazy var apiClient: APIClientProtocol = APIClient()
    private lazy var cacheService: CacheServiceProtocol = CacheService()
    private lazy var locationService: LocationServiceProtocol = LocationService()

    // MARK: - Repositories
    private lazy var eventRepository: EventRepositoryProtocol = EventRepository(
        apiClient: apiClient,
        cacheService: cacheService,
        networkMonitor: .shared
    )

    private lazy var poiRepository: POIRepositoryProtocol = POIRepository(
        cacheService: cacheService,
        apiClient: apiClient
    )

    private lazy var mapRepository: MapRepositoryProtocol = MapRepository(
        cacheService: cacheService,
        apiClient: apiClient
    )

    private lazy var alertRepository: AlertRepositoryProtocol = AlertRepository(
        apiClient: apiClient
    )

    private lazy var emergencyRepository: EmergencyRepositoryProtocol = EmergencyRepository(
        apiClient: apiClient
    )

    private lazy var weatherRepository: WeatherRepositoryProtocol = WeatherRepository(
        apiClient: apiClient
    )

    private lazy var chatRepository: ChatRepositoryProtocol = ChatRepository(
        apiClient: apiClient
    )

    // MARK: - Use Cases
    private lazy var fetchEventsUseCase = FetchEventsUseCase(repository: eventRepository)
    private lazy var searchPOIUseCase = SearchPOIUseCase(repository: poiRepository)
    private lazy var calculateRouteUseCase = CalculateRouteUseCase(
        mapRepository: mapRepository,
        pathfindingService: PathfindingService()
    )

    // MARK: - View Model Factory Methods
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(
            fetchEventsUseCase: fetchEventsUseCase,
            poiRepository: poiRepository,
            alertRepository: alertRepository,
            emergencyRepository: emergencyRepository
        )
    }

    func makeMapViewModel() -> MapViewModel {
        MapViewModel(
            mapRepository: mapRepository,
            poiRepository: poiRepository,
            locationService: locationService
        )
    }

    func makeEventsViewModel() -> EventsViewModel {
        EventsViewModel(fetchEventsUseCase: fetchEventsUseCase)
    }

    func makeNavigationViewModel(destination: POI) -> NavigationViewModel {
        NavigationViewModel(
            destination: destination,
            calculateRouteUseCase: calculateRouteUseCase,
            locationService: locationService
        )
    }

    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(searchPOIUseCase: searchPOIUseCase)
    }

    private init() {}
}
