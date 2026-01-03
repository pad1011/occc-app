package com.orangecountyfl.occc.ui.screens.services

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.*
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.navigation.compose.hiltViewModel
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.domain.model.EmergencyResource
import com.orangecountyfl.occc.ui.components.GlassCard
import com.orangecountyfl.occc.ui.theme.OCCCColors

private enum class ParkingStatus {
    AVAILABLE,
    LIMITED,
    FULL
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ServicesScreen(
    onNavigateToParking: () -> Unit,
    onNavigateToDining: () -> Unit,
    onNavigateToTransportation: () -> Unit,
    onNavigateToAccessibility: () -> Unit,
    onNavigateToSafety: () -> Unit,
    onNavigateToWiFi: () -> Unit,
    onNavigateToWeather: () -> Unit,
    onNavigateToBusinessServices: () -> Unit
) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.services_title)) }
            )
        }
    ) { paddingValues ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(paddingValues)
                .verticalScroll(rememberScrollState())
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Prominent Parking Card (matches iOS design)
            ParkingHeroCard(onClick = onNavigateToParking)

            // Service Grid - 2x2 layout
            Row(
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                ServiceGridCard(
                    title = stringResource(R.string.services_food_dining),
                    subtitle = stringResource(R.string.services_dining_subtitle),
                    icon = Icons.Filled.Restaurant,
                    backgroundColor = OCCCColors.OrangeTint,
                    iconColor = OCCCColors.Orange,
                    onClick = onNavigateToDining,
                    modifier = Modifier.weight(1f)
                )
                ServiceGridCard(
                    title = stringResource(R.string.services_transportation),
                    subtitle = stringResource(R.string.services_transportation_subtitle),
                    icon = Icons.Filled.DirectionsBus,
                    backgroundColor = OCCCColors.GoldTint,
                    iconColor = OCCCColors.Gold,
                    onClick = onNavigateToTransportation,
                    modifier = Modifier.weight(1f)
                )
            }

            Row(
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                ServiceGridCard(
                    title = stringResource(R.string.services_business_services),
                    subtitle = stringResource(R.string.services_business_services_subtitle),
                    icon = Icons.Filled.Work,
                    backgroundColor = OCCCColors.LightGray,
                    iconColor = OCCCColors.Gray,
                    onClick = onNavigateToBusinessServices,
                    modifier = Modifier.weight(1f)
                )
                ServiceGridCard(
                    title = stringResource(R.string.services_accessibility),
                    subtitle = stringResource(R.string.services_accessibility_subtitle),
                    icon = Icons.Filled.Accessible,
                    backgroundColor = OCCCColors.YellowTint,
                    iconColor = OCCCColors.DarkOrange,
                    onClick = onNavigateToAccessibility,
                    modifier = Modifier.weight(1f)
                )
            }

            // Safety Card - Full Width
            SafetyCard(onClick = onNavigateToSafety)

            Spacer(modifier = Modifier.height(80.dp)) // Bottom nav space
        }
    }
}

