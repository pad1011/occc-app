import Foundation

@MainActor
final class EmergencyResourcesViewModel: ObservableObject {
    @Published var resources: [EmergencyResource] = []
    @Published var error: DataError?

    private let repository: EmergencyRepositoryProtocol

    init(repository: EmergencyRepositoryProtocol = EmergencyRepository(apiClient: APIClient())) {
        self.repository = repository
    }

    func loadResourcesIfNeeded() async {
        guard AppEnvironment.liveDataEnabled, !AppConfig.isDemoMode else { return }

        do {
            resources = try await repository.fetchResources()
        } catch let apiError as APIError {
            error = DataError.from(apiError)
        } catch {
            self.error = DataError.unknown(underlying: error)
        }
    }
}
