import Foundation

actor WeatherRepository: WeatherRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchWeather() async throws -> WeatherResponse {
        let endpoint = WeatherEndpoint()
        return try await apiClient.request(endpoint)
    }
}
