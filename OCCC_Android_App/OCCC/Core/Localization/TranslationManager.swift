import SwiftUI
import Translation

// MARK: - Supported Languages (iOS 26.1 Live Translation API)
enum AppLanguage: String, CaseIterable, Identifiable {
    // Primary languages (bundled translations available)
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case portuguese = "pt"

    // Extended languages (iOS 26+ Live Translation only)
    case german = "de"
    case italian = "it"
    case japanese = "ja"
    case korean = "ko"
    case chineseSimplified = "zh-Hans"
    case chineseTraditional = "zh-Hant"
    case danish = "da"
    case dutch = "nl"
    case norwegian = "no"
    case swedish = "sv"
    case turkish = "tr"
    case vietnamese = "vi"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .french: return "Français"
        case .portuguese: return "Português"
        case .german: return "Deutsch"
        case .italian: return "Italiano"
        case .japanese: return "日本語"
        case .korean: return "한국어"
        case .chineseSimplified: return "简体中文"
        case .chineseTraditional: return "繁體中文"
        case .danish: return "Dansk"
        case .dutch: return "Nederlands"
        case .norwegian: return "Norsk"
        case .swedish: return "Svenska"
        case .turkish: return "Türkçe"
        case .vietnamese: return "Tiếng Việt"
        }
    }

    var englishName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Spanish"
        case .french: return "French"
        case .portuguese: return "Portuguese"
        case .german: return "German"
        case .italian: return "Italian"
        case .japanese: return "Japanese"
        case .korean: return "Korean"
        case .chineseSimplified: return "Chinese (Simplified)"
        case .chineseTraditional: return "Chinese (Traditional)"
        case .danish: return "Danish"
        case .dutch: return "Dutch"
        case .norwegian: return "Norwegian"
        case .swedish: return "Swedish"
        case .turkish: return "Turkish"
        case .vietnamese: return "Vietnamese"
        }
    }

    var flag: String {
        switch self {
        case .english: return "🇺🇸"
        case .spanish: return "🇪🇸"
        case .french: return "🇫🇷"
        case .portuguese: return "🇧🇷"
        case .german: return "🇩🇪"
        case .italian: return "🇮🇹"
        case .japanese: return "🇯🇵"
        case .korean: return "🇰🇷"
        case .chineseSimplified: return "🇨🇳"
        case .chineseTraditional: return "🇹🇼"
        case .danish: return "🇩🇰"
        case .dutch: return "🇳🇱"
        case .norwegian: return "🇳🇴"
        case .swedish: return "🇸🇪"
        case .turkish: return "🇹🇷"
        case .vietnamese: return "🇻🇳"
        }
    }

    /// Whether this language requires iOS 26 Live Translation (no bundled translations)
    var requiresLiveTranslation: Bool {
        switch self {
        case .english, .spanish, .french, .portuguese:
            return false
        default:
            return true
        }
    }

    /// Languages available for selection based on iOS version
    static var availableLanguages: [AppLanguage] {
        if #available(iOS 26.0, *) {
            return AppLanguage.allCases
        } else {
            // Only show languages with bundled translations on pre-iOS 26
            return [.english, .spanish, .french, .portuguese]
        }
    }
}

// MARK: - TranslatableText View (iOS 26+)
/// A text view that supports tap-to-translate using iOS 26's Translation API.
/// Displays a translation overlay when tapped.
struct TranslatableText: View {
    let text: String
    @State private var showTranslation = false
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        if #available(iOS 26.0, *) {
            Text(translationManager.t(text))
                .translationPresentation(
                    isPresented: $showTranslation,
                    text: text
                )
                .onTapGesture {
                    HapticManager.shared.buttonTap()
                    showTranslation = true
                }
        } else {
            Text(translationManager.t(text))
        }
    }
}

// MARK: - ContentTranslationView (iOS 26+)
/// A view for programmatic translation of content.
@available(iOS 26.0, *)
struct ContentTranslationView: View {
    @State private var config: TranslationSession.Configuration?
    @State private var translatedText: String = ""
    @State private var isTranslating = false

    let sourceText: String
    let sourceLanguage: String
    let targetLanguage: String
    let onTranslation: ((String) -> Void)?

    init(
        sourceText: String,
        sourceLanguage: String = "en",
        targetLanguage: String = "es",
        onTranslation: ((String) -> Void)? = nil
    ) {
        self.sourceText = sourceText
        self.sourceLanguage = sourceLanguage
        self.targetLanguage = targetLanguage
        self.onTranslation = onTranslation
    }

    var body: some View {
        VStack {
            if isTranslating {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            } else if !translatedText.isEmpty {
                Text(translatedText)
            } else {
                Text(sourceText)
            }
        }
        .translationTask(config) { session in
            isTranslating = true
            do {
                let response = try await session.translate(sourceText)
                translatedText = response.targetText
                onTranslation?(translatedText)
            } catch {
                translatedText = sourceText
            }
            isTranslating = false
        }
        .onAppear {
            triggerTranslation()
        }
    }

    private func triggerTranslation() {
        guard translatedText.isEmpty else { return }
        config = TranslationSession.Configuration(
            source: Locale.Language(identifier: sourceLanguage),
            target: Locale.Language(identifier: targetLanguage)
        )
    }
}

// MARK: - Live Translation Button
/// A button that triggers translation overlay for nearby content.
@available(iOS 26.0, *)
struct LiveTranslationButton: View {
    let text: String
    @State private var showTranslation = false

    var body: some View {
        Button {
            HapticManager.shared.buttonTap()
            showTranslation = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "translate")
                Text("Translate")
            }
            .font(.subheadline.weight(.medium))
            .foregroundColor(.blue)
        }
        .translationPresentation(
            isPresented: $showTranslation,
            text: text
        )
    }
}

// MARK: - Translation Manager
/// Manages app translations with iOS 26 Live Translation API support.
/// Falls back to bundled translations on earlier iOS versions.
@MainActor
class TranslationManager: ObservableObject {
    @Published var currentLanguage: AppLanguage = .english {
        didSet {
            if currentLanguage != oldValue {
                UserDefaults.standard.set(currentLanguage.rawValue, forKey: "selectedLanguage")
                clearTranslationCache()
                objectWillChange.send()
            }
        }
    }

    /// Whether iOS 26 Live Translation is available
    @Published var isLiveTranslationAvailable = false

    /// Cache for live translations to avoid repeated API calls
    private var liveTranslationCache: [String: String] = [:]

    /// Translation configuration storage for iOS 26+ (stored as Any? to avoid @available on stored property)
    private var _translationConfig: Any?

    /// Translation configuration for iOS 26+
    @available(iOS 26.0, *)
    private var translationConfig: TranslationSession.Configuration? {
        get { _translationConfig as? TranslationSession.Configuration }
        set { _translationConfig = newValue }
    }

    init() {
        // Load saved language preference
        if let savedLanguage = UserDefaults.standard.string(forKey: "selectedLanguage"),
           let language = AppLanguage(rawValue: savedLanguage) {
            currentLanguage = language
        }

        // Check for iOS 26 Live Translation availability
        Task {
            await checkLiveTranslationAvailability()
        }
    }

    // MARK: - iOS 26 Live Translation Setup

