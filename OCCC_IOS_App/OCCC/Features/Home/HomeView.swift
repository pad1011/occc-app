import SwiftUI

// MARK: - User Role Enum
enum UserRole: String, CaseIterable, Identifiable {
    case attendee = "Attendee"
    case planner = "Planner"
    case exhibitor = "Exhibitor"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .attendee: return "person.fill"
        case .planner: return "calendar.badge.clock"
        case .exhibitor: return "building.2.fill"
        }
    }
}

struct HomeView: View {
    @StateObject var viewModel: HomeViewModel
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var analytics: AnalyticsTracker
    @State private var showChat = false
    @State private var showWeather = false
    @State private var showNotifications = false
    @State private var selectedRole: UserRole = .attendee

    var body: some View {
        NavigationStack {
            ZStack {
                // Global Background
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

                // Ambient Background Orbs
                GeometryReader { geo in
                    Circle()
                        .fill(LinearGradient(colors: [.occcOrange.opacity(0.15), .occcOrange.opacity(0.01)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .blur(radius: 80)
                        .frame(width: geo.size.width * 1.2)
                        .offset(x: -geo.size.width * 0.4, y: -geo.size.height * 0.1)

                    Circle()
                        .fill(LinearGradient(colors: [.occcGold.opacity(0.1), .occcGold.opacity(0.01)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .blur(radius: 60)
                        .frame(width: geo.size.width * 0.8)
                        .offset(x: geo.size.width * 0.6, y: geo.size.height * 0.3)

                    Circle()
                        .fill(Color.occcDarkOrange.opacity(0.05))
                        .blur(radius: 50)
                        .frame(width: geo.size.width * 0.5)
                        .offset(x: geo.size.width * 0.1, y: geo.size.height * 0.7)
                }
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        // Header with Logo
                        HomeHeaderView(showChat: $showChat, showNotifications: $showNotifications)
                            .padding(.top, 8)

                        // Offline Banner
                        OfflineBanner()
                            .padding(.horizontal)

                        if appState.isDemoMode {
                            DemoModeBanner()
                                .padding(.horizontal)
                        }

                        // Role Selector Tabs
                        RoleSegmentedControl(selectedRole: $selectedRole)
                            .padding(.horizontal)

                        TodayStripView(
                            featuredEvent: viewModel.featuredEvents.first,
                            showNotifications: $showNotifications
                        )
                        .padding(.horizontal)

                        QuickActionDock(actions: [
                            QuickDockAction(
                                title: translationManager.t("Map"),
                                icon: "map.fill",
                                color: .occcOrange
                            ) {
                                analytics.track(event: .tap(name: "quick_action_map"))
                                appState.selectedTab = .map
                            },
                            QuickDockAction(
                                title: translationManager.t("Events"),
                                icon: "calendar",
                                color: .occcGold
                            ) {
                                analytics.track(event: .tap(name: "quick_action_events"))
                                appState.selectedTab = .events
                            },
                            QuickDockAction(
                                title: translationManager.t("Parking"),
                                icon: "parkingsign.circle.fill",
                                color: .occcDarkOrange
                            ) {
                                analytics.track(event: .tap(name: "quick_action_parking"))
                                appState.navigateToService(.parking)
                            },
                            QuickDockAction(
                                title: translationManager.t("Dining"),
                                icon: "fork.knife",
                                color: .occcOrange
                            ) {
                                analytics.track(event: .tap(name: "quick_action_dining"))
                                appState.navigateToService(.dining)
                            }
                        ])
                        .padding(.horizontal)

                        // Role-specific Content
                        switch selectedRole {
                        case .attendee:
                            AttendeeContentView(
                                viewModel: viewModel,
                                showWeather: $showWeather,
                                appState: appState
                            )
                        case .planner:
                            PlannerContentView()
                        case .exhibitor:
                            ExhibitorContentView()
                        }

                        // Bottom Spacer
                        Color.clear.frame(height: 100)
                    }
                }
                .refreshable {
                    await viewModel.refresh()
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showChat) {
                ChatView()
            }
            .sheet(isPresented: $showWeather) {
                WeatherDetailView()
            }
            .sheet(isPresented: $showNotifications) {
                NotificationCenterView()
            }
        }
        .task {
            await viewModel.loadData()
        }
    }
}

// MARK: - Role Segmented Control
struct RoleSegmentedControl: View {
    @Binding var selectedRole: UserRole
    @Namespace private var animation
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 0) {
            ForEach(UserRole.allCases) { role in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        selectedRole = role
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: role.icon)
                            .font(.brandCaptionSemibold)

                        Text(translationManager.t(role.rawValue))
                            .font(.brandCaptionRounded)
                    }
                    .foregroundColor(selectedRole == role ? .white : .occcGray)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background {
                        if selectedRole == role {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.occcOrange, .occcDarkOrange],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .matchedGeometryEffect(id: "ACTIVETAB", in: animation)
                                .shadow(color: .occcOrange.opacity(0.4), radius: 8, y: 4)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(role.rawValue) view")
                .accessibilityHint(selectedRole == role ? "Currently selected" : "Double tap to switch to \(role.rawValue) content")
                .accessibilityAddTraits(selectedRole == role ? .isSelected : [])
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Color.white.opacity(0.9))
                .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        )
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
        )
    }
}

// MARK: - Today Strip & Quick Actions
struct QuickDockAction: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
}

struct QuickActionDock: View {
    let actions: [QuickDockAction]

