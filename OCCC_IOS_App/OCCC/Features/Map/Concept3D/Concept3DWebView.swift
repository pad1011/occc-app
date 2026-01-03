import SwiftUI
import WebKit

// MARK: - Concept3D Configuration

/// Configuration for the OCCC Concept3D interactive map
struct Concept3DMapConfiguration {
    /// OCCC's Concept3D map ID
    static let mapId = AppEnvironment.concept3DMapId

    /// Base URL for the Concept3D map
    static let baseURL = AppEnvironment.concept3DBaseURL.absoluteString

    /// Default category IDs to display (from the OCCC map)
    static let defaultCategories: [String] = [
        "23516", "23505", "23506", "23534", "23538", "23565", "23566",
        "23512", "23573", "23576", "25938", "100557", "41840", "23533",
        "23535", "23567", "23577", "23579", "41837", "23569", "23570",
        "23572", "23578", "23581", "41839"
    ]

    // Query parameters for customization
    var categories: [String]
    var showSearch: Bool
    var showZoomControls: Bool
    var showLayerToggle: Bool
    var showDirections: Bool
    var centerLat: Double?
    var centerLng: Double?
    var zoomLevel: Int?
    var highlightLocationId: String?
    var hideHeader: Bool
    var hideFooter: Bool
    var markerBalloonHide: Bool // For custom marker handling

    init(
        categories: [String] = defaultCategories,
        showSearch: Bool = true,
        showZoomControls: Bool = true,
        showLayerToggle: Bool = true,
        showDirections: Bool = true,
        centerLat: Double? = nil,
        centerLng: Double? = nil,
        zoomLevel: Int? = nil,
        highlightLocationId: String? = nil,
        hideHeader: Bool = true,
        hideFooter: Bool = true,
        markerBalloonHide: Bool = false
    ) {
        self.categories = categories
        self.showSearch = showSearch
        self.showZoomControls = showZoomControls
        self.showLayerToggle = showLayerToggle
        self.showDirections = showDirections
        self.centerLat = centerLat
        self.centerLng = centerLng
        self.zoomLevel = zoomLevel
        self.highlightLocationId = highlightLocationId
        self.hideHeader = hideHeader
        self.hideFooter = hideFooter
        self.markerBalloonHide = markerBalloonHide
    }

    /// Builds the full URL with query parameters
    func buildURL() -> URL? {
        var components = URLComponents(string: Self.baseURL)
        var queryItems: [URLQueryItem] = []

        // Map ID
        queryItems.append(URLQueryItem(name: "id", value: Self.mapId))

        // Categories filter (using hash fragment format)
        // Note: Concept3D uses hash fragments for categories: #!ct/id1,id2,id3

        // Hide header/footer for cleaner mobile integration
        if hideHeader {
            queryItems.append(URLQueryItem(name: "hh", value: "1"))
        }
        if hideFooter {
            queryItems.append(URLQueryItem(name: "hf", value: "1"))
        }

        // Search visibility
        if !showSearch {
            queryItems.append(URLQueryItem(name: "hs", value: "1"))
        }

        // Zoom controls
        if !showZoomControls {
            queryItems.append(URLQueryItem(name: "hz", value: "1"))
        }

        // Layer toggle
        if !showLayerToggle {
            queryItems.append(URLQueryItem(name: "hl", value: "1"))
        }

        // Directions
        if !showDirections {
            queryItems.append(URLQueryItem(name: "hd", value: "1"))
        }

        // Center position
        if let lat = centerLat, let lng = centerLng {
            queryItems.append(URLQueryItem(name: "lat", value: String(lat)))
            queryItems.append(URLQueryItem(name: "lng", value: String(lng)))
        }

        // Zoom level
        if let zoom = zoomLevel {
            queryItems.append(URLQueryItem(name: "z", value: String(zoom)))
        }

        // Highlight specific location
        if let locationId = highlightLocationId {
            queryItems.append(URLQueryItem(name: "m", value: locationId))
        }

        // Marker balloon hide (for custom marker handling)
        if markerBalloonHide {
            queryItems.append(URLQueryItem(name: "mbh", value: "1"))
        }

        components?.queryItems = queryItems

        // Add categories as hash fragment
        if !categories.isEmpty {
            let categoriesString = categories.joined(separator: ",")
            if var urlString = components?.url?.absoluteString {
                urlString += "#!ct/\(categoriesString)"
                return URL(string: urlString)
            }
        }

        return components?.url
    }
}

