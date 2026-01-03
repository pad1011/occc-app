package com.orangecountyfl.occc.util

import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.CalendarContract
import dagger.hilt.android.qualifiers.ApplicationContext
import java.util.*
import javax.inject.Inject
import javax.inject.Singleton

/**
 * CalendarManager provides calendar integration functionality for the OCCC app.
 * Allows adding events to the device calendar and managing event reminders.
 */
@Singleton
class CalendarManager @Inject constructor(
    @ApplicationContext private val context: Context
) {
    /**
     * Data class representing an event to add to calendar
     */
    data class CalendarEvent(
        val title: String,
        val description: String,
        val location: String,
        val startTime: Long,
        val endTime: Long,
        val isAllDay: Boolean = false,
        val reminderMinutes: Int = 30
    )

    /**
     * Add event to calendar using an Intent (no permission required)
     * This opens the calendar app and lets the user confirm the addition
     */
    fun addEventWithIntent(event: CalendarEvent): Intent {
        return Intent(Intent.ACTION_INSERT).apply {
            data = CalendarContract.Events.CONTENT_URI
            putExtra(CalendarContract.Events.TITLE, event.title)
            putExtra(CalendarContract.Events.DESCRIPTION, event.description)
            putExtra(CalendarContract.Events.EVENT_LOCATION, event.location)
            putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, event.startTime)
            putExtra(CalendarContract.EXTRA_EVENT_END_TIME, event.endTime)
            putExtra(CalendarContract.Events.ALL_DAY, event.isAllDay)
            putExtra(CalendarContract.Events.AVAILABILITY, CalendarContract.Events.AVAILABILITY_BUSY)

            // Add reminder
            putExtra(
                CalendarContract.Reminders.MINUTES,
                event.reminderMinutes
            )
        }
    }

    /**
     * Create an Intent to view the calendar at a specific date
     */
    fun viewCalendarIntent(timeInMillis: Long): Intent {
        return Intent(Intent.ACTION_VIEW).apply {
            data = Uri.parse("content://com.android.calendar/time/$timeInMillis")
        }
    }

    /**
     * Create an Intent to view the default calendar app
     */
    fun openCalendarIntent(): Intent {
        return Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_APP_CALENDAR)
        }
    }

    /**
     * Generate a Google Calendar URL for web-based calendar addition
     */
    fun generateGoogleCalendarUrl(event: CalendarEvent): String {
        val startDate = formatDateForGoogle(event.startTime)
        val endDate = formatDateForGoogle(event.endTime)

        return buildString {
            append("https://calendar.google.com/calendar/render?action=TEMPLATE")
            append("&text=${Uri.encode(event.title)}")
            append("&dates=$startDate/$endDate")
            append("&details=${Uri.encode(event.description)}")
            append("&location=${Uri.encode(event.location)}")
            append("&sf=true")
        }
    }

    /**
     * Generate an Outlook Calendar URL for web-based calendar addition
     */
    fun generateOutlookCalendarUrl(event: CalendarEvent): String {
        val startDate = formatDateForOutlook(event.startTime)
        val endDate = formatDateForOutlook(event.endTime)

        return buildString {
            append("https://outlook.live.com/calendar/0/deeplink/compose?")
            append("subject=${Uri.encode(event.title)}")
            append("&startdt=$startDate")
            append("&enddt=$endDate")
            append("&location=${Uri.encode(event.location)}")
            append("&rru=addevent")
            append("&path=/calendar/action/compose")
            if (event.description.isNotBlank()) {
                append("&body=${Uri.encode(event.description)}")
            }
        }
    }

    /**
     * Generate an ICS file content for universal calendar sharing
     */
    fun generateICSContent(event: CalendarEvent): String {
        val startDate = formatDateForICS(event.startTime)
        val endDate = formatDateForICS(event.endTime)
        val now = formatDateForICS(System.currentTimeMillis())
        val uid = UUID.randomUUID().toString()

        return buildString {
            appendLine("BEGIN:VCALENDAR")
            appendLine("VERSION:2.0")
            appendLine("PRODID:-//OCCC//OCCC App//EN")
            appendLine("CALSCALE:GREGORIAN")
            appendLine("METHOD:PUBLISH")
            appendLine("BEGIN:VEVENT")
            appendLine("UID:$uid")
            appendLine("DTSTAMP:$now")
            appendLine("DTSTART:$startDate")
            appendLine("DTEND:$endDate")
            appendLine("SUMMARY:${escapeICS(event.title)}")
            appendLine("DESCRIPTION:${escapeICS(event.description)}")
            appendLine("LOCATION:${escapeICS(event.location)}")
            appendLine("BEGIN:VALARM")
            appendLine("TRIGGER:-PT${event.reminderMinutes}M")
            appendLine("ACTION:DISPLAY")
            appendLine("DESCRIPTION:Reminder")
            appendLine("END:VALARM")
            appendLine("END:VEVENT")
            appendLine("END:VCALENDAR")
        }
    }

    /**
     * Create a share intent for calendar event
     */
    fun shareEventIntent(event: CalendarEvent): Intent {
        val shareText = buildString {
            appendLine(event.title)
            appendLine()
            appendLine("Date: ${formatDateForDisplay(event.startTime)} - ${formatDateForDisplay(event.endTime)}")
            appendLine("Location: ${event.location}")
            appendLine()
            appendLine(event.description)
            appendLine()
            appendLine("Add to Google Calendar:")
            appendLine(generateGoogleCalendarUrl(event))
        }

        return Intent.createChooser(
            Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_SUBJECT, event.title)
                putExtra(Intent.EXTRA_TEXT, shareText)
            },
            "Share Event"
        )
    }

    private fun formatDateForGoogle(timeInMillis: Long): String {
        val calendar = Calendar.getInstance().apply {
            this.timeInMillis = timeInMillis
        }
        return String.format(
            "%04d%02d%02dT%02d%02d%02dZ",
            calendar.get(Calendar.YEAR),
            calendar.get(Calendar.MONTH) + 1,
            calendar.get(Calendar.DAY_OF_MONTH),
            calendar.get(Calendar.HOUR_OF_DAY),
            calendar.get(Calendar.MINUTE),
            calendar.get(Calendar.SECOND)
        )
    }

    private fun formatDateForICS(timeInMillis: Long): String {
        val calendar = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            this.timeInMillis = timeInMillis
        }
        return String.format(
            "%04d%02d%02dT%02d%02d%02dZ",
            calendar.get(Calendar.YEAR),
            calendar.get(Calendar.MONTH) + 1,
            calendar.get(Calendar.DAY_OF_MONTH),
            calendar.get(Calendar.HOUR_OF_DAY),
            calendar.get(Calendar.MINUTE),
            calendar.get(Calendar.SECOND)
        )
    }

    private fun formatDateForOutlook(timeInMillis: Long): String {
        val calendar = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
            this.timeInMillis = timeInMillis
        }
        return String.format(
            "%04d-%02d-%02dT%02d:%02d:%02dZ",
            calendar.get(Calendar.YEAR),
            calendar.get(Calendar.MONTH) + 1,
            calendar.get(Calendar.DAY_OF_MONTH),
            calendar.get(Calendar.HOUR_OF_DAY),
            calendar.get(Calendar.MINUTE),
            calendar.get(Calendar.SECOND)
        )
    }

    private fun formatDateForDisplay(timeInMillis: Long): String {
        val calendar = Calendar.getInstance().apply {
            this.timeInMillis = timeInMillis
        }
        val months = arrayOf(
            "Jan", "Feb", "Mar", "Apr", "May", "Jun",
            "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
        )
        val month = months[calendar.get(Calendar.MONTH)]
        val day = calendar.get(Calendar.DAY_OF_MONTH)
        val year = calendar.get(Calendar.YEAR)
        val hour = calendar.get(Calendar.HOUR)
        val minute = calendar.get(Calendar.MINUTE)
        val amPm = if (calendar.get(Calendar.AM_PM) == Calendar.AM) "AM" else "PM"
        val displayHour = if (hour == 0) 12 else hour

        return "$month $day, $year at ${String.format("%d:%02d %s", displayHour, minute, amPm)}"
    }

    private fun escapeICS(text: String): String {
        return text
            .replace("\\", "\\\\")
            .replace(",", "\\,")
            .replace(";", "\\;")
            .replace("\n", "\\n")
    }
}
