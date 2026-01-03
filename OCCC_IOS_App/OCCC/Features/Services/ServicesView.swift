import SwiftUI

struct ServicesView: View {
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState
    @State private var navigationPath = NavigationPath()
    @StateObject private var emergencyResourcesViewModel = EmergencyResourcesViewModel()

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                // Background
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()
                
                // Ambient orbs
                GeometryReader { geo in
                    Circle()
                        .fill(Color.occcOrange.opacity(0.04))
                        .blur(radius: 60)
                        .frame(width: geo.size.width * 0.8)
                        .offset(x: geo.size.width * 0.5, y: -50)
                }
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        if appState.isDemoMode {
                            DemoModeBanner()
                                .padding(.horizontal)
                        }

                        // Main Feature Card
                        ParkingHeroCard()
                            .padding(.horizontal)

                        // Grid of Services
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                            ServiceFeatureCard(
                                title: translationManager.t("Food & Dining"),
                                icon: "fork.knife",
                                color: .occcOrange,
                                subtitle: translationManager.t("60+ Options"),
                                destination: DiningView()
                            )

                            ServiceFeatureCard(
                                title: translationManager.t("Transportation"),
                                icon: "bus.fill",
                                color: .occcGold,
                                subtitle: translationManager.t("Rideshare & More"),
                                destination: TransportationView()
                            )

                            ServiceFeatureCard(
                                title: translationManager.t("Business Services"),
                                icon: "briefcase.fill",
                                color: .occcGray,
                                subtitle: translationManager.t("FedEx & Printing"),
                                destination: BusinessServicesView()
                            )

                            ServiceFeatureCard(
                                title: translationManager.t("Accessibility"),
                                icon: "figure.roll",
                                color: .blue,
                                subtitle: translationManager.t("Rentals & Rooms"),
                                destination: AccessibilityServicesView()
                            )

                            ServiceFeatureCard(
                                title: translationManager.t("Safety"),
                                icon: "cross.case.fill",
                                color: .occcRedOrange,
                                subtitle: translationManager.t("First Aid & 24/7"),
                                destination: SafetyView()
                            )
                        }
                        .padding(.horizontal)
                        
                        // Bottom Spacer
                        Color.clear.frame(height: 100)
                    }
                    .padding(.top)
                }
            }
            .navigationTitle(translationManager.t("Services"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
            .navigationBarHidden(false)
            .task {
                await emergencyResourcesViewModel.loadResourcesIfNeeded()
            }
            .navigationDestination(for: AppState.ServicesDestination.self) { destination in
                switch destination {
                case .parking:
                    ParkingDetailView()
                case .dining:
                    DiningView()
                case .transportation:
                    TransportationView()
                case .accessibility:
                    AccessibilityServicesView()
                case .businessServices:
                    BusinessServicesView()
                case .safety:
                    SafetyView()
                case .wifi:
                    WifiDetailView()
                }
            }
            .onAppear {
                handleNavigation()
            }
            .onChange(of: appState.servicesDestination) { _ in
                handleNavigation()
            }
        }
    }

    private func handleNavigation() {
        if let destination = appState.servicesDestination {
            navigationPath.append(destination)
            appState.servicesDestination = nil
        }
    }
}

struct ParkingHeroCard: View {
    @EnvironmentObject var translationManager: TranslationManager
    
    var body: some View {
        NavigationLink {
            ParkingDetailView()
        } label: {
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(translationManager.t("Parking"))
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text(translationManager.t("$21.30 standard rate"))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                    
                    HStack {
                        Image(systemName: "bolt.car.fill")
                        Text(translationManager.t("EV Charging Available"))
                    }
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(10)
                    .foregroundColor(.white)
                }
                
                Spacer()
                
                Image(systemName: "car.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white.opacity(0.2))
                    .rotationEffect(.degrees(-5))
                    .offset(x: 20, y: 10)
            }
            .padding(28)
            .background(
                ZStack {
                    LinearGradient(colors: [Color.occcOrange, Color.occcDarkOrange], startPoint: .topLeading, endPoint: .bottomTrailing)
                    
                    // Glassy overlays for depth
                    GeometryReader { geo in
                        Circle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 150, height: 150)
                            .blur(radius: 20)
                            .offset(x: geo.size.width - 60, y: -40)
                        
                        Circle()
                            .fill(Color.black.opacity(0.1))
                            .frame(width: 120, height: 120)
                            .blur(radius: 25)
                            .offset(x: -30, y: geo.size.height - 40)
                    }
                }
            )
            .cornerRadius(32)
            .shadow(color: Color.occcOrange.opacity(0.4), radius: 20, y: 12)
            .overlay(
                RoundedRectangle(cornerRadius: 32)
                    .stroke(Color.white.opacity(0.35), lineWidth: 1.5)
            )
            .clipped()
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded { _ in
            HapticManager.shared.cardTap()
        })
        .accessibilityLabel("Parking, $21.30 standard rate, EV charging available")
        .accessibilityHint("Double tap for parking details and locations")
    }
}

struct ServiceFeatureCard<Content: View>: View {
    let title: String
    let icon: String
    let color: Color
    let subtitle: String
    let destination: Content
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        NavigationLink {
            destination
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 48, height: 48)
                        .shadow(color: color.opacity(0.2), radius: 5, y: 2)

                    Image(systemName: icon)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(translationManager.t(title))
                        .font(.headline)
                        .foregroundColor(.occcGray)
                    
                    Text(translationManager.t(subtitle))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .liquidGlassCard(cornerRadius: 28, tintColor: color)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(TapGesture().onEnded { _ in
            HapticManager.shared.cardTap()
        })
        .accessibilityLabel("\(title), \(subtitle)")
        .accessibilityHint("Double tap to open \(title)")
    }
}

