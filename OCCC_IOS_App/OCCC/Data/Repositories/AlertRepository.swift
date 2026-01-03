import Foundation

actor AlertRepository: AlertRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchAlerts() async throws -> [OCCCAlert] {
        let endpoint = AlertsEndpoint()
        let alerts: [OCCCAlert] = try await apiClient.request(endpoint)
        return alerts.filter { !$0.isExpired }
    }
}