@Composable
private fun ParkingHeroCard(
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        modifier = Modifier
            .fillMaxWidth()
            .height(140.dp),
        shape = RoundedCornerShape(24.dp),
        color = OCCCColors.Orange
    ) {
        Box {
            // Background gradient
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(
                        Brush.horizontalGradient(
                            colors = listOf(
                                OCCCColors.Orange,
                                OCCCColors.DarkOrange
                            )
                        )
                    )
            )

            // Car icon decoration (right side, semi-transparent)
            Icon(
                imageVector = Icons.Default.DirectionsCar,
                contentDescription = null,
                tint = Color.White.copy(alpha = 0.2f),
                modifier = Modifier
                    .size(180.dp)
                    .align(Alignment.CenterEnd)
                    .offset(x = 40.dp)
            )

            // Content
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(20.dp),
                verticalArrangement = Arrangement.SpaceBetween
            ) {
                Column {
                    Text(
                        text = stringResource(R.string.services_parking),
                        style = MaterialTheme.typography.headlineMedium,
                        fontWeight = FontWeight.Bold,
                        color = Color.White
                    )
                    Text(
                        text = stringResource(R.string.services_parking_rate),
                        style = MaterialTheme.typography.bodyLarge,
                        color = Color.White.copy(alpha = 0.9f)
                    )
                }

                // EV Charging badge
                Surface(
                    shape = RoundedCornerShape(12.dp),
                    color = Color.White.copy(alpha = 0.2f)
                ) {
                    Row(
                        modifier = Modifier.padding(horizontal = 12.dp, vertical = 8.dp),
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Default.EvStation,
                            contentDescription = null,
                            tint = Color.White,
                            modifier = Modifier.size(18.dp)
                        )
                        Text(
                            text = stringResource(R.string.services_ev_charging),
                            style = MaterialTheme.typography.labelMedium,
                            fontWeight = FontWeight.Bold,
                            color = Color.White
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun ServiceGridCard(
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
        modifier = modifier.height(130.dp),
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
                modifier = Modifier.size(44.dp)
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = iconColor,
                        modifier = Modifier.size(24.dp)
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
private fun SafetyCard(
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(20.dp),
        color = OCCCColors.RedTint,
        shadowElevation = 2.dp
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
                color = OCCCColors.RedOrange.copy(alpha = 0.15f),
                modifier = Modifier.size(52.dp)
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = Icons.Default.MedicalServices,
                        contentDescription = null,
                        tint = OCCCColors.RedOrange,
                        modifier = Modifier.size(28.dp)
                    )
                }
            }

            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = stringResource(R.string.services_safety),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = OCCCColors.Gray
                )
                Text(
                    text = stringResource(R.string.services_safety_subtitle),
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

// Individual service screens
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ParkingScreen(onNavigateBack: () -> Unit) {
    val context = LocalContext.current
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.services_parking)) },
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
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Parking info cards
            ParkingLotCard(
                name = stringResource(R.string.services_parking_lot_north),
                status = stringResource(R.string.services_parking_status_available),
                distance = stringResource(R.string.services_parking_distance_nearby),
                statusType = ParkingStatus.AVAILABLE
            )
            ParkingLotCard(
                name = stringResource(R.string.services_parking_lot_south),
                status = stringResource(R.string.services_parking_status_limited),
                distance = stringResource(R.string.services_parking_distance_short),
                statusType = ParkingStatus.LIMITED
            )
            ParkingLotCard(
                name = stringResource(R.string.services_parking_lot_west),
                status = stringResource(R.string.services_parking_status_full),
                distance = stringResource(R.string.services_parking_distance_far),
                statusType = ParkingStatus.FULL
            )

            Spacer(modifier = Modifier.height(16.dp))

            Text(
                text = stringResource(R.string.services_parking_information),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            Text(
                text = stringResource(R.string.services_parking_information_details),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )

            OCCCServiceButton(
                title = stringResource(R.string.services_parking_view_details),
                icon = Icons.Default.OpenInNew,
                onClick = { openUrl(context, "https://www.occc.net/parking") }
            )

            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                OCCCServiceButton(
                    title = stringResource(R.string.action_call),
                    icon = Icons.Default.Phone,
                    onClick = { dialNumber(context, "4076855825") },
                    modifier = Modifier.weight(1f)
                )
                OCCCServiceButton(
                    title = stringResource(R.string.action_email),
                    icon = Icons.Default.Email,
                    onClick = { sendEmail(context, "Parking@occc.net") },
                    modifier = Modifier.weight(1f)
                )
            }
        }
    }
}

