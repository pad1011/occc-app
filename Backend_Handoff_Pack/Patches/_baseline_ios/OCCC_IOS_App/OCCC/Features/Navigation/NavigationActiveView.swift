import SwiftUI
import ARKit

struct NavigationActiveView: View {
    @StateObject var viewModel: NavigationViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showARView = false

    /// Check if device supports AR navigation
    private var isARSupported: Bool {
        ARWorldTrackingConfiguration.isSupported
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Map with route overlay
                RouteMapView(
                    route: viewModel.route,
                    userLocation: viewModel.userLocation,
                    currentStep: viewModel.currentStepIndex
                )

                // Navigation Panel
                VStack {
                    // Destination Header
                    NavigationHeaderView(
                        destination: viewModel.destination,
                        route: viewModel.route
                    )
                    .padding()

                    Spacer()

                    // Current Direction Card
                    if let route = viewModel.route,
                       viewModel.currentStepIndex < route.steps.count {
                        CurrentDirectionCard(
                            step: route.steps[viewModel.currentStepIndex],
                            nextStep: viewModel.currentStepIndex + 1 < route.steps.count
                                ? route.steps[viewModel.currentStepIndex + 1]
                                : nil
                        )
                        .padding()
                    }

                    // Steps List (collapsed by default)
                    if viewModel.showAllSteps, let route = viewModel.route {
                        StepsListView(
                            steps: route.steps,
                            currentStep: viewModel.currentStepIndex
                        )
                        .frame(maxHeight: 200)
                        .transition(.move(edge: .bottom))
                    }

                    // Bottom Controls
                    NavigationControlsView(
                        showAllSteps: $viewModel.showAllSteps,
                        isAccessibleRoute: viewModel.routeOptions.preferAccessible,
                        isVoiceEnabled: viewModel.isVoiceEnabled,
                        isARSupported: isARSupported,
                        onAccessibilityToggle: { viewModel.toggleAccessibleRoute() },
                        onVoiceToggle: { viewModel.toggleVoice() },
                        onARToggle: { showARView = true },
                        onEndNavigation: { dismiss() }
                    )
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("End") {
                        dismiss()
                    }
                    .foregroundColor(.red)
                    .accessibilityLabel("End navigation")
                    .accessibilityHint("Double tap to stop navigating and go back")
                }
            }
            .task {
                await viewModel.startNavigation()
            }
            .onDisappear {
                viewModel.stopNavigation()
            }
            .fullScreenCover(isPresented: $showARView) {
                ARNavigationView(viewModel: viewModel)
            }
        }
    }
}

// MARK: - Navigation Header
struct NavigationHeaderView: View {
    let destination: POI
    let route: Route?

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Navigating to:")
                    .font(.caption)
                    .foregroundColor(.secondary)

                HStack {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundColor(.occcCoral)

                    Text(destination.displayTitle)
                        .font(.headline)
                }

