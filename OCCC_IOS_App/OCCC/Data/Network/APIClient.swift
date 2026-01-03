import Foundation
import UIKit

// MARK: - Request Headers for Tracing and Idempotency

/// Standard headers for API request tracing and idempotency
enum APIRequestHeaders {
    /// Header name for correlation ID (request tracing)
    static let correlationID = "X-Correlation-ID"
    /// Header name for idempotency key (duplicate prevention)
    static let requestID = "X-Request-ID"
    /// Header name for platform identifier
    static let platform = "X-Platform"
    /// Header name for app version
    static let appVersion = "X-App-Version"
    /// Header name for OS version (optional diagnostics)
    static let osVersion = "X-OS-Version"
    /// Header name for device model (optional diagnostics)
    static let deviceModel = "X-Device-Model"

    /// Generates a new UUID for request tracing
    static func generateCorrelationID() -> String {
        UUID().uuidString
    }

    /// Generates a new UUID for idempotency
    static func generateRequestID() -> String {
        UUID().uuidString
    }

    static var platformValue: String { "ios" }

    static func appVersionValue() -> String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown"
    }

    static func osVersionValue() -> String {
        UIDevice.current.systemVersion
    }

    static func deviceModelValue() -> String {
        UIDevice.current.model
    }
}

// MARK: - API Client Implementation
actor APIClient: APIClientProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let cache: CacheServiceProtocol
    private let pinningDelegate: SSLPinningDelegate?

    init(
        session: URLSession? = nil,
        decoder: JSONDecoder = .occcDecoder,
        cache: CacheServiceProtocol = CacheService()
    ) {
        if let session = session {
            self.session = session
            self.pinningDelegate = nil
        } else {
            let delegate = SSLPinningDelegate(
                pinnedKeys: AppEnvironment.sslPinKeys,
                pinnedHosts: AppEnvironment.pinnedHosts
            )
            self.pinningDelegate = delegate
            self.session = URLSession(configuration: .default, delegate: delegate, delegateQueue: nil)
        }
        self.decoder = decoder
        self.cache = cache
    }

    func request<T: Codable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        // Check cache first
        if let cached: T = await cache.get(key: endpoint.cacheKey) {
            await CrashReportingManager.shared.addBreadcrumb(
                category: "api",
                message: "Cache hit: \(endpoint.path)",
                data: ["cacheKey": endpoint.cacheKey]
            )
            return cached
        }

        // Build request
        let request = try buildRequest(from: endpoint)

        let correlationID = request.value(forHTTPHeaderField: APIRequestHeaders.correlationID)
        let requestID = request.value(forHTTPHeaderField: APIRequestHeaders.requestID)

        // Add breadcrumb for API request
        await CrashReportingManager.shared.addBreadcrumb(
            category: "api",
            message: "Request: \(endpoint.method.rawValue) \(endpoint.path)",
            data: [
                "url": request.url?.absoluteString ?? "unknown",
                "correlationId": correlationID ?? "unknown",
                "requestId": requestID ?? "none"
            ]
        )

        // Make request
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            let apiError = APIError.networkError(error)
            await CrashReportingManager.shared.captureError(apiError, context: [
                "endpoint": endpoint.path,
                "method": endpoint.method.rawValue,
                "correlationId": correlationID ?? "unknown",
                "requestId": requestID ?? "none"
            ])
            throw apiError
        }

        // Validate response
        guard let httpResponse = response as? HTTPURLResponse else {
            let error = APIError.invalidResponse
            await CrashReportingManager.shared.captureError(error, context: ["endpoint": endpoint.path])
            throw error
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let errorPayload = try? decoder.decode(APIErrorEnvelope.self, from: data)
            let error = APIError.httpError(
                statusCode: httpResponse.statusCode,
                payload: errorPayload,
                correlationID: correlationID,
                requestID: requestID
            )
            await CrashReportingManager.shared.captureError(error, context: [
                "endpoint": endpoint.path,
                "statusCode": httpResponse.statusCode,
                "errorCode": errorPayload?.code ?? "unknown",
                "correlationId": correlationID ?? "unknown",
                "requestId": requestID ?? "none"
            ])
            throw error
        }

        // Decode response
        do {
            if data.isEmpty, T.self == EmptyResponse.self {
                return EmptyResponse() as! T
            }
            let result = try decoder.decode(T.self, from: data)
            await cache.set(result, key: endpoint.cacheKey, expiration: endpoint.cacheExpiration)
            await CrashReportingManager.shared.addBreadcrumb(
                category: "api",
                message: "Success: \(endpoint.path)",
                data: ["statusCode": httpResponse.statusCode]
            )
            return result
        } catch {
            let apiError = APIError.decodingError(error)
            await CrashReportingManager.shared.captureError(apiError, context: [
                "endpoint": endpoint.path,
                "decodingError": error.localizedDescription,
                "correlationId": correlationID ?? "unknown",
                "requestId": requestID ?? "none"
            ])
            throw apiError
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
        request.allHTTPHeaderFields = endpoint.headers
        request.httpBody = endpoint.body
        request.timeoutInterval = 30

        // Add platform/app headers
        request.setValue(APIRequestHeaders.platformValue, forHTTPHeaderField: APIRequestHeaders.platform)
        request.setValue(APIRequestHeaders.appVersionValue(), forHTTPHeaderField: APIRequestHeaders.appVersion)
        request.setValue(APIRequestHeaders.osVersionValue(), forHTTPHeaderField: APIRequestHeaders.osVersion)
        request.setValue(APIRequestHeaders.deviceModelValue(), forHTTPHeaderField: APIRequestHeaders.deviceModel)

        // Add correlation ID for request tracing (all requests)
        let correlationID = APIRequestHeaders.generateCorrelationID()
        request.setValue(correlationID, forHTTPHeaderField: APIRequestHeaders.correlationID)

        // Add idempotency key for mutating requests (POST, PUT, PATCH, DELETE)
        // This prevents duplicate operations during retries
        if endpoint.method != .get {
            let requestID = APIRequestHeaders.generateRequestID()
            request.setValue(requestID, forHTTPHeaderField: APIRequestHeaders.requestID)
        }

        return request
    }

    /// Makes a request with a specific idempotency key (for retry scenarios)
    /// Use this when resuming failed operations to ensure deduplication
    func request<T: Codable & Sendable>(_ endpoint: Endpoint, idempotencyKey: String) async throws -> T {
        // Build request
        var request = try buildRequest(from: endpoint)

        // Override with provided idempotency key
        request.setValue(idempotencyKey, forHTTPHeaderField: APIRequestHeaders.requestID)

        // Add breadcrumb for API request
        await CrashReportingManager.shared.addBreadcrumb(
            category: "api",
            message: "Request (retry): \(endpoint.method.rawValue) \(endpoint.path)",
            data: [
                "url": request.url?.absoluteString ?? "unknown",
                "idempotencyKey": idempotencyKey
            ]
        )

        // Make request
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            let apiError = APIError.networkError(error)
            await CrashReportingManager.shared.captureError(apiError, context: [
                "endpoint": endpoint.path,
                "method": endpoint.method.rawValue,
                "correlationId": request.value(forHTTPHeaderField: APIRequestHeaders.correlationID) ?? "unknown",
                "requestId": idempotencyKey
            ])
            throw apiError
        }

        // Validate response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let errorPayload = try? decoder.decode(APIErrorEnvelope.self, from: data)
            throw APIError.httpError(
                statusCode: httpResponse.statusCode,
                payload: errorPayload,
                correlationID: request.value(forHTTPHeaderField: APIRequestHeaders.correlationID),
                requestID: idempotencyKey
            )
        }

        // Decode response
        if data.isEmpty, T.self == EmptyResponse.self {
            return EmptyResponse() as! T
        }
        return try decoder.decode(T.self, from: data)
    }
}

