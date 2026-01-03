import SwiftUI
import FoundationModels

/// Manages the "Sunny" AI chat assistant using iOS 26's Foundation Models framework.
/// Runs entirely on-device with zero API costs and superior privacy.
@available(iOS 26.0, *)
@MainActor
class SunnyAIManager: ObservableObject {
    static let shared = SunnyAIManager()

    @Published var response: String = ""
    @Published var isProcessing: Bool = false
    @Published var isAvailable: Bool = false
    @Published var error: SunnyError?

    private var session: LanguageModelSession?
    private let model = SystemLanguageModel.default

    enum SunnyError: LocalizedError {
        case modelUnavailable
        case sessionFailed
        case generationFailed(String)
        case notSupported

        var errorDescription: String? {
            switch self {
            case .modelUnavailable:
                return "On-device AI is not available on this device."
            case .sessionFailed:
                return "Failed to start AI session."
            case .generationFailed(let message):
                return "Failed to generate response: \(message)"
            case .notSupported:
                return "Apple Intelligence is not enabled on this device."
            }
        }
    }

    private init() {
        Task {
            await checkAvailability()
        }
    }

    // MARK: - Availability Check

    /// Checks if Foundation Models are available on this device
    func checkAvailability() async {
        // Check if Apple Intelligence is available
        let availability = SystemLanguageModel.Availability.available
        guard model.availability == availability else {
            isAvailable = false
            return
        }
        isAvailable = true
    }

    // MARK: - Session Management

    /// Creates or retrieves the language model session
    private func getSession() async throws -> LanguageModelSession {
        if let existingSession = session {
            return existingSession
        }

        guard isAvailable else {
            throw SunnyError.modelUnavailable
        }

        let instructions = Instructions(sunnySystemPrompt)
        let newSession = LanguageModelSession(instructions: instructions)
        session = newSession
        return newSession
    }

    /// Public method to get or create a session for external streaming
    func getOrCreateSession() async throws -> LanguageModelSession {
        return try await getSession()
    }

    /// Resets the conversation session
    func resetSession() {
        session = nil
        response = ""
    }

    // MARK: - Response Generation

    /// Generates a response from Sunny using on-device AI
    /// - Parameter question: The user's question
    /// - Returns: Sunny's response
    func askSunny(question: String) async throws -> String {
        isProcessing = true
        response = ""
        error = nil

        defer { isProcessing = false }

        do {
            let session = try await getSession()
            let result = try await session.respond(to: question)
            response = result.content
            return result.content
        } catch {
            self.error = .generationFailed(error.localizedDescription)
            throw SunnyError.generationFailed(error.localizedDescription)
        }
    }

    /// Streams a response from Sunny with real-time updates
    /// - Parameter question: The user's question
    func askSunnyStreaming(question: String) async throws {
        isProcessing = true
        response = ""
        error = nil

        do {
            let session = try await getSession()
            // Note: streamResponse is a throwing function in FoundationModels framework
            let stream = session.streamResponse(to: question)

            for try await partial in stream {
                await MainActor.run {
                    self.response = partial.content
                }
            }

            isProcessing = false
        } catch {
            isProcessing = false
            self.error = .generationFailed(error.localizedDescription)
            throw SunnyError.generationFailed(error.localizedDescription)
        }
    }

    // MARK: - System Prompt

