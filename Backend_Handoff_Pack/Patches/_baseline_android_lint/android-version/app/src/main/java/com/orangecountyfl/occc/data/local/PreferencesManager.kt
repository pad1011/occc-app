package com.orangecountyfl.occc.data.local

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.*
import androidx.datastore.preferences.preferencesDataStore
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.catch
import kotlinx.coroutines.flow.map
import javax.inject.Inject
import javax.inject.Singleton

private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "occc_preferences")

@Singleton
class PreferencesManager @Inject constructor(
    @ApplicationContext private val context: Context
) {
    private val dataStore = context.dataStore

    // Keys
    private object Keys {
        val IS_DEMO_MODE = booleanPreferencesKey("is_demo_mode")
        val SELECTED_LANGUAGE = stringPreferencesKey("selected_language")
        val USE_INTERACTIVE_MAP = booleanPreferencesKey("use_interactive_map")
        val HIGH_CONTRAST_MODE = booleanPreferencesKey("high_contrast_mode")
        val REDUCE_MOTION = booleanPreferencesKey("reduce_motion")
        val VOICE_GUIDANCE = booleanPreferencesKey("voice_guidance")
        val HAS_ASKED_FOR_NOTIFICATIONS = booleanPreferencesKey("has_asked_for_notifications")
        val DEVICE_ID = stringPreferencesKey("device_id")
        val LAST_SYNC_DATE = longPreferencesKey("last_sync_date")
        val FAVORITES = stringSetPreferencesKey("favorites")
        val NOTIFICATION_EVENT_REMINDERS = booleanPreferencesKey("notification_event_reminders")
        val NOTIFICATION_PARKING_ALERTS = booleanPreferencesKey("notification_parking_alerts")
        val NOTIFICATION_ANNOUNCEMENTS = booleanPreferencesKey("notification_announcements")
        val NOTIFICATION_EMERGENCY_ALERTS = booleanPreferencesKey("notification_emergency_alerts")
        val NOTIFICATION_MARKETING = booleanPreferencesKey("notification_marketing")
    }

    // Demo Mode
    val isDemoMode: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.IS_DEMO_MODE] ?: false }

    suspend fun setDemoMode(enabled: Boolean) {
        dataStore.edit { it[Keys.IS_DEMO_MODE] = enabled }
    }

    // Language
    val selectedLanguage: Flow<String> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.SELECTED_LANGUAGE] ?: "en" }

    suspend fun setSelectedLanguage(language: String) {
        dataStore.edit { it[Keys.SELECTED_LANGUAGE] = language }
    }

    // Interactive Map
    val useInteractiveMap: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.USE_INTERACTIVE_MAP] ?: true }

    suspend fun setUseInteractiveMap(enabled: Boolean) {
        dataStore.edit { it[Keys.USE_INTERACTIVE_MAP] = enabled }
    }

    // Accessibility
    val highContrastMode: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.HIGH_CONTRAST_MODE] ?: false }

    suspend fun setHighContrastMode(enabled: Boolean) {
        dataStore.edit { it[Keys.HIGH_CONTRAST_MODE] = enabled }
    }

    val reduceMotion: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.REDUCE_MOTION] ?: false }

    suspend fun setReduceMotion(enabled: Boolean) {
        dataStore.edit { it[Keys.REDUCE_MOTION] = enabled }
    }

    val voiceGuidance: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.VOICE_GUIDANCE] ?: true }

    suspend fun setVoiceGuidance(enabled: Boolean) {
        dataStore.edit { it[Keys.VOICE_GUIDANCE] = enabled }
    }

    // Notifications
    val hasAskedForNotifications: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.HAS_ASKED_FOR_NOTIFICATIONS] ?: false }

    suspend fun setHasAskedForNotifications(asked: Boolean) {
        dataStore.edit { it[Keys.HAS_ASKED_FOR_NOTIFICATIONS] = asked }
    }

    // Device ID
    val deviceId: Flow<String?> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.DEVICE_ID] }

    suspend fun setDeviceId(id: String) {
        dataStore.edit { it[Keys.DEVICE_ID] = id }
    }

    suspend fun clearDeviceId() {
        dataStore.edit { it.remove(Keys.DEVICE_ID) }
    }

    // Favorites
    val favorites: Flow<Set<String>> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.FAVORITES] ?: emptySet() }

    suspend fun addFavorite(id: String) {
        dataStore.edit { prefs ->
            val current = prefs[Keys.FAVORITES] ?: emptySet()
            prefs[Keys.FAVORITES] = current + id
        }
    }

    suspend fun removeFavorite(id: String) {
        dataStore.edit { prefs ->
            val current = prefs[Keys.FAVORITES] ?: emptySet()
            prefs[Keys.FAVORITES] = current - id
        }
    }

    suspend fun isFavorite(id: String): Boolean {
        var result = false
        dataStore.data.collect { prefs ->
            result = prefs[Keys.FAVORITES]?.contains(id) ?: false
        }
        return result
    }

    // Notification Preferences
    val notificationEventReminders: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.NOTIFICATION_EVENT_REMINDERS] ?: true }

    val notificationParkingAlerts: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.NOTIFICATION_PARKING_ALERTS] ?: true }

    val notificationAnnouncements: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.NOTIFICATION_ANNOUNCEMENTS] ?: true }

    val notificationEmergencyAlerts: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.NOTIFICATION_EMERGENCY_ALERTS] ?: true }

    val notificationMarketing: Flow<Boolean> = dataStore.data
        .catch { emit(emptyPreferences()) }
        .map { it[Keys.NOTIFICATION_MARKETING] ?: false }

    suspend fun setNotificationPreference(key: String, enabled: Boolean) {
        dataStore.edit { prefs ->
            when (key) {
                "event_reminders" -> prefs[Keys.NOTIFICATION_EVENT_REMINDERS] = enabled
                "parking_alerts" -> prefs[Keys.NOTIFICATION_PARKING_ALERTS] = enabled
                "announcements" -> prefs[Keys.NOTIFICATION_ANNOUNCEMENTS] = enabled
                "emergency_alerts" -> prefs[Keys.NOTIFICATION_EMERGENCY_ALERTS] = enabled
                "marketing" -> prefs[Keys.NOTIFICATION_MARKETING] = enabled
            }
        }
    }
}
