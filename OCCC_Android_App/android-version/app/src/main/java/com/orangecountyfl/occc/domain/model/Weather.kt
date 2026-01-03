package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable

@Serializable
data class Weather(
    val temperature: Double,
    val temperatureUnit: TemperatureUnit,
    val condition: WeatherCondition,
    val humidity: Int,
    val windSpeed: Double,
    val windDirection: String,
    val uvIndex: Int,
    val feelsLike: Double,
    val description: String,
    val iconCode: String
)

@Serializable
enum class TemperatureUnit {
    FAHRENHEIT,
    CELSIUS
}

@Serializable
enum class WeatherCondition {
    SUNNY,
    PARTLY_CLOUDY,
    CLOUDY,
    RAIN,
    THUNDERSTORM,
    SNOW,
    FOG,
    WINDY
}

@Serializable
data class WeatherResponse(
    val currentTemp: Int,
    val highTemp: Int,
    val lowTemp: Int,
    val condition: String,
    val details: WeatherDetailsResponse,
    val forecast: List<WeatherForecastResponse> = emptyList()
)

@Serializable
data class WeatherDetailsResponse(
    val humidity: Int,
    val windSpeed: Int,
    val feelsLike: Int,
    val uvIndex: Int
)

@Serializable
data class WeatherForecastResponse(
    val date: String,
    val highTemp: Int,
    val lowTemp: Int,
    val condition: String,
    val iconName: String
)
