import SwiftUI

struct MapContainerView: View {
    @StateObject var viewModel: MapViewModel
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var analytics: AnalyticsTracker
    @State private var showSearch = false
    @State private var selectedPOI: POI?
    @State private var showNavigation = false
    @State private var showMapSourcePicker = false

    var body: some View {
        let floorPlansEnabled = appState.isFloorPlansEnabled
        let useInteractiveMap = appState.isInteractiveMapEnabled && (appState.useInteractiveMap || !floorPlansEnabled)
        NavigationStack {
            ZStack {
                // Map Content - Choose between Interactive (Concept3D) or Native map
                if useInteractiveMap {
                    // Interactive Concept3D Map
                    Concept3DMapView()
                } else {
                    // Native Map Implementation
                    nativeMapContent
                }
            }
            .navigationTitle(translationManager.t("Map"))
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $viewModel.searchQuery, prompt: translationManager.t("Search rooms, places..."))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !appState.useInteractiveMap && viewModel.selectedFloor != nil {
                        Button {
                            viewModel.showCampusView()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text(translationManager.t("Campus"))
                            }
                        }
                    }
                }

                ToolbarItem(placement: .principal) {
                    if useInteractiveMap {
                        Text(translationManager.t("Interactive Map"))
                            .font(.headline)
                    } else if let floor = viewModel.selectedFloor {
                        Text(floor.displayName)
                            .font(.headline)
                    } else {
                        Text(translationManager.t("Campus"))
                            .font(.headline)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        if appState.isInteractiveMapEnabled {
                            Button {
                                withAnimation {
                                    appState.useInteractiveMap = true
                                }
                                analytics.track(event: .tap(name: "map_mode_interactive"))
                            } label: {
                                Label(translationManager.t("Interactive Map"), systemImage: useInteractiveMap ? "checkmark.circle.fill" : "globe")
                            }
                        }

                        if floorPlansEnabled {
                            Button {
                                withAnimation {
                                    appState.useInteractiveMap = false
                                }
                                analytics.track(event: .tap(name: "map_mode_floor_plans"))
                            } label: {
                                Label(translationManager.t("Floor Plans"), systemImage: !useInteractiveMap ? "checkmark.circle.fill" : "map")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .accessibilityLabel(translationManager.t("Open map options"))
                    .accessibilityHint(translationManager.t("Double tap to choose map mode"))
                }
            }
            .sheet(item: $selectedPOI) { poi in
                POIDetailSheet(poi: poi) {
                    selectedPOI = nil
                    showNavigation = true
                }
                .presentationDetents([.medium])
            }
            .fullScreenCover(isPresented: $showNavigation) {
                if let poi = selectedPOI {
                    NavigationActiveView(
                        viewModel: DependencyContainer.shared.makeNavigationViewModel(destination: poi)
                    )
                }
            }
        }
        .task {
            if !floorPlansEnabled {
                appState.useInteractiveMap = true
            } else if !appState.isInteractiveMapEnabled {
                appState.useInteractiveMap = false
            }

            if floorPlansEnabled && !useInteractiveMap {
                await viewModel.loadMaps()
            }
        }
    }

    // MARK: - Native Map Content

    @ViewBuilder
    private var nativeMapContent: some View {
        ZStack {
            // Map Content
            if viewModel.selectedFloor == nil {
                CampusMapView(
                    campusMap: viewModel.campusMap,
                    userLocation: viewModel.userLocation,
                    onBuildingTap: { building in
                        if let firstFloor = building.floors.first {
                            viewModel.selectFloor(firstFloor)
                        }
                    }
                )
            } else {
                FloorMapView(
                    floorMap: viewModel.currentFloorMap,
                    pois: viewModel.visiblePOIs,
                    userLocation: viewModel.userLocation,
                    onPOITap: { poi in
                        selectedPOI = poi
                    }
                )
            }

            // Map Controls Overlay
            VStack {
                Spacer()

                HStack {
                    Spacer()

                    VStack(spacing: 8) {
                        // Compass Button
                        MapControlButton(icon: "location.north.fill", action: {
                            viewModel.resetOrientation()
                        }, accessibilityLabelText: translationManager.t("Reset map orientation"))

                        // User Location Button
                        MapControlButton(icon: "location.fill", action: {
                            viewModel.centerOnUser()
                        }, accessibilityLabelText: translationManager.t("Center on your location"))
                    }
                    .padding()
                }

                // Floor Picker
                if viewModel.selectedFloor != nil {
                    FloorPickerView(
                        selectedFloor: Binding(
                            get: { viewModel.selectedFloor ?? .n1 },
                            set: { viewModel.selectFloor($0) }
                        ),
                        availableFloors: viewModel.availableFloors
                    )
                    .padding()
                }
            }

            // POI Filter Pills
            VStack {
                POIFilterPillsView(
                    selectedCategories: $viewModel.selectedCategories,
                    onCategoryToggle: { category in
                        viewModel.toggleCategory(category)
                    }
                )
                .padding(.horizontal)

                Spacer()
            }

            if viewModel.isLoading {
                ZStack {
                    Color(.systemBackground)
                        .opacity(0.75)
                        .ignoresSafeArea()

                    VStack(spacing: 16) {
                        SkeletonCircle(size: 50)
                            .shimmer()

                        Text(translationManager.t("Loading map..."))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(24)
                    .skeletonGlass(cornerRadius: 20)
                }
            } else if let error = viewModel.error {
                ErrorStateView(error: error) {
                    await viewModel.retry()
                }
                .background(Color(.systemBackground).opacity(0.9))
            } else if !AppConfig.isDemoMode && viewModel.selectedFloor == nil && viewModel.campusMap == nil {
                EmptyStateView(
                    icon: "map",
                    title: translationManager.t("Map data unavailable"),
                    message: translationManager.t("We couldn't load campus data. Please try again."),
                    actionTitle: translationManager.t("Refresh"),
                    action: {
                        Task {
                            await viewModel.retry()
                        }
                    }
                )
                .background(Color(.systemBackground).opacity(0.9))
            } else if !AppConfig.isDemoMode && viewModel.selectedFloor != nil && viewModel.currentFloorMap == nil {
                EmptyStateView(
                    icon: "square.grid.2x2",
                    title: translationManager.t("Floor plan unavailable"),
                    message: translationManager.t("We couldn't load this floor yet. Please try again."),
                    actionTitle: translationManager.t("Refresh"),
                    action: {
                        Task {
                            await viewModel.retry()
                        }
                    }
                )
                .background(Color(.systemBackground).opacity(0.9))
            }
        }
    }
}

