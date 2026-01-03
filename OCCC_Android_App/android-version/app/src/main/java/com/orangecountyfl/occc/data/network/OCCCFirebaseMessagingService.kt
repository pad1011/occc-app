package com.orangecountyfl.occc.data.network

import android.app.PendingIntent
import android.content.Intent
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import com.orangecountyfl.occc.MainActivity
import com.orangecountyfl.occc.OCCCApplication
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.data.local.TokenManager
import com.orangecountyfl.occc.data.repository.AuthRepository
import dagger.hilt.android.AndroidEntryPoint
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import javax.inject.Inject

@AndroidEntryPoint
class OCCCFirebaseMessagingService : FirebaseMessagingService() {

    @Inject
    lateinit var tokenManager: TokenManager

    @Inject
    lateinit var authRepository: AuthRepository

    private val serviceScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    companion object {
        private const val TAG = "OCCCFirebaseMsgService"
        private const val NOTIFICATION_ID_BASE = 1000

        // Notification data keys
        private const val KEY_TYPE = "type"
        private const val KEY_TITLE = "title"
        private const val KEY_BODY = "body"
        private const val KEY_EVENT_ID = "eventId"
        private const val KEY_ALERT_ID = "alertId"
        private const val KEY_DEEP_LINK = "deepLink"
    }

    override fun onNewToken(token: String) {
        super.onNewToken(token)
        Log.d(TAG, "FCM token refreshed")

        serviceScope.launch {
            try {
                tokenManager.saveFCMToken(token)
                // Register with backend if user is authenticated
                authRepository.registerDeviceToken(token)
            } catch (e: Exception) {
                Log.e(TAG, "Failed to register new FCM token", e)
            }
        }
    }

    override fun onMessageReceived(remoteMessage: RemoteMessage) {
        super.onMessageReceived(remoteMessage)
        Log.d(TAG, "Message received from: ${remoteMessage.from}")

        // Check if message contains a data payload
        if (remoteMessage.data.isNotEmpty()) {
            handleDataMessage(remoteMessage.data)
        }

        // Check if message contains a notification payload
        remoteMessage.notification?.let { notification ->
            showNotification(
                title = notification.title ?: "OCCC",
                body = notification.body ?: "",
                data = remoteMessage.data
            )
        }
    }

    private fun handleDataMessage(data: Map<String, String>) {
        val type = data[KEY_TYPE] ?: return

        when (type) {
            "event_update" -> handleEventUpdate(data)
            "alert" -> handleAlert(data)
            "reminder" -> handleReminder(data)
            else -> {
                // Generic notification
                val title = data[KEY_TITLE] ?: "OCCC"
                val body = data[KEY_BODY] ?: ""
                showNotification(title, body, data)
            }
        }
    }

    private fun handleEventUpdate(data: Map<String, String>) {
        val eventId = data[KEY_EVENT_ID] ?: return
        val title = data[KEY_TITLE] ?: "Event Update"
        val body = data[KEY_BODY] ?: "An event has been updated"

        showNotification(
            title = title,
            body = body,
            data = data,
            channelId = OCCCApplication.CHANNEL_ID_EVENTS
        )
    }

    private fun handleAlert(data: Map<String, String>) {
        val title = data[KEY_TITLE] ?: "Alert"
        val body = data[KEY_BODY] ?: ""

        showNotification(
            title = title,
            body = body,
            data = data,
            channelId = OCCCApplication.CHANNEL_ID_ALERTS,
            priority = NotificationCompat.PRIORITY_HIGH
        )
    }

    private fun handleReminder(data: Map<String, String>) {
        val title = data[KEY_TITLE] ?: "Reminder"
        val body = data[KEY_BODY] ?: ""

        showNotification(
            title = title,
            body = body,
            data = data,
            channelId = OCCCApplication.CHANNEL_ID_REMINDERS
        )
    }

    private fun showNotification(
        title: String,
        body: String,
        data: Map<String, String>,
        channelId: String = OCCCApplication.CHANNEL_ID_EVENTS,
        priority: Int = NotificationCompat.PRIORITY_DEFAULT
    ) {
        val intent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP

            // Add deep link if present
            data[KEY_DEEP_LINK]?.let { deepLink ->
                putExtra("deep_link", deepLink)
            }

            // Add event ID if present
            data[KEY_EVENT_ID]?.let { eventId ->
                putExtra("event_id", eventId)
            }

            // Add alert ID if present
            data[KEY_ALERT_ID]?.let { alertId ->
                putExtra("alert_id", alertId)
            }
        }

        val pendingIntent = PendingIntent.getActivity(
            this,
            System.currentTimeMillis().toInt(),
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )

        val notification = NotificationCompat.Builder(this, channelId)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(priority)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .build()

        try {
            val notificationManager = NotificationManagerCompat.from(this)
            val notificationId = NOTIFICATION_ID_BASE + System.currentTimeMillis().toInt()
            notificationManager.notify(notificationId, notification)
        } catch (e: SecurityException) {
            Log.e(TAG, "Notification permission not granted", e)
        }
    }
}
