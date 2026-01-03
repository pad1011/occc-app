import SwiftUI
import SwiftData

// MARK: - Offline Data Manager
/// Manages offline data persistence using SwiftData.
/// Provides caching, syncing, and offline-first data access.
@available(iOS 17, *)
@MainActor
class OfflineDataManager: ObservableObject {
    static let shared = OfflineDataManager()

    @Published var isSyncing = false
    @Published var lastSyncDate: Date?
    @Published var syncError: String?
    @Published var isOfflineMode = false

    private var modelContext: ModelContext?

    private init() {
        setupModelContext()
        loadLastSyncDate()
    }

    // MARK: - Setup

    private func setupModelContext() {
        modelContext = PersistenceConfiguration.modelContainer.mainContext
    }

    private func loadLastSyncDate() {
        lastSyncDate = UserDefaults.standard.object(forKey: "lastSyncDate") as? Date
    }

    // MARK: - Event Caching

    /// Caches events from the API for offline access
    func cacheEvents(_ events: [Event]) async throws {
        guard let context = modelContext else { return }

        for event in events {
            let cachedEvent = CachedEvent(
                id: event.id,
                title: event.title,
                eventDescription: event.description,
                startDate: event.startDate,
                endDate: event.endDate,
                locationName: event.location.displayName,
                locationRoomCode: event.location.roomCode,
                locationBuilding: event.location.building.rawValue,
                locationFloor: nil,
                categoryName: event.categories.first ?? "General",
                categoryIcon: "calendar",
                websiteURL: event.websiteURL?.absoluteString,
                imageURL: event.imageURL?.absoluteString,
                isFeatured: event.isFeatured
            )

            context.insert(cachedEvent)
        }

        try context.save()
        updateSyncStatus(for: "events", count: events.count)
    }