// MARK: - Map Control Button
struct MapControlButton: View {
    let icon: String
    let action: () -> Void
    var accessibilityLabelText: String = ""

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
        .accessibilityLabel(accessibilityLabelText.isEmpty ? icon : accessibilityLabelText)
    }
}

// MARK: - Floor Picker
struct FloorPickerView: View {
    @Binding var selectedFloor: FloorLevel
    let availableFloors: [FloorLevel]

    var body: some View {
        HStack(spacing: 12) {
            ForEach(availableFloors, id: \.self) { floor in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedFloor = floor
                    }
                } label: {
                    Text(shortFloorName(floor))
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(selectedFloor == floor ? .white : .occcGray)
                        .frame(width: 42, height: 42)
                        .background(
                            ZStack {
                                if selectedFloor == floor {
                                    Color.occcOrange
                                } else {
                                    Color.white.opacity(0.8)
                                }
                            }
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(color: selectedFloor == floor ? .occcOrange.opacity(0.3) : Color.clear, radius: 5, y: 3)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Floor \(shortFloorName(floor))")
                .accessibilityHint(selectedFloor == floor ? "Currently selected" : "Double tap to switch to this floor")
                .accessibilityAddTraits(selectedFloor == floor ? .isSelected : [])
            }
        }
        .padding(8)
        .background(
            Color.white.opacity(0.9)
                .background(.ultraThinMaterial)
        )
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Floor picker")
    }

    private func shortFloorName(_ floor: FloorLevel) -> String {
        switch floor {
        case .n1, .n2, .n3: return "L\(floor.rawValue.last!)"
        case .s1, .s2: return "L\(floor.rawValue.last!)"
        case .w1, .w2, .w3, .w4: return "L\(floor.rawValue.last!)"
        }
    }
}

// MARK: - POI Filter Pills
struct POIFilterPillsView: View {
    @Binding var selectedCategories: Set<POICategory>
    let onCategoryToggle: (POICategory) -> Void

    private let quickFilters: [(icon: String, category: POICategory)] = [
        ("figure.stand", .restrooms),
        ("fork.knife", .dining),
        ("banknote", .services)
    ]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(quickFilters, id: \.category) { filter in
                FilterPillButton(
                    icon: filter.icon,
                    isSelected: selectedCategories.contains(filter.category),
                    action: {
                        onCategoryToggle(filter.category)
                    },
                    categoryName: filter.category.rawValue
                )
            }

            Spacer()
        }
    }
}

struct FilterPillButton: View {
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    var categoryName: String = ""

