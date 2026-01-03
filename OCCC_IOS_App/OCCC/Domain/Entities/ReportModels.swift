import Foundation

struct ReportCategory: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let name: String
    let description: String?
}

struct ReportMetadata: Codable, Hashable, Sendable {
    let deviceModel: String
    let osVersion: String
    let appVersion: String
}

struct ReportCreateRequest: Codable, Hashable, Sendable {
    let categoryId: String
    let title: String
    let description: String
    let metadata: ReportMetadata
}

struct ReportCreateResponse: Codable, Hashable, Sendable {
    let id: String
    let status: String
    let createdAt: Date
}

struct ReportPhotoUploadResult: Codable, Hashable, Sendable {
    let id: String?
    let url: String?
}

struct ReportDraft: Hashable, Sendable {
    let category: ReportCategory
    let title: String
    let description: String
    let photos: [ReportPhotoDraft]
}

struct ReportPhotoDraft: Hashable, Sendable {
    let imageData: Data
    let filename: String
    let caption: String?
}

struct ReportPhotoUpload: Hashable, Sendable {
    let data: Data
    let filename: String
    let caption: String?
    let mimeType: String
}