                if let route = route {
                    Text("\(route.formattedTime) • \(route.formattedDistance)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Current Direction Card
struct CurrentDirectionCard: View {
    let step: RouteStep
    let nextStep: RouteStep?

    var body: some View {
        VStack(spacing: 12) {
            // Current Step
            HStack {
                Image(systemName: step.iconName)
                    .font(.title)
                    .foregroundColor(.occcCoral)
                    .frame(width: 50)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(step.instruction)
                        .font(.headline)

                    if step.distance > 0 {
                        Text("\(Int(step.distance * 3.28084)) ft")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(step.instruction)\(step.distance > 0 ? ", \(Int(step.distance * 3.28084)) feet" : "")")

            // Next Step Preview
            if let nextStep = nextStep {
                Divider()

                HStack {
                    Text("Then:")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Image(systemName: nextStep.iconName)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Text(nextStep.direction.displayText)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Spacer()
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Then: \(nextStep.direction.displayText)")
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
    }
}

// MARK: - Steps List
struct StepsListView: View {
    let steps: [RouteStep]
    let currentStep: Int

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(Array(steps.enumerated()), id: \.element.id) { index, step in
                    StepRowView(
                        step: step,
                        stepNumber: index + 1,
                        isCurrentStep: index == currentStep,
                        isCompleted: index < currentStep
                    )

                    if index < steps.count - 1 {
                        Divider()
                            .padding(.leading, 60)
                    }
                }
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

struct StepRowView: View {
    let step: RouteStep
    let stepNumber: Int
    let isCurrentStep: Bool
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Step indicator
            ZStack {
                Circle()
                    .fill(isCompleted ? Color.occcSuccessGreen :
                            isCurrentStep ? Color.occcCoral : Color.occcLightGray)
                    .frame(width: 32, height: 32)

                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                } else {
                    Text("\(stepNumber)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(isCurrentStep ? .white : .primary)
                }
            }

            // Step content
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Image(systemName: step.iconName)
                        .font(.caption)
                        .foregroundColor(isCurrentStep ? .occcCoral : .secondary)

                    Text(step.instruction)
                        .font(.subheadline)
                        .fontWeight(isCurrentStep ? .semibold : .regular)
                        .foregroundColor(isCompleted ? .secondary : .primary)
                }

                if let floor = step.floor {
                    Text(floor.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            if step.distance > 0 {
                Text("\(Int(step.distance * 3.28084)) ft")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(isCurrentStep ? Color.occcCoral.opacity(0.1) : Color.clear)
    }
}

// MARK: - Navigation Controls
struct NavigationControlsView: View {
    @Binding var showAllSteps: Bool
    let isAccessibleRoute: Bool
    let isVoiceEnabled: Bool
    let isARSupported: Bool
    let onAccessibilityToggle: () -> Void
    let onVoiceToggle: () -> Void
    let onARToggle: () -> Void
    let onEndNavigation: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            // Toggle Steps List
            Button {
                withAnimation {
                    showAllSteps.toggle()
                }
            } label: {
                Image(systemName: showAllSteps ? "chevron.down" : "list.bullet")
                    .font(.system(size: 18))
                    .foregroundColor(.primary)
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(showAllSteps ? "Hide all steps" : "Show all steps")
            .accessibilityHint("Double tap to \(showAllSteps ? "collapse" : "expand") the list of navigation steps")

            // AR Navigation Toggle (only show if supported)
            if isARSupported {
                Button(action: onARToggle) {
                    Image(systemName: "arkit")
                        .font(.system(size: 18))
                        .foregroundColor(.primary)
                        .frame(width: 44, height: 44)
                        .background(Color.white)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("AR navigation")
                .accessibilityHint("Double tap to switch to augmented reality navigation view")
            }

            // Accessible Route Toggle
            Button(action: onAccessibilityToggle) {
                Image(systemName: "figure.roll")
                    .font(.system(size: 18))
                    .foregroundColor(isAccessibleRoute ? .white : .primary)
                    .frame(width: 44, height: 44)
                    .background(isAccessibleRoute ? Color.occcCoral : Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Accessible route, \(isAccessibleRoute ? "enabled" : "disabled")")
            .accessibilityHint("Double tap to \(isAccessibleRoute ? "disable" : "enable") wheelchair accessible routing")

            // Voice Toggle
            Button(action: onVoiceToggle) {
                Image(systemName: isVoiceEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.system(size: 18))
                    .foregroundColor(isVoiceEnabled ? .white : .primary)
                    .frame(width: 44, height: 44)
                    .background(isVoiceEnabled ? Color.occcCoral : Color.white)
                    .clipShape(Circle())
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Voice guidance, \(isVoiceEnabled ? "enabled" : "disabled")")
            .accessibilityHint("Double tap to \(isVoiceEnabled ? "disable" : "enable") spoken navigation directions")

            Spacer()

            // End Navigation
            Button(action: onEndNavigation) {
                Text("End")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.red)
                    .cornerRadius(22)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("End navigation")
            .accessibilityHint("Double tap to stop navigating and return to the previous screen")
        }
    }
}

// MARK: - Route Map View (Placeholder)
struct RouteMapView: View {
    let route: Route?
    let userLocation: IndoorLocation?
    let currentStep: Int

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.occcMapBackground

                // Route visualization would go here
                if let route = route {
                    // Draw route path
                    Path { path in
                        guard let firstStep = route.steps.first else { return }
                        path.move(to: CGPoint(
                            x: firstStep.coordinate.x * geometry.size.width / 1000,
                            y: firstStep.coordinate.y * geometry.size.height / 1000
                        ))

                        for step in route.steps {
                            path.addLine(to: CGPoint(
                                x: step.coordinate.x * geometry.size.width / 1000,
                                y: step.coordinate.y * geometry.size.height / 1000
                            ))
                        }
                    }
                    .stroke(Color.occcCoral, lineWidth: 4)

                    // User location dot
                    if let userLocation = userLocation {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 16, height: 16)
                            .position(
                                x: userLocation.coordinate.x * geometry.size.width / 1000,
                                y: userLocation.coordinate.y * geometry.size.height / 1000
                            )
                    }

                    // Destination marker
                    if let lastStep = route.steps.last {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title)
                            .foregroundColor(.red)
                            .position(
                                x: lastStep.coordinate.x * geometry.size.width / 1000,
                                y: lastStep.coordinate.y * geometry.size.height / 1000
                            )
                    }
                }
            }
        }
    }
}

// MARK: - View Model
@MainActor
class NavigationViewModel: ObservableObject {
    @Published var route: Route?
    @Published var currentStepIndex = 0
    @Published var userLocation: IndoorLocation?
    @Published var showAllSteps = false
    @Published var isVoiceEnabled = true
    @Published var routeOptions: RouteOptions = .default
    @Published var isLoading = false

    let destination: POI

    private let calculateRouteUseCase: CalculateRouteUseCase
    private let locationService: LocationServiceProtocol
    private var locationTask: Task<Void, Never>?

    init(
        destination: POI,
        calculateRouteUseCase: CalculateRouteUseCase,
        locationService: LocationServiceProtocol
    ) {
        self.destination = destination
        self.calculateRouteUseCase = calculateRouteUseCase
        self.locationService = locationService
    }

    func startNavigation() async {
        isLoading = true
        defer { isLoading = false }

        // Start location tracking
        locationService.startTracking()

        // Subscribe to location updates
        locationTask = Task {
            for await location in locationService.currentLocation {
                await MainActor.run {
                    self.userLocation = location
                    self.updateCurrentStep()
                }
            }
        }

        // Calculate initial route
        await calculateRoute()
    }

    func stopNavigation() {
        locationService.stopTracking()
        locationTask?.cancel()
    }

    func toggleAccessibleRoute() {
        routeOptions.preferAccessible.toggle()
        routeOptions.avoidStairs = routeOptions.preferAccessible
        routeOptions.avoidEscalators = routeOptions.preferAccessible

        Task {
            await calculateRoute()
        }
    }

    func toggleVoice() {
        isVoiceEnabled.toggle()
    }

    private func calculateRoute() async {
        guard let userLocation = userLocation else {
            // Use default starting point if no user location
            do {
                route = try await calculateRouteUseCase.execute(
                    from: Coordinate(x: 0, y: 0, floor: 0),
                    to: destination,
                    options: routeOptions
                )
            } catch {
                print("Error calculating route: \(error)")
            }
            return
        }

        do {
            route = try await calculateRouteUseCase.execute(
                from: userLocation.coordinate,
                to: destination,
                options: routeOptions
            )
        } catch {
            print("Error calculating route: \(error)")
        }
    }

    private func updateCurrentStep() {
        guard let route = route, let userLocation = userLocation else { return }

        // Find the closest step to the user's current location
        var minDistance = Double.infinity
        var closestStepIndex = currentStepIndex

        for (index, step) in route.steps.enumerated() {
            let distance = sqrt(
                pow(step.coordinate.x - userLocation.coordinate.x, 2) +
                pow(step.coordinate.y - userLocation.coordinate.y, 2)
            )

            if distance < minDistance {
                minDistance = distance
                closestStepIndex = index
            }
        }

        // Only advance forward, never go backward
        if closestStepIndex > currentStepIndex {
            currentStepIndex = closestStepIndex

            // Announce step if voice is enabled
            if isVoiceEnabled {
                announceStep(route.steps[currentStepIndex])
            }
        }
    }

    private func announceStep(_ step: RouteStep) {
        // Text-to-speech implementation
        // AVSpeechSynthesizer would be used here
    }
}

#Preview {
    NavigationActiveView(
        viewModel: NavigationViewModel(
            destination: POI(
                id: "1",
                name: "Chapin Theater",
                roomCode: "W320",
                description: "Main theater venue",
                type: .room,
                location: POILocation(
                    building: .west,
                    floor: .w3,
                    coordinate: Coordinate(x: 500, y: 300, floor: 3)
                ),
                amenities: [],
                isAccessible: true
            ),
            calculateRouteUseCase: CalculateRouteUseCase(
                mapRepository: MockMapRepository(),
                pathfindingService: PathfindingService()
            ),
            locationService: MockLocationService()
        )
    )
}
