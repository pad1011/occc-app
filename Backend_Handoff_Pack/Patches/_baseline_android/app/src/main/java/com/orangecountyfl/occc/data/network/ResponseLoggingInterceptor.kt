package com.orangecountyfl.occc.data.network

import android.util.Log
import okhttp3.Interceptor
import okhttp3.Response

/**
 * Logs non-2xx responses with correlation metadata for backend diagnostics.
 * Avoids logging request/response bodies to prevent PII leakage.
 */
class ResponseLoggingInterceptor : Interceptor {

    override fun intercept(chain: Interceptor.Chain): Response {
        val request = chain.request()
        val response = chain.proceed(request)

        if (!response.isSuccessful) {
            val correlationId = request.header(RequestHeadersInterceptor.HEADER_CORRELATION_ID) ?: "unknown"
            val requestId = request.header(RequestHeadersInterceptor.HEADER_REQUEST_ID) ?: "none"
            val path = request.url.encodedPath
            Log.w(
                "OCCC-API",
                "HTTP ${response.code} ${request.method} $path correlationId=$correlationId requestId=$requestId"
            )
        }

        return response
    }
}
