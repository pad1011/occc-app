import SwiftUI
import ARKit
import RealityKit
import Combine

/// AR Navigation view that displays directional arrows in augmented reality
/// to guide users through the convention center using compass-based navigation.
struct ARNavigationView: View {
    @ObservedObject var viewModel: NavigationViewModel
    @EnvironmentObject var translationManager: TranslationManager
    @Environment(\.dismiss) private var dismiss

    @State private var arError: ARNavigationError?
    @State private var showARUnavailableAlert = false

    var body: some View {
        ZStack {
            // AR View
            if ARWorldTrackingConfiguration.isSupported {
                ARNavigationContainer(
                    currentStep: viewModel.currentStepIndex,
                    route: viewModel.route,
                    userHeading: viewModel.userHeading,
                    onError: { error in
                        arError = error
                    }
                )
                .ignoresSafeArea()
            } else {
                // Fallback for devices without AR support
                ARUnavailableFallbackView(
                    currentStep: viewModel.currentStepIndex,
                    route: viewModel.route
                )
            }

            // Navigation Overlay
            VStack {
                // Header with destination info
                ARNavigationHeader(
                    destination: viewModel.destination,
                    route: viewModel.route,
                    onClose: { dismiss() }
                )
                .padding()

                Spacer()

                // Current step instruction
                if let route = viewModel.route,
                   viewModel.currentStepIndex < route.steps.count {
                    ARDirectionCard(
                        step: route.steps[viewModel.currentStepIndex],
                        stepsRemaining: route.steps.count - viewModel.currentStepIndex - 1,
                        distanceRemaining: route.totalDistance
                    )
                    .padding()
                }

                // Bottom controls
                ARNavigationControls(
                    isVoiceEnabled: viewModel.isVoiceEnabled,
                    onVoiceToggle: { viewModel.toggleVoice() },
                    onEndNavigation: { dismiss() },
                    onSwitchToMap: { dismiss() }
                )
                .padding()
            }
        }
        .alert(translationManager.t("AR Not Available"), isPresented: $showARUnavailableAlert) {
            Button(translationManager.t("OK")) { dismiss() }
        } message: {
            Text(translationManager.t("Your device doesn't support AR navigation. Please use the standard map view."))
        }
        .onAppear {
            if !ARWorldTrackingConfiguration.isSupported {
                showARUnavailableAlert = true
            }
        }
    }
}

// MARK: - AR Navigation Error Types
enum ARNavigationError: Error, LocalizedError {
    case cameraAccessDenied
    case trackingFailed
    case sessionInterrupted

    var errorDescription: String? {
        switch self {
        case .cameraAccessDenied:
            return "Camera access is required for AR navigation"
        case .trackingFailed:
            return "AR tracking failed. Please try again in a well-lit area."
        case .sessionInterrupted:
            return "AR session was interrupted"
        }
    }
}

// MARK: - AR Navigation Container (UIViewRepresentable)
struct ARNavigationContainer: UIViewRepresentable {
    let currentStep: Int
    let route: Route?
    let userHeading: Double?
    let onError: (ARNavigationError) -> Void

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        // Configure AR session
        let config = ARWorldTrackingConfiguration()
        config.worldAlignment = .gravityAndHeading
        config.planeDetection = [.horizontal]

        arView.session.delegate = context.coordinator
        arView.session.run(config)

        // Add initial arrow
        context.coordinator.arView = arView
        context.coordinator.updateArrow(for: currentStep, route: route, heading: userHeading)

