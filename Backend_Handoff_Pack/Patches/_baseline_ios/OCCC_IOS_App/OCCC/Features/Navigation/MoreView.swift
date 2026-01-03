import SwiftUI

struct MoreView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            ZStack {
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

                // Ambient Background Orbs (matching HomeView style)
                GeometryReader { geo in
                    Circle()
                        .fill(Color.occcOrange.opacity(0.08))
                        .blur(radius: 60)
                        .frame(width: 300)
                        .offset(x: -100, y: 100)

                    Circle()
                        .fill(Color.occcGold.opacity(0.06))
                        .blur(radius: 60)
                        .frame(width: 250)
                        .offset(x: geo.size.width - 150, y: geo.size.height - 400)
                }
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Account Section (Premium Card)
                        AccountOverviewCard(authManager: authManager)
                            .padding(.horizontal)

                        // Quick Actions Grid
                        VStack(alignment: .leading, spacing: 16) {
                            MoreSectionHeader(title: translationManager.t("My OCCC"))

                            HStack(spacing: 16) {
                                NavigationLink {
                                    MyFavoritesView()
                                } label: {
                                    MoreFeatureCardLabel(title: translationManager.t("Favorites"), icon: "star.fill", color: .occcOrange)
                                }
                                .buttonStyle(.plain)
                                .simultaneousGesture(TapGesture().onEnded { _ in
                                    HapticManager.shared.buttonTap()
                                })

                                NavigationLink {
                                    MyScheduleView()
                                } label: {
                                    MoreFeatureCardLabel(title: translationManager.t("Schedule"), icon: "calendar", color: .occcGold)
                                }
                                .buttonStyle(.plain)
                                .simultaneousGesture(TapGesture().onEnded { _ in
                                    HapticManager.shared.buttonTap()
                                })
                            }
                            .padding(.horizontal)
                        }

                        // Information Section Cards
                        VStack(alignment: .leading, spacing: 16) {
                            MoreSectionHeader(title: translationManager.t("Information"))

                            VStack(spacing: 12) {
                                MoreListRow(title: translationManager.t("About OCCC"), icon: "info.circle.fill", color: .occcOrange, destination: AboutView())
                                MoreListRow(title: translationManager.t("Contact Us"), icon: "phone.circle.fill", color: .occcDarkOrange, destination: ContactView())
                                MoreListRow(title: translationManager.t("FAQ"), icon: "questionmark.circle.fill", color: .occcGold, destination: FAQView())
                                MoreListRow(title: translationManager.t("Sustainability"), icon: "leaf.circle.fill", color: .green, destination: SustainabilityView())
                            }
                            .padding(.horizontal)
                        }

                        // Settings Section
                        VStack(alignment: .leading, spacing: 16) {
                            MoreSectionHeader(title: translationManager.t("Settings"))

                            VStack(spacing: 12) {
                                MoreListRow(title: translationManager.t("Notifications"), icon: "bell.fill", color: .occcRedOrange, destination: NotificationSettingsView())
                                MoreListRow(title: translationManager.t("Map Settings"), icon: "map.fill", color: .occcOrange, destination: MapSettingsView())
                                MoreListRow(title: translationManager.t("Language"), icon: "globe", color: .blue, destination: LanguageSettingsView())
                                MoreListRow(title: translationManager.t("Accessibility"), icon: "accessibility", color: .purple, destination: AppAccessibilitySettingsView())
#if DEBUG
                                MoreListRow(title: translationManager.t("Demo Mode"), icon: "sparkles", color: .occcOrange, destination: DemoSettingsView())
#endif
                            }
                            .padding(.horizontal)
                        }

                        // Version & Footer
                        VStack(spacing: 8) {
                            Text("OCCC App v1.0.0")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            
                            Text("© 2025 Orange County Convention Center")
                                .font(.system(size: 10))
                                .foregroundColor(.secondary.opacity(0.8))
                        }
                        .padding(.vertical, 20)
                        
                        Color.clear.frame(height: 80)
                    }
                    .padding(.top)
                }
            }
            .navigationTitle(translationManager.t("More"))
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct AccountOverviewCard: View {
    @ObservedObject var authManager: AuthenticationManager
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        NavigationLink {
            AccountView()
        } label: {
            HStack(spacing: 16) {
                if authManager.isAuthenticated, let user = authManager.currentUser {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(user.fullName ?? "OCCC User")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(translationManager.t("Signed in with Apple"))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                } else {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 50, height: 50)
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(translationManager.t("Sign In"))
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(translationManager.t("Sync favorites & schedule"))
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(24)
            .background(
                LinearGradient(colors: [Color.occcNavy, Color.occcGray], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .cornerRadius(28)
            .shadow(color: Color.occcNavy.opacity(0.2), radius: 10, y: 5)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded { _ in
            HapticManager.shared.cardTap()
        })
    }
}

struct MoreSectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 14, weight: .black))
            .textCase(.uppercase)
            .foregroundColor(.secondary)
            .padding(.horizontal, 24)
            .padding(.top, 8)
    }
}

