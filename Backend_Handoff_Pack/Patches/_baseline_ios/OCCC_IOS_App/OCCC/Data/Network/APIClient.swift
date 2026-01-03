import Foundation
import UIKit

// MARK: - API Client Implementation
class APIClient: APIClientProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let cache: CacheServiceProtocol

    init(
        session: URLSession = .shared,
        decoder: JSONDecoder = .occcDecoder,
        cache: CacheServiceProtocol = CacheService()
    ) {
        self.session = session
        self.decoder = decoder
        self.cache = cache
    }

    func request<T: Codable>(_ endpoint: Endpoint) async throws -> T {
        try await request(endpoint, allowRefresh: true)
    }

    private func request<T: Codable>(_ endpoint: Endpoint, allowRefresh: Bool) async throws -> T {
        // Check cache first
        if endpoint.cacheExpiration > 0, let cached: T = cache.get(key: endpoint.cacheKey) {
            CrashReportingManager.shared.addBreadcrumb(
                category: "api",
                message: "Cache hit: \(endpoint.path)",
                data: ["cacheKey": endpoint.cacheKey]
            )
            return cached
        }

        // Build request
        let request = try buildRequest(from: endpoint)

        // Add breadcrumb for API request
        CrashReportingManager.shared.addBreadcrumb(
            category: "api",
            message: "Request: \(endpoint.method.rawValue) \(endpoint.path)",
            data: ["url": request.url?.absoluteString ?? "unknown"]
        )

        // Make request
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            let apiError = APIError.networkError(error)
            CrashReportingManager.shared.captureError(apiError, context: [
                "endpoint": endpoint.path,
                "method": endpoint.method.rawValue
            ])
            throw apiError
        }

        // Validate response
        guard let httpResponse = response as? HTTPURLResponse else {
            let error = APIError.invalidResponse
            CrashReportingManager.shared.captureError(error, context: ["endpoint": endpoint.path])
            throw error
        }

        if httpResponse.statusCode == 401, allowRefresh, await refreshTokens() {
            return try await request(endpoint, allowRefresh: false)
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let error = APIError.httpError(statusCode: httpResponse.statusCode)
            CrashReportingManager.shared.captureError(error, context: [
                "endpoint": endpoint.path,
                "statusCode": httpResponse.statusCode
            ])
            throw error
        }

        // Decode response
        do {
            let result = try decoder.decode(T.self, from: data)
            if endpoint.cacheExpiration > 0 {
                cache.set(result, key: endpoint.cacheKey, expiration: endpoint.cacheExpiration)
            }
            CrashReportingManager.shared.addBreadcrumb(
                category: "api",
                message: "Success: \(endpoint.path)",
                data: ["statusCode": httpResponse.statusCode]
            )
            return result
        } catch {
            let apiError = APIError.decodingError(error)
            CrashReportingManager.shared.captureError(apiError, context: [
                "endpoint": endpoint.path,
                "decodingError": error.localizedDescription
            ])
            throw apiError
        }
    }

    private func refreshTokens() async -> Bool {
        guard let refreshToken = AuthTokenManager.currentRefreshToken else {
            return false
        }

        do {
            let endpoint = AuthEndpoint(type: .refreshToken(refreshToken: refreshToken))
            let response: AuthResponse = try await request(endpoint, allowRefresh: false)
            await MainActor.run {
                AuthTokenManager.shared.storeTokens(
                    accessToken: response.accessToken,
                    refreshToken: response.refreshToken,
                    user: response.user
                )
            }
            return true
        } catch {
            await MainActor.run {
                AuthTokenManager.shared.clearTokens()
            }
            return false
        }
    }

    private func buildRequest(from endpoint: Endpoint) throws -> URLRequest {
        var components = URLComponents(url: endpoint.baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: true)
        components?.queryItems = endpoint.queryItems

        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.allHTTPHeaderFields = buildHeaders(endpoint.headers)
        request.httpBody = endpoint.body
        request.timeoutInterval = 30

        return request
    }

    private func buildHeaders(_ endpointHeaders: [String: String]) -> [String: String] {
        var headers = defaultHeaders()
        for (key, value) in endpointHeaders {
            headers[key] = value
        }
        return headers
    }

    private func defaultHeaders() -> [String: String] {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

        return [
            "Accept": "application/json",
            "Accept-Language": Locale.current.identifier,
            "X-Platform": "ios",
            "X-App-Version": version,
            "X-App-Build": build,
            "X-OS-Version": UIDevice.current.systemVersion,
            "X-Device-Model": UIDevice.current.model,
            "X-Request-Id": UUID().uuidString
        ]
    }
}

