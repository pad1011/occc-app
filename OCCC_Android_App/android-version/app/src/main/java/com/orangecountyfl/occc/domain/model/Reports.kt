package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable
import java.time.LocalDateTime

@Serializable
data class ReportCategory(
    val id: String,
    val name: String,
    val description: String? = null
)

@Serializable
data class ReportMetadata(
    val deviceModel: String,
    val osVersion: String,
    val appVersion: String
)

@Serializable
data class ReportCreateRequest(
    val categoryId: String,
    val title: String,
    val description: String,
    val metadata: ReportMetadata
)

@Serializable
data class ReportCreateResponse(
    val id: String,
    val status: String,
    @Serializable(with = LocalDateTimeSerializer::class)
    val createdAt: LocalDateTime
)
