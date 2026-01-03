package com.orangecountyfl.occc.ui.screens.home

import androidx.compose.animation.*
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import coil.compose.AsyncImage
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.domain.model.Event
import com.orangecountyfl.occc.ui.components.*
import com.orangecountyfl.occc.ui.theme.OCCCColors
import java.time.format.DateTimeFormatter
import android.content.Intent
import android.net.Uri

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(
    viewModel: HomeViewModel = hiltViewModel(),
    onNavigateToChat: () -> Unit,
    onNavigateToEvent: (String) -> Unit,
    onNavigateToMap: () -> Unit,
    onNavigateToServices: () -> Unit,
    onNavigateToEvents: () -> Unit = {},
    onNavigateToParking: () -> Unit = {},
    onNavigateToDining: () -> Unit = {},
    onNavigateToNotifications: () -> Unit = {},
    onNavigateToWiFi: () -> Unit = {},
    onNavigateToAccessibility: () -> Unit = {},
    onNavigateToSafety: () -> Unit = {},
    onNavigateToTransportation: () -> Unit = {},
    onNavigateToFAQ: () -> Unit = {},
    onNavigateToBusinessServices: () -> Unit = {},
    onNavigateToLanguageSettings: () -> Unit = {}
) {
    val uiState by viewModel.uiState.collectAsState()
    val scrollState = rememberScrollState()
    val context = LocalContext.current

    Scaffold(
        contentWindowInsets = WindowInsets(0, 0, 0, 0)
    ) { paddingValues ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .background(
                    Brush.verticalGradient(
                        colors = listOf(
                            OCCCColors.White,
                            OCCCColors.OrangeTint
                        )
                    )
                )
                .padding(bottom = paddingValues.calculateBottomPadding())
        ) {
            HomeTopBar(
                isDemoMode = uiState.isDemoMode,
                selectedRole = uiState.selectedRole,
                onLogoClick = { viewModel.selectRole(UserRole.ATTENDEE) },
                onLanguageClick = onNavigateToLanguageSettings,
                onPhoneClick = {
                    val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:4076859800"))
                    context.startActivity(intent)
                },
                onNotificationsClick = onNavigateToNotifications
            )

            // Alert Banner (Sticky)
            uiState.currentAlert?.let { alert ->
                AlertBanner(
                    alert = alert,
                    onDismiss = { viewModel.dismissAlert() },
                    modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
                )
            }

            Column(
                modifier = Modifier
                    .weight(1f)
                    .verticalScroll(scrollState)
            ) {
                if (uiState.isChatEnabled) {
                    SunnyGuideCard(
                        onChatClick = onNavigateToChat,
                        modifier = Modifier.padding(horizontal = 16.dp)
                    )
                }

                if (uiState.isDemoMode) {
                    Spacer(modifier = Modifier.height(12.dp))
                    DemoDataBadge(
                        modifier = Modifier
                            .align(Alignment.CenterHorizontally)
                            .padding(horizontal = 16.dp)
                    )
                }

                Spacer(modifier = Modifier.height(12.dp))

                // Role Selector
                RoleSelector(
                    selectedRole = uiState.selectedRole,
                    onRoleSelected = viewModel::selectRole,
                    modifier = Modifier.padding(horizontal = 16.dp)
                )

                Spacer(modifier = Modifier.height(16.dp))

                // Content based on role
                when (uiState.selectedRole) {
                    UserRole.ATTENDEE -> AttendeeContent(
                        uiState = uiState,
                        onEventClick = onNavigateToEvent,
                        onNavigateToMap = onNavigateToMap,
                        onNavigateToServices = onNavigateToServices,
                        onNavigateToEvents = onNavigateToEvents,
                        onNavigateToParking = onNavigateToParking,
                        onNavigateToDining = onNavigateToDining,
                        onNavigateToNotifications = onNavigateToNotifications,
                        onNavigateToChat = onNavigateToChat,
                        onNavigateToWiFi = onNavigateToWiFi,
                        onNavigateToAccessibility = onNavigateToAccessibility,
                        onNavigateToSafety = onNavigateToSafety,
                        onNavigateToTransportation = onNavigateToTransportation,
                        onNavigateToFAQ = onNavigateToFAQ,
                        onNavigateToBusinessServices = onNavigateToBusinessServices
                    )
                    UserRole.PLANNER -> PlannerContent(
                        onNavigateToMap = onNavigateToMap,
                        onSwitchToAttendee = { viewModel.selectRole(UserRole.ATTENDEE) }
                    )
                    UserRole.EXHIBITOR -> ExhibitorContent(
                        onNavigateToMap = onNavigateToMap,
                        onSwitchToAttendee = { viewModel.selectRole(UserRole.ATTENDEE) }
                    )
                }
                Spacer(modifier = Modifier.height(32.dp))
            }
        }
    }
}

