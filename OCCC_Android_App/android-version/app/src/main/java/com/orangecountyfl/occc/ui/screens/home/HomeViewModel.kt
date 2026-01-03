package com.orangecountyfl.occc.ui.screens.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.repository.AlertsRepository
import com.orangecountyfl.occc.data.repository.EmergencyRepository
import com.orangecountyfl.occc.data.repository.EventRepository
import com.orangecountyfl.occc.data.repository.WeatherRepository
import com.orangecountyfl.occc.domain.model.DateRange
import com.orangecountyfl.occc.domain.model.Event
import com.orangecountyfl.occc.domain.model.EmergencyLevel
import com.orangecountyfl.occc.domain.model.EmergencyStatus
import com.orangecountyfl.occc.domain.model.OCCCAlert
import com.orangecountyfl.occc.domain.model.AlertPriority
import com.orangecountyfl.occc.domain.model.AlertType
import com.orangecountyfl.occc.util.FeatureFlags
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import java.time.LocalDateTime
import javax.inject.Inject

enum class UserRole {
    ATTENDEE,
    PLANNER,
    EXHIBITOR
}

data class HomeUiState(
    val selectedRole: UserRole = UserRole.ATTENDEE,
    val featuredEvents: List<Event> = emptyList(),
    val upcomingEvents: List<Event> = emptyList(),
    val currentAlert: OCCCAlert? = null,
    val isLoading: Boolean = false,
    val isDemoMode: Boolean = false,
    val isChatEnabled: Boolean = false,
    val isWeatherEnabled: Boolean = false,
    val error: String? = null,
    val notificationCount: Int = 4, // Demo default
    val weather: WeatherData = WeatherData()
)

data class WeatherData(
    val temperature: Int = 72,
    val condition: String = "Clear Skies",
    val location: String = "Orlando, FL"
)

@HiltViewModel
class HomeViewModel @Inject constructor(
    private val eventRepository: EventRepository,
    private val preferencesManager: PreferencesManager,
    private val alertsRepository: AlertsRepository,
    private val emergencyRepository: EmergencyRepository,
    private val weatherRepository: WeatherRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow(HomeUiState())
    val uiState: StateFlow<HomeUiState> = _uiState.asStateFlow()

    init {
        loadData()
        observeDemoMode()
    }

    private fun observeDemoMode() {
        viewModelScope.launch {
            preferencesManager.isDemoMode.collect { isDemoMode ->
                _uiState.update {
                    it.copy(
                        isDemoMode = isDemoMode,
                        isChatEnabled = FeatureFlags.isChatEnabled(isDemoMode),
                        isWeatherEnabled = FeatureFlags.isWeatherEnabled(isDemoMode)
                    )
                }
            }
        }
    }

    fun loadData() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }

            // Load featured events
            when (val result = eventRepository.getFeaturedEvents()) {
                is DataState.Success -> {
                    _uiState.update { it.copy(featuredEvents = result.data) }
                }
                is DataState.Error -> {
                    _uiState.update { it.copy(error = result.error.message) }
                }
                else -> {}
            }

            // Load upcoming events
            when (val result = eventRepository.getEvents(DateRange.thisMonth())) {
                is DataState.Success -> {
                    _uiState.update {
                        it.copy(
                            upcomingEvents = result.data.take(5),
                            isLoading = false
                        )
                    }
                }
                is DataState.Error -> {
                    _uiState.update {
                        it.copy(
                            error = result.error.message,
                            isLoading = false
                        )
                    }
                }
                else -> {}
            }

            if (BuildConfig.LIVE_DATA_ENABLED) {
                loadAlerts()
                loadWeather()
            }
        }
    }

    fun selectRole(role: UserRole) {
        _uiState.update { it.copy(selectedRole = role) }
    }

    fun dismissAlert() {
        _uiState.update { it.copy(currentAlert = null) }
    }

    fun refresh() {
        loadData()
    }

    private fun loadAlerts() {
        viewModelScope.launch {
            val emergency = emergencyRepository.getStatus()
            if (emergency is DataState.Success) {
                val emergencyAlert = emergencyAlertFrom(emergency.data)
                if (emergencyAlert != null) {
                    _uiState.update { it.copy(currentAlert = emergencyAlert) }
                    return@launch
                }
            }

            when (val alerts = alertsRepository.getAlerts()) {
                is DataState.Success -> {
                    val sorted = alerts.data.sortedByDescending { it.priority }
                    _uiState.update { it.copy(currentAlert = sorted.firstOrNull()) }
                }
                is DataState.Error -> {
                    _uiState.update { it.copy(error = alerts.error.message) }
                }
                else -> {}
            }
        }
    }

    private fun loadWeather() {
        viewModelScope.launch {
            if (!_uiState.value.isWeatherEnabled) {
                return@launch
            }
            when (val weatherResult = weatherRepository.getWeather()) {
                is DataState.Success -> {
                    val data = weatherResult.data
                    _uiState.update {
                        it.copy(
                            weather = WeatherData(
                                temperature = data.currentTemp,
                                condition = data.condition,
                                location = "Orlando, FL"
                            )
                        )
                    }
                }
                is DataState.Error -> {
                    _uiState.update { it.copy(error = weatherResult.error.message) }
                }
                else -> {}
            }
        }
    }

    private fun emergencyAlertFrom(status: EmergencyStatus): OCCCAlert? {
        if (!status.active) return null

        val priority = when (status.level) {
            EmergencyLevel.CRITICAL -> AlertPriority.HIGH
            EmergencyLevel.WARNING -> AlertPriority.MEDIUM
            EmergencyLevel.INFO -> AlertPriority.LOW
            null -> AlertPriority.HIGH
        }

        return OCCCAlert(
            id = "emergency_status",
            title = status.title ?: "Emergency Alert",
            message = status.message ?: "Please follow OCCC staff instructions.",
            type = AlertType.EMERGENCY,
            priority = priority,
            createdAt = status.updatedAt ?: LocalDateTime.now(),
            expiresAt = null,
            actionUrl = null,
            actionLabel = null
        )
    }
}
