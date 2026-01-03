import Foundation

actor CategoryRepository: CategoryRepositoryProtocol {
    private enum CacheKeys {
        static let categories = "report_categories"
    }

    private let apiClient: APIClientProtocol
    private let cacheService: CacheServiceProtocol
    private let networkMonitor: NetworkMonitor

    init(
        apiClient: APIClientProtocol,
        cacheService: CacheServiceProtocol,
        networkMonitor: NetworkMonitor
    ) {
        self.apiClient = apiClient
        self.cacheService = cacheService
        self.networkMonitor = networkMonitor
    }

    func fetchCategories() async throws -> [ReportCategory] {
        if !AppEnvironment.reportsEnabled {
            return demoCategories()
        }

        let monitor = networkMonitor
        let isConnected = await monitor.isConnected

        if !isConnected {
            if let cached: [ReportCategory] = await cacheService.get(key: CacheKeys.categories) {
                return cached
            }
            return demoCategories()
        }

        do {
            let endpoint = CategoriesEndpoint()
            let categories: [ReportCategory] = try await apiClient.request(endpoint)
            let sorted = categories.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            await cacheService.set(sorted, key: CacheKeys.categories, expiration: 60 * 60 * 12)
            return sorted
        } catch let apiError as APIError {
            if let cached: [ReportCategory] = await cacheService.get(key: CacheKeys.categories) {
                return cached
            }
            throw DataError.from(apiError)
        } catch {
            throw DataError.unknown(underlying: error)
        }
    }

    private func demoCategories() -> [ReportCategory] {
        [
            ReportCategory(id: "safety", name: "Safety", description: "Safety concerns or incidents"),
            ReportCategory(id: "facility", name: "Facility", description: "Facility issues or maintenance"),
            ReportCategory(id: "accessibility", name: "Accessibility", description: "Accessibility requests"),
            ReportCategory(id: "lost_found", name: "Lost & Found", description: "Lost or found items"),
            ReportCategory(id: "parking", name: "Parking", description: "Parking issues or questions")
        ]
    }
}
