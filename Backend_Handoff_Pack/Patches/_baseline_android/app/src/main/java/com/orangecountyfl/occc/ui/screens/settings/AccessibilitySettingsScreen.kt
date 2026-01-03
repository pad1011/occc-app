package com.orangecountyfl.occc.ui.screens.settings

import android.content.Intent
import android.net.Uri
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.orangecountyfl.occc.ui.theme.OCCCColors

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AccessibilitySettingsScreen(
    onNavigateBack: () -> Unit
) {
    // Accessibility states
    var largeTextEnabled by remember { mutableStateOf(false) }
    var highContrastEnabled by remember { mutableStateOf(false) }
    var reduceMotionEnabled by remember { mutableStateOf(false) }
    var screenReaderOptimized by remember { mutableStateOf(false) }
    var hapticFeedbackEnabled by remember { mutableStateOf(true) }
    var voiceGuidanceEnabled by remember { mutableStateOf(false) }
    var colorBlindModeEnabled by remember { mutableStateOf(false) }
    var accessibleRoutesOnly by remember { mutableStateOf(false) }
    var audioDescriptionsEnabled by remember { mutableStateOf(false) }
    var signLanguagePreferred by remember { mutableStateOf(false) }

    var textSizeMultiplier by remember { mutableStateOf(1f) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Accessibility") },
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
            // Accessibility Header
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                shape = RoundedCornerShape(16.dp),
                color = OCCCColors.DarkOrange.copy(alpha = 0.1f)
            ) {
                Row(
                    modifier = Modifier.padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Default.Accessibility,
                        contentDescription = null,
                        tint = OCCCColors.DarkOrange,
                        modifier = Modifier.size(32.dp)
                    )
                    Spacer(modifier = Modifier.width(16.dp))
                    Column {
                        Text(
                            text = "Accessibility Features",
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold
                        )
                        Text(
                            text = "Customize your OCCC experience",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }

            // Vision Section
            AccessibilitySection(title = "VISION") {
                AccessibilityToggle(
                    icon = Icons.Default.TextFields,
                    title = "Large Text",
                    description = "Increase text size throughout the app",
                    checked = largeTextEnabled,
                    onCheckedChange = { largeTextEnabled = it }
                )
                HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)

                // Text Size Slider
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
                            text = "Text Size",
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.Medium
                        )
                        Text(
                            text = "${(textSizeMultiplier * 100).toInt()}%",
                            style = MaterialTheme.typography.bodyMedium,
                            color = OCCCColors.Orange
                        )
                    }
                    Slider(
                        value = textSizeMultiplier,
                        onValueChange = { textSizeMultiplier = it },
                        valueRange = 0.75f..1.5f,
                        steps = 5,
                        colors = SliderDefaults.colors(
                            thumbColor = OCCCColors.Orange,
                            activeTrackColor = OCCCColors.Orange
                        ),
                        modifier = Modifier.padding(top = 8.dp)
                    )
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Text(
                            text = "A",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = "A",
                            style = MaterialTheme.typography.titleLarge,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
                HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)

                AccessibilityToggle(
                    icon = Icons.Default.Contrast,
                    title = "High Contrast",
                    description = "Increase contrast for better visibility",
                    checked = highContrastEnabled,
                    onCheckedChange = { highContrastEnabled = it }
                )
                HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)

                AccessibilityToggle(
                    icon = Icons.Default.ColorLens,
                    title = "Color Blind Mode",
                    description = "Adjust colors for color vision deficiency",
                    checked = colorBlindModeEnabled,
                    onCheckedChange = { colorBlindModeEnabled = it }
                )
            }

            // Motion Section
            AccessibilitySection(title = "MOTION") {
                AccessibilityToggle(
                    icon = Icons.Default.Animation,
                    title = "Reduce Motion",
                    description = "Minimize animations and transitions",
                    checked = reduceMotionEnabled,
                    onCheckedChange = { reduceMotionEnabled = it }
                )
            }

            // Audio & Haptics Section
            AccessibilitySection(title = "AUDIO & HAPTICS") {
                AccessibilityToggle(
                    icon = Icons.Default.Vibration,
                    title = "Haptic Feedback",
                    description = "Vibration feedback for interactions",
                    checked = hapticFeedbackEnabled,
                    onCheckedChange = { hapticFeedbackEnabled = it }
                )
                HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)

                AccessibilityToggle(
                    icon = Icons.Default.RecordVoiceOver,
                    title = "Voice Guidance",
                    description = "Audio navigation assistance",
                    checked = voiceGuidanceEnabled,
                    onCheckedChange = { voiceGuidanceEnabled = it }
                )
                HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)

                AccessibilityToggle(
                    icon = Icons.Default.Hearing,
                    title = "Audio Descriptions",
                    description = "Spoken descriptions of visual content",
                    checked = audioDescriptionsEnabled,
                    onCheckedChange = { audioDescriptionsEnabled = it }
                )
            }

            // Screen Reader Section
            AccessibilitySection(title = "SCREEN READER") {
                AccessibilityToggle(
                    icon = Icons.Default.Speaker,
                    title = "Screen Reader Optimization",
                    description = "Optimize layout for TalkBack/VoiceOver",
                    checked = screenReaderOptimized,
                    onCheckedChange = { screenReaderOptimized = it }
                )
            }

            // Navigation Section
            AccessibilitySection(title = "NAVIGATION") {
                AccessibilityToggle(
                    icon = Icons.Default.Accessible,
                    title = "Accessible Routes Only",
                    description = "Show only wheelchair accessible paths",
                    checked = accessibleRoutesOnly,
                    onCheckedChange = { accessibleRoutesOnly = it }
                )
                HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)

                AccessibilityToggle(
                    icon = Icons.Default.SignLanguage,
                    title = "Sign Language Preference",
                    description = "Show sign language options when available",
                    checked = signLanguagePreferred,
                    onCheckedChange = { signLanguagePreferred = it }
                )
            }

            // OCCC Accessibility Resources
            Text(
                text = "OCCC RESOURCES",
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray.copy(alpha = 0.6f),
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
            )

            val context = LocalContext.current
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp),
                shape = RoundedCornerShape(12.dp),
                color = Color.White
            ) {
                Column {
                    ResourceItem(
                        icon = Icons.Default.Accessible,
                        title = "Wheelchair Services",
                        description = "Complimentary wheelchair assistance",
                        onClick = {
                            val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:18884417575"))
                            context.startActivity(intent)
                        }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    ResourceItem(
                        icon = Icons.Default.Hearing,
                        title = "Assistive Listening Devices",
                        description = "Available at Guest Services",
                        onClick = {
                            val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:4076859800"))
                            context.startActivity(intent)
                        }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    ResourceItem(
                        icon = Icons.Default.Pets,
                        title = "Service Animal Relief",
                        description = "Designated areas available",
                        onClick = {
                            // Link to map or more info
                        }
                    )
                    HorizontalDivider(modifier = Modifier.padding(start = 56.dp), color = OCCCColors.LightGray)
                    ResourceItem(
                        icon = Icons.Default.LocalParking,
                        title = "Accessible Parking",
                        description = "ADA-compliant parking available",
                        onClick = {
                            // Link to parking info
                        }
                    )
                }
            }

            Text(
                text = "For additional accessibility assistance, please contact Guest Services at (407) 685-9800.",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(16.dp)
            )

            Spacer(modifier = Modifier.height(80.dp))
        }
    }
}

@Composable
private fun AccessibilitySection(
    title: String,
    content: @Composable () -> Unit
) {
    Column {
        Text(
            text = title,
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
                content()
            }
        }
        Spacer(modifier = Modifier.height(16.dp))
    }
}

@Composable
private fun AccessibilityToggle(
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

@Composable
private fun ResourceItem(
    icon: ImageVector,
    title: String,
    description: String,
    onClick: () -> Unit = {}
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
            tint = OCCCColors.DarkOrange,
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
        Icon(
            imageVector = Icons.Default.ChevronRight,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.onSurfaceVariant
        )
    }
}