    var body: some View {
        Button(action: action) {
            ZStack {
                if isSelected {
                    Circle()
                        .fill(Color.occcOrange)
                        .frame(width: 42, height: 42)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.35), lineWidth: 1)
                        )
                        .shadow(color: .occcOrange.opacity(0.3), radius: 8, x: 0, y: 4)
                } else {
                    GlassCircleBackground(size: 42)
                }

                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(isSelected ? .white : .occcGray)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(categoryName.isEmpty ? "Filter" : categoryName) filter, \(isSelected ? "active" : "inactive")")
        .accessibilityHint("Double tap to \(isSelected ? "hide" : "show") \(categoryName.isEmpty ? "this category" : categoryName)")
    }
}

// MARK: - POI Detail Sheet
struct POIDetailSheet: View {
    let poi: POI
    let onNavigate: () -> Void
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState
    @State private var isFavorite: Bool = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                // Glassmorphic Header
                HStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(LinearGradient(colors: [.occcOrange.opacity(0.1), .occcOrange.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 70, height: 70)

                        Image(systemName: poi.type.iconName)
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.occcOrange)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(poi.name)
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)

                        if let roomCode = poi.roomCode {
                            Text("\(translationManager.t("Room")) \(roomCode)")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }

                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                            Text("\(poi.location.building.displayName) • \(poi.location.floor.displayName)")
                        }
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.occcOrange.opacity(0.8))
                    }

                    Spacer()
                }
                .padding(.bottom, 8)

                // Description
                if let description = poi.description {
                    Text(description)
                        .font(.body)
                        .foregroundColor(.secondary)
                }

                // Amenities
                if !poi.amenities.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(translationManager.t("Amenities"))
                            .font(.headline)

                        FlowLayout(spacing: 8) {
                            ForEach(poi.amenities, id: \.self) { amenity in
                                HStack(spacing: 4) {
                                    Image(systemName: amenity.iconName)
                                    Text(amenity.displayName)
                                }
                                .font(.caption)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.occcLightGray)
                                .cornerRadius(16)
                            }
                        }
                    }
                }

                Spacer()

                if appState.isIndoorNavigationEnabled {
                    // Navigate Button (Premium)
                    Button(action: onNavigate) {
                        HStack(spacing: 12) {
                            Image(systemName: "arrow.triangle.turn.up.right.circle.fill")
                                .font(.title3)
                            Text(translationManager.t("Navigate to Location"))
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(colors: [.occcOrange, .occcDarkOrange], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(20)
                        .shadow(color: .occcOrange.opacity(0.3), radius: 10, y: 5)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Navigate to \(poi.name)")
                    .accessibilityHint("Double tap to start turn-by-turn directions")
                    .padding(.bottom, 24)
                }
            }
            .padding(24)
            .background(.ultraThinMaterial)
            .background(
                LinearGradient(colors: [Color.white, Color.white.opacity(0.95)], startPoint: .top, endPoint: .bottom)
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        toggleFavorite()
                    } label: {
                        Image(systemName: isFavorite ? "star.fill" : "star")
                            .foregroundColor(isFavorite ? .occcOrange : .primary)
                    }
                    .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
                    .accessibilityHint("Double tap to \(isFavorite ? "remove from" : "save to") your favorites")
                }
            }
            .onAppear {
                loadFavoriteStatus()
            }
        }
    }

    private func loadFavoriteStatus() {
        let favorites = Set(UserDefaults.standard.array(forKey: "favorites") as? [String] ?? [])
        isFavorite = favorites.contains(poi.id)
    }

    private func toggleFavorite() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        var favorites = Set(UserDefaults.standard.array(forKey: "favorites") as? [String] ?? [])

        if isFavorite {
            favorites.remove(poi.id)
        } else {
            favorites.insert(poi.id)
        }

        UserDefaults.standard.set(Array(favorites), forKey: "favorites")
        withAnimation(.spring(response: 0.3)) {
            isFavorite.toggle()
        }
    }
}

// MARK: - Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return CGSize(width: proposal.width ?? 0, height: result.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }

    struct FlowResult {
        var positions: [CGPoint] = []
        var height: CGFloat = 0

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                positions.append(CGPoint(x: x, y: y))
                rowHeight = max(rowHeight, size.height)
                x += size.width + spacing
            }
            height = y + rowHeight
        }
    }
}

// MARK: - View Model
@MainActor
class MapViewModel: ObservableObject {
    @Published var campusMap: CampusMap?
    @Published var currentFloorMap: FloorMap?
    @Published var selectedFloor: FloorLevel?
    @Published var selectedCategories: Set<POICategory> = []
    @Published var visiblePOIs: [POI] = []
    @Published var userLocation: IndoorLocation?
    @Published var searchQuery = ""
    @Published var isLoading = false
    @Published var error: DataError?

