package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable
import java.time.LocalDateTime

@Serializable
data class ScheduledItem(
    val id: String,
    val title: String,
    val location: String,
    @Serializable(with = LocalDateTimeSerializer::class)
    val startDate: LocalDateTime,
    @Serializable(with = LocalDateTimeSerializer::class)
    val endDate: LocalDateTime,
    val eventId: String? = null,
    val notes: String? = null,
    val isReminderSet: Boolean = false
)

@Serializable
data class DateRange(
    @Serializable(with = LocalDateTimeSerializer::class)
    val start: LocalDateTime,
    @Serializable(with = LocalDateTimeSerializer::class)
    val end: LocalDateTime
) {
    companion object {
        fun thisWeek(): DateRange {
            val now = LocalDateTime.now()
            val startOfWeek = now.minusDays(now.dayOfWeek.value.toLong() - 1)
                .withHour(0).withMinute(0).withSecond(0)
            val endOfWeek = startOfWeek.plusDays(6)
                .withHour(23).withMinute(59).withSecond(59)
            return DateRange(startOfWeek, endOfWeek)
        }

        fun thisMonth(): DateRange {
            val now = LocalDateTime.now()
            val startOfMonth = now.withDayOfMonth(1)
                .withHour(0).withMinute(0).withSecond(0)
            val endOfMonth = now.withDayOfMonth(now.month.length(now.toLocalDate().isLeapYear))
                .withHour(23).withMinute(59).withSecond(59)
            return DateRange(startOfMonth, endOfMonth)
        }

        fun nextThreeMonths(): DateRange {
            val now = LocalDateTime.now()
            val start = now.withHour(0).withMinute(0).withSecond(0)
            val end = now.plusMonths(3).withHour(23).withMinute(59).withSecond(59)
            return DateRange(start, end)
        }
    }
}
