import SwiftUI

// MARK: - Glass Transitions
// Standardized transitions that avoid SDK-specific APIs.

// MARK: - Navigation Zoom Transition Modifier
/// Placeholder modifier for future navigation transitions.
struct NavigationZoomTransitionModifier: ViewModifier {
    let sourceID: String
    let namespace: Namespace.ID

    func body(content: Content) -> some View {
        content
    }
}

// MARK: - Glass Sheet Presentation Modifier
/// Presents a sheet with a material background.
struct GlassSheetModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let sheetContent: () -> SheetContent

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $isPresented) {
                sheetContent()
                    .glassPresentationBackground()
            }
    }
}

// MARK: - Glass Full Screen Cover Modifier
/// Presents a full screen cover with a material background.
struct GlassFullScreenCoverModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let sheetContent: () -> SheetContent

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $isPresented) {
                sheetContent()
                    .glassPresentationBackground()
            }
    }
}

// MARK: - Morphing Button Style
/// A button style for subtle press feedback.
struct MorphingButtonStyle: ButtonStyle {
    let cornerRadius: CGFloat

    init(cornerRadius: CGFloat = 16) {
        self.cornerRadius = cornerRadius
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Zoom Source Modifier
/// Marks a view as the source for a future navigation transition.
struct ZoomSourceModifier: ViewModifier {
    let id: String
    let namespace: Namespace.ID

    func body(content: Content) -> some View {
        content
    }
}

// MARK: - View Extensions
extension View {
    /// Placeholder for future navigation transitions.
    func navigationZoomTransition(sourceID: String, in namespace: Namespace.ID) -> some View {
        modifier(NavigationZoomTransitionModifier(sourceID: sourceID, namespace: namespace))
    }

    /// Placeholder for future transition source markers.
    func zoomTransitionSource(id: String, in namespace: Namespace.ID) -> some View {
        modifier(ZoomSourceModifier(id: id, namespace: namespace))
    }

    /// Presents a sheet with a material background.
    func glassSheet<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(GlassSheetModifier(isPresented: isPresented, sheetContent: content))
    }

    /// Presents a full screen cover with a material background.
    func glassFullScreenCover<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(GlassFullScreenCoverModifier(isPresented: isPresented, sheetContent: content))
    }

    /// Applies a material presentation background.
    @ViewBuilder
    func glassPresentationBackground() -> some View {
        if #available(iOS 16.4, *) {
            self.presentationBackground(.ultraThinMaterial)
        } else {
            self.background(.ultraThinMaterial)
        }
    }
}

// MARK: - Navigation Link with Zoom Transition
/// A NavigationLink wrapper with consistent styling hooks.
struct ZoomNavigationLink<Label: View, Destination: View>: View {
    let destination: () -> Destination
    let label: () -> Label
    let id: String
    @Namespace private var namespace

    init(
        id: String = UUID().uuidString,
        @ViewBuilder destination: @escaping () -> Destination,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.id = id
        self.destination = destination
        self.label = label
    }

    var body: some View {
        NavigationLink {
            destination()
        } label: {
            label()
        }
    }
}

// MARK: - Event Card with Zoom Transition
/// An event card with a consistent glass style.
struct ZoomEventCard: View {
    let event: Event
    let namespace: Namespace.ID
    let action: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Date Badge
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
            }
            .padding(16)
            .liquidGlassCard(cornerRadius: 28, tintColor: .occcOrange)
        }
        .buttonStyle(MorphingButtonStyle(cornerRadius: 28))
    }
}

// MARK: - Toolbar Spacer for Grouped Animations
/// A spacer for grouped toolbar layouts.
struct AnimatedToolbarSpacer: ToolbarContent {
    var body: some ToolbarContent {
        ToolbarItem(placement: .automatic) {
            Spacer()
        }
    }
}
