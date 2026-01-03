import Foundation

actor EmergencyRepository: EmergencyRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchStatus() async throws -> EmergencyStatus {
        let endpoint = EmergencyEndpoint(type: .status)
        return try await apiClient.request(endpoint)
    }

    func fetchResources() async throws -> [EmergencyResource] {
        let endpoint = EmergencyEndpoint(type: .resources)
        return try await apiClient.request(endpoint)
    }
}