    var body: some View {
        HStack(spacing: 20) {
            ForEach(actions) { action in
                Button {
                    action.action()
                } label: {
                    VStack(spacing: 8) {
                        ZStack {
                            GlassCircleBackground(size: 44)

                            Circle()
                                .stroke(action.color.opacity(0.35), lineWidth: 1.5)
                                .frame(width: 44, height: 44)

                            Image(systemName: action.icon)
                                .font(.brandCaptionSemibold)
                                .foregroundColor(action.color)
                        }

                        Text(action.title)
                            .font(.brandMicroCaption)
                            .foregroundColor(.occcGray)
                            .lineLimit(1)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 6)
                    .glassButton(cornerRadius: 16)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .glassCard(cornerRadius: 24)
    }
}

struct TodayStripView: View {
    let featuredEvent: Event?
    @Binding var showNotifications: Bool
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var analytics: AnalyticsTracker

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(translationManager.t("Today at OCCC"))
                .font(.brand(.caption, weight: .black))
                .textCase(.uppercase)
                .foregroundColor(.secondary)
                .padding(.horizontal, 6)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    if let event = featuredEvent {
                        TodayChip(
                            icon: "sparkles",
                            title: translationManager.t("Featured Event"),
                            subtitle: event.title,
                            tint: .occcOrange
                        ) {
                            analytics.track(event: .tap(name: "featured_event_from_today"))
                            appState.selectedTab = .events
                        }
                    } else {
                        TodayChip(
                            icon: "calendar.badge.exclamationmark",
                            title: translationManager.t("Featured Event"),
                            subtitle: translationManager.t("No Featured Events"),
                            tint: .occcOrange
                        ) {
                            analytics.track(event: .tap(name: "featured_event_from_today"))
                            appState.selectedTab = .events
                        }
                    }

                    if appState.isNotificationsEnabled {
                        let notificationCount = appState.isDemoMode ? DemoContent.notifications.count : 0
                        TodayChip(
                            icon: "bell.badge.fill",
                            title: translationManager.t("Notifications"),
                            subtitle: notificationCount > 0 ? "\(notificationCount)" : translationManager.t("View"),
                            tint: .occcRedOrange
                        ) {
                            analytics.track(event: .tap(name: "notifications_from_today"))
                            showNotifications = true
                        }
                    }
                }
                .padding(.horizontal, 6)
            }
        }
    }
}

struct TodayChip: View {
    let icon: String
    let title: String
    let subtitle: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(tint.opacity(0.15))
                            .frame(width: 32, height: 32)

                        Image(systemName: icon)
                            .font(.caption.weight(.bold))
                            .foregroundColor(tint)
                    }

                    Text(title)
                        .font(.brandCaptionSemibold)
                        .foregroundColor(.occcGray)
                        .lineLimit(1)
                }

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            .frame(width: 180, alignment: .leading)
            .padding(12)
            .glassCard(cornerRadius: 20)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Attendee Content View
struct AttendeeContentView: View {
    @ObservedObject var viewModel: HomeViewModel
    @Binding var showWeather: Bool
    var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager

    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            // Weather Card
            if appState.isWeatherEnabled {
                BentoWelcomeCard(showWeather: $showWeather)
                    .padding(.horizontal)
            }

            // Quick Actions Grid
            VStack(alignment: .leading, spacing: 12) {
                Text(translationManager.t("Quick Access"))
                    .font(.brand(.caption, weight: .black))
                    .textCase(.uppercase)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 24)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    AttendeeQuickActionCard(
                        title: translationManager.t("Getting Here"),
                        subtitle: translationManager.t("Directions & Transit"),
                        icon: "car.fill",
                        color: .occcOrange
                    ) {
                        appState.navigateToService(.transportation)
                    }

                    AttendeeQuickActionCard(
                        title: translationManager.t("Parking"),
                        subtitle: translationManager.t("Lots & Rates"),
                        icon: "parkingsign.circle.fill",
                        color: .occcDarkOrange
                    ) {
                        appState.navigateToService(.parking)
                    }

                    AttendeeQuickActionCard(
                        title: translationManager.t("Campus Map"),
                        subtitle: translationManager.t("Navigate OCCC"),
                        icon: "map.fill",
                        color: .occcGold
                    ) {
                        appState.selectedTab = .map
                    }

                    AttendeeQuickActionCard(
                        title: translationManager.t("Dining"),
                        subtitle: translationManager.t("Food & Beverage"),
                        icon: "fork.knife",
                        color: .occcOrange
                    ) {
                        appState.navigateToService(.dining)
                    }

                    AttendeeQuickActionCard(
                        title: translationManager.t("District Navigator"),
                        subtitle: translationManager.t("I-Drive & Area Tips"),
                        icon: "location.magnifyingglass",
                        color: .blue
                    ) {
                        openURL("https://www.occc.net/navigator")
                    }

