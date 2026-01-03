package com.orangecountyfl.occc.ui.screens.map

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Place
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.data.local.CachedPOI
import com.orangecountyfl.occc.data.local.POIDao
import com.orangecountyfl.occc.data.network.OCCCApiService
import com.orangecountyfl.occc.domain.model.Amenity
import com.orangecountyfl.occc.domain.model.POI
import com.orangecountyfl.occc.domain.model.POILocation
import com.orangecountyfl.occc.domain.model.POIType
import com.orangecountyfl.occc.domain.model.Coordinate
import com.orangecountyfl.occc.ui.theme.OCCCColors
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import javax.inject.Inject

data class POIDetailUiState(
    val poi: POI? = null,
    val isLoading: Boolean = false,
    val error: String? = null
)

@HiltViewModel
class POIDetailViewModel @Inject constructor(
    private val apiService: OCCCApiService,
    private val poiDao: POIDao
) : ViewModel() {

    private val _uiState = MutableStateFlow(POIDetailUiState())
    val uiState: StateFlow<POIDetailUiState> = _uiState.asStateFlow()

    fun loadPoi(poiId: String) {
        if (poiId.isBlank()) {
            _uiState.update { it.copy(error = "invalid_poi") }
            return
        }

        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }

            val poi = try {
                apiService.getPOI(poiId)
            } catch (error: Exception) {
                null
            }

            if (poi != null) {
                cachePoi(poi)
                _uiState.update { it.copy(poi = poi, isLoading = false) }
                return@launch
            }

            val cached = poiDao.getPOIById(poiId)
            if (cached != null) {
                _uiState.update { it.copy(poi = cached.toDomain(), isLoading = false) }
                return@launch
            }

            _uiState.update {
                it.copy(
                    isLoading = false,
                    error = "poi_load_failed"
                )
            }
        }
    }

    private suspend fun cachePoi(poi: POI) {
        val cached = CachedPOI(
            id = poi.id,
            name = poi.name,
            roomCode = poi.roomCode,
            description = poi.description,
            type = poi.type.name,
            building = poi.location.building,
            floor = poi.location.floor,
            coordinateX = poi.location.coordinate.x,
            coordinateY = poi.location.coordinate.y,
            coordinateFloor = poi.location.coordinate.floor,
            amenities = poi.amenities.map { it.name },
            isAccessible = poi.isAccessible
        )
        poiDao.insert(cached)
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun POIDetailScreen(
    poiId: String,
    onNavigateBack: () -> Unit,
    onNavigateToMap: () -> Unit,
    viewModel: POIDetailViewModel = hiltViewModel()
) {
    val uiState by viewModel.uiState.collectAsState()
    val context = LocalContext.current

    LaunchedEffect(poiId) {
        viewModel.loadPoi(poiId)
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.poi_detail_title)) },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(
                            imageVector = Icons.Default.ArrowBack,
                            contentDescription = stringResource(R.string.action_back)
                        )
                    }
                }
            )
        }
    ) { paddingValues ->
        when {
            uiState.isLoading -> {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(paddingValues),
                    verticalArrangement = Arrangement.Center,
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    CircularProgressIndicator(color = OCCCColors.Orange)
                }
            }
            uiState.error != null -> {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(paddingValues)
                        .padding(24.dp),
                    verticalArrangement = Arrangement.Center,
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Text(
                        text = when (uiState.error) {
                            "invalid_poi" -> stringResource(R.string.poi_detail_invalid)
                            "poi_load_failed" -> stringResource(R.string.poi_detail_load_failed)
                            else -> stringResource(R.string.error_generic)
                        },
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.height(16.dp))
                    Button(onClick = { viewModel.loadPoi(poiId) }) {
                        Text(text = stringResource(R.string.action_retry))
                    }
                }
            }
            uiState.poi != null -> {
                val poi = uiState.poi
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(paddingValues)
                        .verticalScroll(rememberScrollState())
                        .padding(20.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    Row(
                        horizontalArrangement = Arrangement.spacedBy(16.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Surface(
                            shape = MaterialTheme.shapes.large,
                            color = OCCCColors.Orange.copy(alpha = 0.1f)
                        ) {
                            Icon(
                                imageVector = Icons.Default.Place,
                                contentDescription = null,
                                tint = OCCCColors.Orange,
                                modifier = Modifier.padding(16.dp)
                            )
                        }
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = poi?.name.orEmpty(),
                                style = MaterialTheme.typography.headlineSmall,
                                fontWeight = FontWeight.Bold
                            )
                            poi?.roomCode?.let { roomCode ->
                                Text(
                                    text = stringResource(R.string.poi_detail_room, roomCode),
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                            Text(
                                text = poi?.type?.displayName.orEmpty(),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }

                    if (!poi?.description.isNullOrBlank()) {
                        Text(
                            text = poi?.description.orEmpty(),
                            style = MaterialTheme.typography.bodyMedium
                        )
                    }

                    poi?.location?.let { location ->
                        Text(
                            text = stringResource(
                                R.string.poi_detail_location,
                                location.building.displayName,
                                location.floor.displayName
                            ),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    poi?.amenities?.takeIf { it.isNotEmpty() }?.let { amenities ->
                        Text(
                            text = stringResource(R.string.poi_detail_amenities),
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold
                        )
                        Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            amenities.forEach { amenity ->
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Icon(
                                        imageVector = Icons.Default.CheckCircle,
                                        contentDescription = null,
                                        tint = OCCCColors.Orange,
                                        modifier = Modifier.width(20.dp)
                                    )
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Text(text = amenity.displayName)
                                }
                            }
                        }
                    }

                    Row(verticalAlignment = Alignment.CenterVertically) {
                        val accessibilityText = if (poi?.isAccessible == true) {
                            stringResource(R.string.poi_detail_accessible)
                        } else {
                            stringResource(R.string.poi_detail_not_accessible)
                        }
                        Icon(
                            imageVector = if (poi?.isAccessible == true) {
                                Icons.Default.CheckCircle
                            } else {
                                Icons.Default.Close
                            },
                            contentDescription = null,
                            tint = if (poi?.isAccessible == true) OCCCColors.Gold else OCCCColors.RedOrange,
                            modifier = Modifier.width(20.dp)
                        )
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(text = accessibilityText)
                    }

                    Button(
                        onClick = onNavigateToMap,
                        modifier = Modifier.fillMaxWidth(),
                        colors = ButtonDefaults.buttonColors(containerColor = OCCCColors.Orange)
                    ) {
                        Text(text = stringResource(R.string.poi_detail_view_on_map))
                    }

                    poi?.roomCode?.let { roomCode ->
                        Button(
                            onClick = {
                                val query = Uri.encode("${poi?.name.orEmpty()} $roomCode")
                                val intent = Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=$query"))
                                context.startActivity(intent)
                            },
                            modifier = Modifier.fillMaxWidth(),
                            colors = ButtonDefaults.buttonColors(containerColor = OCCCColors.DarkOrange)
                        ) {
                            Text(text = stringResource(R.string.poi_detail_open_maps))
                        }
                    }
                }
            }
        }
    }
}

private fun CachedPOI.toDomain(): POI {
    val poiType = runCatching { POIType.valueOf(type) }.getOrDefault(POIType.INFORMATION)
    val parsedAmenities = amenities.mapNotNull { value ->
        runCatching { Amenity.valueOf(value) }.getOrNull()
    }

    return POI(
        id = id,
        name = name,
        roomCode = roomCode,
        description = description,
        type = poiType,
        location = POILocation(
            building = building,
            floor = floor,
            coordinate = Coordinate(coordinateX, coordinateY, coordinateFloor)
        ),
        amenities = parsedAmenities,
        isAccessible = isAccessible
    )
}
