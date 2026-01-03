import Foundation

enum AppConfig {
    // Toggle to switch between demo and production data sources.
    static let demoBadgeText = "DEMO"
    static let demoBannerText = "Demo data"

    // MARK: - Debug Mode
    static var isDebugMode: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    // MARK: - Crash Reporting (Sentry)
    /// Sentry DSN for crash reporting
    /// Set this to your Sentry project DSN from https://sentry.io
    /// Format: https://<key>@<org>.ingest.sentry.io/<project>
    static var sentryDSN: String? {
        // Check environment variable first (for CI/CD)
        if let envDSN = ProcessInfo.processInfo.environment["SENTRY_DSN"],
           !envDSN.isEmpty {
            return envDSN
        }

        // Check Info.plist
        if let plistDSN = Bundle.main.object(forInfoDictionaryKey: "SentryDSN") as? String,
           !plistDSN.isEmpty {
            return plistDSN
        }

        // Placeholder DSN - replace with your actual Sentry DSN from https://sentry.io
        return "https://examplePublicKey@o0.ingest.sentry.io/0"
    }

    static var isDemoMode: Bool {
        if let override = UserDefaults.standard.object(forKey: "occc_demo_mode") as? Bool {
            return override
        }

        if let envValue = ProcessInfo.processInfo.environment["OCCC_DEMO_MODE"],
           let parsed = bool(from: envValue) {
            return parsed
        }

        if let infoValue = Bundle.main.object(forInfoDictionaryKey: "OCCCDemoMode") {
            if let infoBool = infoValue as? Bool {
                return infoBool
            }
            if let infoString = infoValue as? String,
               let parsed = bool(from: infoString) {
                return parsed
            }
        }

        return AppEnvironment.demoModeDefault
    }

    static func setDemoModeOverride(_ enabled: Bool) {
        UserDefaults.standard.set(enabled, forKey: "occc_demo_mode")
    }

    static func clearDemoModeOverride() {
        UserDefaults.standard.removeObject(forKey: "occc_demo_mode")
    }

    private static func bool(from value: String) -> Bool? {
        switch value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "1", "true", "yes", "y":
            return true
        case "0", "false", "no", "n":
            return false
        default:
            return nil
        }
    }
}
