package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable
import java.time.LocalDateTime
import java.util.UUID

@Serializable
data class ChatMessage(
    val id: String = UUID.randomUUID().toString(),
    val text: String,
    val isUser: Boolean,
    val isStreaming: Boolean = false,
    @Serializable(with = LocalDateTimeSerializer::class)
    val timestamp: LocalDateTime = LocalDateTime.now()
)

@Serializable
data class ChatRequest(
    val message: String,
    val conversationId: String? = null,
    val context: ChatContext? = null
)

@Serializable
data class ChatContext(
    val currentLocation: String? = null,
    val currentEvent: String? = null,
    val userPreferences: Map<String, String> = emptyMap()
)

@Serializable
data class ChatResponse(
    val message: String,
    val conversationId: String,
    val suggestedActions: List<SuggestedAction> = emptyList()
)

@Serializable
data class SuggestedAction(
    val label: String,
    val type: ActionType,
    val payload: String
)

@Serializable
enum class ActionType {
    NAVIGATE_TO,
    SHOW_EVENT,
    SHOW_SERVICE,
    OPEN_URL,
    CALL_PHONE
}