                    AttendeeQuickActionCard(
                        title: translationManager.t("Event Calendar"),
                        subtitle: translationManager.t("What's Happening"),
                        icon: "calendar.badge.clock",
                        color: .purple
                    ) {
                        openURL("https://events.occc.net")
                    }
                }
                .padding(.horizontal)
            }

            if !happeningNowItems.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text(translationManager.t("Happening Now"))
                        .font(.brand(.caption, weight: .black))
                        .textCase(.uppercase)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 24)

                    VStack(spacing: 12) {
                        ForEach(happeningNowItems) { item in
                            HappeningNowRow(item: item)
                        }
                    }
                    .padding(.horizontal)
                }
            }

            // Amenities Section
            VStack(alignment: .leading, spacing: 12) {
                Text(translationManager.t("Amenities & Services"))
                    .font(.brand(.caption, weight: .black))
                    .textCase(.uppercase)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 24)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        AmenityChip(icon: "wifi", label: translationManager.t("Free Wi-Fi")) {
                            appState.navigateToService(.wifi)
                        }
                        AmenityChip(icon: "creditcard.fill", label: translationManager.t("Cashless Venue")) {
                            appState.navigateToService(.businessServices)
                        }
                        AmenityChip(icon: "cross.case.fill", label: translationManager.t("First Aid")) {
                            appState.navigateToService(.safety)
                        }
                        AmenityChip(icon: "figure.roll", label: translationManager.t("Accessibility")) {
                            appState.navigateToService(.accessibility)
                        }
                        AmenityChip(icon: "banknote.fill", label: translationManager.t("ATMs")) {
                            appState.navigateToService(.businessServices)
                        }
                        AmenityChip(icon: "leaf.fill", label: translationManager.t("Sustainability")) {
                            openURL("https://www.occc.net/About-Us/Sustainability")
                        }
                        AmenityChip(icon: "globe.americas.fill", label: translationManager.t("Visit Orlando")) {
                            openURL("https://www.visitorlando.com")
                        }
                    }
                    .padding(.horizontal)
                }
            }

            // Featured Event
            if let event = viewModel.featuredEvents.first {
                VStack(alignment: .leading, spacing: 12) {
                    Text(translationManager.t("Featured Event"))
                        .font(.brand(.caption, weight: .black))
                        .textCase(.uppercase)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 24)

                    BentoEventCard(event: event) {
                        appState.selectedTab = .events
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    private var happeningNowItems: [HappeningNowItem] {
        let now = Date()
        var items = viewModel.featuredEvents.map { event in
            HappeningNowItem(
                id: event.id,
                title: event.title,
                startDate: event.startDate,
                endDate: event.endDate,
                location: event.location.displayName
            )
        }

        if items.isEmpty && appState.isDemoMode {
            items = DemoContent.scheduledItems.map { event in
                HappeningNowItem(
                    id: event.id,
                    title: event.title,
                    startDate: event.startDate,
                    endDate: event.endDate,
                    location: event.location
                )
            }
        }

        let upcoming = items.filter { $0.endDate >= now && $0.startDate <= now.addingTimeInterval(60 * 60 * 6) }
        return Array(upcoming.sorted { $0.startDate < $1.startDate }.prefix(3))
    }
}

// MARK: - Planner Content View
struct PlannerContentView: View {
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState

    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            // Planner Hero Card
            PlannerHeroCard()
                .padding(.horizontal)

            // Planning Tools
            VStack(alignment: .leading, spacing: 12) {
                Text(translationManager.t("Planning Tools"))
                    .font(.brand(.caption, weight: .black))
                    .textCase(.uppercase)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 24)

                VStack(spacing: 12) {
                    PlannerActionRow(
                        icon: "doc.text.fill",
                        title: translationManager.t("Event Planning Guide"),
                        subtitle: translationManager.t("Comprehensive planning resources"),
                        color: .occcOrange
                    ) {
                        openURL("https://www.occc.net/Planner/Plan-Your-Event")
                    }

                    PlannerActionRow(
                        icon: "map.fill",
                        title: translationManager.t("Interactive Floor Plans"),
                        subtitle: translationManager.t("Explore venue layouts"),
                        color: .occcDarkOrange
                    ) {
                        appState.selectedTab = .map
                    }

                    PlannerActionRow(
                        icon: "envelope.fill",
                        title: translationManager.t("Request for Proposal"),
                        subtitle: translationManager.t("Submit your RFP online"),
                        color: .occcGold
                    ) {
                        openURL("https://www.occc.net/Planner/Book-an-Event")
                    }

                    PlannerActionRow(
                        icon: "theatermasks.fill",
                        title: translationManager.t("Chapin Theater"),
                        subtitle: translationManager.t("2,643-seat performance venue"),
                        color: .purple
                    ) {
                        openURL("https://www.occc.net/Planner/Chapin-Theater")
                    }

                    PlannerActionRow(
                        icon: "arrow.up.and.down.and.arrow.left.and.right",
                        title: translationManager.t("Rigging Guidelines"),
                        subtitle: translationManager.t("Technical specifications"),
                        color: .gray
                    ) {
                        openURL("https://www.occc.net/Planner/Rigging-Guidelines")
                    }

                    PlannerActionRow(
                        icon: "megaphone.fill",
                        title: translationManager.t("Marketing Toolbox"),
                        subtitle: translationManager.t("Logos, photos & resources"),
                        color: .cyan
                    ) {
                        openURL("https://www.occc.net/About-Us/Marketing-Toolbox")
                    }
                }
                .padding(.horizontal)
            }

            // Service Partners
            VStack(alignment: .leading, spacing: 12) {
                Text(translationManager.t("Service Partners"))
                    .font(.brand(.caption, weight: .black))
                    .textCase(.uppercase)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 24)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ServicePartnerCard(icon: "cup.and.saucer.fill", name: "Sodexo Live", service: translationManager.t("F&B")) {
                        openURL("https://www.occc.net/Planner/Service-Partners/Food-Beverage")
                    }
                    ServicePartnerCard(icon: "video.fill", name: "LMG", service: translationManager.t("A/V")) {
                        openURL("https://www.occc.net/Planner/Service-Partners/Audio-Visual")
                    }
                    ServicePartnerCard(icon: "shippingbox.fill", name: "FedEx", service: translationManager.t("Shipping")) {
                        openURL("https://www.occc.net/Planner/Service-Partners/Shipping-Print")
                    }
                    ServicePartnerCard(icon: "wifi", name: "Smart City", service: "Wi-Fi") {
                        openURL("https://www.occc.net/Planner/Service-Partners/Wi-Fi-Internet")
                    }
                    ServicePartnerCard(icon: "tv.fill", name: translationManager.t("Digital"), service: translationManager.t("Signage")) {
                        openURL("https://www.occc.net/Planner/Service-Partners/Digital-Signage")
                    }
                    ServicePartnerCard(icon: "leaf.fill", name: translationManager.t("Green"), service: translationManager.t("Meetings")) {
                        openURL("https://www.occc.net/Planner/Plan-Your-Event/Sustainability")
                    }
                }
                .padding(.horizontal)
            }

            // Contact Card
            PlannerContactCard()
                .padding(.horizontal)
        }
    }
}

