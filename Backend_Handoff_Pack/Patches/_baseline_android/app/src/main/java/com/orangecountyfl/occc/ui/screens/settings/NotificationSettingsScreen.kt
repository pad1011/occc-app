package com.orangecountyfl.occc.ui.screens.settings

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.orangecountyfl.occc.ui.theme.OCCCColors

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun NotificationSettingsScreen(
    onNavigateBack: () -> Unit
) {
    var pushNotificationsEnabled by remember { mutableStateOf(true) }
    var eventReminders by remember { mutableStateOf(true) }
    var eventUpdates by remember { mutableStateOf(true) }
    var parkingAlerts by remember { mutableStateOf(true) }
    var trafficUpdates by remember { mutableStateOf(false) }
    var weatherAlerts by remember { mutableStateOf(true) }
    var promotionalOffers by remember { mutableStateOf(false) }
    var newsletterUpdates by remember { mutableStateOf(false) }
    var emergencyAlerts by remember { mutableStateOf(true) }
    var facilityUpdates by remember { mutableStateOf(true) }
    var diningDeals by remember { mutableStateOf(false) }
    var quietHoursEnabled by remember { mutableStateOf(false) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Notification Settings") },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "Back")
                    }
                }
            )
        }
    ) { paddingValues ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(paddingValues)
                .verticalScroll(rememberScrollState())
        ) {
            // Master Toggle
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                shape = RoundedCornerShape(16.dp),
                color = if (pushNotificationsEnabled) OCCCColors.Orange.copy(alpha = 0.1f) else OCCCColors.LightGray
            ) {
                Row(
                    modifier = Modifier.padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Default.Notifications,
                        contentDescription = null,
                        tint = if (pushNotificationsEnabled) OCCCColors.Orange else OCCCColors.Gray,
                        modifier = Modifier.size(32.dp)
                    )
                    Spacer(modifier = Modifier.width(16.dp))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Push Notifications",
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold
                        )
                        Text(
                            text = if (pushNotificationsEnabled) "Enabled" else "Disabled",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    Switch(
                        checked = pushNotificationsEnabled,
                        onCheckedChange = { pushNotificationsEnabled = it },
                        colors = SwitchDefaults.colors(
                            checkedThumbColor = Color.White,
                            checkedTrackColor = OCCCColors.Orange
                        )
                    )
                }
            }

            // Event Notifications Section
            NotificationSection(
                title = "EVENT NOTIFICATIONS",
                enabled = pushNotificationsEnabled
            ) {
                NotificationToggleItem(
                    icon = Icons.Default.Event,
                    title = "Event Reminders",
                    description = "Get notified before events start",
                    checked = eventReminders,
                    onCheckedChange = { eventReminders = it },
                    enabled = pushNotificationsEnabled
                )
                NotificationToggleItem(
                    icon = Icons.Default.Update,
                    title = "Event Updates",
                    description = "Changes to event schedules or locations",
                    checked = eventUpdates,
                    onCheckedChange = { eventUpdates = it },
                    enabled = pushNotificationsEnabled
                )
            }

            // Facility Notifications Section
            NotificationSection(
                title = "FACILITY ALERTS",
                enabled = pushNotificationsEnabled
            ) {
                NotificationToggleItem(
                    icon = Icons.Default.LocalParking,
                    title = "Parking Alerts",
                    description = "Lot availability and directions",
                    checked = parkingAlerts,
                    onCheckedChange = { parkingAlerts = it },
                    enabled = pushNotificationsEnabled
                )
                NotificationToggleItem(
                    icon = Icons.Default.Traffic,
                    title = "Traffic Updates",
                    description = "Road conditions and alternate routes",
                    checked = trafficUpdates,
                    onCheckedChange = { trafficUpdates = it },
                    enabled = pushNotificationsEnabled
                )
                NotificationToggleItem(
                    icon = Icons.Default.WbSunny,
                    title = "Weather Alerts",
                    description = "Severe weather warnings",
                    checked = weatherAlerts,
                    onCheckedChange = { weatherAlerts = it },
                    enabled = pushNotificationsEnabled
                )
                NotificationToggleItem(
                    icon = Icons.Default.Business,
                    title = "Facility Updates",
                    description = "Building hours and service changes",
                    checked = facilityUpdates,
                    onCheckedChange = { facilityUpdates = it },
                    enabled = pushNotificationsEnabled
                )
            }

            // Emergency Section
            NotificationSection(
                title = "SAFETY & EMERGENCY",
                enabled = pushNotificationsEnabled
            ) {
                NotificationToggleItem(
                    icon = Icons.Default.Warning,
                    title = "Emergency Alerts",
                    description = "Critical safety notifications",
                    checked = emergencyAlerts,
                    onCheckedChange = { emergencyAlerts = it },
                    enabled = pushNotificationsEnabled,
                    isEmergency = true
                )
            }

            // Marketing Section
            NotificationSection(
                title = "MARKETING & OFFERS",
                enabled = pushNotificationsEnabled
            ) {
                NotificationToggleItem(
                    icon = Icons.Default.Restaurant,
                    title = "Dining Deals",
                    description = "Special offers from OCCC restaurants",
                    checked = diningDeals,
                    onCheckedChange = { diningDeals = it },
                    enabled = pushNotificationsEnabled
                )
                NotificationToggleItem(
                    icon = Icons.Default.LocalOffer,
                    title = "Promotional Offers",
                    description = "Special discounts and promotions",
                    checked = promotionalOffers,
                    onCheckedChange = { promotionalOffers = it },
                    enabled = pushNotificationsEnabled
                )
                NotificationToggleItem(
                    icon = Icons.Default.Email,
                    title = "Newsletter Updates",
                    description = "OCCC news and announcements",
                    checked = newsletterUpdates,
                    onCheckedChange = { newsletterUpdates = it },
                    enabled = pushNotificationsEnabled
                )
            }

            // Quiet Hours Section
            NotificationSection(
                title = "QUIET HOURS",
                enabled = pushNotificationsEnabled
            ) {
                Surface(
                    modifier = Modifier.fillMaxWidth(),
                    color = Color.White
                ) {
                    Row(
                        modifier = Modifier.padding(16.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Default.DoNotDisturb,
                            contentDescription = null,
                            tint = if (quietHoursEnabled && pushNotificationsEnabled)
                                OCCCColors.DarkOrange else OCCCColors.Gray.copy(alpha = 0.5f),
                            modifier = Modifier.size(24.dp)
                        )
                        Spacer(modifier = Modifier.width(16.dp))
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = "Enable Quiet Hours",
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Medium,
                                color = if (pushNotificationsEnabled) Color.Unspecified
                                else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.5f)
                            )
                            Text(
                                text = "10:00 PM - 7:00 AM",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant.copy(
                                    alpha = if (pushNotificationsEnabled) 1f else 0.5f
                                )
                            )
                        }
                        Switch(
                            checked = quietHoursEnabled,
                            onCheckedChange = { quietHoursEnabled = it },
                            enabled = pushNotificationsEnabled,
                            colors = SwitchDefaults.colors(
                                checkedThumbColor = Color.White,
                                checkedTrackColor = OCCCColors.DarkOrange
                            )
                        )
                    }
                }
            }

            // Info note
            Text(
                text = "Emergency alerts cannot be disabled for your safety.",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(16.dp)
            )

            Spacer(modifier = Modifier.height(80.dp))
        }
    }
}

