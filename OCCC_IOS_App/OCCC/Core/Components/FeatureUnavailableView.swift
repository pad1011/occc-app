import SwiftUI

struct FeatureUnavailableView: View {
    let feature: FeatureUnavailable
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "slash.circle")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundColor(.occcOrange)
                    .accessibilityHidden(true)

                Text(translationManager.t(feature.title))
                    .font(.brandTitleRounded)
                    .multilineTextAlignment(.center)

                Text(translationManager.t(feature.message))
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                Button {
                    dismiss()
                } label: {
                    Text(translationManager.t("Got it"))
                        .font(.brandBodyBold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.occcOrange)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                }
                .accessibilityLabel(translationManager.t("Dismiss"))
            }
            .padding(24)
            .navigationTitle(translationManager.t("Feature Unavailable"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(translationManager.t("Close")) {
                        dismiss()
                    }
                }
            }
        }
    }
}