// MARK: - Exhibitor Content View
struct ExhibitorContentView: View {
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState

    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }

    var body: some View {
        VStack(spacing: 20) {
            // Exhibitor Hero Card
            ExhibitorHeroCard()
                .padding(.horizontal)

            // Exclusive Services
            VStack(alignment: .leading, spacing: 12) {
                Text(translationManager.t("Exclusive Services"))
                    .font(.brand(.caption, weight: .black))
                    .textCase(.uppercase)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 24)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ExhibitorServiceCard(
                            icon: "bolt.fill",
                            title: translationManager.t("Electricity"),
                            description: translationManager.t("24-hour power included"),
                            color: .yellow
                        ) {
                            openURL("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging")
                        }
                        ExhibitorServiceCard(
                            icon: "light.beacon.max.fill",
                            title: translationManager.t("Rigging"),
                            description: translationManager.t("Aerial & lighting"),
                            color: .occcOrange
                        ) {
                            openURL("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging")
                        }
                        ExhibitorServiceCard(
                            icon: "drop.fill",
                            title: translationManager.t("Water"),
                            description: translationManager.t("Fill & drain"),
                            color: .blue
                        ) {
                            openURL("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging")
                        }
                        ExhibitorServiceCard(
                            icon: "flame.fill",
                            title: translationManager.t("Gas"),
                            description: translationManager.t("Natural & propane"),
                            color: .red
                        ) {
                            openURL("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging")
                        }
                        ExhibitorServiceCard(
                            icon: "wind",
                            title: translationManager.t("Compressed Air"),
                            description: translationManager.t("On-demand"),
                            color: .cyan
                        ) {
                            openURL("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging")
                        }
                        ExhibitorServiceCard(
                            icon: "tv.fill",
                            title: translationManager.t("Cable TV"),
                            description: translationManager.t("Live broadcast"),
                            color: .purple
                        ) {
                            openURL("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging")
                        }
                    }
                    .padding(.horizontal)
                }
            }

            // Order Services
            VStack(alignment: .leading, spacing: 12) {
                Text(translationManager.t("Order Services"))
                    .font(.brand(.caption, weight: .black))
                    .textCase(.uppercase)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 24)

                VStack(spacing: 12) {
                    // Online Ordering Portal - Primary CTA
                    ExhibitorActionRow(
                        icon: "cart.fill",
                        title: translationManager.t("Online Ordering Portal"),
                        subtitle: translationManager.t("Place orders for all exhibitor services"),
                        color: .occcNavy
                    ) {
                        openURL("https://occc.ungerboeck.net/prod/app85.cshtml?AppCode=COE&CC=3&OrgCode=10")
                    }

                    ExhibitorActionRow(
                        icon: "bolt.circle.fill",
                        title: translationManager.t("Utility Orders"),
                        subtitle: translationManager.t("Electricity, water, gas & more"),
                        color: .occcOrange
                    ) {
                        openURL("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging")
                    }

                    ExhibitorActionRow(
                        icon: "light.beacon.max.fill",
                        title: translationManager.t("Aerial Rigging"),
                        subtitle: translationManager.t("Instant confirmation online"),
                        color: .occcDarkOrange
                    ) {
                        openURL("https://www.occc.net/Exhibitor/Utilities-Aerial-Rigging")
                    }

                    ExhibitorActionRow(
                        icon: "shippingbox.fill",
                        title: translationManager.t("Shipping & Print"),
                        subtitle: translationManager.t("FedEx Office services"),
                        color: .purple
                    ) {
                        openURL("https://www.occc.net/Exhibitor/Service-Partners/Shipping-Print")
                    }

                    ExhibitorActionRow(
                        icon: "wifi",
                        title: translationManager.t("Wi-Fi & Internet"),
                        subtitle: translationManager.t("Smart City connectivity"),
                        color: .blue
                    ) {
                        openURL("https://www.occc.net/Exhibitor/Service-Partners/Wi-Fi-Internet")
                    }

                    ExhibitorActionRow(
                        icon: "doc.text.fill",
                        title: translationManager.t("Exhibitor Guidelines"),
                        subtitle: translationManager.t("Rules, regulations & info"),
                        color: .gray
                    ) {
                        openURL("https://www.occc.net/Exhibitor/Guidelines-Information")
                    }

                    ExhibitorActionRow(
                        icon: "fork.knife",
                        title: translationManager.t("Food & Beverage"),
                        subtitle: translationManager.t("Sodexo Live catering"),
                        color: .green
                    ) {
                        openURL("https://www.occc.net/Exhibitor/Service-Partners/Food-Beverage")
                    }

                    ExhibitorActionRow(
                        icon: "tv.fill",
                        title: translationManager.t("Digital Signage"),
                        subtitle: translationManager.t("Promote your brand on-site"),
                        color: .indigo
                    ) {
                        openURL("https://www.occc.net/Exhibitor/Service-Partners/Digital-Signage")
                    }

                    ExhibitorActionRow(
                        icon: "video.fill",
                        title: translationManager.t("A/V Services"),
                        subtitle: translationManager.t("LMG audio & visual"),
                        color: .pink
                    ) {
                        openURL("https://www.occc.net/Exhibitor/Service-Partners/Audio-Visual")
                    }
                }
                .padding(.horizontal)
            }

            // Exhibitor Contact
            ExhibitorContactCard()
                .padding(.horizontal)
        }
    }
}

// MARK: - Supporting Views for Attendee

struct AttendeeQuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 44, height: 44)
                    .shadow(color: color.opacity(0.3), radius: 6, y: 3)

                Image(systemName: icon)
                    .font(.brandCardTitle)
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(translationManager.t(title))
                    .font(.brandBodyRounded)
                    .foregroundColor(.occcGray)
                    .lineLimit(1)

                Text(translationManager.t(subtitle))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .background(Color.white.opacity(0.6))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.6), lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            action()
        }
        .accessibilityLabel("\(title), \(subtitle)")
        .accessibilityHint("Double tap to open")
        .accessibilityAddTraits(.isButton)
    }
}

struct HappeningNowItem: Identifiable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let location: String
}

struct HappeningNowRow: View {
    let item: HappeningNowItem
    @EnvironmentObject var translationManager: TranslationManager

    private var isLive: Bool {
        let now = Date()
        return now >= item.startDate && now <= item.endDate
    }

    private var timeText: String {
        if Calendar.current.isDateInToday(item.startDate) {
            return item.startDate.formatted(.dateTime.hour().minute())
        }
        return item.startDate.formatted(.dateTime.month().day().hour().minute())
    }

    var body: some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 6)
                .fill(isLive ? Color.occcOrange : Color.occcGold)
                .frame(width: 6)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(item.title)
                        .font(.brandBodyRounded)
                        .foregroundColor(.occcGray)

                    if isLive {
                        Text(translationManager.t("LIVE"))
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.occcOrange)
                            .cornerRadius(6)
                    }
                }

                Text(timeText)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(item.location)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.9))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 6, y: 3)
    }
}

struct AmenityChip: View {
    let icon: String
    let label: String
    var action: (() -> Void)? = nil
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.brandCaptionSemibold)
                .foregroundColor(.occcOrange)

            Text(translationManager.t(label))
                .font(.brandFootnoteSemibold)
                .foregroundColor(.occcGray)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassButton(cornerRadius: 20)
        .contentShape(Rectangle())
        .onTapGesture {
            action?()
        }
        .accessibilityLabel(label)
        .accessibilityHint("Double tap to view \(label) information")
    }
}

struct AskSunnyBannerCompact: View {
    @State private var showChat = false
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 16) {
            SunnyGlassBadge(imageName: "sunny_icon", size: 54)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(translationManager.t("Ask Sunny"))
                    .font(.brandHeadlineRounded)
                    .foregroundColor(.white)

                Text(translationManager.t("Your AI Concierge"))
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.9))
            }

            Spacer()

            Image(systemName: "chevron.right.circle.fill")
                .font(.title2)
                .foregroundColor(.white.opacity(0.8))
                .accessibilityHidden(true)
        }
        .padding(16)
        .background(Color(red: 69/255, green: 90/255, blue: 100/255))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        .contentShape(Rectangle())
        .onTapGesture {
            showChat = true
        }
        .accessibilityLabel(translationManager.t("Ask Sunny, your AI concierge"))
        .accessibilityHint(translationManager.t("Double tap to chat with Sunny for help navigating the convention center"))
        .sheet(isPresented: $showChat) {
            ChatView()
        }
    }
}

