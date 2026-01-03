import Foundation

struct ChatRequest: Codable, Sendable {
    let message: String
    let conversationId: String?
    let context: ChatContext?
}

struct ChatContext: Codable, Sendable {
    let currentLocation: String?
    let currentEvent: String?
}

struct ChatResponse: Codable, Sendable {
    let message: String
    let conversationId: String
    let suggestedActions: [ChatSuggestedAction]
}

struct ChatSuggestedAction: Codable, Sendable {
    let type: ChatSuggestedActionType
    let label: String
    let target: String
}

enum ChatSuggestedActionType: String, Codable, Sendable {
    case navigate
    case link
    case call
    case email
}
