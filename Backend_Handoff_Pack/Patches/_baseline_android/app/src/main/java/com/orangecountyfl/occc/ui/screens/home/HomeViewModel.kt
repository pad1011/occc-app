package com.orangecountyfl.occc.ui.screens.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.network.dataOrNull
import com.orangecountyfl.occc.data.repository.EventRepository
import com.orangecountyfl.occc.domain.model.DateRange
import com.orangecountyfl.occc.domain.model.Event
import com.orangecountyfl.occc.domain.model.OCCCAlert
import com.orangecountyfl.occc.util.FeatureFlags
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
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
    private val preferencesManager: PreferencesManager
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
}
