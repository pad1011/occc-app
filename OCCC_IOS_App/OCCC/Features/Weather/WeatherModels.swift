import Foundation

struct DailyForecast: Identifiable, Sendable {
    let id = UUID()
    let date: Date
    let highTemp: Int
    let lowTemp: Int
    let condition: String
    let iconName: String
}

struct WeatherDetails: Sendable {
    let humidity: Int
    let windSpeed: Int
    let feelsLike: Int
    let uvIndex: Int
}

struct WeatherSnapshot: Sendable {
    let currentTemp: Int
    let highTemp: Int
    let lowTemp: Int
    let condition: String
    let details: WeatherDetails
    let forecast: [DailyForecast]
}

struct WeatherResponse: Codable, Sendable {
    let currentTemp: Int
    let highTemp: Int
    let lowTemp: Int
    let condition: String
    let details: WeatherDetailsResponse
    let forecast: [WeatherForecastResponse]
}

struct WeatherDetailsResponse: Codable, Sendable {
    let humidity: Int
    let windSpeed: Int
    let feelsLike: Int
    let uvIndex: Int
}

struct WeatherForecastResponse: Codable, Sendable {
    let date: Date
    let highTemp: Int
    let lowTemp: Int
    let condition: String
    let iconName: String
}
