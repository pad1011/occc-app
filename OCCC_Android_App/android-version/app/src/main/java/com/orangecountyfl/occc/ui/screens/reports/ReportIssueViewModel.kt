package com.orangecountyfl.occc.ui.screens.reports

import android.net.Uri
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.report.ReportQueueManager
import com.orangecountyfl.occc.data.repository.CategoryRepository
import com.orangecountyfl.occc.domain.model.ReportCategory
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class ReportIssueUiState(
    val categories: List<ReportCategory> = emptyList(),
    val selectedCategoryId: String? = null,
    val title: String = "",
    val description: String = "",
    val photos: List<Uri> = emptyList(),
    val isSubmitting: Boolean = false,
    val errorMessage: String? = null,
    val successMessage: String? = null
)

@HiltViewModel
class ReportIssueViewModel @Inject constructor(
    private val categoryRepository: CategoryRepository,
    private val reportQueueManager: ReportQueueManager
) : ViewModel() {

    private val _uiState = MutableStateFlow(ReportIssueUiState())
    val uiState: StateFlow<ReportIssueUiState> = _uiState

    init {
        loadCategories()
    }

    fun onTitleChange(value: String) {
        _uiState.update { it.copy(title = value) }
    }

    fun onDescriptionChange(value: String) {
        _uiState.update { it.copy(description = value) }
    }

    fun onCategorySelected(categoryId: String?) {
        _uiState.update { it.copy(selectedCategoryId = categoryId) }
    }

    fun onPhotosSelected(uris: List<Uri>) {
        val updated = (_uiState.value.photos + uris).distinct()
        _uiState.update { it.copy(photos = updated) }
    }

    fun removePhoto(uri: Uri) {
        _uiState.update { it.copy(photos = it.photos.filterNot { item -> item == uri }) }
    }

    fun submitReport() {
        val current = _uiState.value
        val categoryId = current.selectedCategoryId
        val title = current.title.trim()
        val description = current.description.trim()

        if (categoryId.isNullOrBlank()) {
            _uiState.update { it.copy(errorMessage = "Please select a category.") }
            return
        }

        if (title.length < 4) {
            _uiState.update { it.copy(errorMessage = "Please enter a short title.") }
            return
        }

        if (description.length < 10) {
            _uiState.update { it.copy(errorMessage = "Please add more details.") }
            return
        }

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, errorMessage = null, successMessage = null) }

            val result = reportQueueManager.enqueue(
                ReportQueueManager.ReportDraft(
                    categoryId = categoryId,
                    title = title,
                    description = description,
                    photoUris = current.photos
                )
            )

            _uiState.update {
                when (result) {
                    is DataState.Success -> it.copy(
                        isSubmitting = false,
                        successMessage = "Report queued. We'll submit it when possible.",
                        title = "",
                        description = "",
                        photos = emptyList()
                    )
                    is DataState.Error -> it.copy(
                        isSubmitting = false,
                        errorMessage = result.error.message
                    )
                    else -> it.copy(isSubmitting = false)
                }
            }
        }
    }

    private fun loadCategories() {
        viewModelScope.launch {
            when (val result = categoryRepository.getCategories()) {
                is DataState.Success -> {
                    _uiState.update { state ->
                        state.copy(
                            categories = result.data,
                            selectedCategoryId = state.selectedCategoryId ?: result.data.firstOrNull()?.id
                        )
                    }
                }
                is DataState.Error -> {
                    _uiState.update { it.copy(errorMessage = "Unable to load categories.") }
                }
                else -> Unit
            }
        }
    }

    fun clearMessage() {
        _uiState.update { it.copy(errorMessage = null, successMessage = null) }
    }
}
