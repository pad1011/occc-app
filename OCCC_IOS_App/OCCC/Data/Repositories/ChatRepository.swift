import Foundation

actor ChatRepository: ChatRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func sendMessage(_ request: ChatRequest) async throws -> ChatResponse {
        let endpoint = ChatEndpoint(request: request)
        return try await apiClient.request(endpoint)
    }
}