// MARK: - Supporting Views for Planner

struct PlannerHeroCard: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(translationManager.t("Plan Your Event"))
                        .font(.brandTitleRounded)
                        .foregroundColor(.white)

                    Text(translationManager.t("Comprehensive planning support for your next event"))
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                Image(systemName: "calendar.badge.clock")
                    .font(.brandIconLarge)
                    .foregroundColor(.white.opacity(0.3))
            }

            HStack(spacing: 12) {
                PlannerStatBadge(value: "7M+", label: "Sq. Ft.")
                PlannerStatBadge(value: "2.1M", label: "Exhibit")
                PlannerStatBadge(value: "200+", label: "Events/Yr")
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.occcNavy, Color.occcGray],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .shadow(color: .occcNavy.opacity(0.3), radius: 12, y: 6)
    }
}

struct PlannerStatBadge: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.brandBodyRounded)
                .foregroundColor(.white)
            Text(label)
                .font(.brandMicroCaption)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white.opacity(0.15))
        .cornerRadius(10)
    }
}

struct PlannerActionRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    var action: (() -> Void)? = nil
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 48, height: 48)

                Image(systemName: icon)
                    .font(.brandCardTitle)
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(translationManager.t(title))
                    .font(.brandBodyRounded)
                    .foregroundColor(.occcGray)

                Text(translationManager.t(subtitle))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.5))
                .accessibilityHidden(true)
        }
        .padding(16)
        .background(Color.white.opacity(0.9))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
        .contentShape(Rectangle())
        .onTapGesture {
            action?()
        }
        .accessibilityLabel("\(title), \(subtitle)")
        .accessibilityHint("Double tap to open")
    }
}

struct ServicePartnerCard: View {
    let icon: String
    let name: String
    let service: String
    var action: (() -> Void)? = nil

    var body: some View {
        Button {
            action?()
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.brandIconSmall)
                    .foregroundColor(.occcOrange)

                Text(name)
                    .font(.brandSmallCaptionRounded)
                    .foregroundColor(.occcGray)
                    .lineLimit(1)

                Text(service)
                    .font(.brandMicroCaption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.9))
            .cornerRadius(14)
            .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(name), \(service) services")
        .accessibilityHint("Double tap to learn more")
    }
}

struct PlannerContactCard: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "phone.circle.fill")
                    .font(.title2)
                    .foregroundColor(.occcOrange)

                VStack(alignment: .leading, spacing: 2) {
                    Text(translationManager.t("Contact Sales"))
                        .font(.headline)
                        .foregroundColor(.occcGray)
                    Text("1-800-345-9845 | sales@occc.net")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            HStack(spacing: 12) {
                Button {
                    HapticManager.shared.buttonTap()
                    if let url = URL(string: "tel:8003459845") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack {
                        Image(systemName: "phone.fill")
                        Text(translationManager.t("Call"))
                    }
                    .font(.brandCaptionSemibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.occcOrange)
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Call sales at 1-800-345-9845")
                .accessibilityHint("Double tap to call")

                Button {
                    HapticManager.shared.buttonTap()
                    if let url = URL(string: "mailto:sales@occc.net") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack {
                        Image(systemName: "envelope.fill")
                        Text(translationManager.t("Email"))
                    }
                    .font(.brandCaptionSemibold)
                    .foregroundColor(.occcOrange)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.occcOrange.opacity(0.1))
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Email sales at sales@occc.net")
                .accessibilityHint("Double tap to compose email")
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.9))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

// MARK: - Supporting Views for Exhibitor

struct ExhibitorHeroCard: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(translationManager.t("Exhibitor Services"))
                        .font(.brandTitleRounded)
                        .foregroundColor(.white)

                    Text(translationManager.t("Your exclusive provider for utilities & rigging"))
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                Image(systemName: "building.2.fill")
                    .font(.brandIconLarge)
                    .foregroundColor(.white.opacity(0.3))
            }

            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(.green)
                Text(translationManager.t("Flat-rate pricing • All labor included"))
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.9))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.15))
            .cornerRadius(10)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.occcOrange, Color.occcDarkOrange],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .shadow(color: .occcOrange.opacity(0.3), radius: 12, y: 6)
    }
}

struct ExhibitorServiceCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    var action: (() -> Void)? = nil
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .font(.brandCardTitle)
                    .foregroundColor(color)
            }

            Text(translationManager.t(title))
                .font(.brandCaptionRounded)
                .foregroundColor(.occcGray)

            Text(translationManager.t(description))
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(14)
        .frame(width: 130)
        .background(Color.white.opacity(0.9))
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.05), radius: 6, y: 3)
        .contentShape(Rectangle())
        .onTapGesture {
            action?()
        }
        .accessibilityLabel("\(title), \(description)")
        .accessibilityHint("Double tap to order this service")
    }
}

struct ExhibitorActionRow: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    var action: (() -> Void)? = nil
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 48, height: 48)

                Image(systemName: icon)
                    .font(.brandCardTitle)
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(translationManager.t(title))
                    .font(.brandBodyRounded)
                    .foregroundColor(.occcGray)

                Text(translationManager.t(subtitle))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary.opacity(0.5))
                .accessibilityHidden(true)
        }
        .padding(16)
        .background(Color.white.opacity(0.9))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
        .contentShape(Rectangle())
        .onTapGesture {
            action?()
        }
        .accessibilityLabel("\(title), \(subtitle)")
        .accessibilityHint("Double tap to open")
    }
}

