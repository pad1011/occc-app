package com.orangecountyfl.occc.ui.navigation

import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.navigation.NavHostController
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.navArgument
import androidx.navigation.navDeepLink
import com.orangecountyfl.occc.ui.screens.home.HomeScreen
import com.orangecountyfl.occc.ui.screens.map.MapScreen
import com.orangecountyfl.occc.ui.screens.map.POIDetailScreen
import com.orangecountyfl.occc.ui.screens.events.EventsScreen
import com.orangecountyfl.occc.ui.screens.events.EventDetailScreen
import com.orangecountyfl.occc.ui.screens.services.ServicesScreen
import com.orangecountyfl.occc.ui.screens.services.ParkingScreen
import com.orangecountyfl.occc.ui.screens.services.DiningScreen
import com.orangecountyfl.occc.ui.screens.services.TransportationScreen
import com.orangecountyfl.occc.ui.screens.services.AccessibilityScreen
import com.orangecountyfl.occc.ui.screens.services.SafetyScreen
import com.orangecountyfl.occc.ui.screens.services.WiFiScreen
import com.orangecountyfl.occc.ui.screens.services.BusinessServicesScreen
import com.orangecountyfl.occc.ui.screens.weather.WeatherScreen
import com.orangecountyfl.occc.ui.screens.more.MoreScreen
import com.orangecountyfl.occc.ui.screens.more.SettingsScreen
import com.orangecountyfl.occc.ui.screens.more.AboutScreen
import com.orangecountyfl.occc.ui.screens.more.FAQScreen
import com.orangecountyfl.occc.ui.screens.more.ContactScreen
import com.orangecountyfl.occc.ui.screens.more.SustainabilityScreen
import com.orangecountyfl.occc.ui.screens.chat.ChatScreen
import com.orangecountyfl.occc.ui.screens.search.SearchScreen
import com.orangecountyfl.occc.ui.screens.auth.AccountScreen
import com.orangecountyfl.occc.ui.screens.reports.ReportIssueScreen
import com.orangecountyfl.occc.ui.screens.favorites.FavoritesScreen
import com.orangecountyfl.occc.ui.screens.schedule.ScheduleScreen
import com.orangecountyfl.occc.ui.screens.notifications.NotificationsScreen
import com.orangecountyfl.occc.ui.screens.scanner.QRScannerScreen
import com.orangecountyfl.occc.ui.screens.settings.NotificationSettingsScreen
import com.orangecountyfl.occc.ui.screens.settings.LanguageSettingsScreen
import com.orangecountyfl.occc.ui.screens.settings.AccessibilitySettingsScreen
import com.orangecountyfl.occc.ui.screens.settings.MapSettingsScreen
import com.orangecountyfl.occc.ui.screens.common.FeatureUnavailableScreen