struct MoreFeatureCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button {
            HapticManager.shared.buttonTap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.1))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.headline)
                        .foregroundColor(color)
                }

                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.occcGray)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .liquidGlassCard(cornerRadius: 24, tintColor: color)
        }
        .buttonStyle(.plain)
    }
}

struct MoreFeatureCardLabel: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.headline)
                    .foregroundColor(color)
            }

            Text(title)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.occcGray)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .liquidGlassCard(cornerRadius: 24, tintColor: color)
    }
}

struct MoreListRow<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    let destination: Content

    var body: some View {
        NavigationLink {
            destination
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.05))
                        .frame(width: 36, height: 36)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(color)
                }

                Text(title)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.occcGray)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary.opacity(0.4))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .liquidGlassCard(cornerRadius: 20, tintColor: color)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded { _ in
            HapticManager.shared.buttonTap()
        })
    }
}

// These are used by MoreView, keeping them here for simplicity or moving them to separate files if needed.
struct AboutView: View {
    @EnvironmentObject var translationManager: TranslationManager
    
    var body: some View {
        ZStack {
            // Background
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()
            
            // Ambient Orbs
            GeometryReader { geo in
                Circle()
                    .fill(Color.occcOrange.opacity(0.05))
                    .blur(radius: 60)
                    .frame(width: 300)
                    .offset(x: -100, y: 100)
                
                Circle()
                    .fill(Color.occcNavy.opacity(0.05))
                    .blur(radius: 60)
                    .frame(width: 300)
                    .offset(x: geo.size.width - 200, y: geo.size.height - 300)
            }
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    // Hero Image (Full-width landscape)
                    Image("occc_building")
                        .resizable()
                        .scaledToFill()
                        .frame(height: 220)
                        .clipped()
                    
                    VStack(alignment: .leading, spacing: 24) {
                        // Title Section
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(translationManager.t("The Center of Hospitality"))
                                    .font(.system(size: 10, weight: .black))
                                    .textCase(.uppercase)
                                    .foregroundColor(.occcOrange)
                                
                                Text("Orange County Convention Center")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.occcGray)
                                
                                Text("Orlando, Florida")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 24)

                    // Overview
                    VStack(alignment: .leading, spacing: 12) {
                        Text(translationManager.t("Overview"))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)

                        Text(translationManager.t("The Orange County Convention Center is one of the nation's premier meeting, convention, and tradeshow facilities. Located in the heart of Orlando's tourism corridor, the OCCC welcomes groups from 100 to hundreds of thousands of attendees."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineSpacing(4)
                    }
                    .padding(.horizontal, 24)

                    // Key Facts Grid
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Key Facts"))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)
                            .padding(.horizontal, 24)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            FactCard(icon: "building.2.fill", value: "7M+", label: "Gross Sq. Ft.")
                            FactCard(icon: "square.grid.2x2.fill", value: "2.1M", label: "Exhibit Space")
                            FactCard(icon: "person.3.fill", value: "1.5M", label: "Annual Attendees")
                            FactCard(icon: "calendar", value: "200+", label: "Events/Year")
                        }
                        .padding(.horizontal, 24)
                    }

                    // Buildings
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Campus Buildings"))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)
                            .padding(.horizontal, 24)

