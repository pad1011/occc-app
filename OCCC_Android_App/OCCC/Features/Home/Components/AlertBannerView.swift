import SwiftUI

struct AlertBannerView: View {
    let alert: OCCCAlert
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: alert.type.iconName)
                .font(.title3)
                .foregroundColor(iconColor)

            VStack(alignment: .leading, spacing: 2) {
                Text(alert.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(alert.message)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Button {
                onDismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(backgroundColor)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: 1)
        )
    }

    private var iconColor: Color {
        switch alert.type {
        case .emergency: return .red
        case .warning: return .orange
        case .info: return .blue
        case .maintenance: return .gray
        }
    }

    private var backgroundColor: Color {
        switch alert.type {
        case .emergency: return .red.opacity(0.1)
        case .warning: return .orange.opacity(0.1)
        case .info: return .blue.opacity(0.1)
        case .maintenance: return .gray.opacity(0.1)
        }
    }

    private var borderColor: Color {
        switch alert.type {
        case .emergency: return .red.opacity(0.3)
        case .warning: return .orange.opacity(0.3)
        case .info: return .blue.opacity(0.3)
        case .maintenance: return .gray.opacity(0.3)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        AlertBannerView(
            alert: OCCCAlert(
                id: "1",
                title: "West Entrance Closed",
                message: "Please use North entrance for access today.",
                type: .warning,
                priority: .high,
                createdAt: Date(),
                expiresAt: nil,
                actionURL: nil
            ),
            onDismiss: {}
        )

        AlertBannerView(
            alert: OCCCAlert(
                id: "2",
                title: "Emergency Alert",
                message: "Fire drill in progress. Please proceed to nearest exit.",
                type: .emergency,
                priority: .critical,
                createdAt: Date(),
                expiresAt: nil,
                actionURL: nil
            ),
            onDismiss: {}
        )
    }
    .padding()
}
