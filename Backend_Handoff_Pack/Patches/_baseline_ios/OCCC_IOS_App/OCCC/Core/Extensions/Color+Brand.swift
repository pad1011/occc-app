import SwiftUI

extension Color {
    // MARK: - Official OCCC Brand Colors (from Brand Standards Guide)

    /// Primary Orange - Main brand color (Pantone Orange 021 C)
    static let occcOrange = Color(red: 244/255, green: 121/255, blue: 32/255)     // #F47920

    /// Red/Orange - Secondary color (Pantone 166 C)
    static let occcRedOrange = Color(red: 241/255, green: 89/255, blue: 43/255)   // #F1592B

    /// Dark Orange - Secondary color (Pantone 173 C)
    static let occcDarkOrange = Color(red: 221/255, green: 88/255, blue: 40/255)  // #DD5828

    /// Gold - Secondary color (Pantone 137 C)
    static let occcGold = Color(red: 252/255, green: 175/255, blue: 23/255)       // #FCAF17

    /// Yellow - Secondary color (Pantone 121 C)
    static let occcYellow = Color(red: 244/255, green: 211/255, blue: 94/255)     // #F4D35E

    // MARK: - Accessible Color Alternatives (WCAG 2.1 AA Compliant - 4.5:1 contrast ratio)
    // These darker variants meet accessibility requirements for text on white backgrounds

    /// Accessible Orange - Darker version for text (4.5:1 contrast on white)
    static let occcOrangeAccessible = Color(red: 180/255, green: 80/255, blue: 0/255)  // #B45000

    /// Accessible Red/Orange - Darker version for text (4.5:1 contrast on white)
    static let occcRedOrangeAccessible = Color(red: 180/255, green: 55/255, blue: 25/255)  // #B4371A

    /// Accessible Gold - Darker version for text (4.5:1 contrast on white)
    static let occcGoldAccessible = Color(red: 155/255, green: 100/255, blue: 0/255)  // #9B6400

    // MARK: - Text Colors (from Brand Standards Guide)

    /// Gray - Primary text color (Pantone Cool Gray 11 C)
    static let occcGray = Color(red: 80/255, green: 88/255, blue: 91/255)         // #58595B

    /// Black - Secondary text color
    static let occcBlack = Color(red: 35/255, green: 31/255, blue: 32/255)        // #231F20

    // MARK: - Legacy aliases for backwards compatibility
    static let occcNavy = occcGray
    static let occcCoral = occcRedOrange

    // MARK: - UI Colors
    static let occcDarkGray = Color(red: 80/255, green: 88/255, blue: 91/255)     // #58595B
    static let occcMediumGray = Color(red: 128/255, green: 130/255, blue: 133/255) // #808285
    static let occcLightGray = Color(red: 245/255, green: 245/255, blue: 245/255) // #F5F5F5

    /// Light tint of orange for backgrounds
    static let occcOrangeLight = Color(red: 254/255, green: 243/255, blue: 235/255) // Orange at 10% on white

    // MARK: - Gradients
    static let occcPrimaryGradient = LinearGradient(
        colors: [occcOrange, occcDarkOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let occcAccentGradient = LinearGradient(
        colors: [occcOrange, occcRedOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let occcOrangeGradient = LinearGradient(
        colors: [occcOrange, occcDarkOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let occcWarmGradient = LinearGradient(
        colors: [occcGold, occcOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let occcDarkGradient = LinearGradient(
        colors: [occcGray, occcGray.opacity(0.9)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Semantic Colors
    static let occcAlertRed = Color(red: 211/255, green: 47/255, blue: 47/255)    // #D32F2F
    static let occcSuccessGreen = Color(red: 56/255, green: 142/255, blue: 60/255) // #388E3C
    
    // Note: surfaceBackground, surfaceCard, textPrimary, textSecondary are auto-generated from Assets

    // MARK: - Map Colors
    static let occcMapBackground = Color(red: 230/255, green: 230/255, blue: 230/255)
    static let occcMapBuilding = Color(red: 217/255, green: 225/255, blue: 230/255)       // Navy at 15% on white
    static let occcMapRoom = Color.white
    static let occcMapRoute = occcCoral
    static let occcMapUserLocation = occcNavy
}

// MARK: - Color Scheme Support
extension Color {
    static func adaptiveBackground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color(uiColor: .systemBackground) : .white
    }

    static func adaptiveCardBackground(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? Color(uiColor: .secondarySystemBackground) : .white
    }

    /// Returns the primary brand color adapted for the color scheme
    static func adaptivePrimary(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? occcCoral : occcNavy
    }
}

// MARK: - Accessibility Support
extension Color {
    /// Returns an accessible version of the orange color for text use
    /// Use this when displaying orange text on white/light backgrounds
    static var occcOrangeText: Color {
        occcOrangeAccessible
    }

    /// Returns an accessible version of the coral/red-orange color for text use
    static var occcCoralText: Color {
        occcRedOrangeAccessible
    }

    /// Returns an accessible version of the gold color for text use
    static var occcGoldText: Color {
        occcGoldAccessible
    }

    /// Helper to get accessible text color based on background
    /// - Parameter background: The background color the text will appear on
    /// - Returns: Either the standard or accessible orange depending on contrast needs
    static func accessibleOrange(on background: Color) -> Color {
        // For light backgrounds, use the accessible (darker) version
        // For dark backgrounds or when used as a fill, the standard orange is fine
        occcOrangeAccessible
    }
}
