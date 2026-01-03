package com.orangecountyfl.occc.domain.model

import kotlinx.serialization.Serializable

@Serializable
data class Route(
    val id: String,
    val origin: POI,
    val destination: POI,
    val steps: List<RouteStep>,
    val totalDistance: Double,
    val estimatedTime: Int, // in seconds
    val isAccessible: Boolean
)

@Serializable
data class RouteStep(
    val instruction: String,
    val distance: Double,
    val duration: Int, // in seconds
    val coordinate: Coordinate,
    val floor: FloorLevel,
    val action: RouteAction
)

@Serializable
enum class RouteAction {
    WALK,
    TURN_LEFT,
    TURN_RIGHT,
    GO_STRAIGHT,
    TAKE_ELEVATOR,
    TAKE_STAIRS,
    TAKE_ESCALATOR,
    ARRIVE
}
