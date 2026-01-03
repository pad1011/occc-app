package com.orangecountyfl.occc.ui.screens.more

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.foundation.Image
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import androidx.hilt.navigation.compose.hiltViewModel
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.ui.components.DemoModeBadge
import com.orangecountyfl.occc.ui.components.GlassCard
import com.orangecountyfl.occc.ui.theme.OCCCColors
import com.orangecountyfl.occc.util.FeatureFlags

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MoreScreen(
    viewModel: MoreViewModel = hiltViewModel(),
    onNavigateToSettings: () -> Unit,
    onNavigateToAccount: () -> Unit,
    onNavigateToFavorites: () -> Unit,
    onNavigateToSchedule: () -> Unit,
    onNavigateToNotifications: () -> Unit,
    onNavigateToAbout: () -> Unit,
    onNavigateToFAQ: () -> Unit = {},
    onNavigateToContact: () -> Unit = {},
    onNavigateToSustainability: () -> Unit = {},
    onNavigateToReportIssue: () -> Unit = {},
    onNavigateToNotificationSettings: () -> Unit = {},
    onNavigateToLanguageSettings: () -> Unit = {},
    onNavigateToAccessibilitySettings: () -> Unit = {},
    onNavigateToMapSettings: () -> Unit = {}
) {
    val uiState by viewModel.uiState.collectAsState()
    val context = LocalContext.current

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.more_title)) },
                actions = {
                    if (uiState.isDemoMode) {
                        DemoModeBadge(modifier = Modifier.padding(end = 16.dp))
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
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            // Sign In Card (dark themed like iOS)
            SignInCard(
                isLoggedIn = uiState.isLoggedIn,
                userName = uiState.userName,
                onClick = onNavigateToAccount
            )

            // MY OCCC Section
            Text(
                text = stringResource(R.string.more_my_occc),
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(start = 4.dp, top = 8.dp)
            )

            Row(
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                // Favorites Card
                MyOCCCCard(
                    title = stringResource(R.string.more_favorites),
                    icon = Icons.Filled.Star,
                    iconColor = OCCCColors.Orange,
                    backgroundColor = OCCCColors.OrangeTint,
                    onClick = onNavigateToFavorites,
                    modifier = Modifier.weight(1f)
                )
                // Schedule Card
                MyOCCCCard(
                    title = stringResource(R.string.more_schedule),
                    icon = Icons.Filled.CalendarMonth,
                    iconColor = OCCCColors.Gold,
                    backgroundColor = OCCCColors.GoldTint,
                    onClick = onNavigateToSchedule,
                    modifier = Modifier.weight(1f)
                )
            }

            // INFORMATION Section
            Text(
                text = stringResource(R.string.more_information),
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(start = 4.dp, top = 8.dp)
            )

            // About OCCC
            ColorfulSettingCard(
                icon = Icons.Outlined.Info,
                iconColor = OCCCColors.DarkOrange,
                title = stringResource(R.string.more_about),
                backgroundColor = OCCCColors.YellowTint,
                onClick = onNavigateToAbout
            )

            // Contact Us
            ColorfulSettingCard(
                icon = Icons.Outlined.Phone,
                iconColor = OCCCColors.Coral,
                title = stringResource(R.string.more_contact_us),
                backgroundColor = OCCCColors.RedTint,
                onClick = onNavigateToContact
            )

            if (FeatureFlags.isReportsEnabled(uiState.isDemoMode)) {
                ColorfulSettingCard(
                    icon = Icons.Outlined.ReportProblem,
                    iconColor = OCCCColors.RedOrange,
                    title = stringResource(R.string.report_issue_title),
                    backgroundColor = OCCCColors.RedTint,
                    onClick = onNavigateToReportIssue
                )
            }

            // FAQ
            ColorfulSettingCard(
                icon = Icons.Outlined.QuestionMark,
                iconColor = OCCCColors.Gold,
                title = stringResource(R.string.more_faq),
                backgroundColor = OCCCColors.GoldTint,
                onClick = onNavigateToFAQ
            )

            // Sustainability
            ColorfulSettingCard(
                icon = Icons.Outlined.Eco,
                iconColor = OCCCColors.Gold,
                title = stringResource(R.string.more_sustainability),
                backgroundColor = OCCCColors.YellowTint,
                onClick = onNavigateToSustainability
            )

            // SETTINGS Section
            Text(
                text = stringResource(R.string.more_settings),
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                fontWeight = FontWeight.Bold,
                modifier = Modifier.padding(start = 4.dp, top = 8.dp)
            )

            // Notifications
            ColorfulSettingCard(
                icon = Icons.Filled.Notifications,
                iconColor = OCCCColors.RedOrange,
                title = stringResource(R.string.more_notifications),
                backgroundColor = OCCCColors.RedTint,
                onClick = onNavigateToNotificationSettings
            )

            // Map Settings
            ColorfulSettingCard(
                icon = Icons.Filled.Map,
                iconColor = OCCCColors.Orange,
                title = stringResource(R.string.map_settings_title),
                backgroundColor = OCCCColors.OrangeTint,
                onClick = onNavigateToMapSettings
            )

            // Language
            ColorfulSettingCard(
                icon = Icons.Filled.Language,
                iconColor = OCCCColors.DarkOrange,
                title = stringResource(R.string.settings_language),
                backgroundColor = OCCCColors.YellowTint,
                onClick = onNavigateToLanguageSettings
            )

            // Accessibility
            ColorfulSettingCard(
                icon = Icons.Filled.Accessibility,
                iconColor = OCCCColors.DarkOrange,
                title = stringResource(R.string.services_accessibility),
                backgroundColor = OCCCColors.YellowTint,
                onClick = onNavigateToAccessibilitySettings
            )

            if (uiState.showDeveloperOptions) {
                ColorfulSettingCard(
                    icon = Icons.Default.AutoAwesome,
                    iconColor = OCCCColors.Orange,
                    title = stringResource(R.string.more_demo_mode),
                    backgroundColor = OCCCColors.OrangeTint,
                    onClick = { viewModel.setDemoMode(!uiState.isDemoMode) },
                    showToggle = true,
                    isToggled = uiState.isDemoMode
                )
            }

            // App Info Footer
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 24.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(
                    text = stringResource(R.string.more_app_version, uiState.appVersion),
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.Medium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Text(
                    text = stringResource(R.string.more_copyright, 2025),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.7f)
                )
            }

            Spacer(modifier = Modifier.height(80.dp)) // Bottom nav space
        }
    }
}

