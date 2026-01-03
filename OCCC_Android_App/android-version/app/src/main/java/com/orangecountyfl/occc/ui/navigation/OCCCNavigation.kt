package com.orangecountyfl.occc.ui.navigation

import com.orangecountyfl.occc.BuildConfig
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.*
import androidx.compose.ui.graphics.vector.ImageVector

sealed class Screen(
    val route: String,
    val title: String,
    val selectedIcon: ImageVector,
    val unselectedIcon: ImageVector
) {
    object Home : Screen(
        route = "home",
        title = "Home",
        selectedIcon = Icons.Filled.Home,
        unselectedIcon = Icons.Outlined.Home
    )

    object Map : Screen(
        route = "map",
        title = "Map",
        selectedIcon = Icons.Filled.Map,
        unselectedIcon = Icons.Outlined.Map
    )

    object Events : Screen(
        route = "events",
        title = "Events",
        selectedIcon = Icons.Filled.CalendarMonth,
        unselectedIcon = Icons.Outlined.CalendarMonth
    )

    object Services : Screen(
        route = "services",
        title = "Services",
        selectedIcon = Icons.Filled.Restaurant,
        unselectedIcon = Icons.Outlined.Restaurant
    )

    object More : Screen(
        route = "more",
        title = "More",
        selectedIcon = Icons.Filled.MoreHoriz,
        unselectedIcon = Icons.Outlined.MoreHoriz
    )

    companion object {
        val bottomNavItems = listOf(Home, Map, Events, Services, More)
    }
}

// Detail screens (not in bottom nav)
sealed class DetailScreen(val route: String) {
    object EventDetail : DetailScreen("event/{eventId}") {
        fun createRoute(eventId: String) = "event/$eventId"
    }

    object POIDetail : DetailScreen("poi/{poiId}") {
        fun createRoute(poiId: String) = "poi/$poiId"
    }

    object Chat : DetailScreen("chat")

    object Search : DetailScreen("search")

    object QRScanner : DetailScreen("qr_scanner")

    object Settings : DetailScreen("settings")

    object Account : DetailScreen("account")

    object Favorites : DetailScreen("favorites")

    object MySchedule : DetailScreen("my_schedule")

    object Notifications : DetailScreen("notifications")

    object About : DetailScreen("about")

    object Parking : DetailScreen("parking")

    object Dining : DetailScreen("dining")

    object Transportation : DetailScreen("transportation")

    object Accessibility : DetailScreen("accessibility")

    object SafetyInfo : DetailScreen("safety_info")

    object WiFiInfo : DetailScreen("wifi_info")

    object Weather : DetailScreen("weather")

    object ReportIssue : DetailScreen("report_issue")

    // New screens
    object FAQ : DetailScreen("faq")

    object Contact : DetailScreen("contact")

    object Sustainability : DetailScreen("sustainability")

    // Settings screens
    object NotificationSettings : DetailScreen("settings/notifications")

    object LanguageSettings : DetailScreen("settings/language")

    object AccessibilitySettings : DetailScreen("settings/accessibility")

    object MapSettings : DetailScreen("settings/map")

    object BusinessServices : DetailScreen("business_services")
}

// Deep link patterns
object DeepLinks {
    const val SCHEME = "occc"
    const val WEB_HOST = BuildConfig.WEB_HOST
    const val WWW_HOST = BuildConfig.WWW_HOST

    fun eventDeepLink(eventId: String) = "$SCHEME://event/$eventId"
    fun mapDeepLink(poiId: String? = null) = if (poiId != null) "$SCHEME://map?poi=$poiId" else "$SCHEME://map"
    fun serviceDeepLink(service: String) = "$SCHEME://$service"
}