// MARK: - Parking Detail View
struct ParkingDetailView: View {
    @EnvironmentObject var translationManager: TranslationManager
    
    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Important Notice (Premium)
                    HStack(spacing: 16) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(.blue)
                            .font(.title2)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(translationManager.t("First-Come, First-Served"))
                                .font(.headline)
                                .foregroundColor(.occcGray)
                            Text(translationManager.t("Parking is available on a first-come basis. LED message signs will guide you to the closest available event parking. No overnight parking permitted."))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .padding(.horizontal)

                    // Payment Info Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            ZStack {
                                Circle()
                                    .fill(Color.occcOrange.opacity(0.1))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "creditcard.fill")
                                    .foregroundColor(.occcOrange)
                            }
                            
                            Text(translationManager.t("Cashless Facility"))
                                .font(.headline)
                                .foregroundColor(.occcGray)
                        }

                        Text(translationManager.t("The OCCC is a cashless facility. We accept: Visa, Mastercard, AMEX, Discover, Apple Pay, and Google Pay."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        HStack {
                            Image(systemName: "arrow.down.doc.fill")
                            Text(translationManager.t("Download Receipt"))
                        }
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.occcOrange)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.occcOrange.opacity(0.1))
                        .cornerRadius(12)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if let url = URL(string: "https://www.occc.net/parking") {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .padding(.horizontal)

                    // Parking Locations Header
                    Text(translationManager.t("Parking Locations"))
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.occcGray)
                        .padding(.horizontal, 24)
                        .padding(.top, 8)

                    // Parking Lots Scrollable/List
                    VStack(spacing: 16) {
                        ParkingLotCard(
                            name: "West Building",
                            address: "9800 International Drive",
                            access: "Via Exhibit Drive, Convention Way, or West Entrance Drive",
                            standardPrice: "$20.00*",
                            oversizedPrice: "$40.00*"
                        )

                        ParkingLotCard(
                            name: "North-South Building",
                            address: "9400 Universal Blvd",
                            access: "Universal Boulevard (recommended) or International Drive",
                            standardPrice: "$20.00*",
                            oversizedPrice: "$40.00*"
                        )

                        ParkingLotCard(
                            name: "Destination Parkway Garage",
                            address: "Destination Parkway",
                            access: "Located near the North-South Building",
                            standardPrice: "$20.00*",
                            oversizedPrice: "$"
                        )
                        
                        Text(translationManager.t("*Prices are plus tax and may vary by event."))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }

                    // EV Charging Feature Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            ZStack {
                                Circle()
                                    .fill(Color.green.opacity(0.1))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "bolt.car.fill")
                                    .foregroundColor(.green)
                            }
                            VStack(alignment: .leading) {
                                Text(translationManager.t("EV Charging Stations"))
                                    .font(.headline)
                                Text(translationManager.t("11 stations throughout campus"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }

                        VStack(spacing: 10) {
                            EVChargingLocationRow(location: "West Hall D exterior", count: 4)
                            EVChargingLocationRow(location: "North-South Parking Lot", count: 3)
                            EVChargingLocationRow(location: "South Hall A exterior", count: 2)
                        }
                        .padding(12)
                        .background(Color.green.opacity(0.05))
                        .cornerRadius(16)

                        Text(translationManager.t("Free charging • Parking rates apply"))
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .padding(.horizontal)
                    
                    // Contact Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Parking Questions?"))
                            .font(.headline)
                            .foregroundColor(.occcGray)

                        HStack(spacing: 12) {
                            Button {
                                if let url = URL(string: "tel:4076855825") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "phone.fill")
                                    Text(translationManager.t("Call"))
                                }
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.occcOrange)
                                .cornerRadius(12)
                            }
                            .buttonStyle(.plain)

                            Button {
                                if let url = URL(string: "mailto:Parking@occc.net") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "envelope.fill")
                                    Text(translationManager.t("Email"))
                                }
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.occcOrange)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.occcOrange.opacity(0.1))
                                .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                        }

                        Text("Parking@occc.net • (407) 685-5825")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .padding(.horizontal)
                    
                    Color.clear.frame(height: 100)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translationManager.t("Parking"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EVChargingLocationRow: View {
    let location: String
    let count: Int
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Image(systemName: "ev.plug.dc.ccs1")
                .foregroundColor(.green)
                .font(.caption2)
            Text(translationManager.t(location))
                .font(.caption)
                .foregroundColor(.occcGray)
            Spacer()
            Text("\(count)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.green)
        }
    }
}
struct ParkingLotCard: View {
    let name: String
    let address: String
    let access: String
    let standardPrice: String
    let oversizedPrice: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ZStack {
                    Circle()
                        .fill(Color.occcOrange.opacity(0.1))
                        .frame(width: 38, height: 38)
                    Image(systemName: "car.fill")
                        .font(.subheadline)
                        .foregroundColor(.occcOrange)
                }
                
                Text(translationManager.t(name))
                    .font(.headline)
                    .foregroundColor(.occcGray)
                
                Spacer()
                
                Text(standardPrice)
                    .font(.headline)
                    .foregroundColor(.occcOrange)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(translationManager.t(address))
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.occcGray.opacity(0.8))

                Text(translationManager.t(access))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            HStack {
                HStack(spacing: 4) {
                    Text(translationManager.t("Oversized:"))
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(oversizedPrice)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(.occcGray)
                }
                
                Spacer()
                
                Button {
                    let addressForMaps = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                    if let url = URL(string: "maps://?address=\(addressForMaps),Orlando,FL") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "safari.fill")
                        Text(translationManager.t("Directions"))
                    }
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.occcGray)
                    .cornerRadius(12)
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.04), radius: 8, y: 4)
        .padding(.horizontal)
    }
}

