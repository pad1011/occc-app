package com.orangecountyfl.occc.data.repository

import com.orangecountyfl.occc.data.network.DataError
import com.orangecountyfl.occc.data.network.DataSource
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.network.ErrorMapper
import com.orangecountyfl.occc.data.network.NetworkMonitor
import com.orangecountyfl.occc.data.network.OCCCApiService
import com.orangecountyfl.occc.domain.model.Building
import com.orangecountyfl.occc.domain.model.CampusMap
import com.orangecountyfl.occc.domain.model.FloorLevel
import com.orangecountyfl.occc.domain.model.FloorMap
import com.orangecountyfl.occc.domain.model.POI
import javax.inject.Inject
import javax.inject.Singleton

interface MapRepository {
    suspend fun getCampusMap(): DataState<CampusMap>
    suspend fun getFloorMap(building: Building, floor: FloorLevel): DataState<FloorMap>
    suspend fun getPOIs(building: Building, floor: FloorLevel?): DataState<List<POI>>
}

@Singleton
class MapRepositoryImpl @Inject constructor(
    private val apiService: OCCCApiService,
    private val networkMonitor: NetworkMonitor
) : MapRepository {
    override suspend fun getCampusMap(): DataState<CampusMap> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                return DataState.Error(DataError.Offline(false))
            }
            DataState.Success(apiService.getCampusMap(), DataSource.NETWORK)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }

    override suspend fun getFloorMap(building: Building, floor: FloorLevel): DataState<FloorMap> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                return DataState.Error(DataError.Offline(false))
            }
            val response = apiService.getFloorMap(
                building = building.name.lowercase(),
                floor = floor.name.lowercase()
            )
            DataState.Success(response, DataSource.NETWORK)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }

    override suspend fun getPOIs(building: Building, floor: FloorLevel?): DataState<List<POI>> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                return DataState.Error(DataError.Offline(false))
            }
            val response = apiService.getPOIs(
                building = building.name.lowercase(),
                floor = floor?.name?.lowercase(),
                type = null
            )
            DataState.Success(response, DataSource.NETWORK)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }
}
