import SwiftUI
import SwiftData
import AuthenticationServices
import UserNotifications

// MARK: - App Delegate for APNs and Crash Reporting
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        // Configure crash reporting first (before anything else can crash)
        CrashReportingManager.shared.configure(provider: .sentry)

        // Set app context for crash reports
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
           let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            CrashReportingManager.shared.setContext(key: "appVersion", value: version)
            CrashReportingManager.shared.setContext(key: "buildNumber", value: build)
        }
        CrashReportingManager.shared.setContext(key: "isDemoMode", value: AppConfig.isDemoMode)

        // Register notification categories
        PushNotificationManager.shared.registerNotificationCategories()

        // Check if app was launched from notification
        if let notificationPayload = launchOptions?[.remoteNotification] as? [AnyHashable: Any] {
            handleLaunchNotification(notificationPayload)
            CrashReportingManager.shared.addBreadcrumb(
                category: "app_launch",
                message: "Launched from notification"
            )
        } else {
            CrashReportingManager.shared.addBreadcrumb(
                category: "app_launch",
                message: "Normal app launch"
            )
        }

        return true
    }

    // MARK: - App Lifecycle for Crash Reporting

    func applicationDidBecomeActive(_ application: UIApplication) {
        CrashReportingManager.shared.appDidBecomeActive()
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        CrashReportingManager.shared.appDidEnterBackground()
    }

    func applicationWillTerminate(_ application: UIApplication) {
        CrashReportingManager.shared.appWillTerminate()
    }

    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        CrashReportingManager.shared.didReceiveMemoryWarning()
    }

    // MARK: - APNs Registration

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        PushNotificationManager.shared.didRegisterForRemoteNotifications(withDeviceToken: deviceToken)
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        PushNotificationManager.shared.didFailToRegisterForRemoteNotifications(withError: error)
    }

    // MARK: - Remote Notification Handling

    func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        // Handle silent push notifications for background updates
        if let notification = OCCCNotification(from: userInfo) {
            CrashReportingManager.shared.addBreadcrumb(
                category: "push",
                message: "Remote notification received",
                data: [
                    "type": notification.type.rawValue,
                    "notificationId": notification.id
                ]
            )
        } else {
            CrashReportingManager.shared.addBreadcrumb(
                category: "push",
                message: "Remote notification received",
                data: ["type": "unknown"]
            )
        }

        // Process the notification
        if let notification = OCCCNotification(from: userInfo) {
            Task { @MainActor in
                PushNotificationManager.shared.addToHistory(notification)
            }
        }

        completionHandler(.newData)
    }

    private func handleLaunchNotification(_ payload: [AnyHashable: Any]) {
        // Handle notification that launched the app
        if let notification = OCCCNotification(from: payload) {
            Task { @MainActor in
                PushNotificationManager.shared.pendingNotification = notification
            }
        }
    }
}