// MARK: - Dining View
struct DiningView: View {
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

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Premium Partner Header with Action
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.occcOrange.opacity(0.1))
                                    .frame(width: 54, height: 54)
                                Image(systemName: "fork.knife.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.occcOrange)
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Sodexo Live!")
                                    .font(.headline)
                                    .foregroundColor(.occcGray)
                                Text(translationManager.t("Official Food & Beverage Partner"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            Image(systemName: "arrow.up.right.square")
                                .foregroundColor(.occcOrange)
                        }

                        Text(translationManager.t("The OCCC features 60+ distinct retail dining options with vegan, vegetarian, and gluten-free choices. From classic American BBQ to international cuisines."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineSpacing(4)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(24)
                    .background(Color.white)
                    .cornerRadius(28)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 5)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        openURL("https://www.occc.net/Attendee/Amenities")
                    }
                    .padding(.horizontal)

                    // Cashless Notice
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(Color.blue.opacity(0.1))
                                .frame(width: 44, height: 44)
                            Image(systemName: "creditcard.fill")
                                .foregroundColor(.blue)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(translationManager.t("Cashless Facility"))
                                .font(.subheadline)
                                .fontWeight(.bold)
                                .foregroundColor(.occcGray)
                            Text(translationManager.t("Visa, Mastercard, AMEX, Discover, Apple Pay, Google Pay"))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(18)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color.black.opacity(0.03), radius: 8, y: 4)
                    .padding(.horizontal)

                    // Dietary Options
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Dietary Options"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                DietaryChip(icon: "leaf.fill", label: "Vegan", color: .green)
                                DietaryChip(icon: "carrot.fill", label: "Vegetarian", color: .orange)
                                DietaryChip(icon: "wheat.bundle.slash.fill", label: "Gluten-Free", color: .purple)
                                DietaryChip(icon: "heart.fill", label: "Healthy", color: .pink)
                                DietaryChip(icon: "allergens", label: "Allergy-Friendly", color: .blue)
                            }
                            .padding(.horizontal, 24)
                        }
                    }

                    // Full-Service Dining
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Full-Service Dining"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        VStack(spacing: 12) {
                            DiningInfoCard(
                                icon: "cup.and.saucer.fill",
                                title: "Gary Sain Café",
                                location: "West Building, Level 2",
                                description: "Full-service restaurant with table seating, diverse menu options",
                                color: .brown
                            )

                            DiningInfoCard(
                                icon: "fork.knife",
                                title: "Northside Restaurant",
                                location: "North Concourse",
                                description: "Full-service dining, bar, and grab-and-go options",
                                color: .occcOrange
                            )

                            DiningInfoCard(
                                icon: "fork.knife",
                                title: "Southside Restaurant",
                                location: "South Concourse",
                                description: "Full-service dining with diverse menu selections",
                                color: .occcDarkOrange
                            )
                        }
                        .padding(.horizontal)

                        // View Menu Button
                        HStack {
                            Image(systemName: "menucard.fill")
                            Text(translationManager.t("View Full Menus & Hours"))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.brown)
                        .padding(16)
                        .background(Color.brown.opacity(0.1))
                        .cornerRadius(12)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            openURL("https://view.publitas.com/orange-county-convention-center/centerplate-retail-concepts/")
                        }
                        .padding(.horizontal)
                    }

                    // Quick Service Options
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Available Cuisines"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        // Cuisine types as info chips (visual indicators)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                CuisineInfoChip(icon: "flame.fill", label: "BBQ", color: .red)
                                CuisineInfoChip(icon: "birthday.cake.fill", label: "Deli", color: .yellow)
                                CuisineInfoChip(icon: "circle.grid.3x3.fill", label: "Pizza", color: .green)
                                CuisineInfoChip(icon: "wok.fill", label: "Asian", color: .orange)
                                CuisineInfoChip(icon: "leaf.fill", label: "Greek", color: .cyan)
                                CuisineInfoChip(icon: "cup.and.saucer.fill", label: "Coffee", color: .brown)
                                CuisineInfoChip(icon: "takeoutbag.and.cup.and.straw.fill", label: "Burgers", color: .red)
                            }
                            .padding(.horizontal, 24)
                        }

                        // View Full Menu Button
                        HStack {
                            Image(systemName: "menucard.fill")
                            VStack(alignment: .leading, spacing: 2) {
                                Text(translationManager.t("View Dining Portfolio"))
                                    .fontWeight(.semibold)
                                Text(translationManager.t("62 concepts with locations & menus"))
                                    .font(.caption)
                                    .opacity(0.9)
                            }
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                        }
                        .font(.system(size: 14))
                        .foregroundColor(.white)
                        .padding(16)
                        .background(
                            LinearGradient(colors: [.occcOrange, .occcDarkOrange], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(16)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            openURL("https://view.publitas.com/orange-county-convention-center/centerplate-retail-concepts/")
                        }
                        .padding(.horizontal)
                    }

                    // Catering Services
                    VStack(alignment: .leading, spacing: 16) {
                        Text(translationManager.t("Catering & Group Orders"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.purple.opacity(0.1))
                                    .frame(width: 50, height: 50)
                                Image(systemName: "person.3.fill")
                                    .foregroundColor(.purple)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(translationManager.t("Event Catering"))
                                    .font(.headline)
                                    .foregroundColor(.occcGray)
                                Text(translationManager.t("Sodexo Live provides catering for meetings, events, and large groups"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.leading)
                            }

                            Spacer()

                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title2)
                                .foregroundColor(.purple)
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.04), radius: 8, y: 4)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            openURL("https://www.occc.net/Planner/Service-Partners/Food-Beverage")
                        }
                        .padding(.horizontal)
                    }

                    // Contact
                    VStack(alignment: .leading, spacing: 12) {
                        Text(translationManager.t("Questions?"))
                            .font(.system(size: 14, weight: .black))
                            .textCase(.uppercase)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 24)

                        HStack(spacing: 12) {
                            HStack {
                                Image(systemName: "phone.fill")
                                Text(translationManager.t("Call OCCC"))
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.occcOrange)
                            .cornerRadius(12)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if let url = URL(string: "tel:4076859800") {
                                    UIApplication.shared.open(url)
                                }
                            }

                            HStack {
                                Image(systemName: "globe")
                                Text(translationManager.t("View Online"))
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.occcOrange)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.occcOrange.opacity(0.1))
                            .cornerRadius(12)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if let url = URL(string: "https://www.occc.net/Attendee/Amenities") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    Color.clear.frame(height: 100)
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translationManager.t("Food & Dining"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DietaryChip: View {
    let icon: String
    let label: String
    let color: Color
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            Text(translationManager.t(label))
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .cornerRadius(20)
    }
}