    var availableFloors: [FloorLevel] {
        selectedFloor?.building.floors ?? []
    }

    private let mapRepository: MapRepositoryProtocol
    private let poiRepository: POIRepositoryProtocol
    private let locationService: LocationServiceProtocol

    init(
        mapRepository: MapRepositoryProtocol,
        poiRepository: POIRepositoryProtocol,
        locationService: LocationServiceProtocol
    ) {
        self.mapRepository = mapRepository
        self.poiRepository = poiRepository
        self.locationService = locationService
    }

    func loadMaps() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            campusMap = try await mapRepository.getCampusMap()
            error = nil
        } catch {
            campusMap = nil
            self.error = mapError(error)
        }
    }

    func selectFloor(_ floor: FloorLevel) {
        selectedFloor = floor
        Task {
            await loadFloor(floor)
        }
    }

    func loadFloor(_ floor: FloorLevel) async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            currentFloorMap = try await mapRepository.getFloorMap(
                building: floor.building,
                floor: floor
            )
            visiblePOIs = try await poiRepository.getPOIs(
                building: floor.building,
                floor: floor
            )
            filterPOIs()
            error = nil
        } catch {
            currentFloorMap = nil
            visiblePOIs = []
            self.error = mapError(error)
        }
    }

    func showCampusView() {
        selectedFloor = nil
        currentFloorMap = nil
        error = nil
    }

    func toggleCategory(_ category: POICategory) {
        if selectedCategories.contains(category) {
            selectedCategories.remove(category)
        } else {
            selectedCategories.insert(category)
        }
        filterPOIs()
    }

    func resetOrientation() {
        // Reset map rotation to north
    }

    func centerOnUser() {
        // Center map on user location
    }

    private func filterPOIs() {
        guard let floorMap = currentFloorMap else { return }
        if selectedCategories.isEmpty {
            visiblePOIs = floorMap.pois
        } else {
            visiblePOIs = floorMap.pois.filter { selectedCategories.contains($0.type.category) }
        }
    }

    func retry() async {
        if let floor = selectedFloor {
            await loadFloor(floor)
        } else {
            await loadMaps()
        }
    }

    private func mapError(_ error: Error) -> DataError {
        if let dataError = error as? DataError {
            return dataError
        }
        return DataError.unknown(underlying: error)
    }
}

// MARK: - Placeholder Views
struct CampusMapView: View {
    let campusMap: CampusMap?
    let userLocation: IndoorLocation?
    let onBuildingTap: (Building) -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.occcMapBackground

                // Placeholder campus map
                VStack(spacing: 20) {
                    // North Building
                    Button { onBuildingTap(.north) } label: {
                        BuildingPlaceholder(name: "North Concourse", code: "N")
                    }

                    HStack(spacing: 20) {
                        // West Building
                        Button { onBuildingTap(.west) } label: {
                            BuildingPlaceholder(name: "West Building", code: "W")
                        }

                        // South Building
                        Button { onBuildingTap(.south) } label: {
                            BuildingPlaceholder(name: "South Concourse", code: "S")
                        }
                    }
                }
                .padding()
            }
        }
    }
}

struct BuildingPlaceholder: View {
    let name: String
    let code: String

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(colors: [.occcOrange, .occcDarkOrange], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 64, height: 64)
                    .shadow(color: .occcOrange.opacity(0.3), radius: 8, y: 4)
                
                Text(code)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(.white)
            }

            Text(name)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.occcGray)
                .multilineTextAlignment(.center)
        }
        .frame(width: 145, height: 145)
        .background(
            ZStack {
                Color.white
                LinearGradient(colors: [Color.occcOrange.opacity(0.05), Color.clear], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        )
        .background(.ultraThinMaterial)
        .cornerRadius(32)
        .shadow(color: .black.opacity(0.06), radius: 15, x: 0, y: 8)
        .overlay(
            RoundedRectangle(cornerRadius: 32)
                .stroke(Color.white.opacity(0.6), lineWidth: 1)
        )
    }
}

struct FloorMapView: View {
    let floorMap: FloorMap?
    let pois: [POI]
    let userLocation: IndoorLocation?
    let onPOITap: (POI) -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.occcMapBackground

