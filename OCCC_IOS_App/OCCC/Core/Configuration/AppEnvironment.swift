import Foundation

enum AppEnvironment {
    static let name: String = stringValue(
        envKey: "OCCC_ENVIRONMENT",
        plistKey: "OCCCEnvironment",
        fallback: "production"
    )

    static let apiBaseURL: URL = urlValue(
        envKey: "OCCC_API_BASE_URL",
        plistKey: "OCCCAPIBaseURL",
        fallback: "https://api.occc.net/v1/"
    )

    static let eventsBaseURL: URL = urlValue(
        envKey: "OCCC_EVENTS_BASE_URL",
        plistKey: "OCCCEventsBaseURL",
        fallback: "https://events.occc.net/includes/rest_v2/"
    )

    static let webSocketBaseURL: URL = urlValue(
        envKey: "OCCC_WEBSOCKET_BASE_URL",
        plistKey: "OCCCWebSocketBaseURL",
        fallback: "wss://api.occc.net/ws"
    )

    static let deepLinkBaseURL: URL = urlValue(
        envKey: "OCCC_DEEPLINK_BASE_URL",
        plistKey: "OCCCDeepLinkBaseURL",
        fallback: "https://occc.net/app"
    )

    static let concept3DBaseURL: URL = urlValue(
        envKey: "OCCC_CONCEPT3D_BASE_URL",
        plistKey: "OCCCConcept3DBaseURL",
        fallback: "https://map.concept3d.com/"
    )

    static let concept3DMapId: String = stringValue(
        envKey: "OCCC_CONCEPT3D_MAP_ID",
        plistKey: "OCCCConcept3DMapId",
        fallback: "771"
    )

    static let sslPinPrimary: String? = {
        let value = stringValue(
            envKey: "OCCC_SSL_PIN_PRIMARY",
            plistKey: "OCCCSSLPrimaryPin",
            fallback: ""
        )
        return value.isEmpty ? nil : value
    }()

    static let sslPinBackup: String? = {
        let value = stringValue(
            envKey: "OCCC_SSL_PIN_BACKUP",
            plistKey: "OCCCSSLBackupPin",
            fallback: ""
        )
        return value.isEmpty ? nil : value
    }()

    static var sslPinKeys: Set<String> {
        Set([sslPinPrimary, sslPinBackup].compactMap { $0 })
    }

    static var pinnedHosts: Set<String> {
        var hosts = Set<String>()
        if let host = apiBaseURL.host { hosts.insert(host) }
        if let host = eventsBaseURL.host { hosts.insert(host) }
        if let host = webSocketBaseURL.host { hosts.insert(host) }
        return hosts
    }

    static let demoModeDefault: Bool = boolValue(
        envKey: "OCCC_DEMO_MODE",
        plistKey: "OCCCDemoMode",
        fallback: false
    )

    static let authEnabled: Bool = boolValue(
        envKey: "OCCC_AUTH_ENABLED",
        plistKey: "OCCCAuthEnabled",
        fallback: true
    )

    static let liveDataEnabled: Bool = boolValue(
        envKey: "OCCC_LIVE_DATA_ENABLED",
        plistKey: "OCCCLiveDataEnabled",
        fallback: false
    )

    static let reportsEnabled: Bool = boolValue(
        envKey: "OCCC_REPORTS_ENABLED",
        plistKey: "OCCCReportsEnabled",
        fallback: false
    )

    static let universalLinkHosts: Set<String> = {
        guard let host = deepLinkBaseURL.host, !host.isEmpty else {
            return ["occc.net", "www.occc.net"]
        }

        var hosts = Set<String>()
        hosts.insert(host)

        if host.hasPrefix("www.") {
            hosts.insert(String(host.dropFirst(4)))
        } else {
            hosts.insert("www.\(host)")
        }

        return hosts
    }()

    private static func stringValue(envKey: String, plistKey: String, fallback: String) -> String {
        if let envValue = ProcessInfo.processInfo.environment[envKey],
           !envValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return envValue
        }

        if let plistValue = Bundle.main.object(forInfoDictionaryKey: plistKey) as? String,
           !plistValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return plistValue
        }

        return fallback
    }

    private static func boolValue(envKey: String, plistKey: String, fallback: Bool) -> Bool {
        if let envValue = ProcessInfo.processInfo.environment[envKey],
           let parsed = bool(from: envValue) {
            return parsed
        }

        if let infoValue = Bundle.main.object(forInfoDictionaryKey: plistKey) {
            if let infoBool = infoValue as? Bool {
                return infoBool
            }
            if let infoString = infoValue as? String,
               let parsed = bool(from: infoString) {
                return parsed
            }
        }

        return fallback
    }

    private static func urlValue(envKey: String, plistKey: String, fallback: String) -> URL {
        let rawValue = stringValue(envKey: envKey, plistKey: plistKey, fallback: fallback)
        return URL(string: rawValue) ?? URL(string: fallback)!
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
