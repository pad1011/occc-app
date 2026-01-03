package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable
import java.time.LocalDateTime

@Serializable
data class EmergencyStatus(
    val active: Boolean,
    val level: EmergencyLevel? = null,
    val title: String? = null,
    val message: String? = null,
    @Serializable(with = LocalDateTimeSerializer::class)
    val updatedAt: LocalDateTime? = null
)

@Serializable
enum class EmergencyLevel {
    INFO,
    WARNING,
    CRITICAL
}

@Serializable
data class EmergencyResource(
    val id: String,
    val title: String,
    val description: String? = null,
    val phone: String? = null,
    val url: String? = null
)
