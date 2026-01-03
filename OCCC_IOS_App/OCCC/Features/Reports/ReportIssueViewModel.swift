import Foundation
import PhotosUI
import SwiftUI

@MainActor
final class ReportIssueViewModel: ObservableObject {
    struct ReportPhotoItem: Identifiable, Hashable {
        let id = UUID()
        let image: UIImage
        var caption: String
    }

    @Published var categories: [ReportCategory] = []
    @Published var selectedCategory: ReportCategory?
    @Published var title: String = ""
    @Published var description: String = ""
    @Published var photos: [ReportPhotoItem] = []
    @Published var isSubmitting = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    private let categoryRepository: CategoryRepositoryProtocol

    init(categoryRepository: CategoryRepositoryProtocol = CategoryRepository(
        apiClient: APIClient(),
        cacheService: CacheService(),
        networkMonitor: .shared
    )) {
        self.categoryRepository = categoryRepository
    }

    func loadCategories() async {
        do {
            categories = try await categoryRepository.fetchCategories()
            if selectedCategory == nil {
                selectedCategory = categories.first
            }
        } catch {
            errorMessage = "Unable to load categories."
        }
    }

    func handleSelectedItems(_ items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                photos.append(ReportPhotoItem(image: image, caption: ""))
            }
        }
    }

    func removePhoto(_ photo: ReportPhotoItem) {
        photos.removeAll { $0.id == photo.id }
    }

    func submitReport() async {
        errorMessage = nil
        successMessage = nil

        guard let selectedCategory else {
            errorMessage = "Please select a category."
            return
        }

        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = description.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedTitle.count < 4 {
            errorMessage = "Please enter a short title."
            return
        }

        if trimmedDescription.count < 10 {
            errorMessage = "Please add more details."
            return
        }

        isSubmitting = true
        defer { isSubmitting = false }

        let draftPhotos: [ReportPhotoDraft] = photos.compactMap { photo in
            guard let data = photo.image.jpegData(compressionQuality: 0.95) else { return nil }
            return ReportPhotoDraft(
                imageData: data,
                filename: "report_photo_\(UUID().uuidString).jpg",
                caption: photo.caption.isEmpty ? nil : photo.caption
            )
        }

        let draft = ReportDraft(
            category: selectedCategory,
            title: trimmedTitle,
            description: trimmedDescription,
            photos: draftPhotos
        )

        do {
            _ = try await ReportQueueManager.shared.enqueue(draft)
            successMessage = "Report queued. We'll submit it when possible."
            resetForm()
        } catch {
            errorMessage = "Unable to queue the report. Please try again."
        }
    }

    private func resetForm() {
        title = ""
        description = ""
        photos = []
    }
}