struct ExhibitorContactCard: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "headphones.circle.fill")
                    .font(.title2)
                    .foregroundColor(.occcOrange)

                VStack(alignment: .leading, spacing: 2) {
                    Text(translationManager.t("Exhibitor Services"))
                        .font(.headline)
                        .foregroundColor(.occcGray)
                    Text("(407) 685-9824 | Exhibit.Services@occc.net")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }

            HStack(spacing: 10) {
                Button {
                    HapticManager.shared.buttonTap()
                    if let url = URL(string: "tel:4076859824") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "phone.fill")
                        Text(translationManager.t("Call"))
                    }
                    .font(.brandFootnoteSemibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.occcOrange)
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Call Exhibitor Services at 407-685-9824")
                .accessibilityHint("Double tap to call")

                Button {
                    HapticManager.shared.buttonTap()
                    if let url = URL(string: "mailto:Exhibit.Services@occc.net") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "envelope.fill")
                        Text(translationManager.t("Email"))
                    }
                    .font(.brandFootnoteSemibold)
                    .foregroundColor(.occcOrange)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.occcOrange.opacity(0.1))
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Email Exhibitor Services at Exhibit.Services@occc.net")
                .accessibilityHint("Double tap to compose email")

                Button {
                    HapticManager.shared.buttonTap()
                    if let url = URL(string: "https://hostedusa6.whoson.com/newchat/chat.aspx?domain=occc.ungerboeck.com") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                        Text(translationManager.t("Chat"))
                    }
                    .font(.brandFootnoteSemibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.green)
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Live chat with Exhibitor Services")
                .accessibilityHint("Double tap to start a live chat")
            }
        }
        .padding(16)
        .background(Color.white.opacity(0.9))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

// MARK: - Bento Cards

struct BentoWelcomeCard: View {
    @Binding var showWeather: Bool
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.brandMicroCaption)
                    Text(translationManager.t("Orlando, FL"))
                        .font(.brandSmallCaption)
                }
                .foregroundColor(.occcGray.opacity(0.7))

                Text("72°")
                    .font(.brandDisplayLarge)
                    .foregroundColor(.occcGray)

                Text(translationManager.t("Clear Skies"))
                    .font(.brandFootnoteSemibold)
                    .foregroundColor(.occcGray.opacity(0.7))
            }

            Spacer()

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.occcGold.opacity(0.3), .occcOrange.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                    .blur(radius: 8)

                Image(systemName: "sun.max.fill")
                    .font(.brandIconLarge)
                    .symbolRenderingMode(.multicolor)
                    .shadow(color: .occcGold.opacity(0.5), radius: 8)
            }
            .accessibilityHidden(true)
        }
        .padding(16)
        .liquidGlassCard(cornerRadius: 24, tintColor: .occcGold)
        .contentShape(Rectangle())
        .hapticTap(style: .medium) {
            showWeather = true
        }
        .accessibilityLabel("Weather in Orlando, Florida: 72 degrees, Clear Skies")
        .accessibilityHint("Double tap for detailed weather forecast")
    }
}

struct BentoMapCard: View {
    let action: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Immersive Map Texture Background
            LinearGradient(
                colors: [Color.occcOrange.opacity(0.2), Color.occcGold.opacity(0.1)],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            .background(.ultraThinMaterial)

            // Abstract Grid Lines
            GeometryReader { geo in
                Path { path in
                    for i in 0...5 {
                        let y = CGFloat(i) * (geo.size.height / 5)
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                    for i in 0...5 {
                        let x = CGFloat(i) * (geo.size.width / 5)
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: geo.size.height))
                    }
                }
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 44, height: 44)
                        .shadow(color: .black.opacity(0.1), radius: 6, y: 3)

                    Image(systemName: "map.fill")
                        .font(.brandCardTitle)
                        .foregroundColor(.occcOrange)
                }

                Spacer()

                Text(translationManager.t("Campus Map"))
                    .font(.custom("AvenirNext-Bold", size: 20))
                    .foregroundColor(.occcGray)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(translationManager.t("Navigate Campus"))
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.occcGray.opacity(0.7))
                    .lineLimit(1)
            }
            .padding(18)
        }
        .liquidGlassCard(cornerRadius: 28, tintColor: .occcOrange)
        .clipped()
        .contentShape(Rectangle())
        .hapticTap(style: .medium) {
            action()
        }
        .accessibilityLabel("Campus Map, Navigate the convention center")
        .accessibilityHint("Double tap to open interactive map")
    }
}

struct BentoServiceCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 38, height: 38)
                    .shadow(color: color.opacity(0.3), radius: 5, y: 2)

                Image(systemName: icon)
                    .font(.brandSubheadline)
                    .foregroundColor(color)
            }

            Spacer()

            Text(translationManager.t(title))
                .font(.brandBodyRounded)
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [color, color.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(28)
        .clipped()
        .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 5)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
        .contentShape(Rectangle())
        .hapticTap(style: .medium) {
            action()
        }
        .accessibilityLabel(title)
        .accessibilityHint("Double tap to open")
    }
}

struct BentoEventCard: View {
    let event: Event
    let action: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 16) {
            // Date Badge (Modern)
            VStack(spacing: 2) {
                Text(event.startDate.formatted(.dateTime.day()))
                    .font(.brandCardTitle)
                Text(event.startDate.formatted(.dateTime.month(.abbreviated)).uppercased())
                    .font(.brandMicroCaption)
            }
            .foregroundColor(.white)
            .frame(width: 64, height: 64)
            .background(
                LinearGradient(colors: [.occcOrange, .occcRedOrange], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(16)
            .shadow(color: .occcOrange.opacity(0.3), radius: 8, y: 4)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.occcOrange)
                        .frame(width: 6, height: 6)
                    Text(translationManager.t("Happening Soon"))
                        .font(.brandMicroCaption)
                        .textCase(.uppercase)
                        .foregroundColor(.occcOrange)
                }

                Text(event.title)
                    .font(.brandHeadlineRounded)
                    .lineLimit(1)
                    .foregroundColor(.occcGray)

                Text(event.location.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.secondary.opacity(0.5))
                .accessibilityHidden(true)
        }
        .padding(16)
        .liquidGlassCard(cornerRadius: 28, tintColor: .occcOrange)
        .contentShape(Rectangle())
        .hapticTap(style: .medium) {
            action()
        }
        .accessibilityLabel("\(event.title), \(event.startDate.formatted(.dateTime.month().day())), at \(event.location.displayName)")
        .accessibilityHint("Double tap to view event details")
    }
}

struct BentoSmallCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 40, height: 40)
                    .shadow(color: color.opacity(0.2), radius: 4, y: 2)

                Image(systemName: icon)
                    .font(.brandBodyBold)
                    .foregroundColor(color)
            }

            Text(translationManager.t(title))
                .font(.brandBodyRounded)
                .foregroundColor(.occcGray)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.secondary.opacity(0.4))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .liquidGlassCard(cornerRadius: 24, tintColor: color)
        .contentShape(Rectangle())
        .hapticTap(style: .light) {
            action()
        }
        .accessibilityLabel(title)
        .accessibilityHint("Double tap to open")
    }
}

