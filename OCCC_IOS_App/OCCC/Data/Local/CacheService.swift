import Foundation
import CryptoKit

// MARK: - Cache Service Implementation
actor CacheService: CacheServiceProtocol {
    private let memoryCache = NSCache<NSString, CacheEntry>()
    private let fileManager = FileManager.default
    private let cacheDirectory: URL

    init() {
        let cachesDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        cacheDirectory = cachesDirectory.appendingPathComponent("OCCCCache")

        try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)

        // Configure memory cache
        memoryCache.countLimit = 100
        memoryCache.totalCostLimit = 50 * 1024 * 1024 // 50 MB
    }

    func get<T: Decodable & Sendable>(key: String) async -> T? {
        // Check memory cache first
        if let entry = memoryCache.object(forKey: key as NSString) {
            if !entry.isExpired {
                return try? JSONDecoder().decode(T.self, from: entry.data)
            } else {
                memoryCache.removeObject(forKey: key as NSString)
            }
        }

        // Check disk cache
        let fileURL = cacheDirectory.appendingPathComponent(key.md5Hash)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }

        guard let entry = try? JSONDecoder().decode(CacheEntry.self, from: data) else { return nil }

        if entry.isExpired {
            try? fileManager.removeItem(at: fileURL)
            return nil
        }

        // Restore to memory cache
        memoryCache.setObject(entry, forKey: key as NSString)

        return try? JSONDecoder().decode(T.self, from: entry.data)
    }

    func set<T: Encodable & Sendable>(_ value: T, key: String, expiration: TimeInterval) async {
        guard let data = try? JSONEncoder().encode(value) else { return }

        let entry = CacheEntry(
            data: data,
            expirationDate: Date().addingTimeInterval(expiration)
        )

        // Save to memory
        memoryCache.setObject(entry, forKey: key as NSString)

        // Save to disk
        let fileURL = cacheDirectory.appendingPathComponent(key.md5Hash)
        if let entryData = try? JSONEncoder().encode(entry) {
            try? entryData.write(to: fileURL)
        }
    }

    func remove(key: String) async {
        memoryCache.removeObject(forKey: key as NSString)

        let fileURL = cacheDirectory.appendingPathComponent(key.md5Hash)
        try? fileManager.removeItem(at: fileURL)
    }

    func clearAll() async {
        memoryCache.removeAllObjects()

        if let contents = try? fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil) {
            for file in contents {
                try? fileManager.removeItem(at: file)
            }
        }
    }
}

// MARK: - Cache Entry
class CacheEntry: NSObject, Codable {
    let data: Data
    let expirationDate: Date

    var isExpired: Bool {
        Date() > expirationDate
    }

    init(data: Data, expirationDate: Date) {
        self.data = data
        self.expirationDate = expirationDate
    }
}

// MARK: - String Hash Extension
extension String {
    var md5Hash: String {
        let data = Data(utf8)
        let hash = Insecure.MD5.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
    }
}
