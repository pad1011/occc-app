import Foundation

enum FeatureFlags {
    private static let overridesKey = "occc_feature_flags"

    enum Flag: String, CaseIterable, Codable {
        case interactiveMap
        case floorPlans
        case liveEvents
        case chatAssistant
        case weather
        case notifications
        case indoorNavigation
        case reports
    }

    static func isEnabled(_ flag: Flag) -> Bool {
        if let overrides = loadOverrides() {
            if let value = overrides[flag.rawValue] {
                return value
            }
        }
        return defaultValue(for: flag)
    }

    private static func defaultValue(for flag: Flag) -> Bool {
        switch flag {
        case .chatAssistant, .weather, .indoorNavigation, .floorPlans:
            return AppConfig.isDemoMode || AppEnvironment.liveDataEnabled
        case .reports:
            return AppEnvironment.reportsEnabled && !AppConfig.isDemoMode
        case .interactiveMap, .liveEvents, .notifications:
            return true
        }
    }

    static func setOverride(_ flag: Flag, enabled: Bool) {
        var overrides = loadOverrides() ?? [:]
        overrides[flag.rawValue] = enabled
        saveOverrides(overrides)
    }

    static func clearOverrides() {
        UserDefaults.standard.removeObject(forKey: overridesKey)
    }

    private static func loadOverrides() -> [String: Bool]? {
        guard let data = UserDefaults.standard.data(forKey: overridesKey) else { return nil }
        return try? JSONDecoder().decode([String: Bool].self, from: data)
    }

    private static func saveOverrides(_ overrides: [String: Bool]) {
        if let data = try? JSONEncoder().encode(overrides) {
            UserDefaults.standard.set(data, forKey: overridesKey)
        }
    }
}