@Composable
private fun HomeTopBar(
    isDemoMode: Boolean,
    selectedRole: UserRole,
    onLogoClick: () -> Unit,
    onLanguageClick: () -> Unit,
    onPhoneClick: () -> Unit,
    onNotificationsClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(start = 12.dp, end = 12.dp, top = 4.dp, bottom = 4.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        // Back Button (when not Attendee) or Spacer/Padding
        if (selectedRole != UserRole.ATTENDEE) {
            IconButton(onClick = onLogoClick) {
                Icon(
                    imageVector = Icons.Default.ArrowBack,
                    contentDescription = stringResource(R.string.action_back),
                    tint = OCCCColors.Orange
                )
            }
        }

        // Logo - sized to leave room for buttons
        Image(
            painter = painterResource(id = R.drawable.occc_logo),
            contentDescription = stringResource(R.string.home_reset_role),
            modifier = Modifier
                .weight(1f)
                .height(100.dp)
                .clickable(onClick = onLogoClick),
            contentScale = ContentScale.Fit,
            alignment = Alignment.CenterStart
        )

        // Action buttons row - all buttons same size
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            TopBarActionButton(
                icon = Icons.Default.Language,
                contentDescription = stringResource(R.string.language_settings_title),
                onClick = onLanguageClick
            )

            TopBarActionButton(
                icon = Icons.Default.Phone,
                contentDescription = stringResource(R.string.about_phone),
                onClick = onPhoneClick
            )

            TopBarActionButton(
                icon = Icons.Default.Notifications,
                contentDescription = stringResource(R.string.more_notifications),
                onClick = onNotificationsClick
            )
        }
    }
}

@Composable
private fun TopBarActionButton(
    icon: ImageVector,
    contentDescription: String,
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        shape = CircleShape,
        color = Color.White,
        shadowElevation = 3.dp,
        modifier = Modifier.size(42.dp)
    ) {
        Box(contentAlignment = Alignment.Center) {
            Icon(
                imageVector = icon,
                contentDescription = contentDescription,
                tint = OCCCColors.Orange,
                modifier = Modifier.size(20.dp)
            )
        }
    }
}

