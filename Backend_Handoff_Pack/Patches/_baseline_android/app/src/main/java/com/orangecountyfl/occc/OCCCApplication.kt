package com.orangecountyfl.occc

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import dagger.hilt.android.HiltAndroidApp

@HiltAndroidApp
class OCCCApplication : Application() {

    companion object {
        const val CHANNEL_ID_EVENTS = "occc_events"
        const val CHANNEL_ID_ALERTS = "occc_alerts"
        const val CHANNEL_ID_REMINDERS = "occc_reminders"
    }

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = getSystemService(NotificationManager::class.java)

            // Events channel
            val eventsChannel = NotificationChannel(
                CHANNEL_ID_EVENTS,
                "Event Updates",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Notifications about upcoming events and schedule changes"
                enableVibration(true)
            }

            // Alerts channel
            val alertsChannel = NotificationChannel(
                CHANNEL_ID_ALERTS,
                "Important Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Emergency alerts and important announcements"
                enableVibration(true)
                enableLights(true)
            }

            // Reminders channel
            val remindersChannel = NotificationChannel(
                CHANNEL_ID_REMINDERS,
                "Reminders",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Reminders for events on your schedule"
                enableVibration(true)
            }

            notificationManager.createNotificationChannels(
                listOf(eventsChannel, alertsChannel, remindersChannel)
            )
        }
    }
}
