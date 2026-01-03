import Foundation

enum FeatureFlags {
    private static let overridesKey = "occc_feature_flags"

    enum Flag: String, CaseIterable, Codable {
        case interactiveMap
        case liveEvents
        case chatAssistant
        case weather
        case notifications
        case indoorNavigation
    }

    static func isEnabled(_ flag: Flag, defaultValue: Bool = true) -> Bool {
        if let overrides = loadOverrides() {
            if let value = overrides[flag.rawValue] {
                return value
            }
        }
        return defaultValue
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