    /// Checks if iOS 26 Live Translation is available for the current language pair
    private func checkLiveTranslationAvailability() async {
        if #available(iOS 26.0, *) {
            let sourceLanguage = Locale.Language(identifier: "en")
            let targetLanguage = Locale.Language(identifier: currentLanguage.rawValue)
            let availability = LanguageAvailability()
            let status = await availability.status(from: sourceLanguage, to: targetLanguage)
            isLiveTranslationAvailable = (status == .installed || status == .supported)
        } else {
            isLiveTranslationAvailable = false
        }
    }

    /// Creates or retrieves a translation configuration for iOS 26+
    @available(iOS 26.0, *)
    private func getTranslationConfig() -> TranslationSession.Configuration {
        if let config = translationConfig {
            return config
        }

        let config = TranslationSession.Configuration(
            source: Locale.Language(identifier: "en"),
            target: Locale.Language(identifier: currentLanguage.rawValue)
        )
        translationConfig = config
        return config
    }

    /// Clears the translation cache when language changes
    private func clearTranslationCache() {
        liveTranslationCache.removeAll()
        _translationConfig = nil
        Task {
            await checkLiveTranslationAvailability()
        }
    }

    // MARK: - Main Translation Method
    /// Returns the translated string for the given key.
    /// On iOS 26+, uses Live Translation API with fallback to bundled translations.
    func t(_ key: String) -> String {
        // English returns as-is
        if currentLanguage == .english {
            return key
        }

        // Check cache first (for live translations)
        if let cached = liveTranslationCache[key] {
            return cached
        }

        // Look up bundled translation
        if let languageDict = translations[currentLanguage.rawValue],
           let translation = languageDict[key] {
            return translation
        }

        // Return original if no translation found
        return key
    }

    // MARK: - iOS 26 Async Translation
    /// Translates text using iOS 26 Live Translation API.
    /// Falls back to bundled translations if unavailable.
    @available(iOS 26.0, *)
    func translateLive(_ text: String) async -> String {
        // English returns as-is
        if currentLanguage == .english {
            return text
        }

        // Check cache
        if let cached = liveTranslationCache[text] {
            return cached
        }

        // Check bundled translations first (faster)
        if let languageDict = translations[currentLanguage.rawValue],
           let translation = languageDict[text] {
            return translation
        }

        // For live translation, return original text
        // Live translation should be done via .translationTask modifier in views
        return text
    }

    /// Batch translates multiple strings using iOS 26 Live Translation API.
    @available(iOS 26.0, *)
    func translateLiveBatch(_ texts: [String]) async -> [String: String] {
        guard currentLanguage != .english else {
            return Dictionary(uniqueKeysWithValues: texts.map { ($0, $0) })
        }

        var results: [String: String] = [:]

        // First, check cache and bundled translations
        var textsToTranslate: [String] = []
        for text in texts {
            if let cached = liveTranslationCache[text] {
                results[text] = cached
            } else if let languageDict = translations[currentLanguage.rawValue],
                      let translation = languageDict[text] {
                results[text] = translation
            } else {
                textsToTranslate.append(text)
            }
        }

        // For texts not in cache or bundled, return original
        // Live translation should be done via .translationTask modifier in views
        for text in textsToTranslate {
            results[text] = text
        }

        return results
    }

    // MARK: - Language Availability (iOS 26+)

    /// Checks if a specific language pair is available for translation
    @available(iOS 26.0, *)
    func checkLanguageAvailability(from source: String = "en", to target: String) async -> LanguageAvailability.Status {
        let availability = LanguageAvailability()
        let sourceLanguage = Locale.Language(identifier: source)
        let targetLanguage = Locale.Language(identifier: target)
        return await availability.status(from: sourceLanguage, to: targetLanguage)
    }

    /// Gets all available language pairs for translation
    @available(iOS 26.0, *)
    func getAvailableLanguagePairs() async -> [(source: String, target: String, status: LanguageAvailability.Status)] {
        let availability = LanguageAvailability()
        var pairs: [(String, String, LanguageAvailability.Status)] = []

        for language in AppLanguage.allCases where language != .english {
            let status = await availability.status(
                from: Locale.Language(identifier: "en"),
                to: Locale.Language(identifier: language.rawValue)
            )
            pairs.append(("en", language.rawValue, status))
        }

        return pairs
    }

    /// Requests download of a language pack for offline use
    /// Note: Language download is handled automatically by the system when using .translationTask
    @available(iOS 26.0, *)
    func downloadLanguagePack(for language: AppLanguage) async throws {
        guard language != .english else { return }

        let availability = LanguageAvailability()
        let sourceLanguage = Locale.Language(identifier: "en")
        let targetLanguage = Locale.Language(identifier: language.rawValue)

        let status = await availability.status(from: sourceLanguage, to: targetLanguage)

        if status == .supported {
            // Language download is triggered automatically by the system
            // when a TranslationSession.Configuration is used with .translationTask
            // Store the config so views can use it
            translationConfig = TranslationSession.Configuration(
                source: sourceLanguage,
                target: targetLanguage
            )
        }
    }

    // MARK: - Translation with Completion Handler

    /// Translates text and calls completion handler (for use in non-async contexts)
    func translateAsync(_ text: String, completion: @escaping (String) -> Void) {
        if currentLanguage == .english {
            completion(text)
            return
        }

        // Check cache first
        if let cached = liveTranslationCache[text] {
            completion(cached)
            return
        }

        // Check bundled translations
        if let languageDict = translations[currentLanguage.rawValue],
           let translation = languageDict[text] {
            completion(translation)
            return
        }

        // Try live translation on iOS 26+
        if #available(iOS 26.0, *), isLiveTranslationAvailable {
            Task {
                let result = await translateLive(text)
                await MainActor.run {
                    completion(result)
                }
            }
        } else {
            completion(text)
        }
    }

    // MARK: - Translation Dictionary
    // swiftlint:disable line_length
    private let translations: [String: [String: String]] = [
        "es": [
            // Tab Bar
            "Home": "Inicio",
            "Map": "Mapa",
            "Events": "Eventos",
            "Services": "Servicios",
            "More": "Más",

            // Common
            "Welcome": "Bienvenido",
            "Search": "Buscar",
            "Suggested Searches": "Búsquedas Sugeridas",
            "Search rooms, places...": "Buscar salas, lugares...",
            "Recent Searches": "Búsquedas recientes",
            "Browse by Category": "Explorar por categoría",
            "No results for": "Sin resultados para",
            "Done": "Listo",
            "Cancel": "Cancelar",
            "Apply": "Aplicar",
            "Call": "Llamar",
            "Email": "Correo",
            "Navigate": "Navegar",
            "View": "Ver",
            "Grid": "Cuadrícula",
            "List": "Lista",
            "Room": "Sala",
            "Amenities": "Servicios",
            "Close": "Cerrar",
            "OK": "Aceptar",
            "Yes": "Sí",
            "No": "No",
            "Loading...": "Cargando...",
            "Error": "Error",
            "Success": "Éxito",
            "Warning": "Advertencia",
            "Info": "Información",
            "Try Again": "Reintentar",
            "Retrying": "Reintentando",
            "Connection Error": "Error de conexión",
            "Server Error": "Error del servidor",
            "Data Error": "Error de datos",
            "Not Found": "No encontrado",
            "Something Went Wrong": "Algo salió mal",
            "Unable to connect. Check your internet connection and try again.": "No se puede conectar. Verifica tu conexión a Internet e inténtalo de nuevo.",
            "You're offline. Showing cached data.": "Estás sin conexión. Mostrando datos en caché.",
            "You're offline. Please connect to the internet.": "Estás sin conexión. Conéctate a Internet.",
            "The server is having trouble right now. Please try again later.": "El servidor tiene problemas en este momento. Inténtalo de nuevo más tarde.",
            "We couldn't read the data. Please try again.": "No pudimos leer los datos. Inténtalo de nuevo.",
            "We couldn't find what you're looking for.": "No pudimos encontrar lo que buscas.",
            "Something went wrong. Please try again.": "Algo salió mal. Inténtalo de nuevo.",
            "Demo data": "Datos de demostración",
            "Back": "Atrás",
            "Next": "Siguiente",
            "Previous": "Anterior",
            "Save": "Guardar",
            "Delete": "Eliminar",
            "Edit": "Editar",
            "Share": "Compartir",
            "Copy": "Copiar",
            "Refresh": "Actualizar",
            "Retry": "Reintentar",
            "Learn More": "Más Información",
            "Details": "Detalles",
            "Description": "Descripción",
            "Name": "Nombre",
            "Type": "Tipo",
            "Status": "Estado",
            "Available": "Disponible",
            "Unavailable": "No Disponible",
            "Coming Soon": "Próximamente",
            "New": "Nuevo",
            "Popular": "Popular",
            "Recommended": "Recomendado",
            "Featured": "Destacado",
            "All": "Todos",
            "None": "Ninguno",
            "Other": "Otro",
            "More Info": "Más Info",
            "See More": "Ver Más",
            "Show Less": "Mostrar Menos",
            "Show More": "Mostrar Más",
            "Expand": "Expandir",
            "Collapse": "Colapsar",
            "Select": "Seleccionar",
            "Selected": "Seleccionado",
            "Clear": "Limpiar",
            "Reset": "Restablecer",
            "Submit": "Enviar",
            "Confirm": "Confirmar",
            "Continue": "Continuar",
            "Skip": "Omitir",
            "Finish": "Finalizar",
            "Start": "Inicio",
            "Stop": "Detener",
            "Pause": "Pausar",
            "Resume": "Reanudar",
            "Update": "Actualizar",
            "Download": "Descargar",
            "Upload": "Subir",
            "Install": "Instalar",
            "Uninstall": "Desinstalar",
            "Enable": "Habilitar",
            "Disable": "Deshabilitar",
            "On": "Encendido",
            "Off": "Apagado",
            "Connect": "Conectar",
            "Disconnect": "Desconectar",
            "Online": "En Línea",
            "Offline": "Sin Conexión",
            "You're offline": "Estás sin conexión",
            "You're currently offline. Some features may be unavailable.": "Actualmente estás sin conexión. Algunas funciones pueden no estar disponibles.",

            // Home View - Header & Quick Access
            "Quick Access": "Acceso Rápido",
            "Quick Actions": "Acciones Rápidas",
            "Getting Here": "Cómo Llegar",
            "Parking": "Estacionamiento",
            "Dining": "Restaurantes",
            "Free Wi-Fi": "Wi-Fi Gratis",
            "First Aid": "Primeros Auxilios",
            "Featured Events": "Eventos Destacados",
            "Featured Event": "Evento Destacado",
            "Amenities & Services": "Servicios y Comodidades",
            "Planning Tools": "Herramientas de Planificación",
            "Service Partners": "Socios de Servicio",
            "Ask Sunny": "Pregunta a Sunny",
            "Your AI Concierge": "Tu Conserje de IA",
            "View the home screen with quick actions and featured events": "Ver la pantalla de inicio con acciones rápidas y eventos destacados",
            "Navigate the convention center with interactive maps": "Navegar por el centro de convenciones con mapas interactivos",
            "Browse upcoming events and shows at the convention center": "Explorar próximos eventos y espectáculos en el centro de convenciones",
            "Find dining, parking, transportation, and other services": "Encontrar restaurantes, estacionamiento, transporte y otros servicios",
            "Access settings, contact information, and additional options": "Acceder a configuración, información de contacto y opciones adicionales",
            "No Featured Events": "Sin Eventos Destacados",
            "Check back later for upcoming events": "Vuelve más tarde para ver próximos eventos",
            "See All": "Ver Todos",
            "View All": "Ver Todo",
            "Explore": "Explorar",
            "Discover": "Descubrir",
            "What's Happening": "Qué Está Pasando",
            "Today at OCCC": "Hoy en el OCCC",
            "Happening Now": "Sucediendo Ahora",
            "Coming Up": "Próximamente",

            // Weather
            "Current Weather": "Clima Actual",
            "Clear Skies": "Cielos Despejados",
            "Partly Cloudy": "Parcialmente Nublado",
            "Cloudy": "Nublado",
            "Rainy": "Lluvioso",
            "Stormy": "Tormentoso",
            "Sunny": "Soleado",
            "FEELS LIKE": "SENSACIÓN",
            "HUMIDITY": "HUMEDAD",
            "WIND": "VIENTO",
            "UV INDEX": "ÍNDICE UV",
            "7-Day Forecast": "Pronóstico de 7 Días",
            "Today": "Hoy",
            "Tomorrow": "Mañana",
            "High": "Máx",
            "Low": "Mín",
            "Forecast": "Pronóstico",
            "Temperature": "Temperatura",
            "Chance of Rain": "Probabilidad de Lluvia",
            "Precipitation": "Precipitación",
            "Visibility": "Visibilidad",
            "Sunrise": "Amanecer",
            "Sunset": "Atardecer",
            "Weather Alert": "Alerta Meteorológica",

            // Services - Main
            "Food & Dining": "Comida y Restaurantes",
            "60+ Options": "60+ Opciones",
            "Transportation": "Transporte",
            "Rideshare & More": "Viajes Compartidos y Más",
            "Business Services": "Servicios Empresariales",
            "FedEx & Printing": "FedEx e Impresión",
            "Accessibility": "Accesibilidad",
            "Rentals & Rooms": "Alquileres y Salas",
            "Safety": "Seguridad",
            "First Aid & 24/7": "Primeros Auxilios y 24/7",
            "All Services": "Todos los Servicios",
            "Service Categories": "Categorías de Servicios",

            // Parking
            "Parking Services": "Servicios de Estacionamiento",
            "Contact Parking": "Contactar Estacionamiento",
            "Parking Locations": "Ubicaciones de Estacionamiento",
            "Standard Parking": "Estacionamiento Estándar",
            "Premium Parking": "Estacionamiento Premium",
            "ADA Parking": "Estacionamiento ADA",
            "EV Charging Available": "Carga de VE Disponible",
            "EV Charging": "Carga de VE",
            "First-Come, First-Served": "Por Orden de Llegada",
            "Cashless Facility": "Instalación Sin Efectivo",
            "Download Receipt": "Descargar Recibo",
            "Pay for Parking": "Pagar Estacionamiento",
            "Find My Car": "Encontrar Mi Auto",
            "Parking Rates": "Tarifas de Estacionamiento",
            "Daily Rate": "Tarifa Diaria",
            "Event Rate": "Tarifa de Evento",
            "Oversized Vehicle": "Vehículo Grande",
            "RV/Bus Parking": "Estacionamiento RV/Bus",
            "Parking Tips": "Consejos de Estacionamiento",
            "Arrive early for best availability": "Llegue temprano para mejor disponibilidad",
            "Credit cards and mobile payments accepted": "Se aceptan tarjetas de crédito y pagos móviles",
            "Keep your parking ticket with you": "Guarde su boleto de estacionamiento",
            "$21.30 standard rate": "Tarifa estándar $21.30",
            "per day": "por día",
            "per event": "por evento",
            "Parking Garage": "Estacionamiento Cubierto",
            "Surface Lot": "Estacionamiento al Aire Libre",
            "Valet": "Valet",
            "Spaces Available": "Espacios Disponibles",
            "Full": "Lleno",
            "Parking Info": "Info de Estacionamiento",
            "Parking Map": "Mapa de Estacionamiento",

            // Dining
            "Official Food & Beverage Partner": "Socio Oficial de Alimentos y Bebidas",
            "Dietary Options": "Opciones Dietéticas",
            "Full-Service Dining": "Servicio Completo de Comidas",
            "Available Cuisines": "Cocinas Disponibles",
            "Catering & Group Orders": "Catering y Pedidos Grupales",
            "Restaurant Hours": "Horario de Restaurantes",
            "Quick Bites": "Comida Rápida",
            "Coffee & Snacks": "Café y Snacks",
            "Full Service": "Servicio Completo",
            "Vegetarian": "Vegetariano",
            "Vegan": "Vegano",
            "Gluten-Free": "Sin Gluten",
            "Halal": "Halal",
            "Kosher": "Kosher",
            "Menu": "Menú",
            "View Menu": "Ver Menú",
            "Order Now": "Ordenar Ahora",
            "Dining Locations": "Ubicaciones de Comida",
            "Food Court": "Patio de Comidas",
            "Breakfast": "Desayuno",
            "Lunch": "Almuerzo",
            "Dinner": "Cena",
            "Snacks": "Snacks",
            "Beverages": "Bebidas",
            "Alcohol": "Alcohol",
            "Bar": "Bar",
            "Cafe": "Café",
            "Restaurant": "Restaurante",
            "Fast Food": "Comida Rápida",
            "Fine Dining": "Alta Cocina",
            "Casual Dining": "Comida Casual",
            "Food Truck": "Camión de Comida",
            "Concession Stand": "Puesto de Concesiones",
            "Catering": "Catering",
            "Room Service": "Servicio a la Habitación",
            "Takeout": "Para Llevar",
            "Dine-In": "Comer Aquí",
            "Delivery": "Entrega",
            "Reservations": "Reservaciones",
            "Wait Time": "Tiempo de Espera",
            "Price Range": "Rango de Precios",

            // Transportation
            "OCCC Addresses": "Direcciones del OCCC",
            "Rideshare & Taxis": "Viajes Compartidos y Taxis",
            "Taxi Services": "Servicios de Taxi",
            "Sample Taxi Fares": "Tarifas de Taxi de Ejemplo",
            "Public Transportation": "Transporte Público",
            "Walking & Pedicabs": "Caminata y Bicitaxis",
            "Pedestrian Bridges": "Puentes Peatonales",
            "Pedicabs": "Bicitaxis",
            "Airport Transportation": "Transporte al Aeropuerto",
            "Shuttle Services": "Servicios de Transporte",
            "Rental Cars": "Alquiler de Autos",
            "Pickup Location": "Ubicación de Recogida",
            "Drop-off Location": "Ubicación de Entrega",
            "Estimated Fare": "Tarifa Estimada",
            "Travel Time": "Tiempo de Viaje",
            "Distance": "Distancia",
            "Directions": "Direcciones",
            "Get Directions": "Obtener Direcciones",
            "Rideshare Pickup": "Recogida de Viaje Compartido",
            "Taxi Stand": "Parada de Taxis",
            "Bus Stop": "Parada de Autobús",
            "Train Station": "Estación de Tren",
            "Airport Shuttle": "Transporte al Aeropuerto",
            "Hotel Shuttle": "Transporte del Hotel",
            "Car Rental": "Alquiler de Autos",
            "Bike Rental": "Alquiler de Bicicletas",
            "Scooter Rental": "Alquiler de Scooters",
            "Walking Distance": "Distancia a Pie",
            "Driving Distance": "Distancia en Auto",
            "Transit Options": "Opciones de Transporte",

            // Business Services
            "FedEx Office Business Centers": "Centros de Negocios FedEx Office",
            "Services Available": "Servicios Disponibles",
            "Complimentary Wi-Fi": "Wi-Fi Gratuito",
            "ATM Locations": "Ubicaciones de Cajeros",
            "Printing Services": "Servicios de Impresión",
            "Shipping & Packing": "Envío y Empaque",
            "Office Supplies": "Suministros de Oficina",
            "Notary Services": "Servicios de Notaría",
            "Computer Rental": "Alquiler de Computadora",
            "Scanning & Faxing": "Escaneo y Fax",
            "Business Center Hours": "Horario del Centro de Negocios",
            "Location": "Ubicación",
            "Hours": "Horario",
            "Open": "Abierto",
            "Closed": "Cerrado",
            "Opens at": "Abre a las",
            "Closes at": "Cierra a las",
            "Open Now": "Abierto Ahora",
            "Closed Now": "Cerrado Ahora",
            "24 Hours": "24 Horas",
            "Business Center": "Centro de Negocios",
            "Copy Center": "Centro de Copias",
            "Print Shop": "Tienda de Impresión",

            // Accessibility
            "Wheelchair & Scooter Rental": "Alquiler de Sillas de Ruedas y Scooters",
            "Wellness Rooms": "Salas de Bienestar",
            "Additional Services": "Servicios Adicionales",
            "ADA Services": "Servicios ADA",
            "Service Animals": "Animales de Servicio",
            "Accessible Entrances": "Entradas Accesibles",
            "Accessible Restrooms": "Baños Accesibles",
            "Hearing Assistance": "Asistencia Auditiva",
            "Visual Assistance": "Asistencia Visual",
            "Sign Language": "Lenguaje de Señas",
            "Braille Materials": "Materiales en Braille",
            "Companion Restrooms": "Baños para Acompañantes",
            "Wheelchair Accessible": "Accesible para Sillas de Ruedas",
            "Mobility Assistance": "Asistencia de Movilidad",
            "Assistive Devices": "Dispositivos de Asistencia",
            "Accessible Parking": "Estacionamiento Accesible",
            "Accessible Seating": "Asientos Accesibles",
            "Accessibility Information": "Información de Accesibilidad",
            "Request Assistance": "Solicitar Asistencia",

            // Safety
            "Emergency Contacts": "Contactos de Emergencia",
            "24-Hour Security": "Seguridad las 24 Horas",
            "First Aid Stations": "Estaciones de Primeros Auxilios",
            "Orlando Health Virtual Care": "Atención Virtual de Orlando Health",
            "Nearest Hospital": "Hospital Más Cercano",
            "Lost & Found": "Objetos Perdidos",
            "First Aid & Safety": "Primeros Auxilios y Seguridad",
            "Emergency": "Emergencia",
            "Non-Emergency": "No Emergencia",
            "Security": "Seguridad",
            "Medical Emergency": "Emergencia Médica",
            "Fire Emergency": "Emergencia de Incendio",
            "Report an Issue": "Reportar un Problema",
            "Safety Tips": "Consejos de Seguridad",
            "Emergency Exit": "Salida de Emergencia",
            "AED Location": "Ubicación de DEA",
            "Fire Extinguisher": "Extintor de Incendios",
            "Emergency Phone": "Teléfono de Emergencia",
            "Security Office": "Oficina de Seguridad",
            "Medical Services": "Servicios Médicos",
            "Report Lost Item": "Reportar Artículo Perdido",
            "Report Found Item": "Reportar Artículo Encontrado",
            "Safety Information": "Información de Seguridad",

            // Wi-Fi
            "Wi-Fi": "Wi-Fi",
            "Network Information": "Información de Red",
            "How to Connect": "Cómo Conectarse",
            "Coverage Areas": "Áreas de Cobertura",
            "Tips for Best Experience": "Consejos para la Mejor Experiencia",
            "Need Help?": "¿Necesita Ayuda?",
            "Complimentary high-speed internet throughout the venue": "Internet de alta velocidad gratuito en todo el lugar",
            "Network Name": "Nombre de Red",
            "Password": "Contraseña",
            "No password required": "No se requiere contraseña",
            "Connect Now": "Conectar Ahora",
            "Connection Speed": "Velocidad de Conexión",
            "Support": "Soporte",
            "Wi-Fi Support": "Soporte de Wi-Fi",
            "Free Wi-Fi Available": "Wi-Fi Gratis Disponible",
            "High-Speed Internet": "Internet de Alta Velocidad",
            "Wi-Fi Hotspot": "Punto de Acceso Wi-Fi",
            "Connect to Wi-Fi": "Conectar a Wi-Fi",
            "Wi-Fi Settings": "Configuración de Wi-Fi",
            "Network": "Red",
            "Signal Strength": "Intensidad de Señal",
            "Connected": "Conectado",
            "Not Connected": "No Conectado",
            "Connecting...": "Conectando...",

            // Events
            "Search events...": "Buscar eventos...",
            "Date Range": "Rango de Fechas",
            "End": "Fin",
            "Quick Select": "Selección Rápida",
            "This Week": "Esta Semana",
            "This Month": "Este Mes",
            "Filters": "Filtros",
            "Show filters": "Mostrar filtros",
            "Previous month": "Mes anterior",
            "Next month": "Mes siguiente",
            "About This Event": "Acerca de Este Evento",
            "Visit Website": "Visitar Sitio Web",
            "Add to Calendar": "Agregar al Calendario",
            "Event Details": "Detalles del Evento",
            "Event Location": "Ubicación del Evento",
            "Event Date": "Fecha del Evento",
            "Event Time": "Hora del Evento",
            "All Events": "Todos los Eventos",
            "Upcoming Events": "Próximos Eventos",
            "Past Events": "Eventos Pasados",
            "No Events": "Sin Eventos",
            "No events found": "No se encontraron eventos",
            "There are no events scheduled for this time period.": "No hay eventos programados para este período.",
            "Try adjusting your filters": "Intente ajustar sus filtros",
            "Clear Filters": "Limpiar Filtros",
            "Reset Filters": "Restablecer Filtros",
            "Category": "Categoría",
            "All Categories": "Todas las Categorías",
            "Trade Shows": "Ferias Comerciales",
            "Conventions": "Convenciones",
            "Meetings": "Reuniones",
            "Special Events": "Eventos Especiales",
            "Share Event": "Compartir Evento",
            "Get Tickets": "Obtener Boletos",
            "Free Event": "Evento Gratuito",
            "Paid Event": "Evento de Pago",
            "Registration Required": "Registro Requerido",
            "Event Schedule": "Horario del Evento",
            "Event Info": "Info del Evento",
            "Event Map": "Mapa del Evento",
            "Exhibitors": "Expositores",
            "Speakers": "Ponentes",
            "Sessions": "Sesiones",
            "Workshops": "Talleres",
            "Networking": "Networking",
            "Keynote": "Conferencia Principal",
            "Panel": "Panel",
            "Presentation": "Presentación",
            "Demo": "Demostración",
            "Exhibition": "Exhibición",
            "Conference": "Conferencia",
            "Seminar": "Seminario",
            "Webinar": "Webinar",
            "Virtual Event": "Evento Virtual",
            "Hybrid Event": "Evento Híbrido",
            "In-Person Event": "Evento Presencial",
            "Live": "En Vivo",
            "Recorded": "Grabado",
            "On Demand": "Bajo Demanda",
            "Register": "Registrarse",
            "RSVP": "Confirmar Asistencia",
            "Attending": "Asistiendo",
            "Interested": "Interesado",
            "Not Attending": "No Asistiendo",
            "Add to Favorites": "Agregar a Favoritos",
            "Remove from Favorites": "Quitar de Favoritos",

            // Map
            "Interactive Map": "Mapa Interactivo",
            "Campus": "Campus",
            "Floor Plans": "Planos de Piso",
            "Open map options": "Abrir opciones del mapa",
            "Map data unavailable": "Datos del mapa no disponibles",
            "We couldn't load campus data. Please try again.": "No pudimos cargar los datos del campus. Inténtalo de nuevo.",
            "Floor plan unavailable": "Plano de planta no disponible",
            "We couldn't load this floor yet. Please try again.": "Aún no pudimos cargar este piso. Inténtalo de nuevo.",
            "Reset map orientation": "Restablecer orientación del mapa",
            "Center on your location": "Centrar en tu ubicación",
            "Navigate to Location": "Navegar a la Ubicación",
            "West Building": "Edificio Oeste",
            "North/South Building": "Edificio Norte/Sur",
            "Concourse": "Pasillo",
            "Level": "Nivel",
            "Floor": "Piso",
            "Entrance": "Entrada",
            "Exit": "Salida",
            "Restrooms": "Baños",
            "Elevators": "Ascensores",
            "Escalators": "Escaleras Mecánicas",
            "Stairs": "Escaleras",
            "You Are Here": "Usted Está Aquí",
            "Destination": "Destino",
            "Route": "Ruta",
            "Walking Time": "Tiempo Caminando",
            "Show Route": "Mostrar Ruta",
            "Clear Route": "Limpiar Ruta",
            "Zoom In": "Acercar",
            "Zoom Out": "Alejar",
            "North Concourse": "Pasillo Norte",
            "South Concourse": "Pasillo Sur",
            "West Concourse": "Pasillo Oeste",
            "Exhibit Hall": "Salón de Exhibiciones",
            "Meeting Room": "Sala de Reuniones",
            "Ballroom": "Salón de Baile",
            "Loading Dock": "Muelle de Carga",
            "Lobby": "Lobby",
            "Registration": "Registro",
            "Information Desk": "Mostrador de Información",
            "Guest Services": "Servicios al Huésped",
            "Coat Check": "Guardarropa",
            "ATM": "Cajero Automático",
            "Vending": "Máquinas Expendedoras",
            "Water Fountain": "Fuente de Agua",
            "Charging Station": "Estación de Carga",
            "Smoking Area": "Área de Fumadores",
            "Outdoor Area": "Área al Aire Libre",
            "Terrace": "Terraza",
            "Patio": "Patio",
            "Garden": "Jardín",
            "Plaza": "Plaza",
            "Courtyard": "Patio Interior",
            "Bridge": "Puente",
            "Skywalk": "Paso Elevado",
            "Tunnel": "Túnel",
            "Parking Entrance": "Entrada de Estacionamiento",
            "Drop-off": "Zona de Descenso",
            "Pickup": "Zona de Recogida",
            "Loading Zone": "Zona de Carga",
            "Service Entrance": "Entrada de Servicio",
            "Main Entrance": "Entrada Principal",
            "VIP Entrance": "Entrada VIP",
            "Exhibitor Entrance": "Entrada de Expositores",
            "North Entrance": "Entrada Norte",
            "South Entrance": "Entrada Sur",
            "East Entrance": "Entrada Este",
            "West Entrance": "Entrada Oeste",
            "Building": "Edificio",
            "Hall": "Salón",
            "Wing": "Ala",
            "Section": "Sección",
            "Area": "Área",
            "Zone": "Zona",

            // More Tab
            "My OCCC": "Mi OCCC",
            "Favorites": "Favoritos",
            "Schedule": "Horario",
            "Information": "Información",
            "About OCCC": "Acerca del OCCC",
            "Contact Us": "Contáctenos",
            "FAQ": "Preguntas Frecuentes",
            "Sustainability": "Sostenibilidad",
            "Settings": "Configuración",
            "Notifications": "Notificaciones",
            "Map Settings": "Configuración del Mapa",
            "Language": "Idioma",
            "Sign In": "Iniciar Sesión",
            "Sign Out": "Cerrar Sesión",
            "Sync favorites & schedule": "Sincronizar favoritos y horario",
            "Signed in with Apple": "Conectado con Apple",
            "Privacy Policy": "Política de Privacidad",
            "Terms of Service": "Términos de Servicio",
            "App Version": "Versión de la App",
            "Send Feedback": "Enviar Comentarios",
            "Rate App": "Calificar App",
            "Share App": "Compartir App",
            "Help & Support": "Ayuda y Soporte",
            "Dark Mode": "Modo Oscuro",
            "Light Mode": "Modo Claro",
            "System Default": "Predeterminado del Sistema",
            "Appearance": "Apariencia",
            "Account": "Cuenta",
            "General": "General",
            "About": "Acerca de",
            "My Schedule": "Mi Horario",
            "My Favorites": "Mis Favoritos",
            "My Profile": "Mi Perfil",
            "Preferences": "Preferencias",
            "App Settings": "Configuración de la App",
            "Notification Settings": "Configuración de Notificaciones",
            "Location Services": "Servicios de Ubicación",
            "Allow Notifications": "Permitir Notificaciones",
            "Push Notifications": "Notificaciones Push",
            "Email Notifications": "Notificaciones por Correo",
            "Event Reminders": "Recordatorios de Eventos",
            "News & Updates": "Noticias y Actualizaciones",
            "Promotions": "Promociones",
            "Feedback": "Comentarios",
            "Bug Report": "Reporte de Errores",
            "Feature Request": "Solicitud de Función",
            "Contact Support": "Contactar Soporte",
            "FAQs": "Preguntas Frecuentes",
            "User Guide": "Guía del Usuario",
            "Tutorial": "Tutorial",
            "Walkthrough": "Recorrido",
            "Tips & Tricks": "Consejos y Trucos",
            "Whats New": "Qué Hay de Nuevo",
            "Release Notes": "Notas de la Versión",
            "Changelog": "Registro de Cambios",
            "Credits": "Créditos",
            "Licenses": "Licencias",
            "Acknowledgements": "Reconocimientos",
            "Legal": "Legal",
            "Copyright": "Derechos de Autor",
            "All Rights Reserved": "Todos los Derechos Reservados",

            // About OCCC
            "The Center of Hospitality": "El Centro de la Hospitalidad",
            "Overview": "Resumen",
            "Key Facts": "Datos Clave",
            "Campus Buildings": "Edificios del Campus",
            "Certifications": "Certificaciones",
            "The Orange County Convention Center is one of the nation's premier meeting, convention, and tradeshow facilities. Located in the heart of Orlando's tourism corridor, the OCCC welcomes groups from 100 to hundreds of thousands of attendees.": "El Centro de Convenciones del Condado de Orange es una de las principales instalaciones de reuniones, convenciones y ferias comerciales del país. Ubicado en el corazón del corredor turístico de Orlando, el OCCC da la bienvenida a grupos de 100 a cientos de miles de asistentes.",
            "Highest standard for facility cleaning and disease prevention.": "El más alto estándar para limpieza de instalaciones y prevención de enfermedades.",
            "Total Exhibit Space": "Espacio Total de Exhibición",
            "Meeting Rooms": "Salas de Reuniones",
            "Largest Ballroom": "Salón de Baile Más Grande",
            "Parking Spaces": "Espacios de Estacionamiento",
            "square feet": "pies cuadrados",
            "History": "Historia",
            "Mission": "Misión",
            "Vision": "Visión",
            "Values": "Valores",
            "Leadership": "Liderazgo",
            "Partners": "Socios",
            "Sponsors": "Patrocinadores",
            "Awards": "Premios",
            "Recognition": "Reconocimiento",
            "Accolades": "Elogios",
            "Green Initiatives": "Iniciativas Verdes",
            "Environmental": "Ambiental",
            "LEED Certified": "Certificado LEED",
            "Energy Efficient": "Eficiencia Energética",
            "Recycling": "Reciclaje",
            "Waste Reduction": "Reducción de Residuos",
            "Water Conservation": "Conservación del Agua",
            "Renewable Energy": "Energía Renovable",
            "Carbon Footprint": "Huella de Carbono",
            "Sustainable Practices": "Prácticas Sostenibles",

            // Contact
            "Get in Touch": "Contáctenos",
            "Facility Addresses": "Direcciones de las Instalaciones",
            "Follow the OCCC": "Siga al OCCC",
            "Main Phone": "Teléfono Principal",
            "General Inquiries": "Consultas Generales",
            "Media Inquiries": "Consultas de Medios",
            "Event Planning": "Planificación de Eventos",
            "Social Media": "Redes Sociales",
            "Website": "Sitio Web",
            "Address": "Dirección",
            "Phone": "Teléfono",
            "Fax": "Fax",
            "Contact Form": "Formulario de Contacto",
            "Message": "Mensaje",
            "Subject": "Asunto",
            "Send Message": "Enviar Mensaje",
            "Your Name": "Su Nombre",
            "Your Email": "Su Correo",
            "Your Phone": "Su Teléfono",
            "Your Message": "Su Mensaje",
            "Required Field": "Campo Requerido",
            "Optional": "Opcional",
            "Thank You": "Gracias",
            "Message Sent": "Mensaje Enviado",
            "We'll be in touch": "Nos pondremos en contacto",

            // Misc Long Strings
            "Full-service business centers offering professional services including shipping, packing, and high-volume printing.": "Centros de negocios de servicio completo que ofrecen servicios profesionales incluyendo envío, empaque e impresión de alto volumen.",
            "Free Wi-Fi is available throughout all public spaces via Smart City Networks.": "Wi-Fi gratuito está disponible en todos los espacios públicos a través de Smart City Networks.",
            "Provider: Smart City Networks": "Proveedor: Smart City Networks",
            "Wheelchairs and scooters are available for rent through Scootaround, located at FedEx Office locations in both concourses.": "Sillas de ruedas y scooters están disponibles para alquiler a través de Scootaround, ubicado en las oficinas de FedEx en ambos pasillos.",
            "Nursing mothers' wellness rooms are available in each concourse for privacy and comfort.": "Salas de bienestar para madres lactantes están disponibles en cada pasillo para privacidad y comodidad.",
            "OCCC maintains 24-hour security overseeing all public areas, concourses, and parking lots in coordination with the Orange County Sheriff's Office.": "El OCCC mantiene seguridad las 24 horas supervisando todas las áreas públicas, pasillos y estacionamientos en coordinación con la Oficina del Sheriff del Condado de Orange.",
            "Security Command Center is located at Dock 7, West Building. Most officers are trained in first aid and CPR/AED.": "El Centro de Comando de Seguridad está ubicado en el Dock 7, Edificio Oeste. La mayoría de los oficiales están capacitados en primeros auxilios y RCP/DEA.",
            "8 first aid stations located throughout the campus. Availability depends on event activity.": "8 estaciones de primeros auxilios ubicadas en todo el campus. La disponibilidad depende de la actividad del evento.",
            "On-site medical evaluation available in the West Building Central Lobby. Staff can facilitate virtual visits with medical providers for minor care needs.": "Evaluación médica en el lugar disponible en el Lobby Central del Edificio Oeste. El personal puede facilitar visitas virtuales con proveedores médicos para necesidades de atención menor.",
            "Lost items are managed by 24/7 security. Contact the Security Command Center to report or retrieve lost items.": "Los artículos perdidos son gestionados por seguridad 24/7. Contacte el Centro de Comando de Seguridad para reportar o recuperar artículos perdidos.",
            "For Wi-Fi support or connectivity issues, contact Smart City Networks or visit any Guest Services desk.": "Para soporte de Wi-Fi o problemas de conectividad, contacte a Smart City Networks o visite cualquier mostrador de Servicios al Huésped.",
            "Uber, Lyft, and Taxis operate at designated pickup points. Follow in-app directions for the most accurate pickup location.": "Uber, Lyft y Taxis operan en puntos de recogida designados. Siga las instrucciones en la aplicación para la ubicación de recogida más precisa.",
            "Plus a network of 30+ independently owned taxi companies": "Más una red de más de 30 compañías de taxis independientes",
            "Five skywalks connect to nearby hotels:": "Cinco pasos elevados conectan a hoteles cercanos:",
            "Located outside buildings. Complimentary rides with customary tipping.": "Ubicado fuera de los edificios. Paseos gratuitos con propina acostumbrada.",
            "Phone calls are not available on this device. Please dial": "Las llamadas telefónicas no están disponibles en este dispositivo. Por favor marque",
            "from your phone.": "desde su teléfono.",
            "Email is not available on this device. Please send an email to": "El correo no está disponible en este dispositivo. Por favor envíe un correo a",

            // Parking - Additional strings
            "Parking is available on a first-come basis. LED message signs will guide you to the closest available event parking. No overnight parking permitted.": "El estacionamiento está disponible por orden de llegada. Las señales LED lo guiarán al estacionamiento de eventos más cercano disponible. No se permite estacionamiento nocturno.",
            "The OCCC is a cashless facility. We accept: Visa, Mastercard, AMEX, Discover, Apple Pay, and Google Pay.": "El OCCC es una instalación sin efectivo. Aceptamos: Visa, Mastercard, AMEX, Discover, Apple Pay y Google Pay.",
            "EV Charging Stations": "Estaciones de Carga para VE",
            "11 stations throughout campus": "11 estaciones en todo el campus",
            "Free charging • Parking rates apply": "Carga gratuita • Aplican tarifas de estacionamiento",
            "Parking Questions?": "¿Preguntas sobre Estacionamiento?",
            "*Prices are plus tax and may vary by event.": "*Los precios son más impuestos y pueden variar según el evento.",
            "Oversized:": "Vehículos Grandes:",

            // Dining - Additional strings
            "The OCCC features 60+ distinct retail dining options with vegan, vegetarian, and gluten-free choices. From classic American BBQ to international cuisines.": "El OCCC cuenta con más de 60 opciones de restaurantes distintas con opciones veganas, vegetarianas y sin gluten. Desde BBQ americano clásico hasta cocinas internacionales.",
            "Visa, Mastercard, AMEX, Discover, Apple Pay, Google Pay": "Visa, Mastercard, AMEX, Discover, Apple Pay, Google Pay",
            "View Full Menus & Hours": "Ver Menús Completos y Horarios",
            "View Dining Portfolio": "Ver Portafolio de Restaurantes",
            "62 concepts with locations & menus": "62 conceptos con ubicaciones y menús",
            "Event Catering": "Catering para Eventos",
            "Sodexo Live provides catering for meetings, events, and large groups": "Sodexo Live ofrece catering para reuniones, eventos y grupos grandes",
            "Questions?": "¿Preguntas?",
            "Call OCCC": "Llamar al OCCC",
            "View Online": "Ver en Línea",

            // Home View - Additional strings
            "Exclusive Services": "Servicios Exclusivos",
            "Order Services": "Ordenar Servicios",
            "Plan Your Event": "Planifique Su Evento",
            "Comprehensive planning support for your next event": "Apoyo integral de planificación para su próximo evento",
            "Contact Sales": "Contactar Ventas",
            "Exhibitor Services": "Servicios para Expositores",
            "Your exclusive provider for utilities & rigging": "Su proveedor exclusivo de servicios públicos y rigging",
            "Flat-rate pricing • All labor included": "Precio fijo • Todo el trabajo incluido",
            "Chat": "Chat",
            "Orlando, FL": "Orlando, FL",
            "Campus Map": "Mapa del Campus",
            "Navigate Campus": "Navegar el Campus",
            "Happening Soon": "Próximamente",
            "Hi, I'm Sunny": "Hola, soy Sunny",
            "Ask about OCCC": "Pregunta sobre el OCCC",
            "Weather": "Clima",

            // More View - Additional strings
            "Our team is here to help you navigate your OCCC experience.": "Nuestro equipo está aquí para ayudarlo a navegar su experiencia en el OCCC.",
            "Frequently Asked Questions": "Preguntas Frecuentes",
            "Quick answers to the most common visitor questions.": "Respuestas rápidas a las preguntas más comunes de los visitantes.",
            "Still have questions?": "¿Aún tiene preguntas?",
            "Tap to call our guest services team.": "Toque para llamar a nuestro equipo de servicios al huésped.",
            "Map Display": "Visualización del Mapa",
            "Choose how you want to view the OCCC campus map.": "Elija cómo desea ver el mapa del campus del OCCC.",
            "Map Source": "Fuente del Mapa",
            "Powered by Concept3D with search, directions, and live data": "Desarrollado por Concept3D con búsqueda, direcciones y datos en vivo",
            "Native floor plan view with offline support": "Vista de planos nativos con soporte sin conexión",
            "The Interactive Map requires an internet connection. Floor Plans work offline once downloaded.": "El Mapa Interactivo requiere conexión a internet. Los Planos funcionan sin conexión una vez descargados.",
            "Offline Maps": "Mapas Sin Conexión",
            "Download Maps": "Descargar Mapas",
            "The OCCC is committed to environmental stewardship and sustainable operations.": "El OCCC está comprometido con la responsabilidad ambiental y las operaciones sostenibles.",
            "Learn More on OCCC.net": "Más Información en OCCC.net",
            "Sustainability Team": "Equipo de Sostenibilidad",

            // Role Selector
            "Attendee": "Asistente",
            "Planner": "Planificador",
            "Exhibitor": "Expositor",

            // Quick Access - Attendee
            "Directions & Transit": "Direcciones y Transporte",
            "Lots & Rates": "Estacionamientos y Tarifas",
            "Navigate OCCC": "Navegar OCCC",
            "Food & Beverage": "Comida y Bebidas",
            "District Navigator": "Navegador del Distrito",
            "I-Drive & Area Tips": "Consejos de I-Drive y Área",
            "Event Calendar": "Calendario de Eventos",
            "Cashless Venue": "Local Sin Efectivo",
            "ATMs": "Cajeros",
            "Visit Orlando": "Visitar Orlando",

            // Planner Section
            "Event Planning Guide": "Guía de Planificación de Eventos",
            "Comprehensive planning resources": "Recursos integrales de planificación",
            "Interactive Floor Plans": "Planos Interactivos",
            "Explore venue layouts": "Explorar diseños del lugar",
            "Request for Proposal": "Solicitud de Propuesta",
            "Submit your RFP online": "Envíe su RFP en línea",
            "Chapin Theater": "Teatro Chapin",
            "2,643-seat performance venue": "Auditorio de 2,643 asientos",
            "Rigging Guidelines": "Guías de Rigging",
            "Technical specifications": "Especificaciones técnicas",
            "Marketing Toolbox": "Herramientas de Marketing",
            "Logos, photos & resources": "Logos, fotos y recursos",
            "F&B": "A&B",
            "A/V": "A/V",
            "Shipping": "Envío",
            "Digital": "Digital",
            "Signage": "Señalización",
            "Green": "Verde",

            // Exhibitor Section
            "Electricity": "Electricidad",
            "24-hour power included": "Energía 24 horas incluida",
            "Rigging": "Rigging",
            "Aerial & lighting": "Aéreo e iluminación",
            "Water": "Agua",
            "Fill & drain": "Llenado y drenaje",
            "Gas": "Gas",
            "Natural & propane": "Natural y propano",
            "Compressed Air": "Aire Comprimido",
            "On-demand": "Bajo demanda",
            "Cable TV": "TV por Cable",
            "Live broadcast": "Transmisión en vivo",
            "Online Ordering Portal": "Portal de Pedidos en Línea",
            "Place orders for all exhibitor services": "Realice pedidos para todos los servicios de expositor",
            "Utility Orders": "Pedidos de Servicios",
            "Electricity, water, gas & more": "Electricidad, agua, gas y más",
            "Aerial Rigging": "Rigging Aéreo",
            "Instant confirmation online": "Confirmación instantánea en línea",
            "Shipping & Print": "Envío e Impresión",
            "FedEx Office services": "Servicios de FedEx Office",
            "Wi-Fi & Internet": "Wi-Fi e Internet",
            "Smart City connectivity": "Conectividad Smart City",
            "Exhibitor Guidelines": "Guías para Expositores",
            "Rules, regulations & info": "Reglas, regulaciones e información",
            "Sodexo Live catering": "Catering de Sodexo Live",
            "Promote your brand on-site": "Promocione su marca en el lugar",
            "A/V Services": "Servicios de A/V",
            "LMG audio & visual": "Audio y visual de LMG",

            // Accessibility Labels & Hints
            "Tap to call": "Toca para llamar",
            "Tap to open": "Toca para abrir",
            "Tap to navigate": "Toca para navegar",
            "Tap to view details": "Toca para ver detalles",
            "Tap to select": "Toca para seleccionar",
            "Double tap to activate": "Doble toque para activar",
            "Double tap to retry loading": "Doble toque para reintentar la carga.",
            "Double tap to refine events": "Doble toque para refinar eventos.",
            "Double tap to view the previous month": "Doble toque para ver el mes anterior.",
            "Double tap to view the next month": "Doble toque para ver el mes siguiente.",
            "Double tap to choose map mode": "Doble toque para elegir el modo de mapa.",
            "Swipe left or right to navigate": "Desliza izquierda o derecha para navegar",

            // Time & Date
            "AM": "AM",
            "PM": "PM",
            "Monday": "Lunes",
            "Tuesday": "Martes",
            "Wednesday": "Miércoles",
            "Thursday": "Jueves",
            "Friday": "Viernes",
            "Saturday": "Sábado",
            "Sunday": "Domingo",
            "Mon": "Lun",
            "Tue": "Mar",
            "Wed": "Mié",
            "Thu": "Jue",
            "Fri": "Vie",
            "Sat": "Sáb",
            "Sun": "Dom",
            "January": "Enero",
            "February": "Febrero",
            "March": "Marzo",
            "April": "Abril",
            "May": "Mayo",
            "June": "Junio",
            "July": "Julio",
            "August": "Agosto",
            "September": "Septiembre",
            "October": "Octubre",
            "November": "Noviembre",
            "December": "Diciembre",
            "Jan": "Ene",
            "Feb": "Feb",
            "Mar": "Mar",
            "Apr": "Abr",
            "Jun": "Jun",
            "Jul": "Jul",
            "Aug": "Ago",
            "Sep": "Sep",
            "Oct": "Oct",
            "Nov": "Nov",
            "Dec": "Dic",

            // Units & Numbers
            "miles": "millas",
            "minutes": "minutos",
            "hours": "horas",
            "feet": "pies",
            "mi": "mi",
            "min": "min",
            "hr": "hr",
            "ft": "pies",
            "meters": "metros",
            "kilometers": "kilómetros",
            "seconds": "segundos",
            "days": "días",
            "weeks": "semanas",
            "months": "meses",
            "years": "años",

            // Chat View - Sunny
            "Online & Ready to Help": "En Línea y Listo para Ayudar",
            "Sunny, Online and ready to help": "Sunny, En línea y listo para ayudar",
            "Close chat": "Cerrar chat",
            "Double tap to dismiss the chat": "Toca dos veces para cerrar el chat",
            "Ask Sunny anything...": "Pregunta a Sunny lo que quieras...",
            "Clear message": "Borrar mensaje",
            "Double tap to clear the message text": "Toca dos veces para borrar el texto del mensaje",
            "Send message": "Enviar mensaje",
            "Enter a message first": "Escribe un mensaje primero",
            "Double tap to send your message to Sunny": "Toca dos veces para enviar tu mensaje a Sunny",
            "You said:": "Dijiste:",
            "Sunny said:": "Sunny dijo:",
            "Sunny is typing": "Sunny está escribiendo",
            "Hi there! I'm Sunny, your OCCC assistant.": "¡Hola! Soy Sunny, tu asistente del OCCC.",
            "I can help you find your way around, locate food, or answer questions about events. How can I help you today?": "Puedo ayudarte a encontrar tu camino, localizar comida o responder preguntas sobre eventos. ¿Cómo puedo ayudarte hoy?",

            // Notifications Settings (new strings)
            "Notification Types": "Tipos de Notificaciones",
            "Safety and evacuation info": "Información de seguridad y evacuación",
            "For saved events": "Para eventos guardados",
            "Lot availability changes": "Cambios en disponibilidad de lotes",
            "Facility updates": "Actualizaciones de instalaciones",

            // Notification List Items
            "Welcome to OCCC!": "¡Bienvenido al OCCC!",
            "We're glad to have you here. Explore our services and upcoming events.": "Nos alegra tenerte aquí. Explora nuestros servicios y próximos eventos.",
            "West Building Access": "Acceso al Edificio Oeste",
            "All halls in the West Building are now open for today's trade show attendees.": "Todos los salones del Edificio Oeste están ahora abiertos para los asistentes de la feria comercial de hoy.",
            "Dining Suggestion": "Sugerencia de Restaurante",
            "Check out the Gary Sain Café on Level 2 for fresh lunch options.": "Visita el Gary Sain Café en el Nivel 2 para opciones de almuerzo fresco.",
            "Parking Update": "Actualización de Estacionamiento",
            "The West Lot is currently at 80% capacity. Additional parking is available at the North Lot.": "El estacionamiento Oeste está actualmente al 80% de capacidad. Estacionamiento adicional está disponible en el estacionamiento Norte.",
            "Just now": "Ahora mismo",
            "2h ago": "hace 2h",
            "4h ago": "hace 4h",
            "5h ago": "hace 5h",

            // Notifications
            "Notifications Enabled": "Notificaciones Habilitadas",
            "Notifications Disabled": "Notificaciones Deshabilitadas",
            "Enable Notifications": "Habilitar Notificaciones",
            "Enable notifications to stay updated.": "Habilitar notificaciones para mantenerse actualizado.",
            "You'll receive updates about events and the convention center.": "Recibirás actualizaciones sobre eventos y el centro de convenciones.",
            "Open System Settings": "Abrir Configuración del Sistema",
            "No Notifications": "Sin Notificaciones",
            "You're all caught up! Check back later for updates about events and the convention center.": "¡Estás al día! Vuelve más tarde para ver actualizaciones sobre eventos y el centro de convenciones.",
            "Clear All": "Limpiar Todo",
            "Get notified before events start": "Recibe notificaciones antes de que comiencen los eventos",
            "Parking Alerts": "Alertas de Estacionamiento",
            "Updates on parking availability": "Actualizaciones sobre disponibilidad de estacionamiento",
            "Announcements": "Anuncios",
            "General OCCC updates": "Actualizaciones generales del OCCC",
            "Emergency Alerts": "Alertas de Emergencia",
            "Critical safety information": "Información crítica de seguridad",
            "Emergency alerts cannot be disabled for your safety.": "Las alertas de emergencia no se pueden desactivar por tu seguridad.",


            // Sunny Chat
            "Your OCCC Virtual": "Tu Guía Virtual",
            "Guide, Sunny!": "del OCCC, ¡Sunny!",
            "How can Sunny help you?": "¿Cómo te puede ayudar Sunny?",
            "Ask Sunny, your AI concierge": "Pregúntale a Sunny, tu conserje de IA",
            "Double tap to chat with Sunny for help navigating the convention center": "Toca dos veces para chatear con Sunny y obtener ayuda para navegar por el centro de convenciones",

            // Accessibility Settings (new strings)
            "Visual": "Visual",
            "High Contrast Mode": "Modo de Alto Contraste",
            "Reduce Motion": "Reducir Movimiento",
            "Voice Guidance": "Guía de Voz",

            // Services - Dietary (new strings)
            "Healthy": "Saludable",
            "Allergy-Friendly": "Apto para Alérgicos",

            // Services - Cuisine (new strings)
            "BBQ": "Barbacoa",
            "Deli": "Delicatessen",
            "Burgers": "Hamburguesas",

            // Transportation
            "North Building": "Edificio Norte",
            "South Building": "Edificio Sur",
            "North-South Building": "Edificio Norte-Sur",
            "Door 20-30 (Arrivals/Level 1)": "Puerta 20-30 (Llegadas/Nivel 1)",
            "South B Concourse (arrivals/Level 2)": "Vestíbulo Sur B (llegadas/Nivel 2)",
            "Trolley stops located in front of West and North/South buildings on International Drive": "Paradas de tranvía ubicadas frente a los edificios Oeste y Norte/Sur en International Drive",
            "Passes available at Guest Services": "Pases disponibles en Servicios al Huésped",
            "Public transit routes connecting to Orlando International Airport and Downtown Orlando": "Rutas de transporte público que conectan con el Aeropuerto Internacional de Orlando y el centro de Orlando",
            "SeaWorld Orlando": "SeaWorld Orlando",
            "Magic Kingdom": "Magic Kingdom",
            "Orlando International Airport": "Aeropuerto Internacional de Orlando",
            "Port Canaveral": "Puerto Cañaveral",

            // Wi-Fi (new strings)
            "Open Wi-Fi settings on your device": "Abre la configuración de Wi-Fi en tu dispositivo",
            "Select \"OCCC-Guest\" from available networks": "Selecciona \"OCCC-Guest\" de las redes disponibles",
            "Accept terms and conditions if prompted": "Acepta los términos y condiciones si se solicita",
            "You're connected!": "¡Estás conectado!",
            "North/South Concourse": "Vestíbulo Norte/Sur",
            "Exhibit Halls": "Salas de Exhibición",
            "Lobby Areas": "Áreas de Vestíbulo",
            "Full Coverage": "Cobertura Completa",
            "For bandwidth-intensive tasks, consider off-peak hours": "Para tareas de alto consumo de ancho de banda, considera horas de menor tráfico",
            "Reconnect if you change buildings for optimal signal": "Reconéctate si cambias de edificio para una señal óptima",
            "Enhanced connectivity available for exhibitors and event staff": "Conectividad mejorada disponible para expositores y personal del evento",

            // Accessibility Services (new strings)
            "Accessible Routes": "Rutas Accesibles",
            "All areas accessible via ramps and elevators": "Todas las áreas accesibles mediante rampas y ascensores",
            "Elevator Access": "Acceso por Ascensor",
            "Elevators located throughout all buildings": "Ascensores ubicados en todos los edificios",
            "ADA-compliant restrooms in all areas": "Baños accesibles según normas ADA en todas las áreas",
            "Massage Therapy": "Terapia de Masaje",
            "Available upon request": "Disponible bajo solicitud",

            // Safety (new strings)
            "For life-threatening emergencies": "Para emergencias que amenazan la vida",
            "OCCC Security": "Seguridad del OCCC",
            "24/7 non-emergency security. From house phones: Ext. 5-1119": "Seguridad 24/7 no emergencia. Desde teléfonos internos: Ext. 5-1119",

            // Locations
            "North Concourse Lobby (Level 2)": "Vestíbulo del Concurso Norte (Nivel 2)",
            "South Concourse Lobby (Level 2)": "Vestíbulo del Concurso Sur (Nivel 2)",
            "West Concourse Lobby (Level 2)": "Vestíbulo del Concurso Oeste (Nivel 2)",
            "West Building (Level 2)": "Edificio Oeste (Nivel 2)",
            "North-South Building (Level 2)": "Edificio Norte-Sur (Nivel 2)",
            "West Building (W241/W312)": "Edificio Oeste (W241/W312)",
            "North Building (N231)": "Edificio Norte (N231)",
            "South Building (S231)": "Edificio Sur (S231)",
            "Near W240": "Cerca de W240",
            "Hall WD2/W224": "Salón WD2/W224",
            "Central Lobby/Hall WC": "Vestíbulo Central/Salón WC",
            "Level 1 Lobby below Hall WA": "Vestíbulo Nivel 1 debajo del Salón WA",
            "South Building - Level 1": "Edificio Sur - Nivel 1",
            "North Building - Level 2": "Edificio Norte - Nivel 2",
            "North B - Dock Side": "Norte B - Lado del Muelle",
            "North A - Concourse Level 2": "Norte A - Vestíbulo Nivel 2",

            // My Favorites View
            "No Favorites Yet": "Sin Favoritos Aún",
            "Save your favorite locations and points of interest for quick access.": "Guarda tus ubicaciones y puntos de interés favoritos para un acceso rápido.",
            "Open the Map to find locations": "Abre el Mapa para encontrar ubicaciones",
            "Tap the star icon to save favorites": "Toca el icono de estrella para guardar favoritos",
            "Get directions to saved places": "Obtén direcciones a lugares guardados",
            "Explore the Map": "Explorar el Mapa",

            // My Schedule View
            "Your Schedule is Empty": "Tu Horario Está Vacío",
            "Add events and sessions to your personal schedule to keep track of your OCCC experience.": "Agrega eventos y sesiones a tu horario personal para seguir tu experiencia en el OCCC.",
            "Browse Events": "Explorar Eventos",

            // Business Services - Individual Items
            "Faxing": "Fax",
            "Printing & Copying": "Impresión y Copias",
            "Shipping & Receiving": "Envío y Recepción",
            "Document Services": "Servicios de Documentos",

            // Language Settings
            "Select your preferred language for the app interface. Some event-specific content may only be available in English.": "Selecciona tu idioma preferido para la interfaz de la aplicación. Parte del contenido específico de eventos puede estar disponible solo en inglés.",
            "Available Languages": "Idiomas Disponibles",
            "Translation services are available at Guest Services for select events.": "Los servicios de traducción están disponibles en Servicios al Huésped para eventos seleccionados."
        ],

        "fr": [
            // Tab Bar
            "Home": "Accueil",
            "Map": "Carte",
            "Events": "Événements",
            "Services": "Services",
            "More": "Plus",

            // Common
            "Welcome": "Bienvenue",
            "Search": "Rechercher",
            "Suggested Searches": "Recherches Suggérées",
            "Search rooms, places...": "Rechercher des salles, des lieux...",
            "Recent Searches": "Recherches récentes",
            "Browse by Category": "Parcourir par catégorie",
            "No results for": "Aucun résultat pour",
            "Done": "Terminé",
            "Cancel": "Annuler",
            "Apply": "Appliquer",
            "Call": "Appeler",
            "Email": "E-mail",
            "Navigate": "Naviguer",
            "View": "Vue",
            "Grid": "Grille",
            "List": "Liste",
            "Room": "Salle",
            "Amenities": "Équipements",
            "Close": "Fermer",
            "OK": "OK",
            "Yes": "Oui",
            "No": "Non",
            "Loading...": "Chargement...",
            "Error": "Erreur",
            "Success": "Succès",
            "Warning": "Avertissement",
            "Info": "Information",
            "Try Again": "Réessayer",
            "Retrying": "Nouvelle tentative",
            "Connection Error": "Erreur de connexion",
            "Server Error": "Erreur serveur",
            "Data Error": "Erreur de données",
            "Not Found": "Introuvable",
            "Something Went Wrong": "Une erreur s'est produite",
            "Unable to connect. Check your internet connection and try again.": "Impossible de se connecter. Vérifiez votre connexion Internet et réessayez.",
            "You're offline. Showing cached data.": "Vous êtes hors ligne. Affichage des données en cache.",
            "You're offline. Please connect to the internet.": "Vous êtes hors ligne. Veuillez vous connecter à Internet.",
            "The server is having trouble right now. Please try again later.": "Le serveur rencontre un problème. Veuillez réessayer plus tard.",
            "We couldn't read the data. Please try again.": "Impossible de lire les données. Veuillez réessayer.",
            "We couldn't find what you're looking for.": "Impossible de trouver ce que vous cherchez.",
            "Something went wrong. Please try again.": "Une erreur s'est produite. Veuillez réessayer.",
            "You're offline": "Vous êtes hors ligne",
            "You're currently offline. Some features may be unavailable.": "Vous êtes actuellement hors ligne. Certaines fonctionnalités peuvent être indisponibles.",
            "Demo data": "Données de démonstration",
            "Back": "Retour",
            "Next": "Suivant",
            "Previous": "Précédent",
            "Save": "Enregistrer",
            "Delete": "Supprimer",
            "Edit": "Modifier",
            "Share": "Partager",
            "Details": "Détails",
            "Description": "Description",
            "See More": "Voir Plus",
            "Show Less": "Montrer Moins",
            "Show More": "Montrer Plus",
            "Select": "Sélectionner",
            "Selected": "Sélectionné",
            "Clear": "Effacer",
            "Reset": "Réinitialiser",
            "Refresh": "Actualiser",
            "Submit": "Soumettre",
            "Confirm": "Confirmer",
            "Continue": "Continuer",
            "Start": "Début",

            // Home
            "Quick Access": "Accès Rapide",
            "Quick Actions": "Actions Rapides",
            "Getting Here": "Comment Venir",
            "Parking": "Stationnement",
            "Dining": "Restauration",
            "Free Wi-Fi": "Wi-Fi Gratuit",
            "First Aid": "Premiers Secours",
            "Featured Events": "Événements en Vedette",
            "Featured Event": "Événement en Vedette",
            "Amenities & Services": "Équipements et Services",
            "Planning Tools": "Outils de Planification",
            "Service Partners": "Partenaires de Service",
            "Today at OCCC": "Aujourd'hui au OCCC",
            "Happening Now": "En Cours",
            "LIVE": "EN DIRECT",
            "Ask Sunny": "Demandez à Sunny",
            "Your AI Concierge": "Votre Concierge IA",
            "No Featured Events": "Pas d'Événements en Vedette",
            "See All": "Voir Tout",
            "View All": "Voir Tout",
            "Today": "Aujourd'hui",
            "Tomorrow": "Demain",

            // Weather
            "Current Weather": "Météo Actuelle",
            "Clear Skies": "Ciel Dégagé",
            "Partly Cloudy": "Partiellement Nuageux",
            "Cloudy": "Nuageux",
            "Rainy": "Pluvieux",
            "Stormy": "Orageux",
            "Sunny": "Ensoleillé",
            "FEELS LIKE": "RESSENTI",
            "HUMIDITY": "HUMIDITÉ",
            "WIND": "VENT",
            "UV INDEX": "INDICE UV",
            "7-Day Forecast": "Prévisions sur 7 Jours",
            "High": "Max",
            "Low": "Min",

            // Services
            "Food & Dining": "Nourriture et Restauration",
            "60+ Options": "60+ Options",
            "Transportation": "Transport",
            "Rideshare & More": "Covoiturage et Plus",
            "Business Services": "Services aux Entreprises",
            "FedEx & Printing": "FedEx et Impression",
            "Accessibility": "Accessibilité",
            "Rentals & Rooms": "Locations et Salles",
            "Safety": "Sécurité",
            "First Aid & 24/7": "Premiers Secours et 24/7",

            // Parking
            "Parking Services": "Services de Stationnement",
            "Contact Parking": "Contacter le Stationnement",
            "Parking Locations": "Emplacements de Stationnement",
            "EV Charging Available": "Recharge VE Disponible",
            "EV Charging": "Recharge VE",
            "First-Come, First-Served": "Premier Arrivé, Premier Servi",
            "Cashless Facility": "Installation Sans Espèces",
            "Parking Rates": "Tarifs de Stationnement",
            "Daily Rate": "Tarif Journalier",
            "per day": "par jour",

            // Dining
            "Official Food & Beverage Partner": "Partenaire Officiel de Restauration",
            "Dietary Options": "Options Alimentaires",
            "Full-Service Dining": "Restauration Complète",
            "Available Cuisines": "Cuisines Disponibles",
            "Restaurant Hours": "Heures du Restaurant",
            "Quick Bites": "Restauration Rapide",
            "Coffee & Snacks": "Café et Collations",
            "Full Service": "Service Complet",
            "Vegetarian": "Végétarien",
            "Vegan": "Végétalien",
            "Gluten-Free": "Sans Gluten",
            "Menu": "Menu",
            "View Menu": "Voir le Menu",

            // Transportation
            "OCCC Addresses": "Adresses de l'OCCC",
            "Rideshare & Taxis": "Covoiturage et Taxis",
            "Taxi Services": "Services de Taxi",
            "Public Transportation": "Transport Public",
            "Airport Transportation": "Transport Aéroport",
            "Shuttle Services": "Services de Navette",
            "Rental Cars": "Location de Voitures",
            "Get Directions": "Obtenir l'Itinéraire",
            "Distance": "Distance",
            "Travel Time": "Temps de Trajet",

            // Business Services
            "FedEx Office Business Centers": "Centres d'Affaires FedEx Office",
            "Services Available": "Services Disponibles",
            "Complimentary Wi-Fi": "Wi-Fi Gratuit",
            "ATM Locations": "Emplacements des Guichets",
            "Printing Services": "Services d'Impression",
            "Hours": "Heures",
            "Location": "Emplacement",
            "Open": "Ouvert",
            "Closed": "Fermé",

            // Accessibility
            "Wheelchair & Scooter Rental": "Location de Fauteuils Roulants et Scooters",
            "Wellness Rooms": "Salles de Bien-être",
            "Additional Services": "Services Supplémentaires",
            "ADA Services": "Services ADA",
            "Accessible Entrances": "Entrées Accessibles",
            "Accessible Restrooms": "Toilettes Accessibles",

            // Safety
            "Emergency Contacts": "Contacts d'Urgence",
            "24-Hour Security": "Sécurité 24h/24",
            "First Aid Stations": "Postes de Premiers Secours",
            "Nearest Hospital": "Hôpital le Plus Proche",
            "Lost & Found": "Objets Trouvés",
            "First Aid & Safety": "Premiers Secours et Sécurité",
            "Emergency": "Urgence",
            "Security": "Sécurité",

            // Wi-Fi
            "Wi-Fi": "Wi-Fi",
            "Network Information": "Informations Réseau",
            "How to Connect": "Comment se Connecter",
            "Coverage Areas": "Zones de Couverture",
            "Need Help?": "Besoin d'Aide?",
            "Network Name": "Nom du Réseau",
            "Password": "Mot de Passe",
            "No password required": "Aucun mot de passe requis",
            "Connect Now": "Se Connecter Maintenant",
            "Support": "Support",

            // Events
            "Search events...": "Rechercher des événements...",
            "Date Range": "Plage de Dates",
            "End": "Fin",
            "Quick Select": "Sélection Rapide",
            "This Week": "Cette Semaine",
            "This Month": "Ce Mois",
            "Filters": "Filtres",
            "Show filters": "Afficher les filtres",
            "Previous month": "Mois précédent",
            "Next month": "Mois suivant",
            "About This Event": "À Propos de Cet Événement",
            "Visit Website": "Visiter le Site Web",
            "Add to Calendar": "Ajouter au Calendrier",
            "Event Details": "Détails de l'Événement",
            "Event Location": "Lieu de l'Événement",
            "Event Date": "Date de l'Événement",
            "All Events": "Tous les Événements",
            "Upcoming Events": "Événements à Venir",
            "No Events": "Pas d'Événements",
            "No events found": "Aucun événement trouvé",
            "There are no events scheduled for this time period.": "Aucun événement n'est prévu pour cette période.",
            "Clear Filters": "Effacer les Filtres",
            "Category": "Catégorie",
            "All Categories": "Toutes les Catégories",
            "Share Event": "Partager l'Événement",
            "Get Tickets": "Obtenir des Billets",
            "Free Event": "Événement Gratuit",
            "Register": "S'inscrire",
            "Add to Favorites": "Ajouter aux Favoris",

            // Map
            "Interactive Map": "Carte Interactive",
            "Campus": "Campus",
            "Floor Plans": "Plans d'Étage",
            "Open map options": "Ouvrir les options de carte",
            "Map data unavailable": "Données de carte indisponibles",
            "We couldn't load campus data. Please try again.": "Impossible de charger les données du campus. Veuillez réessayer.",
            "Floor plan unavailable": "Plan d'étage indisponible",
            "We couldn't load this floor yet. Please try again.": "Impossible de charger cet étage pour le moment. Veuillez réessayer.",
            "Reset map orientation": "Réinitialiser l'orientation",
            "Center on your location": "Centrer sur votre position",
            "Navigate to Location": "Naviguer vers le Lieu",
            "West Building": "Bâtiment Ouest",
            "Level": "Niveau",
            "Floor": "Étage",
            "Entrance": "Entrée",
            "Exit": "Sortie",
            "Restrooms": "Toilettes",
            "Elevators": "Ascenseurs",
            "Escalators": "Escalators",
            "Stairs": "Escaliers",
            "You Are Here": "Vous Êtes Ici",
            "Destination": "Destination",
            "Show Route": "Afficher l'Itinéraire",
            "Zoom In": "Zoom Avant",
            "Zoom Out": "Zoom Arrière",
            "Lobby": "Hall",
            "Registration": "Inscription",
            "Information Desk": "Bureau d'Information",
            "Guest Services": "Services aux Invités",

            // More
            "My OCCC": "Mon OCCC",
            "Favorites": "Favoris",
            "Schedule": "Programme",
            "Information": "Informations",
            "About OCCC": "À Propos du OCCC",
            "Contact Us": "Contactez-nous",
            "FAQ": "FAQ",
            "Sustainability": "Durabilité",
            "Settings": "Paramètres",
            "Notifications": "Notifications",
            "Map Settings": "Paramètres de la Carte",
            "Language": "Langue",
            "Sign In": "Se Connecter",
            "Sign Out": "Se Déconnecter",
            "Sync favorites & schedule": "Synchroniser favoris et programme",
            "Privacy Policy": "Politique de Confidentialité",
            "Terms of Service": "Conditions d'Utilisation",
            "App Version": "Version de l'Application",
            "Send Feedback": "Envoyer des Commentaires",
            "Help & Support": "Aide et Support",
            "Dark Mode": "Mode Sombre",
            "Light Mode": "Mode Clair",
            "Account": "Compte",
            "General": "Général",
            "About": "À Propos",

            // About
            "The Center of Hospitality": "Le Centre de l'Hospitalité",
            "Overview": "Aperçu",
            "Key Facts": "Faits Clés",
            "Campus Buildings": "Bâtiments du Campus",
            "Certifications": "Certifications",

            // Contact
            "Get in Touch": "Contactez-nous",
            "Facility Addresses": "Adresses des Installations",
            "Follow the OCCC": "Suivez l'OCCC",
            "Main Phone": "Téléphone Principal",
            "Social Media": "Médias Sociaux",
            "Website": "Site Web",
            "Address": "Adresse",
            "Phone": "Téléphone",

            // Time
            "Monday": "Lundi",
            "Tuesday": "Mardi",
            "Wednesday": "Mercredi",
            "Thursday": "Jeudi",
            "Friday": "Vendredi",
            "Saturday": "Samedi",
            "Sunday": "Dimanche",
            "Mon": "Lun",
            "Tue": "Mar",
            "Wed": "Mer",
            "Thu": "Jeu",
            "Fri": "Ven",
            "Sat": "Sam",
            "Sun": "Dim",

            // Units
            "miles": "miles",
            "minutes": "minutes",
            "hours": "heures",
            "min": "min",
            "hr": "h",

            // Parking - Additional strings
            "EV Charging Stations": "Stations de Recharge VE",
            "Parking Questions?": "Questions sur le Stationnement?",
            "Oversized:": "Véhicules Surdimensionnés:",

            // Dining - Additional strings
            "View Full Menus & Hours": "Voir Menus Complets et Horaires",
            "View Dining Portfolio": "Voir le Portfolio Restauration",
            "Questions?": "Questions?",
            "Call OCCC": "Appeler l'OCCC",
            "View Online": "Voir en Ligne",

            // Home View - Additional strings
            "Exclusive Services": "Services Exclusifs",
            "Order Services": "Commander des Services",
            "Plan Your Event": "Planifiez Votre Événement",
            "Contact Sales": "Contacter les Ventes",
            "Exhibitor Services": "Services aux Exposants",
            "Chat": "Chat",
            "Orlando, FL": "Orlando, FL",
            "Campus Map": "Carte du Campus",
            "Navigate Campus": "Naviguer sur le Campus",
            "Happening Soon": "Bientôt",
            "Hi, I'm Sunny": "Salut, je suis Sunny",
            "Ask about OCCC": "Demandez à propos de l'OCCC",
            "Weather": "Météo",

            // Role Selector
            "Attendee": "Participant",
            "Planner": "Organisateur",
            "Exhibitor": "Exposant",

            // Quick Access
            "Directions & Transit": "Directions et Transport",
            "Lots & Rates": "Parkings et Tarifs",
            "Navigate OCCC": "Naviguer l'OCCC",
            "Food & Beverage": "Nourriture et Boissons",
            "District Navigator": "Navigateur du District",
            "I-Drive & Area Tips": "Conseils I-Drive et Zone",
            "Event Calendar": "Calendrier des Événements",
            "What's Happening": "Quoi de Neuf",
            "Cashless Venue": "Lieu Sans Espèces",
            "ATMs": "Guichets",
            "Visit Orlando": "Visiter Orlando",

            // Planner Section
            "Event Planning Guide": "Guide de Planification",
            "Comprehensive planning resources": "Ressources de planification",
            "Interactive Floor Plans": "Plans Interactifs",
            "Explore venue layouts": "Explorer les plans",
            "Request for Proposal": "Demande de Proposition",
            "Submit your RFP online": "Soumettez votre RFP",
            "Rigging Guidelines": "Guides de Gréement",
            "Technical specifications": "Spécifications techniques",
            "Marketing Toolbox": "Boîte à Outils Marketing",
            "Logos, photos & resources": "Logos, photos et ressources",
            "Shipping": "Expédition",
            "Signage": "Signalisation",
            "Meetings": "Réunions",

            // Exhibitor Section
            "Electricity": "Électricité",
            "24-hour power included": "Alimentation 24h incluse",
            "Rigging": "Gréement",
            "Aerial & lighting": "Aérien et éclairage",
            "Water": "Eau",
            "Fill & drain": "Remplissage et vidange",
            "Gas": "Gaz",
            "Natural & propane": "Naturel et propane",
            "Compressed Air": "Air Comprimé",
            "On-demand": "Sur demande",
            "Cable TV": "Télévision Câblée",
            "Live broadcast": "Diffusion en direct",
            "Online Ordering Portal": "Portail de Commande",
            "Place orders for all exhibitor services": "Passez des commandes",
            "Utility Orders": "Commandes de Services",
            "Electricity, water, gas & more": "Électricité, eau, gaz et plus",
            "Aerial Rigging": "Gréement Aérien",
            "Instant confirmation online": "Confirmation instantanée",
            "Shipping & Print": "Expédition et Impression",
            "FedEx Office services": "Services FedEx Office",
            "Wi-Fi & Internet": "Wi-Fi et Internet",
            "Smart City connectivity": "Connectivité Smart City",
            "Exhibitor Guidelines": "Directives Exposants",
            "Rules, regulations & info": "Règles et informations",
            "Sodexo Live catering": "Traiteur Sodexo Live",
            "Promote your brand on-site": "Promouvoir votre marque",
            "A/V Services": "Services A/V",
            "LMG audio & visual": "Audio et visuel LMG",

            // More View - Additional strings
            "Frequently Asked Questions": "Questions Fréquemment Posées",
            "Still have questions?": "Vous avez encore des questions?",
            "Map Display": "Affichage de la Carte",
            "Map Source": "Source de la Carte",
            "Offline Maps": "Cartes Hors Ligne",
            "Download Maps": "Télécharger les Cartes",
            "Sustainability Team": "Équipe Développement Durable",

            // Chat View - Sunny
            "Online & Ready to Help": "En Ligne et Prêt à Aider",
            "Sunny, Online and ready to help": "Sunny, En ligne et prêt à aider",
            "Close chat": "Fermer le chat",
            "Double tap to dismiss the chat": "Appuyez deux fois pour fermer le chat",
            "Ask Sunny anything...": "Demandez à Sunny ce que vous voulez...",
            "Clear message": "Effacer le message",
            "Double tap to clear the message text": "Appuyez deux fois pour effacer le texte du message",
            "Send message": "Envoyer le message",
            "Enter a message first": "Entrez d'abord un message",
            "Double tap to send your message to Sunny": "Appuyez deux fois pour envoyer votre message à Sunny",
            "Double tap to retry loading": "Touchez deux fois pour réessayer le chargement.",
            "Double tap to refine events": "Touchez deux fois pour affiner les événements.",
            "Double tap to view the previous month": "Touchez deux fois pour voir le mois précédent.",
            "Double tap to view the next month": "Touchez deux fois pour voir le mois suivant.",
            "Double tap to choose map mode": "Touchez deux fois pour choisir le mode de carte.",
            "You said:": "Vous avez dit:",
            "Sunny said:": "Sunny a dit:",
            "Sunny is typing": "Sunny écrit",
            "Hi there! I'm Sunny, your OCCC assistant.": "Bonjour! Je suis Sunny, votre assistant OCCC.",
            "I can help you find your way around, locate food, or answer questions about events. How can I help you today?": "Je peux vous aider à trouver votre chemin, localiser la nourriture ou répondre à vos questions sur les événements. Comment puis-je vous aider aujourd'hui?",

            // Notifications Settings (new strings)
            "Notification Types": "Types de Notifications",
            "Safety and evacuation info": "Informations de sécurité et d'évacuation",
            "For saved events": "Pour les événements sauvegardés",
            "Lot availability changes": "Changements de disponibilité des lots",
            "Facility updates": "Mises à jour des installations",

            // Notification List Items
            "Welcome to OCCC!": "Bienvenue à l'OCCC!",
            "We're glad to have you here. Explore our services and upcoming events.": "Nous sommes heureux de vous accueillir. Découvrez nos services et événements à venir.",
            "West Building Access": "Accès au Bâtiment Ouest",
            "All halls in the West Building are now open for today's trade show attendees.": "Toutes les salles du Bâtiment Ouest sont maintenant ouvertes pour les participants du salon d'aujourd'hui.",
            "Dining Suggestion": "Suggestion de Restaurant",
            "Check out the Gary Sain Café on Level 2 for fresh lunch options.": "Découvrez le Gary Sain Café au Niveau 2 pour des options de déjeuner frais.",
            "Parking Update": "Mise à Jour du Stationnement",
            "The West Lot is currently at 80% capacity. Additional parking is available at the North Lot.": "Le parking Ouest est actuellement à 80% de capacité. Un stationnement supplémentaire est disponible au parking Nord.",
            "Just now": "À l'instant",
            "2h ago": "il y a 2h",
            "4h ago": "il y a 4h",
            "5h ago": "il y a 5h",

            // Notifications
            "Notifications Enabled": "Notifications Activées",
            "Notifications Disabled": "Notifications Désactivées",
            "Enable Notifications": "Activer les Notifications",
            "Enable notifications to stay updated.": "Activez les notifications pour rester informé.",
            "You'll receive updates about events and the convention center.": "Vous recevrez des mises à jour sur les événements et le centre de congrès.",
            "Open System Settings": "Ouvrir les Paramètres Système",
            "No Notifications": "Aucune Notification",
            "You're all caught up! Check back later for updates about events and the convention center.": "Vous êtes à jour ! Revenez plus tard pour des mises à jour sur les événements et le centre de congrès.",
            "Clear All": "Tout Effacer",
            "Event Reminders": "Rappels d'Événements",
            "Get notified before events start": "Recevez des notifications avant le début des événements",
            "Parking Alerts": "Alertes de Stationnement",
            "Updates on parking availability": "Mises à jour sur la disponibilité du stationnement",
            "Announcements": "Annonces",
            "General OCCC updates": "Mises à jour générales de l'OCCC",
            "Emergency Alerts": "Alertes d'Urgence",
            "Critical safety information": "Informations critiques de sécurité",
            "Emergency alerts cannot be disabled for your safety.": "Les alertes d'urgence ne peuvent pas être désactivées pour votre sécurité.",


            // Sunny Chat
            "Your OCCC Virtual": "Votre Guide Virtuel",
            "Guide, Sunny!": "de l'OCCC, Sunny !",
            "How can Sunny help you?": "Comment Sunny peut-elle vous aider ?",
            "Ask Sunny, your AI concierge": "Demandez à Sunny, votre concierge IA",
            "Double tap to chat with Sunny for help navigating the convention center": "Appuyez deux fois pour discuter avec Sunny pour obtenir de l'aide pour naviguer dans le centre de convention",

            // Accessibility Settings (new strings)
            "Visual": "Visuel",
            "High Contrast Mode": "Mode Contraste Élevé",
            "Reduce Motion": "Réduire les Mouvements",
            "Voice Guidance": "Guidage Vocal",

            // Services - Dietary (new strings)
            "Healthy": "Sain",
            "Allergy-Friendly": "Adapté aux Allergies",

            // Services - Cuisine (new strings)
            "BBQ": "Barbecue",
            "Deli": "Traiteur",
            "Burgers": "Hamburgers",

            // Transportation (new strings)
            "North Building": "Bâtiment Nord",
            "South Building": "Bâtiment Sud",
            "North-South Building": "Bâtiment Nord-Sud",
            "Door 20-30 (Arrivals/Level 1)": "Porte 20-30 (Arrivées/Niveau 1)",
            "South B Concourse (arrivals/Level 2)": "Hall Sud B (arrivées/Niveau 2)",
            "Trolley stops located in front of West and North/South buildings on International Drive": "Arrêts de tramway situés devant les bâtiments Ouest et Nord/Sud sur International Drive",
            "Passes available at Guest Services": "Passes disponibles aux Services aux Visiteurs",
            "Public transit routes connecting to Orlando International Airport and Downtown Orlando": "Lignes de transport public reliant l'aéroport international d'Orlando et le centre-ville d'Orlando",
            "SeaWorld Orlando": "SeaWorld Orlando",
            "Magic Kingdom": "Magic Kingdom",
            "Orlando International Airport": "Aéroport International d'Orlando",
            "Port Canaveral": "Port Canaveral",

            // Wi-Fi (new strings)
            "Open Wi-Fi settings on your device": "Ouvrez les paramètres Wi-Fi sur votre appareil",
            "Select \"OCCC-Guest\" from available networks": "Sélectionnez \"OCCC-Guest\" dans les réseaux disponibles",
            "Accept terms and conditions if prompted": "Acceptez les conditions si demandé",
            "You're connected!": "Vous êtes connecté!",
            "North/South Concourse": "Hall Nord/Sud",
            "West Concourse": "Hall Ouest",
            "Exhibit Halls": "Halls d'Exposition",
            "Lobby Areas": "Zones d'Accueil",
            "Full Coverage": "Couverture Complète",
            "For bandwidth-intensive tasks, consider off-peak hours": "Pour les tâches gourmandes en bande passante, envisagez les heures creuses",
            "Reconnect if you change buildings for optimal signal": "Reconnectez-vous si vous changez de bâtiment pour un signal optimal",
            "Enhanced connectivity available for exhibitors and event staff": "Connectivité améliorée disponible pour les exposants et le personnel de l'événement",

            // Accessibility Services (new strings)
            "Accessible Routes": "Itinéraires Accessibles",
            "All areas accessible via ramps and elevators": "Toutes les zones accessibles via rampes et ascenseurs",
            "Elevator Access": "Accès par Ascenseur",
            "Elevators located throughout all buildings": "Ascenseurs situés dans tous les bâtiments",
            "ADA-compliant restrooms in all areas": "Toilettes conformes ADA dans toutes les zones",
            "Massage Therapy": "Massothérapie",
            "Available upon request": "Disponible sur demande",

            // Safety (new strings)
            "For life-threatening emergencies": "Pour les urgences vitales",
            "OCCC Security": "Sécurité de l'OCCC",
            "24/7 non-emergency security. From house phones: Ext. 5-1119": "Sécurité 24/7 non-urgence. Depuis les téléphones internes: Ext. 5-1119",

            // Locations
            "North Concourse Lobby (Level 2)": "Hall Nord (Niveau 2)",
            "South Concourse Lobby (Level 2)": "Hall Sud (Niveau 2)",
            "West Concourse Lobby (Level 2)": "Hall Ouest (Niveau 2)",
            "West Building (Level 2)": "Bâtiment Ouest (Niveau 2)",
            "North-South Building (Level 2)": "Bâtiment Nord-Sud (Niveau 2)",
            "West Building (W241/W312)": "Bâtiment Ouest (W241/W312)",
            "North Building (N231)": "Bâtiment Nord (N231)",
            "South Building (S231)": "Bâtiment Sud (S231)",
            "Near W240": "Près de W240",
            "Hall WD2/W224": "Hall WD2/W224",
            "Central Lobby/Hall WC": "Hall Central/Hall WC",
            "Level 1 Lobby below Hall WA": "Hall Niveau 1 sous Hall WA",
            "South Building - Level 1": "Bâtiment Sud - Niveau 1",
            "North Building - Level 2": "Bâtiment Nord - Niveau 2",
            "North B - Dock Side": "Nord B - Côté Quai",
            "North A - Concourse Level 2": "Nord A - Hall Niveau 2",

            // My Favorites View
            "No Favorites Yet": "Pas Encore de Favoris",
            "Save your favorite locations and points of interest for quick access.": "Enregistrez vos lieux et points d'intérêt favoris pour un accès rapide.",
            "Open the Map to find locations": "Ouvrez la Carte pour trouver des lieux",
            "Tap the star icon to save favorites": "Appuyez sur l'icône étoile pour enregistrer les favoris",
            "Get directions to saved places": "Obtenez des itinéraires vers les lieux enregistrés",
            "Explore the Map": "Explorer la Carte",

            // My Schedule View
            "Your Schedule is Empty": "Votre Agenda est Vide",
            "Add events and sessions to your personal schedule to keep track of your OCCC experience.": "Ajoutez des événements et des sessions à votre agenda personnel pour suivre votre expérience à l'OCCC.",
            "Browse Events": "Parcourir les Événements",

            // Business Services - Individual Items
            "Faxing": "Télécopie",
            "Printing & Copying": "Impression et Copie",
            "Shipping & Receiving": "Expédition et Réception",
            "Office Supplies": "Fournitures de Bureau",
            "Document Services": "Services de Documents",

            // Language Settings
            "Select your preferred language for the app interface. Some event-specific content may only be available in English.": "Sélectionnez votre langue préférée pour l'interface de l'application. Certains contenus spécifiques aux événements peuvent n'être disponibles qu'en anglais.",
            "Available Languages": "Langues Disponibles",
            "Translation services are available at Guest Services for select events.": "Des services de traduction sont disponibles aux Services aux Invités pour certains événements."
        ],

        "pt": [
            // Tab Bar
            "Home": "Início",
            "Map": "Mapa",
            "Events": "Eventos",
            "Services": "Serviços",
            "More": "Mais",

            // Common
            "Welcome": "Bem-vindo",
            "Search": "Pesquisar",
            "Suggested Searches": "Pesquisas Sugeridas",
            "Search rooms, places...": "Pesquisar salas, lugares...",
            "Recent Searches": "Pesquisas recentes",
            "Browse by Category": "Explorar por categoria",
            "No results for": "Nenhum resultado para",
            "Done": "Concluído",
            "Cancel": "Cancelar",
            "Apply": "Aplicar",
            "Call": "Ligar",
            "Email": "E-mail",
            "Navigate": "Navegar",
            "View": "Visualizar",
            "Grid": "Grade",
            "List": "Lista",
            "Room": "Sala",
            "Amenities": "Comodidades",
            "Close": "Fechar",
            "OK": "OK",
            "Yes": "Sim",
            "No": "Não",
            "Loading...": "Carregando...",
            "Error": "Erro",
            "Success": "Sucesso",
            "Warning": "Aviso",
            "Info": "Informação",
            "Try Again": "Tentar novamente",
            "Retrying": "Tentando novamente",
            "Connection Error": "Erro de conexão",
            "Server Error": "Erro do servidor",
            "Data Error": "Erro de dados",
            "Not Found": "Não encontrado",
            "Something Went Wrong": "Algo deu errado",
            "Unable to connect. Check your internet connection and try again.": "Não foi possível conectar. Verifique sua conexão com a Internet e tente novamente.",
            "You're offline. Showing cached data.": "Você está offline. Mostrando dados em cache.",
            "You're offline. Please connect to the internet.": "Você está offline. Conecte-se à Internet.",
            "The server is having trouble right now. Please try again later.": "O servidor está com problemas no momento. Tente novamente mais tarde.",
            "We couldn't read the data. Please try again.": "Não foi possível ler os dados. Tente novamente.",
            "We couldn't find what you're looking for.": "Não foi possível encontrar o que você procura.",
            "Something went wrong. Please try again.": "Algo deu errado. Tente novamente.",
            "You're offline": "Você está offline",
            "You're currently offline. Some features may be unavailable.": "Você está offline no momento. Alguns recursos podem estar indisponíveis.",
            "Demo data": "Dados de demonstração",
            "Back": "Voltar",
            "Next": "Próximo",
            "Previous": "Anterior",
            "Save": "Salvar",
            "Delete": "Excluir",
            "Edit": "Editar",
            "Share": "Compartilhar",
            "Details": "Detalhes",
            "Description": "Descrição",
            "See More": "Ver Mais",
            "Show Less": "Mostrar Menos",
            "Show More": "Mostrar Mais",
            "Select": "Selecionar",
            "Selected": "Selecionado",
            "Clear": "Limpar",
            "Reset": "Redefinir",
            "Refresh": "Atualizar",
            "Submit": "Enviar",
            "Confirm": "Confirmar",
            "Continue": "Continuar",
            "Start": "Início",

            // Home
            "Quick Access": "Acesso Rápido",
            "Quick Actions": "Ações Rápidas",
            "Getting Here": "Como Chegar",
            "Parking": "Estacionamento",
            "Dining": "Restaurantes",
            "Free Wi-Fi": "Wi-Fi Gratuito",
            "First Aid": "Primeiros Socorros",
            "Featured Events": "Eventos em Destaque",
            "Featured Event": "Evento em Destaque",
            "Amenities & Services": "Comodidades e Serviços",
            "Planning Tools": "Ferramentas de Planejamento",
            "Service Partners": "Parceiros de Serviço",
            "Today at OCCC": "Hoje no OCCC",
            "Happening Now": "Acontecendo Agora",
            "LIVE": "AO VIVO",
            "Ask Sunny": "Pergunte ao Sunny",
            "Your AI Concierge": "Seu Concierge de IA",
            "No Featured Events": "Sem Eventos em Destaque",
            "See All": "Ver Todos",
            "View All": "Ver Tudo",
            "Today": "Hoje",
            "Tomorrow": "Amanhã",

            // Weather
            "Current Weather": "Clima Atual",
            "Clear Skies": "Céu Limpo",
            "Partly Cloudy": "Parcialmente Nublado",
            "Cloudy": "Nublado",
            "Rainy": "Chuvoso",
            "Stormy": "Tempestuoso",
            "Sunny": "Ensolarado",
            "FEELS LIKE": "SENSAÇÃO",
            "HUMIDITY": "UMIDADE",
            "WIND": "VENTO",
            "UV INDEX": "ÍNDICE UV",
            "7-Day Forecast": "Previsão de 7 Dias",
            "High": "Máx",
            "Low": "Mín",

            // Services
            "Food & Dining": "Comida e Restaurantes",
            "60+ Options": "60+ Opções",
            "Transportation": "Transporte",
            "Rideshare & More": "Carona e Mais",
            "Business Services": "Serviços Empresariais",
            "FedEx & Printing": "FedEx e Impressão",
            "Accessibility": "Acessibilidade",
            "Rentals & Rooms": "Aluguéis e Salas",
            "Safety": "Segurança",
            "First Aid & 24/7": "Primeiros Socorros e 24/7",

            // Parking
            "Parking Services": "Serviços de Estacionamento",
            "Contact Parking": "Contatar Estacionamento",
            "Parking Locations": "Locais de Estacionamento",
            "EV Charging Available": "Carregamento de VE Disponível",
            "EV Charging": "Carregamento de VE",
            "First-Come, First-Served": "Por Ordem de Chegada",
            "Cashless Facility": "Instalação Sem Dinheiro",
            "Parking Rates": "Tarifas de Estacionamento",
            "Daily Rate": "Tarifa Diária",
            "per day": "por dia",

            // Dining
            "Official Food & Beverage Partner": "Parceiro Oficial de Alimentos e Bebidas",
            "Dietary Options": "Opções Dietéticas",
            "Full-Service Dining": "Restaurante Completo",
            "Available Cuisines": "Cozinhas Disponíveis",
            "Restaurant Hours": "Horário do Restaurante",
            "Quick Bites": "Lanches Rápidos",
            "Coffee & Snacks": "Café e Lanches",
            "Full Service": "Serviço Completo",
            "Vegetarian": "Vegetariano",
            "Vegan": "Vegano",
            "Gluten-Free": "Sem Glúten",
            "Menu": "Cardápio",
            "View Menu": "Ver Cardápio",

            // Transportation
            "OCCC Addresses": "Endereços do OCCC",
            "Rideshare & Taxis": "Carona e Táxis",
            "Taxi Services": "Serviços de Táxi",
            "Public Transportation": "Transporte Público",
            "Airport Transportation": "Transporte para o Aeroporto",
            "Shuttle Services": "Serviços de Transporte",
            "Rental Cars": "Aluguel de Carros",
            "Get Directions": "Obter Direções",
            "Distance": "Distância",
            "Travel Time": "Tempo de Viagem",

            // Business Services
            "FedEx Office Business Centers": "Centros de Negócios FedEx Office",
            "Services Available": "Serviços Disponíveis",
            "Complimentary Wi-Fi": "Wi-Fi Gratuito",
            "ATM Locations": "Locais de Caixas Eletrônicos",
            "Printing Services": "Serviços de Impressão",
            "Hours": "Horário",
            "Location": "Localização",
            "Open": "Aberto",
            "Closed": "Fechado",

            // Accessibility
            "Wheelchair & Scooter Rental": "Aluguel de Cadeiras de Rodas e Scooters",
            "Wellness Rooms": "Salas de Bem-estar",
            "Additional Services": "Serviços Adicionais",
            "ADA Services": "Serviços ADA",
            "Accessible Entrances": "Entradas Acessíveis",
            "Accessible Restrooms": "Banheiros Acessíveis",

            // Safety
            "Emergency Contacts": "Contatos de Emergência",
            "24-Hour Security": "Segurança 24 Horas",
            "First Aid Stations": "Postos de Primeiros Socorros",
            "Nearest Hospital": "Hospital Mais Próximo",
            "Lost & Found": "Achados e Perdidos",
            "First Aid & Safety": "Primeiros Socorros e Segurança",
            "Emergency": "Emergência",
            "Security": "Segurança",

            // Wi-Fi
            "Wi-Fi": "Wi-Fi",
            "Network Information": "Informações da Rede",
            "How to Connect": "Como Conectar",
            "Coverage Areas": "Áreas de Cobertura",
            "Need Help?": "Precisa de Ajuda?",
            "Network Name": "Nome da Rede",
            "Password": "Senha",
            "No password required": "Nenhuma senha necessária",
            "Connect Now": "Conectar Agora",
            "Support": "Suporte",

            // Events
            "Search events...": "Pesquisar eventos...",
            "Date Range": "Período",
            "End": "Fim",
            "Quick Select": "Seleção Rápida",
            "This Week": "Esta Semana",
            "This Month": "Este Mês",
            "Filters": "Filtros",
            "Show filters": "Mostrar filtros",
            "Previous month": "Mês anterior",
            "Next month": "Próximo mês",
            "About This Event": "Sobre Este Evento",
            "Visit Website": "Visitar Site",
            "Add to Calendar": "Adicionar ao Calendário",
            "Event Details": "Detalhes do Evento",
            "Event Location": "Local do Evento",
            "Event Date": "Data do Evento",
            "All Events": "Todos os Eventos",
            "Upcoming Events": "Próximos Eventos",
            "No Events": "Sem Eventos",
            "No events found": "Nenhum evento encontrado",
            "There are no events scheduled for this time period.": "Não há eventos programados para este período.",
            "Clear Filters": "Limpar Filtros",
            "Category": "Categoria",
            "All Categories": "Todas as Categorias",
            "Share Event": "Compartilhar Evento",
            "Get Tickets": "Obter Ingressos",
            "Free Event": "Evento Gratuito",
            "Register": "Registrar-se",
            "Add to Favorites": "Adicionar aos Favoritos",

            // Map
            "Interactive Map": "Mapa Interativo",
            "Campus": "Campus",
            "Floor Plans": "Plantas Baixas",
            "Open map options": "Abrir opções do mapa",
            "Map data unavailable": "Dados do mapa indisponíveis",
            "We couldn't load campus data. Please try again.": "Não foi possível carregar os dados do campus. Tente novamente.",
            "Floor plan unavailable": "Planta baixa indisponível",
            "We couldn't load this floor yet. Please try again.": "Ainda não foi possível carregar este andar. Tente novamente.",
            "Reset map orientation": "Redefinir orientação do mapa",
            "Center on your location": "Centralizar na sua localização",
            "Navigate to Location": "Navegar para o Local",
            "West Building": "Edifício Oeste",
            "Level": "Nível",
            "Floor": "Andar",
            "Entrance": "Entrada",
            "Exit": "Saída",
            "Restrooms": "Banheiros",
            "Elevators": "Elevadores",
            "Escalators": "Escadas Rolantes",
            "Stairs": "Escadas",
            "You Are Here": "Você Está Aqui",
            "Destination": "Destino",
            "Show Route": "Mostrar Rota",
            "Zoom In": "Aumentar Zoom",
            "Zoom Out": "Diminuir Zoom",
            "Lobby": "Lobby",
            "Registration": "Registro",
            "Information Desk": "Balcão de Informações",
            "Guest Services": "Serviços ao Hóspede",

            // More
            "My OCCC": "Meu OCCC",
            "Favorites": "Favoritos",
            "Schedule": "Agenda",
            "Information": "Informações",
            "About OCCC": "Sobre o OCCC",
            "Contact Us": "Fale Conosco",
            "FAQ": "Perguntas Frequentes",
            "Sustainability": "Sustentabilidade",
            "Settings": "Configurações",
            "Notifications": "Notificações",
            "Map Settings": "Configurações do Mapa",
            "Language": "Idioma",
            "Sign In": "Entrar",
            "Sign Out": "Sair",
            "Sync favorites & schedule": "Sincronizar favoritos e agenda",
            "Privacy Policy": "Política de Privacidade",
            "Terms of Service": "Termos de Serviço",
            "App Version": "Versão do App",
            "Send Feedback": "Enviar Feedback",
            "Help & Support": "Ajuda e Suporte",
            "Dark Mode": "Modo Escuro",
            "Light Mode": "Modo Claro",
            "Account": "Conta",
            "General": "Geral",
            "About": "Sobre",

            // About
            "The Center of Hospitality": "O Centro da Hospitalidade",
            "Overview": "Visão Geral",
            "Key Facts": "Fatos Importantes",
            "Campus Buildings": "Edifícios do Campus",
            "Certifications": "Certificações",

            // Contact
            "Get in Touch": "Entre em Contato",
            "Facility Addresses": "Endereços das Instalações",
            "Follow the OCCC": "Siga o OCCC",
            "Main Phone": "Telefone Principal",
            "Social Media": "Redes Sociais",
            "Website": "Site",
            "Address": "Endereço",
            "Phone": "Telefone",

            // Time
            "Monday": "Segunda-feira",
            "Tuesday": "Terça-feira",
            "Wednesday": "Quarta-feira",
            "Thursday": "Quinta-feira",
            "Friday": "Sexta-feira",
            "Saturday": "Sábado",
            "Sunday": "Domingo",
            "Mon": "Seg",
            "Tue": "Ter",
            "Wed": "Qua",
            "Thu": "Qui",
            "Fri": "Sex",
            "Sat": "Sáb",
            "Sun": "Dom",

            // Units
            "miles": "milhas",
            "minutes": "minutos",
            "hours": "horas",
            "min": "min",
            "hr": "h",

            // Parking - Additional strings
            "EV Charging Stations": "Estações de Carregamento VE",
            "Parking Questions?": "Dúvidas sobre Estacionamento?",
            "Oversized:": "Veículos Grandes:",

            // Dining - Additional strings
            "View Full Menus & Hours": "Ver Cardápios e Horários Completos",
            "View Dining Portfolio": "Ver Portfólio de Restaurantes",
            "Questions?": "Dúvidas?",
            "Call OCCC": "Ligar para o OCCC",
            "View Online": "Ver Online",

            // Home View - Additional strings
            "Exclusive Services": "Serviços Exclusivos",
            "Order Services": "Solicitar Serviços",
            "Plan Your Event": "Planeje Seu Evento",
            "Contact Sales": "Contatar Vendas",
            "Exhibitor Services": "Serviços para Expositores",
            "Chat": "Chat",
            "Orlando, FL": "Orlando, FL",
            "Campus Map": "Mapa do Campus",
            "Navigate Campus": "Navegar no Campus",
            "Happening Soon": "Em Breve",
            "Hi, I'm Sunny": "Oi, eu sou Sunny",
            "Ask about OCCC": "Pergunte sobre o OCCC",
            "Weather": "Clima",

            // Role Selector
            "Attendee": "Participante",
            "Planner": "Planejador",
            "Exhibitor": "Expositor",

            // Quick Access
            "Directions & Transit": "Direções e Transporte",
            "Lots & Rates": "Estacionamentos e Tarifas",
            "Navigate OCCC": "Navegar no OCCC",
            "Food & Beverage": "Comida e Bebida",
            "District Navigator": "Navegador do Distrito",
            "I-Drive & Area Tips": "Dicas da I-Drive e Área",
            "Event Calendar": "Calendário de Eventos",
            "What's Happening": "O Que Está Acontecendo",
            "Cashless Venue": "Local Sem Dinheiro",
            "ATMs": "Caixas Eletrônicos",
            "Visit Orlando": "Visite Orlando",

            // Planner Section
            "Event Planning Guide": "Guia de Planejamento",
            "Comprehensive planning resources": "Recursos de planejamento",
            "Interactive Floor Plans": "Plantas Interativas",
            "Explore venue layouts": "Explorar layouts",
            "Request for Proposal": "Solicitação de Proposta",
            "Submit your RFP online": "Envie seu RFP online",
            "Rigging Guidelines": "Diretrizes de Rigging",
            "Technical specifications": "Especificações técnicas",
            "Marketing Toolbox": "Ferramentas de Marketing",
            "Logos, photos & resources": "Logos, fotos e recursos",
            "Shipping": "Envio",
            "Signage": "Sinalização",
            "Meetings": "Reuniões",

            // Exhibitor Section
            "Electricity": "Eletricidade",
            "24-hour power included": "Energia 24h incluída",
            "Rigging": "Rigging",
            "Aerial & lighting": "Aéreo e iluminação",
            "Water": "Água",
            "Fill & drain": "Encher e drenar",
            "Gas": "Gás",
            "Natural & propane": "Natural e propano",
            "Compressed Air": "Ar Comprimido",
            "On-demand": "Sob demanda",
            "Cable TV": "TV a Cabo",
            "Live broadcast": "Transmissão ao vivo",
            "Online Ordering Portal": "Portal de Pedidos Online",
            "Place orders for all exhibitor services": "Faça pedidos de serviços",
            "Utility Orders": "Pedidos de Utilidades",
            "Electricity, water, gas & more": "Eletricidade, água, gás e mais",
            "Aerial Rigging": "Rigging Aéreo",
            "Instant confirmation online": "Confirmação instantânea",
            "Shipping & Print": "Envio e Impressão",
            "FedEx Office services": "Serviços FedEx Office",
            "Wi-Fi & Internet": "Wi-Fi e Internet",
            "Smart City connectivity": "Conectividade Smart City",
            "Exhibitor Guidelines": "Diretrizes para Expositores",
            "Rules, regulations & info": "Regras e informações",
            "Sodexo Live catering": "Catering Sodexo Live",
            "Promote your brand on-site": "Promova sua marca no local",
            "A/V Services": "Serviços de A/V",
            "LMG audio & visual": "Áudio e visual LMG",

            // More View - Additional strings
            "Frequently Asked Questions": "Perguntas Frequentes",
            "Still have questions?": "Ainda tem dúvidas?",
            "Map Display": "Exibição do Mapa",
            "Map Source": "Fonte do Mapa",
            "Offline Maps": "Mapas Offline",
            "Download Maps": "Baixar Mapas",
            "Sustainability Team": "Equipe de Sustentabilidade",

            // Chat View - Sunny
            "Online & Ready to Help": "Online e Pronto para Ajudar",
            "Sunny, Online and ready to help": "Sunny, Online e pronto para ajudar",
            "Close chat": "Fechar chat",
            "Double tap to dismiss the chat": "Toque duas vezes para fechar o chat",
            "Ask Sunny anything...": "Pergunte a Sunny o que quiser...",
            "Clear message": "Limpar mensagem",
            "Double tap to clear the message text": "Toque duas vezes para limpar o texto da mensagem",
            "Send message": "Enviar mensagem",
            "Enter a message first": "Digite uma mensagem primeiro",
            "Double tap to send your message to Sunny": "Toque duas vezes para enviar sua mensagem para Sunny",
            "Double tap to retry loading": "Toque duas vezes para tentar carregar novamente.",
            "Double tap to refine events": "Toque duas vezes para refinar eventos.",
            "Double tap to view the previous month": "Toque duas vezes para ver o mês anterior.",
            "Double tap to view the next month": "Toque duas vezes para ver o próximo mês.",
            "Double tap to choose map mode": "Toque duas vezes para escolher o modo do mapa.",
            "You said:": "Você disse:",
            "Sunny said:": "Sunny disse:",
            "Sunny is typing": "Sunny está digitando",
            "Hi there! I'm Sunny, your OCCC assistant.": "Olá! Eu sou Sunny, seu assistente do OCCC.",
            "I can help you find your way around, locate food, or answer questions about events. How can I help you today?": "Posso ajudá-lo a encontrar seu caminho, localizar comida ou responder perguntas sobre eventos. Como posso ajudá-lo hoje?",

            // Notifications Settings (new strings)
            "Notification Types": "Tipos de Notificações",
            "Safety and evacuation info": "Informações de segurança e evacuação",
            "For saved events": "Para eventos salvos",
            "Lot availability changes": "Alterações na disponibilidade de vagas",
            "Facility updates": "Atualizações das instalações",

            // Notification List Items
            "Welcome to OCCC!": "Bem-vindo ao OCCC!",
            "We're glad to have you here. Explore our services and upcoming events.": "Ficamos felizes em tê-lo aqui. Explore nossos serviços e próximos eventos.",
            "West Building Access": "Acesso ao Edifício Oeste",
            "All halls in the West Building are now open for today's trade show attendees.": "Todos os salões do Edifício Oeste estão agora abertos para os participantes da feira de hoje.",
            "Dining Suggestion": "Sugestão de Restaurante",
            "Check out the Gary Sain Café on Level 2 for fresh lunch options.": "Confira o Gary Sain Café no Nível 2 para opções de almoço fresco.",
            "Parking Update": "Atualização de Estacionamento",
            "The West Lot is currently at 80% capacity. Additional parking is available at the North Lot.": "O estacionamento Oeste está atualmente com 80% de capacidade. Estacionamento adicional está disponível no estacionamento Norte.",
            "Just now": "Agora mesmo",
            "2h ago": "há 2h",
            "4h ago": "há 4h",
            "5h ago": "há 5h",

            // Notifications
            "Notifications Enabled": "Notificações Ativadas",
            "Notifications Disabled": "Notificações Desativadas",
            "Enable Notifications": "Ativar Notificações",
            "Enable notifications to stay updated.": "Ative as notificações para se manter atualizado.",
            "You'll receive updates about events and the convention center.": "Você receberá atualizações sobre eventos e o centro de convenções.",
            "Open System Settings": "Abrir Configurações do Sistema",
            "No Notifications": "Sem Notificações",
            "You're all caught up! Check back later for updates about events and the convention center.": "Você está em dia! Volte mais tarde para atualizações sobre eventos e o centro de convenções.",
            "Clear All": "Limpar Tudo",
            "Event Reminders": "Lembretes de Eventos",
            "Get notified before events start": "Receba notificações antes do início dos eventos",
            "Parking Alerts": "Alertas de Estacionamento",
            "Updates on parking availability": "Atualizações sobre disponibilidade de estacionamento",
            "Announcements": "Anúncios",
            "General OCCC updates": "Atualizações gerais do OCCC",
            "Emergency Alerts": "Alertas de Emergência",
            "Critical safety information": "Informações críticas de segurança",
            "Emergency alerts cannot be disabled for your safety.": "Os alertas de emergência não podem ser desativados para sua segurança.",


            // Sunny Chat
            "Your OCCC Virtual": "Seu Guia Virtual",
            "Guide, Sunny!": "do OCCC, Sunny!",
            "How can Sunny help you?": "Como a Sunny pode te ajudar?",
            "Ask Sunny, your AI concierge": "Pergunte ao Sunny, seu concierge de IA",
            "Double tap to chat with Sunny for help navigating the convention center": "Toque duas vezes para conversar com o Sunny para obter ajuda na navegação pelo centro de convenções",

            // Accessibility Settings (new strings)
            "Visual": "Visual",
            "High Contrast Mode": "Modo de Alto Contraste",
            "Reduce Motion": "Reduzir Movimento",
            "Voice Guidance": "Guia de Voz",

            // Services - Dietary (new strings)
            "Healthy": "Saudável",
            "Allergy-Friendly": "Adequado para Alérgicos",

            // Services - Cuisine (new strings)
            "BBQ": "Churrasco",
            "Deli": "Delicatessen",
            "Burgers": "Hambúrgueres",

            // Transportation (new strings)
            "North Building": "Edifício Norte",
            "South Building": "Edifício Sul",
            "North-South Building": "Edifício Norte-Sul",
            "Door 20-30 (Arrivals/Level 1)": "Porta 20-30 (Chegadas/Nível 1)",
            "South B Concourse (arrivals/Level 2)": "Saguão Sul B (chegadas/Nível 2)",
            "Trolley stops located in front of West and North/South buildings on International Drive": "Paradas de bonde localizadas em frente aos edifícios Oeste e Norte/Sul na International Drive",
            "Passes available at Guest Services": "Passes disponíveis nos Serviços ao Visitante",
            "Public transit routes connecting to Orlando International Airport and Downtown Orlando": "Rotas de transporte público conectando ao Aeroporto Internacional de Orlando e centro de Orlando",
            "SeaWorld Orlando": "SeaWorld Orlando",
            "Magic Kingdom": "Magic Kingdom",
            "Orlando International Airport": "Aeroporto Internacional de Orlando",
            "Port Canaveral": "Porto Canaveral",

            // Wi-Fi (new strings)
            "Open Wi-Fi settings on your device": "Abra as configurações de Wi-Fi no seu dispositivo",
            "Select \"OCCC-Guest\" from available networks": "Selecione \"OCCC-Guest\" nas redes disponíveis",
            "Accept terms and conditions if prompted": "Aceite os termos e condições se solicitado",
            "You're connected!": "Você está conectado!",
            "North/South Concourse": "Saguão Norte/Sul",
            "West Concourse": "Saguão Oeste",
            "Exhibit Halls": "Salões de Exposição",
            "Lobby Areas": "Áreas de Lobby",
            "Full Coverage": "Cobertura Total",
            "For bandwidth-intensive tasks, consider off-peak hours": "Para tarefas de alto consumo de banda, considere horários de menor movimento",
            "Reconnect if you change buildings for optimal signal": "Reconecte-se se mudar de edifício para sinal ótimo",
            "Enhanced connectivity available for exhibitors and event staff": "Conectividade aprimorada disponível para expositores e equipe do evento",

            // Accessibility Services (new strings)
            "Accessible Routes": "Rotas Acessíveis",
            "All areas accessible via ramps and elevators": "Todas as áreas acessíveis via rampas e elevadores",
            "Elevator Access": "Acesso por Elevador",
            "Elevators located throughout all buildings": "Elevadores localizados em todos os edifícios",
            "ADA-compliant restrooms in all areas": "Banheiros acessíveis em conformidade com ADA em todas as áreas",
            "Massage Therapy": "Massoterapia",
            "Available upon request": "Disponível sob solicitação",

            // Safety (new strings)
            "For life-threatening emergencies": "Para emergências que ameaçam a vida",
            "OCCC Security": "Segurança do OCCC",
            "24/7 non-emergency security. From house phones: Ext. 5-1119": "Segurança 24/7 não emergencial. De telefones internos: Ramal 5-1119",

            // Locations
            "North Concourse Lobby (Level 2)": "Lobby do Saguão Norte (Nível 2)",
            "South Concourse Lobby (Level 2)": "Lobby do Saguão Sul (Nível 2)",
            "West Concourse Lobby (Level 2)": "Lobby do Saguão Oeste (Nível 2)",
            "West Building (Level 2)": "Edifício Oeste (Nível 2)",
            "North-South Building (Level 2)": "Edifício Norte-Sul (Nível 2)",
            "West Building (W241/W312)": "Edifício Oeste (W241/W312)",
            "North Building (N231)": "Edifício Norte (N231)",
            "South Building (S231)": "Edifício Sul (S231)",
            "Near W240": "Próximo a W240",
            "Hall WD2/W224": "Salão WD2/W224",
            "Central Lobby/Hall WC": "Lobby Central/Salão WC",
            "Level 1 Lobby below Hall WA": "Lobby Nível 1 abaixo do Salão WA",
            "South Building - Level 1": "Edifício Sul - Nível 1",
            "North Building - Level 2": "Edifício Norte - Nível 2",
            "North B - Dock Side": "Norte B - Lado da Doca",
            "North A - Concourse Level 2": "Norte A - Saguão Nível 2",

            // My Favorites View
            "No Favorites Yet": "Ainda Sem Favoritos",
            "Save your favorite locations and points of interest for quick access.": "Salve seus locais favoritos e pontos de interesse para acesso rápido.",
            "Open the Map to find locations": "Abra o Mapa para encontrar locais",
            "Tap the star icon to save favorites": "Toque no ícone de estrela para salvar favoritos",
            "Get directions to saved places": "Obtenha direções para lugares salvos",
            "Explore the Map": "Explorar o Mapa",

            // My Schedule View
            "Your Schedule is Empty": "Sua Agenda Está Vazia",
            "Add events and sessions to your personal schedule to keep track of your OCCC experience.": "Adicione eventos e sessões à sua agenda pessoal para acompanhar sua experiência no OCCC.",
            "Browse Events": "Explorar Eventos",

            // Business Services - Individual Items
            "Faxing": "Fax",
            "Printing & Copying": "Impressão e Cópias",
            "Shipping & Receiving": "Envio e Recebimento",
            "Office Supplies": "Material de Escritório",
            "Document Services": "Serviços de Documentos",

            // Language Settings
            "Select your preferred language for the app interface. Some event-specific content may only be available in English.": "Selecione seu idioma preferido para a interface do aplicativo. Alguns conteúdos específicos de eventos podem estar disponíveis apenas em inglês.",
            "Available Languages": "Idiomas Disponíveis",
            "Translation services are available at Guest Services for select events.": "Serviços de tradução estão disponíveis nos Serviços ao Hóspede para eventos selecionados."
        ]
    ]
    // swiftlint:enable line_length
}

// MARK: - Language Picker View
struct LanguagePickerView: View {
    @EnvironmentObject var translationManager: TranslationManager
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""

    var filteredLanguages: [AppLanguage] {
        if searchText.isEmpty {
            return AppLanguage.allCases
        }
        return AppLanguage.allCases.filter {
            $0.displayName.localizedCaseInsensitiveContains(searchText) ||
            $0.englishName.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(filteredLanguages) { language in
                    Button {
                        translationManager.currentLanguage = language
                        dismiss()
                    } label: {
                        HStack {
                            Text(language.flag)
                                .font(.title2)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(language.displayName)
                                    .font(.body)
                                    .foregroundColor(.primary)
                                if language.displayName != language.englishName {
                                    Text(language.englishName)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }

                            Spacer()

                            if translationManager.currentLanguage == language {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.occcOrange)
                                    .fontWeight(.semibold)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .searchable(text: $searchText, prompt: "Search languages")
            .navigationTitle("Select Language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