@Composable
private fun SignInCard(
    isLoggedIn: Boolean,
    userName: String?,
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(20.dp),
        color = OCCCColors.DarkOrange
    ) {
        Box {
            // Background gradient
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .background(
                        Brush.horizontalGradient(
                            colors = listOf(
                                OCCCColors.DarkOrange,
                                OCCCColors.RedOrange
                            )
                        )
                    )
            )

            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(20.dp),
                horizontalArrangement = Arrangement.spacedBy(16.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                // Avatar
                Surface(
                    shape = CircleShape,
                    color = Color.White.copy(alpha = 0.2f),
                    modifier = Modifier.size(56.dp)
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Icon(
                            imageVector = if (isLoggedIn) Icons.Filled.Person else Icons.Outlined.Person,
                            contentDescription = null,
                            tint = Color.White,
                            modifier = Modifier.size(32.dp)
                        )
                    }
                }

                Column(modifier = Modifier.weight(1f)) {
                    Text(
                        text = if (isLoggedIn) userName ?: stringResource(R.string.sign_in_user) else stringResource(R.string.more_sign_in),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = Color.White
                    )
                    Text(
                        text = if (isLoggedIn) stringResource(R.string.sign_in_view_account) else stringResource(R.string.more_sign_in_desc),
                        style = MaterialTheme.typography.bodySmall,
                        color = Color.White.copy(alpha = 0.7f)
                    )
                }

                Icon(
                    imageVector = Icons.Default.ChevronRight,
                    contentDescription = null,
                    tint = Color.White.copy(alpha = 0.7f)
                )
            }
        }
    }
}

