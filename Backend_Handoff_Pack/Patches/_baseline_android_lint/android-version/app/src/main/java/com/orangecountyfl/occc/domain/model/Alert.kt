package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable
import java.time.LocalDateTime

@Serializable
data class OCCCAlert(
    val id: String,
    val title: String,
    val message: String,
    val type: AlertType,
    val priority: AlertPriority,
    @Serializable(with = LocalDateTimeSerializer::class)
    val createdAt: LocalDateTime,
    @Serializable(with = LocalDateTimeSerializer::class)
    val expiresAt: LocalDateTime? = null,
    val actionUrl: String? = null,
    val actionLabel: String? = null
) {
    val isExpired: Boolean
        get() = expiresAt?.isBefore(LocalDateTime.now()) == true
}

@Serializable
enum class AlertType {
    EMERGENCY,
    WARNING,
    INFO,
    MAINTENANCE
}

@Serializable
enum class AlertPriority {
    HIGH,
    MEDIUM,
    LOW
}
