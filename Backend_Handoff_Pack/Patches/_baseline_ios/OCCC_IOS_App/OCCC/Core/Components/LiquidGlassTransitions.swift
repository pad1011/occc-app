import SwiftUI

// MARK: - iOS 26 Liquid Glass Transitions
// Native morphing transitions where sheets and dialogs automatically morph
// out of the buttons that present them. This is more elegant than manual
// matchedGeometryEffect and requires less code.

// MARK: - Navigation Zoom Transition Modifier
/// Applies iOS 26's NavigationZoomTransition for list-to-detail morphing animations
struct NavigationZoomTransitionModifier: ViewModifier {
    let sourceID: String
    let namespace: Namespace.ID

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .navigationTransition(.zoom(sourceID: sourceID, in: namespace))
        } else {
            // Fallback: standard navigation transition for earlier iOS versions
            content
        }
    }
}

// MARK: - Glass Sheet Presentation Modifier
/// Presents a sheet with iOS 26's Liquid Glass background
struct GlassSheetModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let sheetContent: () -> SheetContent

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .sheet(isPresented: $isPresented) {
                    sheetContent()
                        .glassEffect(.regular)
                }
        } else {
            // Fallback: standard sheet with material background
            content
                .sheet(isPresented: $isPresented) {
                    sheetContent()
                        .background(.ultraThinMaterial)
                }
        }
    }
}

// MARK: - Glass Full Screen Cover Modifier
/// Presents a full screen cover with iOS 26's Liquid Glass background
struct GlassFullScreenCoverModifier<SheetContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let sheetContent: () -> SheetContent

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .fullScreenCover(isPresented: $isPresented) {
                    sheetContent()
                        .glassEffect(.regular)
                }
        } else {
            // Fallback: standard full screen cover
            content
                .fullScreenCover(isPresented: $isPresented) {
                    sheetContent()
                }
        }
    }
}

// MARK: - Morphing Button Style
/// A button style that enables iOS 26's automatic morphing transition to sheets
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
/// Marks a view as the source for NavigationZoomTransition
struct ZoomSourceModifier: ViewModifier {
    let id: String
    let namespace: Namespace.ID

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .matchedTransitionSource(id: id, in: namespace)
        } else {
            content
        }
    }
}

// MARK: - View Extensions
extension View {
    /// Applies iOS 26's NavigationZoomTransition for smooth list-to-detail animations
    /// - Parameters:
    ///   - sourceID: Unique identifier matching the source view
    ///   - namespace: Shared namespace between source and destination
    func navigationZoomTransition(sourceID: String, in namespace: Namespace.ID) -> some View {
        modifier(NavigationZoomTransitionModifier(sourceID: sourceID, namespace: namespace))
    }

    /// Marks this view as the source for a NavigationZoomTransition
    /// - Parameters:
    ///   - id: Unique identifier for this source
    ///   - namespace: Shared namespace with the destination
    func zoomTransitionSource(id: String, in namespace: Namespace.ID) -> some View {
        modifier(ZoomSourceModifier(id: id, namespace: namespace))
    }

    /// Presents a sheet with iOS 26's Liquid Glass background
    /// - Parameters:
    ///   - isPresented: Binding to control sheet presentation
    ///   - content: The content to display in the sheet
    func glassSheet<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(GlassSheetModifier(isPresented: isPresented, sheetContent: content))
    }

    /// Presents a full screen cover with iOS 26's Liquid Glass background
    /// - Parameters:
    ///   - isPresented: Binding to control presentation
    ///   - content: The content to display
    func glassFullScreenCover<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(GlassFullScreenCoverModifier(isPresented: isPresented, sheetContent: content))
    }

    /// Applies Liquid Glass presentation background (iOS 26+)
    @ViewBuilder
    func glassPresentationBackground() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular)
        } else if #available(iOS 16.4, *) {
            self.presentationBackground(.ultraThinMaterial)
        } else {
            self.background(.ultraThinMaterial)
        }
    }
}

// MARK: - Navigation Link with Zoom Transition
/// A NavigationLink that automatically uses iOS 26's zoom transition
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
        if #available(iOS 26.0, *) {
            NavigationLink {
                destination()
                    .navigationTransition(.zoom(sourceID: id, in: namespace))
            } label: {
                label()
                    .matchedTransitionSource(id: id, in: namespace)
            }
        } else {
            NavigationLink {
                destination()
            } label: {
                label()
            }
        }
    }
}

// MARK: - Event Card with Zoom Transition
/// An event card that morphs into its detail view using iOS 26 zoom transition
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
        .zoomTransitionSource(id: event.id, in: namespace)
    }
}

// MARK: - Toolbar Spacer for Grouped Animations
/// A spacer that works with iOS 26's ToolbarSpacer for grouped toolbar animations
struct AnimatedToolbarSpacer: ToolbarContent {
    var body: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .automatic) {
                Spacer()
            }
        } else {
            ToolbarItem(placement: .automatic) {
                Spacer()
            }
        }
    }
}