@Composable
private fun ParkingLotCard(
    name: String,
    status: String,
    distance: String,
    statusType: ParkingStatus
) {
    GlassCard(modifier = Modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text(
                    text = name,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = distance,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            Surface(
                shape = RoundedCornerShape(8.dp),
                color = when (statusType) {
                    ParkingStatus.AVAILABLE -> OCCCColors.Gold.copy(alpha = 0.2f)
                    ParkingStatus.LIMITED -> OCCCColors.Orange.copy(alpha = 0.2f)
                    ParkingStatus.FULL -> OCCCColors.RedOrange.copy(alpha = 0.2f)
                }
            ) {
                Text(
                    text = status,
                    modifier = Modifier.padding(horizontal = 12.dp, vertical = 6.dp),
                    style = MaterialTheme.typography.labelMedium,
                    color = when (statusType) {
                        ParkingStatus.AVAILABLE -> OCCCColors.DarkOrange
                        ParkingStatus.LIMITED -> OCCCColors.OrangeAccessible
                        ParkingStatus.FULL -> OCCCColors.RedOrange
                    }
                )
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DiningScreen(onNavigateBack: () -> Unit) {
    val context = LocalContext.current
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.services_dining)) },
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
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            DiningOption(
                name = stringResource(R.string.services_dining_main_food_court),
                location = stringResource(R.string.services_dining_main_food_court_location),
                hours = stringResource(R.string.services_dining_main_food_court_hours),
                type = stringResource(R.string.services_dining_main_food_court_type)
            )
            DiningOption(
                name = stringResource(R.string.services_dining_starbucks),
                location = stringResource(R.string.services_dining_starbucks_location),
                hours = stringResource(R.string.services_dining_starbucks_hours),
                type = stringResource(R.string.services_dining_starbucks_type)
            )
            DiningOption(
                name = stringResource(R.string.services_dining_grill),
                location = stringResource(R.string.services_dining_grill_location),
                hours = stringResource(R.string.services_dining_grill_hours),
                type = stringResource(R.string.services_dining_grill_type)
            )

            OCCCServiceButton(
                title = stringResource(R.string.services_dining_view_menus),
                icon = Icons.Default.MenuBook,
                onClick = {
                    openUrl(
                        context,
                        "https://view.publitas.com/orange-county-convention-center/centerplate-retail-concepts/"
                    )
                }
            )

            OCCCServiceButton(
                title = stringResource(R.string.services_dining_view_portfolio),
                icon = Icons.Default.RestaurantMenu,
                onClick = {
                    openUrl(
                        context,
                        "https://view.publitas.com/orange-county-convention-center/centerplate-retail-concepts/"
                    )
                }
            )

            OCCCServiceButton(
                title = stringResource(R.string.services_dining_event_catering),
                icon = Icons.Default.Group,
                onClick = { openUrl(context, "https://www.occc.net/Planner/Service-Partners/Food-Beverage") }
            )

            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                OCCCServiceButton(
                    title = stringResource(R.string.services_dining_call_occc),
                    icon = Icons.Default.Phone,
                    onClick = { dialNumber(context, "4076859800") },
                    modifier = Modifier.weight(1f)
                )
                OCCCServiceButton(
                    title = stringResource(R.string.services_dining_view_online),
                    icon = Icons.Default.Language,
                    onClick = { openUrl(context, "https://www.occc.net/Attendee/Amenities") },
                    modifier = Modifier.weight(1f)
                )
            }
        }
    }
}

