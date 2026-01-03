package com.orangecountyfl.occc.data.network

import kotlinx.serialization.Serializable
import retrofit2.HttpException

@Serializable
data class ApiErrorResponse(
    val code: String? = null,
    val message: String? = null,
    val details: Map<String, String>? = null
)

object ApiErrorParser {
    fun from(exception: HttpException): DataError {
        val statusCode = exception.code()
        if (statusCode == 404) {
            return DataError.NotFound
        }
        val errorBody = exception.response()?.errorBody()?.string()
        val payload = errorBody?.let {
            runCatching { ApiJson.codec.decodeFromString(ApiErrorResponse.serializer(), it) }.getOrNull()
        }

        val correlationId = exception.response()?.headers()?.get(RequestHeadersInterceptor.HEADER_CORRELATION_ID)
        val requestId = exception.response()?.headers()?.get(RequestHeadersInterceptor.HEADER_REQUEST_ID)

        return DataError.Api(
            statusCode = statusCode,
            code = payload?.code,
            serverMessage = payload?.message,
            details = payload?.details,
            correlationId = correlationId,
            requestId = requestId
        )
    }
}