        return arView
    }

    func updateUIView(_ arView: ARView, context: Context) {
        context.coordinator.updateArrow(for: currentStep, route: route, heading: userHeading)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onError: onError)
    }

    class Coordinator: NSObject, ARSessionDelegate {
        weak var arView: ARView?
        private var arrowAnchor: AnchorEntity?
        let onError: (ARNavigationError) -> Void

        init(onError: @escaping (ARNavigationError) -> Void) {
            self.onError = onError
        }

        @MainActor
        func updateArrow(for stepIndex: Int, route: Route?, heading: Double?) {
            guard let arView = arView, let route = route else { return }
            guard stepIndex < route.steps.count else { return }

            // Remove existing arrow
            if let existingAnchor = arrowAnchor {
                arView.scene.removeAnchor(existingAnchor)
            }

            let step = route.steps[stepIndex]

            // Create arrow pointing in the direction of the step
            let arrow = createArrowEntity(for: step.direction)

            // Position arrow 2 meters in front of camera
            let anchor = AnchorEntity(world: [0, 0, -2])
            anchor.addChild(arrow)

            // Rotate arrow based on direction
            let rotation = rotationForDirection(step.direction, userHeading: heading)
            arrow.transform.rotation = rotation

            arView.scene.addAnchor(anchor)
            arrowAnchor = anchor
        }

        @MainActor
        private func createArrowEntity(for direction: Direction) -> ModelEntity {
            // Create 3D arrow using RealityKit primitives (using box primitives for iOS 16+ compatibility)
            let arrowColor: UIColor

            switch direction {
            case .arrive:
                arrowColor = UIColor(red: 56/255, green: 142/255, blue: 60/255, alpha: 1) // Success green
            case .depart:
                arrowColor = UIColor(red: 244/255, green: 121/255, blue: 32/255, alpha: 1) // OCCC Orange
            default:
                arrowColor = UIColor(red: 244/255, green: 121/255, blue: 32/255, alpha: 1) // OCCC Orange
            }

            var material = SimpleMaterial()
            material.color = .init(tint: arrowColor)

            // Arrow shaft (elongated box to simulate cylinder - works on iOS 16+)
            let shaftMesh = MeshResource.generateBox(size: [0.06, 0.3, 0.06], cornerRadius: 0.02)
            let shaft = ModelEntity(mesh: shaftMesh, materials: [material])

            // Arrow head (pyramid made from box - approximation for iOS 16+)
            // Using a small box rotated to look like an arrowhead
            let headMesh = MeshResource.generateBox(size: [0.15, 0.15, 0.06], cornerRadius: 0.01)
            let head = ModelEntity(mesh: headMesh, materials: [material])
            head.position = [0, 0.225, 0]
            // Rotate 45 degrees to make it look like a diamond/arrow point
            head.transform.rotation = simd_quatf(angle: .pi / 4, axis: [0, 0, 1])

            // Combine into parent entity
            let arrow = ModelEntity()
            arrow.addChild(shaft)
            arrow.addChild(head)

            // Add pulsing animation
            addPulsingAnimation(to: arrow)

            return arrow
        }

        private func rotationForDirection(_ direction: Direction, userHeading: Double?) -> simd_quatf {
            var angle: Float = 0

            switch direction {
            case .straight:
                angle = 0
            case .left:
                angle = .pi / 2
            case .slightLeft:
                angle = .pi / 4
            case .right:
                angle = -.pi / 2
            case .slightRight:
                angle = -.pi / 4
            case .uTurn:
                angle = .pi
            case .arrive, .depart:
                angle = 0
            }

            // Rotate arrow to point in correct direction
            // Arrow is created pointing up (Y axis), rotate to point forward (Z axis)
            let pointForward = simd_quatf(angle: -.pi / 2, axis: [1, 0, 0])
            let directionRotation = simd_quatf(angle: angle, axis: [0, 1, 0])

            return directionRotation * pointForward
        }

        private func addPulsingAnimation(to entity: ModelEntity) {
            // Simple scale animation for visual feedback
            var transform = entity.transform
            transform.scale = [1.1, 1.1, 1.1]

            entity.move(
                to: transform,
                relativeTo: entity.parent,
                duration: 0.5,
                timingFunction: .easeInOut
            )
        }

        // MARK: - ARSessionDelegate
        func session(_ session: ARSession, didFailWithError error: Error) {
            let nsError = error as NSError
            if nsError.domain == "ARKitError" {
                // ARError codes: 100 = unsupportedConfiguration, 101 = sensorUnavailable,
                // 102 = sensorFailed, 103 = cameraUnauthorized, 200 = worldTrackingFailed
                if nsError.code == 103 {
                    onError(.cameraAccessDenied)
                } else {
                    onError(.trackingFailed)
                }
            } else {
                onError(.trackingFailed)
            }
        }

        func sessionWasInterrupted(_ session: ARSession) {
            onError(.sessionInterrupted)
        }

        func sessionInterruptionEnded(_ session: ARSession) {
            // Attempt to resume
            let config = ARWorldTrackingConfiguration()
            config.worldAlignment = .gravityAndHeading
            session.run(config, options: [.resetTracking])
        }
    }
}

