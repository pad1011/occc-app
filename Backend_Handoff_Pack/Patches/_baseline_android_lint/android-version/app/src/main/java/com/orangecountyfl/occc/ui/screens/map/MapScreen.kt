package com.orangecountyfl.occc.ui.screens.map

import android.content.Intent
import android.net.Uri
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.compose.animation.*
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.compose.ui.res.stringResource
import com.orangecountyfl.occc.R
import androidx.hilt.navigation.compose.hiltViewModel
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.domain.model.Building
import com.orangecountyfl.occc.domain.model.FloorLevel
import com.orangecountyfl.occc.ui.theme.OCCCColors

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MapScreen(
    viewModel: MapViewModel = hiltViewModel(),
    onNavigateToPOI: (String) -> Unit
) {
    val uiState by viewModel.uiState.collectAsState()
    val useInteractiveMap = uiState.useInteractiveMap || !uiState.floorPlansEnabled

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Text(if (useInteractiveMap) stringResource(R.string.settings_interactive_map) else stringResource(R.string.home_campus_map))
                },
                actions = {
                    // Map mode toggle menu
                    var showMenu by remember { mutableStateOf(false) }

                    IconButton(onClick = { showMenu = true }) {
                        Icon(
                            imageVector = Icons.Default.MoreVert,
                            contentDescription = stringResource(R.string.accessibility_menu)
                        )
                    }

                    DropdownMenu(
                        expanded = showMenu,
                        onDismissRequest = { showMenu = false }
                    ) {
                        DropdownMenuItem(
                            text = { Text(stringResource(R.string.settings_interactive_map)) },
                            onClick = {
                                viewModel.setUseInteractiveMap(true)
                                showMenu = false
                            },
                            leadingIcon = {
                                if (useInteractiveMap) {
                                    Icon(Icons.Default.Check, contentDescription = null)
                                }
                            }
                        )
                        if (uiState.floorPlansEnabled) {
                            DropdownMenuItem(
                                text = { Text(stringResource(R.string.map_floor_selection)) },
                                onClick = {
                                    viewModel.setUseInteractiveMap(false)
                                    showMenu = false
                                },
                                leadingIcon = {
                                    if (!useInteractiveMap) {
                                        Icon(Icons.Default.Check, contentDescription = null)
                                    }
                                }
                            )
                        }
                    }
                }
            )
        }
    ) { paddingValues ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(paddingValues)
        ) {
            if (useInteractiveMap) {
                // Concept3D Interactive Map
                Concept3DMapView(
                    isLoading = uiState.isLoading,
                    onLoadingChange = { viewModel.setLoading(it) }
                )
            } else {
                // Native Floor Plans
                NativeMapContent(
                    uiState = uiState,
                    viewModel = viewModel,
                    onNavigateToPOI = onNavigateToPOI
                )
            }

            // Loading overlay
            if (uiState.isLoading) {
                Box(
                    modifier = Modifier
                        .fillMaxSize()
                        .background(Color.Black.copy(alpha = 0.2f)),
                    contentAlignment = Alignment.Center
                ) {
                    Surface(
                        shape = RoundedCornerShape(16.dp),
                        color = MaterialTheme.colorScheme.surface.copy(alpha = 0.95f)
                    ) {
                        Column(
                            modifier = Modifier.padding(24.dp),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            CircularProgressIndicator(color = OCCCColors.Orange)
                            Text(
                                text = stringResource(R.string.map_loading),
                                style = MaterialTheme.typography.bodyMedium
                            )
                        }
                    }
                }
            }
        }
    }
}

/**
 * Security configuration for WebView URL allowlisting.
 * Only domains in this list are allowed to load within the WebView.
 * External links open in the system browser.
 */
private object WebViewSecurityConfig {
    /** Domains allowed to load within the WebView */
    private val allowedHosts = setOf(
        "map.concept3d.com",
        "concept3d.com",
        "www.concept3d.com",
        "cdn.concept3d.com",
        "api.concept3d.com",
        "tiles.concept3d.com"
    )

    /** Checks if a URL host is in the allowlist */
    fun isAllowedHost(host: String?): Boolean {
        if (host == null) return false
        val lowerHost = host.lowercase()
        return allowedHosts.any { allowed ->
            lowerHost == allowed || lowerHost.endsWith(".$allowed")
        }
    }

    /** Checks if a URL should be opened externally */
    fun shouldOpenExternally(url: String?): Boolean {
        if (url == null) return false
        val uri = Uri.parse(url)
        val scheme = uri.scheme?.lowercase()
        // Non-HTTP(S) schemes always open externally
        if (scheme != null && scheme !in listOf("http", "https")) {
            return true
        }
        // URLs not in our allowlist open externally
        return !isAllowedHost(uri.host)
    }
}