// MARK: - Concept3D Event Types

/// Events that can be received from the Concept3D map
enum Concept3DMapEvent: Equatable {
    case mapReady
    case locationSelected(id: String, name: String)
    case directionsRequested(from: String?, to: String)
    case zoomChanged(level: Int)
    case floorChanged(floor: String)
    case error(message: String)
    case unknown(data: String)
}

// MARK: - WebView Security Configuration

/// Defines allowed domains for WebView navigation
private enum WebViewSecurityConfig {
    /// Domains allowed to load within the WebView
    static let allowedHosts: Set<String> = [
        "map.concept3d.com",
        "concept3d.com",
        "www.concept3d.com",
        "cdn.concept3d.com",
        "api.concept3d.com",
        "tiles.concept3d.com"
    ]

    /// Checks if a URL is allowed to load in the WebView
    static func isAllowedURL(_ url: URL?) -> Bool {
        guard let url = url, let host = url.host?.lowercased() else {
            return false
        }
        return allowedHosts.contains(host) || allowedHosts.contains(where: { host.hasSuffix(".\($0)") })
    }

    /// Checks if a URL should be opened externally in Safari
    static func shouldOpenExternally(_ url: URL?) -> Bool {
        guard let url = url else { return false }
        // Non-HTTP(S) schemes should always open externally
        guard let scheme = url.scheme?.lowercased(), ["http", "https"].contains(scheme) else {
            return true
        }
        // URLs not in our allowlist should open externally
        return !isAllowedURL(url)
    }
}

// MARK: - Concept3D WebView Coordinator

class Concept3DWebViewCoordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
    var parent: Concept3DWebView
    var onEvent: ((Concept3DMapEvent) -> Void)?

    init(_ parent: Concept3DWebView) {
        self.parent = parent
    }

    // MARK: - WKNavigationDelegate

    /// Intercepts navigation requests and enforces URL allowlist
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        let url = navigationAction.request.url

        // Allow initial load and same-document navigation
        if navigationAction.navigationType == .other || navigationAction.navigationType == .reload {
            if WebViewSecurityConfig.isAllowedURL(url) {
                decisionHandler(.allow)
            } else {
                decisionHandler(.cancel)
            }
            return
        }

        // Check if URL should open externally
        if WebViewSecurityConfig.shouldOpenExternally(url) {
            if let url = url {
                DispatchQueue.main.async {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
            }
            decisionHandler(.cancel)
            return
        }

        // Allow navigation within allowed domains
        if WebViewSecurityConfig.isAllowedURL(url) {
            decisionHandler(.allow)
        } else {
            decisionHandler(.cancel)
        }
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        parent.isLoading = true
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        parent.isLoading = false

        // Inject JavaScript to capture map events and send to native
        let script = """
        (function() {
            // Listen for postMessage events from Concept3D map
            window.addEventListener('message', function(event) {
                if (event.data && typeof event.data === 'object') {
                    window.webkit.messageHandlers.concept3dBridge.postMessage(JSON.stringify(event.data));
                }
            });

            // Notify native that map is ready
            window.webkit.messageHandlers.concept3dBridge.postMessage(JSON.stringify({type: 'mapReady'}));

            // Override console.log to capture map events (backup method)
            var originalLog = console.log;
            console.log = function() {
                originalLog.apply(console, arguments);
                if (arguments[0] && typeof arguments[0] === 'string' && arguments[0].includes('concept3d')) {
                    window.webkit.messageHandlers.concept3dBridge.postMessage(JSON.stringify({
                        type: 'log',
                        message: arguments[0]
                    }));
                }
            };
        })();
        """

        webView.evaluateJavaScript(script) { _, error in
            if let error = error {
                print("Error injecting Concept3D bridge script: \(error)")
            }
        }
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        parent.isLoading = false
        onEvent?(.error(message: error.localizedDescription))
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        parent.isLoading = false
        onEvent?(.error(message: error.localizedDescription))
    }

    // MARK: - WKScriptMessageHandler

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "concept3dBridge",
              let messageBody = message.body as? String,
              let data = messageBody.data(using: .utf8) else {
            return
        }

        do {
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                let event = parseEvent(from: json)
                onEvent?(event)
            }
        } catch {
            print("Error parsing Concept3D message: \(error)")
        }
    }

    private func parseEvent(from json: [String: Any]) -> Concept3DMapEvent {
        guard let type = json["type"] as? String else {
            return .unknown(data: String(describing: json))
        }

        switch type {
        case "mapReady":
            return .mapReady

        case "locationSelected", "markerClick":
            let id = json["id"] as? String ?? json["locationId"] as? String ?? ""
            let name = json["name"] as? String ?? json["locationName"] as? String ?? ""
            return .locationSelected(id: id, name: name)

        case "directionsRequested":
            let from = json["from"] as? String
            let to = json["to"] as? String ?? ""
            return .directionsRequested(from: from, to: to)

        case "zoomChanged":
            let level = json["zoom"] as? Int ?? json["level"] as? Int ?? 0
            return .zoomChanged(level: level)

        case "floorChanged":
            let floor = json["floor"] as? String ?? ""
            return .floorChanged(floor: floor)

        case "error":
            let message = json["message"] as? String ?? "Unknown error"
            return .error(message: message)

        default:
            return .unknown(data: String(describing: json))
        }
    }
}