// MARK: - API Errors
enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case networkError(Error)
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let statusCode):
            return "Server error: \(statusCode)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .noData:
            return "No data received"
        }
    }
}

// MARK: - Events Endpoint
struct EventsEndpoint: Endpoint {
    enum EndpointType {
        case fetchEvents(dateRange: DateRange, categories: [String]?)
        case eventDetail(id: String)
        case search(query: String)
        case featured
    }

    let type: EndpointType

    var baseURL: URL {
        // swiftlint:disable:next force_unwrapping
        URL(string: "https://events.occc.net/includes/rest_v2")!
    }

    var path: String {
        switch type {
        case .fetchEvents:
            return "plugins_events_events_by_date/find/"
        case .eventDetail(let id):
            return "plugins_events_events/\(id)"
        case .search:
            return "plugins_events_events/search/"
        case .featured:
            return "plugins_events_events/featured/"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String] {
        ["Content-Type": "application/json"]
    }

    var queryItems: [URLQueryItem]? {
        switch type {
        case .fetchEvents(let dateRange, let categories):
            var items = [
                URLQueryItem(name: "startDate", value: ISO8601DateFormatter().string(from: dateRange.start)),
                URLQueryItem(name: "endDate", value: ISO8601DateFormatter().string(from: dateRange.end))
            ]
            if let categories = categories {
                items.append(URLQueryItem(name: "categories", value: categories.joined(separator: ",")))
            }
            return items
        case .search(let query):
            return [URLQueryItem(name: "q", value: query)]
        default:
            return nil
        }
    }

    var body: Data? { nil }

    var cacheKey: String {
        switch type {
        case .fetchEvents(let dateRange, _):
            return "events_\(dateRange.start.timeIntervalSince1970)_\(dateRange.end.timeIntervalSince1970)"
        case .eventDetail(let id):
            return "event_\(id)"
        case .search(let query):
            return "search_\(query)"
        case .featured:
            return "events_featured"
        }
    }

    var cacheExpiration: TimeInterval {
        switch type {
        case .fetchEvents, .featured:
            return 60 * 60 // 1 hour
        case .eventDetail:
            return 60 * 60 * 24 // 24 hours
        case .search:
            return 60 * 5 // 5 minutes
        }
    }
}

// MARK: - JSON Decoder Extension
extension JSONDecoder {
    static let occcDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }()
}

// MARK: - DataError Extension for APIError conversion
extension DataError {
    /// Creates a DataError from an APIError
    static func from(_ apiError: APIError) -> DataError {
        switch apiError {
        case .invalidURL:
            return .unknown(underlying: apiError)
        case .invalidResponse:
            return .server(statusCode: 0)
        case .httpError(let statusCode):
            if statusCode == 404 {
                return .notFound
            }
            return .server(statusCode: statusCode)
        case .decodingError(let error):
            return .decoding(underlying: error)
        case .networkError(let error):
            return .network(underlying: error)
        case .noData:
            return .notFound
        }
    }
}

// MARK: - Authentication Endpoint
struct AuthEndpoint: Endpoint {
    enum EndpointType {
        case signInWithApple(identityToken: String, authorizationCode: String)
        case refreshToken(refreshToken: String)
        case logout
        case getCurrentUser
    }

    let type: EndpointType

    var baseURL: URL {
        // swiftlint:disable:next force_unwrapping
        URL(string: "https://api.occc.net/v1")!
    }

    var path: String {
        switch type {
        case .signInWithApple:
            return "auth/apple"
        case .refreshToken:
            return "auth/refresh"
        case .logout:
            return "auth/logout"
        case .getCurrentUser:
            return "auth/me"
        }
    }