struct DiningInfoCard: View {
    let icon: String
    let title: String
    let location: String
    let description: String
    let color: Color
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 48, height: 48)
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(translationManager.t(title))
                    .font(.headline)
                    .foregroundColor(.occcGray)
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.caption2)
                    Text(translationManager.t(location))
                }
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(color)
                Text(translationManager.t(description))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 6, y: 3)
    }
}

struct CuisineInfoChip: View {
    let icon: String
    let label: String
    let color: Color
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            Text(translationManager.t(label))
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .cornerRadius(20)
    }
}

// MARK: - Transportation View
struct TransportationView: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Building Addresses
                VStack(alignment: .leading, spacing: 12) {
                    Text(translationManager.t("OCCC Addresses"))
                        .font(.headline)
                        .padding(.horizontal)

                    AddressCard(building: "West Building", address: "9800 International Drive", recommended: false)
                    AddressCard(building: "North Building", address: "9400 Universal Boulevard", recommended: true)
                    AddressCard(building: "South Building", address: "9899 International Drive", recommended: false)
                }

                Divider()
                    .padding(.horizontal)

                // Rideshare Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "car.fill")
                                .foregroundColor(.occcCoral)
                            Text(translationManager.t("Rideshare & Taxis"))
                                .font(.headline)
                        }
                        .padding(.horizontal)

                        Text(translationManager.t("Uber, Lyft, and Taxis operate at designated pickup points. Follow in-app directions for the most accurate pickup location."))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 10) {
                            RidesharePickupRow(building: "West Building", location: "Door 20-30 (Arrivals/Level 1)")
                            RidesharePickupRow(building: "North/South Building", location: "South B Concourse (arrivals/Level 2)")
                        }
                        .padding(.horizontal)

                        HStack(spacing: 12) {
                            RideshareButton(name: "Uber", color: .black)
                            RideshareButton(name: "Lyft", color: .pink)
                        }
                        .padding(.horizontal)
                    }

                Divider()
                    .padding(.horizontal)

                // Taxi Services
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "car.side.fill")
                            .foregroundColor(.occcCoral)
                        Text(translationManager.t("Taxi Services"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    TaxiServiceRow(name: "Mears Transportation", phone: "(407) 422-2222")
                    TaxiServiceRow(name: "Diamond Cab Company", phone: "(407) 523-3333")
                    TaxiServiceRow(name: "Quick Cab", phone: "(407) 447-1444")

                    Text(translationManager.t("Plus a network of 30+ independently owned taxi companies"))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                }

                // Sample Fares
                VStack(alignment: .leading, spacing: 8) {
                    Text(translationManager.t("Sample Taxi Fares"))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .padding(.horizontal)

                    VStack(spacing: 4) {
                        FareRow(destination: "SeaWorld Orlando", fare: "$7-10")
                        FareRow(destination: "Magic Kingdom", fare: "$47-50")
                        FareRow(destination: "Orlando International Airport", fare: "$45-50")
                        FareRow(destination: "Port Canaveral", fare: "$175")
                    }
                    .padding(.horizontal)
                }
                .padding()
                .background(Color.occcLightGray)
                .cornerRadius(12)
                .padding(.horizontal)

                Divider()
                    .padding(.horizontal)

                // Public Transit
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "bus.fill")
                            .foregroundColor(.occcCoral)
                        Text(translationManager.t("Public Transportation"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    TransitCard(
                        icon: "tram.fill",
                        name: "I-RIDE Trolley",
                        description: "Trolley stops located in front of West and North/South buildings on International Drive",
                        note: "Passes available at Guest Services"
                    )

                    TransitCard(
                        icon: "bus.doubledecker.fill",
                        name: "LYNX Bus",
                        description: "Public transit routes connecting to Orlando International Airport and Downtown Orlando",
                        note: nil
                    )
                }

                Divider()
                    .padding(.horizontal)

                // Alternative Transportation
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "figure.walk")
                            .foregroundColor(.occcCoral)
                        Text(translationManager.t("Walking & Pedicabs"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(translationManager.t("Pedestrian Bridges"))
                            .font(.subheadline)
                            .fontWeight(.medium)

                        Text(translationManager.t("Five skywalks connect to nearby hotels:"))
                            .font(.caption)
                            .foregroundColor(.secondary)

                        VStack(alignment: .leading, spacing: 4) {
                            BridgeRow(name: "Oversight Bridge")
                            BridgeRow(name: "Rosen Plaza Skywalk")
                            BridgeRow(name: "Rosen Centre Skywalk")
                            BridgeRow(name: "Hilton Bridge")
                            BridgeRow(name: "International Drive Bridge")
                        }
                    }
                    .padding()
                    .background(Color.occcLightGray)
                    .cornerRadius(12)
                    .padding(.horizontal)

                    HStack(spacing: 12) {
                        Image(systemName: "bicycle")
                            .foregroundColor(.green)
                            .frame(width: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(translationManager.t("Pedicabs"))
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text(translationManager.t("Located outside buildings. Complimentary rides with customary tipping."))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal)
                }

                Color.clear.frame(height: 100)
            }
            .padding(.vertical)
        }
        .navigationTitle(translationManager.t("Transportation"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AddressCard: View {
    let building: String
    let address: String
    let recommended: Bool
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(translationManager.t(building))
                        .font(.subheadline)
                        .fontWeight(.medium)
                    if recommended {
                        Text(translationManager.t("Recommended"))
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green)
                            .cornerRadius(4)
                    }
                }
                Text(address)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Button {
                let query = address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                if let url = URL(string: "maps://?address=\(query),Orlando,FL") {
                    UIApplication.shared.open(url)
                }
            } label: {
                Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(.occcCoral)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        .padding(.horizontal)
    }
}