                        VStack(spacing: 14) {
                            BuildingInfoCard(
                                name: "West Building",
                                address: "9800 International Drive",
                                features: ["Halls WA-WD", "Chapin Theater", "Tangerine Ballroom"]
                            )

                            BuildingInfoCard(
                                name: "North Concourse",
                                address: "9400 Universal Boulevard",
                                features: ["Halls NA-NB", "Meeting Rooms", "North Ballroom"]
                            )

                            BuildingInfoCard(
                                name: "South Concourse",
                                address: "9899 International Drive",
                                features: ["Halls SA-SB", "Meeting Rooms", "South Ballroom"]
                            )
                        }
                        .padding(.horizontal, 24)
                    }

                    // Certifications
                    VStack(alignment: .leading, spacing: 12) {
                        Text(translationManager.t("Certifications"))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)
                            .padding(.horizontal, 24)

                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.green.opacity(0.1))
                                    .frame(width: 50, height: 50)
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.green)
                                    .font(.title2)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text("GBAC STAR Accredited")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                Text(translationManager.t("Highest standard for facility cleaning and disease prevention."))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                        .padding(.horizontal)
                    }

                    Color.clear.frame(height: 100)
                    }
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translationManager.t("About OCCC"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FactCard: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.occcNavy)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct BuildingInfoCard: View {
    let name: String
    let address: String
    let features: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(name)
                .font(.subheadline)
                .fontWeight(.semibold)
            Text(address)
                .font(.caption)
                .foregroundColor(.occcCoral)

            HStack {
                ForEach(features, id: \.self) { feature in
                    Text(feature)
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.occcLightGray)
                        .cornerRadius(4)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct PartnerRow: View {
    let name: String

    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text(name)
                .font(.subheadline)
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

struct ContactView: View {
    @EnvironmentObject var translationManager: TranslationManager
    
    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Main Contact Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(translationManager.t("Get in Touch"))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)
                        Text(translationManager.t("Our team is here to help you navigate your OCCC experience."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)

                    // Contact Action Cards
                    VStack(spacing: 14) {
                        ContactButton(
                            icon: "phone.fill",
                            title: "Main Line",
                            value: "(407) 685-9800",
                            action: { openURL("tel:4076859800") }
                        )

                        ContactButton(
                            icon: "phone.fill",
                            title: "Toll-Free",
                            value: "(800) 345-9845",
                            action: { openURL("tel:8003459845") }
                        )

                        ContactButton(
                            icon: "envelope.fill",
                            title: "General Inquiries",
                            value: "info@occc.net",
                            action: { openURL("mailto:info@occc.net") }
                        )
                    }
                    .padding(.horizontal, 24)

                    // Facility Addresses
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Facility Addresses"))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)
                            .padding(.horizontal, 24)

                        VStack(spacing: 12) {
                            BuildingAddressRow(
                                building: "West Building",
                                address: "9800 International Drive, Orlando, FL"
                            )
                            BuildingAddressRow(
                                building: "North Concourse",
                                address: "9400 Universal Boulevard, Orlando, FL"
                            )
                            BuildingAddressRow(
                                building: "South Concourse",
                                address: "9899 International Drive, Orlando, FL"
                            )
                        }
                        .padding(.horizontal, 24)
                    }

                    // Social Media Grid
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Follow the OCCC"))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)
                            .padding(.horizontal, 24)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            SocialMediaButton(icon: "f.circle.fill", name: "Facebook", color: Color(red: 0.23, green: 0.35, blue: 0.60), url: "https://facebook.com/ocloridaconventioncenter")
                            SocialMediaButton(icon: "camera.circle.fill", name: "Instagram", color: Color(red: 0.83, green: 0.18, blue: 0.42), url: "https://instagram.com/ocloridaconventioncenter")
                            SocialMediaButton(icon: "xmark.circle.fill", name: "X (Twitter)", color: .black, url: "https://twitter.com/ABORLANDO")
                            SocialMediaButton(icon: "link.circle.fill", name: "LinkedIn", color: Color(red: 0.0, green: 0.47, blue: 0.71), url: "https://linkedin.com/company/orange-county-convention-center")
                        }
                        .padding(.horizontal, 24)
                    }

                    Color.clear.frame(height: 100)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translationManager.t("Contact Us"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}

struct ContactButton: View {
    let icon: String
    let title: String
    let value: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.occcCoral)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(value)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .glassButton(cornerRadius: 12)
        }
        .buttonStyle(.plain)
    }
}

struct BuildingAddressRow: View {
    let building: String
    let address: String

