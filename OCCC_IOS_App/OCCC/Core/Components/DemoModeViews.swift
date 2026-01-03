import SwiftUI

struct DemoModeBadge: View {
    var body: some View {
        Text(AppConfig.demoBadgeText)
            .font(.caption2.weight(.bold))
            .foregroundColor(.occcOrange)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.occcOrange.opacity(0.12))
            .cornerRadius(8)
            .accessibilityLabel("Demo mode")
    }
}

struct DemoModeBanner: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.caption.weight(.semibold))
                .accessibilityHidden(true)
            Text(translationManager.t(AppConfig.demoBannerText))
                .font(.caption.weight(.semibold))
        }
        .foregroundColor(.occcOrange)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.occcOrange.opacity(0.12))
        .cornerRadius(12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Demo data")
    }
}
