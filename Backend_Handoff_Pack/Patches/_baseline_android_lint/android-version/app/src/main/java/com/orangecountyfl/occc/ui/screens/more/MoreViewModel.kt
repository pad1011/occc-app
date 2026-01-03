package com.orangecountyfl.occc.ui.screens.more

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.data.repository.AuthRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

data class MoreUiState(
    val isLoggedIn: Boolean = false,
    val userName: String? = null,
    val userEmail: String? = null,
    val appVersion: String = BuildConfig.VERSION_NAME,
    val selectedLanguage: String = "English",
    val highContrastMode: Boolean = false,
    val reduceMotion: Boolean = false,
    val voiceGuidance: Boolean = true,
    val useInteractiveMap: Boolean = true,
    val isDemoMode: Boolean = false,
    val showDeveloperOptions: Boolean = BuildConfig.DEBUG
)

@HiltViewModel
class MoreViewModel @Inject constructor(
    private val authRepository: AuthRepository,
    private val preferencesManager: PreferencesManager
) : ViewModel() {

    private val _uiState = MutableStateFlow(MoreUiState())
    val uiState: StateFlow<MoreUiState> = _uiState.asStateFlow()

    init {
        observeAuthState()
        observePreferences()
    }

    private fun observeAuthState() {
        viewModelScope.launch {
            combine(
                authRepository.isAuthenticated,
                authRepository.currentUser
            ) { isAuth, user ->
                Pair(isAuth, user)
            }.collect { (isAuth, user) ->
                _uiState.update {
                    it.copy(
                        isLoggedIn = isAuth,
                        userName = user?.name,
                        userEmail = user?.email
                    )
                }
            }
        }
    }

    private fun observePreferences() {
        viewModelScope.launch {
            combine(
                preferencesManager.highContrastMode,
                preferencesManager.reduceMotion,
                preferencesManager.voiceGuidance,
                preferencesManager.useInteractiveMap,
                preferencesManager.isDemoMode,
                preferencesManager.selectedLanguage
            ) { values ->
                MoreUiState(
                    highContrastMode = values[0] as Boolean,
                    reduceMotion = values[1] as Boolean,
                    voiceGuidance = values[2] as Boolean,
                    useInteractiveMap = values[3] as Boolean,
                    isDemoMode = values[4] as Boolean,
                    selectedLanguage = getLanguageDisplayName(values[5] as String)
                )
            }.collect { prefs ->
                _uiState.update { current ->
                    current.copy(
                        highContrastMode = prefs.highContrastMode,
                        reduceMotion = prefs.reduceMotion,
                        voiceGuidance = prefs.voiceGuidance,
                        useInteractiveMap = prefs.useInteractiveMap,
                        isDemoMode = prefs.isDemoMode,
                        selectedLanguage = prefs.selectedLanguage
                    )
                }
            }
        }
    }

    fun setHighContrastMode(enabled: Boolean) {
        viewModelScope.launch {
            preferencesManager.setHighContrastMode(enabled)
        }
    }

    fun setReduceMotion(enabled: Boolean) {
        viewModelScope.launch {
            preferencesManager.setReduceMotion(enabled)
        }
    }

    fun setVoiceGuidance(enabled: Boolean) {
        viewModelScope.launch {
            preferencesManager.setVoiceGuidance(enabled)
        }
    }

    fun setUseInteractiveMap(enabled: Boolean) {
        viewModelScope.launch {
            preferencesManager.setUseInteractiveMap(enabled)
        }
    }

    fun setDemoMode(enabled: Boolean) {
        viewModelScope.launch {
            preferencesManager.setDemoMode(enabled)
        }
    }

    fun setLanguage(languageCode: String) {
        viewModelScope.launch {
            preferencesManager.setSelectedLanguage(languageCode)
        }
    }

    private fun getLanguageDisplayName(code: String): String {
        return when (code) {
            "en" -> "English"
            "es" -> "Español"
            "fr" -> "Français"
            "pt" -> "Português"
            else -> "English"
        }
    }
}
