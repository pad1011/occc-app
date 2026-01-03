import SwiftUI

// MARK: - iOS 26 Liquid Glass Styles
// Updated for iOS 26 native .glassEffect() modifier
// Provides automatic fallback to custom implementations for earlier iOS versions

struct GlassCardStyle: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // iOS 26: Native Liquid Glass
            content
                .glassEffect(.regular)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            // Fallback: Custom glass implementation for iOS 17/18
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
}

struct GlassButtonStyle: ViewModifier {
    let cornerRadius: CGFloat
    let tint: Color?

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // iOS 26: Native Liquid Glass with optional tint
            content
                .background {
                    if let tint = tint {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(tint.opacity(0.18))
                    }
                }
                .glassEffect(.regular)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            // Fallback: Custom glass button for iOS 17/18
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
}

struct GlassCircleBackground: View {
    let size: CGFloat

    var body: some View {
        // Use consistent glass effect for all iOS versions
        // iOS 26's .glassEffect on shapes doesn't work well as ZStack backgrounds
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

// MARK: - iOS 26 Prominent Glass Style (More visible glass)
struct GlassProminentStyle: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // iOS 26: Use regular glass with additional background for prominence
            content
                .background(Color.white.opacity(0.1))
                .glassEffect(.regular)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            // Fallback: Slightly more opaque glass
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
}

// MARK: - iOS 26 Clear Glass Style (Subtle, transparent)
struct GlassClearStyle: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // iOS 26: Use regular glass (clear variant not available)
            content
                .glassEffect(.regular)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            // Fallback: Very subtle glass
            content
                .background(.ultraThinMaterial.opacity(0.5))
                .cornerRadius(cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(Color.white.opacity(0.4), lineWidth: 0.5)
                )
        }
    }
}

// MARK: - iOS 26 Tinted Glass Style (High contrast accessibility)
struct GlassTintedStyle: ViewModifier {
    let cornerRadius: CGFloat
    let tintColor: Color

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // iOS 26: Use regular glass with tint background
            content
                .background(tintColor.opacity(0.15))
                .glassEffect(.regular)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            // Fallback: Tinted glass with higher contrast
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
}

// MARK: - iOS 26 Liquid Glass Card with Tint
struct LiquidGlassCardStyle: ViewModifier {
    let cornerRadius: CGFloat
    let tintColor: Color?

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // iOS 26: Native Liquid Glass with optional tint overlay
            content
                .background {
                    if let tint = tintColor {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(tint.opacity(0.1))
                    }
                }
                .glassEffect(.regular)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            // Fallback: Custom glass with tint gradient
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
}

// MARK: - View Extensions
extension View {
    /// Standard glass card effect - iOS 26 uses native Liquid Glass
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

    /// Liquid Glass card with optional tint color - primary iOS 26 style
    func liquidGlassCard(cornerRadius: CGFloat = 24, tintColor: Color? = nil) -> some View {
        modifier(LiquidGlassCardStyle(cornerRadius: cornerRadius, tintColor: tintColor))
    }
}
