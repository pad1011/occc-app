import Foundation
import UIKit

enum ReportQueueStatus: String, Codable, Sendable {
    case pending
    case creating
    case uploadingPhotos
    case completed
    case failed
}

enum ReportQueueError: LocalizedError, Sendable {
    case disabled

    var errorDescription: String? {
        switch self {
        case .disabled:
            return "Reports are disabled."
        }
    }
}

struct QueuedReportPhoto: Identifiable, Codable, Sendable {
    let id: String
    let filename: String
    let caption: String?
    let idempotencyKey: String
    var uploadedAt: Date?
}

struct QueuedReport: Identifiable, Codable, Sendable {
    let id: String
    let createdAt: Date
    var status: ReportQueueStatus
    var idempotencyKey: String
    var serverReportId: String?
    var request: ReportCreateRequest
    var photos: [QueuedReportPhoto]
    var lastError: String?
}

actor ReportQueueManager {
    static let shared = ReportQueueManager(repository: ReportRepository(apiClient: APIClient()))

    private let repository: ReportRepositoryProtocol
    private let fileManager: FileManager
    private let queueURL: URL
    private let photosDirectory: URL
    private var queue: [QueuedReport] = []
    private var isProcessing = false

    init(repository: ReportRepositoryProtocol, fileManager: FileManager = .default) {
        self.repository = repository
        self.fileManager = fileManager

        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        self.queueURL = documents.appendingPathComponent("report_queue.json")
        self.photosDirectory = documents.appendingPathComponent("report_photos", isDirectory: true)

        try? fileManager.createDirectory(at: photosDirectory, withIntermediateDirectories: true)

        Task {
            await loadQueue()
        }
    }

    func pendingCount() -> Int {
        queue.count
    }

    func enqueue(_ draft: ReportDraft) async throws -> QueuedReport {
        guard AppEnvironment.reportsEnabled, !AppConfig.isDemoMode else {
            throw ReportQueueError.disabled
        }

        let deviceInfo = await MainActor.run {
            (UIDevice.current.model, UIDevice.current.systemVersion)
        }
        let metadata = ReportMetadata(
            deviceModel: deviceInfo.0,
            osVersion: deviceInfo.1,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        )

        let request = ReportCreateRequest(
            categoryId: draft.category.id,
            title: draft.title,
            description: draft.description,
            metadata: metadata
        )

        var queuedPhotos: [QueuedReportPhoto] = []
        for photo in draft.photos {
            guard let processedData = processImageData(photo.imageData) else { continue }
            let filename = "report_\(UUID().uuidString).jpg"
            let fileURL = photosDirectory.appendingPathComponent(filename)
            try processedData.write(to: fileURL, options: .atomic)
            queuedPhotos.append(
                QueuedReportPhoto(
                    id: UUID().uuidString,
                    filename: filename,
                    caption: photo.caption,
                    idempotencyKey: UUID().uuidString,
                    uploadedAt: nil
                )
            )
        }

        let queuedReport = QueuedReport(
            id: UUID().uuidString,
            createdAt: Date(),
            status: .pending,
            idempotencyKey: UUID().uuidString,
            serverReportId: nil,
            request: request,
            photos: queuedPhotos,
            lastError: nil
        )

        queue.append(queuedReport)
        await saveQueue()
        await processQueueIfPossible()
        return queuedReport
    }

    func processQueueIfPossible() async {
        guard !isProcessing else { return }
        guard AppEnvironment.reportsEnabled, !AppConfig.isDemoMode else { return }
        let isConnected = await NetworkMonitor.shared.isConnected
        guard isConnected else { return }

        isProcessing = true
        defer { isProcessing = false }

        if queue.isEmpty {
            await loadQueue()
        }

        var updatedQueue = queue

        for index in updatedQueue.indices {
            var report = updatedQueue[index]

            if report.status == .completed {
                continue
            }

            report.lastError = nil

            if report.serverReportId == nil {
                report.status = .creating
                do {
                    let response = try await repository.createReport(
                        report.request,
                        idempotencyKey: report.idempotencyKey
                    )
                    report.serverReportId = response.id
                } catch {
                    report.status = .failed
                    report.lastError = error.localizedDescription
                    updatedQueue[index] = report
                    await saveQueue(updatedQueue)
                    continue
                }
            }

            if let serverReportId = report.serverReportId {
                report.status = .uploadingPhotos

                for photoIndex in report.photos.indices {
                    if report.photos[photoIndex].uploadedAt != nil {
                        continue
                    }

                    let photo = report.photos[photoIndex]
                    let fileURL = photosDirectory.appendingPathComponent(photo.filename)
                    guard let photoData = try? Data(contentsOf: fileURL) else {
                        report.status = .failed
                        report.lastError = "Missing photo data"
                        break
                    }

                    let upload = ReportPhotoUpload(
                        data: photoData,
                        filename: photo.filename,
                        caption: photo.caption,
                        mimeType: "image/jpeg"
                    )

                    do {
                        try await repository.uploadPhoto(
                            reportId: serverReportId,
                            photo: upload,
                            idempotencyKey: photo.idempotencyKey
                        )
                        report.photos[photoIndex].uploadedAt = Date()
                        try? fileManager.removeItem(at: fileURL)
                    } catch {
                        report.status = .failed
                        report.lastError = error.localizedDescription
                        break
                    }
                }
            }

            if report.photos.allSatisfy({ $0.uploadedAt != nil }) {
                report.status = .completed
            }

            updatedQueue[index] = report
            await saveQueue(updatedQueue)
        }

        queue = updatedQueue.filter { $0.status != .completed }
        await saveQueue()
    }

    // MARK: - Persistence

    private func loadQueue() async {
        guard let data = try? Data(contentsOf: queueURL) else {
            queue = []
            return
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let stored = try? decoder.decode([QueuedReport].self, from: data) {
            queue = stored
        } else {
            queue = []
        }
    }

    private func saveQueue(_ reports: [QueuedReport]? = nil) async {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let payload = reports ?? queue
        guard let data = try? encoder.encode(payload) else { return }
        try? data.write(to: queueURL, options: .atomic)
    }

    // MARK: - Image Processing

    private func processImageData(_ data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let normalized = image.normalizedImage()
        let resized = normalized.resized(maxDimension: 1600)
        return resized.jpegData(compressionQuality: 0.82)
    }
}

private extension UIImage {
    func normalizedImage() -> UIImage {
        if imageOrientation == .up { return self }
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        draw(in: CGRect(origin: .zero, size: size))
        let normalized = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return normalized ?? self
    }

    func resized(maxDimension: CGFloat) -> UIImage {
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension else { return self }

        let scale = maxDimension / maxSide
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resizedImage ?? self
    }
}
