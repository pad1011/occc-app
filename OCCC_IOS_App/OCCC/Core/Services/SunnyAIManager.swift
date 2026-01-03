import SwiftUI

/// Fallback chat manager using keyword matching (demo behavior).
@MainActor
class SunnyFallbackManager: ObservableObject {
    static let shared = SunnyFallbackManager()

    @Published var response: String = ""
    @Published var isProcessing: Bool = false

    private init() {}

    /// Generates a response using keyword matching.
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