@Composable
private fun SunnyGuideCard(
    onChatClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Card(
        modifier = modifier
            .fillMaxWidth()
            .height(220.dp),
        shape = RoundedCornerShape(32.dp),
        colors = CardDefaults.cardColors(containerColor = OCCCColors.Gray),
        elevation = CardDefaults.cardElevation(defaultElevation = 6.dp)
    ) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .clip(RoundedCornerShape(32.dp))
        ) {
            // Sunny mascot
            Image(
                painter = painterResource(id = R.drawable.sunny_leaf_icon),
                contentDescription = null,
                modifier = Modifier
                    .align(Alignment.CenterEnd)
                    .offset(x = 8.dp, y = (-30).dp)
                    .size(156.dp),
                contentScale = ContentScale.Fit
            )

            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(22.dp),
                verticalArrangement = Arrangement.SpaceBetween
            ) {
                Column {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.AutoAwesome,
                            contentDescription = null,
                            tint = OCCCColors.Gold,
                            modifier = Modifier.size(12.dp)
                        )
                        Text(
                            text = stringResource(R.string.sunny_card_kicker),
                            style = MaterialTheme.typography.labelLarge,
                            color = OCCCColors.Gold,
                            fontWeight = FontWeight.Bold,
                            letterSpacing = 0.6.sp
                        )
                    }
                    Spacer(modifier = Modifier.height(6.dp))
                    Text(
                        text = stringResource(R.string.sunny_card_title),
                        style = MaterialTheme.typography.headlineLarge.copy(
                            fontSize = 28.sp,
                            lineHeight = 32.sp
                        ),
                        fontWeight = FontWeight.ExtraBold,
                        color = Color.White
                    )
                }

                // Chat input field
                Surface(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(52.dp)
                        .clickable(onClick = onChatClick),
                    shape = RoundedCornerShape(32.dp),
                    color = Color.White,
                    shadowElevation = 6.dp,
                    border = BorderStroke(1.dp, OCCCColors.LightGray)
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(horizontal = 16.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Filled.Send,
                            contentDescription = null,
                            tint = OCCCColors.Orange,
                            modifier = Modifier.size(18.dp)
                        )
                        Spacer(modifier = Modifier.width(16.dp))
                        Text(
                            text = stringResource(R.string.sunny_card_placeholder),
                            style = MaterialTheme.typography.bodyMedium,
                            color = OCCCColors.Gray.copy(alpha = 0.55f),
                            modifier = Modifier.weight(1f)
                        )
                        Surface(
                            shape = CircleShape,
                            color = OCCCColors.Orange,
                            modifier = Modifier.size(34.dp)
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                Icon(
                                    imageVector = Icons.Filled.ArrowForward,
                                    contentDescription = stringResource(R.string.action_search),
                                    tint = Color.White,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun DemoDataBadge(modifier: Modifier = Modifier) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(16.dp),
        color = OCCCColors.Orange.copy(alpha = 0.1f)
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
            horizontalArrangement = Arrangement.spacedBy(6.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(
                imageVector = Icons.Default.AutoAwesome,
                contentDescription = null,
                tint = OCCCColors.Orange,
                modifier = Modifier.size(14.dp)
            )
            Text(
                text = stringResource(R.string.demo_mode_badge),
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Orange
            )
        }
    }
}

@Composable
private fun RoleSelector(
    selectedRole: UserRole,
    onRoleSelected: (UserRole) -> Unit,
    modifier: Modifier = Modifier
) {
    val attendeeLabel = stringResource(R.string.home_role_attendee)
    val plannerLabel = stringResource(R.string.home_role_planner)
    val exhibitorLabel = stringResource(R.string.home_role_exhibitor)

    val roles = listOf(
        Triple(UserRole.ATTENDEE, attendeeLabel, Icons.Outlined.Person),
        Triple(UserRole.PLANNER, plannerLabel, Icons.Outlined.EventNote),
        Triple(UserRole.EXHIBITOR, exhibitorLabel, Icons.Outlined.Storefront)
    )

    Surface(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(32.dp),
        color = Color.White,
        shadowElevation = 4.dp
    ) {
        Row(
            modifier = Modifier.padding(6.dp),
            horizontalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            roles.forEach { (role, label, icon) ->
                val isSelected = role == selectedRole
                Surface(
                    onClick = { onRoleSelected(role) },
                    modifier = Modifier.weight(1f),
                    shape = RoundedCornerShape(28.dp),
                    color = if (isSelected) OCCCColors.Orange else Color.Transparent
                ) {
                    Row(
                        modifier = Modifier.padding(vertical = 14.dp),
                        horizontalArrangement = Arrangement.Center,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = icon,
                            contentDescription = null,
                            modifier = Modifier.size(20.dp),
                            tint = if (isSelected) Color.White else OCCCColors.Gray
                        )
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(
                            text = label,
                            style = MaterialTheme.typography.labelLarge,
                            fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                            color = if (isSelected) Color.White else OCCCColors.Gray
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun AttendeeContent(
    uiState: HomeUiState,
    onEventClick: (String) -> Unit,
    onNavigateToMap: () -> Unit,
    onNavigateToServices: () -> Unit,
    onNavigateToEvents: () -> Unit,
    onNavigateToParking: () -> Unit,
    onNavigateToDining: () -> Unit,
    onNavigateToNotifications: () -> Unit,
    onNavigateToChat: () -> Unit,
    onNavigateToWiFi: () -> Unit,
    onNavigateToAccessibility: () -> Unit,
    onNavigateToSafety: () -> Unit,
    onNavigateToTransportation: () -> Unit,
    onNavigateToFAQ: () -> Unit,
    onNavigateToBusinessServices: () -> Unit
) {
    val context = LocalContext.current
    val openUrl: (String) -> Unit = { url ->
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
        context.startActivity(intent)
    }

    Column(
        verticalArrangement = Arrangement.spacedBy(24.dp)
    ) {
        // TODAY AT OCCC Section
        TodayAtOCCCSection(
            featuredEvent = uiState.featuredEvents.firstOrNull(),
            notificationCount = uiState.notificationCount,
            onFeaturedEventClick = { uiState.featuredEvents.firstOrNull()?.let { onEventClick(it.id) } },
            onNotificationsClick = onNavigateToNotifications
        )

        // Quick Access Row (Map, Events, Parking, Dining)
        QuickAccessRow(
            onMapClick = onNavigateToMap,
            onEventsClick = onNavigateToEvents,
            onParkingClick = onNavigateToParking,
            onDiningClick = onNavigateToDining
        )

        if (uiState.isWeatherEnabled) {
            WeatherWidget()
        }

        // QUICK ACCESS Section with 6 cards
        QuickAccessSection(
            onGettingHereClick = onNavigateToTransportation,
            onParkingClick = onNavigateToParking,
            onCampusMapClick = onNavigateToMap,
            onDiningClick = onNavigateToDining,
            onDistrictNavigatorClick = {
                openUrl("https://www.occc.net/navigator")
            },
            onEventCalendarClick = {
                openUrl("https://events.occc.net")
            }
        )

        // AMENITIES & SERVICES horizontal scroll
        AmenitiesServicesSection(
            onWiFiClick = onNavigateToWiFi,
            onFirstAidClick = onNavigateToSafety,
            onAccessibilityClick = onNavigateToAccessibility,
            onCashlessClick = onNavigateToBusinessServices,
            onATMsClick = onNavigateToBusinessServices,
            onSustainabilityClick = {
                openUrl("https://www.occc.net/About-Us/Sustainability")
            },
            onVisitOrlandoClick = {
                openUrl("https://www.visitorlando.com")
            },
            onEVClick = onNavigateToParking
        )

        // FEATURED EVENT Section
        if (uiState.featuredEvents.isNotEmpty() || uiState.isLoading) {
            FeaturedEventSection(
                featuredEvents = uiState.featuredEvents,
                isLoading = uiState.isLoading,
                onEventClick = onEventClick
            )
        }
    }
}

@Composable
private fun TodayAtOCCCSection(
    featuredEvent: Event?,
    notificationCount: Int,
    onFeaturedEventClick: () -> Unit,
    onNotificationsClick: () -> Unit
) {
    Column {
        SectionHeader(title = stringResource(R.string.home_today_at_occc))

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(IntrinsicSize.Min)
                .padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            // Featured Event Card
            GlassCard(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
                    .clickable(onClick = onFeaturedEventClick)
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(16.dp)
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Surface(
                            shape = CircleShape,
                            color = OCCCColors.Orange.copy(alpha = 0.1f),
                            modifier = Modifier.size(36.dp)
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                Icon(
                                    imageVector = Icons.Default.AutoAwesome,
                                    contentDescription = null,
                                    tint = OCCCColors.Orange,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                        }
                        Text(
                            text = stringResource(R.string.home_featured_events),
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.Bold
                        )
                    }
                    Spacer(modifier = Modifier.height(8.dp))
                    Text(
                        text = featuredEvent?.title ?: stringResource(R.string.events_no_events),
                        style = MaterialTheme.typography.bodyMedium,
                        color = OCCCColors.Gray.copy(alpha = 0.7f),
                        maxLines = 2,
                        overflow = TextOverflow.Ellipsis
                    )
                }
            }

            // Notifications Card
            GlassCard(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
                    .clickable(onClick = onNotificationsClick)
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(16.dp)
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Surface(
                            shape = CircleShape,
                            color = OCCCColors.Coral.copy(alpha = 0.1f),
                            modifier = Modifier.size(36.dp)
                        ) {
                            Box(contentAlignment = Alignment.Center) {
                                Icon(
                                    imageVector = Icons.Default.Campaign,
                                    contentDescription = null,
                                    tint = OCCCColors.Coral,
                                    modifier = Modifier.size(18.dp)
                                )
                            }
                        }
                        Text(
                            text = stringResource(R.string.more_notifications),
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.Bold
                        )
                    }
                    Spacer(modifier = Modifier.height(8.dp))
                    Text(
                        text = "$notificationCount",
                        style = MaterialTheme.typography.headlineMedium,
                        fontWeight = FontWeight.Bold,
                        color = OCCCColors.Gray
                    )
                }
            }
        }
    }
}

@Composable
private fun QuickAccessRow(
    onMapClick: () -> Unit,
    onEventsClick: () -> Unit,
    onParkingClick: () -> Unit,
    onDiningClick: () -> Unit
) {
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp),
        shape = RoundedCornerShape(24.dp),
        color = OCCCColors.OrangeTint,
        shadowElevation = 2.dp
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            horizontalArrangement = Arrangement.SpaceEvenly
        ) {
            QuickAccessIcon(
                icon = Icons.Default.Map,
                label = stringResource(R.string.home_map),
                color = OCCCColors.Orange,
                onClick = onMapClick
            )
            QuickAccessIcon(
                icon = Icons.Default.CalendarMonth,
                label = stringResource(R.string.home_events),
                color = OCCCColors.Gold,
                onClick = onEventsClick
            )
            QuickAccessIcon(
                icon = Icons.Default.LocalParking,
                label = stringResource(R.string.home_parking),
                color = OCCCColors.Coral,
                onClick = onParkingClick
            )
            QuickAccessIcon(
                icon = Icons.Default.Restaurant,
                label = stringResource(R.string.home_dining),
                color = OCCCColors.Orange,
                onClick = onDiningClick
            )
        }
    }
}

