import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var analytics: AnalyticsTracker
    @StateObject private var container = DependencyContainer.shared

    var body: some View {
        TabView(selection: Binding(
            get: { appState.selectedTab },
            set: { appState.selectedTab = $0 }
        )) {
            HomeView(viewModel: container.makeHomeViewModel())
                .tabItem {
                    Label(translationManager.t("Home"), systemImage: "house.fill")
                }
                .tag(AppState.Tab.home)
                .accessibilityLabel(translationManager.t("Home"))
                .accessibilityHint(translationManager.t("View the home screen with quick actions and featured events"))

            MapContainerView(viewModel: container.makeMapViewModel())
                .tabItem {
                    Label(translationManager.t("Map"), systemImage: "map.fill")
                }
                .tag(AppState.Tab.map)
                .accessibilityLabel(translationManager.t("Map"))
                .accessibilityHint(translationManager.t("Navigate the convention center with interactive maps"))

            EventsView(viewModel: container.makeEventsViewModel())
                .tabItem {
                    Label(translationManager.t("Events"), systemImage: "calendar")
                }
                .tag(AppState.Tab.events)
                .accessibilityLabel(translationManager.t("Events"))
                .accessibilityHint(translationManager.t("Browse upcoming events and shows at the convention center"))

            ServicesView()
                .tabItem {
                    Label(translationManager.t("Services"), systemImage: "fork.knife")
                }
                .tag(AppState.Tab.services)
                .accessibilityLabel(translationManager.t("Services"))
                .accessibilityHint(translationManager.t("Find dining, parking, transportation, and other services"))

            MoreView()
                .tabItem {
                    Label(translationManager.t("More"), systemImage: "ellipsis")
                }
                .tag(AppState.Tab.more)
                .accessibilityLabel(translationManager.t("More"))
                .accessibilityHint(translationManager.t("Access settings, contact information, and additional options"))
        }
        .tint(Color.occcOrange)
        .background(Color.surfaceBackground.ignoresSafeArea())
        .overlay(alignment: .top) {
            if let alert = appState.currentAlert {
                AlertBannerView(alert: alert) {
                    withAnimation {
                        appState.currentAlert = nil
                    }
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .overlay(alignment: .topTrailing) {
            if appState.isDemoMode {
                DemoModeBadge()
                    .padding(.top, 8)
                    .padding(.trailing, 16)
            }
        }
        .sheet(item: $appState.featureUnavailable) { feature in
            FeatureUnavailableView(feature: feature)
        }
        .onAppear {
            analytics.track(event: .screenView(name: tabName(appState.selectedTab)))
            CrashReportingManager.shared.setCurrentScreen(tabName(appState.selectedTab))
        }
        .onChange(of: appState.selectedTab) { [oldTab = appState.selectedTab] newValue in
            analytics.track(event: .screenView(name: tabName(newValue)))
            CrashReportingManager.shared.trackNavigation(
                from: tabName(oldTab),
                to: tabName(newValue)
            )
        }
    }

    private func tabName(_ tab: AppState.Tab) -> String {
        switch tab {
        case .home: return "home"
        case .map: return "map"
        case .events: return "events"
        case .services: return "services"
        case .more: return "more"
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(TranslationManager())
        .environmentObject(AnalyticsTracker.shared)
}
