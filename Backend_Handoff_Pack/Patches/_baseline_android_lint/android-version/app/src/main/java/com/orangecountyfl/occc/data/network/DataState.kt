package com.orangecountyfl.occc.data.network

/**
 * Represents the state of data loading operations.
 * Matches iOS DataState pattern.
 */
sealed class DataState<out T> {
    object Loading : DataState<Nothing>()

    data class Success<T>(
        val data: T,
        val source: DataSource = DataSource.NETWORK
    ) : DataState<T>()

    data class Error(
        val error: DataError,
        val cachedData: Any? = null
    ) : DataState<Nothing>()
}

enum class DataSource {
    NETWORK,
    CACHE,
    LOCAL
}

sealed class DataError(override val message: String) : Exception(message) {
    data class Network(val underlying: Throwable) : DataError("Network error: ${underlying.message}")
    data class Server(val statusCode: Int) : DataError("Server error: $statusCode")
    data class Api(
        val statusCode: Int,
        val code: String? = null,
        val serverMessage: String? = null,
        val details: Map<String, String>? = null,
        val correlationId: String? = null,
        val requestId: String? = null
    ) : DataError(serverMessage ?: "Server error: $statusCode")
    data class Decoding(val underlying: Throwable) : DataError("Decoding error: ${underlying.message}")
    object NotFound : DataError("Resource not found")
    data class Offline(val hasCachedData: Boolean) : DataError("You're offline")
    data class Unknown(val underlying: Throwable) : DataError("Unknown error: ${underlying.message}")

    val isRetryable: Boolean
        get() = when (this) {
            is Network -> true
            is Server -> statusCode in 500..599
            is Api -> statusCode in 500..599
            is Offline -> true
            else -> false
        }
}

/**
 * Extension to map DataState to a different type
 */
fun <T, R> DataState<T>.map(transform: (T) -> R): DataState<R> {
    return when (this) {
        is DataState.Loading -> DataState.Loading
        is DataState.Success -> DataState.Success(transform(data), source)
        is DataState.Error -> this
    }
}

/**
 * Get data from DataState if available
 */
val <T> DataState<T>.dataOrNull: T?
    get() = (this as? DataState.Success)?.data

/**
 * Check if DataState is loading
 */
val <T> DataState<T>.isLoading: Boolean
    get() = this is DataState.Loading

/**
 * Check if DataState has error
 */
val <T> DataState<T>.hasError: Boolean
    get() = this is DataState.Error

/**
 * Get error from DataState if available
 */
val <T> DataState<T>.errorOrNull: DataError?
    get() = (this as? DataState.Error)?.error
