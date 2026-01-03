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