// MARK: - Concept3D WebView (UIViewRepresentable)

struct Concept3DWebView: UIViewRepresentable {
    let configuration: Concept3DMapConfiguration
    @Binding var isLoading: Bool
    var onEvent: ((Concept3DMapEvent) -> Void)?

    // Actions that can be performed on the map
    @Binding var navigateToLocation: String?
    @Binding var showDirectionsTo: String?

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()

        // Enable JavaScript
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true
        config.defaultWebpagePreferences = preferences

        // Add message handler for native bridge
        let contentController = WKUserContentController()
        contentController.add(context.coordinator, name: "concept3dBridge")
        config.userContentController = contentController

        // Enable inline media playback (for any map media)
        config.allowsInlineMediaPlayback = true

        // Allow accelerometer/gyroscope for blue directional cone
        config.allowsAirPlayForMediaPlayback = false

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = false
        webView.scrollView.bounces = false
        webView.scrollView.isScrollEnabled = true
        webView.isOpaque = false
        webView.backgroundColor = .clear

        // Enable zoom/pan gestures
        webView.scrollView.bouncesZoom = false
        webView.scrollView.minimumZoomScale = 1.0
        webView.scrollView.maximumZoomScale = 1.0

        // Load the Concept3D map
        if let url = configuration.buildURL() {
            let request = URLRequest(url: url)
            webView.load(request)
        }

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // Handle navigation to specific location
        if let locationId = navigateToLocation {
            let script = "window.postMessage({type: 'navigateTo', locationId: '\(locationId)'}, '*');"
            webView.evaluateJavaScript(script, completionHandler: nil)
            DispatchQueue.main.async {
                self.navigateToLocation = nil
            }
        }

        // Handle directions request
        if let destinationId = showDirectionsTo {
            let script = "window.postMessage({type: 'showDirections', to: '\(destinationId)'}, '*');"
            webView.evaluateJavaScript(script, completionHandler: nil)
            DispatchQueue.main.async {
                self.showDirectionsTo = nil
            }
        }
    }

    func makeCoordinator() -> Concept3DWebViewCoordinator {
        let coordinator = Concept3DWebViewCoordinator(self)
        coordinator.onEvent = onEvent
        return coordinator
    }
}

// MARK: - SwiftUI Preview

#Preview {
    Concept3DWebView(
        configuration: Concept3DMapConfiguration(),
        isLoading: .constant(false),
        onEvent: { event in
            print("Map event: \(event)")
        },
        navigateToLocation: .constant(nil),
        showDirectionsTo: .constant(nil)
    )
}
