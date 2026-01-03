package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter
import java.time.format.FormatStyle

@Serializable
data class Event(
    val id: String,
    val title: String,
    val description: String? = null,
    @Serializable(with = LocalDateTimeSerializer::class)
    val startDate: LocalDateTime,
    @Serializable(with = LocalDateTimeSerializer::class)
    val endDate: LocalDateTime,
    val location: EventLocation,
    val imageUrl: String? = null,
    val websiteUrl: String? = null,
    val categories: List<String> = emptyList(),
    val isFeatured: Boolean = false
) {
    val dateRange: String
        get() {
            val formatter = DateTimeFormatter.ofLocalizedDate(FormatStyle.MEDIUM)
            return if (startDate.toLocalDate() == endDate.toLocalDate()) {
                startDate.format(formatter)
            } else {
                "${startDate.format(formatter)} - ${endDate.format(formatter)}"
            }
        }

    val timeRange: String
        get() {
            val formatter = DateTimeFormatter.ofLocalizedTime(FormatStyle.SHORT)
            return "${startDate.format(formatter)} - ${endDate.format(formatter)}"
        }
}

@Serializable
data class EventLocation(
    val building: Building,
    val roomCode: String? = null,
    val displayName: String
)

@Serializable
enum class Building(val displayName: String) {
    WEST("West Building"),
    NORTH("North Concourse"),
    SOUTH("South Concourse"),
    CAMPUS("OCCC Campus");

    val floors: List<FloorLevel>
        get() = when (this) {
            WEST -> listOf(FloorLevel.W1, FloorLevel.W2, FloorLevel.W3, FloorLevel.W4)
            NORTH -> listOf(FloorLevel.N1, FloorLevel.N2, FloorLevel.N3)
            SOUTH -> listOf(FloorLevel.S1, FloorLevel.S2)
            CAMPUS -> emptyList()
        }
}

@Serializable
enum class FloorLevel(val displayName: String) {
    N1("North Level 1"),
    N2("North Level 2"),
    N3("North Level 3"),
    S1("South Level 1"),
    S2("South Level 2"),
    W1("West Level 1"),
    W2("West Level 2"),
    W3("West Level 3"),
    W4("West Level 4");

    val building: Building
        get() = when (this) {
            N1, N2, N3 -> Building.NORTH
            S1, S2 -> Building.SOUTH
            W1, W2, W3, W4 -> Building.WEST
        }

    val shortName: String
        get() = "L${name.last()}"
}

// Custom serializer for LocalDateTime
object LocalDateTimeSerializer : kotlinx.serialization.KSerializer<LocalDateTime> {
    override val descriptor = kotlinx.serialization.descriptors.PrimitiveSerialDescriptor(
        "LocalDateTime",
        kotlinx.serialization.descriptors.PrimitiveKind.STRING
    )

    override fun serialize(encoder: kotlinx.serialization.encoding.Encoder, value: LocalDateTime) {
        encoder.encodeString(value.toString())
    }

    override fun deserialize(decoder: kotlinx.serialization.encoding.Decoder): LocalDateTime {
        return LocalDateTime.parse(decoder.decodeString())
    }
}
