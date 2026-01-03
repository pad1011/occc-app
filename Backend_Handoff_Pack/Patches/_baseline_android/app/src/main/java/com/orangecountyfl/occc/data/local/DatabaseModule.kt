package com.orangecountyfl.occc.data.local

import android.content.Context
import androidx.room.Room
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object DatabaseModule {

    @Provides
    @Singleton
    fun provideDatabase(@ApplicationContext context: Context): OCCCDatabase {
        return Room.databaseBuilder(
            context,
            OCCCDatabase::class.java,
            "occc_database"
        )
            .fallbackToDestructiveMigration()
            .build()
    }

    @Provides
    fun provideEventDao(database: OCCCDatabase): EventDao {
        return database.eventDao()
    }

    @Provides
    fun providePOIDao(database: OCCCDatabase): POIDao {
        return database.poiDao()
    }

    @Provides
    fun provideScheduleDao(database: OCCCDatabase): ScheduleDao {
        return database.scheduleDao()
    }
}