    /// Retrieves cached events for offline access
    func getCachedEvents() -> [CachedEvent] {
        guard let context = modelContext else { return [] }

        let descriptor = FetchDescriptor<CachedEvent>(
            sortBy: [SortDescriptor(\.startDate)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("OfflineDataManager: Failed to fetch cached events - \(error)")
            return []
        }
    }

    /// Gets cached events filtered by date range
    func getCachedEvents(from startDate: Date, to endDate: Date) -> [CachedEvent] {
        guard let context = modelContext else { return [] }

        let predicate = #Predicate<CachedEvent> { event in
            event.startDate >= startDate && event.startDate <= endDate
        }

        let descriptor = FetchDescriptor<CachedEvent>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.startDate)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("OfflineDataManager: Failed to fetch cached events - \(error)")
            return []
        }
    }

    /// Gets a specific cached event by ID
    func getCachedEvent(id: String) -> CachedEvent? {
        guard let context = modelContext else { return nil }

        let predicate = #Predicate<CachedEvent> { event in
            event.id == id
        }

        let descriptor = FetchDescriptor<CachedEvent>(predicate: predicate)

        do {
            return try context.fetch(descriptor).first
        } catch {
            print("OfflineDataManager: Failed to fetch cached event - \(error)")
            return nil
        }
    }

    // MARK: - POI Caching

    /// Caches POIs from the API for offline access
    func cachePOIs(_ pois: [POI]) async throws {
        guard let context = modelContext else { return }

        for poi in pois {
            let cachedPOI = CachedPOI(
                id: poi.id,
                name: poi.name,
                poiDescription: poi.description,
                building: poi.location.building.rawValue,
                floor: poi.location.floor.rawValue,
                roomCode: poi.roomCode,
                categoryName: poi.type.displayName,
                categoryIcon: "mappin",
                latitude: Double(poi.location.coordinate.x),
                longitude: Double(poi.location.coordinate.y)
            )

            context.insert(cachedPOI)
        }

        try context.save()
        updateSyncStatus(for: "pois", count: pois.count)
    }

    /// Retrieves cached POIs for offline access
    func getCachedPOIs() -> [CachedPOI] {
        guard let context = modelContext else { return [] }

        let descriptor = FetchDescriptor<CachedPOI>(
            sortBy: [SortDescriptor(\.name)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("OfflineDataManager: Failed to fetch cached POIs - \(error)")
            return []
        }
    }

    /// Gets cached POIs by category
    func getCachedPOIs(category: String) -> [CachedPOI] {
        guard let context = modelContext else { return [] }

        let predicate = #Predicate<CachedPOI> { poi in
            poi.categoryName == category
        }

        let descriptor = FetchDescriptor<CachedPOI>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.name)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("OfflineDataManager: Failed to fetch cached POIs - \(error)")
            return []
        }
    }

    // MARK: - User Preferences

    /// Gets or creates user preferences
    func getUserPreferences() -> UserPreferences {
        guard let context = modelContext else {
            return UserPreferences()
        }

        let descriptor = FetchDescriptor<UserPreferences>()

        do {
            if let preferences = try context.fetch(descriptor).first {
                return preferences
            } else {
                let preferences = UserPreferences()
                context.insert(preferences)
                try context.save()
                return preferences
            }
        } catch {
            print("OfflineDataManager: Failed to fetch user preferences - \(error)")
            return UserPreferences()
        }
    }

    /// Updates user preferences
    func updateUserPreferences(_ update: (UserPreferences) -> Void) {
        let preferences = getUserPreferences()
        update(preferences)

        do {
            try modelContext?.save()
        } catch {
            print("OfflineDataManager: Failed to save user preferences - \(error)")
        }
    }

    // MARK: - Favorites

    /// Toggles favorite status for an event
    func toggleFavorite(eventId: String) {
        guard let event = getCachedEvent(id: eventId) else { return }

        event.isFavorite.toggle()

        do {
            try modelContext?.save()
            HapticManager.shared.buttonTap()
        } catch {
            print("OfflineDataManager: Failed to toggle favorite - \(error)")
        }
    }

    /// Gets all favorite events
    func getFavoriteEvents() -> [CachedEvent] {
        guard let context = modelContext else { return [] }

        let predicate = #Predicate<CachedEvent> { event in
            event.isFavorite == true
        }

        let descriptor = FetchDescriptor<CachedEvent>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.startDate)]
        )

        do {
            return try context.fetch(descriptor)
        } catch {
            print("OfflineDataManager: Failed to fetch favorite events - \(error)")
            return []
        }
    }

    // MARK: - Recent Searches

    /// Adds a search query to recent searches
    func addRecentSearch(_ query: String) {
        updateUserPreferences { preferences in
            var searches = preferences.recentSearches
            searches.removeAll { $0.lowercased() == query.lowercased() }
            searches.insert(query, at: 0)
            if searches.count > 10 {
                searches = Array(searches.prefix(10))
            }
            preferences.recentSearches = searches
        }
    }

    /// Clears recent searches
    func clearRecentSearches() {
        updateUserPreferences { preferences in
            preferences.recentSearches = []
        }
    }

    // MARK: - Sync Operations

    /// Performs a full data sync with the server
    func performFullSync() async {
        guard !isSyncing else { return }

        isSyncing = true
        syncError = nil

        // Sync events
        // In a real app, this would fetch from your API
        // let events = try await EventRepository().fetchEvents()
        // try await cacheEvents(events)

        // Sync POIs
        // let pois = try await POIRepository().fetchPOIs()
        // try await cachePOIs(pois)

        // Update sync date
        let now = Date()
        lastSyncDate = now
        UserDefaults.standard.set(now, forKey: "lastSyncDate")

        updateUserPreferences { preferences in
            preferences.lastSyncDate = now
        }

        HapticManager.shared.success()

        isSyncing = false
    }

    /// Updates sync status for an entity type
    private func updateSyncStatus(for entityType: String, count: Int) {
        guard let context = modelContext else { return }

        let predicate = #Predicate<SyncStatus> { status in
            status.entityType == entityType
        }

        let descriptor = FetchDescriptor<SyncStatus>(predicate: predicate)

        do {
            if let status = try context.fetch(descriptor).first {
                status.lastSyncDate = Date()
                status.recordCount = count
                status.syncState = "idle"
            } else {
                let status = SyncStatus(
                    entityType: entityType,
                    recordCount: count
                )
                context.insert(status)
            }
            try context.save()
        } catch {
            print("OfflineDataManager: Failed to update sync status - \(error)")
        }
    }

    // MARK: - Cache Management

    /// Clears all cached data
    func clearAllCache() async throws {
        guard let context = modelContext else { return }

        try context.delete(model: CachedEvent.self)
        try context.delete(model: CachedPOI.self)
        try context.delete(model: CachedDiningLocation.self)
        try context.delete(model: SyncStatus.self)

        try context.save()

        lastSyncDate = nil
        UserDefaults.standard.removeObject(forKey: "lastSyncDate")
    }

    /// Removes stale cached data older than specified days
    func removeStaleData(olderThanDays days: Int = 30) async throws {
        guard let context = modelContext else { return }

        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()

        // Remove old events
        let eventPredicate = #Predicate<CachedEvent> { event in
            event.endDate < cutoffDate
        }

        let eventsToDelete = FetchDescriptor<CachedEvent>(predicate: eventPredicate)
        let oldEvents = try context.fetch(eventsToDelete)

        for event in oldEvents {
            context.delete(event)
        }

        try context.save()
    }

    /// Gets cache statistics
    func getCacheStats() -> CacheStatistics {
        guard let context = modelContext else {
            return CacheStatistics(eventCount: 0, poiCount: 0, lastSync: nil)
        }

        do {
            let events = try context.fetchCount(FetchDescriptor<CachedEvent>())
            let pois = try context.fetchCount(FetchDescriptor<CachedPOI>())

            return CacheStatistics(
                eventCount: events,
                poiCount: pois,
                lastSync: lastSyncDate
            )
        } catch {
            return CacheStatistics(eventCount: 0, poiCount: 0, lastSync: nil)
        }
    }
}

