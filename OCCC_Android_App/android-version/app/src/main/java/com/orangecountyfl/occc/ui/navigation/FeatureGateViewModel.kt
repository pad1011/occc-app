package com.orangecountyfl.occc.ui.navigation

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.util.FeatureFlags
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.stateIn
import javax.inject.Inject

data class FeatureGateState(
    val isChatEnabled: Boolean = false,
    val isWeatherEnabled: Boolean = false,
    val isFloorPlansEnabled: Boolean = false,
    val isReportsEnabled: Boolean = false
)

@HiltViewModel
class FeatureGateViewModel @Inject constructor(
    preferencesManager: PreferencesManager
) : ViewModel() {
    val uiState: StateFlow<FeatureGateState> = preferencesManager.isDemoMode
        .map { isDemoMode ->
            FeatureGateState(
                isChatEnabled = FeatureFlags.isChatEnabled(isDemoMode),
                isWeatherEnabled = FeatureFlags.isWeatherEnabled(isDemoMode),
                isFloorPlansEnabled = FeatureFlags.isFloorPlansEnabled(isDemoMode),
                isReportsEnabled = FeatureFlags.isReportsEnabled(isDemoMode)
            )
        }
        .stateIn(viewModelScope, SharingStarted.Eagerly, FeatureGateState())
}
