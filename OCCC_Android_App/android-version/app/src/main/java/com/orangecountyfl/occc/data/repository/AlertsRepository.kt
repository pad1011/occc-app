package com.orangecountyfl.occc.data.repository

import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.DemoDataProvider
import com.orangecountyfl.occc.data.network.DataError
import com.orangecountyfl.occc.data.network.DataSource
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.network.ErrorMapper
import com.orangecountyfl.occc.data.network.NetworkMonitor
import com.orangecountyfl.occc.data.network.OCCCApiService
import com.orangecountyfl.occc.domain.model.OCCCAlert
import javax.inject.Inject
import javax.inject.Singleton

interface AlertsRepository {
    suspend fun getAlerts(): DataState<List<OCCCAlert>>
}

@Singleton
class AlertsRepositoryImpl @Inject constructor(
    private val apiService: OCCCApiService,
    private val networkMonitor: NetworkMonitor
) : AlertsRepository {

    override suspend fun getAlerts(): DataState<List<OCCCAlert>> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                return if (BuildConfig.DEMO_MODE) {
                    DataState.Success(DemoDataProvider.getDemoAlerts(), DataSource.CACHE)
                } else {
                    DataState.Error(DataError.Offline(false))
                }
            }

            val alerts = apiService.getAlerts().filterNot { it.isExpired }
            DataState.Success(alerts, DataSource.NETWORK)
        } catch (e: Exception) {
            val error = ErrorMapper.from(e)
            if (BuildConfig.DEMO_MODE) {
                DataState.Success(DemoDataProvider.getDemoAlerts(), DataSource.CACHE)
            } else {
                DataState.Error(error)
            }
        }
    }
}
