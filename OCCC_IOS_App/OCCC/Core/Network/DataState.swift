import Foundation

/// Represents the state of data loading operations
enum DataState<T> {
    case idle
    case loading
    case success(T)
    case error(DataError)

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    var data: T? {
        if case .success(let data) = self { return data }
        return nil
    }

    var error: DataError? {
        if case .error(let error) = self { return error }
        return nil
    }

    var hasData: Bool {
        data != nil
    }
}

/// Comprehensive error type for data operations
enum DataError: Error, LocalizedError, Identifiable {
    case network(underlying: Error?)
    case offline(cachedData: Bool)
    case server(statusCode: Int)
    case api(statusCode: Int, code: String?, message: String?, details: [String: String]?, correlationID: String?, requestID: String?)
    case decoding(underlying: Error)
    case notFound
    case unknown(underlying: Error?)

    var id: String {
        switch self {
        case .network: return "network"
        case .offline: return "offline"
        case .server(let code): return "server_\(code)"
        case .api(let statusCode, let code, _, _, _, _):
            return "api_\(statusCode)_\(code ?? "unknown")"
        case .decoding: return "decoding"
        case .notFound: return "not_found"
        case .unknown: return "unknown"
        }
    }

    var errorDescription: String? {
        switch self {
        case .network:
            return "Unable to connect to the server. Please check your internet connection."
        case .offline(let hasCachedData):
            if hasCachedData {
                return "You're offline. Showing cached data."
            }
            return "You're offline. Please connect to the internet to load content."
        case .server(let statusCode):
            return "Server error (\(statusCode)). Please try again later."
        case .api(_, _, let message, _, _, _):
            if let message = message, !message.isEmpty {
                return message
            }
            return "The server returned an error. Please try again."
        case .decoding:
            return "Unable to process the server response. Please try again."
        case .notFound:
            return "The requested content was not found."
        case .unknown:
            return "An unexpected error occurred. Please try again."
        }
    }

    var isRetryable: Bool {
        switch self {
        case .network, .server, .api, .unknown:
            return true
        case .offline, .decoding, .notFound:
            return false
        }
    }

    var icon: String {
        switch self {
        case .network, .offline:
            return "wifi.slash"
        case .server, .api:
            return "exclamationmark.icloud"
        case .decoding, .unknown:
            return "exclamationmark.triangle"
        case .notFound:
            return "magnifyingglass"
        }
    }

}

/// Result type that includes both data and potential warnings
struct DataResult<T> {
    let data: T
    let source: DataSource
    let warning: String?

    enum DataSource {
        case network
        case cache
        case local
    }

    var isFromCache: Bool {
        source == .cache
    }
}