    var method: HTTPMethod {
        switch type {
        case .signInWithApple, .refreshToken:
            return .post
        case .logout:
            return .delete
        case .getCurrentUser:
            return .get
        }
    }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]

        // Add authorization header for authenticated endpoints
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }

        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }

    var body: Data? {
        switch type {
        case .signInWithApple(let identityToken, let authorizationCode):
            let payload = [
                "identity_token": identityToken,
                "authorization_code": authorizationCode,
                "platform": "ios",
                "bundle_id": Bundle.main.bundleIdentifier ?? "com.occc.app"
            ]
            return try? JSONEncoder().encode(payload)

        case .refreshToken(let refreshToken):
            let payload = ["refresh_token": refreshToken]
            return try? JSONEncoder().encode(payload)

        case .logout, .getCurrentUser:
            return nil
        }
    }

    var cacheKey: String {
        switch type {
        case .signInWithApple:
            return "auth_apple"
        case .refreshToken:
            return "auth_refresh"
        case .logout:
            return "auth_logout"
        case .getCurrentUser:
            return "auth_me"
        }
    }

    var cacheExpiration: TimeInterval {
        switch type {
        case .getCurrentUser:
            return 60 * 5 // 5 minutes
        default:
            return 0 // No caching for auth operations
        }
    }
}

// MARK: - Device Registration Endpoint
struct DeviceEndpoint: Endpoint {
    enum EndpointType {
        case register(token: String, deviceInfo: DeviceInfo)
        case updatePreferences(deviceId: String, preferences: NotificationPreferences)
        case unregister(deviceId: String)
    }

    let type: EndpointType

    var baseURL: URL {
        // swiftlint:disable:next force_unwrapping
        URL(string: "https://api.occc.net/v1")!
    }

    var path: String {
        switch type {
        case .register:
            return "devices"
        case .updatePreferences(let deviceId, _):
            return "devices/\(deviceId)/preferences"
        case .unregister(let deviceId):
            return "devices/\(deviceId)"
        }
    }

    var method: HTTPMethod {
        switch type {
        case .register:
            return .post
        case .updatePreferences:
            return .put
        case .unregister:
            return .delete
        }
    }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]

        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }

        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }

    var body: Data? {
        switch type {
        case .register(let token, let deviceInfo):
            let payload = DeviceRegistrationPayload(
                pushToken: token,
                platform: "ios",
                osVersion: deviceInfo.osVersion,
                appVersion: deviceInfo.appVersion,
                deviceModel: deviceInfo.model,
                locale: deviceInfo.locale,
                timezone: deviceInfo.timezone
            )
            return try? JSONEncoder().encode(payload)

        case .updatePreferences(_, let preferences):
            return try? JSONEncoder().encode(preferences)

        case .unregister:
            return nil
        }
    }

    var cacheKey: String {
        switch type {
        case .register:
            return "device_register"
        case .updatePreferences(let deviceId, _):
            return "device_prefs_\(deviceId)"
        case .unregister:
            return "device_unregister"
        }
    }

    var cacheExpiration: TimeInterval { 0 } // No caching for device operations
}

// MARK: - Live Activity Endpoint
struct LiveActivityEndpoint: Endpoint {
    enum EndpointType {
        case register(eventId: String, token: String, deviceId: String?)
    }

    let type: EndpointType

    var baseURL: URL {
        // swiftlint:disable:next force_unwrapping
        URL(string: "https://api.occc.net/v1")!
    }

    var path: String {
        switch type {
        case .register:
            return "live-activities"
        }
    }

    var method: HTTPMethod { .post }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]

        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }

        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }

    var body: Data? {
        switch type {
        case .register(let eventId, let token, let deviceId):
            let payload = LiveActivityRegistrationPayload(
                eventId: eventId,
                pushToken: token,
                deviceId: deviceId,
                platform: "ios",
                osVersion: UIDevice.current.systemVersion,
                appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0",
                deviceModel: UIDevice.current.model
            )
            return try? JSONEncoder().encode(payload)
        }
    }

    var cacheKey: String { "live_activity_register" }
    var cacheExpiration: TimeInterval { 0 }
}