@Composable
fun OCCCNavHost(
    navController: NavHostController,
    modifier: Modifier = Modifier,
    startDestination: String = Screen.Home.route
) {
    val featureGateViewModel: FeatureGateViewModel = hiltViewModel()
    val featureGateState by featureGateViewModel.uiState.collectAsState()

    NavHost(
        navController = navController,
        startDestination = startDestination,
        modifier = modifier
    ) {
        // Bottom Navigation Screens
        composable(route = Screen.Home.route) {
            HomeScreen(
                onNavigateToChat = { navController.navigate(DetailScreen.Chat.route) },
                onNavigateToEvent = { eventId ->
                    navController.navigate(DetailScreen.EventDetail.createRoute(eventId))
                },
                onNavigateToMap = { navController.navigate(Screen.Map.route) },
                onNavigateToServices = { navController.navigate(Screen.Services.route) },
                onNavigateToEvents = { navController.navigate(Screen.Events.route) },
                onNavigateToParking = { navController.navigate(DetailScreen.Parking.route) },
                onNavigateToDining = { navController.navigate(DetailScreen.Dining.route) },
                onNavigateToNotifications = { navController.navigate(DetailScreen.Notifications.route) },
                onNavigateToWiFi = { navController.navigate(DetailScreen.WiFiInfo.route) },
                onNavigateToAccessibility = { navController.navigate(DetailScreen.Accessibility.route) },
                onNavigateToSafety = { navController.navigate(DetailScreen.SafetyInfo.route) },
                onNavigateToTransportation = { navController.navigate(DetailScreen.Transportation.route) },
                onNavigateToFAQ = { navController.navigate(DetailScreen.FAQ.route) },
                onNavigateToBusinessServices = { navController.navigate(DetailScreen.BusinessServices.route) },
                onNavigateToLanguageSettings = { navController.navigate(DetailScreen.LanguageSettings.route) }
            )
        }

        composable(route = Screen.Map.route) {
            MapScreen(
                onNavigateToPOI = { poiId ->
                    navController.navigate(DetailScreen.POIDetail.createRoute(poiId))
                }
            )
        }

        composable(route = Screen.Events.route) {
            EventsScreen(
                onNavigateToEvent = { eventId ->
                    navController.navigate(DetailScreen.EventDetail.createRoute(eventId))
                }
            )
        }

        composable(route = Screen.Services.route) {
            ServicesScreen(
                onNavigateToParking = { navController.navigate(DetailScreen.Parking.route) },
                onNavigateToDining = { navController.navigate(DetailScreen.Dining.route) },
                onNavigateToTransportation = { navController.navigate(DetailScreen.Transportation.route) },
                onNavigateToAccessibility = { navController.navigate(DetailScreen.Accessibility.route) },
                onNavigateToSafety = { navController.navigate(DetailScreen.SafetyInfo.route) },
                onNavigateToWiFi = { navController.navigate(DetailScreen.WiFiInfo.route) },
                onNavigateToWeather = { navController.navigate(DetailScreen.Weather.route) },
                onNavigateToBusinessServices = { navController.navigate(DetailScreen.BusinessServices.route) }
            )
        }

        composable(route = Screen.More.route) {
            MoreScreen(
                onNavigateToSettings = { navController.navigate(DetailScreen.Settings.route) },
                onNavigateToAccount = { navController.navigate(DetailScreen.Account.route) },
                onNavigateToFavorites = { navController.navigate(DetailScreen.Favorites.route) },
                onNavigateToSchedule = { navController.navigate(DetailScreen.MySchedule.route) },
                onNavigateToNotifications = { navController.navigate(DetailScreen.Notifications.route) },
                onNavigateToAbout = { navController.navigate(DetailScreen.About.route) },
                onNavigateToFAQ = { navController.navigate(DetailScreen.FAQ.route) },
                onNavigateToContact = { navController.navigate(DetailScreen.Contact.route) },
                onNavigateToSustainability = { navController.navigate(DetailScreen.Sustainability.route) },
                onNavigateToNotificationSettings = { navController.navigate(DetailScreen.NotificationSettings.route) },
                onNavigateToLanguageSettings = { navController.navigate(DetailScreen.LanguageSettings.route) },
                onNavigateToAccessibilitySettings = { navController.navigate(DetailScreen.AccessibilitySettings.route) },
                onNavigateToMapSettings = { navController.navigate(DetailScreen.MapSettings.route) },
                onNavigateToReportIssue = { navController.navigate(DetailScreen.ReportIssue.route) }
            )
        }

        // Detail Screens
        composable(
            route = DetailScreen.EventDetail.route,
            arguments = listOf(
                navArgument("eventId") { type = NavType.StringType }
            ),
            deepLinks = listOf(
                navDeepLink { uriPattern = "${DeepLinks.SCHEME}://event/{eventId}" },
                navDeepLink { uriPattern = "https://${DeepLinks.WEB_HOST}/app/event/{eventId}" },
                navDeepLink { uriPattern = "https://${DeepLinks.WWW_HOST}/app/event/{eventId}" }
            )
        ) { backStackEntry ->
            val eventId = backStackEntry.arguments?.getString("eventId") ?: return@composable
            EventDetailScreen(
                eventId = eventId,
                onNavigateBack = { navController.popBackStack() },
                onNavigateToMap = { poiId ->
                    navController.navigate(DetailScreen.POIDetail.createRoute(poiId))
                }
            )
        }

        composable(route = DetailScreen.Chat.route) {
            if (featureGateState.isChatEnabled) {
                ChatScreen(
                    onNavigateBack = { navController.popBackStack() }
                )
            } else {
                FeatureUnavailableScreen(
                    title = "Chat unavailable",
                    message = "Sunny chat is disabled for this release.",
                    onNavigateBack = { navController.popBackStack() }
                )
            }
        }

        composable(route = DetailScreen.ReportIssue.route) {
            if (featureGateState.isReportsEnabled) {
                ReportIssueScreen(onNavigateBack = { navController.popBackStack() })
            } else {
                FeatureUnavailableScreen(
                    title = "Report issue unavailable",
                    message = "Report submission is disabled for this release.",
                    onNavigateBack = { navController.popBackStack() }
                )
            }
        }

        composable(route = DetailScreen.Search.route) {
            SearchScreen(
                onNavigateBack = { navController.popBackStack() },
                onNavigateToEvent = { eventId ->
                    navController.navigate(DetailScreen.EventDetail.createRoute(eventId))
                },
                onNavigateToPOI = { poiId ->
                    navController.navigate(DetailScreen.POIDetail.createRoute(poiId))
                }
            )
        }

        composable(route = DetailScreen.Settings.route) {
            SettingsScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(
            route = DetailScreen.POIDetail.route,
            arguments = listOf(
                navArgument("poiId") { type = NavType.StringType }
            )
        ) { backStackEntry ->
            if (featureGateState.isFloorPlansEnabled) {
                val poiId = backStackEntry.arguments?.getString("poiId") ?: return@composable
                POIDetailScreen(
                    poiId = poiId,
                    onNavigateBack = { navController.popBackStack() },
                    onNavigateToMap = { navController.navigate(Screen.Map.route) }
                )
            } else {
                FeatureUnavailableScreen(
                    title = "Indoor map details unavailable",
                    message = "POI details are disabled for this release. Use the interactive map to browse locations.",
                    onNavigateBack = { navController.popBackStack() }
                )
            }
        }

        composable(route = DetailScreen.Account.route) {
            AccountScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.About.route) {
            AboutScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        // Service Detail Screens
        composable(
            route = DetailScreen.Parking.route,
            deepLinks = listOf(
                navDeepLink { uriPattern = "${DeepLinks.SCHEME}://parking" }
            )
        ) {
            ParkingScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(
            route = DetailScreen.Dining.route,
            deepLinks = listOf(
                navDeepLink { uriPattern = "${DeepLinks.SCHEME}://dining" }
            )
        ) {
            DiningScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.Transportation.route) {
            TransportationScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.Accessibility.route) {
            AccessibilityScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.SafetyInfo.route) {
            SafetyScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.WiFiInfo.route) {
            WiFiScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.BusinessServices.route) {
            BusinessServicesScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        // User Screens
        composable(route = DetailScreen.Favorites.route) {
            FavoritesScreen(
                onNavigateBack = { navController.popBackStack() },
                onNavigateToEvent = { eventId ->
                    navController.navigate(DetailScreen.EventDetail.createRoute(eventId))
                },
                onNavigateToPOI = { poiId ->
                    navController.navigate(DetailScreen.POIDetail.createRoute(poiId))
                }
            )
        }

        composable(route = DetailScreen.MySchedule.route) {
            ScheduleScreen(
                onNavigateBack = { navController.popBackStack() },
                onNavigateToEvent = { eventId ->
                    navController.navigate(DetailScreen.EventDetail.createRoute(eventId))
                }
            )
        }

        composable(route = DetailScreen.Notifications.route) {
            NotificationsScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        // Weather Screen
        composable(route = DetailScreen.Weather.route) {
            if (featureGateState.isWeatherEnabled) {
                WeatherScreen(
                    onNavigateBack = { navController.popBackStack() }
                )
            } else {
                FeatureUnavailableScreen(
                    title = "Weather unavailable",
                    message = "Weather data is disabled for this release.",
                    onNavigateBack = { navController.popBackStack() }
                )
            }
        }

        // QR Scanner
        composable(route = DetailScreen.QRScanner.route) {
            QRScannerScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        // FAQ Screen
        composable(route = DetailScreen.FAQ.route) {
            FAQScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        // Contact Screen
        composable(route = DetailScreen.Contact.route) {
            ContactScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        // Sustainability Screen
        composable(route = DetailScreen.Sustainability.route) {
            SustainabilityScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        // Settings Screens
        composable(route = DetailScreen.NotificationSettings.route) {
            NotificationSettingsScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.LanguageSettings.route) {
            LanguageSettingsScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.AccessibilitySettings.route) {
            AccessibilitySettingsScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }

        composable(route = DetailScreen.MapSettings.route) {
            MapSettingsScreen(
                onNavigateBack = { navController.popBackStack() }
            )
        }
    }
}