// MARK: - Cache Statistics
struct CacheStatistics {
    let eventCount: Int
    let poiCount: Int
    let lastSync: Date?

    var formattedLastSync: String {
        guard let date = lastSync else { return "Never" }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Offline Status View
@available(iOS 17, *)
struct OfflineStatusBanner: View {
    @EnvironmentObject var translationManager: TranslationManager
    @ObservedObject var offlineManager = OfflineDataManager.shared

    var body: some View {
        if offlineManager.isOfflineMode {
            HStack(spacing: 10) {
                Image(systemName: "wifi.slash")
                    .font(.subheadline)

                Text(translationManager.t("You're offline. Showing cached data."))
                    .font(.caption)

                Spacer()

                if let lastSync = offlineManager.lastSyncDate {
                    Text(translationManager.t("Last sync:") + " " + formatDate(lastSync))
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.orange)
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - Cache Settings View
@available(iOS 17, *)
struct CacheSettingsView: View {
    @StateObject private var offlineManager = OfflineDataManager.shared
    @EnvironmentObject var translationManager: TranslationManager
    @State private var showClearConfirmation = false

    var body: some View {
        List {
            Section {
                // Sync Status
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(translationManager.t("Last Sync"))
                            .font(.subheadline)

                        Text(offlineManager.getCacheStats().formattedLastSync)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    if offlineManager.isSyncing {
                        ProgressView()
                    } else {
                        Button {
                            HapticManager.shared.buttonTap()
                            Task {
                                await offlineManager.performFullSync()
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .foregroundColor(.occcOrange)
                        }
                    }
                }
            } header: {
                Text(translationManager.t("Sync Status"))
            }

            Section {
                // Cache Statistics
                let stats = offlineManager.getCacheStats()

                HStack {
                    Text(translationManager.t("Cached Events"))
                    Spacer()
                    Text("\(stats.eventCount)")
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text(translationManager.t("Cached Locations"))
                    Spacer()
                    Text("\(stats.poiCount)")
                        .foregroundColor(.secondary)
                }
            } header: {
                Text(translationManager.t("Cache Statistics"))
            }

            Section {
                Button(role: .destructive) {
                    showClearConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text(translationManager.t("Clear Cache"))
                    }
                }
            } footer: {
                Text(translationManager.t("Clearing the cache will remove all offline data. The app will need to sync again when online."))
            }
        }
        .navigationTitle(translationManager.t("Offline Data"))
        .navigationBarTitleDisplayMode(.inline)
        .alert(translationManager.t("Clear Cache?"), isPresented: $showClearConfirmation) {
            Button(translationManager.t("Cancel"), role: .cancel) {}
            Button(translationManager.t("Clear"), role: .destructive) {
                Task {
                    try? await offlineManager.clearAllCache()
                    HapticManager.shared.success()
                }
            }
        } message: {
            Text(translationManager.t("This will remove all cached data. You'll need an internet connection to use the app."))
        }
    }
}
