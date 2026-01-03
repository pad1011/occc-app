package com.orangecountyfl.occc.ui.screens.chat

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.repository.ChatRepository
import com.orangecountyfl.occc.domain.model.ChatMessage
import com.orangecountyfl.occc.domain.model.ChatRequest
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import java.util.UUID
import javax.inject.Inject

data class ChatUiState(
    val messages: List<ChatMessage> = emptyList(),
    val inputText: String = "",
    val isTyping: Boolean = false,
    val isDemoMode: Boolean = false,
    val error: String? = null
)

@HiltViewModel
class ChatViewModel @Inject constructor(
    private val preferencesManager: PreferencesManager,
    private val chatRepository: ChatRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow(ChatUiState())
    val uiState: StateFlow<ChatUiState> = _uiState.asStateFlow()
    private var conversationId: String? = null

    init {
        observeDemoMode()
        showGreeting()
    }

    private fun observeDemoMode() {
        viewModelScope.launch {
            preferencesManager.isDemoMode.collect { isDemoMode ->
                _uiState.update { it.copy(isDemoMode = isDemoMode) }
            }
        }
    }

    private fun showGreeting() {
        val greeting = ChatMessage(
            id = UUID.randomUUID().toString(),
            text = "Hi there! I'm Sunny, your OCCC assistant. ☀️\n\nI can help you find your way around, locate food, or answer questions about events. How can I help you today?",
            isUser = false
        )
        _uiState.update { it.copy(messages = listOf(greeting)) }
    }

    fun updateInputText(text: String) {
        _uiState.update { it.copy(inputText = text) }
    }

    fun sendMessage() {
        val text = _uiState.value.inputText.trim()
        if (text.isEmpty()) return

        // Add user message
        val userMessage = ChatMessage(
            id = UUID.randomUUID().toString(),
            text = text,
            isUser = true
        )

        _uiState.update {
            it.copy(
                messages = it.messages + userMessage,
                inputText = "",
                isTyping = true
            )
        }

        viewModelScope.launch {
            delay(350) // Small delay for UI feedback

            val responseText = if (!BuildConfig.LIVE_DATA_ENABLED || _uiState.value.isDemoMode) {
                generateDemoResponse(text)
            } else {
                when (val response = chatRepository.sendMessage(
                    ChatRequest(message = text, conversationId = conversationId)
                )) {
                    is DataState.Success -> {
                        conversationId = response.data.conversationId
                        response.data.message
                    }
                    is DataState.Error -> {
                        _uiState.update { it.copy(error = response.error.message) }
                        "Sunny is currently unavailable. Please try again later."
                    }
                    else -> "Sunny is currently unavailable. Please try again later."
                }
            }

            val aiMessage = ChatMessage(
                id = UUID.randomUUID().toString(),
                text = responseText,
                isUser = false
            )

            _uiState.update {
                it.copy(
                    messages = it.messages + aiMessage,
                    isTyping = false
                )
            }
        }
    }

    private fun generateDemoResponse(query: String): String {
        val lowerQuery = query.lowercase()

        return when {
            lowerQuery.contains("restroom") || lowerQuery.contains("bathroom") ->
                "There are restrooms located on every floor! The nearest ones are:\n\n• North Concourse Level 1 - near Registration\n• South Concourse Level 2 - by Hall F\n• West Building Level 3 - in the Lobby\n\nWould you like me to help you navigate to one of these?"

            lowerQuery.contains("food") || lowerQuery.contains("eat") || lowerQuery.contains("hungry") || lowerQuery.contains("restaurant") ->
                "Great question! OCCC has several dining options:\n\n🍔 Main Food Court - North Concourse, Level 1\n☕ Starbucks - West Building Lobby\n🍽️ The Grill - South Concourse, Level 2\n\nThe Food Court has the most variety and is open 7 AM - 9 PM. Would you like directions to any of these?"

            lowerQuery.contains("parking") || lowerQuery.contains("car") || lowerQuery.contains("park") ->
                "Parking is available in multiple lots:\n\n🅿️ North Parking - closest to registration, $20/day\n🅿️ South Parking - near exhibit halls\n🅿️ West Parking - overflow, free shuttle\n\nEV charging stations are available in Lots A & B. Do you need help finding a specific lot?"

            lowerQuery.contains("wifi") || lowerQuery.contains("internet") ->
                "Free Wi-Fi is available throughout the venue!\n\n📶 Network: OCCC-Guest\n🔓 No password required\n\nJust connect and accept the terms in your browser. The connection is best near the main halls."

            lowerQuery.contains("event") || lowerQuery.contains("show") || lowerQuery.contains("today") ->
                "I can help you find events! You can:\n\n📅 Check the Events tab for a full calendar\n🔍 Search for specific shows or conferences\n⭐ Save events to your personal schedule\n\nIs there a specific event you're looking for?"

            lowerQuery.contains("help") || lowerQuery.contains("what can you do") ->
                "I'm here to make your OCCC visit easier! I can help with:\n\n🗺️ Navigation and wayfinding\n🍽️ Finding food and services\n🅿️ Parking information\n📅 Event schedules\n♿ Accessibility services\n📞 Contact information\n\nJust ask me anything!"

            lowerQuery.contains("thank") ->
                "You're welcome! 😊 If you need anything else during your visit, just ask. Enjoy your time at OCCC!"

            lowerQuery.contains("hello") || lowerQuery.contains("hi") || lowerQuery.contains("hey") ->
                "Hello! 👋 Welcome to OCCC! How can I assist you today? I can help with directions, finding services, or answering questions about the venue."

            else ->
                "I'm here to help! For the best experience at OCCC, I can assist with:\n\n• Finding locations and getting directions\n• Event information and schedules\n• Parking, dining, and services\n• Accessibility accommodations\n\nCould you tell me more specifically what you're looking for?"
        }
    }
}
