package com.orangecountyfl.occc.data

import com.orangecountyfl.occc.domain.model.*
import java.time.LocalDateTime

/**
 * Provides demo/mock data for the app when the API is unavailable.
 * This allows the app to function in demo mode without a backend connection.
 */
object DemoDataProvider {

    fun getDemoEvents(): List<Event> {
        val now = LocalDateTime.now()
        return listOf(
            Event(
                id = "demo-1",
                title = "Orlando Tech Conference 2025",
                description = "Join us for the largest technology conference in Central Florida featuring keynote speakers, workshops, and networking opportunities.",
                startDate = now.plusDays(2).withHour(9).withMinute(0),
                endDate = now.plusDays(2).withHour(17).withMinute(0),
                location = EventLocation(
                    building = Building.WEST,
                    roomCode = "W311",
                    displayName = "West Hall W311"
                ),
                imageUrl = null,
                websiteUrl = "https://occc.net",
                categories = listOf("Technology", "Conference"),
                isFeatured = true
            ),
            Event(
                id = "demo-2",
                title = "International Food & Wine Festival",
                description = "Experience culinary delights from around the world with live cooking demonstrations, tastings, and celebrity chef appearances.",
                startDate = now.plusDays(5).withHour(11).withMinute(0),
                endDate = now.plusDays(7).withHour(21).withMinute(0),
                location = EventLocation(
                    building = Building.SOUTH,
                    roomCode = null,
                    displayName = "South Exhibit Hall"
                ),
                imageUrl = null,
                websiteUrl = "https://occc.net",
                categories = listOf("Food", "Festival"),
                isFeatured = true
            ),
            Event(
                id = "demo-3",
                title = "Healthcare Innovation Summit",
                description = "Leading healthcare professionals discuss the future of medicine, digital health, and patient care innovations.",
                startDate = now.plusDays(10).withHour(8).withMinute(30),
                endDate = now.plusDays(11).withHour(16).withMinute(0),
                location = EventLocation(
                    building = Building.WEST,
                    roomCode = "W230",
                    displayName = "West Hall W230"
                ),
                imageUrl = null,
                websiteUrl = "https://occc.net",
                categories = listOf("Healthcare", "Summit"),
                isFeatured = true
            ),
            Event(
                id = "demo-4",
                title = "Comic & Pop Culture Expo",
                description = "Celebrate your favorite comics, movies, TV shows, and games with celebrity guests, cosplay contests, and exclusive merchandise.",
                startDate = now.plusDays(14).withHour(10).withMinute(0),
                endDate = now.plusDays(16).withHour(18).withMinute(0),
                location = EventLocation(
                    building = Building.WEST,
                    roomCode = null,
                    displayName = "West Concourse"
                ),
                imageUrl = null,
                websiteUrl = "https://occc.net",
                categories = listOf("Entertainment", "Expo"),
                isFeatured = false
            ),
            Event(
                id = "demo-5",
                title = "Business Leadership Forum",
                description = "Connect with industry leaders and entrepreneurs at this premier business networking event.",
                startDate = now.plusDays(7).withHour(7).withMinute(30),
                endDate = now.plusDays(7).withHour(15).withMinute(0),
                location = EventLocation(
                    building = Building.WEST,
                    roomCode = "W304",
                    displayName = "West Hall W304"
                ),
                imageUrl = null,
                websiteUrl = "https://occc.net",
                categories = listOf("Business", "Networking"),
                isFeatured = false
            ),
            Event(
                id = "demo-6",
                title = "Wedding & Bridal Showcase",
                description = "Plan your perfect wedding with over 200 vendors featuring the latest trends in bridal fashion, decor, and catering.",
                startDate = now.plusDays(21).withHour(10).withMinute(0),
                endDate = now.plusDays(21).withHour(17).withMinute(0),
                location = EventLocation(
                    building = Building.SOUTH,
                    roomCode = null,
                    displayName = "South Exhibit Hall"
                ),
                imageUrl = null,
                websiteUrl = "https://occc.net",
                categories = listOf("Wedding", "Showcase"),
                isFeatured = false
            ),
            Event(
                id = "demo-7",
                title = "Auto Show & Car Expo",
                description = "See the latest automotive innovations, concept cars, and classic automobiles all under one roof.",
                startDate = now.plusDays(28).withHour(9).withMinute(0),
                endDate = now.plusDays(30).withHour(18).withMinute(0),
                location = EventLocation(
                    building = Building.NORTH,
                    roomCode = null,
                    displayName = "North Exhibit Hall"
                ),
                imageUrl = null,
                websiteUrl = "https://occc.net",
                categories = listOf("Automotive", "Expo"),
                isFeatured = true
            ),
            Event(
                id = "demo-8",
                title = "Education & Career Fair",
                description = "Explore career opportunities and educational programs with representatives from top companies and universities.",
                startDate = now.plusDays(3).withHour(10).withMinute(0),
                endDate = now.plusDays(3).withHour(16).withMinute(0),
                location = EventLocation(
                    building = Building.WEST,
                    roomCode = "W340",
                    displayName = "West Hall W340"
                ),
                imageUrl = null,
                websiteUrl = "https://occc.net",
                categories = listOf("Education", "Career"),
                isFeatured = false
            )
        )
    }

    fun getFeaturedDemoEvents(): List<Event> {
        return getDemoEvents().filter { it.isFeatured }
    }

    fun getDemoEvent(id: String): Event? {
        return getDemoEvents().find { it.id == id }
    }

    fun searchDemoEvents(query: String): List<Event> {
        val lowercaseQuery = query.lowercase()
        return getDemoEvents().filter { event ->
            event.title.lowercase().contains(lowercaseQuery) ||
            event.description?.lowercase()?.contains(lowercaseQuery) == true ||
            event.categories.any { it.lowercase().contains(lowercaseQuery) }
        }
    }

    fun getDemoAlerts(): List<OCCCAlert> {
        val now = LocalDateTime.now()
        return listOf(
            OCCCAlert(
                id = "demo-alert-1",
                title = "Welcome to OCCC",
                message = "You are viewing demo data. Connect to the network for live event information.",
                type = AlertType.INFO,
                priority = AlertPriority.LOW,
                createdAt = now,
                expiresAt = now.plusDays(30)
            )
        )
    }
}
