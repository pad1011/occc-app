package com.orangecountyfl.occc.data.network

import com.orangecountyfl.occc.data.local.TokenManager
import kotlinx.coroutines.runBlocking
import okhttp3.Authenticator
import okhttp3.Request
import okhttp3.Response
import okhttp3.Route
import javax.inject.Inject
import javax.inject.Named
import javax.inject.Singleton

@Singleton
class TokenAuthenticator @Inject constructor(
    private val tokenManager: TokenManager,
    @Named("auth") private val authApiService: OCCCApiService
) : Authenticator {

    override fun authenticate(route: Route?, response: Response): Request? {
        if (responseCount(response) >= MAX_AUTH_ATTEMPTS) {
            return null
        }

        val requestToken = response.request.header(AUTH_HEADER)
            ?.removePrefix(BEARER_PREFIX)
            ?: return null

        synchronized(this) {
            val latestToken = tokenManager.getAccessToken()
            if (latestToken != null && latestToken != requestToken) {
                return response.request.newBuilder()
                    .header(AUTH_HEADER, "$BEARER_PREFIX$latestToken")
                    .build()
            }

            val refreshToken = tokenManager.getRefreshToken() ?: return null
            val refreshedTokens = try {
                runBlocking {
                    authApiService.refreshToken(RefreshTokenRequest(refreshToken))
                }
            } catch (e: Exception) {
                tokenManager.clearTokens()
                return null
            }

            tokenManager.saveTokens(refreshedTokens.accessToken, refreshedTokens.refreshToken)

            return response.request.newBuilder()
                .header(AUTH_HEADER, "$BEARER_PREFIX${refreshedTokens.accessToken}")
                .build()
        }
    }

    private fun responseCount(response: Response): Int {
        var count = 1
        var prior = response.priorResponse
        while (prior != null) {
            count++
            prior = prior.priorResponse
        }
        return count
    }

    companion object {
        private const val AUTH_HEADER = "Authorization"
        private const val BEARER_PREFIX = "Bearer "
        private const val MAX_AUTH_ATTEMPTS = 2
    }
}
