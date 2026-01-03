import SwiftUI

extension Font {
    // MARK: - Brand Typography (Dynamic Type Compatible)
    // These fonts automatically scale with user's accessibility settings
    // Reference: https://developer.apple.com/design/human-interface-guidelines/typography

    /// Extra large title (~96pt equivalent) - for hero displays like weather temperature
    static let brandDisplayLarge: Font = .system(.largeTitle, design: .rounded, weight: .bold)

    /// Large title (~34pt equivalent) - for major section headers
    static let brandTitle: Font = .largeTitle.weight(.bold)

    /// Title 2 (~28pt equivalent) - for prominent content headers
    static let brandTitle2: Font = .title.weight(.bold)

    /// Title 3 (~24pt equivalent) - for section titles
    static let brandHeadline: Font = .title2.weight(.semibold)

    /// Headline (~20pt equivalent) - for card headers
    static let brandCardTitle: Font = .title3.weight(.bold)

    /// Subheadline (~18pt equivalent) - for secondary titles
    static let brandSubheadline: Font = .headline.weight(.medium)

    /// Body (~16-17pt equivalent) - for general content
    static let brandBody: Font = .body

    /// Body with semibold weight
    static let brandBodySemibold: Font = .body.weight(.semibold)

    /// Body with bold weight
    static let brandBodyBold: Font = .body.weight(.bold)

    /// Callout (~14-15pt equivalent) - for auxiliary information
    static let brandCaption: Font = .callout

    /// Callout with semibold weight
    static let brandCaptionSemibold: Font = .callout.weight(.semibold)

    /// Footnote (~13pt equivalent) - for secondary labels
    static let brandFootnote: Font = .footnote

    /// Footnote with semibold weight
    static let brandFootnoteSemibold: Font = .footnote.weight(.semibold)

    /// Caption (~12pt equivalent) - for timestamps or metadata
    static let brandSmallCaption: Font = .caption.weight(.medium)

    /// Caption 2 (~10-11pt equivalent) - for smallest text elements
    static let brandMicroCaption: Font = .caption2.weight(.medium)

    // MARK: - Rounded Design Variants
    // For decorative/display text that benefits from rounded corners

    /// Rounded title for headers with playful design
    static let brandTitleRounded: Font = .system(.title2, design: .rounded, weight: .bold)

    /// Rounded headline for cards
    static let brandHeadlineRounded: Font = .system(.title3, design: .rounded, weight: .bold)

    /// Rounded body for buttons and labels
    static let brandBodyRounded: Font = .system(.body, design: .rounded, weight: .bold)

    /// Rounded caption
    static let brandCaptionRounded: Font = .system(.callout, design: .rounded, weight: .bold)

    /// Rounded small caption
    static let brandSmallCaptionRounded: Font = .system(.caption, design: .rounded, weight: .bold)

    // MARK: - Icon/Symbol Fonts
    // For SF Symbols and icon-adjacent text

    /// Large icon size (~48pt equivalent)
    static let brandIconLarge: Font = .system(.largeTitle)

    /// Medium icon size (~28-30pt equivalent)
    static let brandIconMedium: Font = .system(.title)

    /// Small icon size (~20-24pt equivalent)
    static let brandIconSmall: Font = .system(.title3)

    // MARK: - Custom Styles

    /// Creates a custom font that respects Dynamic Type scaling
    /// - Parameters:
    ///   - style: The base text style to scale from
    ///   - design: The font design (default, rounded, serif, monospaced)
    ///   - weight: The font weight
    /// - Returns: A scalable font based on the specified text style
    static func brand(
        _ style: Font.TextStyle,
        design: Font.Design = .default,
        weight: Font.Weight = .regular
    ) -> Font {
        return Font.system(style, design: design, weight: weight)
    }
}