@Composable
private fun QuickAccessIcon(
    icon: ImageVector,
    label: String,
    color: Color,
    onClick: () -> Unit
) {
    Column(
        horizontalAlignment = Alignment.CenterHorizontally,
        modifier = Modifier.clickable(onClick = onClick)
    ) {
        Surface(
            shape = CircleShape,
            color = color.copy(alpha = 0.15f),
            modifier = Modifier.size(52.dp)
        ) {
            Box(contentAlignment = Alignment.Center) {
                Icon(
                    imageVector = icon,
                    contentDescription = label,
                    tint = color,
                    modifier = Modifier.size(26.dp)
                )
            }
        }
        Spacer(modifier = Modifier.height(6.dp))
        Text(
            text = label,
            style = MaterialTheme.typography.labelMedium,
            color = OCCCColors.Gray
        )
    }
}

@Composable
private fun WeatherWidget() {
    Surface(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 16.dp),
        shape = RoundedCornerShape(20.dp),
        color = OCCCColors.OrangeTint
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.LocationOn,
                        contentDescription = null,
                        tint = OCCCColors.Gray,
                        modifier = Modifier.size(14.dp)
                    )
                    Text(
                        text = "Orlando, FL",
                        style = MaterialTheme.typography.bodySmall,
                        color = OCCCColors.Gray
                    )
                }
                Text(
                    text = "72°",
                    style = MaterialTheme.typography.displaySmall,
                    fontWeight = FontWeight.Bold,
                    color = OCCCColors.Gray
                )
                Text(
                    text = "Clear Skies",
                    style = MaterialTheme.typography.bodyMedium,
                    color = OCCCColors.Gray.copy(alpha = 0.7f)
                )
            }

            // Sun icon
            Box(
                modifier = Modifier.size(64.dp),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = Icons.Default.WbSunny,
                    contentDescription = "Sunny",
                    tint = OCCCColors.Gold,
                    modifier = Modifier.size(48.dp)
                )
            }
        }
    }
}

