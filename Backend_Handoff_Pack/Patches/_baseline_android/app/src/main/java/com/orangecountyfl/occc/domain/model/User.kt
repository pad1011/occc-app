package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable
import java.time.LocalDateTime

@Serializable
data class AuthUser(
    val id: String,
    val email: String? = null,
    val name: String? = null,
    @Serializable(with = LocalDateTimeSerializer::class)
    val createdAt: LocalDateTime
)

@Serializable
data class AuthResponse(
    val accessToken: String,
    val refreshToken: String,
    val expiresIn: Int,
    val tokenType: String,
    val user: AuthUser
)

@Serializable
data class NotificationPreferences(
    val eventReminders: Boolean = true,
    val parkingAlerts: Boolean = true,
    val announcements: Boolean = true,
    val emergencyAlerts: Boolean = true,
    val marketingUpdates: Boolean = false
) {
    companion object {
        val DEFAULT = NotificationPreferences()
    }
}

@Serializable
data class DeviceInfo(
    val osVersion: String,
    val appVersion: String,
    val model: String,
    val locale: String,
    val timezone: String
)

@Serializable
data class DeviceRegistrationPayload(
    val pushToken: String,
    val platform: String = "android",
    val osVersion: String,
    val appVersion: String,
    val deviceModel: String,
    val locale: String,
    val timezone: String
)

@Serializable
data class DeviceRegistrationResponse(
    val deviceId: String,
    @Serializable(with = LocalDateTimeSerializer::class)
    val createdAt: LocalDateTime,
    val preferences: NotificationPreferences
)
