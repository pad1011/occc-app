package com.orangecountyfl.occc.ui.screens.weather

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.blur
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.orangecountyfl.occc.ui.components.DemoModeBadge
import com.orangecountyfl.occc.ui.theme.OCCCColors
import java.time.LocalDate
import java.time.format.TextStyle
import java.util.*

data class DailyForecast(
    val date: LocalDate,
    val highTemp: Int,
    val lowTemp: Int,
    val condition: String,
    val iconName: String
)

data class WeatherDetails(
    val humidity: Int,
    val windSpeed: Int,
    val feelsLike: Int,
    val uvIndex: Int
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun WeatherScreen(
    onNavigateBack: () -> Unit
) {
    // Demo data
    val currentTemp = 72
    val highTemp = 82
    val lowTemp = 68
    val condition = "Clear Skies"
    val details = WeatherDetails(humidity = 65, windSpeed = 8, feelsLike = 75, uvIndex = 6)
    val forecast = listOf(
        DailyForecast(LocalDate.now().plusDays(1), 84, 70, "Sunny", "sun.max.fill"),
        DailyForecast(LocalDate.now().plusDays(2), 82, 69, "Partly Cloudy", "cloud.sun.fill"),
        DailyForecast(LocalDate.now().plusDays(3), 80, 71, "Scattered Showers", "cloud.rain.fill"),
        DailyForecast(LocalDate.now().plusDays(4), 79, 68, "Thunderstorms", "cloud.bolt.rain.fill"),
        DailyForecast(LocalDate.now().plusDays(5), 81, 67, "Sunny", "sun.max.fill"),
        DailyForecast(LocalDate.now().plusDays(6), 83, 69, "Sunny", "sun.max.fill"),
        DailyForecast(LocalDate.now().plusDays(7), 85, 70, "Partly Cloudy", "cloud.sun.fill")
    )

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Weather") },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "Back")
                    }
                },
                actions = {
                    DemoModeBadge(modifier = Modifier.padding(end = 16.dp))
                }
            )
        }
    ) { paddingValues ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(
                    Brush.verticalGradient(
                        colors = listOf(
                            OCCCColors.GoldTint.copy(alpha = 0.6f),
                            OCCCColors.OrangeTint.copy(alpha = 0.5f),
                            OCCCColors.White
                        )
                    )
                )
        ) {
            LazyColumn(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(paddingValues),
                contentPadding = PaddingValues(16.dp),
                verticalArrangement = Arrangement.spacedBy(24.dp)
            ) {
                // Current Weather Hero
                item {
                    CurrentWeatherHero(
                        currentTemp = currentTemp,
                        highTemp = highTemp,
                        lowTemp = lowTemp,
                        condition = condition
                    )
                }

                // Weather Stats Grid
                item {
                    WeatherStatsGrid(details = details)
                }

                // 7-Day Forecast
                item {
                    Text(
                        text = "7-Day Forecast",
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier.padding(vertical = 8.dp)
                    )
                }

                items(forecast) { day ->
                    ForecastDayRow(day = day)
                }

                item {
                    Spacer(modifier = Modifier.height(80.dp))
                }
            }
        }
    }
}

@Composable
private fun CurrentWeatherHero(
    currentTemp: Int,
    highTemp: Int,
    lowTemp: Int,
    condition: String
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 32.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        // Sun icon with glow effect
        Box(contentAlignment = Alignment.Center) {
            Box(
                modifier = Modifier
                    .size(140.dp)
                    .background(OCCCColors.Gold.copy(alpha = 0.15f), CircleShape)
                    .blur(20.dp)
            )
            Icon(
                imageVector = Icons.Default.WbSunny,
                contentDescription = "Weather",
                tint = OCCCColors.Gold,
                modifier = Modifier.size(80.dp)
            )
        }

        Spacer(modifier = Modifier.height(16.dp))

        // Temperature
        Text(
            text = "$currentTemp°",
            style = MaterialTheme.typography.displayLarge.copy(
                fontSize = 96.sp,
                fontWeight = FontWeight.Bold
            ),
            color = OCCCColors.Gray
        )

        // Condition
        Text(
            text = condition,
            style = MaterialTheme.typography.titleLarge,
            fontWeight = FontWeight.SemiBold,
            color = OCCCColors.Gray.copy(alpha = 0.8f)
        )

        Spacer(modifier = Modifier.height(8.dp))

        // High/Low
        Row(
            horizontalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    imageVector = Icons.Default.ArrowUpward,
                    contentDescription = "High",
                    tint = OCCCColors.Gray.copy(alpha = 0.6f),
                    modifier = Modifier.size(16.dp)
                )
                Text(
                    text = "H: $highTemp°",
                    style = MaterialTheme.typography.bodyMedium,
                    color = OCCCColors.Gray.copy(alpha = 0.6f)
                )
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    imageVector = Icons.Default.ArrowDownward,
                    contentDescription = "Low",
                    tint = OCCCColors.Gray.copy(alpha = 0.6f),
                    modifier = Modifier.size(16.dp)
                )
                Text(
                    text = "L: $lowTemp°",
                    style = MaterialTheme.typography.bodyMedium,
                    color = OCCCColors.Gray.copy(alpha = 0.6f)
                )
            }
        }
    }
}

