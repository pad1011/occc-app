import Foundation

struct DailyForecast: Identifiable {
    let id = UUID()
    let date: Date
    let highTemp: Int
    let lowTemp: Int
    let condition: String
    let iconName: String
}

struct WeatherDetails {
    let humidity: Int
    let windSpeed: Int
    let feelsLike: Int
    let uvIndex: Int
}

struct WeatherSnapshot {
    let currentTemp: Int
    let highTemp: Int
    let lowTemp: Int
    let condition: String
    let details: WeatherDetails
    let forecast: [DailyForecast]
}
