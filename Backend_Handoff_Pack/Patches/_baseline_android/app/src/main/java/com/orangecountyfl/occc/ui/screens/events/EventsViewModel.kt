package com.orangecountyfl.occc.ui.screens.events

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.data.network.DataError
import com.orangecountyfl.occc.data.network.DataSource
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.repository.EventRepository
import com.orangecountyfl.occc.data.repository.ScheduleRepository
import com.orangecountyfl.occc.domain.model.DateRange
import com.orangecountyfl.occc.domain.model.Event
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.FlowPreview
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import java.time.LocalDate
import java.time.LocalDateTime
import javax.inject.Inject

enum class EventViewMode {
    GRID,
    LIST,
    MAP
}

data class EventsUiState(
    val events: List<Event> = emptyList(),
    val filteredEvents: List<Event> = emptyList(),
    val selectedEvent: Event? = null,
    val selectedDate: LocalDate = LocalDate.now(),
    val searchQuery: String = "",
    val dateRange: DateRange = DateRange.thisMonth(),
    val selectedCategories: Set<String> = emptySet(),
    val viewMode: EventViewMode = EventViewMode.LIST,
    val isLoading: Boolean = false,
    val isRefreshing: Boolean = false,
    val error: DataError? = null,
    val warningMessage: String? = null,
    val dataSource: DataSource = DataSource.NETWORK,
    val showFilters: Boolean = false,
    val isDemoMode: Boolean = false
)

@OptIn(FlowPreview::class)
@HiltViewModel
class EventsViewModel @Inject constructor(
    private val eventRepository: EventRepository,
    private val scheduleRepository: ScheduleRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow(EventsUiState())
    val uiState: StateFlow<EventsUiState> = _uiState.asStateFlow()

    private val _searchQuery = MutableStateFlow("")
    private var searchJob: Job? = null

    init {
        loadEvents()
        observeSearchQuery()
    }

    private fun observeSearchQuery() {
        viewModelScope.launch {
            _searchQuery
                .debounce(300)
                .distinctUntilChanged()
                .collect { query ->
                    filterEvents()
                }
        }
    }

    fun loadEvents() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null, warningMessage = null) }

            when (val result = eventRepository.getEvents(_uiState.value.dateRange)) {
                is DataState.Success -> {
                    _uiState.update {
                        it.copy(
                            events = result.data,
                            filteredEvents = result.data,
                            isLoading = false,
                            dataSource = result.source,
                            warningMessage = if (result.source == DataSource.CACHE) {
                                "You're offline. Showing cached data."
                            } else null
                        )
                    }
                }
                is DataState.Error -> {
                    val cachedData = result.cachedData as? List<Event>
                    _uiState.update {
                        it.copy(
                            events = cachedData ?: emptyList(),
                            filteredEvents = cachedData ?: emptyList(),
                            isLoading = false,
                            error = if (cachedData.isNullOrEmpty()) result.error else null,
                            warningMessage = if (!cachedData.isNullOrEmpty()) {
                                "You're offline. Showing cached data."
                            } else null
                        )
                    }
                }
                is DataState.Loading -> {
                    _uiState.update { it.copy(isLoading = true) }
                }
            }
        }
    }

    fun refresh() {
        viewModelScope.launch {
            _uiState.update { it.copy(isRefreshing = true) }
            loadEvents()
            _uiState.update { it.copy(isRefreshing = false) }
        }
    }

    fun updateSearchQuery(query: String) {
        _uiState.update { it.copy(searchQuery = query) }
        _searchQuery.value = query
    }

    fun selectDate(date: LocalDate) {
        _uiState.update { it.copy(selectedDate = date) }
        filterEvents()
    }

    fun selectEvent(event: Event?) {
        _uiState.update { it.copy(selectedEvent = event) }
    }

    fun setViewMode(mode: EventViewMode) {
        _uiState.update { it.copy(viewMode = mode) }
    }

    fun toggleFilters() {
        _uiState.update { it.copy(showFilters = !it.showFilters) }
    }

    fun setDateRange(dateRange: DateRange) {
        _uiState.update { it.copy(dateRange = dateRange) }
    }

    fun applyFilters() {
        _uiState.update { it.copy(showFilters = false) }
        loadEvents()
    }

    fun dismissWarning() {
        _uiState.update { it.copy(warningMessage = null) }
    }

    fun retry() {
        loadEvents()
    }

    suspend fun isEventScheduled(eventId: String): Boolean {
        return scheduleRepository.isScheduled(eventId)
    }

    suspend fun toggleScheduled(event: Event): Boolean {
        return scheduleRepository.toggleScheduled(event)
    }

    private fun filterEvents() {
        val state = _uiState.value
        val query = state.searchQuery.lowercase()
        val selectedDate = state.selectedDate

        val filtered = state.events.filter { event ->
            // Search filter
            val matchesSearch = query.isEmpty() ||
                    event.title.lowercase().contains(query) ||
                    event.description?.lowercase()?.contains(query) == true ||
                    event.location.displayName.lowercase().contains(query)

            // Date filter (for grid view)
            val matchesDate = state.viewMode != EventViewMode.GRID ||
                    event.startDate.toLocalDate() == selectedDate ||
                    (event.startDate.toLocalDate() <= selectedDate && event.endDate.toLocalDate() >= selectedDate)

            // Category filter
            val matchesCategory = state.selectedCategories.isEmpty() ||
                    event.categories.any { it in state.selectedCategories }

            matchesSearch && matchesDate && matchesCategory
        }

        _uiState.update { it.copy(filteredEvents = filtered) }
    }

    fun getEventsForDate(date: LocalDate): List<Event> {
        return _uiState.value.events.filter { event ->
            event.startDate.toLocalDate() == date ||
                    (event.startDate.toLocalDate() <= date && event.endDate.toLocalDate() >= date)
        }
    }

    fun hasEventsOnDate(date: LocalDate): Boolean {
        return _uiState.value.events.any { event ->
            event.startDate.toLocalDate() == date ||
                    (event.startDate.toLocalDate() <= date && event.endDate.toLocalDate() >= date)
        }
    }
}
