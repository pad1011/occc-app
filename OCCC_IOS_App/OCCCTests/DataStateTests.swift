import XCTest
@testable import OCCC

final class DataStateTests: XCTestCase {

    // MARK: - DataState Tests

    func testDataState_Idle_IsNotLoading() {
        let state: DataState<String> = .idle
        XCTAssertFalse(state.isLoading)
    }

    func testDataState_Loading_IsLoading() {
        let state: DataState<String> = .loading
        XCTAssertTrue(state.isLoading)
    }

    func testDataState_Success_IsNotLoading() {
        let state: DataState<String> = .success("test")
        XCTAssertFalse(state.isLoading)
    }

    func testDataState_Error_IsNotLoading() {
        let state: DataState<String> = .error(.network(underlying: nil))
        XCTAssertFalse(state.isLoading)
    }

    func testDataState_Success_ReturnsData() {
        let state: DataState<String> = .success("test data")
        XCTAssertEqual(state.data, "test data")
    }

    func testDataState_Idle_ReturnsNilData() {
        let state: DataState<String> = .idle
        XCTAssertNil(state.data)
    }

    func testDataState_Error_ReturnsError() {
        let expectedError = DataError.network(underlying: nil)
        let state: DataState<String> = .error(expectedError)
        XCTAssertNotNil(state.error)
    }

    func testDataState_Success_HasData() {
        let state: DataState<String> = .success("test")
        XCTAssertTrue(state.hasData)
    }

    func testDataState_Idle_HasNoData() {
        let state: DataState<String> = .idle
        XCTAssertFalse(state.hasData)
    }

    // MARK: - DataError Tests

    func testDataError_Network_Id() {
        let error = DataError.network(underlying: nil)
        XCTAssertEqual(error.id, "network")
    }

    func testDataError_Offline_Id() {
        let error = DataError.offline(cachedData: true)
        XCTAssertEqual(error.id, "offline")
    }

    func testDataError_Server_Id() {
        let error = DataError.server(statusCode: 500)
        XCTAssertEqual(error.id, "server_500")
    }

    func testDataError_Decoding_Id() {
        let error = DataError.decoding(underlying: NSError(domain: "test", code: 0))
        XCTAssertEqual(error.id, "decoding")
    }

    func testDataError_NotFound_Id() {
        let error = DataError.notFound
        XCTAssertEqual(error.id, "not_found")
    }

    func testDataError_Unknown_Id() {
        let error = DataError.unknown(underlying: nil)
        XCTAssertEqual(error.id, "unknown")
    }

    // MARK: - Error Description Tests

    func testDataError_Network_HasDescription() {
        let error = DataError.network(underlying: nil)
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("connect"))
    }

    func testDataError_OfflineWithCache_HasDescriptionWithCachedData() {
        let error = DataError.offline(cachedData: true)
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("cached"))
    }

    func testDataError_OfflineWithoutCache_HasDescription() {
        let error = DataError.offline(cachedData: false)
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("offline"))
    }

    func testDataError_Server_HasDescriptionWithStatusCode() {
        let error = DataError.server(statusCode: 503)
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("503"))
    }

    // MARK: - isRetryable Tests

    func testDataError_Network_IsRetryable() {
        let error = DataError.network(underlying: nil)
        XCTAssertTrue(error.isRetryable)
    }

    func testDataError_Server_IsRetryable() {
        let error = DataError.server(statusCode: 500)
        XCTAssertTrue(error.isRetryable)
    }

    func testDataError_Unknown_IsRetryable() {
        let error = DataError.unknown(underlying: nil)
        XCTAssertTrue(error.isRetryable)
    }

    func testDataError_Offline_IsNotRetryable() {
        let error = DataError.offline(cachedData: false)
        XCTAssertFalse(error.isRetryable)
    }

    func testDataError_Decoding_IsNotRetryable() {
        let error = DataError.decoding(underlying: NSError(domain: "test", code: 0))
        XCTAssertFalse(error.isRetryable)
    }

    func testDataError_NotFound_IsNotRetryable() {
        let error = DataError.notFound
        XCTAssertFalse(error.isRetryable)
    }

    // MARK: - Icon Tests

    func testDataError_Network_HasWifiSlashIcon() {
        let error = DataError.network(underlying: nil)
        XCTAssertEqual(error.icon, "wifi.slash")
    }

    func testDataError_Offline_HasWifiSlashIcon() {
        let error = DataError.offline(cachedData: false)
        XCTAssertEqual(error.icon, "wifi.slash")
    }

    func testDataError_Server_HasCloudIcon() {
        let error = DataError.server(statusCode: 500)
        XCTAssertEqual(error.icon, "exclamationmark.icloud")
    }

    func testDataError_NotFound_HasMagnifyingGlassIcon() {
        let error = DataError.notFound
        XCTAssertEqual(error.icon, "magnifyingglass")
    }

    // MARK: - DataError.from(APIError) Tests

    func testDataErrorFrom_NetworkError() {
        let apiError = APIError.networkError(NSError(domain: "test", code: -1))
        let dataError = DataError.from(apiError)

        if case .network = dataError {
            // Success
        } else {
            XCTFail("Expected .network error")
        }
    }

    func testDataErrorFrom_HttpError404() {
        let apiError = APIError.httpError(statusCode: 404)
        let dataError = DataError.from(apiError)

        if case .notFound = dataError {
            // Success
        } else {
            XCTFail("Expected .notFound error")
        }
    }

    func testDataErrorFrom_HttpError500() {
        let apiError = APIError.httpError(statusCode: 500)
        let dataError = DataError.from(apiError)

        if case .server(let statusCode) = dataError {
            XCTAssertEqual(statusCode, 500)
        } else {
            XCTFail("Expected .server error")
        }
    }

    func testDataErrorFrom_DecodingError() {
        let underlyingError = NSError(domain: "decoding", code: 0)
        let apiError = APIError.decodingError(underlyingError)
        let dataError = DataError.from(apiError)

        if case .decoding = dataError {
            // Success
        } else {
            XCTFail("Expected .decoding error")
        }
    }

    func testDataErrorFrom_NoData() {
        let apiError = APIError.noData
        let dataError = DataError.from(apiError)

        if case .notFound = dataError {
            // Success
        } else {
            XCTFail("Expected .notFound error")
        }
    }
}
