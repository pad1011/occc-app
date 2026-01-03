package com.orangecountyfl.occc.data.repository

import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.DemoDataProvider
import com.orangecountyfl.occc.data.local.CachedEvent
import com.orangecountyfl.occc.data.local.EventDao
import com.orangecountyfl.occc.data.network.*
import com.orangecountyfl.occc.domain.model.*
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter
import javax.inject.Inject
import javax.inject.Singleton

interface EventRepository {
    suspend fun getEvents(dateRange: DateRange, categories: List<String>? = null): DataState<List<Event>>
    suspend fun getEvent(id: String): DataState<Event>
    suspend fun searchEvents(query: String): DataState<List<Event>>
    suspend fun getFeaturedEvents(): DataState<List<Event>>
    fun getCachedEvents(): Flow<List<Event>>
}

@Singleton
class EventRepositoryImpl @Inject constructor(
    private val eventsApiService: EventsApiService,
    private val eventDao: EventDao,
    private val networkMonitor: NetworkMonitor
) : EventRepository {

    private val dateFormatter = DateTimeFormatter.ISO_DATE_TIME

    override suspend fun getEvents(dateRange: DateRange, categories: List<String>?): DataState<List<Event>> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                // Return cached data if offline
                val cachedEvents = eventDao.getEventsByDateRange(dateRange.start, dateRange.end).first()
                if (cachedEvents.isNotEmpty()) {
                    DataState.Success(cachedEvents.map { it.toEvent() }, DataSource.CACHE)
                } else {
                    DataState.Error(DataError.Offline(false))
                }
            } else {
                val response = eventsApiService.getEvents(
                    startDate = dateRange.start.format(dateFormatter),
                    endDate = dateRange.end.format(dateFormatter),
                    categories = categories?.joinToString(",")
                )
                val events = response.events.map { it.toEvent() }

                // Cache the events
                eventDao.insertAll(events.map { it.toCachedEvent() })

                DataState.Success(events, DataSource.NETWORK)
            }
        } catch (e: Exception) {
            handleError(
                e = e,
                getCached = { eventDao.getEventsByDateRange(dateRange.start, dateRange.end).first().map { it.toEvent() } },
                getDemoData = { DemoDataProvider.getDemoEvents().filter {
                    it.startDate >= dateRange.start && it.startDate <= dateRange.end
                }}
            )
        }
    }

    override suspend fun getEvent(id: String): DataState<Event> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                val cached = eventDao.getEventById(id)
                if (cached != null) {
                    DataState.Success(cached.toEvent(), DataSource.CACHE)
                } else if (BuildConfig.DEMO_MODE) {
                    val demoEvent = DemoDataProvider.getDemoEvent(id)
                    if (demoEvent != null) {
                        DataState.Success(demoEvent, DataSource.CACHE)
                    } else {
                        DataState.Error(DataError.Offline(false))
                    }
                } else {
                    DataState.Error(DataError.Offline(false))
                }
            } else {
                val response = eventsApiService.getEvent(id)
                val event = response.toEvent()
                eventDao.insert(event.toCachedEvent())
                DataState.Success(event, DataSource.NETWORK)
            }
        } catch (e: Exception) {
            val cached = eventDao.getEventById(id)?.toEvent()
            val error = ErrorMapper.from(e)
            if (cached != null) {
                DataState.Error(error, cached)
            } else if (BuildConfig.DEMO_MODE) {
                val demoEvent = DemoDataProvider.getDemoEvent(id)
                if (demoEvent != null) {
                    DataState.Success(demoEvent, DataSource.CACHE)
                } else {
                    DataState.Error(error)
                }
            } else {
                DataState.Error(error)
            }
        }
    }

    override suspend fun searchEvents(query: String): DataState<List<Event>> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                val cached = eventDao.searchEvents(query).first()
                if (cached.isNotEmpty()) {
                    DataState.Success(cached.map { it.toEvent() }, DataSource.CACHE)
                } else if (BuildConfig.DEMO_MODE) {
                    DataState.Success(DemoDataProvider.searchDemoEvents(query), DataSource.CACHE)
                } else {
                    DataState.Success(cached.map { it.toEvent() }, DataSource.CACHE)
                }
            } else {
                val response = eventsApiService.searchEvents(query)
                DataState.Success(response.events.map { it.toEvent() }, DataSource.NETWORK)
            }
        } catch (e: Exception) {
            handleError(
                e = e,
                getCached = { eventDao.searchEvents(query).first().map { it.toEvent() } },
                getDemoData = { DemoDataProvider.searchDemoEvents(query) }
            )
        }
    }

    override suspend fun getFeaturedEvents(): DataState<List<Event>> {
        return try {
            if (!networkMonitor.isCurrentlyOnline()) {
                val cached = eventDao.getFeaturedEvents().first()
                if (cached.isNotEmpty()) {
                    DataState.Success(cached.map { it.toEvent() }, DataSource.CACHE)
                } else if (BuildConfig.DEMO_MODE) {
                    DataState.Success(DemoDataProvider.getFeaturedDemoEvents(), DataSource.CACHE)
                } else {
                    DataState.Success(cached.map { it.toEvent() }, DataSource.CACHE)
                }
            } else {
                val response = eventsApiService.getFeaturedEvents()
                val events = response.events.map { it.toEvent() }
                eventDao.insertAll(events.map { it.toCachedEvent() })
                DataState.Success(events, DataSource.NETWORK)
            }
        } catch (e: Exception) {
            handleError(
                e = e,
                getCached = { eventDao.getFeaturedEvents().first().map { it.toEvent() } },
                getDemoData = { DemoDataProvider.getFeaturedDemoEvents() }
            )
        }
    }

    override fun getCachedEvents(): Flow<List<Event>> {
        return eventDao.getAllEvents().map { events ->
            events.map { it.toEvent() }
        }
    }

    private suspend fun handleError(
        e: Exception,
        getCached: suspend () -> List<Event>,
        getDemoData: () -> List<Event>
    ): DataState<List<Event>> {
        val cached = try { getCached() } catch (_: Exception) { emptyList() }
        val error = ErrorMapper.from(e)

        // Return cached data if available
        if (cached.isNotEmpty()) {
            return DataState.Error(error, cached)
        }

        // Fall back to demo data in debug/demo mode
        if (BuildConfig.DEMO_MODE) {
            val demoData = getDemoData()
            if (demoData.isNotEmpty()) {
                return DataState.Success(demoData, DataSource.CACHE)
            }
        }

        return DataState.Error(error)
    }

    // Mappers
    private fun EventDto.toEvent(): Event {
        return Event(
            id = id,
            title = title,
            description = description,
            startDate = LocalDateTime.parse(startDate),
            endDate = LocalDateTime.parse(endDate),
            location = EventLocation(
                building = Building.valueOf(location.building.uppercase()),
                roomCode = location.roomCode,
                displayName = location.displayName
            ),
            imageUrl = imageUrl,
            websiteUrl = websiteUrl,
            categories = categories,
            isFeatured = isFeatured
        )
    }

    private fun Event.toCachedEvent(): CachedEvent {
        return CachedEvent(
            id = id,
            title = title,
            description = description,
            startDate = startDate,
            endDate = endDate,
            building = location.building,
            roomCode = location.roomCode,
            locationDisplayName = location.displayName,
            imageUrl = imageUrl,
            websiteUrl = websiteUrl,
            categories = categories,
            isFeatured = isFeatured
        )
    }

    private fun CachedEvent.toEvent(): Event {
        return Event(
            id = id,
            title = title,
            description = description,
            startDate = startDate,
            endDate = endDate,
            location = EventLocation(
                building = building,
                roomCode = roomCode,
                displayName = locationDisplayName
            ),
            imageUrl = imageUrl,
            websiteUrl = websiteUrl,
            categories = categories,
            isFeatured = isFeatured
        )
    }
}