@Composable
private fun DiningOption(
    name: String,
    location: String,
    hours: String,
    type: String
) {
    GlassCard(modifier = Modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Surface(
                shape = RoundedCornerShape(12.dp),
                color = OCCCColors.Coral.copy(alpha = 0.1f),
                modifier = Modifier.size(56.dp)
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = Icons.Default.Restaurant,
                        contentDescription = null,
                        tint = OCCCColors.Coral,
                        modifier = Modifier.size(28.dp)
                    )
                }
            }
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = name,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = location,
                    style = MaterialTheme.typography.bodySmall,
                    color = OCCCColors.OrangeAccessible
                )
                Text(
                    text = hours,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Text(
                    text = type,
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun TransportationScreen(onNavigateBack: () -> Unit) {
    val context = LocalContext.current
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.services_transportation)) },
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
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Text(
                text = stringResource(R.string.home_getting_here),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            val transportOptions = listOf(
                Triple(
                    stringResource(R.string.transport_rideshare),
                    Icons.Default.LocalTaxi,
                    stringResource(R.string.transport_rideshare_desc)
                ),
                Triple(
                    stringResource(R.string.transport_shuttle),
                    Icons.Default.DirectionsBus,
                    stringResource(R.string.transport_shuttle_desc)
                ),
                Triple(
                    stringResource(R.string.transport_trolley),
                    Icons.Default.Tram,
                    stringResource(R.string.transport_trolley_desc)
                ),
                Triple(
                    stringResource(R.string.transport_rental_car),
                    Icons.Default.DirectionsCar,
                    stringResource(R.string.transport_rental_car_desc)
                )
            )

            transportOptions.forEach { (title, icon, description) ->
                GlassCard(modifier = Modifier.fillMaxWidth()) {
                    Row(
                        modifier = Modifier.padding(16.dp),
                        horizontalArrangement = Arrangement.spacedBy(16.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = icon,
                            contentDescription = null,
                            tint = OCCCColors.Orange,
                            modifier = Modifier.size(32.dp)
                        )
                        Column {
                            Text(
                                text = title,
                                style = MaterialTheme.typography.titleSmall,
                                fontWeight = FontWeight.Bold
                            )
                            Text(
                                text = description,
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            }

            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                OCCCServiceButton(
                    title = stringResource(R.string.transport_uber),
                    icon = Icons.Default.LocalTaxi,
                    onClick = { openUrl(context, "https://play.google.com/store/apps/details?id=com.ubercab") },
                    modifier = Modifier.weight(1f)
                )
                OCCCServiceButton(
                    title = stringResource(R.string.transport_lyft),
                    icon = Icons.Default.DirectionsCar,
                    onClick = { openUrl(context, "https://play.google.com/store/apps/details?id=me.lyft.android") },
                    modifier = Modifier.weight(1f)
                )
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AccessibilityScreen(onNavigateBack: () -> Unit) {
    val context = LocalContext.current
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.services_accessibility)) },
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
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Text(
                text = stringResource(R.string.accessibility_title),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            Text(
                text = stringResource(R.string.accessibility_intro),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )

            val services = listOf(
                stringResource(R.string.accessibility_service_wheelchair),
                stringResource(R.string.accessibility_service_restrooms),
                stringResource(R.string.accessibility_service_elevators),
                stringResource(R.string.accessibility_service_hearing_loop),
                stringResource(R.string.accessibility_service_asl),
                stringResource(R.string.accessibility_service_animals)
            )

            services.forEach { service ->
                Row(
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                    verticalAlignment = Alignment.Top
                ) {
                    Icon(
                        imageVector = Icons.Default.Check,
                        contentDescription = null,
                        tint = OCCCColors.Success,
                        modifier = Modifier.size(20.dp)
                    )
                    Text(
                        text = service,
                        style = MaterialTheme.typography.bodyMedium
                    )
                }
            }

            Spacer(modifier = Modifier.height(16.dp))

            // Wheelchair & Scooter Rental Section
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(12.dp),
                modifier = Modifier.padding(top = 8.dp)
            ) {
                Surface(
                    shape = CircleShape,
                    color = OCCCColors.Orange.copy(alpha = 0.1f),
                    modifier = Modifier.size(36.dp)
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Icon(
                            imageVector = Icons.Default.Accessible,
                            contentDescription = null,
                            tint = OCCCColors.Orange,
                            modifier = Modifier.size(20.dp)
                        )
                    }
                }
                Text(
                    text = stringResource(R.string.accessibility_rental_title),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
            }

            Surface(
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(16.dp),
                color = OCCCColors.LightGray
            ) {
                Column(
                    modifier = Modifier.padding(20.dp),
                    verticalArrangement = Arrangement.spacedBy(20.dp)
                ) {
                    Text(
                        text = stringResource(R.string.accessibility_rental_description),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        lineHeight = 22.sp
                    )

                    Button(
                        onClick = {
                            val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:18884417575"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(56.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = OCCCColors.Orange
                        ),
                        shape = RoundedCornerShape(14.dp)
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.Phone,
                                contentDescription = null,
                                modifier = Modifier.size(22.dp)
                            )
                            Text(
                                text = stringResource(R.string.accessibility_rental_phone),
                                style = MaterialTheme.typography.titleLarge,
                                fontWeight = FontWeight.Bold
                            )
                        }
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SafetyScreen(onNavigateBack: () -> Unit) {
    val context = LocalContext.current
    val viewModel: SafetyViewModel = hiltViewModel()
    val uiState by viewModel.uiState.collectAsState()
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.services_safety_title)) },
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
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            if (uiState.resources.isNotEmpty()) {
                uiState.resources.forEach { resource ->
                    EmergencyResourceCard(
                        resource = resource,
                        onDial = { phone -> dialNumber(context, phone) },
                        onOpen = { url ->
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                            context.startActivity(intent)
                        }
                    )
                }
            } else {
                // Emergency card
                Surface(
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(16.dp),
                    color = MaterialTheme.colorScheme.errorContainer
                ) {
                    Row(
                        modifier = Modifier.padding(16.dp),
                        horizontalArrangement = Arrangement.spacedBy(16.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Default.Emergency,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.error,
                            modifier = Modifier.size(32.dp)
                        )
                        Column {
                            Text(
                                text = stringResource(R.string.services_emergency_call),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.onErrorContainer
                            )
                            Text(
                                text = stringResource(R.string.services_security_phone),
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onErrorContainer
                            )
                        }
                    }
                }
            }

            Text(
                text = stringResource(R.string.services_first_aid_locations),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            val firstAidLocations = listOf(
                stringResource(R.string.services_first_aid_north),
                stringResource(R.string.services_first_aid_south),
                stringResource(R.string.services_first_aid_west)
            )

            firstAidLocations.forEach { location ->
                GlassCard(modifier = Modifier.fillMaxWidth()) {
                    Row(
                        modifier = Modifier.padding(16.dp),
                        horizontalArrangement = Arrangement.spacedBy(12.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Default.MedicalServices,
                            contentDescription = null,
                            tint = OCCCColors.RedOrange
                        )
                        Text(
                            text = location,
                            style = MaterialTheme.typography.bodyMedium
                        )
                    }
                }
            }

            OCCCServiceButton(
                title = stringResource(R.string.services_security_call),
                icon = Icons.Default.Phone,
                onClick = { dialNumber(context, "4076851119") }
            )
        }
    }
}

