import Foundation

enum DemoContent {
    static let notifications: [NotificationItem] = [
        NotificationItem(
            id: "welcome",
            title: "Welcome to OCCC!",
            message: "We're glad to have you here. Explore our services and upcoming events.",
            type: .info,
            timestamp: Date()
        ),
        NotificationItem(
            id: "west_building_access",
            title: "West Building Access",
            message: "All halls in the West Building are now open for today's trade show attendees.",
            type: .info,
            timestamp: Date().addingTimeInterval(-2 * 60 * 60)
        ),
        NotificationItem(
            id: "dining_suggestion",
            title: "Dining Suggestion",
            message: "Check out the Gary Sain Café on Level 2 for fresh lunch options.",
            type: .tip,
            timestamp: Date().addingTimeInterval(-4 * 60 * 60)
        ),
        NotificationItem(
            id: "parking_update",
            title: "Parking Update",
            message: "The West Lot is at 80% capacity. Additional parking is available at the North Lot.",
            type: .warning,
            timestamp: Date().addingTimeInterval(-5 * 60 * 60)
        )
    ]

    static var weatherSnapshot: WeatherSnapshot {
        let calendar = Calendar.current
        let today = Date()
        let temps = [82, 83, 81, 84, 85, 83, 82]
        let lows = [68, 69, 70, 69, 70, 68, 67]
        let conditions = ["Sunny", "Partly Cloudy", "Sunny", "Sunny", "Partly Cloudy", "Sunny", "Sunny"]
        let icons = ["sun.max.fill", "cloud.sun.fill", "sun.max.fill", "sun.max.fill", "cloud.sun.fill", "sun.max.fill", "sun.max.fill"]

        let forecast = (0..<7).compactMap { index -> DailyForecast? in
            guard let date = calendar.date(byAdding: .day, value: index, to: today) else { return nil }
            return DailyForecast(
                date: date,
                highTemp: temps[index],
                lowTemp: lows[index],
                condition: conditions[index],
                iconName: icons[index]
            )
        }

        return WeatherSnapshot(
            currentTemp: 72,
            highTemp: temps.first ?? 82,
            lowTemp: lows.first ?? 68,
            condition: "Clear Skies",
            details: WeatherDetails(humidity: 65, windSpeed: 8, feelsLike: 75, uvIndex: 6),
            forecast: forecast
        )
    }

    static let chatResponses: [(keywords: [String], response: String)] = [
        (
            keywords: ["parking", "garage", "lot"],
            response: "Demo info: Parking lots are available at the West and North/South buildings. Tap Parking for rates and directions."
        ),
        (
            keywords: ["food", "eat", "dining", "restaurant", "cafe"],
            response: "Demo info: Dining options are in the West and North/South concourses. Tap Dining for menus and locations."
        ),
        (
            keywords: ["restroom", "bathroom"],
            response: "Demo info: Restrooms are located near each concourse entrance and along the main hallways."
        ),
        (
            keywords: ["wifi", "internet"],
            response: "Demo info: Free Wi-Fi is available throughout the venue. Network: OCCC-Guest."
        ),
        (
            keywords: ["map", "directions", "navigate"],
            response: "Demo info: Open the Map tab to browse buildings and floor plans."
        )
    ]

    static let chatFallback = "Demo info: Try asking about parking, dining, restrooms, Wi-Fi, or events."

    static let suggestedSearches = [
        "Restrooms",
        "Chapin Theater",
        "Food Court",
        "Parking",
        "First Aid",
        "ATM",
        "Wi-Fi"
    ]

    static var favoritePOIs: [POI] {
        [
            POI(
                id: "demo_chapin_theater",
                name: "Chapin Theater",
                roomCode: "W320",
                description: "Performance venue and keynote stage",
                type: .room,
                location: POILocation(building: .west, floor: .w3, coordinate: Coordinate(x: 120, y: 200, floor: 3)),
                amenities: [.wifi, .wheelchair, .hearingLoop],
                isAccessible: true
            ),
            POI(
                id: "demo_gary_sain",
                name: "Gary Sain Cafe",
                roomCode: nil,
                description: "Full-service dining with table seating",
                type: .restaurant,
                location: POILocation(building: .west, floor: .w2, coordinate: Coordinate(x: 210, y: 320, floor: 2)),
                amenities: [.wifi, .wheelchair],
                isAccessible: true
            ),
            POI(
                id: "demo_first_aid",
                name: "First Aid - Med 1",
                roomCode: "W240",
                description: "Primary first aid station in the West Building",
                type: .firstAid,
                location: POILocation(building: .west, floor: .w2, coordinate: Coordinate(x: 300, y: 150, floor: 2)),
                amenities: [.wheelchair],
                isAccessible: true
            )
        ]
    }

    static var scheduledItems: [ScheduledItem] {
        let calendar = Calendar.current
        let today = Date()

        let keynoteStart = calendar.date(byAdding: .hour, value: 2, to: today) ?? today
        let keynoteEnd = calendar.date(byAdding: .hour, value: 3, to: today) ?? today
        let expoStart = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        let expoEnd = calendar.date(byAdding: .hour, value: 2, to: expoStart) ?? today

        return [
            ScheduledItem(
                id: "demo_keynote",
                title: "Opening Keynote",
                startDate: keynoteStart,
                endDate: keynoteEnd,
                location: "Chapin Theater"
            ),
            ScheduledItem(
                id: "demo_expo_floor",
                title: "Expo Floor Walkthrough",
                startDate: expoStart,
                endDate: expoEnd,
                location: "West Building - Halls A-D"
            )
        ]
    }
}
