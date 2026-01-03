package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable

@Serializable
data class POI(
    val id: String,
    val name: String,
    val roomCode: String? = null,
    val description: String? = null,
    val type: POIType,
    val location: POILocation,
    val amenities: List<Amenity> = emptyList(),
    val isAccessible: Boolean = false
) {
    val displayTitle: String
        get() = roomCode?.let { "$name ($it)" } ?: name

    val searchableText: String
        get() = listOfNotNull(name, roomCode, description).joinToString(" ").lowercase()
}

@Serializable
data class POILocation(
    val building: Building,
    val floor: FloorLevel,
    val coordinate: Coordinate
)

@Serializable
data class Coordinate(
    val x: Double,
    val y: Double,
    val floor: Int
) {
    companion object {
        val ZERO = Coordinate(0.0, 0.0, 0)
    }
}

@Serializable
enum class POIType(
    val displayName: String,
    val iconName: String
) {
    ROOM("Meeting Room", "door_front"),
    EXHIBIT_HALL("Exhibit Hall", "domain"),
    RESTROOM("Restroom", "wc"),
    RESTROOM_ACCESSIBLE("Accessible Restroom", "accessible"),
    RESTROOM_FAMILY("Family Restroom", "family_restroom"),
    FOOD_COURT("Food Court", "restaurant"),
    RESTAURANT("Restaurant", "restaurant"),
    ATM("ATM", "atm"),
    ELEVATOR("Elevator", "elevator"),
    ESCALATOR("Escalator", "escalator"),
    STAIRS("Stairs", "stairs"),
    ENTRANCE("Entrance", "door_sliding"),
    PARKING("Parking", "local_parking"),
    EV_CHARGING("EV Charging", "ev_station"),
    FIRST_AID("First Aid", "medical_services"),
    INFORMATION("Information", "info"),
    BUSINESS_CENTER("Business Center", "print"),
    WELLNESS_ROOM("Wellness Room", "favorite");

    val category: POICategory
        get() = when (this) {
            ROOM, EXHIBIT_HALL -> POICategory.SPACES
            RESTROOM, RESTROOM_ACCESSIBLE, RESTROOM_FAMILY -> POICategory.RESTROOMS
            FOOD_COURT, RESTAURANT -> POICategory.DINING
            ATM, BUSINESS_CENTER -> POICategory.SERVICES
            ELEVATOR, ESCALATOR, STAIRS -> POICategory.NAVIGATION
            ENTRANCE, PARKING, EV_CHARGING -> POICategory.TRANSPORTATION
            FIRST_AID, INFORMATION, WELLNESS_ROOM -> POICategory.ASSISTANCE
        }
}

@Serializable
enum class POICategory(
    val displayName: String,
    val iconName: String
) {
    SPACES("Spaces", "domain"),
    RESTROOMS("Restrooms", "wc"),
    DINING("Dining", "restaurant"),
    SERVICES("Services", "work"),
    NAVIGATION("Navigation", "swap_vert"),
    TRANSPORTATION("Transportation", "directions_car"),
    ASSISTANCE("Assistance", "help")
}

@Serializable
enum class Amenity(
    val displayName: String,
    val iconName: String
) {
    WIFI("Wi-Fi", "wifi"),
    WHEELCHAIR("Wheelchair Accessible", "accessible"),
    HEARING_LOOP("Hearing Loop", "hearing"),
    BABY_CHANGING("Baby Changing", "baby_changing_station"),
    WATER_FOUNTAIN("Water Fountain", "water_drop"),
    PHONE_CHARGING("Phone Charging", "battery_charging_full")
}