@Composable
private fun QuickAccessSection(
    onGettingHereClick: () -> Unit,
    onParkingClick: () -> Unit,
    onCampusMapClick: () -> Unit,
    onDiningClick: () -> Unit,
    onDistrictNavigatorClick: () -> Unit,
    onEventCalendarClick: () -> Unit
) {
    Column {
        SectionHeader(title = stringResource(R.string.home_quick_access))

        Column(
            modifier = Modifier.padding(horizontal = 16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                QuickAccessCard(
                    title = stringResource(R.string.home_getting_here),
                    subtitle = stringResource(R.string.home_getting_here_desc),
                    icon = Icons.Default.DirectionsCar,
                    backgroundColor = OCCCColors.OrangeTint,
                    iconColor = OCCCColors.Orange,
                    onClick = onGettingHereClick,
                    modifier = Modifier.weight(1f)
                )
                QuickAccessCard(
                    title = stringResource(R.string.home_parking),
                    subtitle = stringResource(R.string.home_parking_lots),
                    icon = Icons.Default.LocalParking,
                    backgroundColor = OCCCColors.OrangeTint,
                    iconColor = OCCCColors.Coral,
                    onClick = onParkingClick,
                    modifier = Modifier.weight(1f)
                )
            }

            Row(
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                QuickAccessCard(
                    title = stringResource(R.string.home_campus_map),
                    subtitle = stringResource(R.string.home_campus_map_desc),
                    icon = Icons.Default.Map,
                    backgroundColor = OCCCColors.GoldTint,
                    iconColor = OCCCColors.Gold,
                    onClick = onCampusMapClick,
                    modifier = Modifier.weight(1f)
                )
                QuickAccessCard(
                    title = stringResource(R.string.home_dining),
                    subtitle = stringResource(R.string.home_dining_desc),
                    icon = Icons.Default.Restaurant,
                    backgroundColor = OCCCColors.OrangeTint,
                    iconColor = OCCCColors.Orange,
                    onClick = onDiningClick,
                    modifier = Modifier.weight(1f)
                )
            }

            Row(
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                QuickAccessCard(
                    title = stringResource(R.string.home_district_navigator),
                    subtitle = stringResource(R.string.home_district_navigator_desc),
                    icon = Icons.Default.Explore,
                    backgroundColor = OCCCColors.YellowTint,
                    iconColor = OCCCColors.DarkOrange,
                    onClick = onDistrictNavigatorClick,
                    modifier = Modifier.weight(1f)
                )
                QuickAccessCard(
                    title = stringResource(R.string.home_event_calendar),
                    subtitle = stringResource(R.string.home_event_calendar_desc),
                    icon = Icons.Default.CalendarMonth,
                    backgroundColor = OCCCColors.GoldTint,
                    iconColor = OCCCColors.Gold,
                    onClick = onEventCalendarClick,
                    modifier = Modifier.weight(1f)
                )
            }
        }
    }
}

@Composable
private fun QuickAccessCard(
    title: String,
    subtitle: String,
    icon: ImageVector,
    backgroundColor: Color,
    iconColor: Color,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        onClick = onClick,
        modifier = modifier.height(110.dp),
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

            Column {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.Bold,
                    color = OCCCColors.Gray
                )
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = OCCCColors.Gray.copy(alpha = 0.6f)
                )
            }
        }
    }
}

@Composable
private fun AmenitiesServicesSection(
    onWiFiClick: () -> Unit,
    onCashlessClick: () -> Unit,
    onATMsClick: () -> Unit,
    onSustainabilityClick: () -> Unit,
    onVisitOrlandoClick: () -> Unit,
    onFirstAidClick: () -> Unit,
    onAccessibilityClick: () -> Unit,
    onEVClick: () -> Unit
) {
    Column {
        SectionHeader(title = stringResource(R.string.home_amenities_services))

        LazyRow(
            contentPadding = PaddingValues(horizontal = 16.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            item {
                AmenityChip(
                    icon = Icons.Default.Wifi,
                    text = stringResource(R.string.amenity_free_wifi),
                    color = OCCCColors.DarkOrange,
                    onClick = onWiFiClick
                )
            }
            item {
                AmenityChip(
                    icon = Icons.Default.CreditCard,
                    text = stringResource(R.string.amenity_cashless),
                    color = OCCCColors.Gold,
                    onClick = onCashlessClick
                )
            }
            item {
                AmenityChip(
                    icon = Icons.Default.LocalAtm,
                    text = stringResource(R.string.services_atm),
                    color = OCCCColors.Orange,
                    onClick = onATMsClick
                )
            }
            item {
                AmenityChip(
                    icon = Icons.Default.MedicalServices,
                    text = stringResource(R.string.amenity_first_aid),
                    color = OCCCColors.RedOrange,
                    onClick = onFirstAidClick
                )
            }
            item {
                AmenityChip(
                    icon = Icons.Default.Accessible,
                    text = stringResource(R.string.amenity_accessible),
                    color = OCCCColors.Gold,
                    onClick = onAccessibilityClick
                )
            }
            item {
                AmenityChip(
                    icon = Icons.Default.Eco,
                    text = stringResource(R.string.more_sustainability),
                    color = OCCCColors.Gold,
                    onClick = onSustainabilityClick
                )
            }
            item {
                AmenityChip(
                    icon = Icons.Default.Public,
                    text = stringResource(R.string.home_visit_orlando),
                    color = OCCCColors.DarkOrange,
                    onClick = onVisitOrlandoClick
                )
            }
            item {
                AmenityChip(
                    icon = Icons.Default.EvStation,
                    text = stringResource(R.string.amenity_ev_charging),
                    color = OCCCColors.Yellow,
                    onClick = onEVClick
                )
            }
        }
    }
}

@Composable
private fun AmenityChip(
    icon: ImageVector,
    text: String,
    color: Color,
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        shape = RoundedCornerShape(20.dp),
        color = Color.White,
        border = BorderStroke(1.dp, Color.LightGray.copy(alpha = 0.3f)),
        shadowElevation = 1.dp
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = color,
                modifier = Modifier.size(18.dp)
            )
            Text(
                text = text,
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray
            )
        }
    }
}