// MARK: - API Errors
enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int, payload: APIErrorEnvelope?, correlationID: String?, requestID: String?)
    case decodingError(Error)
    case networkError(Error)
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let statusCode, let payload, _, _):
            if let message = payload?.message, !message.isEmpty {
                return message
            }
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

/// Standard backend error envelope.
struct APIErrorEnvelope: Codable, Sendable {
    let code: String?
    let message: String?
    let details: [String: String]?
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
        AppEnvironment.eventsBaseURL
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

extension JSONEncoder {
    static let occcEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return encoder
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
        case .httpError(let statusCode, let payload, let correlationID, let requestID):
            if statusCode == 404 {
                return .notFound
            }
            return .api(
                statusCode: statusCode,
                code: payload?.code,
                message: payload?.message,
                details: payload?.details,
                correlationID: correlationID,
                requestID: requestID
            )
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
        AppEnvironment.apiBaseURL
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
            return "users/me"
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
            return try? JSONEncoder.occcEncoder.encode(payload)

        case .refreshToken(let refreshToken):
            let payload = ["refresh_token": refreshToken]
            return try? JSONEncoder.occcEncoder.encode(payload)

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
            return "users_me"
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
/// Endpoint for push notification device registration.
/// Uses /users/me/devices path per the unified API contract.
struct DeviceEndpoint: Endpoint {
    enum EndpointType {
        case register(token: String, deviceInfo: DeviceInfo)
        case updatePreferences(deviceId: String, preferences: NotificationPreferences)
        case unregister(deviceId: String)
    }

