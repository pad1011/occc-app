import SwiftUI
import FoundationModels

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    var text: String
    let isUser: Bool
    let timestamp = Date()
    var isStreaming: Bool = false

    static func == (lhs: ChatMessage, rhs: ChatMessage) -> Bool {
        lhs.id == rhs.id && lhs.text == rhs.text && lhs.isUser == rhs.isUser && lhs.isStreaming == rhs.isStreaming
    }
}

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var inputText: String = ""
    @Published var isTyping: Bool = false
    @Published var isOnDeviceAI: Bool = false

    private var responseTask: Task<Void, Never>?

    init() {
        checkAICapabilities()
    }

    deinit {
        responseTask?.cancel()
    }

    /// Checks if on-device AI (Foundation Models) is available
    private func checkAICapabilities() {
        if #available(iOS 26.0, *) {
            Task {
                await SunnyAIManager.shared.checkAvailability()
                isOnDeviceAI = SunnyAIManager.shared.isAvailable
            }
        } else {
            isOnDeviceAI = false
        }
    }

    func setInitialGreeting(_ greeting: String) {
        if messages.isEmpty {
            messages.append(ChatMessage(text: greeting, isUser: false))
        }
    }

    func sendMessage() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        // Cancel any pending response
        responseTask?.cancel()

        let userMessage = ChatMessage(text: inputText, isUser: true)
        messages.append(userMessage)

        let query = inputText
        inputText = ""
        isTyping = true

        // Haptic feedback for message sent
        HapticManager.shared.buttonTap()

        responseTask = Task { @MainActor in
            guard !Task.isCancelled else {
                isTyping = false
                return
            }

            // Use on-device AI if available (iOS 26+)
            if #available(iOS 26.0, *), isOnDeviceAI {
                do {
                    // Add placeholder message for streaming response
                    let streamingMessage = ChatMessage(text: "", isUser: false, isStreaming: true)
                    withAnimation {
                        messages.append(streamingMessage)
                    }

                    // Get the index of the streaming message
                    guard let streamingIndex = messages.firstIndex(where: { $0.isStreaming }) else {
                        isTyping = false
                        return
                    }

                    // Stream response from Foundation Models with real-time updates
                    let aiManager = SunnyAIManager.shared
                    let session = try await aiManager.getOrCreateSession()
                    // Note: streamResponse is a throwing function in FoundationModels framework
                    let stream = session.streamResponse(to: query)

                    for try await partial in stream {
                        guard !Task.isCancelled else {
                            messages.removeAll { $0.isStreaming }
                            isTyping = false
                            return
                        }

                        // Update the streaming message with partial content
                        messages[streamingIndex].text = partial.content
                    }

                    guard !Task.isCancelled else {
                        messages.removeAll { $0.isStreaming }
                        isTyping = false
                        return
                    }

                    // Mark streaming complete
                    withAnimation {
                        messages[streamingIndex].isStreaming = false
                        isTyping = false
                    }

                    HapticManager.shared.success()
                } catch {
                    guard !Task.isCancelled else {
                        isTyping = false
                        return
                    }

                    // Remove any streaming messages on error
                    messages.removeAll { $0.isStreaming }

                    // Fallback to keyword matching on error
                    let fallbackResponse = await SunnyFallbackManager.shared.askSunny(question: query)

                    withAnimation {
                        isTyping = false
                        messages.append(ChatMessage(text: fallbackResponse, isUser: false))
                    }
                }
            } else {
                // Fallback: Use enhanced keyword-based responses
                let response = await SunnyFallbackManager.shared.askSunny(question: query)

                guard !Task.isCancelled else {
                    isTyping = false
                    return
                }

                withAnimation {
                    isTyping = false
                    messages.append(ChatMessage(text: response, isUser: false))
                }

                HapticManager.shared.success()
            }
        }
    }

    /// Clears the conversation and resets the AI session
    func clearConversation() {
        responseTask?.cancel()
        messages.removeAll()

        if #available(iOS 26.0, *) {
            SunnyAIManager.shared.resetSession()
        }

        HapticManager.shared.buttonTap()
    }
}
