import SwiftUI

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
    private let chatRepository: ChatRepositoryProtocol
    private var conversationId: String?

    init(chatRepository: ChatRepositoryProtocol = ChatRepository()) {
        self.chatRepository = chatRepository
        isOnDeviceAI = false
    }

    deinit {
        responseTask?.cancel()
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
            let response: String
            if AppConfig.isDemoMode {
                response = await SunnyFallbackManager.shared.askSunny(question: query)
            } else if AppEnvironment.liveDataEnabled {
                do {
                    let request = ChatRequest(
                        message: query,
                        conversationId: conversationId,
                        context: nil
                    )
                    let chatResponse = try await chatRepository.sendMessage(request)
                    conversationId = chatResponse.conversationId
                    response = chatResponse.message
                } catch {
                    response = "Sunny is currently unavailable. Please try again later."
                }
            } else {
                response = "Sunny is currently unavailable. Please try again later."
            }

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

    /// Clears the conversation and resets the AI session
    func clearConversation() {
        responseTask?.cancel()
        messages.removeAll()

        HapticManager.shared.buttonTap()
    }
}