struct RideshareButton: View {
    let name: String
    let color: Color

    var body: some View {
        Text(name)
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .glassButton(cornerRadius: 10, tint: color)
            .contentShape(Rectangle())
            .onTapGesture {
                // Open rideshare app
                switch name {
                case "Uber":
                    if let url = URL(string: "uber://") {
                        if UIApplication.shared.canOpenURL(url) {
                            UIApplication.shared.open(url)
                        } else if let appStoreURL = URL(string: "https://apps.apple.com/app/uber/id368677368") {
                            UIApplication.shared.open(appStoreURL)
                        }
                    }
                case "Lyft":
                    if let url = URL(string: "lyft://") {
                        if UIApplication.shared.canOpenURL(url) {
                            UIApplication.shared.open(url)
                        } else if let appStoreURL = URL(string: "https://apps.apple.com/app/lyft/id529379082") {
                            UIApplication.shared.open(appStoreURL)
                        }
                    }
                default:
                    break
                }
            }
    }
}

struct TaxiServiceRow: View {
    let name: String
    let phone: String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(phone)
                    .font(.caption)
                    .foregroundColor(.occcCoral)
            }
            Spacer()
            Image(systemName: "phone.fill")
                .foregroundColor(.occcCoral)
                .contentShape(Rectangle())
                .onTapGesture {
                    let phoneNumber = phone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
                    if let url = URL(string: "tel:\(phoneNumber)") {
                        UIApplication.shared.open(url)
                    }
                }
        }
        .padding()
        .background(Color.occcLightGray)
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

struct FareRow: View {
    let destination: String
    let fare: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Text(translationManager.t(destination))
                .font(.caption)
            Spacer()
            Text(fare)
                .font(.caption)
                .fontWeight(.semibold)
        }
    }
}

struct TransitCard: View {
    let icon: String
    let name: String
    let description: String
    let note: String?
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }

            Text(translationManager.t(description))
                .font(.caption)
                .foregroundColor(.secondary)

            if let note = note {
                Text(translationManager.t(note))
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct BridgeRow: View {
    let name: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "arrow.left.and.right")
                .font(.caption)
                .foregroundColor(.occcCoral)
            Text(name)
                .font(.caption)
        }
    }
}

// MARK: - Business Services View
struct BusinessServicesView: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // FedEx Office
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "shippingbox.fill")
                            .foregroundColor(.purple)
                            .font(.title2)
                        Text(translationManager.t("FedEx Office Business Centers"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    Text(translationManager.t("Full-service business centers offering professional services including shipping, packing, and high-volume printing."))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)

                    VStack(spacing: 12) {
                        FedExLocationCard(location: "West Concourse", building: "West Building (Level 2)")
                        FedExLocationCard(location: "North/South Concourse", building: "North-South Building (Level 2)")
                    }
                }

                Divider()
                    .padding(.horizontal)

                // Services Available
                VStack(alignment: .leading, spacing: 12) {
                    Text(translationManager.t("Services Available"))
                        .font(.headline)
                        .padding(.horizontal)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        BusinessServiceItem(icon: "printer.fill", title: "Printing & Copying")
                        BusinessServiceItem(icon: "shippingbox.fill", title: "Shipping & Receiving")
                        BusinessServiceItem(icon: "desktopcomputer", title: "Computer Rental")
                        BusinessServiceItem(icon: "doc.text.fill", title: "Faxing")
                        BusinessServiceItem(icon: "folder.fill", title: "Office Supplies")
                        BusinessServiceItem(icon: "doc.badge.plus", title: "Document Services")
                    }
                    .padding(.horizontal)
                }

                Divider()
                    .padding(.horizontal)

                // Wi-Fi
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "wifi")
                            .foregroundColor(.blue)
                            .font(.title2)
                        Text(translationManager.t("Complimentary Wi-Fi"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(translationManager.t("Free Wi-Fi is available throughout all public spaces via Smart City Networks."))
                            .font(.caption)
                            .foregroundColor(.secondary)

                        HStack {
                            Image(systemName: "network")
                                .foregroundColor(.blue)
                            Text(translationManager.t("Provider: Smart City Networks"))
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                    }
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                Divider()
                    .padding(.horizontal)

                // ATMs
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "dollarsign.circle.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                        Text(translationManager.t("ATM Locations"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    VStack(spacing: 8) {
                        ATMLocationRow(location: "North Concourse Lobby (Level 2)")
                        ATMLocationRow(location: "South Concourse Lobby (Level 2)")
                        ATMLocationRow(location: "West Concourse Lobby (Level 2)")
                    }
                }

                Color.clear.frame(height: 100)
            }
            .padding(.vertical)
        }
        .navigationTitle(translationManager.t("Business Services"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FedExLocationCard: View {
    let location: String
    let building: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Image(systemName: "building.2.fill")
                .foregroundColor(.purple)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(translationManager.t(location))
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                Text(translationManager.t(building))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.purple.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
        .contentShape(Rectangle())
        .onTapGesture {
            if let url = URL(string: "https://www.fedex.com/en-us/office.html") {
                UIApplication.shared.open(url)
            }
        }
    }
}

struct BusinessServiceItem: View {
    let icon: String
    let title: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.occcCoral)
            Text(translationManager.t(title))
                .font(.caption)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        .contentShape(Rectangle())
        .onTapGesture {
            if let url = URL(string: "https://www.fedex.com/en-us/office.html") {
                UIApplication.shared.open(url)
            }
        }
    }
}