@Composable
private fun Concept3DMapView(
    isLoading: Boolean,
    onLoadingChange: (Boolean) -> Unit
) {
    AndroidView(
        factory = { context ->
            WebView(context).apply {
                settings.javaScriptEnabled = true
                settings.domStorageEnabled = true
                settings.loadWithOverviewMode = true
                settings.useWideViewPort = true
                settings.builtInZoomControls = true
                settings.displayZoomControls = false
                // Security: Disable file access from URLs
                settings.allowFileAccess = false
                settings.allowContentAccess = false

                webViewClient = object : WebViewClient() {
                    override fun onPageStarted(view: WebView?, url: String?, favicon: android.graphics.Bitmap?) {
                        super.onPageStarted(view, url, favicon)
                        onLoadingChange(true)
                    }

                    override fun onPageFinished(view: WebView?, url: String?) {
                        super.onPageFinished(view, url)
                        onLoadingChange(false)
                    }

                    /**
                     * Intercepts navigation requests to enforce URL allowlist.
                     * External links are opened in the system browser.
                     */
                    override fun shouldOverrideUrlLoading(view: WebView?, request: WebResourceRequest?): Boolean {
                        val url = request?.url?.toString()

                        // Check if URL should open externally
                        if (WebViewSecurityConfig.shouldOpenExternally(url)) {
                            url?.let {
                                try {
                                    context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(it)))
                                } catch (e: Exception) {
                                    // Silently fail if no app can handle the URL
                                }
                            }
                            return true // Don't load in WebView
                        }

                        // Allow navigation within allowed domains
                        return if (WebViewSecurityConfig.isAllowedHost(request?.url?.host)) {
                            false // Load in WebView
                        } else {
                            true // Block unknown URLs
                        }
                    }

                    @Deprecated("Deprecated in Java")
                    override fun shouldOverrideUrlLoading(view: WebView?, url: String?): Boolean {
                        // Legacy method for older API levels
                        if (WebViewSecurityConfig.shouldOpenExternally(url)) {
                            url?.let {
                                try {
                                    context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(it)))
                                } catch (e: Exception) {
                                    // Silently fail if no app can handle the URL
                                }
                            }
                            return true
                        }
                        return !WebViewSecurityConfig.isAllowedHost(Uri.parse(url).host)
                    }
                }

                // Load Concept3D map
                loadUrl(BuildConfig.CONCEPT3D_MAP_URL)
            }
        },
        modifier = Modifier.fillMaxSize()
    )
}

@Composable
private fun NativeMapContent(
    uiState: MapUiState,
    viewModel: MapViewModel,
    onNavigateToPOI: (String) -> Unit
) {
    Box(modifier = Modifier.fillMaxSize()) {
        // Map content
        if (uiState.selectedFloor == null) {
            // Campus view with building selection
            CampusView(
                onBuildingSelected = { building ->
                    building.floors.firstOrNull()?.let { floor ->
                        viewModel.selectFloor(floor)
                    }
                }
            )
        } else {
            // Floor plan view
            FloorPlanView(
                floor = uiState.selectedFloor,
                pois = uiState.visiblePOIs,
                onPOIClick = onNavigateToPOI
            )

            // Back to campus button
            IconButton(
                onClick = { viewModel.showCampusView() },
                modifier = Modifier
                    .align(Alignment.TopStart)
                    .padding(16.dp)
                    .shadow(4.dp, CircleShape)
                    .background(Color.White, CircleShape)
            ) {
                Icon(
                    imageVector = Icons.Default.ArrowBack,
                    contentDescription = stringResource(R.string.action_back),
                    tint = OCCCColors.Gray
                )
            }
        }

        // POI Filter pills
        POIFilterPills(
            selectedCategories = uiState.selectedCategories,
            onCategoryToggle = viewModel::toggleCategory,
            modifier = Modifier
                .align(Alignment.TopCenter)
                .padding(top = 16.dp)
        )

        // Map controls
        Column(
            modifier = Modifier
                .align(Alignment.BottomEnd)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            // Compass button
            MapControlButton(
                icon = Icons.Default.Navigation,
                onClick = { /* Reset orientation */ },
                contentDescription = "Reset orientation"
            )

            // Location button
            MapControlButton(
                icon = Icons.Default.MyLocation,
                onClick = { /* Center on user */ },
                contentDescription = "My location"
            )
        }

        // Floor picker
        uiState.selectedFloor?.let { currentFloor ->
            FloorPicker(
                currentFloor = currentFloor,
                availableFloors = currentFloor.building.floors,
                onFloorSelected = viewModel::selectFloor,
                modifier = Modifier
                    .align(Alignment.BottomCenter)
                    .padding(bottom = 16.dp)
            )
        }
    }
}