    let type: EndpointType

    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String {
        switch type {
        case .register:
            // Unified path per API contract: /users/me/devices
            return "users/me/devices"
        case .updatePreferences(let deviceId, _):
            return "users/me/devices/\(deviceId)/preferences"
        case .unregister(let deviceId):
            return "users/me/devices/\(deviceId)"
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
            return try? JSONEncoder.occcEncoder.encode(payload)

        case .updatePreferences(_, let preferences):
            return try? JSONEncoder.occcEncoder.encode(preferences)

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

// MARK: - POI Endpoint
struct POIEndpoint: Endpoint {
    enum EndpointType {
        case list(building: Building? = nil, floor: FloorLevel? = nil, type: POIType? = nil)
        case detail(id: String)
        case search(query: String)
    }

    let type: EndpointType

    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String {
        switch type {
        case .list:
            return "pois"
        case .detail(let id):
            return "pois/\(id)"
        case .search:
            return "pois/search"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? {
        switch type {
        case .list(let building, let floor, let type):
            var items: [URLQueryItem] = []
            if let building = building {
                items.append(URLQueryItem(name: "building", value: building.rawValue))
            }
            if let floor = floor {
                items.append(URLQueryItem(name: "floor", value: floor.rawValue))
            }
            if let type = type {
                items.append(URLQueryItem(name: "type", value: type.rawValue))
            }
            return items.isEmpty ? nil : items
        case .search(let query):
            return [URLQueryItem(name: "q", value: query)]
        case .detail:
            return nil
        }
    }

    var body: Data? { nil }

    var cacheKey: String {
        switch type {
        case .list(let building, let floor, let type):
            let buildingKey = building?.rawValue ?? "all"
            let floorKey = floor?.rawValue ?? "all"
            let typeKey = type?.rawValue ?? "all"
            return "pois_\(buildingKey)_\(floorKey)_\(typeKey)"
        case .detail(let id):
            return "poi_\(id)"
        case .search(let query):
            return "pois_search_\(query)"
        }
    }

    var cacheExpiration: TimeInterval { 60 * 30 }
}

// MARK: - Map Endpoint
struct MapEndpoint: Endpoint {
    enum EndpointType {
        case campus
        case floor(building: Building, floor: FloorLevel)
    }

    let type: EndpointType

    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String {
        switch type {
        case .campus:
            return "maps/campus"
        case .floor(let building, let floor):
            return "maps/floor/\(building.rawValue.lowercased())/\(floor.rawValue.lowercased())"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { nil }

    var cacheKey: String {
        switch type {
        case .campus:
            return "map_campus"
        case .floor(let building, let floor):
            return "map_floor_\(building.rawValue)_\(floor.rawValue)"
        }
    }

    var cacheExpiration: TimeInterval { 60 * 60 }
}

// MARK: - Alerts Endpoint
struct AlertsEndpoint: Endpoint {
    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String { "alerts" }
    var method: HTTPMethod { .get }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { nil }
    var cacheKey: String { "alerts" }
    var cacheExpiration: TimeInterval { 60 }
}

// MARK: - Weather Endpoint
struct WeatherEndpoint: Endpoint {
    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String { "weather" }
    var method: HTTPMethod { .get }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { nil }
    var cacheKey: String { "weather" }
    var cacheExpiration: TimeInterval { 60 * 10 }
}

// MARK: - Chat Endpoint
struct ChatEndpoint: Endpoint {
    let request: ChatRequest

    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String { "chat" }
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
        try? JSONEncoder.occcEncoder.encode(request)
    }

    var cacheKey: String { "chat" }
    var cacheExpiration: TimeInterval { 0 }
}

// MARK: - Emergency Endpoint
struct EmergencyEndpoint: Endpoint {
    enum EndpointType {
        case status
        case resources
    }

    let type: EndpointType

    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String {
        switch type {
        case .status:
            return "emergency/status"
        case .resources:
            return "emergency/resources"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { nil }

    var cacheKey: String {
        switch type {
        case .status:
            return "emergency_status"
        case .resources:
            return "emergency_resources"
        }
    }

    var cacheExpiration: TimeInterval { 60 }
}

// MARK: - Categories Endpoint
struct CategoriesEndpoint: Endpoint {
    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String { "categories" }
    var method: HTTPMethod { .get }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { nil }
    var cacheKey: String { "categories" }
    var cacheExpiration: TimeInterval { 60 * 60 * 12 }
}

// MARK: - Users Endpoint
struct UsersEndpoint: Endpoint {
    enum EndpointType {
        case current
    }

    let type: EndpointType

    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String {
        switch type {
        case .current:
            return "users/me"
        }
    }

    var method: HTTPMethod { .get }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { nil }
    var cacheKey: String { "users_me" }
    var cacheExpiration: TimeInterval { 60 * 5 }
}

// MARK: - Reports Endpoints
struct ReportCreateEndpoint: Endpoint {
    let request: ReportCreateRequest

    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String { "reports" }
    var method: HTTPMethod { .post }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": "application/json"]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { try? JSONEncoder.occcEncoder.encode(request) }
    var cacheKey: String { "report_create" }
    var cacheExpiration: TimeInterval { 0 }
}

struct ReportPhotoUploadEndpoint: Endpoint {
    let reportId: String
    let photo: ReportPhotoUpload

    private let formData: MultipartFormData

    init(reportId: String, photo: ReportPhotoUpload) {
        self.reportId = reportId
        self.photo = photo
        self.formData = MultipartFormData(parts: [
            MultipartPart(
                name: "file",
                filename: photo.filename,
                mimeType: photo.mimeType,
                data: photo.data
            ),
            MultipartPart(
                name: "caption",
                filename: nil,
                mimeType: "text/plain; charset=utf-8",
                data: Data((photo.caption ?? "").utf8)
            )
        ])
    }

    var baseURL: URL {
        AppEnvironment.apiBaseURL
    }

    var path: String { "reports/\(reportId)/photos" }
    var method: HTTPMethod { .post }

    var headers: [String: String] {
        var baseHeaders = ["Content-Type": formData.contentType]
        if let token = AuthTokenManager.currentAccessToken {
            baseHeaders["Authorization"] = "Bearer \(token)"
        }
        return baseHeaders
    }

    var queryItems: [URLQueryItem]? { nil }
    var body: Data? { formData.body }
    var cacheKey: String { "report_photo_\(reportId)" }
    var cacheExpiration: TimeInterval { 0 }
}

// MARK: - Supporting Models

/// Device information for registration
struct DeviceInfo: Codable, Sendable {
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
struct DeviceRegistrationPayload: Codable, Sendable {
    let pushToken: String
    let platform: String
    let osVersion: String
    let appVersion: String
    let deviceModel: String
    let locale: String
    let timezone: String
}

/// Response from device registration
struct DeviceRegistrationResponse: Codable, Sendable {
    let deviceId: String
    let createdAt: Date
    let preferences: NotificationPreferences
}

/// Notification preferences
struct NotificationPreferences: Codable, Equatable, Sendable {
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
struct AuthResponse: Codable, Sendable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    let tokenType: String
    let user: AuthUser
}

/// Authenticated user info
struct AuthUser: Codable, Identifiable, Sendable {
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

    private nonisolated static let accessTokenKey = "occc_access_token"
    private nonisolated static let refreshTokenKey = "occc_refresh_token"
    private let userKey = "occc_current_user"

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

    /// Stores authentication tokens
    func storeTokens(accessToken: String, refreshToken: String, user: AuthUser) {
        try? KeychainService.shared.save(accessToken, forKey: Self.accessTokenKey)
        try? KeychainService.shared.save(refreshToken, forKey: Self.refreshTokenKey)

        if let userData = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(userData, forKey: userKey)
        }

        currentUser = user
        isAuthenticated = true
    }

    /// Clears all authentication data
    func clearTokens() {
        try? KeychainService.shared.delete(forKey: Self.accessTokenKey)
        try? KeychainService.shared.delete(forKey: Self.refreshTokenKey)
        UserDefaults.standard.removeObject(forKey: userKey)

        currentUser = nil
        isAuthenticated = false
    }

    /// Loads stored tokens on init
    private func loadTokens() {
        if let _: String = try? KeychainService.shared.get(forKey: Self.accessTokenKey) {
            isAuthenticated = true

            if let userData = UserDefaults.standard.data(forKey: userKey),
               let user = try? JSONDecoder().decode(AuthUser.self, from: userData) {
                currentUser = user
            }
        }
    }
}
