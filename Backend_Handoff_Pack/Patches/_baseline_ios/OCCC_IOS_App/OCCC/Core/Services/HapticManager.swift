import UIKit

/// Centralized haptic feedback manager for iOS 26 Liquid Glass interactions.
/// Provides tactile feedback to confirm user taps as controls transform during interaction.
final class HapticManager {
    static let shared = HapticManager()

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notification = UINotificationFeedbackGenerator()
    private let selection = UISelectionFeedbackGenerator()

    private init() {
        // Prepare generators for immediate response
        prepareAll()
    }

    // MARK: - Preparation

    /// Pre-warms all haptic generators for immediate response
    func prepareAll() {
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        notification.prepare()
        selection.prepare()
    }

    // MARK: - Button & Card Taps

    /// Light tap feedback for standard button/card interactions
    func buttonTap() {
        lightImpact.impactOccurred()
        lightImpact.prepare()
    }

    /// Medium tap feedback for more prominent interactions
    func cardTap() {
        mediumImpact.impactOccurred()
        mediumImpact.prepare()
    }

    /// Heavy tap feedback for significant actions
    func heavyTap() {
        heavyImpact.impactOccurred()
        heavyImpact.prepare()
    }

    // MARK: - Selection Changes

    /// Selection feedback for tab changes, picker selections, toggles
    func tabChange() {
        selection.selectionChanged()
        selection.prepare()
    }

    /// Selection feedback for scrolling through options
    func selectionChange() {
        selection.selectionChanged()
        selection.prepare()
    }

    // MARK: - Notifications

    /// Success feedback for completed actions
    func success() {
        notification.notificationOccurred(.success)
        notification.prepare()
    }

    /// Warning feedback for cautionary states
    func warning() {
        notification.notificationOccurred(.warning)
        notification.prepare()
    }

    /// Error feedback for failed actions
    func error() {
        notification.notificationOccurred(.error)
        notification.prepare()
    }

    // MARK: - Intensity Control

    /// Impact with custom intensity (0.0 - 1.0)
    func impact(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium, intensity: CGFloat = 1.0) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }
}

// MARK: - SwiftUI View Extension
import SwiftUI

extension View {
    /// Adds haptic feedback on tap gesture
    func hapticTap(style: HapticStyle = .light, action: @escaping () -> Void) -> some View {
        self.onTapGesture {
            switch style {
            case .light:
                HapticManager.shared.buttonTap()
            case .medium:
                HapticManager.shared.cardTap()
            case .heavy:
                HapticManager.shared.heavyTap()
            case .selection:
                HapticManager.shared.selectionChange()
            }
            action()
        }
    }

    /// Triggers haptic feedback when a value changes
    func hapticOnChange<V: Equatable>(of value: V, style: HapticStyle = .selection) -> some View {
        self.onChange(of: value) { _ in
            switch style {
            case .light:
                HapticManager.shared.buttonTap()
            case .medium:
                HapticManager.shared.cardTap()
            case .heavy:
                HapticManager.shared.heavyTap()
            case .selection:
                HapticManager.shared.selectionChange()
            }
        }
    }
}

enum HapticStyle {
    case light
    case medium
    case heavy
    case selection
}
