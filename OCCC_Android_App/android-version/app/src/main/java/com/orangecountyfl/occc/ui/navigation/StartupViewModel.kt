package com.orangecountyfl.occc.ui.navigation

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.network.NetworkMonitor
import com.orangecountyfl.occc.data.report.ReportQueueManager
import com.orangecountyfl.occc.data.repository.AuthRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class StartupViewModel @Inject constructor(
    private val authRepository: AuthRepository,
    private val reportQueueManager: ReportQueueManager,
    private val networkMonitor: NetworkMonitor
) : ViewModel() {

    init {
        refreshCurrentUserIfNeeded()
        observeNetworkForQueue()
    }

    private fun refreshCurrentUserIfNeeded() {
        if (!BuildConfig.AUTH_ENABLED || !authRepository.isAuthenticated.value) {
            return
        }

        viewModelScope.launch {
            authRepository.getCurrentUser()
        }
    }

    private fun observeNetworkForQueue() {
        viewModelScope.launch {
            networkMonitor.isOnline.collectLatest { isOnline ->
                if (isOnline) {
                    reportQueueManager.processQueueIfPossible()
                }
            }
        }
    }
}
