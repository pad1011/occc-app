import SwiftUI

// MARK: - Concept3D Map View

/// A full-featured SwiftUI view that wraps the Concept3D interactive map
/// with loading states, error handling, and native UI controls
struct Concept3DMapView: View {
    @StateObject private var viewModel = Concept3DMapViewModel()
    @EnvironmentObject var translationManager: TranslationManager
    @State private var showFilterSheet = false

    var body: some View {
        ZStack {
            // Map WebView
            Concept3DWebView(
                configuration: viewModel.configuration,
                isLoading: $viewModel.isLoading,
                onEvent: { event in
                    viewModel.handleMapEvent(event)
                },
                navigateToLocation: $viewModel.navigateToLocation,
                showDirectionsTo: $viewModel.showDirectionsTo
            )
            .ignoresSafeArea(edges: .bottom)

            // Loading Overlay
            if viewModel.isLoading {
                LoadingOverlay()
            }

            // Error State
            if let error = viewModel.errorMessage {
                ErrorOverlay(message: error) {
                    viewModel.reload()
                }
            }

            // Native Controls Overlay
            VStack {
                Spacer()

                HStack {
                    Spacer()

                    // Control buttons
                    VStack(spacing: 8) {
                        // Filter button
                        MapOverlayButton(icon: "line.3.horizontal.decrease.circle") {
                            showFilterSheet = true
                        }

                        // Refresh button
                        MapOverlayButton(icon: "arrow.clockwise") {
                            viewModel.reload()
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showFilterSheet) {
            CategoryFilterSheet(
                selectedCategories: $viewModel.selectedCategories,
                onApply: {
                    viewModel.applyFilters()
                    showFilterSheet = false
                }
            )
            .presentationDetents([.medium, .large])
        }
        .sheet(item: $viewModel.selectedLocation) { location in
            Concept3DLocationSheet(
                location: location,
                onNavigate: {
                    viewModel.showDirectionsTo = location.id
                    viewModel.selectedLocation = nil
                },
                onClose: {
                    viewModel.selectedLocation = nil
                }
            )
            .presentationDetents([.medium])
        }
    }
}

// MARK: - View Model

@MainActor
class Concept3DMapViewModel: ObservableObject {
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var selectedLocation: Concept3DLocation?
    @Published var selectedCategories: Set<Concept3DCategory> = Set(Concept3DCategory.allCases)
    @Published var navigateToLocation: String?
    @Published var showDirectionsTo: String?

    private(set) var configuration = Concept3DMapConfiguration()

    func handleMapEvent(_ event: Concept3DMapEvent) {
        switch event {
        case .mapReady:
            isLoading = false
            errorMessage = nil

        case .locationSelected(let id, let name):
            selectedLocation = Concept3DLocation(id: id, name: name)

        case .directionsRequested(let from, let to):
            print("Directions from \(from ?? "current location") to \(to)")

        case .zoomChanged(let level):
            print("Zoom level: \(level)")

        case .floorChanged(let floor):
            print("Floor changed to: \(floor)")

        case .error(let message):
            errorMessage = message
            isLoading = false

        case .unknown(let data):
            print("Unknown map event: \(data)")
        }
    }

    func reload() {
        isLoading = true
        errorMessage = nil
        // The WebView will reload when configuration changes
        let currentConfig = configuration
        configuration = Concept3DMapConfiguration(
            categories: currentConfig.categories,
            showSearch: currentConfig.showSearch,
            showZoomControls: currentConfig.showZoomControls,
            showLayerToggle: currentConfig.showLayerToggle,
            showDirections: currentConfig.showDirections,
            hideHeader: currentConfig.hideHeader,
            hideFooter: currentConfig.hideFooter
        )
    }

    func applyFilters() {
        let categoryIds = selectedCategories.flatMap { $0.concept3dIds }
        configuration = Concept3DMapConfiguration(
            categories: categoryIds,
            showSearch: configuration.showSearch,
            showZoomControls: configuration.showZoomControls,
            showLayerToggle: configuration.showLayerToggle,
            showDirections: configuration.showDirections,
            hideHeader: configuration.hideHeader,
            hideFooter: configuration.hideFooter
        )
        isLoading = true
    }

    func navigateTo(locationId: String) {
        navigateToLocation = locationId
    }

    func getDirections(to locationId: String) {
        showDirectionsTo = locationId
    }
}

// MARK: - Supporting Types

struct Concept3DLocation: Identifiable {
    let id: String
    let name: String
    var description: String?
    var floor: String?
    var building: String?
}

/// Categories mapped to Concept3D category IDs
enum Concept3DCategory: String, CaseIterable, Identifiable {
    case dining = "Dining"
    case restrooms = "Restrooms"
    case parking = "Parking"
    case meetingRooms = "Meeting Rooms"
    case exhibitHalls = "Exhibit Halls"
    case services = "Services"
    case accessibility = "Accessibility"
    case transportation = "Transportation"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dining: return "fork.knife"
        case .restrooms: return "figure.stand"
        case .parking: return "car.fill"
        case .meetingRooms: return "person.3.fill"
        case .exhibitHalls: return "building.2.fill"
        case .services: return "info.circle.fill"
        case .accessibility: return "figure.roll"
        case .transportation: return "bus.fill"
        }
    }

    /// Map to OCCC Concept3D category IDs
    var concept3dIds: [String] {
        switch self {
        case .dining:
            return ["23505", "23506"] // Food & Beverage categories
        case .restrooms:
            return ["23516", "23565"] // Restroom categories
        case .parking:
            return ["23534", "23538"] // Parking categories
        case .meetingRooms:
            return ["23566", "23567", "23569", "23570"] // Meeting room categories
        case .exhibitHalls:
            return ["23512", "23573"] // Exhibit hall categories
        case .services:
            return ["23533", "23535", "41840"] // Service categories
        case .accessibility:
            return ["23576", "25938", "41837"] // Accessibility categories
        case .transportation:
            return ["23577", "23578", "23579", "23581", "41839"] // Transportation categories
        }
    }
}

// MARK: - Supporting Views

struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                SkeletonCircle(size: 50)
                    .shimmer()

                Text("Loading Map...")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
            }
            .padding(32)
            .skeletonGlass(cornerRadius: 20)
        }
    }
}