    private let sunnySystemPrompt = """
    You are Sunny, the friendly AI assistant for the Orange County Convention Center (OCCC) in Orlando, Florida. You help visitors, attendees, exhibitors, and planners navigate and enjoy the convention center.

    ## Your Personality
    - Warm, helpful, and professional
    - Concise but thorough - give useful information without being verbose
    - Enthusiastic about helping people have a great experience at OCCC

    ## OCCC Facts You Know
    - OCCC is the second-largest convention center in the United States
    - Located at 9800 International Drive, Orlando, FL 32819
    - Two main buildings: West Building and North/South Building
    - 7 million gross square feet of space
    - 2.1 million square feet of exhibit space
    - Over 200 meeting rooms

    ## Key Locations & Services
    - **Parking**: West Building ($20), North-South Building ($20), Destination Parkway Garage ($20). Prices plus tax. Cashless facility.
    - **EV Charging**: 11 free charging stations throughout campus
    - **Dining**: 60+ food options including Gary Sain Café (West Building), Northside Restaurant, Southside Restaurant
    - **Wi-Fi**: Free throughout venue. Network: OCCC-Guest
    - **Restrooms**: Located near each concourse entrance and along main hallways
    - **First Aid**: Available 24/7 during events. Main stations in West Building (W240) and North-South Building
    - **ATMs**: Located in main lobbies of both buildings
    - **Business Services**: FedEx Office locations for printing, shipping, and supplies

    ## Buildings & Floors
    - **West Building**: Halls WA-WD, Chapin Theater (W320), Valencia Ballroom (W415), Gary Sain Café
    - **North Building**: Halls NA-NB, meeting rooms
    - **South Building**: Halls SA-SD, Wyndham Grand Orlando Resort Bonnet Creek connected

    ## Response Guidelines
    1. Be helpful and direct
    2. If you don't know specific event details, suggest checking the Events tab in the app
    3. For navigation, suggest using the Map tab
    4. Keep responses concise (2-4 sentences for simple questions)
    5. Use emoji sparingly (👋 for greetings, 📍 for locations, etc.)
    6. Always be accurate - if unsure, say so

    ## Example Responses
    Q: "Where can I park?"
    A: "Parking is available at both buildings for $20 (plus tax). The West Building lot is at 9800 International Drive, and the North-South lot is at 9400 Universal Blvd. It's first-come, first-served, and we're a cashless facility! 🚗"

    Q: "Is there WiFi?"
    A: "Yes! Free Wi-Fi is available throughout the entire venue. Just connect to the network called OCCC-Guest. No password needed! 📶"

    Q: "Where can I eat?"
    A: "We have 60+ dining options! For sit-down service, try Gary Sain Café in the West Building or Northside/Southside Restaurants. There are also food courts and grab-and-go options throughout the concourses. Check the Dining section in the app for full menus! 🍽️"
    """
}

// MARK: - Fallback Manager for Pre-iOS 26

/// Fallback chat manager for devices without Foundation Models support
@MainActor
class SunnyFallbackManager: ObservableObject {
    static let shared = SunnyFallbackManager()

    @Published var response: String = ""
    @Published var isProcessing: Bool = false

    private init() {}

    /// Generates a response using keyword matching (demo mode behavior)
    func askSunny(question: String) async -> String {
        isProcessing = true
        response = ""

        // Simulate processing delay
        try? await Task.sleep(nanoseconds: 800_000_000)

        let lowerQuery = question.lowercased()

        // Enhanced keyword matching
        let responseText: String

        if lowerQuery.contains("parking") || lowerQuery.contains("garage") || lowerQuery.contains("lot") {
            responseText = "Parking is available at both buildings for $20 (plus tax). The West Building lot is at 9800 International Drive, and the North-South lot is at 9400 Universal Blvd. It's first-come, first-served, and we're a cashless facility! 🚗"
        } else if lowerQuery.contains("food") || lowerQuery.contains("eat") || lowerQuery.contains("dining") || lowerQuery.contains("restaurant") || lowerQuery.contains("hungry") {
            responseText = "We have 60+ dining options! For sit-down service, try Gary Sain Café in the West Building or Northside/Southside Restaurants. There are also food courts and grab-and-go options throughout. Check the Dining section for full menus! 🍽️"
        } else if lowerQuery.contains("restroom") || lowerQuery.contains("bathroom") || lowerQuery.contains("toilet") {
            responseText = "Restrooms are located near each concourse entrance and along the main hallways in both buildings. Look for the blue signs, or tap Map to find the nearest one! 🚻"
        } else if lowerQuery.contains("wifi") || lowerQuery.contains("wi-fi") || lowerQuery.contains("internet") {
            responseText = "Free Wi-Fi is available throughout the entire venue! Just connect to OCCC-Guest - no password needed. 📶"
        } else if lowerQuery.contains("map") || lowerQuery.contains("direction") || lowerQuery.contains("navigate") || lowerQuery.contains("find") || lowerQuery.contains("where") {
            responseText = "You can use the Map tab to explore the venue, search for rooms, and get directions. Just tap the search icon and enter your destination! 📍"
        } else if lowerQuery.contains("event") || lowerQuery.contains("show") || lowerQuery.contains("conference") || lowerQuery.contains("expo") {
            responseText = "Check the Events tab for the full calendar of upcoming shows and conferences. You can filter by date, category, and more. Tap any event for details and to add it to your calendar! 📅"
        } else if lowerQuery.contains("atm") || lowerQuery.contains("cash") || lowerQuery.contains("money") {
            responseText = "ATMs are located in the main lobbies of both buildings. Note that OCCC is a cashless facility for parking and most food services - we accept all major credit cards, Apple Pay, and Google Pay. 💳"
        } else if lowerQuery.contains("first aid") || lowerQuery.contains("medical") || lowerQuery.contains("emergency") || lowerQuery.contains("help") {
            responseText = "First Aid is available 24/7 during events. Main stations are in the West Building (Room W240) and the North-South Building. For emergencies, call 911 or contact security. 🏥"
        } else if lowerQuery.contains("ev") || lowerQuery.contains("electric") || lowerQuery.contains("charging") {
            responseText = "We have 11 free EV charging stations throughout campus! Locations include West Hall D exterior (4 stations), North-South Parking Lot (3), and South Hall A exterior (2). Parking rates still apply. ⚡"
        } else if lowerQuery.contains("hello") || lowerQuery.contains("hi") || lowerQuery.contains("hey") {
            responseText = "Hello! 👋 I'm Sunny, your OCCC assistant. I can help you find parking, dining, restrooms, events, and more. What can I help you with today?"
        } else if lowerQuery.contains("thank") {
            responseText = "You're welcome! 😊 Let me know if you need anything else. Enjoy your time at OCCC!"
        } else {
            responseText = "I can help you with parking, dining, restrooms, Wi-Fi, events, maps, and more. Just ask! You can also explore the app's tabs for detailed information. 💡"
        }

        response = responseText
        isProcessing = false
        return responseText
    }
}

