package com.orangecountyfl.occc.ui.screens.map

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.data.network.dataOrNull
import com.orangecountyfl.occc.data.network.errorOrNull
import com.orangecountyfl.occc.data.repository.MapRepository
import com.orangecountyfl.occc.domain.model.*
import com.orangecountyfl.occc.util.FeatureFlags
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

data class MapUiState(
    val campusMap: CampusMap? = null,
    val currentFloorMap: FloorMap? = null,
    val selectedFloor: FloorLevel? = null,
    val selectedCategories: Set<POICategory> = emptySet(),
    val visiblePOIs: List<POI> = emptyList(),
    val searchQuery: String = "",
    val isLoading: Boolean = false,
    val useInteractiveMap: Boolean = true,
    val floorPlansEnabled: Boolean = false,
    val error: String? = null
)

@HiltViewModel
class MapViewModel @Inject constructor(
    private val preferencesManager: PreferencesManager,
    private val mapRepository: MapRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow(MapUiState())
    val uiState: StateFlow<MapUiState> = _uiState.asStateFlow()

    init {
        observePreferences()
    }

    private fun observePreferences() {
        viewModelScope.launch {
            combine(
                preferencesManager.useInteractiveMap,
                preferencesManager.isDemoMode
            ) { useInteractive, isDemoMode ->
                val floorPlansEnabled = FeatureFlags.isFloorPlansEnabled(isDemoMode)
                val resolvedUseInteractive = if (floorPlansEnabled) useInteractive else true
                resolvedUseInteractive to floorPlansEnabled
            }.collect { (useInteractive, floorPlansEnabled) ->
                _uiState.update {
                    it.copy(
                        useInteractiveMap = useInteractive,
                        floorPlansEnabled = floorPlansEnabled
                    )
                }

                if (floorPlansEnabled && BuildConfig.LIVE_DATA_ENABLED) {
                    loadCampusMap()
                }
            }
        }
    }

    fun setUseInteractiveMap(use: Boolean) {
        viewModelScope.launch {
            if (_uiState.value.floorPlansEnabled) {
                preferencesManager.setUseInteractiveMap(use)
            } else {
                preferencesManager.setUseInteractiveMap(true)
            }
        }
    }

    fun selectFloor(floor: FloorLevel) {
        _uiState.update { it.copy(selectedFloor = floor) }
        loadFloorData(floor)
    }

    fun showCampusView() {
        _uiState.update {
            it.copy(
                selectedFloor = null,
                currentFloorMap = null,
                visiblePOIs = emptyList()
            )
        }
    }

    fun toggleCategory(category: POICategory) {
        _uiState.update { state ->
            val newCategories = if (state.selectedCategories.contains(category)) {
                state.selectedCategories - category
            } else {
                state.selectedCategories + category
            }
            state.copy(selectedCategories = newCategories)
        }
        filterPOIs()
    }

    fun updateSearchQuery(query: String) {
        _uiState.update { it.copy(searchQuery = query) }
        filterPOIs()
    }

    fun setLoading(loading: Boolean) {
        _uiState.update { it.copy(isLoading = loading) }
    }

    private fun loadFloorData(floor: FloorLevel) {
        viewModelScope.launch {
            if (!_uiState.value.floorPlansEnabled) {
                _uiState.update { it.copy(isLoading = false) }
                return@launch
            }

            _uiState.update { it.copy(isLoading = true) }

            if (BuildConfig.LIVE_DATA_ENABLED) {
                val floorResult = mapRepository.getFloorMap(floor.building, floor)
                val poiResult = mapRepository.getPOIs(floor.building, floor)

                val floorMap = floorResult.dataOrNull
                val pois = poiResult.dataOrNull ?: emptyList()

                val errorMessage = when {
                    floorResult is com.orangecountyfl.occc.data.network.DataState.Error ->
                        floorResult.error.message
                    poiResult is com.orangecountyfl.occc.data.network.DataState.Error ->
                        poiResult.error.message
                    else -> null
                }

                _uiState.update {
                    it.copy(
                        currentFloorMap = floorMap,
                        visiblePOIs = pois,
                        isLoading = false,
                        error = errorMessage
                    )
                }
            } else {
                val demoPOIs = generateDemoPOIs(floor)
                _uiState.update {
                    it.copy(
                        visiblePOIs = demoPOIs,
                        isLoading = false,
                        error = null
                    )
                }
            }
        }
    }

    private fun filterPOIs() {
        val state = _uiState.value
        // TODO: Filter POIs based on selected categories and search query
    }

    private fun loadCampusMap() {
        viewModelScope.launch {
            val result = mapRepository.getCampusMap()
            _uiState.update {
                it.copy(
                    campusMap = result.dataOrNull,
                    error = result.errorOrNull?.message
                )
            }
        }
    }

    private fun generateDemoPOIs(floor: FloorLevel): List<POI> {
        // Demo POIs for testing
        return listOf(
            POI(
                id = "restroom-1",
                name = "Restroom",
                type = POIType.RESTROOM,
                location = POILocation(
                    building = floor.building,
                    floor = floor,
                    coordinate = Coordinate(100.0, 100.0, 0)
                )
            ),
            POI(
                id = "dining-1",
                name = "Food Court",
                type = POIType.FOOD_COURT,
                location = POILocation(
                    building = floor.building,
                    floor = floor,
                    coordinate = Coordinate(200.0, 150.0, 0)
                )
            ),
            POI(
                id = "info-1",
                name = "Information Desk",
                type = POIType.INFORMATION,
                location = POILocation(
                    building = floor.building,
                    floor = floor,
                    coordinate = Coordinate(50.0, 250.0, 0)
                )
            )
        )
    }
}