@Composable
private fun EmergencyResourceCard(
    resource: EmergencyResource,
    onDial: (String) -> Unit,
    onOpen: (String) -> Unit
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(16.dp),
        color = MaterialTheme.colorScheme.surfaceVariant
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(
                imageVector = Icons.Default.Emergency,
                contentDescription = null,
                tint = OCCCColors.RedOrange,
                modifier = Modifier.size(28.dp)
            )
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = resource.title,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
                if (!resource.description.isNullOrBlank()) {
                    Text(
                        text = resource.description!!,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
            when {
                !resource.phone.isNullOrBlank() -> {
                    TextButton(onClick = { onDial(resource.phone!!) }) {
                        Text(resource.phone!!)
                    }
                }
                !resource.url.isNullOrBlank() -> {
                    TextButton(onClick = { onOpen(resource.url!!) }) {
                        Text(stringResource(R.string.action_details))
                    }
                }
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun WiFiScreen(onNavigateBack: () -> Unit) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.services_wifi_title)) },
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
                .padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(24.dp)
        ) {
            Spacer(modifier = Modifier.height(32.dp))

            Icon(
                imageVector = Icons.Default.Wifi,
                contentDescription = null,
                tint = OCCCColors.Orange,
                modifier = Modifier.size(80.dp)
            )

            Text(
                text = stringResource(R.string.services_wifi_free),
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Bold
            )

            GlassCard(modifier = Modifier.fillMaxWidth()) {
                Column(
                    modifier = Modifier.padding(24.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    Text(
                        text = stringResource(R.string.services_wifi_network_name),
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Text(
                        text = stringResource(R.string.services_wifi_network_value),
                        style = MaterialTheme.typography.headlineSmall,
                        fontWeight = FontWeight.Bold,
                        color = OCCCColors.Orange
                    )

                    HorizontalDivider()

                    Text(
                        text = stringResource(R.string.services_wifi_password_label),
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Text(
                        text = stringResource(R.string.services_wifi_password_value),
                        style = MaterialTheme.typography.titleMedium
                    )
                }
            }

            Text(
                text = stringResource(R.string.services_wifi_instructions),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center
            )
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun BusinessServicesScreen(onNavigateBack: () -> Unit) {
    val context = LocalContext.current

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.services_business_services)) },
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
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Text(
                text = stringResource(R.string.services_business_services_title),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            OCCCServiceButton(
                title = stringResource(R.string.services_business_services_fedex),
                icon = Icons.Default.LocalShipping,
                onClick = { openUrl(context, "https://www.fedex.com/en-us/office.html") }
            )

            Text(
                text = stringResource(R.string.services_business_services_atm_title),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            Text(
                text = stringResource(R.string.services_business_services_atm_details),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

@Composable
private fun OCCCServiceButton(
    title: String,
    icon: ImageVector,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        onClick = onClick,
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(14.dp),
        color = Color.White,
        shadowElevation = 2.dp
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 16.dp, vertical = 14.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(imageVector = icon, contentDescription = null, tint = OCCCColors.Orange)
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium
            )
            Spacer(modifier = Modifier.weight(1f))
            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = null,
                tint = OCCCColors.Gray.copy(alpha = 0.6f)
            )
        }
    }
}

private fun openUrl(context: android.content.Context, url: String) {
    val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
    context.startActivity(intent)
}

private fun dialNumber(context: android.content.Context, phoneNumber: String) {
    val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:$phoneNumber"))
    context.startActivity(intent)
}

private fun sendEmail(context: android.content.Context, email: String) {
    val intent = Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:$email"))
    context.startActivity(intent)
}
