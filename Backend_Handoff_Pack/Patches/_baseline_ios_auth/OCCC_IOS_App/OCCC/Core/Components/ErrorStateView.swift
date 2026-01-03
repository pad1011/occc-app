import SwiftUI

/// A reusable view for displaying error states with retry functionality
struct ErrorStateView: View {
    let error: DataError
    let retryAction: (() async -> Void)?

    @State private var isRetrying = false
    @EnvironmentObject var translationManager: TranslationManager

    init(error: DataError, retryAction: (() async -> Void)? = nil) {
        self.error = error
        self.retryAction = retryAction
    }

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: error.icon)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(errorTitle)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(errorMessage)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            if error.isRetryable, let retryAction = retryAction {
                Button {
                    Task {
                        isRetrying = true
                        await retryAction()
                        isRetrying = false
                    }
                } label: {
                    HStack(spacing: 8) {
                        if isRetrying {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "arrow.clockwise")
                        }
                        Text(translationManager.t("Try Again"))
                    }
                    .font(.body.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.occcOrange)
                    .cornerRadius(12)
                }
                .disabled(isRetrying)
                .accessibilityLabel(isRetrying ? translationManager.t("Retrying") : translationManager.t("Try Again"))
                .accessibilityHint(translationManager.t("Double tap to retry loading"))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(errorTitle). \(errorMessage)")
    }

    private var errorTitle: String {
        switch error {
        case .network, .offline:
            return translationManager.t("Connection Error")
        case .server, .api:
            return translationManager.t("Server Error")
        case .decoding:
            return translationManager.t("Data Error")
        case .notFound:
            return translationManager.t("Not Found")
        case .unknown:
            return translationManager.t("Something Went Wrong")
        }
    }

    private var errorMessage: String {
        switch error {
        case .network:
            return translationManager.t("Unable to connect. Check your internet connection and try again.")
        case .offline(let hasCachedData):
            return hasCachedData
                ? translationManager.t("You're offline. Showing cached data.")
                : translationManager.t("You're offline. Please connect to the internet.")
        case .server, .api:
            return translationManager.t("The server is having trouble right now. Please try again later.")
        case .decoding:
            return translationManager.t("We couldn't read the data. Please try again.")
        case .notFound:
            return translationManager.t("We couldn't find what you're looking for.")
        case .unknown:
            return translationManager.t("Something went wrong. Please try again.")
        }
    }
}

/// A banner view for showing warnings (e.g., "showing cached data")
struct WarningBanner: View {
    let message: String
    let icon: String
    var dismissAction: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundColor(.orange)
                .accessibilityHidden(true)

            Text(message)
                .font(.caption)
                .foregroundColor(.primary)

            Spacer()

            if let dismissAction = dismissAction {
                Button {
                    dismissAction()
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.secondary)
                }
                .accessibilityLabel("Dismiss warning")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(8)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Warning: \(message)")
    }
}

/// Offline indicator banner
struct OfflineBanner: View {
    @ObservedObject var networkMonitor = NetworkMonitor.shared
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        if !networkMonitor.isConnected {
            HStack(spacing: 8) {
                Image(systemName: "wifi.slash")
                    .font(.caption.weight(.semibold))
                    .accessibilityHidden(true)
                Text(translationManager.t("You're offline"))
                    .font(.caption.weight(.medium))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.gray)
            .cornerRadius(20)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(translationManager.t("You're currently offline. Some features may be unavailable."))
            .accessibilityAddTraits(.isStaticText)
        }
    }
}

/// Empty state view for when there's no data
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.body.weight(.semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.occcOrange)
                        .cornerRadius(12)
                }
                .accessibilityHint("Double tap to \(actionTitle.lowercased())")
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(title). \(message)")
    }
}

#Preview("Error State") {
    ErrorStateView(error: .network(underlying: nil)) {
        try? await Task.sleep(nanoseconds: 1_000_000_000)
    }
    .environmentObject(TranslationManager())
}

#Preview("Warning Banner") {
    WarningBanner(
        message: "Showing cached data. Pull to refresh.",
        icon: "clock.arrow.circlepath"
    )
    .padding()
}

#Preview("Empty State") {
    EmptyStateView(
        icon: "calendar.badge.exclamationmark",
        title: "No Events Found",
        message: "There are no events scheduled for this time period.",
        actionTitle: "Browse All Events"
    ) {
        print("Action tapped")
    }
}
