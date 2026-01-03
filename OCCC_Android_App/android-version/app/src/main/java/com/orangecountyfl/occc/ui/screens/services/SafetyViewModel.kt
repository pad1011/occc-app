package com.orangecountyfl.occc.ui.screens.services

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.repository.EmergencyRepository
import com.orangecountyfl.occc.domain.model.EmergencyResource
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class SafetyUiState(
    val resources: List<EmergencyResource> = emptyList(),
    val errorMessage: String? = null
)

@HiltViewModel
class SafetyViewModel @Inject constructor(
    private val emergencyRepository: EmergencyRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow(SafetyUiState())
    val uiState: StateFlow<SafetyUiState> = _uiState

    init {
        loadResourcesIfNeeded()
    }

    private fun loadResourcesIfNeeded() {
        if (!BuildConfig.LIVE_DATA_ENABLED) {
            return
        }

        viewModelScope.launch {
            when (val result = emergencyRepository.getResources()) {
                is DataState.Success -> {
                    _uiState.update { it.copy(resources = result.data) }
                }
                is DataState.Error -> {
                    _uiState.update { it.copy(errorMessage = result.error.message) }
                }
                else -> Unit
            }
        }
    }
}