// MARK: - Custom Header (Hero Banner Style)
struct HomeHeaderView: View {
    @Binding var showChat: Bool
    @Binding var showNotifications: Bool
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var analytics: AnalyticsTracker
    @State private var sparkleOpacity: Double = 0.6
    @State private var showLanguagePicker: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            // Top Bar with Logo centered and Action Buttons to the right
            HStack(alignment: .center) {
                // OCCC Logo - Large and prominent (matching reference)
                Image("occc_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 120)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if let url = URL(string: "https://www.occc.net") {
                            UIApplication.shared.open(url)
                        }
                    }
                    .accessibilityLabel("OCCC Logo")
                    .accessibilityHint("Double tap to visit OCCC website")

                Spacer()

                // Action Buttons to the right of logo
                HStack(spacing: 10) {
                    // Language Picker
                    Button {
                        showLanguagePicker = true
                        analytics.track(event: .tap(name: "language_picker"))
                    } label: {
                        TopBarButton(icon: "globe", isEmoji: false)
                    }
                    .accessibilityLabel("Language")
                    .accessibilityHint("Double tap to change language")

                    // Phone Button - Call OCCC Main Number
                    Button {
                        if let url = URL(string: "tel:4076859800") {
                            if UIApplication.shared.canOpenURL(url) {
                                UIApplication.shared.open(url)
                            }
                        }
                        analytics.track(event: .tap(name: "call_occc"))
                    } label: {
                        TopBarButton(icon: "phone.fill", isEmoji: false)
                    }
                    .accessibilityLabel("Call OCCC")
                    .accessibilityHint("Double tap to call OCCC main number")

                    // Notification Button with Badge
                    if appState.isNotificationsEnabled {
                        Button {
                            HapticManager.shared.buttonTap()
                            showNotifications = true
                            analytics.track(event: .tap(name: "notifications_open"))
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                TopBarButton(icon: "bell.fill", isEmoji: false)

                                // Unread badge
                                if PushNotificationManager.shared.unreadCount > 0 {
                                    NotificationBadge(count: PushNotificationManager.shared.unreadCount)
                                        .offset(x: 6, y: -6)
                                }
                            }
                        }
                        .accessibilityLabel("Notifications")
                        .accessibilityHint("Double tap to view notifications")
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            // Hero Banner with Professional Sunny mascot
            if appState.isChatEnabled {
                Button {
                    showChat = true
                    analytics.track(event: .tap(name: "chat_open"))
                } label: {
                    ZStack {
                        // Background - Solid Matte Slate/Navy to match Android version
                        Color(red: 69/255, green: 90/255, blue: 100/255) // Sophisticated matte slate gray-blue
                            .overlay(
                                LinearGradient(
                                    colors: [Color.black.opacity(0.1), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )

                        // Layered Content Layout
                        ZStack {
                            // Sunny Navigation Compass Mascot - Clean floating integration
                            HStack {
                                Spacer()
                                Image("sunny_icon")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 120, height: 120)
                                    .mask {
                                        Image("sunny_icon")
                                            .resizable()
                                            .scaledToFit()
                                            .luminanceToAlpha()
                                    }
                                    .blendMode(.screen)
                                    .offset(x: 12, y: -20)
                            }

                            // Main Content Overlay
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 8) {
                                    Image(systemName: "sparkles")
                                        .font(.caption2)
                                        .foregroundColor(.occcGold)
                                    Text(translationManager.t("Meet Sunny"))
                                        .font(.brandFootnoteSemibold)
                                        .foregroundColor(.occcGold)
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(translationManager.t("Your OCCC Virtual"))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                        .allowsTightening(true)
                                    Text(translationManager.t("Concierge"))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                        .allowsTightening(true)
                                }
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .layoutPriority(1)
                                .padding(.trailing, 90)

                                Spacer()

                                // Full-width Search Bar look-alike (Android Compass Style)
                                HStack(spacing: 12) {
                                    Image(systemName: "location.fill") // GPS Arrow from Android screenshot
                                        .font(.footnote)
                                        .foregroundColor(.occcOrange)

                                    Text(translationManager.t("How can Sunny help you?"))
                                        .font(.brandCaption)
                                        .foregroundColor(.occcGray.opacity(0.9))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)

                                    Spacer()

                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.title3)
                                        .foregroundColor(.occcOrange)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .cornerRadius(20)
                                .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
                            }
                            .padding(.vertical, 20)
                            .padding(.horizontal, 24)
                        }
                    }
                    .frame(height: 195)
                    .clipShape(RoundedRectangle(cornerRadius: 28))
                    .shadow(color: Color.black.opacity(0.2), radius: 15, x: 0, y: 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Ask Sunny about OCCC")
                .accessibilityHint("Double tap to chat with Sunny, your AI assistant for navigating the convention center")
                .padding(.horizontal, 16)
            }
        }
        .onAppear {
            // Sparkle pulsing animation
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                sparkleOpacity = 1.0
            }
        }
        .sheet(isPresented: $showLanguagePicker) {
            LanguagePickerView()
                .environmentObject(translationManager)
        }
    }
}

// MARK: - Hero Banner Button Style
struct HeroBannerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Top Bar Button
struct TopBarButton: View {
    let icon: String
    let isEmoji: Bool

    var body: some View {
        ZStack {
            GlassCircleBackground(size: 40)

            if isEmoji {
                Text(icon)
                    .font(.brandCardTitle)
            } else {
                Image(systemName: icon)
                    .foregroundColor(.occcOrange)
                    .font(.brandBodySemibold)
            }
        }
    }
}

struct HeaderActionButton: View {
    let icon: String
    let isEmoji: Bool

    var body: some View {
        ZStack {
            GlassCircleBackground(size: 44)

            if isEmoji {
                Text(icon)
                    .font(.brandHeadline)
            } else {
                Image(systemName: icon)
                    .foregroundColor(.occcOrange)
                    .font(.brandSubheadline)
            }
        }
    }
}

struct HeaderButton: View {
    let icon: String
    let isEmoji: Bool

    var body: some View {
        ZStack {
            GlassCircleBackground(size: 48)

            if isEmoji {
                Text(icon)
                    .font(.brandIconSmall)
            } else {
                Image(systemName: icon)
                    .foregroundColor(.occcOrange)
                    .font(.brandCardTitle)
            }
        }
    }
}

