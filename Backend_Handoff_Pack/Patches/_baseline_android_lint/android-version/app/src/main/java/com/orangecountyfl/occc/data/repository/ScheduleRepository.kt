package com.orangecountyfl.occc.data.repository

import com.orangecountyfl.occc.data.local.ScheduleDao
import com.orangecountyfl.occc.data.local.ScheduledItemEntity
import com.orangecountyfl.occc.domain.model.Event
import com.orangecountyfl.occc.domain.model.ScheduledItem
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton

interface ScheduleRepository {
    fun getScheduledItems(): Flow<List<ScheduledItem>>
    suspend fun addToSchedule(event: Event)
    suspend fun addToSchedule(item: ScheduledItem)
    suspend fun removeFromSchedule(id: String)
    suspend fun isScheduled(eventId: String): Boolean
    suspend fun toggleScheduled(event: Event): Boolean
}

@Singleton
class ScheduleRepositoryImpl @Inject constructor(
    private val scheduleDao: ScheduleDao
) : ScheduleRepository {

    override fun getScheduledItems(): Flow<List<ScheduledItem>> {
        return scheduleDao.getAllScheduledItems().map { entities ->
            entities.map { it.toScheduledItem() }
        }
    }

    override suspend fun addToSchedule(event: Event) {
        val item = ScheduledItemEntity(
            id = UUID.randomUUID().toString(),
            title = event.title,
            location = event.location.displayName,
            startDate = event.startDate,
            endDate = event.endDate,
            eventId = event.id,
            notes = null,
            isReminderSet = false
        )
        scheduleDao.insert(item)
    }

    override suspend fun addToSchedule(item: ScheduledItem) {
        scheduleDao.insert(item.toEntity())
    }

    override suspend fun removeFromSchedule(id: String) {
        scheduleDao.deleteById(id)
    }

    override suspend fun isScheduled(eventId: String): Boolean {
        return scheduleDao.getScheduledItemByEventId(eventId) != null
    }

    override suspend fun toggleScheduled(event: Event): Boolean {
        val existing = scheduleDao.getScheduledItemByEventId(event.id)
        return if (existing != null) {
            scheduleDao.delete(existing)
            false
        } else {
            addToSchedule(event)
            true
        }
    }

    // Mappers
    private fun ScheduledItemEntity.toScheduledItem(): ScheduledItem {
        return ScheduledItem(
            id = id,
            title = title,
            location = location,
            startDate = startDate,
            endDate = endDate,
            eventId = eventId,
            notes = notes,
            isReminderSet = isReminderSet
        )
    }

    private fun ScheduledItem.toEntity(): ScheduledItemEntity {
        return ScheduledItemEntity(
            id = id,
            title = title,
            location = location,
            startDate = startDate,
            endDate = endDate,
            eventId = eventId,
            notes = notes,
            isReminderSet = isReminderSet
        )
    }
}