    var body: some View {
        Button {
            let query = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            if let url = URL(string: "maps://?address=\(query)") {
                UIApplication.shared.open(url)
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(building)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    Text(address)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "map.fill")
                    .foregroundColor(.occcNavy)
            }
            .padding()
            .background(Color.occcLightGray)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct DepartmentContactRow: View {
    let department: String
    let email: String?
    let phone: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(department)
                .font(.subheadline)
                .fontWeight(.semibold)

            HStack(spacing: 16) {
                if let email = email {
                    Button {
                        if let url = URL(string: "mailto:\(email)") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label(email, systemImage: "envelope")
                            .font(.caption)
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    let phoneNumber = phone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
                    if let url = URL(string: "tel:\(phoneNumber)") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label(phone, systemImage: "phone")
                        .font(.caption)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.occcLightGray)
        .cornerRadius(8)
    }
}

struct SocialMediaButton: View {
    let icon: String
    let name: String
    let color: Color
    let url: String

    var body: some View {
        Button {
            if let url = URL(string: url) {
                UIApplication.shared.open(url)
            }
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                Text(name)
                    .font(.caption)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .glassButton(cornerRadius: 12)
        }
        .buttonStyle(.plain)
    }
}

struct AppAccessibilitySettingsView: View {
    @State private var highContrast = false
    @State private var reduceMotion = false
    @State private var voiceGuidance = true
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        List {
            Section(translationManager.t("Visual")) {
                Toggle(translationManager.t("High Contrast Mode"), isOn: $highContrast)
                Toggle(translationManager.t("Reduce Motion"), isOn: $reduceMotion)
            }

            Section(translationManager.t("Navigation")) {
                Toggle(translationManager.t("Voice Guidance"), isOn: $voiceGuidance)
            }
        }
        .navigationTitle(translationManager.t("Accessibility"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#if DEBUG
struct DemoSettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        List {
            Section {
                Toggle(isOn: Binding(
                    get: { appState.isDemoMode },
                    set: { appState.setDemoMode($0) }
                )) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(translationManager.t("Demo Mode"))
                        Text(translationManager.t("Use sample data and placeholders for demos."))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section {
                Button(translationManager.t("Reset to Build Default")) {
                    appState.resetDemoModeToDefault()
                }
                .foregroundColor(.occcOrange)
            } footer: {
                Text(translationManager.t("Some screens may need to refresh after switching modes."))
                    .font(.caption)
            }
        }
        .navigationTitle(translationManager.t("Demo Mode"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
#endif

struct OfflineMapsView: View {
    @State private var campusDownloaded = true
    @State private var northDownloaded = false
    @State private var southDownloaded = false
    @State private var westDownloaded = false

    var body: some View {
        List {
            Section {
                Text("Download maps for offline use when you don't have internet.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("Download All") {
                Button {
                    // Download all
                } label: {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("All Campus Maps")
                            Text("45 MB")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Text("Download All")
                            .foregroundColor(.occcCoral)
                    }
                }
            }

            Section("Individual Maps") {
                OfflineMapRow(
                    name: "Campus Overview",
                    size: "5 MB",
                    isDownloaded: campusDownloaded
                )

                OfflineMapRow(
                    name: "North Concourse",
                    size: "12 MB",
                    isDownloaded: northDownloaded
                )

                OfflineMapRow(
                    name: "South Concourse",
                    size: "8 MB",
                    isDownloaded: southDownloaded
                )

                OfflineMapRow(
                    name: "West Building",
                    size: "20 MB",
                    isDownloaded: westDownloaded
                )
            }
        }
        .navigationTitle("Offline Maps")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct OfflineMapRow: View {
    let name: String
    let size: String
    let isDownloaded: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(name)
                Text(size)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isDownloaded {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            } else {
                Button {
                    // Download
                } label: {
                    Image(systemName: "arrow.down.circle")
                        .foregroundColor(.occcCoral)
                }
            }
        }
    }
}

// MARK: - FAQ View
struct FAQView: View {
    @State private var expandedQuestion: String?
    @EnvironmentObject var translationManager: TranslationManager

    let faqItems: [(category: String, questions: [(question: String, answer: String)])] = [
        ("Parking & Transportation", [
            ("How much does parking cost?",
             "Standard vehicle parking is $20.00 plus tax ($21.30). Oversized vehicles are $40.00 plus tax ($42.60). The facility is cashless - we accept credit cards and mobile payments."),
            ("Is there EV charging available?",
             "Yes! We have 12 EV charging stations throughout the campus at no charge (parking fees still apply). Electric vehicles are limited to 3 hours at metered charging locations."),
            ("Where is Rideshare pickup?",
             "Designated points: West Building (Door 20-30, Arrivals) and N/S Building (South B Concourse, Level 2). Look for banners directing you to meeting points."),
            ("Does public transit service OCCC?",
             "Yes, the I-RIDE Trolley and LYNX Bus routes stop directly in front of all major concourses on International Drive. I-RIDE passes are sold at Guest Services."),
            ("How far is the airport?",
             "Orlando International Airport (MCO) is approximately 12 miles from the OCCC. Rideshare, taxi, and shuttle services are available.")
        ]),
        ("Dining & Amenities", [
            ("What food options are available?",
             "Over 60 retail dining options including vegan, vegetarian, and gluten-free choices. Options range from classic American BBQ, deli sandwiches, burgers, and pizzas to international cuisines."),
            ("Is the facility cashless?",
             "Yes, the OCCC is a 100% cashless facility for all food, beverage, and parking payments. We accept Visa, Mastercard, American Express, Discover, Apple Pay, and Google Pay."),
            ("Where can I find ATMs?",
             "ATMs are located in the North, South, and West concourse lobbies for your convenience."),
            ("Is there Wi-Fi available?",
             "Yes, complimentary 'OCCC Free Wi-Fi' is available throughout all public concourses and meeting rooms.")
        ]),
        ("Safety & Support", [
            ("Where is First Aid?",
             "First Aid stations are located throughout both buildings. West Building: Med 1-4 (near W240, Hall WD2, Central Lobby, Level 1). North/South: Med 5-8 at various dock and concourse locations."),
            ("What if I lose something?",
             "Contact Show Management during events. After events, call OCCC Security: West Concourse (407) 685-1119 or North/South Concourse (407) 685-7119."),
            ("Is there medical care available?",
             "Yes! Orlando Health Virtual Care Center is located in the Central Lobby (Hall WC), offering virtual medical consultations during large conventions. Nearest hospital: Orlando Health Dr. P. Phillips Hospital, (407) 351-8500."),
            ("How do I contact Security?",
             "Non-emergency: Ext. 5-1119 (house phone) or (407) 685-1119 (external). Security Command Center is at Dock 7, West Building, staffed 24/7. For emergencies, dial 911.")
        ]),
        ("Accessibility", [
            ("Are scooters available for rent?",
             "Yes, wheelchairs and scooters are available via Scootaround at FedEx Office locations. Call 1-888-441-7575 for reservations."),
            ("Are there wellness rooms?",
             "Yes, nursing mothers' wellness rooms are available in West (W241/W312), North (N231), and South (S231) concourses for breastfeeding mothers.")
        ]),
        ("Facility Info", [
            ("How large is the OCCC?",
             "The OCCC is 7 million square feet with three buildings on International Drive and Universal Boulevard, hosting approximately 200 events yearly with $3 billion annual economic impact."),
            ("What are the building addresses?",
             "West Building: 9800 International Drive. North Concourse: 9400 Universal Blvd. South Concourse: 9899 International Drive, Orlando, FL.")
        ])
    ]

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(translationManager.t("Frequently Asked Questions"))
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)
                        Text(translationManager.t("Quick answers to the most common visitor questions."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)

                    // FAQ Categories
                    ForEach(faqItems, id: \.category) { category in
                        VStack(alignment: .leading, spacing: 16) {
                            Text(translationManager.t(category.category))
                                .font(.system(size: 14, weight: .black))
                                .textCase(.uppercase)
                                .foregroundColor(.occcOrange)
                                .padding(.horizontal, 24)

                            VStack(spacing: 12) {
                                ForEach(category.questions, id: \.question) { item in
                                    FAQItemView(
                                        question: translationManager.t(item.question),
                                        answer: translationManager.t(item.answer),
                                        isExpanded: expandedQuestion == item.question,
                                        onTap: {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                                expandedQuestion = (expandedQuestion == item.question) ? nil : item.question
                                            }
                                        }
                                    )
                                }
                            }
                        }
                    }

                    // Contact Banner
                    Button {
                        if let url = URL(string: "tel:4076859800") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        HStack {
                            Image(systemName: "questionmark.circle.fill")
                                .foregroundColor(.white)
                                .font(.title)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(translationManager.t("Still have questions?"))
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text(translationManager.t("Tap to call our guest services team."))
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            Spacer()

                            Image(systemName: "phone.fill")
                                .foregroundColor(.white)
                                .font(.title2)
                        }
                        .padding(20)
                        .background(Color.occcNavy)
                        .cornerRadius(24)
                        .padding(.horizontal, 24)
                    }
                    .buttonStyle(.plain)

                    Color.clear.frame(height: 100)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translationManager.t("FAQ"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FAQItemView: View {
    let question: String
    let answer: String
    let isExpanded: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onTap) {
                HStack {
                    Text(question)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
            }
            .buttonStyle(.plain)

            if isExpanded {
                Text(answer)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                    .padding(.bottom)
                    .background(Color.white)
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        .padding(.horizontal)
    }
}

// MARK: - My Favorites View
struct MyFavoritesView: View {
    @State private var favoritePOIs: [POI] = []
    @State private var isLoading = true
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if isLoading {
                VStack(spacing: 12) {
                    ForEach(0..<4, id: \.self) { index in
                        SkeletonListRow()
                            .shimmer(delay: Double(index) * 0.1)
                    }
                }
                .padding()
            } else if favoritePOIs.isEmpty {
                if appState.isDemoMode {
                    List {
                        Section {
                            DemoModeBanner()
                        }

                        Section(translationManager.t("My Favorites")) {
                            ForEach(DemoContent.favoritePOIs) { poi in
                                FavoritePOIRowView(poi: poi)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                } else {
                    VStack(spacing: 20) {
                        Spacer()

                        Image(systemName: "star.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.occcCoral.opacity(0.3))

                        Text(translationManager.t("No Favorites Yet"))
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text(translationManager.t("Save your favorite locations and points of interest for quick access."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)

                        VStack(alignment: .leading, spacing: 12) {
                            HStack(spacing: 12) {
                                Image(systemName: "map.fill")
                                    .foregroundColor(.occcNavy)
                                Text(translationManager.t("Open the Map to find locations"))
                                    .font(.caption)
                            }

                            HStack(spacing: 12) {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.occcNavy)
                                Text(translationManager.t("Tap the star icon to save favorites"))
                                    .font(.caption)
                            }

                            HStack(spacing: 12) {
                                Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                                    .foregroundColor(.occcNavy)
                                Text(translationManager.t("Get directions to saved places"))
                                    .font(.caption)
                            }
                        }
                        .padding()
                        .background(Color.occcLightGray)
                        .cornerRadius(12)

                        Button {
                            dismiss()
                            // Delay tab switch to allow sheet dismissal animation to complete.
                            // This prevents visual glitches when switching tabs while the sheet is animating.
                            // Using DispatchQueue is safe here as we're already on main thread.
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                appState.selectedTab = .map
                            }
                        } label: {
                            HStack {
                                Image(systemName: "map.fill")
                                Text(translationManager.t("Explore the Map"))
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.occcNavy)
                            .cornerRadius(12)
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }
                    .padding()
                }
            } else {
                List {
                    ForEach(favoritePOIs) { poi in
                        FavoritePOIRowView(poi: poi) {
                            // Remove from favorites
                            removeFavorite(poi)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            removeFavorite(favoritePOIs[index])
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle(translationManager.t("My Favorites"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadFavorites()
        }
    }

    private func loadFavorites() {
        isLoading = true
        // Load favorite IDs from UserDefaults
        let favoriteIDs = Set(UserDefaults.standard.array(forKey: "favorites") as? [String] ?? [])

        // Load POIs that match the favorite IDs
        // For now, we'll create placeholder POIs based on saved IDs
        // In a full implementation, this would query the POI repository
        favoritePOIs = favoriteIDs.map { id in
            POI(
                id: id,
                name: id.replacingOccurrences(of: "_", with: " ").capitalized,
                roomCode: nil,
                description: nil,
                type: .room,
                location: POILocation(building: .west, floor: .w1, coordinate: .zero),
                amenities: [],
                isAccessible: false
            )
        }
        isLoading = false
    }

    private func removeFavorite(_ poi: POI) {
        var favoriteIDs = Set(UserDefaults.standard.array(forKey: "favorites") as? [String] ?? [])
        favoriteIDs.remove(poi.id)
        UserDefaults.standard.set(Array(favoriteIDs), forKey: "favorites")

        withAnimation {
            favoritePOIs.removeAll { $0.id == poi.id }
        }
    }
}

struct FavoritePOIRowView: View {
    let poi: POI
    var onRemove: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 14) {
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
                    .fontWeight(.medium)
                Text(poi.type.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if let onRemove {
                Button {
                    onRemove()
                } label: {
                    Image(systemName: "star.fill")
                        .foregroundColor(.occcOrange)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - My Schedule View
struct MyScheduleView: View {
    @StateObject private var scheduleStore = ScheduleStore.shared
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if scheduleStore.items.isEmpty {
                if appState.isDemoMode {
                    List {
                        Section {
                            DemoModeBanner()
                        }

                        Section(translationManager.t("My Schedule")) {
                            ForEach(DemoContent.scheduledItems) { event in
                                ScheduledEventRowView(event: event)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                } else {
                    VStack(spacing: 20) {
                        Spacer()

                        Image(systemName: "calendar.badge.plus")
                            .font(.system(size: 60))
                            .foregroundColor(.occcCoral.opacity(0.3))

                        Text(translationManager.t("Your Schedule is Empty"))
                            .font(.title2)
                            .fontWeight(.semibold)

                        Text(translationManager.t("Add events and sessions to your personal schedule to keep track of your OCCC experience."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)

                        Button {
                            // Navigate to events tab
                            dismiss()
                            // Delay tab switch to allow sheet dismissal animation to complete.
                            // This prevents visual glitches when switching tabs while the sheet is animating.
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                appState.selectedTab = .events
                            }
                        } label: {
                            HStack {
                                Image(systemName: "calendar")
                                Text(translationManager.t("Browse Events"))
                            }
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.occcNavy)
                            .cornerRadius(12)
                        }
                        .buttonStyle(.plain)

                        Spacer()
                    }
                    .padding()
                }
            } else {
                List {
                    ForEach(scheduleStore.items) { event in
                        ScheduledEventRowView(event: event)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            scheduleStore.remove(id: scheduleStore.items[index].id)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .navigationTitle(translationManager.t("My Schedule"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ScheduledEventRowView: View {
    let event: ScheduledItem

    private var dateText: String {
        event.startDate.formatted(.dateTime.month().day().hour().minute())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(event.title)
                .font(.subheadline)
                .fontWeight(.medium)
            Text(dateText)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(event.location)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Recent Searches View
struct RecentSearchesView: View {
    @State private var recentSearches: [String] = []

    var body: some View {
        Group {
            if recentSearches.isEmpty {
                VStack(spacing: 20) {
                    Spacer()

                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 60))
                        .foregroundColor(.occcNavy.opacity(0.3))

                    Text("No Recent Searches")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Your recent location and exhibitor searches will appear here for quick access.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    Spacer()
                }
                .padding()
            } else {
                List {
                    ForEach(recentSearches, id: \.self) { search in
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.secondary)
                            Text(search)
                                .font(.subheadline)
                        }
                    }
                    .onDelete { indexSet in
                        recentSearches.remove(atOffsets: indexSet)
                    }

                    Section {
                        Button(role: .destructive) {
                            recentSearches.removeAll()
                        } label: {
                            HStack {
                                Spacer()
                                Text("Clear All Searches")
                                Spacer()
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Recent Searches")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Language Settings View
struct LanguageSettingsView: View {
    @EnvironmentObject var translationManager: TranslationManager
    @State private var languageStatuses: [String: String] = [:]

    var body: some View {
        List {
            Section {
                Text(translationManager.t("Select your preferred language for the app interface. Some event-specific content may only be available in English."))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // iOS 26 Live Translation Badge
            if #available(iOS 26.0, *), translationManager.isLiveTranslationAvailable {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "translate")
                            .font(.title2)
                            .foregroundColor(.green)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(translationManager.t("Live Translation Active"))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            Text(translationManager.t("Using on-device AI for real-time translation"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    }
                    .padding(.vertical, 4)
                }
            }

            Section(translationManager.t("Available Languages")) {
                ForEach(AppLanguage.availableLanguages) { language in
                    Button {
                        HapticManager.shared.buttonTap()
                        translationManager.currentLanguage = language
                    } label: {
                        HStack {
                            Text(language.flag)
                                .font(.title2)

                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(language.displayName)
                                        .foregroundColor(.primary)

                                    // Show "AI" badge for Live Translation languages
                                    if language.requiresLiveTranslation {
                                        Text("AI")
                                            .font(.caption2.weight(.bold))
                                            .foregroundColor(.blue)
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 1)
                                            .background(Color.blue.opacity(0.1))
                                            .cornerRadius(4)
                                    }
                                }

                                if language.displayName != language.englishName {
                                    Text(language.englishName)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                // Show download status for iOS 26+
                                if let status = languageStatuses[language.rawValue] {
                                    Text(status)
                                        .font(.caption2)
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
                    }
                }
            }

            Section {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(.blue)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(translationManager.t("Translation services are available at Guest Services for select events."))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if #available(iOS 26.0, *) {
                            Text(translationManager.t("Languages marked with 'AI' use on-device translation and may require download."))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(translationManager.t("Language"))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await checkLanguageStatuses()
        }
    }

    private func checkLanguageStatuses() async {
        guard #available(iOS 26.0, *) else { return }

        for language in AppLanguage.availableLanguages where language.requiresLiveTranslation {
            let status = await translationManager.checkLanguageAvailability(to: language.rawValue)
            await MainActor.run {
                switch status {
                case .installed:
                    languageStatuses[language.rawValue] = translationManager.t("Downloaded")
                case .supported:
                    languageStatuses[language.rawValue] = translationManager.t("Available for download")
                case .unsupported:
                    languageStatuses[language.rawValue] = translationManager.t("Not available")
                @unknown default:
                    break
                }
            }
        }
    }
}

// MARK: - Feedback View
struct FeedbackView: View {
    @State private var feedbackType = "General"
    @State private var feedbackText = ""
    @State private var includeDeviceInfo = true
    @State private var showingSubmitAlert = false

    let feedbackTypes = ["General", "Bug Report", "Feature Request", "App Experience", "Facility Feedback"]

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("We'd love to hear from you!")
                        .font(.headline)
                    Text("Your feedback helps us improve the OCCC app and visitor experience.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Section("Feedback Type") {
                Picker("Type", selection: $feedbackType) {
                    ForEach(feedbackTypes, id: \.self) { type in
                        Text(type).tag(type)
                    }
                }
                .pickerStyle(.menu)
            }

            Section("Your Feedback") {
                TextEditor(text: $feedbackText)
                    .frame(minHeight: 150)
            }

            Section {
                Toggle(isOn: $includeDeviceInfo) {
                    VStack(alignment: .leading) {
                        Text("Include Device Info")
                        Text("Helps us troubleshoot issues")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section {
                Button {
                    showingSubmitAlert = true
                } label: {
                    HStack {
                        Spacer()
                        Text("Submit Feedback")
                            .fontWeight(.semibold)
                        Spacer()
                    }
                }
                .disabled(feedbackText.isEmpty)
            }

            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Other Ways to Reach Us")
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    Label("Email info@occc.net", systemImage: "envelope")
                        .font(.caption)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if let url = URL(string: "mailto:info@occc.net?subject=App%20Feedback") {
                                UIApplication.shared.open(url)
                            }
                        }

                    Label("Call (407) 685-9800", systemImage: "phone")
                        .font(.caption)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if let url = URL(string: "tel:4076859800") {
                                UIApplication.shared.open(url)
                            }
                        }
                }
            }
        }
        .navigationTitle("Send Feedback")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Thank You!", isPresented: $showingSubmitAlert) {
            Button("OK") {
                feedbackText = ""
            }
        } message: {
            Text("Your feedback has been submitted. We appreciate you taking the time to help us improve!")
        }
    }
}

// MARK: - Map Settings View
struct MapSettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(translationManager.t("Map Display"))
                        .font(.headline)
                    Text(translationManager.t("Choose how you want to view the OCCC campus map."))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Section(translationManager.t("Map Source")) {
                Button {
                    withAnimation {
                        appState.useInteractiveMap = true
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Image(systemName: "globe")
                                    .foregroundColor(.occcOrange)
                                Text(translationManager.t("Interactive Map"))
                                    .foregroundColor(.primary)
                            }
                            Text(translationManager.t("Powered by Concept3D with search, directions, and live data"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        if appState.useInteractiveMap {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.occcOrange)
                        }
                    }
                }

                Button {
                    withAnimation {
                        appState.useInteractiveMap = false
                    }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                Image(systemName: "map")
                                    .foregroundColor(.occcOrange)
                                Text(translationManager.t("Floor Plans"))
                                    .foregroundColor(.primary)
                            }
                            Text(translationManager.t("Native floor plan view with offline support"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        if !appState.useInteractiveMap {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.occcOrange)
                        }
                    }
                }
            }

            Section {
                HStack(spacing: 12) {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.blue)

                    Text(translationManager.t("The Interactive Map requires an internet connection. Floor Plans work offline once downloaded."))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            if !appState.useInteractiveMap {
                Section(translationManager.t("Offline Maps")) {
                    NavigationLink(destination: OfflineMapsView()) {
                        HStack {
                            Image(systemName: "arrow.down.circle")
                                .foregroundColor(.occcOrange)
                            Text(translationManager.t("Download Maps"))
                        }
                    }
                }
            }
        }
        .navigationTitle(translationManager.t("Map Settings"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Sustainability View
struct SustainabilityView: View {
    @EnvironmentObject var translationManager: TranslationManager

    private func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "leaf.fill")
                                .font(.title)
                                .foregroundColor(.green)
                            Text(translationManager.t("Sustainability"))
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(.occcGray)
                        }
                        Text(translationManager.t("The OCCC is committed to environmental stewardship and sustainable operations."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)

                    // Certifications
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Certifications"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.green)
                            .padding(.horizontal, 24)

                        VStack(spacing: 12) {
                            SustainabilityBadge(icon: "checkmark.seal.fill", title: "LEED Gold Certified", subtitle: "LEED O+M: Existing Buildings certification")
                            SustainabilityBadge(icon: "globe.americas.fill", title: "ISO 14001:2015", subtitle: "Environmental management standard")
                        }
                        .padding(.horizontal, 24)
                    }

                    // Initiatives
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Green Initiatives"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.green)
                            .padding(.horizontal, 24)

                        VStack(spacing: 12) {
                            SustainabilityRow(icon: "sun.max.fill", title: "Solar Power", description: "2 MW rooftop solar farm plus ground-level solar arrays", color: .yellow)
                            SustainabilityRow(icon: "bolt.car.fill", title: "Electric Fleet", description: "89% of the OCCC's fleet is electric or hybrid", color: .blue)
                            SustainabilityRow(icon: "drop.fill", title: "Water Conservation", description: "100% reclaimed water irrigates the 400-acre campus", color: .cyan)
                            SustainabilityRow(icon: "leaf.arrow.triangle.circlepath", title: "Aeroponic Gardens", description: "81 indoor grow towers producing 50,000+ lettuces and herbs annually", color: .green)
                            SustainabilityRow(icon: "arrow.3.trianglepath", title: "Recycling Program", description: "575+ recycling stations with 20-25% annual waste reduction target", color: .orange)
                            SustainabilityRow(icon: "figure.walk", title: "Walkability", description: "5 pedestrian bridges connect to surrounding hotels", color: .purple)
                        }
                        .padding(.horizontal, 24)
                    }

                    // Learn More Button
                    Button {
                        openURL("https://www.occc.net/About-Us/Sustainability")
                    } label: {
                        HStack {
                            Image(systemName: "arrow.up.right.square")
                            Text(translationManager.t("Learn More on OCCC.net"))
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)

                    // Contact
                    VStack(alignment: .leading, spacing: 8) {
                        Text(translationManager.t("Sustainability Team"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("occc-sustainability@ocfl.net")
                            .font(.subheadline)
                            .foregroundColor(.green)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                openURL("mailto:occc-sustainability@ocfl.net")
                            }
                    }
                    .padding(.horizontal, 24)

                    Color.clear.frame(height: 100)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translationManager.t("Sustainability"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct SustainabilityBadge: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.green)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct SustainabilityRow: View {
    let icon: String
    let title: String
    let description: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}
