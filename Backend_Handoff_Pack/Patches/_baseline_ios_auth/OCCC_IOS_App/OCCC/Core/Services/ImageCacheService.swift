import SwiftUI

/// A service for caching images in memory and on disk
final class ImageCacheService {
    static let shared = ImageCacheService()

    private let memoryCache = NSCache<NSURL, UIImage>()
    private let fileManager = FileManager.default
    private let cacheDirectory: URL

    private init() {
        // Set up memory cache limits
        memoryCache.countLimit = 100
        memoryCache.totalCostLimit = 50 * 1024 * 1024 // 50 MB

        // Set up disk cache directory
        let cachesPath = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        cacheDirectory = cachesPath.appendingPathComponent("ImageCache", isDirectory: true)

        // Create cache directory if needed
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }

    // MARK: - Public API

    /// Retrieves an image from cache (memory first, then disk)
    func image(for url: URL) -> UIImage? {
        // Check memory cache first
        if let cached = memoryCache.object(forKey: url as NSURL) {
            return cached
        }

        // Check disk cache
        let filePath = diskCachePath(for: url)
        if fileManager.fileExists(atPath: filePath.path),
           let data = try? Data(contentsOf: filePath),
           let image = UIImage(data: data) {
            // Store back in memory cache
            memoryCache.setObject(image, forKey: url as NSURL, cost: data.count)
            return image
        }

        return nil
    }

    /// Stores an image in both memory and disk cache
    func store(_ image: UIImage, for url: URL) {
        // Store in memory cache
        if let data = image.jpegData(compressionQuality: 0.8) {
            memoryCache.setObject(image, forKey: url as NSURL, cost: data.count)

            // Store on disk asynchronously
            let filePath = diskCachePath(for: url)
            DispatchQueue.global(qos: .utility).async {
                try? data.write(to: filePath)
            }
        }
    }

    /// Clears all cached images
    func clearCache() {
        memoryCache.removeAllObjects()
        try? fileManager.removeItem(at: cacheDirectory)
        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }

    /// Clears expired cache entries (older than specified days)
    func clearExpiredCache(olderThan days: Int = 7) {
        let expirationDate = Date().addingTimeInterval(-Double(days * 24 * 60 * 60))

        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }

            guard let contents = try? self.fileManager.contentsOfDirectory(
                at: self.cacheDirectory,
                includingPropertiesForKeys: [.contentModificationDateKey]
            ) else { return }

            for fileURL in contents {
                guard let attributes = try? self.fileManager.attributesOfItem(atPath: fileURL.path),
                      let modDate = attributes[.modificationDate] as? Date,
                      modDate < expirationDate else { continue }

                try? self.fileManager.removeItem(at: fileURL)
            }
        }
    }

    // MARK: - Private Helpers

    private func diskCachePath(for url: URL) -> URL {
        let filename = url.absoluteString.data(using: .utf8)?.base64EncodedString() ?? UUID().uuidString
        return cacheDirectory.appendingPathComponent(filename)
    }
}

// MARK: - Cached Async Image View

/// A SwiftUI view that displays an image from a URL with caching support
struct CachedAsyncImage<Placeholder: View>: View {
    let url: URL?
    let placeholder: () -> Placeholder

    @State private var image: UIImage?
    @State private var isLoading = false

    init(url: URL?, @ViewBuilder placeholder: @escaping () -> Placeholder) {
        self.url = url
        self.placeholder = placeholder
    }

    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                placeholder()
            }
        }
        .task(id: url) {
            await loadImage()
        }
    }

    @MainActor
    private func loadImage() async {
        guard let url = url else { return }

        // Check cache first
        if let cached = ImageCacheService.shared.image(for: url) {
            image = cached
            return
        }

        guard !isLoading else { return }
        isLoading = true

        defer { isLoading = false }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            if let downloadedImage = UIImage(data: data) {
                ImageCacheService.shared.store(downloadedImage, for: url)
                image = downloadedImage
            }
        } catch {
            // Silently fail - placeholder will remain visible
        }
    }
}

// MARK: - Convenience Extensions

extension CachedAsyncImage where Placeholder == Color {
    init(url: URL?) {
        self.init(url: url) {
            Color.gray.opacity(0.2)
        }
    }
}