@Composable
private fun WeatherStatsGrid(details: WeatherDetails) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        WeatherStatCard(
            title = "FEELS LIKE",
            value = "${details.feelsLike}°",
            icon = Icons.Default.Thermostat,
            modifier = Modifier.weight(1f)
        )
        WeatherStatCard(
            title = "HUMIDITY",
            value = "${details.humidity}%",
            icon = Icons.Default.WaterDrop,
            modifier = Modifier.weight(1f)
        )
    }

    Spacer(modifier = Modifier.height(12.dp))

    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        WeatherStatCard(
            title = "WIND",
            value = "${details.windSpeed} mph",
            icon = Icons.Default.Air,
            modifier = Modifier.weight(1f)
        )
        WeatherStatCard(
            title = "UV INDEX",
            value = "${details.uvIndex}",
            icon = Icons.Default.WbSunny,
            modifier = Modifier.weight(1f)
        )
    }
}

@Composable
private fun WeatherStatCard(
    title: String,
    value: String,
    icon: ImageVector,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(24.dp),
        color = Color.White.copy(alpha = 0.7f),
        shadowElevation = 2.dp
    ) {
        Column(
            modifier = Modifier.padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = OCCCColors.Orange,
                    modifier = Modifier.size(16.dp)
                )
                Text(
                    text = title,
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            Text(
                text = value,
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold,
                color = OCCCColors.Gray
            )
        }
    }
}

@Composable
private fun ForecastDayRow(day: DailyForecast) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(20.dp),
        color = Color.White.copy(alpha = 0.6f)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            // Day name
            Text(
                text = day.date.dayOfWeek.getDisplayName(TextStyle.SHORT, Locale.getDefault()),
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier.width(50.dp)
            )

            // Weather icon
            Icon(
                imageVector = getWeatherIcon(day.condition),
                contentDescription = day.condition,
                tint = getWeatherIconColor(day.condition),
                modifier = Modifier.size(28.dp)
            )

            Spacer(modifier = Modifier.weight(1f))

            // Temperature range
            Row(
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "${day.lowTemp}°",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )

                // Temperature bar
                Box(
                    modifier = Modifier
                        .width(100.dp)
                        .height(6.dp)
                ) {
                    Surface(
                        modifier = Modifier.fillMaxSize(),
                        shape = RoundedCornerShape(3.dp),
                        color = OCCCColors.Gray.copy(alpha = 0.1f)
                    ) {}
                    Surface(
                        modifier = Modifier
                            .fillMaxHeight()
                            .fillMaxWidth(0.7f)
                            .padding(start = 15.dp),
                        shape = RoundedCornerShape(3.dp),
                        color = Color.Transparent
                    ) {
                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .background(
                                    Brush.horizontalGradient(
                                        colors = listOf(
                                            OCCCColors.Gold,
                                            OCCCColors.Orange,
                                            OCCCColors.Coral
                                        )
                                    ),
                                    RoundedCornerShape(3.dp)
                                )
                        )
                    }
                }

                Text(
                    text = "${day.highTemp}°",
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.Bold
                )
            }
        }
    }
}

private fun getWeatherIcon(condition: String): ImageVector {
    return when {
        condition.contains("Sunny", ignoreCase = true) -> Icons.Default.WbSunny
        condition.contains("Cloud", ignoreCase = true) -> Icons.Default.Cloud
        condition.contains("Rain", ignoreCase = true) -> Icons.Default.Grain
        condition.contains("Thunder", ignoreCase = true) -> Icons.Default.Thunderstorm
        condition.contains("Snow", ignoreCase = true) -> Icons.Default.AcUnit
        else -> Icons.Default.WbSunny
    }
}

private fun getWeatherIconColor(condition: String): Color {
    return when {
        condition.contains("Sunny", ignoreCase = true) -> OCCCColors.Gold
        condition.contains("Cloud", ignoreCase = true) -> OCCCColors.Gray
        condition.contains("Rain", ignoreCase = true) -> OCCCColors.DarkOrange
        condition.contains("Thunder", ignoreCase = true) -> OCCCColors.RedOrange
        condition.contains("Snow", ignoreCase = true) -> OCCCColors.Yellow
        else -> OCCCColors.Orange
    }
}
