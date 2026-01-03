package com.orangecountyfl.occc.ui.screens.settings

import androidx.compose.foundation.clickable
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

enum class MapStyle {
    STANDARD,
    SATELLITE,
    HYBRID,
    TERRAIN
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MapSettingsScreen(
    onNavigateBack: () -> Unit
) {
    var selectedMapStyle by remember { mutableStateOf(MapStyle.STANDARD) }
    var showLabels by remember { mutableStateOf(true) }
    var showTraffic by remember { mutableStateOf(false) }
    var showParking by remember { mutableStateOf(true) }
    var showRestrooms by remember { mutableStateOf(true) }
    var showDining by remember { mutableStateOf(true) }
    var showATMs by remember { mutableStateOf(false) }
    var showAccessibility by remember { mutableStateOf(false) }
    var autoRotate by remember { mutableStateOf(true) }
    var show3DBuildings by remember { mutableStateOf(true) }
    var offlineMapsEnabled by remember { mutableStateOf(false) }
    var cacheSize by remember { mutableStateOf(50) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Map Settings") },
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
            // Map Style Section
            Text(
                text = "MAP STYLE",
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray.copy(alpha = 0.6f),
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
                    MapStyleOption(
                        title = "Standard",
                        description = "Default map view",
                        icon = Icons.Default.Map,
                        isSelected = selectedMapStyle == MapStyle.STANDARD,
                        onClick = { selectedMapStyle = MapStyle.STANDARD }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapStyleOption(
                        title = "Satellite",
                        description = "Aerial imagery",
                        icon = Icons.Default.Satellite,
                        isSelected = selectedMapStyle == MapStyle.SATELLITE,
                        onClick = { selectedMapStyle = MapStyle.SATELLITE }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapStyleOption(
                        title = "Hybrid",
                        description = "Satellite with labels",
                        icon = Icons.Default.Layers,
                        isSelected = selectedMapStyle == MapStyle.HYBRID,
                        onClick = { selectedMapStyle = MapStyle.HYBRID }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapStyleOption(
                        title = "Terrain",
                        description = "Topographic view",
                        icon = Icons.Default.Terrain,
                        isSelected = selectedMapStyle == MapStyle.TERRAIN,
                        onClick = { selectedMapStyle = MapStyle.TERRAIN }
                    )
                }
            }

            Spacer(modifier = Modifier.height(24.dp))

            // Display Options Section
            Text(
                text = "DISPLAY OPTIONS",
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray.copy(alpha = 0.6f),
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
                    MapToggle(
                        icon = Icons.Default.Label,
                        title = "Show Labels",
                        description = "Display room and area names",
                        checked = showLabels,
                        onCheckedChange = { showLabels = it }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapToggle(
                        icon = Icons.Default.Traffic,
                        title = "Show Traffic",
                        description = "Live traffic conditions",
                        checked = showTraffic,
                        onCheckedChange = { showTraffic = it }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapToggle(
                        icon = Icons.Default.ViewInAr,
                        title = "3D Buildings",
                        description = "Show building footprints in 3D",
                        checked = show3DBuildings,
                        onCheckedChange = { show3DBuildings = it }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapToggle(
                        icon = Icons.Default.RotateRight,
                        title = "Auto-Rotate",
                        description = "Rotate map based on heading",
                        checked = autoRotate,
                        onCheckedChange = { autoRotate = it }
                    )
                }
            }

            Spacer(modifier = Modifier.height(24.dp))

            // Points of Interest Section
            Text(
                text = "SHOW ON MAP",
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray.copy(alpha = 0.6f),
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
                    MapToggle(
                        icon = Icons.Default.LocalParking,
                        title = "Parking Lots",
                        description = "Parking locations and availability",
                        checked = showParking,
                        onCheckedChange = { showParking = it }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapToggle(
                        icon = Icons.Default.Wc,
                        title = "Restrooms",
                        description = "Restroom locations",
                        checked = showRestrooms,
                        onCheckedChange = { showRestrooms = it }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapToggle(
                        icon = Icons.Default.Restaurant,
                        title = "Dining",
                        description = "Restaurants and food vendors",
                        checked = showDining,
                        onCheckedChange = { showDining = it }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapToggle(
                        icon = Icons.Default.LocalAtm,
                        title = "ATMs",
                        description = "ATM locations",
                        checked = showATMs,
                        onCheckedChange = { showATMs = it }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    MapToggle(
                        icon = Icons.Default.Accessible,
                        title = "Accessibility Features",
                        description = "Accessible routes and facilities",
                        checked = showAccessibility,
                        onCheckedChange = { showAccessibility = it }
                    )
                }
            }

            Spacer(modifier = Modifier.height(24.dp))

            // Offline Maps Section
            Text(
                text = "OFFLINE MAPS",
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray.copy(alpha = 0.6f),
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
                    MapToggle(
                        icon = Icons.Default.OfflinePin,
                        title = "Enable Offline Maps",
                        description = "Download maps for offline use",
                        checked = offlineMapsEnabled,
                        onCheckedChange = { offlineMapsEnabled = it }
                    )

                    if (offlineMapsEnabled) {
                        HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)

                        // Cache Size Slider
                        Column(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(16.dp)
                        ) {
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.SpaceBetween
                            ) {
                                Text(
                                    text = "Cache Size",
                                    style = MaterialTheme.typography.bodyMedium,
                                    fontWeight = FontWeight.Medium
                                )
                                Text(
                                    text = "${cacheSize} MB",
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = OCCCColors.Orange
                                )
                            }
                            Slider(
                                value = cacheSize.toFloat(),
                                onValueChange = { cacheSize = it.toInt() },
                                valueRange = 25f..200f,
                                steps = 6,
                                colors = SliderDefaults.colors(
                                    thumbColor = OCCCColors.Orange,
                                    activeTrackColor = OCCCColors.Orange
                                ),
                                modifier = Modifier.padding(top = 8.dp)
                            )
                        }

                        HorizontalDivider(modifier = Modifier.padding(start = 16.dp), color = OCCCColors.LightGray)

                        // Download Status
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable { /* Download maps */ }
                                .padding(16.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(
                                imageVector = Icons.Default.Download,
                                contentDescription = null,
                                tint = OCCCColors.DarkOrange,
                                modifier = Modifier.size(24.dp)
                            )
                            Spacer(modifier = Modifier.width(16.dp))
                            Column(modifier = Modifier.weight(1f)) {
                                Text(
                                    text = "Download OCCC Maps",
                                    style = MaterialTheme.typography.bodyMedium,
                                    fontWeight = FontWeight.Medium
                                )
                                Text(
                                    text = "Last updated: Never",
                                    style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                            Icon(
                                imageVector = Icons.Default.ChevronRight,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            }

            // Clear Cache Button
            if (offlineMapsEnabled) {
                Spacer(modifier = Modifier.height(16.dp))
                OutlinedButton(
                    onClick = { /* Clear cache */ },
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp),
                    colors = ButtonDefaults.outlinedButtonColors(
                        contentColor = OCCCColors.Coral
                    ),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.DeleteSweep,
                        contentDescription = null,
                        modifier = Modifier.size(18.dp)
                    )
                    Spacer(modifier = Modifier.width(8.dp))
                    Text("Clear Map Cache")
                }
            }

            Text(
                text = "Offline maps require storage space and may not include real-time information.",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(16.dp)
            )

            Spacer(modifier = Modifier.height(80.dp))
        }
    }
}

@Composable
private fun MapStyleOption(
    title: String,
    description: String,
    icon: ImageVector,
    isSelected: Boolean,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(16.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(
            imageVector = icon,
            contentDescription = null,
            tint = if (isSelected) OCCCColors.Orange else OCCCColors.Gray.copy(alpha = 0.5f),
            modifier = Modifier.size(24.dp)
        )
        Spacer(modifier = Modifier.width(16.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium
            )
            Text(
                text = description,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
        RadioButton(
            selected = isSelected,
            onClick = onClick,
            colors = RadioButtonDefaults.colors(
                selectedColor = OCCCColors.Orange
            )
        )
    }
}

@Composable
private fun MapToggle(
    icon: ImageVector,
    title: String,
    description: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit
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
            tint = if (checked) OCCCColors.DarkOrange else OCCCColors.Gray.copy(alpha = 0.5f),
            modifier = Modifier.size(24.dp)
        )
        Spacer(modifier = Modifier.width(16.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium
            )
            Text(
                text = description,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
        Switch(
            checked = checked,
            onCheckedChange = onCheckedChange,
            colors = SwitchDefaults.colors(
                checkedThumbColor = Color.White,
                checkedTrackColor = OCCCColors.Orange
            )
        )
    }
}
