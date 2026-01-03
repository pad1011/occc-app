package com.orangecountyfl.occc.util

import android.os.Bundle
import android.util.Log
import dagger.hilt.android.qualifiers.ApplicationContext
import android.content.Context
import javax.inject.Inject
import javax.inject.Singleton

/**
 * AnalyticsTracker provides centralized analytics tracking for the OCCC app.
 * This implementation provides a unified interface that can be connected to
 * various analytics backends (Firebase, Amplitude, etc.)
 */
@Singleton
class AnalyticsTracker @Inject constructor(
    @ApplicationContext private val context: Context
) {
    private var isEnabled: Boolean = true
    private var userId: String? = null

    companion object {
        private const val TAG = "AnalyticsTracker"

        // Screen Names
        object Screens {
            const val HOME = "home"
            const val EVENTS = "events"
            const val EVENT_DETAIL = "event_detail"
            const val MAP = "map"
            const val SERVICES = "services"
            const val MORE = "more"
            const val PARKING = "parking"
            const val DINING = "dining"
            const val WEATHER = "weather"
            const val QR_SCANNER = "qr_scanner"
            const val CONTACT = "contact"
            const val FAQ = "faq"
            const val SUSTAINABILITY = "sustainability"
            const val SETTINGS_NOTIFICATIONS = "settings_notifications"
            const val SETTINGS_LANGUAGE = "settings_language"
            const val SETTINGS_ACCESSIBILITY = "settings_accessibility"
            const val SETTINGS_MAP = "settings_map"
        }

        // Event Names
        object Events {
            const val APP_OPEN = "app_open"
            const val APP_BACKGROUND = "app_background"
            const val SCREEN_VIEW = "screen_view"
            const val BUTTON_TAP = "button_tap"
            const val EVENT_VIEW = "event_view"
            const val EVENT_FAVORITE = "event_favorite"
            const val EVENT_SHARE = "event_share"
            const val EVENT_ADD_TO_CALENDAR = "event_add_to_calendar"
            const val MAP_SEARCH = "map_search"
            const val MAP_DIRECTIONS = "map_directions"
            const val PARKING_VIEW = "parking_view"
            const val DINING_VIEW = "dining_view"
            const val QR_SCAN = "qr_scan"
            const val QR_SCAN_SUCCESS = "qr_scan_success"
            const val WEATHER_VIEW = "weather_view"
            const val CONTACT_CALL = "contact_call"
            const val CONTACT_EMAIL = "contact_email"
            const val SOCIAL_LINK_TAP = "social_link_tap"
            const val SETTINGS_CHANGE = "settings_change"
            const val NOTIFICATION_RECEIVED = "notification_received"
            const val NOTIFICATION_OPENED = "notification_opened"
            const val ERROR_OCCURRED = "error_occurred"
            const val SEARCH_PERFORMED = "search_performed"
            const val FILTER_APPLIED = "filter_applied"
            const val SUNNY_CHAT_OPENED = "sunny_chat_opened"
            const val SUNNY_MESSAGE_SENT = "sunny_message_sent"
        }

        // Event Parameters
        object Params {
            const val SCREEN_NAME = "screen_name"
            const val BUTTON_NAME = "button_name"
            const val EVENT_ID = "event_id"
            const val EVENT_NAME = "event_name"
            const val SEARCH_TERM = "search_term"
            const val FILTER_TYPE = "filter_type"
            const val FILTER_VALUE = "filter_value"
            const val SETTING_NAME = "setting_name"
            const val SETTING_VALUE = "setting_value"
            const val ERROR_MESSAGE = "error_message"
            const val ERROR_CODE = "error_code"
            const val SOCIAL_PLATFORM = "social_platform"
            const val QR_CODE_VALUE = "qr_code_value"
            const val DESTINATION = "destination"
            const val SOURCE = "source"
            const val DURATION = "duration"
            const val SUCCESS = "success"
            const val USER_ROLE = "user_role"
        }
    }

    /**
     * Enable or disable analytics tracking
     */
    fun setEnabled(enabled: Boolean) {
        isEnabled = enabled
        Log.d(TAG, "Analytics ${if (enabled) "enabled" else "disabled"}")
    }

    /**
     * Set the user ID for analytics
     */
    fun setUserId(id: String?) {
        userId = id
        Log.d(TAG, "User ID set: ${id ?: "anonymous"}")
    }

    /**
     * Track a screen view
     */
    fun trackScreenView(screenName: String, additionalParams: Map<String, Any>? = null) {
        if (!isEnabled) return

        val params = mutableMapOf<String, Any>(
            Params.SCREEN_NAME to screenName
        )
        additionalParams?.let { params.putAll(it) }

        logEvent(Events.SCREEN_VIEW, params)
    }

    /**
     * Track a button tap
     */
    fun trackButtonTap(buttonName: String, screenName: String? = null) {
        if (!isEnabled) return

        val params = mutableMapOf<String, Any>(
            Params.BUTTON_NAME to buttonName
        )
        screenName?.let { params[Params.SCREEN_NAME] = it }

        logEvent(Events.BUTTON_TAP, params)
    }

    /**
     * Track an event view
     */
    fun trackEventView(eventId: String, eventName: String) {
        if (!isEnabled) return

        logEvent(Events.EVENT_VIEW, mapOf(
            Params.EVENT_ID to eventId,
            Params.EVENT_NAME to eventName
        ))
    }

    /**
     * Track an event favorite action
     */
    fun trackEventFavorite(eventId: String, eventName: String, isFavorite: Boolean) {
        if (!isEnabled) return

        logEvent(Events.EVENT_FAVORITE, mapOf(
            Params.EVENT_ID to eventId,
            Params.EVENT_NAME to eventName,
            "is_favorite" to isFavorite
        ))
    }

    /**
     * Track a search action
     */
    fun trackSearch(searchTerm: String, resultCount: Int? = null) {
        if (!isEnabled) return

        val params = mutableMapOf<String, Any>(
            Params.SEARCH_TERM to searchTerm
        )
        resultCount?.let { params["result_count"] = it }

        logEvent(Events.SEARCH_PERFORMED, params)
    }

    /**
     * Track a filter application
     */
    fun trackFilterApplied(filterType: String, filterValue: String) {
        if (!isEnabled) return

        logEvent(Events.FILTER_APPLIED, mapOf(
            Params.FILTER_TYPE to filterType,
            Params.FILTER_VALUE to filterValue
        ))
    }

    /**
     * Track QR code scan
     */
    fun trackQRScan(success: Boolean, codeValue: String? = null) {
        if (!isEnabled) return

        val params = mutableMapOf<String, Any>(
            Params.SUCCESS to success
        )
        if (success && codeValue != null) {
            params[Params.QR_CODE_VALUE] = codeValue.take(100) // Truncate for privacy
        }

        logEvent(if (success) Events.QR_SCAN_SUCCESS else Events.QR_SCAN, params)
    }

    /**
     * Track a settings change
     */
    fun trackSettingsChange(settingName: String, settingValue: Any) {
        if (!isEnabled) return

        logEvent(Events.SETTINGS_CHANGE, mapOf(
            Params.SETTING_NAME to settingName,
            Params.SETTING_VALUE to settingValue.toString()
        ))
    }

    /**
     * Track social media link tap
     */
    fun trackSocialLinkTap(platform: String) {
        if (!isEnabled) return

        logEvent(Events.SOCIAL_LINK_TAP, mapOf(
            Params.SOCIAL_PLATFORM to platform
        ))
    }

    /**
     * Track an error
     */
    fun trackError(errorMessage: String, errorCode: String? = null, screenName: String? = null) {
        if (!isEnabled) return

        val params = mutableMapOf<String, Any>(
            Params.ERROR_MESSAGE to errorMessage
        )
        errorCode?.let { params[Params.ERROR_CODE] = it }
        screenName?.let { params[Params.SCREEN_NAME] = it }

        logEvent(Events.ERROR_OCCURRED, params)
    }

    /**
     * Track Sunny AI chat interaction
     */
    fun trackSunnyChat(messageContent: String? = null) {
        if (!isEnabled) return

        val params = if (messageContent != null) {
            mapOf("message_length" to messageContent.length)
        } else {
            emptyMap()
        }

        logEvent(
            if (messageContent != null) Events.SUNNY_MESSAGE_SENT else Events.SUNNY_CHAT_OPENED,
            params
        )
    }

    /**
     * Track map directions request
     */
    fun trackMapDirections(destination: String, source: String? = null) {
        if (!isEnabled) return

        val params = mutableMapOf<String, Any>(
            Params.DESTINATION to destination
        )
        source?.let { params[Params.SOURCE] = it }

        logEvent(Events.MAP_DIRECTIONS, params)
    }

    /**
     * Track user role selection
     */
    fun trackUserRole(role: String) {
        if (!isEnabled) return

        logEvent("user_role_selected", mapOf(
            Params.USER_ROLE to role
        ))
    }

    /**
     * Log a custom event
     */
    fun logEvent(eventName: String, params: Map<String, Any>? = null) {
        if (!isEnabled) return

        // Log to console for debugging
        val paramsString = params?.entries?.joinToString(", ") { "${it.key}=${it.value}" } ?: ""
        Log.d(TAG, "Event: $eventName${if (paramsString.isNotEmpty()) " | $paramsString" else ""}")

        // TODO: Send to analytics backend (Firebase, Amplitude, etc.)
        // firebaseAnalytics.logEvent(eventName, bundleOf(*params.entries.map { it.key to it.value }.toTypedArray()))
    }

    /**
     * Set a user property
     */
    fun setUserProperty(name: String, value: String?) {
        if (!isEnabled) return

        Log.d(TAG, "User property: $name = $value")
        // TODO: Set user property in analytics backend
    }
}
