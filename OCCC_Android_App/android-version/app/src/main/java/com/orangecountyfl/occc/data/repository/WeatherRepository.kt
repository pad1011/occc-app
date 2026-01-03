package com.orangecountyfl.occc.data.repository

import com.orangecountyfl.occc.data.network.DataError
import com.orangecountyfl.occc.data.network.DataSource
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.network.ErrorMapper
import com.orangecountyfl.occc.data.network.NetworkMonitor
import com.orangecountyfl.occc.data.network.OCCCApiService
import com.orangecountyfl.occc.domain.model.WeatherResponse
import javax.inject.Inject
import javax.inject.Singleton

interface WeatherRepository {
    suspend fun getWeather(): DataState<WeatherResponse>
}

@Singleton
class WeatherRepositoryImpl @Inject constructor(
    private val apiService: OCCCApiService,
    private val networkMonitor: NetworkMonitor
) : WeatherRepository {
    override suspend fun getWeather(): DataState<WeatherResponse> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                return DataState.Error(DataError.Offline(false))
            }

            val weather = apiService.getWeather()
            DataState.Success(weather, DataSource.NETWORK)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }
}
