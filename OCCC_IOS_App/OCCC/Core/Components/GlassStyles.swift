import SwiftUI

// MARK: - Glass Styles
// Custom glass styles that avoid SDK-specific APIs.

struct GlassCardStyle: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .background(Color.white.opacity(0.75))
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.6), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 10, y: 6)
    }
}

struct GlassButtonStyle: ViewModifier {
    let cornerRadius: CGFloat
    let tint: Color?

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    if let tint = tint {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(tint.opacity(0.18))
                    }

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.65), Color.white.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.6), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 8, y: 5)
    }
}

struct GlassCircleBackground: View {
    let size: CGFloat

    var body: some View {
        // Use consistent glass styling across supported iOS versions.
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.85), Color.white.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(.ultraThinMaterial)

            Circle()
                .stroke(Color.white.opacity(0.6), lineWidth: 1)
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.08), radius: 8, y: 5)
    }
}

struct SunnyGlassBadge: View {
    let imageName: String
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.occcGold.opacity(0.25))
                .frame(width: size * 1.08, height: size * 1.08)
                .blur(radius: 10)

            GlassCircleBackground(size: size)

            Image(imageName)
                .resizable()
                .scaledToFit()
                .padding(size * 0.16)
                .shadow(color: Color.black.opacity(0.12), radius: 4, y: 2)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Prominent Glass Style (More visible glass)
struct GlassProminentStyle: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(.thinMaterial)
            .background(Color.white.opacity(0.85))
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.7), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 12, y: 6)
    }
}

// MARK: - Clear Glass Style (Subtle, transparent)
struct GlassClearStyle: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial.opacity(0.5))
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
            )
    }
}

// MARK: - Tinted Glass Style (High contrast accessibility)
struct GlassTintedStyle: ViewModifier {
    let cornerRadius: CGFloat
    let tintColor: Color

    func body(content: Content) -> some View {
        content
            .background(.regularMaterial)
            .background(tintColor.opacity(0.2))
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(tintColor.opacity(0.3), lineWidth: 1)
            )
            .shadow(color: tintColor.opacity(0.15), radius: 10, y: 6)
    }
}

// MARK: - Glass Card with Tint
struct LiquidGlassCardStyle: ViewModifier {
    let cornerRadius: CGFloat
    let tintColor: Color?

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial)
            .background(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.5),
                        (tintColor ?? .clear).opacity(0.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(cornerRadius)
            .shadow(color: Color.black.opacity(0.06), radius: 12, x: 0, y: 6)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1)
            )
    }
}

// MARK: - View Extensions
extension View {
    /// Standard glass card effect.
    func glassCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(GlassCardStyle(cornerRadius: cornerRadius))
    }

    /// Glass button effect with optional tint color
    func glassButton(cornerRadius: CGFloat = 16, tint: Color? = nil) -> some View {
        modifier(GlassButtonStyle(cornerRadius: cornerRadius, tint: tint))
    }

    /// Prominent glass effect - more visible, higher contrast
    func glassProminentCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(GlassProminentStyle(cornerRadius: cornerRadius))
    }

    /// Clear glass effect - subtle, minimal visual weight
    func glassClearCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(GlassClearStyle(cornerRadius: cornerRadius))
    }

    /// Tinted glass effect - high contrast for accessibility
    func glassTintedCard(cornerRadius: CGFloat = 20, tint: Color = .blue) -> some View {
        modifier(GlassTintedStyle(cornerRadius: cornerRadius, tintColor: tint))
    }

    /// Glass card with optional tint color.
    func liquidGlassCard(cornerRadius: CGFloat = 24, tintColor: Color? = nil) -> some View {
        modifier(LiquidGlassCardStyle(cornerRadius: cornerRadius, tintColor: tintColor))
    }
}