struct ATMLocationRow: View {
    let location: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Image(systemName: "banknote.fill")
                .foregroundColor(.green)
                .frame(width: 30)
            Text(translationManager.t(location))
                .font(.subheadline)
                .foregroundColor(.primary)
            Spacer()
            Image(systemName: "map.fill")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.occcLightGray)
        .cornerRadius(8)
        .padding(.horizontal)
        .contentShape(Rectangle())
        .onTapGesture {
            let query = "Orange County Convention Center, Orlando, FL".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            if let url = URL(string: "maps://?q=\(query)") {
                UIApplication.shared.open(url)
            }
        }
    }
}

// MARK: - Accessibility Services View
struct AccessibilityServicesView: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Wheelchair & Scooter Rental
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "figure.roll")
                            .foregroundColor(.occcCoral)
                            .font(.title2)
                        Text(translationManager.t("Wheelchair & Scooter Rental"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image("scootaround_logo")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 30)
                            Spacer()
                        }

                        Text(translationManager.t("Wheelchairs and scooters are available for rent through Scootaround, located at FedEx Office locations in both concourses."))
                            .font(.caption)
                            .foregroundColor(.secondary)

                        HStack {
                            Image(systemName: "phone.fill")
                            Text("1-888-441-7575")
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.occcCoral)
                        .cornerRadius(8)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if let url = URL(string: "tel:18884417575") {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                    .padding()
                    .background(Color.occcLightGray)
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                Divider()
                    .padding(.horizontal)

                // Wellness Rooms
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.pink)
                            .font(.title2)
                        Text(translationManager.t("Wellness Rooms"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    Text(translationManager.t("Nursing mothers' wellness rooms are available in each concourse for privacy and comfort."))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)

                    VStack(spacing: 8) {
                        WellnessRoomRow(location: "West Building (W241/W312)")
                        WellnessRoomRow(location: "North Building (N231)")
                        WellnessRoomRow(location: "South Building (S231)")
                    }
                }

                Divider()
                    .padding(.horizontal)

                // Additional Services
                VStack(alignment: .leading, spacing: 12) {
                    Text(translationManager.t("Additional Services"))
                        .font(.headline)
                        .padding(.horizontal)

                    VStack(spacing: 12) {
                        AccessibilityServiceRow(
                            icon: "figure.roll.runningpace",
                            title: "Accessible Routes",
                            description: "All areas accessible via ramps and elevators"
                        )

                        AccessibilityServiceRow(
                            icon: "arrow.up.arrow.down",
                            title: "Elevator Access",
                            description: "Elevators located throughout all buildings"
                        )

                        AccessibilityServiceRow(
                            icon: "toilet.fill",
                            title: "Accessible Restrooms",
                            description: "ADA-compliant restrooms in all areas"
                        )

                        AccessibilityServiceRow(
                            icon: "hand.raised.fill",
                            title: "Massage Therapy",
                            description: "Available upon request"
                        )
                    }
                }

                Color.clear.frame(height: 100)
            }
            .padding(.vertical)
        }
        .navigationTitle(translationManager.t("Accessibility"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WellnessRoomRow: View {
    let location: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Image(systemName: "heart.circle.fill")
                .foregroundColor(.pink)
                .frame(width: 30)
            Text(translationManager.t(location))
                .font(.subheadline)
                .foregroundColor(.primary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.pink.opacity(0.1))
        .cornerRadius(8)
        .padding(.horizontal)
        .contentShape(Rectangle())
        .onTapGesture {
            let query = "Orange County Convention Center, Orlando, FL".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            if let url = URL(string: "maps://?q=\(query)") {
                UIApplication.shared.open(url)
            }
        }
    }
}

struct AccessibilityServiceRow: View {
    let icon: String
    let title: String
    let description: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.occcCoral)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 2) {
                Text(translationManager.t(title))
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(translationManager.t(description))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding()
        .background(Color.occcLightGray)
        .cornerRadius(8)
        .padding(.horizontal)
    }
}

// MARK: - Safety View
struct SafetyView: View {
    @EnvironmentObject var translationManager: TranslationManager
    @StateObject private var emergencyResourcesViewModel = EmergencyResourcesViewModel()
    @State private var showingPhoneAlert = false
    @State private var showingEmailAlert = false
    @State private var alertPhoneNumber = ""
    @State private var alertEmail = ""