// MARK: - Supporting Models

/// Device information for registration
struct DeviceInfo: Codable {
    let osVersion: String
    let appVersion: String
    let model: String
    let locale: String
    let timezone: String

    static var current: DeviceInfo {
        DeviceInfo(
            osVersion: UIDevice.current.systemVersion,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0",
            model: UIDevice.current.model,
            locale: Locale.current.identifier,
            timezone: TimeZone.current.identifier
        )
    }
}

/// Payload for device registration
struct DeviceRegistrationPayload: Codable {
    let pushToken: String
    let platform: String
    let osVersion: String
    let appVersion: String
    let deviceModel: String
    let locale: String
    let timezone: String
}

/// Response from device registration
struct DeviceRegistrationResponse: Codable {
    let deviceId: String
    let createdAt: Date
    let preferences: NotificationPreferences
}

struct LiveActivityRegistrationPayload: Codable {
    let eventId: String
    let pushToken: String
    let deviceId: String?
    let platform: String
    let osVersion: String
    let appVersion: String
    let deviceModel: String
}

/// Notification preferences
struct NotificationPreferences: Codable {
    var eventReminders: Bool
    var parkingAlerts: Bool
    var announcements: Bool
    var emergencyAlerts: Bool
    var marketingUpdates: Bool

    static var defaults: NotificationPreferences {
        NotificationPreferences(
            eventReminders: true,
            parkingAlerts: true,
            announcements: true,
            emergencyAlerts: true,
            marketingUpdates: false
        )
    }
}

/// Authentication response
struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    let tokenType: String
    let user: AuthUser
}

/// Authenticated user info
struct AuthUser: Codable, Identifiable {
    let id: String
    let email: String?
    let name: String?
    let createdAt: Date
}

// MARK: - Auth Token Manager
/// Manages authentication tokens securely
@MainActor
class AuthTokenManager: ObservableObject {
    static let shared = AuthTokenManager()

    @Published private(set) var isAuthenticated: Bool = false
    @Published private(set) var currentUser: AuthUser?

    private static let accessTokenKey = "occc_access_token"
    private static let refreshTokenKey = "occc_refresh_token"
    private static let userKey = KeychainKeys.authUser

    private init() {
        loadTokens()
    }

    var accessToken: String? {
        try? KeychainService.shared.get(forKey: Self.accessTokenKey)
    }

    var refreshToken: String? {
        try? KeychainService.shared.get(forKey: Self.refreshTokenKey)
    }

    /// Thread-safe static access to token for non-MainActor contexts (reads directly from keychain)
    nonisolated static var currentAccessToken: String? {
        try? KeychainService.shared.get(forKey: accessTokenKey)
    }

    /// Thread-safe static access to refresh token for non-MainActor contexts
    nonisolated static var currentRefreshToken: String? {
        try? KeychainService.shared.get(forKey: refreshTokenKey)
    }

    /// Stores authentication tokens
    func storeTokens(accessToken: String, refreshToken: String, user: AuthUser) {
        try? KeychainService.shared.save(accessToken, forKey: Self.accessTokenKey)
        try? KeychainService.shared.save(refreshToken, forKey: Self.refreshTokenKey)
        try? KeychainService.shared.save(user, forKey: Self.userKey)

        currentUser = user
        isAuthenticated = true
    }

    /// Clears all authentication data
    func clearTokens() {
        try? KeychainService.shared.delete(forKey: Self.accessTokenKey)
        try? KeychainService.shared.delete(forKey: Self.refreshTokenKey)
        try? KeychainService.shared.delete(forKey: Self.userKey)

        currentUser = nil
        isAuthenticated = false
    }

    /// Loads stored tokens on init
    private func loadTokens() {
        if let _: String = try? KeychainService.shared.get(forKey: Self.accessTokenKey) {
            isAuthenticated = true
            if let user: AuthUser = try? KeychainService.shared.get(forKey: Self.userKey) {
                currentUser = user
            }
        }
    }
}