@Composable
private fun NotificationSection(
    title: String,
    enabled: Boolean,
    content: @Composable () -> Unit
) {
    Column {
        Text(
            text = title,
            style = MaterialTheme.typography.labelMedium,
            color = if (enabled) OCCCColors.Gray.copy(alpha = 0.6f)
            else OCCCColors.Gray.copy(alpha = 0.3f),
            modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
        )
        Surface(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp),
            shape = RoundedCornerShape(12.dp),
            color = Color.White
        ) {
            Column {
                content()
            }
        }
        Spacer(modifier = Modifier.height(16.dp))
    }
}

@Composable
private fun NotificationToggleItem(
    icon: ImageVector,
    title: String,
    description: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    enabled: Boolean,
    isEmergency: Boolean = false
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(16.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = when {
                !enabled -> OCCCColors.Gray.copy(alpha = 0.3f)
                isEmergency -> OCCCColors.Coral
                checked -> OCCCColors.DarkOrange
                else -> OCCCColors.Gray.copy(alpha = 0.5f)
            },
            modifier = Modifier.size(24.dp)
        )
        Spacer(modifier = Modifier.width(16.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium,
                color = if (enabled) Color.Unspecified
                else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.5f)
            )
            Text(
                text = description,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant.copy(
                    alpha = if (enabled) 1f else 0.5f
                )
            )
        }
        Switch(
            checked = if (isEmergency) true else checked,
            onCheckedChange = if (isEmergency) {
                {}
            } else onCheckedChange,
            enabled = enabled && !isEmergency,
            colors = SwitchDefaults.colors(
                checkedThumbColor = Color.White,
                checkedTrackColor = if (isEmergency) OCCCColors.Coral else OCCCColors.Orange
            )
        )
    }
}