struct FavoriteChipView: View {
    let poi: POI

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.occcOrange.opacity(0.1))
                    .frame(width: 40, height: 40)

                Image(systemName: poi.type.iconName)
                    .foregroundColor(.occcOrange)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(poi.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)

                if let roomCode = poi.roomCode {
                    Text(roomCode)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.trailing, 16)
        .padding(.leading, 8)
        .padding(.vertical, 8)
        .background(Color.white)
        .cornerRadius(40)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

// MARK: - View Model (Unchanged)
@MainActor
class HomeViewModel: ObservableObject {
    @Published var featuredEvents: [Event] = []
    @Published var favorites: [POI] = []
    @Published var currentAlert: OCCCAlert?
    @Published var isLoading = false
    @Published var error: Error?

    private let fetchEventsUseCase: FetchEventsUseCase
    private let poiRepository: POIRepositoryProtocol
    private let alertRepository: AlertRepositoryProtocol
    private let emergencyRepository: EmergencyRepositoryProtocol

    init(
        fetchEventsUseCase: FetchEventsUseCase,
        poiRepository: POIRepositoryProtocol,
        alertRepository: AlertRepositoryProtocol,
        emergencyRepository: EmergencyRepositoryProtocol
    ) {
        self.fetchEventsUseCase = fetchEventsUseCase
        self.poiRepository = poiRepository
        self.alertRepository = alertRepository
        self.emergencyRepository = emergencyRepository
    }

    func loadData() async {
        isLoading = true
        defer { isLoading = false }

        await loadFeaturedEvents()
        await loadFavorites()
        await loadAlerts()
    }

    func refresh() async {
        await loadData()
    }

    func dismissAlert() {
        currentAlert = nil
    }

    private func loadFeaturedEvents() async {
        do {
            featuredEvents = try await fetchEventsUseCase.getFeatured()
        } catch {
            self.error = error
        }
    }

    private func loadFavorites() async {
        favorites = await poiRepository.getFavorites()
    }

    private func loadAlerts() async {
        guard AppEnvironment.liveDataEnabled, !AppConfig.isDemoMode else {
            currentAlert = nil
            return
        }

        do {
            let status = try await emergencyRepository.fetchStatus()
            if let emergencyAlert = alert(from: status) {
                currentAlert = emergencyAlert
                return
            }
        } catch {
            // Non-blocking: fall back to standard alerts.
        }

        do {
            let alerts = try await alertRepository.fetchAlerts()
            currentAlert = alerts.sorted { $0.priority > $1.priority }.first
        } catch {
            self.error = error
        }
    }

    private func alert(from status: EmergencyStatus) -> OCCCAlert? {
        guard status.active else { return nil }

        let priority: AlertPriority
        switch status.level {
        case .critical:
            priority = .critical
        case .warning:
            priority = .high
        case .info:
            priority = .medium
        case .none:
            priority = .critical
        }

        return OCCCAlert(
            id: "emergency_status",
            title: status.title ?? "Emergency Alert",
            message: status.message ?? "Please follow OCCC staff instructions.",
            type: .emergency,
            priority: priority,
            createdAt: status.updatedAt ?? Date(),
            expiresAt: nil,
            actionURL: nil
        )
    }

    /// Preview instance using in-memory stub repositories
    static var preview: HomeViewModel {
        HomeViewModel(
            fetchEventsUseCase: FetchEventsUseCase(repository: PreviewEventRepository()),
            poiRepository: PreviewPOIRepository(),
            alertRepository: PreviewAlertRepository(),
            emergencyRepository: PreviewEmergencyRepository()
        )
    }
}

// MARK: - Preview Stubs (minimal implementations for SwiftUI previews)
private final class PreviewEventRepository: EventRepositoryProtocol {
    func fetchEvents(dateRange: DateRange, categories: [String]?) async throws -> [Event] { [] }
    func getEvent(id: String) async throws -> Event { throw APIError.noData }
    func searchEvents(query: String) async throws -> [Event] { [] }
    func getFeaturedEvents() async throws -> [Event] { [] }
}

private final class PreviewPOIRepository: POIRepositoryProtocol {
    func getAllPOIs() async throws -> [POI] { [] }
    func getPOIs(type: POIType) async throws -> [POI] { [] }
    func getPOIs(building: Building, floor: FloorLevel?) async throws -> [POI] { [] }
    func searchPOIs(query: String) async throws -> [POI] { [] }
    func getPOI(id: String) async throws -> POI? { nil }
    func getFavorites() async -> [POI] { [] }
    func addFavorite(_ poi: POI) async {}
    func removeFavorite(_ poi: POI) async {}
    func isFavorite(_ poi: POI) async -> Bool { false }
}

private final class PreviewAlertRepository: AlertRepositoryProtocol {
    func fetchAlerts() async throws -> [OCCCAlert] { [] }
}

private final class PreviewEmergencyRepository: EmergencyRepositoryProtocol {
    func fetchStatus() async throws -> EmergencyStatus {
        EmergencyStatus(active: false, level: nil, title: nil, message: nil, updatedAt: nil)
    }

    func fetchResources() async throws -> [EmergencyResource] { [] }
}

// MARK: - Preview
// Note: Mock repositories moved to OCCCTests/Mocks/MockRepositories.swift
#Preview {
    // Use DemoContent for previews - mocks are in test target
    HomeView(viewModel: HomeViewModel.preview)
        .environmentObject(AppState())
        .environmentObject(TranslationManager())
        .environmentObject(AnalyticsTracker.shared)
}

// MARK: - Notifications List View (Consolidated to fix scope issues)
struct NotificationsListView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState
    
    let notifications = DemoContent.notifications
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        if appState.isDemoMode {
                            DemoModeBanner()
                        }

                        ForEach(notifications) { item in
                            NotificationRow(item: item)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle(translationManager.t("Notifications"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(translationManager.t("Done")) {
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
}

struct NotificationRow: View {
    let item: NotificationItem
    @EnvironmentObject var translationManager: TranslationManager
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(item.type.color.opacity(0.1))
                    .frame(width: 44, height: 44)

                Image(systemName: item.type.icon)
                    .foregroundColor(item.type.color)
                    .font(.brandCardTitle)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(translationManager.t(item.title))
                        .font(.headline)
                        .foregroundColor(.occcGray)
                    
                    Spacer()
                    
                    Text(item.relativeTime)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Text(translationManager.t(item.message))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
            }
        }
        .padding(16)
        .background(.ultraThinMaterial)
        .background(Color.white.opacity(0.6))
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
    }
}
