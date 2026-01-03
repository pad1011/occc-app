package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable

@Serializable
data class CampusMap(
    val bounds: MapBounds,
    val buildings: List<BuildingOutline> = emptyList(),
    val roads: List<Road> = emptyList(),
    val parkingLots: List<ParkingLot> = emptyList(),
    val outdoorPOIs: List<POI> = emptyList()
)

@Serializable
data class FloorMap(
    val id: String,
    val building: Building,
    val floor: FloorLevel,
    val bounds: MapBounds,
    val rooms: List<Room> = emptyList(),
    val hallways: List<Hallway> = emptyList(),
    val pois: List<POI> = emptyList(),
    val navigationNodes: List<NavigationNode> = emptyList(),
    val navigationEdges: List<NavigationEdge> = emptyList()
)

@Serializable
data class MapBounds(
    val minX: Double,
    val minY: Double,
    val maxX: Double,
    val maxY: Double
) {
    val width: Double get() = maxX - minX
    val height: Double get() = maxY - minY
}

@Serializable
data class BuildingOutline(
    val building: Building,
    val polygon: List<Coordinate>,
    val entrances: List<Coordinate>
)

@Serializable
data class Room(
    val id: String,
    val name: String,
    val polygon: List<Coordinate>,
    val center: Coordinate
)

@Serializable
data class Hallway(
    val id: String,
    val polygon: List<Coordinate>
)

@Serializable
data class Road(
    val id: String,
    val name: String,
    val path: List<Coordinate>
)

@Serializable
data class ParkingLot(
    val id: String,
    val name: String,
    val polygon: List<Coordinate>,
    val capacity: Int,
    val type: ParkingType
)

@Serializable
enum class ParkingType {
    GENERAL,
    VIP,
    ACCESSIBLE,
    EV_CHARGING
}

@Serializable
data class NavigationNode(
    val id: String,
    val coordinate: Coordinate,
    val type: NodeType
)

@Serializable
enum class NodeType {
    HALLWAY,
    INTERSECTION,
    ENTRANCE,
    ELEVATOR,
    STAIRS,
    ESCALATOR,
    DESTINATION
}

@Serializable
data class NavigationEdge(
    val fromNodeId: String,
    val toNodeId: String,
    val distance: Double,
    val isAccessible: Boolean
)

@Serializable
data class IndoorLocation(
    val coordinate: Coordinate,
    val floor: FloorLevel,
    val accuracy: Double,
    val heading: Double? = null
)

enum class LocationAuthorizationStatus {
    NOT_DETERMINED,
    RESTRICTED,
    DENIED,
    AUTHORIZED_WHEN_IN_USE,
    AUTHORIZED_ALWAYS
}