@Composable
private fun FeaturedEventSection(
    featuredEvents: List<Event>,
    isLoading: Boolean,
    onEventClick: (String) -> Unit
) {
    Column {
        SectionHeader(title = stringResource(R.string.home_featured_events))

        if (isLoading) {
            LazyRow(
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                contentPadding = PaddingValues(horizontal = 16.dp)
            ) {
                items(2) {
                    SkeletonView(
                        modifier = Modifier
                            .width(320.dp)
                            .height(100.dp),
                        shape = RoundedCornerShape(20.dp)
                    )
                }
            }
        } else {
            LazyRow(
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                contentPadding = PaddingValues(horizontal = 16.dp)
            ) {
                items(featuredEvents) { event ->
                    FeaturedEventCard(
                        event = event,
                        onClick = { onEventClick(event.id) }
                    )
                }
            }
        }
    }
}

@Composable
private fun FeaturedEventCard(
    event: Event,
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        modifier = Modifier.width(320.dp),
        shape = RoundedCornerShape(20.dp),
        color = OCCCColors.OrangeTint,
        shadowElevation = 4.dp
    ) {
        Row(
            modifier = Modifier.padding(12.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            // Date badge
            Surface(
                shape = RoundedCornerShape(12.dp),
                color = OCCCColors.Orange.copy(alpha = 0.15f)
            ) {
                Column(
                    modifier = Modifier.padding(12.dp),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Text(
                        text = event.startDate.dayOfMonth.toString(),
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.Bold,
                        color = OCCCColors.Orange
                    )
                    Text(
                        text = event.startDate.month.name.take(3).uppercase(),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Black,
                        color = OCCCColors.Orange
                    )
                }
            }

            // Event info
            Column(
                modifier = Modifier.weight(1f)
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(8.dp)
                            .background(OCCCColors.Orange, CircleShape)
                    )
                    Text(
                        text = stringResource(R.string.home_happening_soon),
                        style = MaterialTheme.typography.labelSmall,
                        color = OCCCColors.Orange,
                        fontWeight = FontWeight.Bold,
                        letterSpacing = 0.5.sp
                    )
                }
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = event.title,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
                Text(
                    text = event.location.displayName,
                    style = MaterialTheme.typography.bodySmall,
                    color = OCCCColors.Gray.copy(alpha = 0.7f)
                )
            }

            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = null,
                tint = OCCCColors.Gray.copy(alpha = 0.5f)
            )
        }
    }
}

@Composable
private fun AlertBanner(
    alert: com.orangecountyfl.occc.domain.model.OCCCAlert,
    onDismiss: () -> Unit,
    modifier: Modifier = Modifier
) {
    val backgroundColor = when (alert.type) {
        com.orangecountyfl.occc.domain.model.AlertType.EMERGENCY -> MaterialTheme.colorScheme.errorContainer
        com.orangecountyfl.occc.domain.model.AlertType.WARNING -> OCCCColors.Gold.copy(alpha = 0.2f)
        else -> OCCCColors.Orange.copy(alpha = 0.1f)
    }

    val contentColor = when (alert.type) {
        com.orangecountyfl.occc.domain.model.AlertType.EMERGENCY -> MaterialTheme.colorScheme.onErrorContainer
        else -> OCCCColors.Gray
    }

    Surface(
        modifier = modifier.fillMaxWidth(),
        color = backgroundColor,
        shape = RoundedCornerShape(12.dp)
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            verticalAlignment = Alignment.Top,
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Icon(
                imageVector = when (alert.type) {
                    com.orangecountyfl.occc.domain.model.AlertType.EMERGENCY -> Icons.Default.Warning
                    com.orangecountyfl.occc.domain.model.AlertType.WARNING -> Icons.Default.Info
                    else -> Icons.Default.Notifications
                },
                contentDescription = null,
                tint = contentColor
            )
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = alert.title,
                    style = MaterialTheme.typography.titleSmall,
                    color = contentColor
                )
                Text(
                    text = alert.message,
                    style = MaterialTheme.typography.bodySmall,
                    color = contentColor.copy(alpha = 0.8f)
                )
            }
            IconButton(
                onClick = onDismiss,
                modifier = Modifier.size(24.dp)
            ) {
                Icon(
                    imageVector = Icons.Default.Close,
                    contentDescription = stringResource(R.string.alert_dismiss),
                    modifier = Modifier.size(16.dp),
                    tint = contentColor
                )
            }
        }
    }
}