@Composable
private fun MyOCCCCard(
    title: String,
    icon: ImageVector,
    iconColor: Color,
    backgroundColor: Color,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        onClick = onClick,
        modifier = modifier.height(100.dp),
        shape = RoundedCornerShape(20.dp),
        color = backgroundColor,
        shadowElevation = 2.dp
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(16.dp),
            verticalArrangement = Arrangement.SpaceBetween
        ) {
            Surface(
                shape = CircleShape,
                color = iconColor.copy(alpha = 0.15f),
                modifier = Modifier.size(40.dp)
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = iconColor,
                        modifier = Modifier.size(22.dp)
                    )
                }
            }

            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.Bold,
                color = OCCCColors.Gray
            )
        }
    }
}

@Composable
private fun ColorfulSettingCard(
    icon: ImageVector,
    iconColor: Color,
    title: String,
    backgroundColor: Color,
    onClick: () -> Unit,
    showToggle: Boolean = false,
    isToggled: Boolean = false
) {
    Surface(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        color = backgroundColor
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Surface(
                shape = CircleShape,
                color = iconColor.copy(alpha = 0.15f),
                modifier = Modifier.size(40.dp)
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = iconColor,
                        modifier = Modifier.size(22.dp)
                    )
                }
            }
            Text(
                text = title,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.Medium,
                modifier = Modifier.weight(1f),
                color = OCCCColors.Gray
            )
            if (showToggle) {
                Switch(
                    checked = isToggled,
                    onCheckedChange = null,
                    colors = SwitchDefaults.colors(
                        checkedThumbColor = Color.White,
                        checkedTrackColor = OCCCColors.Orange
                    )
                )
            } else {
                Icon(
                    imageVector = Icons.Default.ChevronRight,
                    contentDescription = null,
                    tint = OCCCColors.Gray.copy(alpha = 0.5f),
                    modifier = Modifier.size(20.dp)
                )
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SettingsScreen(
    viewModel: MoreViewModel = hiltViewModel(),
    onNavigateBack: () -> Unit
) {
    val uiState by viewModel.uiState.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.settings_title)) },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = stringResource(R.string.action_back))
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
            // Language
            ListItem(
                headlineContent = { Text(stringResource(R.string.settings_language)) },
                supportingContent = { Text(uiState.selectedLanguage) },
                leadingContent = {
                    Icon(Icons.Outlined.Language, contentDescription = null, tint = OCCCColors.Orange)
                },
                trailingContent = {
                    Icon(Icons.Default.ChevronRight, contentDescription = null)
                },
                modifier = Modifier.clickable { /* Show language picker */ }
            )
            HorizontalDivider()

            // Accessibility
            ListItem(
                headlineContent = { Text(stringResource(R.string.settings_high_contrast)) },
                supportingContent = { Text(stringResource(R.string.settings_high_contrast_desc)) },
                leadingContent = {
                    Icon(Icons.Outlined.Contrast, contentDescription = null, tint = OCCCColors.Orange)
                },
                trailingContent = {
                    Switch(
                        checked = uiState.highContrastMode,
                        onCheckedChange = { viewModel.setHighContrastMode(it) }
                    )
                }
            )
            HorizontalDivider()

            ListItem(
                headlineContent = { Text(stringResource(R.string.settings_reduce_motion)) },
                supportingContent = { Text(stringResource(R.string.settings_reduce_motion_desc)) },
                leadingContent = {
                    Icon(Icons.Outlined.Animation, contentDescription = null, tint = OCCCColors.Orange)
                },
                trailingContent = {
                    Switch(
                        checked = uiState.reduceMotion,
                        onCheckedChange = { viewModel.setReduceMotion(it) }
                    )
                }
            )
            HorizontalDivider()

            // Map settings
            ListItem(
                headlineContent = { Text(stringResource(R.string.settings_interactive_map)) },
                supportingContent = { Text(stringResource(R.string.settings_interactive_map_desc)) },
                leadingContent = {
                    Icon(Icons.Outlined.Map, contentDescription = null, tint = OCCCColors.Orange)
                },
                trailingContent = {
                    Switch(
                        checked = uiState.useInteractiveMap,
                        onCheckedChange = { viewModel.setUseInteractiveMap(it) }
                    )
                }
            )
            HorizontalDivider()

            // Demo mode (for testing)
            if (uiState.showDeveloperOptions) {
                ListItem(
                    headlineContent = { Text(stringResource(R.string.settings_demo_mode)) },
                    supportingContent = { Text(stringResource(R.string.settings_demo_mode_desc)) },
                    leadingContent = {
                        Icon(Icons.Outlined.DeveloperMode, contentDescription = null, tint = OCCCColors.Orange)
                    },
                    trailingContent = {
                        Switch(
                            checked = uiState.isDemoMode,
                            onCheckedChange = { viewModel.setDemoMode(it) }
                        )
                    }
                )
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AboutScreen(onNavigateBack: () -> Unit) {
    val context = LocalContext.current

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.about_title)) },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = stringResource(R.string.action_back))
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
            // Header Image
            Image(
                painter = painterResource(id = R.drawable.occc_building),
                contentDescription = null,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(220.dp),
                contentScale = ContentScale.Crop
            )

            Column(
                modifier = Modifier.padding(horizontal = 16.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(24.dp)
            ) {
                Text(
                    text = stringResource(R.string.app_full_name),
                    style = MaterialTheme.typography.headlineSmall,
                    fontWeight = FontWeight.Bold,
                    textAlign = TextAlign.Center
                )

                Text(
                    text = stringResource(R.string.app_tagline),
                    style = MaterialTheme.typography.titleMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center
                )

                GlassCard(modifier = Modifier.fillMaxWidth()) {
                    Column(
                        modifier = Modifier.padding(16.dp),
                        verticalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.clickable {
                                val intent = Intent(
                                    Intent.ACTION_VIEW,
                                    Uri.parse("https://maps.google.com/?q=9800+International+Drive,+Orlando,+FL+32819")
                                )
                                context.startActivity(intent)
                            }
                        ) {
                            Icon(
                                imageVector = Icons.Default.LocationOn,
                                contentDescription = null,
                                tint = OCCCColors.Orange
                            )
                            Column {
                                Text(
                                    text = stringResource(R.string.about_address_line1),
                                    style = MaterialTheme.typography.bodyMedium
                                )
                                Text(
                                    text = stringResource(R.string.about_address_line2),
                                    style = MaterialTheme.typography.bodyMedium
                                )
                            }
                        }

                        Row(
                            horizontalArrangement = Arrangement.spacedBy(12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.clickable {
                                val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:4076859800"))
                                context.startActivity(intent)
                            }
                        ) {
                            Icon(
                                imageVector = Icons.Default.Phone,
                                contentDescription = null,
                                tint = OCCCColors.Orange
                            )
                            Text(
                                text = stringResource(R.string.about_phone),
                                style = MaterialTheme.typography.bodyMedium
                            )
                        }

                        Row(
                            horizontalArrangement = Arrangement.spacedBy(12.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.clickable {
                                val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://www.occc.net"))
                                context.startActivity(intent)
                            }
                        ) {
                            Icon(
                                imageVector = Icons.Default.Language,
                                contentDescription = null,
                                tint = OCCCColors.Orange
                            )
                            Text(
                                text = stringResource(R.string.about_website),
                                style = MaterialTheme.typography.bodyMedium,
                                color = OCCCColors.Orange
                            )
                        }
                    }
                }

                Text(
                    text = stringResource(R.string.about_description),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    textAlign = TextAlign.Center
                )
            }


        }
    }
}
