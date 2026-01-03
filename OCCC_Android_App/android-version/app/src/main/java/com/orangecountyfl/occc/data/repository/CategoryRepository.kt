package com.orangecountyfl.occc.data.repository

import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.network.DataError
import com.orangecountyfl.occc.data.network.DataSource
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.network.ErrorMapper
import com.orangecountyfl.occc.data.network.NetworkMonitor
import com.orangecountyfl.occc.data.network.OCCCApiService
import com.orangecountyfl.occc.domain.model.ReportCategory
import javax.inject.Inject
import javax.inject.Singleton

interface CategoryRepository {
    suspend fun getCategories(): DataState<List<ReportCategory>>
}

@Singleton
class CategoryRepositoryImpl @Inject constructor(
    private val apiService: OCCCApiService,
    private val networkMonitor: NetworkMonitor
) : CategoryRepository {

    override suspend fun getCategories(): DataState<List<ReportCategory>> {
        if (!networkMonitor.isCurrentlyOnline()) {
            val demo = if (BuildConfig.DEMO_MODE) demoCategories() else emptyList()
            return if (demo.isNotEmpty()) {
                DataState.Success(demo, DataSource.LOCAL)
            } else {
                DataState.Error(DataError.Offline(false))
            }
        }

        return try {
            val categories = apiService.getCategories()
            DataState.Success(categories, DataSource.NETWORK)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }

    private fun demoCategories(): List<ReportCategory> {
        return listOf(
            ReportCategory(id = "safety", name = "Safety", description = "Safety concerns or incidents"),
            ReportCategory(id = "facility", name = "Facility", description = "Facility issues or maintenance"),
            ReportCategory(id = "accessibility", name = "Accessibility", description = "Accessibility requests"),
            ReportCategory(id = "lost_found", name = "Lost & Found", description = "Lost or found items"),
            ReportCategory(id = "parking", name = "Parking", description = "Parking issues or questions")
        )
    }
}
