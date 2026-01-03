package com.orangecountyfl.occc.data.repository

import com.orangecountyfl.occc.data.network.DataError
import com.orangecountyfl.occc.data.network.DataSource
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.network.ErrorMapper
import com.orangecountyfl.occc.data.network.NetworkMonitor
import com.orangecountyfl.occc.data.network.OCCCApiService
import com.orangecountyfl.occc.domain.model.EmergencyResource
import com.orangecountyfl.occc.domain.model.EmergencyStatus
import javax.inject.Inject
import javax.inject.Singleton

interface EmergencyRepository {
    suspend fun getStatus(): DataState<EmergencyStatus>
    suspend fun getResources(): DataState<List<EmergencyResource>>
}

@Singleton
class EmergencyRepositoryImpl @Inject constructor(
    private val apiService: OCCCApiService,
    private val networkMonitor: NetworkMonitor
) : EmergencyRepository {
    override suspend fun getStatus(): DataState<EmergencyStatus> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                return DataState.Error(DataError.Offline(false))
            }
            DataState.Success(apiService.getEmergencyStatus(), DataSource.NETWORK)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }

    override suspend fun getResources(): DataState<List<EmergencyResource>> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                return DataState.Error(DataError.Offline(false))
            }
            DataState.Success(apiService.getEmergencyResources(), DataSource.NETWORK)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }
}