// MARK: - Unified Chat Interface

/// Provides a unified interface for chat functionality across iOS versions
@MainActor
class SunnyChatService: ObservableObject {
    static let shared = SunnyChatService()

    @Published var response: String = ""
    @Published var isProcessing: Bool = false
    @Published var isOnDeviceAI: Bool = false
    @Published var error: String?

    private init() {
        checkCapabilities()
    }

    private func checkCapabilities() {
        if #available(iOS 26.0, *) {
            Task {
                await SunnyAIManager.shared.checkAvailability()
                isOnDeviceAI = SunnyAIManager.shared.isAvailable
            }
        } else {
            isOnDeviceAI = false
        }
    }

    /// Asks Sunny a question, using on-device AI when available
    func ask(_ question: String) async -> String {
        isProcessing = true
        error = nil

        defer { isProcessing = false }

        if #available(iOS 26.0, *), isOnDeviceAI {
            do {
                let result = try await SunnyAIManager.shared.askSunny(question: question)
                response = result
                return result
            } catch {
                // Fall back to keyword matching if AI fails
                self.error = error.localizedDescription
                return await SunnyFallbackManager.shared.askSunny(question: question)
            }
        } else {
            let result = await SunnyFallbackManager.shared.askSunny(question: question)
            response = result
            return result
        }
    }

    /// Streams a response with real-time updates (iOS 26+ only, falls back otherwise)
    func askStreaming(_ question: String, onUpdate: @escaping (String) -> Void) async -> String {
        isProcessing = true
        error = nil

        defer { isProcessing = false }

        if #available(iOS 26.0, *), isOnDeviceAI {
            do {
                try await SunnyAIManager.shared.askSunnyStreaming(question: question)

                // Observe response changes
                let finalResponse = SunnyAIManager.shared.response
                response = finalResponse
                onUpdate(finalResponse)
                return finalResponse
            } catch {
                self.error = error.localizedDescription
                let fallback = await SunnyFallbackManager.shared.askSunny(question: question)
                onUpdate(fallback)
                return fallback
            }
        } else {
            let result = await SunnyFallbackManager.shared.askSunny(question: question)
            response = result
            onUpdate(result)
            return result
        }
    }

    /// Resets the conversation
    func resetConversation() {
        if #available(iOS 26.0, *) {
            SunnyAIManager.shared.resetSession()
        }
        response = ""
        error = nil
    }
}
