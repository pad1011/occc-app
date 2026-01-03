import SwiftUI
import SwiftData

// MARK: - Cached Event Model
/// SwiftData model for offline event storage
@available(iOS 17, *)
@Model
final class CachedEvent {
    @Attribute(.unique) var id: String
    var title: String
    var eventDescription: String?
    var startDate: Date
    var endDate: Date
    var locationName: String
    var locationRoomCode: String?
    var locationBuilding: String?
    var locationFloor: String?
    var categoryName: String
    var categoryIcon: String
    var websiteURL: String?
    var imageURL: String?
    var isFeatured: Bool
    var lastUpdated: Date
    var isFavorite: Bool

    init(
        id: String,
        title: String,
        eventDescription: String? = nil,
        startDate: Date,
        endDate: Date,
        locationName: String,
        locationRoomCode: String? = nil,
        locationBuilding: String? = nil,
        locationFloor: String? = nil,
        categoryName: String,
        categoryIcon: String,
        websiteURL: String? = nil,
        imageURL: String? = nil,
        isFeatured: Bool = false,
        lastUpdated: Date = Date(),
        isFavorite: Bool = false
    ) {
        self.id = id
        self.title = title
        self.eventDescription = eventDescription
        self.startDate = startDate
        self.endDate = endDate
        self.locationName = locationName
        self.locationRoomCode = locationRoomCode
        self.locationBuilding = locationBuilding
        self.locationFloor = locationFloor
        self.categoryName = categoryName
        self.categoryIcon = categoryIcon
        self.websiteURL = websiteURL
        self.imageURL = imageURL
        self.isFeatured = isFeatured
        self.lastUpdated = lastUpdated
        self.isFavorite = isFavorite
    }
}

// MARK: - Cached POI Model
/// SwiftData model for offline Point of Interest storage
@available(iOS 17, *)
@Model
final class CachedPOI {
    @Attribute(.unique) var id: String
    var name: String
    var poiDescription: String?
    var building: String
    var floor: String
    var roomCode: String?
    var categoryName: String
    var categoryIcon: String
    var latitude: Double?
    var longitude: Double?
    var lastUpdated: Date

    init(
        id: String,
        name: String,
        poiDescription: String? = nil,
        building: String,
        floor: String,
        roomCode: String? = nil,
        categoryName: String,
        categoryIcon: String,
        latitude: Double? = nil,
        longitude: Double? = nil,
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.poiDescription = poiDescription
        self.building = building
        self.floor = floor
        self.roomCode = roomCode
        self.categoryName = categoryName
        self.categoryIcon = categoryIcon
        self.latitude = latitude
        self.longitude = longitude
        self.lastUpdated = lastUpdated
    }
}

// MARK: - Cached Dining Location Model
@available(iOS 17, *)
@Model
final class CachedDiningLocation {
    @Attribute(.unique) var id: String
    var name: String
    var diningDescription: String?
    var building: String
    var floor: String
    var cuisineType: String
    var hours: String?
    var acceptsCash: Bool
    var isOpen: Bool
    var lastUpdated: Date

    init(
        id: String,
        name: String,
        diningDescription: String? = nil,
        building: String,
        floor: String,
        cuisineType: String,
        hours: String? = nil,
        acceptsCash: Bool = false,
        isOpen: Bool = true,
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.diningDescription = diningDescription
        self.building = building
        self.floor = floor
        self.cuisineType = cuisineType
        self.hours = hours
        self.acceptsCash = acceptsCash
        self.isOpen = isOpen
        self.lastUpdated = lastUpdated
    }
}

// MARK: - User Preferences Model
@available(iOS 17, *)
@Model
final class UserPreferences {
    @Attribute(.unique) var id: String = "user_preferences"
    var selectedLanguage: String
    var notificationsEnabled: Bool
    var eventRemindersEnabled: Bool
    var parkingAlertsEnabled: Bool
    var favoriteEventIds: [String]
    var recentSearches: [String]
    var lastSyncDate: Date?

    init(
        selectedLanguage: String = "en",
        notificationsEnabled: Bool = true,
        eventRemindersEnabled: Bool = true,
        parkingAlertsEnabled: Bool = true,
        favoriteEventIds: [String] = [],
        recentSearches: [String] = [],
        lastSyncDate: Date? = nil
    ) {
        self.selectedLanguage = selectedLanguage
        self.notificationsEnabled = notificationsEnabled
        self.eventRemindersEnabled = eventRemindersEnabled
        self.parkingAlertsEnabled = parkingAlertsEnabled
        self.favoriteEventIds = favoriteEventIds
        self.recentSearches = recentSearches
        self.lastSyncDate = lastSyncDate
    }
}

// MARK: - Sync Status Model
@available(iOS 17, *)
@Model
final class SyncStatus {
    @Attribute(.unique) var entityType: String
    var lastSyncDate: Date
    var syncState: String  // "idle", "syncing", "error"
    var errorMessage: String?
    var recordCount: Int

    init(
        entityType: String,
        lastSyncDate: Date = Date(),
        syncState: String = "idle",
        errorMessage: String? = nil,
        recordCount: Int = 0
    ) {
        self.entityType = entityType
        self.lastSyncDate = lastSyncDate
        self.syncState = syncState
        self.errorMessage = errorMessage
        self.recordCount = recordCount
    }
}

// MARK: - SwiftData Container Configuration
@available(iOS 17, *)
enum PersistenceConfiguration {
    static let schema = Schema([
        CachedEvent.self,
        CachedPOI.self,
        CachedDiningLocation.self,
        UserPreferences.self,
        SyncStatus.self
    ])

    static var modelContainer: ModelContainer {
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }
}