@Composable
private fun PlannerContent(
    onNavigateToMap: () -> Unit,
    onSwitchToAttendee: () -> Unit
) {
    val context = LocalContext.current
    val openUrl: (String) -> Unit = { url ->
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
        context.startActivity(intent)
    }

    Column(
        modifier = Modifier.padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        SectionHeader(title = stringResource(R.string.planner_tools))

        val plannerTools = listOf(
            HomeActionItem(
                title = stringResource(R.string.planner_event_planning_guide),
                subtitle = stringResource(R.string.planner_event_planning_guide_desc),
                icon = Icons.Default.Description,
                onClick = { openUrl("https://www.occc.net/Planner/Plan-Your-Event") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_interactive_floor_plans),
                subtitle = stringResource(R.string.planner_interactive_floor_plans_desc),
                icon = Icons.Default.Map,
                onClick = onNavigateToMap
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_request_for_proposal),
                subtitle = stringResource(R.string.planner_request_for_proposal_desc),
                icon = Icons.Default.EditNote,
                onClick = { openUrl("https://www.occc.net/Planner/Book-an-Event") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_chapin_theater),
                subtitle = stringResource(R.string.planner_chapin_theater_desc),
                icon = Icons.Default.TheaterComedy,
                onClick = { openUrl("https://www.occc.net/Planner/Chapin-Theater") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_rigging_guidelines),
                subtitle = stringResource(R.string.planner_rigging_guidelines_desc),
                icon = Icons.Default.Construction,
                onClick = { openUrl("https://www.occc.net/Planner/Rigging-Guidelines") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_marketing_toolbox),
                subtitle = stringResource(R.string.planner_marketing_toolbox_desc),
                icon = Icons.Default.Campaign,
                onClick = { openUrl("https://www.occc.net/About-Us/Marketing-Toolbox") }
            )
        )

        plannerTools.forEach { item ->
            HomeActionRow(item = item)
        }

        SectionHeader(title = stringResource(R.string.planner_service_partners))

        val plannerPartners = listOf(
            HomeActionItem(
                title = stringResource(R.string.planner_partner_food_beverage),
                subtitle = stringResource(R.string.planner_partner_food_beverage_desc),
                icon = Icons.Default.Restaurant,
                onClick = { openUrl("https://www.occc.net/Planner/Service-Partners/Food-Beverage") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_partner_audio_visual),
                subtitle = stringResource(R.string.planner_partner_audio_visual_desc),
                icon = Icons.Default.Videocam,
                onClick = { openUrl("https://www.occc.net/Planner/Service-Partners/Audio-Visual") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_partner_shipping_print),
                subtitle = stringResource(R.string.planner_partner_shipping_print_desc),
                icon = Icons.Default.LocalShipping,
                onClick = { openUrl("https://www.occc.net/Planner/Service-Partners/Shipping-Print") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_partner_wifi),
                subtitle = stringResource(R.string.planner_partner_wifi_desc),
                icon = Icons.Default.Wifi,
                onClick = { openUrl("https://www.occc.net/Planner/Service-Partners/Wi-Fi-Internet") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_partner_digital_signage),
                subtitle = stringResource(R.string.planner_partner_digital_signage_desc),
                icon = Icons.Default.Tv,
                onClick = { openUrl("https://www.occc.net/Planner/Service-Partners/Digital-Signage") }
            ),
            HomeActionItem(
                title = stringResource(R.string.planner_partner_sustainability),
                subtitle = stringResource(R.string.planner_partner_sustainability_desc),
                icon = Icons.Default.Eco,
                onClick = { openUrl("https://www.occc.net/Planner/Plan-Your-Event/Sustainability") }
            )
        )

        plannerPartners.forEach { item ->
            HomeActionRow(item = item)
        }

        GlassCard(modifier = Modifier.fillMaxWidth()) {
            Column(
                modifier = Modifier.padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(
                    text = stringResource(R.string.planner_contact_sales),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = stringResource(R.string.planner_contact_sales_desc),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )

                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    Button(
                        onClick = {
                            val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:8003459845"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier.weight(1f)
                    ) {
                        Icon(Icons.Default.Phone, contentDescription = null)
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(text = stringResource(R.string.action_call))
                    }
                    OutlinedButton(
                        onClick = {
                            val intent = Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:sales@occc.net"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier.weight(1f)
                    ) {
                        Icon(Icons.Default.Email, contentDescription = null)
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(text = stringResource(R.string.action_email))
                    }
                }
            }
        }

        SwitchToAttendeeButton(onClick = onSwitchToAttendee)
    }
}