    private func callPhone(_ number: String, formatted: String) {
        if let url = URL(string: "tel:\(number)") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                alertPhoneNumber = formatted
                showingPhoneAlert = true
            }
        }
    }

    private func sendEmail(_ email: String) {
        if let url = URL(string: "mailto:\(email)") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                alertEmail = email
                showingEmailAlert = true
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Emergency Contacts
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                            .font(.title2)
                        Text(translationManager.t("Emergency Contacts"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    VStack(spacing: 12) {
                        if !emergencyResourcesViewModel.resources.isEmpty {
                            ForEach(emergencyResourcesViewModel.resources) { resource in
                                EmergencyResourceCard(resource: resource)
                            }
                        } else {
                            EmergencyContactCard(
                                title: "Emergency",
                                phone: "911",
                                description: "For life-threatening emergencies",
                                color: .red,
                                isPrimary: true
                            )

                            EmergencyContactCard(
                                title: "OCCC Security",
                                phone: "(407) 685-1119",
                                description: "24/7 non-emergency security. From house phones: Ext. 5-1119",
                                color: .blue,
                                isPrimary: false
                            )
                        }
                    }
                }

                // Security Info
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "shield.checkered")
                            .foregroundColor(.blue)
                        Text(translationManager.t("24-Hour Security"))
                            .font(.headline)
                    }

                    Text(translationManager.t("OCCC maintains 24-hour security overseeing all public areas, concourses, and parking lots in coordination with the Orange County Sheriff's Office."))
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text(translationManager.t("Security Command Center is located at Dock 7, West Building. Most officers are trained in first aid and CPR/AED."))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal)

                Divider()
                    .padding(.horizontal)

                // First Aid Stations
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "cross.case.fill")
                            .foregroundColor(.red)
                            .font(.title2)
                        Text(translationManager.t("First Aid Stations"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    Text(translationManager.t("8 first aid stations located throughout the campus. Availability depends on event activity."))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("West Building")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)

                        FirstAidRow(name: "Med 1", location: "Near W240")
                        FirstAidRow(name: "Med 2", location: "Hall WD2/W224")
                        FirstAidRow(name: "Med 3", location: "Central Lobby/Hall WC")
                        FirstAidRow(name: "Med 4", location: "Level 1 Lobby below Hall WA")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("North-South Building")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .padding(.horizontal)
                            .padding(.top, 8)

                        FirstAidRow(name: "Med 5", location: "South Building - Level 1")
                        FirstAidRow(name: "Med 6", location: "North Building - Level 2")
                        FirstAidRow(name: "Med 7", location: "North B - Dock Side")
                        FirstAidRow(name: "Med 8", location: "North A - Concourse Level 2")
                    }
                }

                Divider()
                    .padding(.horizontal)

                // Orlando Health Virtual Care
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "stethoscope")
                            .foregroundColor(.teal)
                            .font(.title2)
                        Text(translationManager.t("Orlando Health Virtual Care"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(translationManager.t("On-site medical evaluation available in the West Building Central Lobby. Staff can facilitate virtual visits with medical providers for minor care needs."))
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Divider()

                        HStack {
                            Image(systemName: "building.2.fill")
                                .foregroundColor(.teal)
                            VStack(alignment: .leading) {
                                Text(translationManager.t("Nearest Hospital"))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("Orlando Health Dr. P. Phillips Hospital")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }
                        }

                        Text("9400 Turkey Lake Road")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Button {
                            callPhone("4073518500", formatted: "(407) 351-8500")
                        } label: {
                            HStack {
                                Image(systemName: "phone.fill")
                                Text("(407) 351-8500")
                            }
                            .font(.subheadline)
                            .foregroundColor(.teal)
                        }
                    }
                    .padding()
                    .background(Color.teal.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                Divider()
                    .padding(.horizontal)

                // Lost & Found
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.orange)
                            .font(.title2)
                        Text(translationManager.t("Lost & Found"))
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(translationManager.t("Lost items are managed by 24/7 security. Contact the Security Command Center to report or retrieve lost items."))
                            .font(.caption)
                            .foregroundColor(.secondary)

                        Button {
                            callPhone("4076851119", formatted: "(407) 685-1119")
                        } label: {
                            HStack {
                                Image(systemName: "phone.fill")
                                Text("(407) 685-1119")
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.occcCoral)
                            .cornerRadius(8)
                        }

                        Button {
                            sendEmail("info@occc.net")
                        } label: {
                            HStack {
                                Image(systemName: "envelope.fill")
                                Text("info@occc.net")
                            }
                            .font(.subheadline)
                            .foregroundColor(.occcCoral)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.occcCoral.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                    .padding()
                    .background(Color.occcLightGray)
                    .cornerRadius(12)
                    .padding(.horizontal)
                }

                Color.clear.frame(height: 100)
            }
            .padding(.vertical)
        }
        .navigationTitle(translationManager.t("First Aid & Safety"))
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await emergencyResourcesViewModel.loadResourcesIfNeeded()
        }
        .alert(translationManager.t("Call") + " \(alertPhoneNumber)", isPresented: $showingPhoneAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(translationManager.t("Phone calls are not available on this device. Please dial") + " \(alertPhoneNumber) " + translationManager.t("from your phone."))
        }
        .alert(translationManager.t("Email") + " \(alertEmail)", isPresented: $showingEmailAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(translationManager.t("Email is not available on this device. Please send an email to") + " \(alertEmail).")
        }
    }
}