@Composable
private fun CampusView(
    onBuildingSelected: (Building) -> Unit
) {
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(OCCCColors.MapBackground),
        contentAlignment = Alignment.Center
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(20.dp)
        ) {
            // North Building
            BuildingCard(
                building = Building.NORTH,
                onClick = { onBuildingSelected(Building.NORTH) }
            )

            Row(
                horizontalArrangement = Arrangement.spacedBy(20.dp)
            ) {
                // West Building
                BuildingCard(
                    building = Building.WEST,
                    onClick = { onBuildingSelected(Building.WEST) }
                )

                // South Building
                BuildingCard(
                    building = Building.SOUTH,
                    onClick = { onBuildingSelected(Building.SOUTH) }
                )
            }
        }
    }
}

@Composable
private fun BuildingCard(
    building: Building,
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        modifier = Modifier.size(145.dp),
        shape = RoundedCornerShape(32.dp),
        color = Color.White.copy(alpha = 0.9f),
        shadowElevation = 8.dp
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Box(
                modifier = Modifier
                    .size(64.dp)
                    .background(
                        Brush.linearGradient(
                            colors = listOf(OCCCColors.Orange, OCCCColors.DarkOrange)
                        ),
                        CircleShape
                    ),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = building.name.first().toString(),
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.Black,
                    color = Color.White
                )
            }
            Spacer(modifier = Modifier.height(12.dp))
            Text(
                text = building.displayName,
                style = MaterialTheme.typography.labelLarge,
                fontWeight = FontWeight.Bold,
                color = OCCCColors.Gray
            )
        }
    }
}

@Composable
private fun FloorPlanView(
    floor: FloorLevel,
    pois: List<com.orangecountyfl.occc.domain.model.POI>,
    onPOIClick: (String) -> Unit
) {
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(OCCCColors.MapBackground),
        contentAlignment = Alignment.Center
    ) {
        // Placeholder floor plan
        Text(
            text = "${floor.displayName}\nFloor Plan",
            style = MaterialTheme.typography.titleMedium,
            color = OCCCColors.Gray.copy(alpha = 0.5f)
        )

        // POI markers would be rendered here based on coordinates
        // This is a placeholder - actual implementation would use canvas or map SDK
    }
}

@Composable
private fun POIFilterPills(
    selectedCategories: Set<com.orangecountyfl.occc.domain.model.POICategory>,
    onCategoryToggle: (com.orangecountyfl.occc.domain.model.POICategory) -> Unit,
    modifier: Modifier = Modifier
) {
    val filters = listOf(
        com.orangecountyfl.occc.domain.model.POICategory.RESTROOMS to Icons.Default.Wc,
        com.orangecountyfl.occc.domain.model.POICategory.DINING to Icons.Default.Restaurant,
        com.orangecountyfl.occc.domain.model.POICategory.SERVICES to Icons.Default.MiscellaneousServices
    )

    Row(
        modifier = modifier,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        filters.forEach { (category, icon) ->
            val isSelected = selectedCategories.contains(category)
            FilterChip(
                selected = isSelected,
                onClick = { onCategoryToggle(category) },
                label = { },
                leadingIcon = {
                    Icon(
                        imageVector = icon,
                        contentDescription = category.displayName,
                        modifier = Modifier.size(20.dp)
                    )
                },
                colors = FilterChipDefaults.filterChipColors(
                    selectedContainerColor = OCCCColors.Orange,
                    selectedLeadingIconColor = Color.White
                ),
                modifier = Modifier.size(42.dp)
            )
        }
    }
}

@Composable
private fun MapControlButton(
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    onClick: () -> Unit,
    contentDescription: String,
    modifier: Modifier = Modifier
) {
    Surface(
        onClick = onClick,
        modifier = modifier.size(48.dp),
        shape = CircleShape,
        color = Color.White.copy(alpha = 0.9f),
        shadowElevation = 4.dp
    ) {
        Box(contentAlignment = Alignment.Center) {
            Icon(
                imageVector = icon,
                contentDescription = contentDescription,
                tint = OCCCColors.Gray,
                modifier = Modifier.size(24.dp)
            )
        }
    }
}

@Composable
private fun FloorPicker(
    currentFloor: FloorLevel,
    availableFloors: List<FloorLevel>,
    onFloorSelected: (FloorLevel) -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        modifier = modifier,
        shape = RoundedCornerShape(18.dp),
        color = Color.White.copy(alpha = 0.9f),
        shadowElevation = 8.dp
    ) {
        Row(
            modifier = Modifier.padding(8.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            availableFloors.forEach { floor ->
                val isSelected = floor == currentFloor
                Surface(
                    onClick = { onFloorSelected(floor) },
                    modifier = Modifier.size(42.dp),
                    shape = RoundedCornerShape(12.dp),
                    color = if (isSelected) OCCCColors.Orange else Color.White.copy(alpha = 0.8f),
                    shadowElevation = if (isSelected) 4.dp else 0.dp
                ) {
                    Box(contentAlignment = Alignment.Center) {
                        Text(
                            text = floor.shortName,
                            style = MaterialTheme.typography.labelLarge,
                            fontWeight = FontWeight.Bold,
                            color = if (isSelected) Color.White else OCCCColors.Gray
                        )
                    }
                }
            }
        }
    }
}
