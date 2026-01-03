package com.orangecountyfl.occc.data.network

import android.os.Build
import com.orangecountyfl.occc.BuildConfig
import okhttp3.Interceptor
import okhttp3.Response
import java.util.Locale
import java.util.UUID

/**
 * Interceptor that adds standard headers to all API requests.
 *
 * Headers added:
 * - X-Correlation-ID: Unique ID for request tracing across systems (all requests)
 * - X-Request-ID: Idempotency key for duplicate prevention (POST/PUT/PATCH/DELETE only)
 * - Platform and device info for debugging
 *
 * Backend should:
 * 1. Log X-Correlation-ID for request tracing
 * 2. Use X-Request-ID to deduplicate mutating operations
 */
class RequestHeadersInterceptor : Interceptor {

    companion object {
        const val HEADER_CORRELATION_ID = "X-Correlation-ID"
        const val HEADER_REQUEST_ID = "X-Request-ID"
    }

    override fun intercept(chain: Interceptor.Chain): Response {
        val request = chain.request()
        val correlationId = UUID.randomUUID().toString()

        val requestBuilder = request.newBuilder()
            .header("Accept", "application/json")
            .header("Accept-Language", Locale.getDefault().toLanguageTag())
            .header("X-Platform", "android")
            .header("X-App-Version", BuildConfig.VERSION_NAME)
            .header("X-App-Version-Code", BuildConfig.VERSION_CODE.toString())
            .header("X-OS-Version", Build.VERSION.RELEASE ?: "unknown")
            .header("X-Device-Model", Build.MODEL ?: "unknown")
            // Correlation ID for request tracing (all requests)
            .header(HEADER_CORRELATION_ID, correlationId)

        if (request.header("Content-Type").isNullOrBlank()) {
            requestBuilder.header("Content-Type", "application/json")
        }

        // Add idempotency key only for mutating requests (POST, PUT, PATCH, DELETE)
        // This prevents duplicate operations during network retries
        val method = request.method.uppercase()
        if (method in listOf("POST", "PUT", "PATCH", "DELETE")) {
            val existingId = request.header(HEADER_REQUEST_ID)
            if (existingId.isNullOrBlank()) {
                val requestId = UUID.randomUUID().toString()
                requestBuilder.header(HEADER_REQUEST_ID, requestId)
            }
        }

        return chain.proceed(requestBuilder.build())
    }
}
