package com.orangecountyfl.occc.data.network

import com.orangecountyfl.occc.domain.model.*
import retrofit2.http.*

interface EventsApiService {
    @GET("plugins_events_events_by_date/find/")
    suspend fun getEvents(
        @Query("startDate") startDate: String,
        @Query("endDate") endDate: String,
        @Query("categories") categories: String? = null
    ): EventsResponseDto

    @GET("plugins_events_events/{id}")
    suspend fun getEvent(@Path("id") id: String): EventDto

    @GET("plugins_events_events/search/")
    suspend fun searchEvents(@Query("q") query: String): EventsResponseDto

    @GET("plugins_events_events/featured/")
    suspend fun getFeaturedEvents(): EventsResponseDto
}

interface OCCCApiService {
    // Authentication
    @POST("auth/login")
    suspend fun login(@Body request: LoginRequest): AuthResponse

    @POST("auth/register")
    suspend fun register(@Body request: RegisterRequest): AuthResponse

    @POST("auth/refresh")
    suspend fun refreshToken(@Body request: RefreshTokenRequest): AuthResponse

    @DELETE("auth/logout")
    suspend fun logout()

    @GET("users/me")
    suspend fun getCurrentUser(): AuthUser

    // Categories
    @GET("categories")
    suspend fun getCategories(): List<ReportCategory>

    // Device Registration
    @POST("users/me/devices")
    suspend fun registerDevice(@Body payload: DeviceRegistrationPayload): DeviceRegistrationResponse

    @PUT("users/me/devices/{deviceId}/preferences")
    suspend fun updateDevicePreferences(
        @Path("deviceId") deviceId: String,
        @Body preferences: NotificationPreferences
    ): NotificationPreferences

    @DELETE("users/me/devices/{deviceId}")
    suspend fun unregisterDevice(@Path("deviceId") deviceId: String)

    // POIs
    @GET("pois")
    suspend fun getAllPOIs(): List<POI>

    @GET("pois")
    suspend fun getPOIs(
        @Query("building") building: String? = null,
        @Query("floor") floor: String? = null,
        @Query("type") type: String? = null
    ): List<POI>

    @GET("pois/{id}")
    suspend fun getPOI(@Path("id") id: String): POI

    @GET("pois/search")
    suspend fun searchPOIs(@Query("q") query: String): List<POI>

    // Maps
    @GET("maps/campus")
    suspend fun getCampusMap(): CampusMap

    @GET("maps/floor/{building}/{floor}")
    suspend fun getFloorMap(
        @Path("building") building: String,
        @Path("floor") floor: String
    ): FloorMap

    // Navigation
    @GET("navigation/route")
    suspend fun getRoute(
        @Query("from") fromPOIId: String,
        @Query("to") toPOIId: String,
        @Query("accessible") accessible: Boolean = false
    ): Route

    // Weather
    @GET("weather")
    suspend fun getWeather(): WeatherResponse

    // Alerts
    @GET("alerts")
    suspend fun getAlerts(): List<OCCCAlert>

    // Emergency
    @GET("emergency/status")
    suspend fun getEmergencyStatus(): EmergencyStatus

    @GET("emergency/resources")
    suspend fun getEmergencyResources(): List<EmergencyResource>

    // Chat
    @POST("chat")
    suspend fun sendChatMessage(@Body request: ChatRequest): ChatResponse

    // Reports
    @POST("reports")
    suspend fun createReport(
        @Body request: ReportCreateRequest,
        @Header(RequestHeadersInterceptor.HEADER_REQUEST_ID) requestId: String
    ): ReportCreateResponse

    @Multipart
    @POST("reports/{id}/photos")
    suspend fun uploadReportPhoto(
        @Path("id") reportId: String,
        @Part photo: okhttp3.MultipartBody.Part,
        @Part("caption") caption: okhttp3.RequestBody?,
        @Header(RequestHeadersInterceptor.HEADER_REQUEST_ID) requestId: String
    ): okhttp3.ResponseBody
}

// DTOs
@kotlinx.serialization.Serializable
data class EventDto(
    val id: String,
    val title: String,
    val description: String? = null,
    val startDate: String,
    val endDate: String,
    val location: EventLocationDto,
    val imageUrl: String? = null,
    val websiteUrl: String? = null,
    val categories: List<String> = emptyList(),
    val isFeatured: Boolean = false
)

@kotlinx.serialization.Serializable
data class EventsResponseDto(
    val events: List<EventDto> = emptyList(),
    val total: Int? = null,
    val page: Int? = null,
    val perPage: Int? = null
)

@kotlinx.serialization.Serializable
data class EventLocationDto(
    val building: String,
    val roomCode: String? = null,
    val displayName: String
)

@kotlinx.serialization.Serializable
data class LoginRequest(
    val email: String? = null,
    val password: String? = null,
    val provider: String? = null,
    val idToken: String? = null,
    val platform: String = "android",
    val packageName: String? = null
)

@kotlinx.serialization.Serializable
data class RegisterRequest(
    val email: String,
    val password: String,
    val name: String? = null
)

@kotlinx.serialization.Serializable
data class RefreshTokenRequest(
    val refreshToken: String
)
