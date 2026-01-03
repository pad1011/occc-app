import Foundation
import UIKit

#if canImport(Sentry)
import Sentry
#endif

#if canImport(FirebaseCrashlytics)
import FirebaseCrashlytics
#endif

// MARK: - Crash Reporting Manager
/// Manages crash reporting and error tracking for production monitoring.
/// Supports Sentry, Firebase Crashlytics, or custom crash reporting.
///
/// To enable Sentry:
/// 1. Add Sentry SDK via SPM: https://github.com/getsentry/sentry-cocoa
/// 2. Set your DSN in AppConfig or environment variable
/// 3. Call CrashReportingManager.shared.configure() in AppDelegate
final class CrashReportingManager {
    static let shared = CrashReportingManager()

    /// Whether crash reporting is enabled
    private(set) var isEnabled = false

    /// The crash reporting provider being used
    private(set) var provider: CrashReportingProvider = .none

    /// User context for crash reports
    private var userContext: [String: Any] = [:]

    private init() {}

    // MARK: - Configuration

    /// Configures crash reporting with the specified provider
    /// Call this in AppDelegate's didFinishLaunchingWithOptions
    func configure(provider: CrashReportingProvider = .sentry) {
        self.provider = provider

        switch provider {
        case .sentry:
            configureSentry()
        case .firebaseCrashlytics:
            configureFirebaseCrashlytics()
        case .custom:
            configureCustomCrashReporting()
        case .none:
            print("CrashReportingManager: Crash reporting disabled")
        }
    }

    // MARK: - Sentry Configuration

    private func configureSentry() {
        #if canImport(Sentry)
        guard let dsn = AppConfig.sentryDSN, !dsn.isEmpty else {
            print("CrashReportingManager: Sentry DSN not configured")
            return
        }

        SentrySDK.start { options in
            options.dsn = dsn
            options.debug = AppConfig.isDebugMode
            options.environment = AppConfig.isDemoMode ? "demo" : "production"

            // Performance monitoring
            options.tracesSampleRate = 0.2  // 20% of transactions

            // Privacy defaults (override in production if approved)
            options.sendDefaultPii = false

            // Release tracking
            if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
               let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
                options.releaseName = "com.occc.app@\(version)+\(build)"
            }

            // Attach screenshots on crash
            options.attachScreenshot = false

            // Attach view hierarchy
            options.attachViewHierarchy = false

            // Enable auto session tracking
            options.enableAutoSessionTracking = true

            // Session tracking interval
            options.sessionTrackingIntervalMillis = 30000
        }

