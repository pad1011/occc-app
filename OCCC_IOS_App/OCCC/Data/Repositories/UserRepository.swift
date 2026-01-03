import Foundation

actor UserRepository: UserRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchCurrentUser() async throws -> OCCCUser {
        let endpoint = UsersEndpoint(type: .current)
        let profile: UserProfileResponse = try await apiClient.request(endpoint)
        return OCCCUser(
            id: profile.id,
            email: profile.email,
            fullName: profile.name,
            isAnonymous: false,
            appleUserId: nil
        )
    }
}

private struct UserProfileResponse: Codable, Sendable {
    let id: String
    let email: String?
    let name: String?
    let createdAt: Date
}
