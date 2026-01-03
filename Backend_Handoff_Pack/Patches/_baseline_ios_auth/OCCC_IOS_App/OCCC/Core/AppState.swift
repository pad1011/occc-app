import SwiftUI

@MainActor
class AppState: ObservableObject {
    @Published var selectedTab: Tab = .home
    @Published var isOnline: Bool = true
    @Published var currentAlert: OCCCAlert?
    @Published var featureUnavailable: FeatureUnavailable?
    @Published var isDemoMode: Bool = AppConfig.isDemoMode

    /// Map source preference: use Concept3D interactive map or native map
    @Published var useInteractiveMap: Bool = FeatureFlags.isEnabled(.interactiveMap)

    @Published var isChatEnabled: Bool = FeatureFlags.isEnabled(.chatAssistant)
    @Published var isWeatherEnabled: Bool = FeatureFlags.isEnabled(.weather)
    @Published var isNotificationsEnabled: Bool = FeatureFlags.isEnabled(.notifications)
    @Published var isInteractiveMapEnabled: Bool = FeatureFlags.isEnabled(.interactiveMap)
    @Published var isFloorPlansEnabled: Bool = FeatureFlags.isEnabled(.floorPlans)
    @Published var isLiveEventsEnabled: Bool = FeatureFlags.isEnabled(.liveEvents)
    @Published var isIndoorNavigationEnabled: Bool = FeatureFlags.isEnabled(.indoorNavigation)

    /// Navigation destination for Services tab - set before switching tabs
    @Published var servicesDestination: ServicesDestination?

    enum Tab: Int {
        case home = 0
        case map = 1
        case events = 2
        case services = 3
        case more = 4
    }

    enum ServicesDestination: String {
        case parking
        case dining
        case transportation
        case accessibility
        case businessServices
        case safety
        case wifi
    }

    func navigateToService(_ destination: ServicesDestination) {
        servicesDestination = destination
        selectedTab = .services
    }

    func showFeatureUnavailable(title: String, message: String) {
        featureUnavailable = FeatureUnavailable(title: title, message: message)
    }

    func setDemoMode(_ enabled: Bool) {
        AppConfig.setDemoModeOverride(enabled)
        isDemoMode = enabled
    }

    func resetDemoModeToDefault() {
        AppConfig.clearDemoModeOverride()
        isDemoMode = AppConfig.isDemoMode
    }

    func setFeatureFlag(_ flag: FeatureFlags.Flag, enabled: Bool) {
        FeatureFlags.setOverride(flag, enabled: enabled)
        refreshFeatureFlags()
    }

    func refreshFeatureFlags() {
        isChatEnabled = FeatureFlags.isEnabled(.chatAssistant)
        isWeatherEnabled = FeatureFlags.isEnabled(.weather)
        isNotificationsEnabled = FeatureFlags.isEnabled(.notifications)
        isInteractiveMapEnabled = FeatureFlags.isEnabled(.interactiveMap)
        isFloorPlansEnabled = FeatureFlags.isEnabled(.floorPlans)
        isLiveEventsEnabled = FeatureFlags.isEnabled(.liveEvents)
        isIndoorNavigationEnabled = FeatureFlags.isEnabled(.indoorNavigation)

        if !isInteractiveMapEnabled {
            useInteractiveMap = false
        }

        if !isFloorPlansEnabled {
            useInteractiveMap = true
        }
    }
}

struct FeatureUnavailable: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let message: String
}