struct EmergencyResourceCard: View {
    let resource: EmergencyResource
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(resource.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                if let description = resource.description, !description.isEmpty {
                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            if let phone = resource.phone, !phone.isEmpty {
                Button {
                    let digits = phone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
                    if let url = URL(string: "tel:\(digits)") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "phone.fill")
                            .font(.title3)
                        Text(phone)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.occcRedOrange)
                }
            } else if let urlString = resource.url, let url = URL(string: urlString) {
                Button {
                    UIApplication.shared.open(url)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "link")
                            .font(.title3)
                        Text(translationManager.t("Details"))
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.occcOrange)
                }
            }
        }
        .padding()
        .background(Color.occcLightGray)
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct EmergencyContactCard: View {
    let title: String
    let phone: String
    let description: String
    let color: Color
    let isPrimary: Bool
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        Button {
            let phoneNumber = phone.replacingOccurrences(of: "[^0-9]", with: "", options: .regularExpression)
            if let url = URL(string: "tel:\(phoneNumber)") {
                UIApplication.shared.open(url)
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(translationManager.t(title))
                        .font(.headline)
                        .foregroundColor(isPrimary ? .white : .primary)
                    Text(translationManager.t(description))
                        .font(.caption)
                        .foregroundColor(isPrimary ? .white.opacity(0.8) : .secondary)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Image(systemName: "phone.fill")
                        .font(.title2)
                        .foregroundColor(isPrimary ? .white : color)
                    Text(phone)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(isPrimary ? .white : color)
                }
            }
            .padding()
            .background(isPrimary ? color : color.opacity(0.1))
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }
}

struct FirstAidRow: View {
    let name: String
    let location: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Image(systemName: "cross.fill")
                .foregroundColor(.red)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(translationManager.t(location))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }
}

struct RidesharePickupRow: View {
    let building: String
    let location: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "mappin.circle.fill")
                .foregroundColor(.occcCoral)
            VStack(alignment: .leading, spacing: 2) {
                Text(translationManager.t(building))
                    .font(.subheadline)
                    .fontWeight(.bold)
                Text(translationManager.t(location))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 5, y: 2)
    }
}

// MARK: - Wi-Fi Detail View
struct WifiDetailView: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Hero Section
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 100, height: 100)
                        Image(systemName: "wifi")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundColor(.white)
                    }

                    Text(translationManager.t("Free Wi-Fi"))
                        .font(.title)
                        .fontWeight(.bold)

                    Text(translationManager.t("Complimentary high-speed internet throughout the venue"))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)

                // Network Info Card
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "network")
                            .foregroundColor(.blue)
                            .font(.title2)
                        Text(translationManager.t("Network Information"))
                            .font(.headline)
                    }

                    VStack(spacing: 12) {
                        WifiInfoRow(label: "Provider", value: "Smart City Networks")
                        Divider()
                        WifiInfoRow(label: "Network Name", value: "OCCC-Guest")
                        Divider()
                        WifiInfoRow(label: "Password", value: "Not Required")
                        Divider()
                        WifiInfoRow(label: "Coverage", value: "All Public Areas")
                    }
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(16)
                .padding(.horizontal)

                // How to Connect
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "questionmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.title2)
                        Text(translationManager.t("How to Connect"))
                            .font(.headline)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        WifiStepRow(number: 1, text: "Open Wi-Fi settings on your device")
                        WifiStepRow(number: 2, text: "Select \"OCCC-Guest\" from available networks")
                        WifiStepRow(number: 3, text: "Accept terms and conditions if prompted")
                        WifiStepRow(number: 4, text: "You're connected!")
                    }
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(16)
                .padding(.horizontal)

                // Coverage Areas
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "building.2.fill")
                            .foregroundColor(.purple)
                            .font(.title2)
                        Text(translationManager.t("Coverage Areas"))
                            .font(.headline)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        WifiCoverageRow(area: "North/South Concourse", status: "Full Coverage")
                        WifiCoverageRow(area: "West Concourse", status: "Full Coverage")
                        WifiCoverageRow(area: "Meeting Rooms", status: "Full Coverage")
                        WifiCoverageRow(area: "Exhibit Halls", status: "Full Coverage")
                        WifiCoverageRow(area: "Food Courts", status: "Full Coverage")
                        WifiCoverageRow(area: "Lobby Areas", status: "Full Coverage")
                    }
                }
                .padding()
                .background(Color.purple.opacity(0.1))
                .cornerRadius(16)
                .padding(.horizontal)

                // Tips
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(.orange)
                            .font(.title2)
                        Text(translationManager.t("Tips for Best Experience"))
                            .font(.headline)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        WifiTipRow(tip: "For bandwidth-intensive tasks, consider off-peak hours")
                        WifiTipRow(tip: "Reconnect if you change buildings for optimal signal")
                        WifiTipRow(tip: "Enhanced connectivity available for exhibitors and event staff")
                    }
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(16)
                .padding(.horizontal)

                // Support Contact
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "headphones.circle.fill")
                            .foregroundColor(.occcCoral)
                            .font(.title2)
                        Text(translationManager.t("Need Help?"))
                            .font(.headline)
                    }

                    Text(translationManager.t("For Wi-Fi support or connectivity issues, contact Smart City Networks or visit any Guest Services desk."))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.occcLightGray)
                .cornerRadius(16)
                .padding(.horizontal)

                Color.clear.frame(height: 100)
            }
            .padding(.vertical)
        }
        .navigationTitle(translationManager.t("Wi-Fi"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WifiInfoRow: View {
    let label: String
    let value: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Text(translationManager.t(label))
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(translationManager.t(value))
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }
}

struct WifiStepRow: View {
    let number: Int
    let text: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.green)
                    .frame(width: 24, height: 24)
                Text("\(number)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            Text(translationManager.t(text))
                .font(.subheadline)
        }
    }
}

struct WifiCoverageRow: View {
    let area: String
    let status: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.caption)
            Text(translationManager.t(area))
                .font(.subheadline)
            Spacer()
            Text(translationManager.t(status))
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct WifiTipRow: View {
    let tip: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "star.fill")
                .foregroundColor(.orange)
                .font(.caption)
            Text(translationManager.t(tip))
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}