// MARK: - AR Navigation Header
struct ARNavigationHeader: View {
    let destination: POI
    let route: Route?
    let onClose: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(translationManager.t("Close AR navigation"))

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(destination.displayTitle)
                    .font(.headline)
                    .foregroundColor(.white)

                if let route = route {
                    Text("\(route.formattedTime) • \(route.formattedDistance)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.black.opacity(0.5))
            .cornerRadius(12)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(translationManager.t("Navigating to \(destination.displayTitle)"))
    }
}

// MARK: - AR Direction Card
struct ARDirectionCard: View {
    let step: RouteStep
    let stepsRemaining: Int
    let distanceRemaining: Double
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: step.iconName)
                    .font(.title)
                    .foregroundColor(.occcOrange)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(step.instruction)
                        .font(.headline)
                        .foregroundColor(.primary)

                    if step.distance > 0 {
                        Text("\(Int(step.distance * 3.28084)) ft")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()
            }

            if stepsRemaining > 0 {
                Text(translationManager.t("\(stepsRemaining) steps remaining"))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(.regularMaterial)
        .cornerRadius(16)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(step.instruction)\(step.distance > 0 ? ", \(Int(step.distance * 3.28084)) feet" : "")")
    }
}

// MARK: - AR Navigation Controls
struct ARNavigationControls: View {
    let isVoiceEnabled: Bool
    let onVoiceToggle: () -> Void
    let onEndNavigation: () -> Void
    let onSwitchToMap: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 16) {
            // Voice Toggle
            Button(action: onVoiceToggle) {
                Image(systemName: isVoiceEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                    .font(.title3)
                    .foregroundColor(isVoiceEnabled ? .white : .primary)
                    .frame(width: 50, height: 50)
                    .background(isVoiceEnabled ? Color.occcOrange : Color.white.opacity(0.9))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(translationManager.t("Voice guidance"))
            .accessibilityValue(isVoiceEnabled ? translationManager.t("On") : translationManager.t("Off"))

            // Switch to Map
            Button(action: onSwitchToMap) {
                Image(systemName: "map")
                    .font(.title3)
                    .foregroundColor(.primary)
                    .frame(width: 50, height: 50)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(translationManager.t("Switch to map view"))

            Spacer()

            // End Navigation
            Button(action: onEndNavigation) {
                Text(translationManager.t("End"))
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.red)
                    .cornerRadius(22)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(translationManager.t("End navigation"))
        }
    }
}

// MARK: - Fallback View for Non-AR Devices
struct ARUnavailableFallbackView: View {
    let currentStep: Int
    let route: Route?
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        ZStack {
            Color.occcGray.opacity(0.1)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "arkit")
                    .font(.system(size: 60))
                    .foregroundColor(.occcOrange)
                    .accessibilityHidden(true)

                Text(translationManager.t("AR Not Available"))
                    .font(.title2.weight(.semibold))

                Text(translationManager.t("Your device doesn't support AR navigation."))
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                // Show compass-based direction
                if let route = route, currentStep < route.steps.count {
                    let step = route.steps[currentStep]

                    VStack(spacing: 16) {
                        Image(systemName: step.iconName)
                            .font(.system(size: 80))
                            .foregroundColor(.occcOrange)

                        Text(step.instruction)
                            .font(.title3.weight(.semibold))

                        if step.distance > 0 {
                            Text("\(Int(step.distance * 3.28084)) ft")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
                }
            }
            .padding()
        }
    }
}

// MARK: - NavigationViewModel Extension for AR
extension NavigationViewModel {
    /// User's compass heading in degrees (0-360)
    var userHeading: Double? {
        // This would be populated from CLLocationManager heading updates
        // For now, return nil and the AR view will use device orientation
        nil
    }
}

#Preview {
    ARNavigationView(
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
    .environmentObject(TranslationManager())
}