struct ErrorOverlay: View {
    let message: String
    let onRetry: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Image(systemName: "wifi.slash")
                    .font(.system(size: 48))
                    .foregroundColor(.white)

                Text("Unable to Load Map")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)

                Button(action: onRetry) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Retry")
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.occcOrange)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(Color.white)
                    .cornerRadius(12)
                }
            }
            .padding(32)
        }
    }
}

struct MapOverlayButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                GlassCircleBackground(size: 48)

                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.occcGray)
            }
        }
        .buttonStyle(.plain)
    }
}

struct CategoryFilterSheet: View {
    @Binding var selectedCategories: Set<Concept3DCategory>
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Concept3DCategory.allCases) { category in
                    Button {
                        if selectedCategories.contains(category) {
                            selectedCategories.remove(category)
                        } else {
                            selectedCategories.insert(category)
                        }
                    } label: {
                        HStack {
                            Image(systemName: category.icon)
                                .foregroundColor(.occcOrange)
                                .frame(width: 32)

                            Text(category.rawValue)
                                .foregroundColor(.primary)

                            Spacer()

                            if selectedCategories.contains(category) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.occcOrange)
                            } else {
                                Image(systemName: "circle")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Filter Categories")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") {
                        onApply()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

struct Concept3DLocationSheet: View {
    let location: Concept3DLocation
    let onNavigate: () -> Void
    let onClose: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                // Location Header
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [.occcOrange.opacity(0.1), .occcOrange.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                            .frame(width: 60, height: 60)

                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.occcOrange)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(location.name)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)

                        if let floor = location.floor, let building = location.building {
                            Text("\(building) • \(floor)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }

                    Spacer()
                }

                if let description = location.description {
                    Text(description)
                        .font(.body)
                        .foregroundColor(.secondary)
                }

                Spacer()

                // Navigate Button
                Button(action: onNavigate) {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                            .font(.title3)
                        Text(translationManager.t("Get Directions"))
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [.occcOrange, .occcDarkOrange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(20)
                    .shadow(color: .occcOrange.opacity(0.3), radius: 10, y: 5)
                }
            }
            .padding(24)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        onClose()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    Concept3DMapView()
        .environmentObject(TranslationManager())
}
