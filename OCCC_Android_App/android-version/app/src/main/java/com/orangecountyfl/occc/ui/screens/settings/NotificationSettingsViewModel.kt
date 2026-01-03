package com.orangecountyfl.occc.ui.screens.settings

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.repository.AuthRepository
import com.orangecountyfl.occc.domain.model.NotificationPreferences
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

data class NotificationSettingsUiState(
    val eventReminders: Boolean = true,
    val parkingAlerts: Boolean = true,
    val announcements: Boolean = true,
    val emergencyAlerts: Boolean = true,
    val marketingUpdates: Boolean = false,
    val isSaving: Boolean = false,
    val error: String? = null
)

private data class SaveState(
    val isSaving: Boolean = false,
    val error: String? = null
)

@HiltViewModel
class NotificationSettingsViewModel @Inject constructor(
    private val preferencesManager: PreferencesManager,
    private val authRepository: AuthRepository
) : ViewModel() {

    val hasAskedForNotifications: StateFlow<Boolean> = preferencesManager.hasAskedForNotifications
        .stateIn(viewModelScope, SharingStarted.Eagerly, false)

    private val saveState = MutableStateFlow(SaveState())

    private val preferencesFlow: Flow<NotificationPreferences> = combine(
        preferencesManager.notificationEventReminders,
        preferencesManager.notificationParkingAlerts,
        preferencesManager.notificationAnnouncements,
        preferencesManager.notificationEmergencyAlerts,
        preferencesManager.notificationMarketing
    ) { eventReminders, parkingAlerts, announcements, emergencyAlerts, marketingUpdates ->
        NotificationPreferences(
            eventReminders = eventReminders,
            parkingAlerts = parkingAlerts,
            announcements = announcements,
            emergencyAlerts = emergencyAlerts,
            marketingUpdates = marketingUpdates
        )
    }

    val uiState: StateFlow<NotificationSettingsUiState> = combine(
        preferencesFlow,
        saveState
    ) { preferences, save ->
        NotificationSettingsUiState(
            eventReminders = preferences.eventReminders,
            parkingAlerts = preferences.parkingAlerts,
            announcements = preferences.announcements,
            emergencyAlerts = preferences.emergencyAlerts,
            marketingUpdates = preferences.marketingUpdates,
            isSaving = save.isSaving,
            error = save.error
        )
    }.stateIn(viewModelScope, SharingStarted.Eagerly, NotificationSettingsUiState())

    fun updatePreference(key: String, enabled: Boolean) {
        viewModelScope.launch {
            saveState.value = SaveState(isSaving = true, error = null)
            preferencesManager.setNotificationPreference(key, enabled)

            val current = uiState.value
            val updated = NotificationPreferences(
                eventReminders = if (key == "event_reminders") enabled else current.eventReminders,
                parkingAlerts = if (key == "parking_alerts") enabled else current.parkingAlerts,
                announcements = if (key == "announcements") enabled else current.announcements,
                emergencyAlerts = true,
                marketingUpdates = if (key == "marketing") enabled else current.marketingUpdates
            )

            when (val result = authRepository.updateNotificationPreferences(updated)) {
                is DataState.Error -> saveState.value = SaveState(isSaving = false, error = result.error.message)
                else -> saveState.value = SaveState(isSaving = false, error = null)
            }
        }
    }

    fun markNotificationsPrompted() {
        viewModelScope.launch {
            preferencesManager.setHasAskedForNotifications(true)
        }
    }
}