        isEnabled = true
        print("CrashReportingManager: Sentry configured successfully")
        #else
        print("CrashReportingManager: Sentry SDK not imported. Add via SPM.")
        configureFallbackCrashReporting()
        #endif
    }

    // MARK: - Firebase Crashlytics Configuration

    private func configureFirebaseCrashlytics() {
        #if canImport(FirebaseCrashlytics)
        // Firebase should be configured in AppDelegate first
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(true)
        isEnabled = true
        print("CrashReportingManager: Firebase Crashlytics configured")
        #else
        print("CrashReportingManager: Firebase Crashlytics not imported")
        configureFallbackCrashReporting()
        #endif
    }

    // MARK: - Custom/Fallback Configuration

    private func configureCustomCrashReporting() {
        // Setup custom crash reporting or third-party service
        configureFallbackCrashReporting()
    }

    private func configureFallbackCrashReporting() {
        // Basic crash signal handling for development/testing
        setupSignalHandlers()
        setupExceptionHandler()
        isEnabled = true
        print("CrashReportingManager: Fallback crash reporting configured")
    }

    private func setupSignalHandlers() {
        // Handle fatal signals
        signal(SIGABRT) { _ in
            CrashReportingManager.shared.handleFatalSignal("SIGABRT")
        }
        signal(SIGILL) { _ in
            CrashReportingManager.shared.handleFatalSignal("SIGILL")
        }
        signal(SIGSEGV) { _ in
            CrashReportingManager.shared.handleFatalSignal("SIGSEGV")
        }
        signal(SIGFPE) { _ in
            CrashReportingManager.shared.handleFatalSignal("SIGFPE")
        }
        signal(SIGBUS) { _ in
            CrashReportingManager.shared.handleFatalSignal("SIGBUS")
        }
        signal(SIGPIPE) { _ in
            CrashReportingManager.shared.handleFatalSignal("SIGPIPE")
        }
    }

    private func setupExceptionHandler() {
        NSSetUncaughtExceptionHandler { exception in
            CrashReportingManager.shared.handleUncaughtException(exception)
        }
    }

    private func handleFatalSignal(_ signal: String) {
        let crashInfo: [String: Any] = [
            "signal": signal,
            "timestamp": ISO8601DateFormatter().string(from: Date()),
            "userContext": userContext
        ]
        saveCrashReport(crashInfo)
    }

    private func handleUncaughtException(_ exception: NSException) {
        let crashInfo: [String: Any] = [
            "name": exception.name.rawValue,
            "reason": exception.reason ?? "Unknown",
            "callStack": exception.callStackSymbols,
            "timestamp": ISO8601DateFormatter().string(from: Date()),
            "userContext": userContext
        ]
        saveCrashReport(crashInfo)
    }

    private func saveCrashReport(_ info: [String: Any]) {
        // Save crash report to disk for later upload
        if let data = try? JSONSerialization.data(withJSONObject: info) {
            let fileName = "crash_\(Date().timeIntervalSince1970).json"
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("CrashReports", isDirectory: true)

            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
            try? data.write(to: url.appendingPathComponent(fileName))
        }
    }

    // MARK: - Error Capture

    /// Captures a non-fatal error
    func captureError(_ error: Error, context: [String: Any]? = nil) {
        guard isEnabled else { return }

        #if canImport(Sentry)
        SentrySDK.capture(error: error) { scope in
            if let context = context {
                scope.setContext(value: context, key: "custom")
            }
        }
        #endif

        #if canImport(FirebaseCrashlytics)
        Crashlytics.crashlytics().record(error: error)
        #endif

        print("CrashReportingManager: Captured error - \(error.localizedDescription)")
    }

    /// Captures a message/event
    func captureMessage(_ message: String, level: CrashReportingLevel = .info, context: [String: Any]? = nil) {
        guard isEnabled else { return }

        #if canImport(Sentry)
        SentrySDK.capture(message: message) { scope in
            scope.setLevel(level.sentryLevel)
            if let context = context {
                scope.setContext(value: context, key: "custom")
            }
        }
        #endif

        print("CrashReportingManager: [\(level.rawValue)] \(message)")
    }

    // MARK: - Breadcrumbs

    /// Adds a breadcrumb for crash context
    func addBreadcrumb(
        category: String,
        message: String,
        level: CrashReportingLevel = .info,
        data: [String: Any]? = nil
    ) {
        guard isEnabled else { return }

        #if canImport(Sentry)
        let breadcrumb = Breadcrumb()
        breadcrumb.category = category
        breadcrumb.message = message
        breadcrumb.level = level.sentryLevel
        breadcrumb.data = data
        SentrySDK.addBreadcrumb(breadcrumb)
        #endif

        #if canImport(FirebaseCrashlytics)
        Crashlytics.crashlytics().log("\(category): \(message)")
        #endif
    }

    /// Adds a navigation breadcrumb
    func trackNavigation(from: String, to: String) {
        addBreadcrumb(
            category: "navigation",
            message: "Navigate from \(from) to \(to)",
            data: ["from": from, "to": to]
        )
    }

    /// Adds a user action breadcrumb
    func trackUserAction(_ action: String, screen: String, data: [String: Any]? = nil) {
        var breadcrumbData: [String: Any] = ["action": action, "screen": screen]
        if let data = data {
            breadcrumbData.merge(data) { _, new in new }
        }
        addBreadcrumb(
            category: "user_action",
            message: "\(action) on \(screen)",
            data: breadcrumbData
        )
    }

    // MARK: - User Context

    /// Sets user information for crash reports
    func setUser(id: String?, email: String? = nil, username: String? = nil) {
        #if canImport(Sentry)
        if let id = id {
            let user = User()
            user.userId = id
            user.email = email
            user.username = username
            SentrySDK.setUser(user)
        } else {
            SentrySDK.setUser(nil)
        }
        #endif

        #if canImport(FirebaseCrashlytics)
        if let id = id {
            Crashlytics.crashlytics().setUserID(id)
        }
        #endif

        userContext["userId"] = id
        userContext["email"] = email
        userContext["username"] = username
    }

    /// Sets custom context data
    func setContext(key: String, value: Any) {
        userContext[key] = value

        #if canImport(Sentry)
        SentrySDK.configureScope { scope in
            scope.setContext(value: [key: value], key: "app")
        }
        #endif

        #if canImport(FirebaseCrashlytics)
        Crashlytics.crashlytics().setCustomValue(value, forKey: key)
        #endif
    }

    /// Sets the current screen for context
    func setCurrentScreen(_ screenName: String) {
        setContext(key: "currentScreen", value: screenName)
        addBreadcrumb(category: "screen", message: "Viewing \(screenName)")
    }

    // MARK: - Performance Monitoring

    /// Starts a performance transaction
    func startTransaction(name: String, operation: String) -> Any? {
        #if canImport(Sentry)
        return SentrySDK.startTransaction(name: name, operation: operation)
        #else
        return nil
        #endif
    }

    /// Finishes a performance transaction
    func finishTransaction(_ transaction: Any?) {
        #if canImport(Sentry)
        if let span = transaction as? Span {
            span.finish()
        }
        #endif
    }

    // MARK: - App Lifecycle Events

    /// Call when app enters foreground
    func appDidBecomeActive() {
        addBreadcrumb(category: "app_lifecycle", message: "App became active")
    }

    /// Call when app enters background
    func appDidEnterBackground() {
        addBreadcrumb(category: "app_lifecycle", message: "App entered background")
    }

    /// Call when app will terminate
    func appWillTerminate() {
        addBreadcrumb(category: "app_lifecycle", message: "App will terminate")
    }

    /// Call on low memory warning
    func didReceiveMemoryWarning() {
        addBreadcrumb(
            category: "memory",
            message: "Low memory warning",
            level: .warning
        )
        captureMessage("Low memory warning received", level: .warning)
    }
}

// MARK: - Crash Reporting Provider
enum CrashReportingProvider {
    case sentry
    case firebaseCrashlytics
    case custom
    case none
}

// MARK: - Crash Reporting Level
enum CrashReportingLevel: String {
    case debug
    case info
    case warning
    case error
    case fatal

    #if canImport(Sentry)
    var sentryLevel: SentryLevel {
        switch self {
        case .debug: return .debug
        case .info: return .info
        case .warning: return .warning
        case .error: return .error
        case .fatal: return .fatal
        }
    }
    #endif
}

// MARK: - SwiftUI View Extension for Screen Tracking
import SwiftUI

extension View {
    /// Tracks screen views for crash reporting breadcrumbs
    func trackScreen(_ screenName: String) -> some View {
        self.onAppear {
            CrashReportingManager.shared.setCurrentScreen(screenName)
        }
    }
}

// MARK: - Error Extension
extension Error {
    /// Captures this error to crash reporting
    func capture(context: [String: Any]? = nil) {
        CrashReportingManager.shared.captureError(self, context: context)
    }
}