                if AppConfig.isDemoMode {
                    DemoFloorPlanView(
                        size: geometry.size,
                        floorMap: floorMap,
                        pois: pois,
                        onPOITap: onPOITap
                    )
                } else {
                    Text("Floor Map Placeholder")
                        .foregroundColor(.secondary)

                    // POI markers would be rendered here
                    ForEach(pois) { poi in
                        Button {
                            onPOITap(poi)
                        } label: {
                            Image(systemName: poi.type.iconName)
                                .foregroundColor(.occcCoral)
                        }
                    }
                }
            }
        }
    }
}

struct DemoFloorPlanView: View {
    let size: CGSize
    let floorMap: FloorMap?
    let pois: [POI]
    let onPOITap: (POI) -> Void

    private var bounds: MapBounds {
        floorMap?.bounds ?? MapBounds(minX: 0, minY: 0, maxX: 500, maxY: 500)
    }

    private func point(for coordinate: Coordinate) -> CGPoint {
        let normalizedX = (coordinate.x - bounds.minX) / max(bounds.width, 1)
        let normalizedY = (coordinate.y - bounds.minY) / max(bounds.height, 1)
        return CGPoint(x: normalizedX * size.width, y: normalizedY * size.height)
    }

    var body: some View {
        ZStack {
            // Subtle grid for demo floor plan feel.
            Path { path in
                let columns = 6
                let rows = 8
                for col in 0...columns {
                    let x = CGFloat(col) / CGFloat(columns) * size.width
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: size.height))
                }
                for row in 0...rows {
                    let y = CGFloat(row) / CGFloat(rows) * size.height
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                }
            }
            .stroke(Color.white.opacity(0.4), lineWidth: 1)

            // Concourse band
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.7))
                .frame(width: size.width * 0.92, height: size.height * 0.16)
                .position(x: size.width * 0.5, y: size.height * 0.12)

            // Exhibit hall block
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.occcOrange.opacity(0.12))
                .frame(width: size.width * 0.78, height: size.height * 0.5)
                .position(x: size.width * 0.46, y: size.height * 0.52)

            // Meeting rooms cluster
            VStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.8))
                    .frame(width: size.width * 0.22, height: size.height * 0.12)
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.8))
                    .frame(width: size.width * 0.22, height: size.height * 0.12)
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.8))
                    .frame(width: size.width * 0.22, height: size.height * 0.12)
            }
            .position(x: size.width * 0.82, y: size.height * 0.48)

            // POI markers
            ForEach(pois) { poi in
                Button {
                    onPOITap(poi)
                } label: {
                    Image(systemName: poi.type.iconName)
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.occcOrange)
                        .clipShape(Circle())
                        .shadow(color: Color.black.opacity(0.2), radius: 4, y: 2)
                }
                .position(point(for: poi.location.coordinate))
            }

            // Demo label
            Text("Demo Floor Plan")
                .font(.caption.weight(.semibold))
                .foregroundColor(.occcGray)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.8))
                .cornerRadius(10)
                .position(x: size.width * 0.2, y: size.height * 0.05)
        }
    }
}

// MARK: - Mock Repositories
final class MockPOIRepository: POIRepositoryProtocol {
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

final class MockMapRepository: MapRepositoryProtocol {
    func getCampusMap() async throws -> CampusMap {
        CampusMap(bounds: MapBounds(minX: 0, minY: 0, maxX: 1000, maxY: 1000),
                  buildings: [], roads: [], parkingLots: [], outdoorPOIs: [])
    }

    func getFloorMap(building: Building, floor: FloorLevel) async throws -> FloorMap {
        FloorMap(id: floor.rawValue, building: building, floor: floor,
                 bounds: MapBounds(minX: 0, minY: 0, maxX: 500, maxY: 500),
                 rooms: [], hallways: [], pois: [], navigationNodes: [], navigationEdges: [])
    }

    func getAllFloorMaps() async throws -> [FloorMap] { [] }
    func isMapDownloaded(building: Building) async -> Bool { false }
    func downloadMap(building: Building) async throws {}
    func deleteDownloadedMap(building: Building) async throws {}
    func getDownloadedMapsSize() async -> Int64 { 0 }
}

class MockLocationService: LocationServiceProtocol {
    var currentLocation: AsyncStream<IndoorLocation> {
        AsyncStream { _ in }
    }
    var authorizationStatus: LocationAuthorizationStatus { .notDetermined }
    func requestAuthorization() async -> Bool { false }
    func startTracking() {}
    func stopTracking() {}
}

#Preview {
    MapContainerView(viewModel: MapViewModel(
        mapRepository: MockMapRepository(),
        poiRepository: MockPOIRepository(),
        locationService: MockLocationService()
    ))
    .environmentObject(AppState())
    .environmentObject(TranslationManager())
    .environmentObject(AnalyticsTracker.shared)
}
