import Foundation

actor ReportRepository: ReportRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func createReport(_ request: ReportCreateRequest, idempotencyKey: String) async throws -> ReportCreateResponse {
        let endpoint = ReportCreateEndpoint(request: request)
        return try await apiClient.request(endpoint, idempotencyKey: idempotencyKey)
    }

    func uploadPhoto(reportId: String, photo: ReportPhotoUpload, idempotencyKey: String) async throws {
        let endpoint = ReportPhotoUploadEndpoint(reportId: reportId, photo: photo)
        let _: EmptyResponse = try await apiClient.request(endpoint, idempotencyKey: idempotencyKey)
    }
}