@Composable
private fun ExhibitorContent(
    onNavigateToMap: () -> Unit,
    onSwitchToAttendee: () -> Unit
) {
    val context = LocalContext.current
    val openUrl: (String) -> Unit = { url ->
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
        context.startActivity(intent)
    }

    Column(
        modifier = Modifier.padding(16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        SectionHeader(title = stringResource(R.string.exhibitor_exclusive_services))

        val exclusiveServices = listOf(
            HomeActionItem(
                title = stringResource(R.string.exhibitor_service_electricity),
                icon = Icons.Default.Bolt,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_service_rigging),
                icon = Icons.Default.Build,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_service_water),
                icon = Icons.Default.WaterDrop,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_service_gas),
                icon = Icons.Default.LocalFireDepartment,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_service_compressed_air),
                icon = Icons.Default.Air,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_service_cable_tv),
                icon = Icons.Default.Tv,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging") }
            )
        )

        exclusiveServices.forEach { item ->
            HomeActionRow(item = item)
        }

        SectionHeader(title = stringResource(R.string.exhibitor_order_services))

        val orderServices = listOf(
            HomeActionItem(
                title = stringResource(R.string.exhibitor_online_ordering_portal),
                subtitle = stringResource(R.string.exhibitor_online_ordering_portal_desc),
                icon = Icons.Default.ShoppingCart,
                onClick = {
                    openUrl("https://occc.ungerboeck.net/prod/app85.cshtml?AppCode=COE&CC=3&OrgCode=10")
                }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_utility_orders),
                subtitle = stringResource(R.string.exhibitor_utility_orders_desc),
                icon = Icons.Default.Power,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_aerial_rigging),
                subtitle = stringResource(R.string.exhibitor_aerial_rigging_desc),
                icon = Icons.Default.Build,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_shipping_print),
                subtitle = stringResource(R.string.exhibitor_shipping_print_desc),
                icon = Icons.Default.LocalShipping,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Service-Partners/Shipping-Print") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_wifi),
                subtitle = stringResource(R.string.exhibitor_wifi_desc),
                icon = Icons.Default.Wifi,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Service-Partners/Wi-Fi-Internet") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_guidelines),
                subtitle = stringResource(R.string.exhibitor_guidelines_desc),
                icon = Icons.Default.Assignment,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Guidelines-Information") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_food_beverage),
                subtitle = stringResource(R.string.exhibitor_food_beverage_desc),
                icon = Icons.Default.Restaurant,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Service-Partners/Food-Beverage") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_digital_signage),
                subtitle = stringResource(R.string.exhibitor_digital_signage_desc),
                icon = Icons.Default.Tv,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Service-Partners/Digital-Signage") }
            ),
            HomeActionItem(
                title = stringResource(R.string.exhibitor_av_services),
                subtitle = stringResource(R.string.exhibitor_av_services_desc),
                icon = Icons.Default.Videocam,
                onClick = { openUrl("https://www.occc.net/Exhibitor/Service-Partners/Audio-Visual") }
            )
        )

        orderServices.forEach { item ->
            HomeActionRow(item = item)
        }

        GlassCard(modifier = Modifier.fillMaxWidth()) {
            Column(
                modifier = Modifier.padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(
                    text = stringResource(R.string.exhibitor_contact_title),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = stringResource(R.string.exhibitor_contact_desc),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )

                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    Button(
                        onClick = {
                            val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:4076859824"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier.weight(1f)
                    ) {
                        Icon(Icons.Default.Phone, contentDescription = null)
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(text = stringResource(R.string.action_call))
                    }
                    OutlinedButton(
                        onClick = {
                            val intent = Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:Exhibit.Services@occc.net"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier.weight(1f)
                    ) {
                        Icon(Icons.Default.Email, contentDescription = null)
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(text = stringResource(R.string.action_email))
                    }
                }

                OutlinedButton(
                    onClick = {
                        openUrl("https://hostedusa6.whoson.com/newchat/chat.aspx?domain=occc.ungerboeck.com")
                    },
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Icon(Icons.Default.Chat, contentDescription = null)
                    Spacer(modifier = Modifier.width(8.dp))
                    Text(text = stringResource(R.string.exhibitor_chat))
                }
            }
        }

        SwitchToAttendeeButton(onClick = onSwitchToAttendee)
    }
}

private data class HomeActionItem(
    val title: String,
    val subtitle: String? = null,
    val icon: ImageVector,
    val onClick: () -> Unit
)

@Composable
private fun HomeActionRow(item: HomeActionItem) {
    GlassCard(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = item.onClick)
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(
                imageVector = item.icon,
                contentDescription = null,
                tint = OCCCColors.Orange,
                modifier = Modifier.size(24.dp)
            )
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = item.title,
                    style = MaterialTheme.typography.titleMedium
                )
                if (!item.subtitle.isNullOrBlank()) {
                    Text(
                        text = item.subtitle,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f)
            )
        }
    }
}

@Composable
private fun SwitchToAttendeeButton(onClick: () -> Unit) {
    Button(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        colors = ButtonDefaults.buttonColors(
            containerColor = Color.White,
            contentColor = OCCCColors.Orange
        ),
        border = BorderStroke(1.dp, OCCCColors.Orange.copy(alpha = 0.5f)),
        shape = RoundedCornerShape(16.dp)
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            modifier = Modifier.padding(vertical = 4.dp)
        ) {
            Icon(Icons.Default.Logout, contentDescription = null, modifier = Modifier.size(18.dp))
            Text(
                text = stringResource(R.string.home_switch_to_attendee),
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.Bold
            )
        }
    }
}