@main
struct OCCCApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState()
    @StateObject private var translationManager = TranslationManager()
    @StateObject private var authManager = AuthenticationManager()
    @StateObject private var notificationManager = PushNotificationManager.shared
    @StateObject private var deepLinkManager = DeepLinkManager.shared
    @StateObject private var networkMonitor = NetworkMonitor.shared

    init() {
        configureAppearance()
    }

    var body: some Scene {
        WindowGroup {
            contentView
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if #available(iOS 17, *) {
            ContentView()
                .modelContainer(PersistenceConfiguration.modelContainer)
                .environmentObject(appState)
                .environmentObject(translationManager)
                .environmentObject(authManager)
                .environmentObject(AnalyticsTracker.shared)
                .environmentObject(notificationManager)
                .environmentObject(deepLinkManager)
                .environmentObject(OfflineDataManager.shared)
                .task {
                    await authManager.checkCredentialState()
                    await authManager.refreshCurrentUserIfNeeded()
                    await requestNotificationPermissionIfNeeded()
                    await ReportQueueManager.shared.processQueueIfPossible()
                }
                .onReceive(networkMonitor.$isConnected) { isConnected in
                    if isConnected {
                        Task {
                            await ReportQueueManager.shared.processQueueIfPossible()
                        }
                    }
                }
                .onOpenURL { url in
                    handleIncomingURL(url)
                }
                .onChange(of: deepLinkManager.pendingDestination) { _ in
                    if deepLinkManager.pendingDestination != nil {
                        deepLinkManager.navigateToPendingDestination(appState: appState)
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .navigateToEvent)) { notification in
                    handleEventNavigation(notification)
                }
                .onReceive(NotificationCenter.default.publisher(for: .navigateToService)) { notification in
                    handleServiceNavigation(notification)
                }
        } else {
            // Fallback for iOS 16 - no SwiftData/offline persistence
            ContentView()
                .environmentObject(appState)
                .environmentObject(translationManager)
                .environmentObject(authManager)
                .environmentObject(AnalyticsTracker.shared)
                .environmentObject(notificationManager)
                .environmentObject(deepLinkManager)
                .task {
                    await authManager.checkCredentialState()
                    await authManager.refreshCurrentUserIfNeeded()
                    await requestNotificationPermissionIfNeeded()
                    await ReportQueueManager.shared.processQueueIfPossible()
                }
                .onReceive(networkMonitor.$isConnected) { isConnected in
                    if isConnected {
                        Task {
                            await ReportQueueManager.shared.processQueueIfPossible()
                        }
                    }
                }
                .onOpenURL { url in
                    handleIncomingURL(url)
                }
                .onChange(of: deepLinkManager.pendingDestination) { _ in
                    if deepLinkManager.pendingDestination != nil {
                        deepLinkManager.navigateToPendingDestination(appState: appState)
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .navigateToEvent)) { notification in
                    handleEventNavigation(notification)
                }
                .onReceive(NotificationCenter.default.publisher(for: .navigateToService)) { notification in
                    handleServiceNavigation(notification)
                }
        }
    }

    // MARK: - Deep Link Handling

    private func handleIncomingURL(_ url: URL) {
        print("OCCCApp: Received URL - \(url.absoluteString)")
        deepLinkManager.handleURL(url)
    }

    private func requestNotificationPermissionIfNeeded() async {
        let hasAskedForNotifications = UserDefaults.standard.bool(forKey: "hasAskedForNotifications")
        if !hasAskedForNotifications {
            // Delay slightly to let app load
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await notificationManager.requestAuthorization()
            UserDefaults.standard.set(true, forKey: "hasAskedForNotifications")
        }
    }

    private func handleEventNavigation(_ notification: Foundation.Notification) {
        if let eventId = notification.userInfo?["eventId"] as? String {
            // Navigate to events tab and set the selected event
            appState.selectedTab = .events
            // Post notification for EventsView to handle
            NotificationCenter.default.post(
                name: NSNotification.Name("showEventDetail"),
                object: nil,
                userInfo: ["eventId": eventId]
            )
        }
    }

    private func handleServiceNavigation(_ notification: Foundation.Notification) {
        if let service = notification.userInfo?["service"] as? String {
            switch service {
            case "parking":
                appState.navigateToService(.parking)
            case "dining":
                appState.navigateToService(.dining)
            default:
                appState.selectedTab = .services
            }
        }
    }

    private func configureAppearance() {
        // Configure tab bar appearance
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = .systemBackground
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance

        // Configure navigation bar
        let navBarAppearance = UINavigationBarAppearance()
        navBarAppearance.configureWithOpaqueBackground()
        navBarAppearance.backgroundColor = .systemBackground
        navBarAppearance.titleTextAttributes = [.foregroundColor: UIColor(Color.occcGray)]
        navBarAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor(Color.occcGray)]
        UINavigationBar.appearance().standardAppearance = navBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance
        UINavigationBar.appearance().tintColor = UIColor(Color.occcOrange)
    }
}
