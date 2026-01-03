package com.orangecountyfl.occc.data.repository

import android.content.Context
import androidx.credentials.CredentialManager
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetCredentialResponse
import com.google.android.libraries.identity.googleid.GetGoogleIdOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.data.local.TokenManager
import com.orangecountyfl.occc.data.network.*
import com.orangecountyfl.occc.domain.model.AuthResponse
import com.orangecountyfl.occc.domain.model.AuthUser
import com.orangecountyfl.occc.domain.model.NotificationPreferences
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.first
import javax.inject.Named
import javax.inject.Inject
import javax.inject.Singleton

interface AuthRepository {
    val isAuthenticated: StateFlow<Boolean>
    val currentUser: StateFlow<AuthUser?>
    suspend fun signInWithGoogle(context: android.app.Activity): DataState<AuthUser>
    suspend fun refreshToken(): DataState<Unit>
    suspend fun logout(): DataState<Unit>
    suspend fun getCurrentUser(): DataState<AuthUser>
    suspend fun registerDeviceToken(token: String): DataState<Unit>
    suspend fun updateNotificationPreferences(preferences: NotificationPreferences): DataState<Unit>
}

@Singleton
class AuthRepositoryImpl @Inject constructor(
    @ApplicationContext private val context: Context,
    private val apiService: OCCCApiService,
    @Named("auth") private val authApiService: OCCCApiService,
    private val tokenManager: TokenManager,
    private val preferencesManager: PreferencesManager
) : AuthRepository {

    private val _isAuthenticated = MutableStateFlow(tokenManager.isLoggedIn())
    override val isAuthenticated: StateFlow<Boolean> = _isAuthenticated.asStateFlow()

    private val _currentUser = MutableStateFlow<AuthUser?>(null)
    override val currentUser: StateFlow<AuthUser?> = _currentUser.asStateFlow()

    private val webClientId = BuildConfig.GOOGLE_WEB_CLIENT_ID

    override suspend fun signInWithGoogle(context: android.app.Activity): DataState<AuthUser> {
        if (!BuildConfig.AUTH_ENABLED) {
            return DataState.Error(
                DataError.Unknown(IllegalStateException("Sign-in is currently unavailable."))
            )
        }

        if (webClientId.isBlank() || webClientId.startsWith("YOUR_")) {
            return DataState.Error(
                DataError.Unknown(IllegalStateException("Missing Google web client id"))
            )
        }

        return try {
            val credentialManager = CredentialManager.create(context)

            val googleIdOption = GetGoogleIdOption.Builder()
                .setFilterByAuthorizedAccounts(false)
                .setServerClientId(webClientId)
                .build()

            val request = GetCredentialRequest.Builder()
                .addCredentialOption(googleIdOption)
                .build()

            val result = credentialManager.getCredential(
                request = request,
                context = context
            )

            handleSignInResult(result)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }

    private suspend fun handleSignInResult(result: GetCredentialResponse): DataState<AuthUser> {
        val credential = result.credential

        return when (credential) {
            is CustomCredential -> {
                if (credential.type == GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL) {
                    val googleIdTokenCredential = GoogleIdTokenCredential.createFrom(credential.data)
                    val idToken = googleIdTokenCredential.idToken

                    try {
                        val response = authApiService.login(
                            LoginRequest(
                                provider = "google",
                                idToken = idToken,
                                packageName = context.packageName
                            )
                        )

                        tokenManager.saveTokens(response.accessToken, response.refreshToken)
                        _isAuthenticated.value = true
                        _currentUser.value = response.user

                        DataState.Success(response.user)
                    } catch (e: Exception) {
                        DataState.Error(ErrorMapper.from(e))
                    }
                } else {
                    DataState.Error(DataError.Unknown(Exception("Invalid credential type")))
                }
            }
            else -> {
                DataState.Error(DataError.Unknown(Exception("Unexpected credential type")))
            }
        }
    }

    override suspend fun refreshToken(): DataState<Unit> {
        val refreshToken = tokenManager.getRefreshToken()
            ?: return DataState.Error(DataError.NotFound)

        return try {
            val response = authApiService.refreshToken(RefreshTokenRequest(refreshToken))
            tokenManager.saveTokens(response.accessToken, response.refreshToken)
            DataState.Success(Unit)
        } catch (e: Exception) {
            // If refresh fails, logout
            logout()
            DataState.Error(ErrorMapper.from(e))
        }
    }

    override suspend fun logout(): DataState<Unit> {
        return try {
            val deviceId = try {
                preferencesManager.deviceId.first()
            } catch (_: Exception) {
                null
            }

            if (!deviceId.isNullOrBlank()) {
                try {
                    apiService.unregisterDevice(deviceId)
                } catch (_: Exception) {
                    // Ignore unregister errors during logout
                }
            }

            apiService.logout()
            tokenManager.clearTokens()
            preferencesManager.clearDeviceId()
            _isAuthenticated.value = false
            _currentUser.value = null
            DataState.Success(Unit)
        } catch (e: Exception) {
            // Even if server logout fails, clear local tokens
            tokenManager.clearTokens()
            preferencesManager.clearDeviceId()
            _isAuthenticated.value = false
            _currentUser.value = null
            DataState.Success(Unit)
        }
    }

    override suspend fun getCurrentUser(): DataState<AuthUser> {
        return try {
            val user = apiService.getCurrentUser()
            _currentUser.value = user
            DataState.Success(user)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }

    override suspend fun registerDeviceToken(token: String): DataState<Unit> {
        return try {
            // Only register if user is authenticated
            if (_isAuthenticated.value) {
                val response = apiService.registerDevice(
                    com.orangecountyfl.occc.domain.model.DeviceRegistrationPayload(
                        pushToken = token,
                        platform = "android",
                        osVersion = android.os.Build.VERSION.RELEASE,
                        appVersion = context.packageManager.getPackageInfo(context.packageName, 0).versionName ?: "1.0.0",
                        deviceModel = android.os.Build.MODEL,
                        locale = java.util.Locale.getDefault().toLanguageTag(),
                        timezone = java.util.TimeZone.getDefault().id
                    )
                )
                preferencesManager.setDeviceId(response.deviceId)
            }
            DataState.Success(Unit)
        } catch (e: Exception) {
            // Silent failure - don't break the app if registration fails
            DataState.Success(Unit)
        }
    }

    override suspend fun updateNotificationPreferences(preferences: NotificationPreferences): DataState<Unit> {
        if (!_isAuthenticated.value) {
            return DataState.Success(Unit)
        }

        val deviceId = try {
            preferencesManager.deviceId.first()
        } catch (_: Exception) {
            null
        }

        if (deviceId.isNullOrBlank()) {
            return DataState.Success(Unit)
        }

        return try {
            apiService.updateDevicePreferences(deviceId, preferences)
            DataState.Success(Unit)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }
}
