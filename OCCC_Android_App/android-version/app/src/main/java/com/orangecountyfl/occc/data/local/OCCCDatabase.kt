package com.orangecountyfl.occc.data.local

import androidx.room.*
import com.orangecountyfl.occc.domain.model.Building
import com.orangecountyfl.occc.domain.model.FloorLevel
import kotlinx.coroutines.flow.Flow
import java.time.LocalDateTime

@Database(
    entities = [
        CachedEvent::class,
        CachedPOI::class,
        ScheduledItemEntity::class
    ],
    version = 1,
    exportSchema = false
)
@TypeConverters(Converters::class)
abstract class OCCCDatabase : RoomDatabase() {
    abstract fun eventDao(): EventDao
    abstract fun poiDao(): POIDao
    abstract fun scheduleDao(): ScheduleDao
}

// Type Converters
class Converters {
    @TypeConverter
    fun fromLocalDateTime(value: LocalDateTime?): String? {
        return value?.toString()
    }

    @TypeConverter
    fun toLocalDateTime(value: String?): LocalDateTime? {
        return value?.let { LocalDateTime.parse(it) }
    }

    @TypeConverter
    fun fromStringList(value: List<String>): String {
        return value.joinToString(",")
    }

    @TypeConverter
    fun toStringList(value: String): List<String> {
        return if (value.isEmpty()) emptyList() else value.split(",")
    }

    @TypeConverter
    fun fromBuilding(value: Building): String {
        return value.name
    }

    @TypeConverter
    fun toBuilding(value: String): Building {
        return Building.valueOf(value)
    }

    @TypeConverter
    fun fromFloorLevel(value: FloorLevel): String {
        return value.name
    }

    @TypeConverter
    fun toFloorLevel(value: String): FloorLevel {
        return FloorLevel.valueOf(value)
    }
}

// Entities
@Entity(tableName = "cached_events")
data class CachedEvent(
    @PrimaryKey val id: String,
    val title: String,
    val description: String?,
    val startDate: LocalDateTime,
    val endDate: LocalDateTime,
    val building: Building,
    val roomCode: String?,
    val locationDisplayName: String,
    val imageUrl: String?,
    val websiteUrl: String?,
    val categories: List<String>,
    val isFeatured: Boolean,
    val lastSyncedAt: LocalDateTime = LocalDateTime.now()
)

@Entity(tableName = "cached_pois")
data class CachedPOI(
    @PrimaryKey val id: String,
    val name: String,
    val roomCode: String?,
    val description: String?,
    val type: String,
    val building: Building,
    val floor: FloorLevel,
    val coordinateX: Double,
    val coordinateY: Double,
    val coordinateFloor: Int,
    val amenities: List<String>,
    val isAccessible: Boolean,
    val lastSyncedAt: LocalDateTime = LocalDateTime.now()
)

@Entity(tableName = "scheduled_items")
data class ScheduledItemEntity(
    @PrimaryKey val id: String,
    val title: String,
    val location: String,
    val startDate: LocalDateTime,
    val endDate: LocalDateTime,
    val eventId: String?,
    val notes: String?,
    val isReminderSet: Boolean
)

// DAOs
@Dao
interface EventDao {
    @Query("SELECT * FROM cached_events ORDER BY startDate ASC")
    fun getAllEvents(): Flow<List<CachedEvent>>

    @Query("SELECT * FROM cached_events WHERE startDate >= :start AND startDate <= :end ORDER BY startDate ASC")
    fun getEventsByDateRange(start: LocalDateTime, end: LocalDateTime): Flow<List<CachedEvent>>

    @Query("SELECT * FROM cached_events WHERE id = :id")
    suspend fun getEventById(id: String): CachedEvent?

    @Query("SELECT * FROM cached_events WHERE isFeatured = 1 ORDER BY startDate ASC")
    fun getFeaturedEvents(): Flow<List<CachedEvent>>

    @Query("SELECT * FROM cached_events WHERE title LIKE '%' || :query || '%' OR description LIKE '%' || :query || '%'")
    fun searchEvents(query: String): Flow<List<CachedEvent>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(events: List<CachedEvent>)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insert(event: CachedEvent)

    @Delete
    suspend fun delete(event: CachedEvent)

    @Query("DELETE FROM cached_events")
    suspend fun deleteAll()

    @Query("DELETE FROM cached_events WHERE lastSyncedAt < :cutoffDate")
    suspend fun deleteOldEvents(cutoffDate: LocalDateTime)
}

@Dao
interface POIDao {
    @Query("SELECT * FROM cached_pois")
    fun getAllPOIs(): Flow<List<CachedPOI>>

    @Query("SELECT * FROM cached_pois WHERE building = :building")
    fun getPOIsByBuilding(building: Building): Flow<List<CachedPOI>>

    @Query("SELECT * FROM cached_pois WHERE building = :building AND floor = :floor")
    fun getPOIsByBuildingAndFloor(building: Building, floor: FloorLevel): Flow<List<CachedPOI>>

    @Query("SELECT * FROM cached_pois WHERE type = :type")
    fun getPOIsByType(type: String): Flow<List<CachedPOI>>

    @Query("SELECT * FROM cached_pois WHERE id = :id")
    suspend fun getPOIById(id: String): CachedPOI?

    @Query("SELECT * FROM cached_pois WHERE name LIKE '%' || :query || '%' OR roomCode LIKE '%' || :query || '%'")
    fun searchPOIs(query: String): Flow<List<CachedPOI>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(pois: List<CachedPOI>)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insert(poi: CachedPOI)

    @Delete
    suspend fun delete(poi: CachedPOI)

    @Query("DELETE FROM cached_pois")
    suspend fun deleteAll()
}

@Dao
interface ScheduleDao {
    @Query("SELECT * FROM scheduled_items ORDER BY startDate ASC")
    fun getAllScheduledItems(): Flow<List<ScheduledItemEntity>>

    @Query("SELECT * FROM scheduled_items WHERE id = :id")
    suspend fun getScheduledItemById(id: String): ScheduledItemEntity?

    @Query("SELECT * FROM scheduled_items WHERE eventId = :eventId")
    suspend fun getScheduledItemByEventId(eventId: String): ScheduledItemEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insert(item: ScheduledItemEntity)

    @Delete
    suspend fun delete(item: ScheduledItemEntity)

    @Query("DELETE FROM scheduled_items WHERE id = :id")
    suspend fun deleteById(id: String)

    @Query("DELETE FROM scheduled_items")
    suspend fun deleteAll()
}
