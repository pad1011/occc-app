import SwiftUI

// MARK: - Notification Center View
/// Main notification center showing all notifications with Liquid Glass styling
struct NotificationCenterView: View {
    @StateObject private var notificationManager = PushNotificationManager.shared
    @EnvironmentObject var translationManager: TranslationManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color(uiColor: .systemGroupedBackground)
                    .ignoresSafeArea()

                if notificationManager.notificationHistory.isEmpty {
                    EmptyNotificationsView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(notificationManager.notificationHistory) { notification in
                                NotificationCard(notification: notification)
                                    .onTapGesture {
                                        HapticManager.shared.cardTap()
                                        notificationManager.markAsRead(notification.id)
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle(translationManager.t("Notifications"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .fontWeight(.semibold)
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    if !notificationManager.notificationHistory.isEmpty {
                        Menu {
                            Button(role: .destructive) {
                                HapticManager.shared.buttonTap()
                                notificationManager.clearHistory()
                            } label: {
                                Label(translationManager.t("Clear All"), systemImage: "trash")
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Notification Card with Liquid Glass
struct NotificationCard: View {
    let notification: OCCCNotification
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Icon with type-specific color
            ZStack {
                Circle()
                    .fill(notification.type.color.opacity(0.15))
                    .frame(width: 44, height: 44)

                Image(systemName: notification.type.icon)
                    .font(.title3)
                    .foregroundColor(notification.type.color)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(notification.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    Spacer()

                    Text(notification.relativeTime)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                Text(notification.body)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                // Unread indicator
                if !notification.isRead {
                    HStack {
                        Circle()
                            .fill(Color.occcOrange)
                            .frame(width: 8, height: 8)
                        Text(translationManager.t("New"))
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(.occcOrange)
                    }
                }
            }
        }
        .padding(16)
        .modifier(NotificationGlassStyle())
    }
}

// MARK: - Notification Glass Style Modifier
struct NotificationGlassStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.regularMaterial)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.06), radius: 8, y: 4)
    }
}

// MARK: - Empty Notifications View
struct EmptyNotificationsView: View {
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.occcOrange.opacity(0.1))
                    .frame(width: 100, height: 100)

                Image(systemName: "bell.slash")
                    .font(.system(size: 40))
                    .foregroundColor(.occcOrange)
            }

            VStack(spacing: 8) {
                Text(translationManager.t("No Notifications"))
                    .font(.headline)
                    .foregroundColor(.primary)

                Text(translationManager.t("You're all caught up! Check back later for updates about events and the convention center."))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
    }
}

// MARK: - Notification Settings View
struct NotificationSettingsView: View {
    @StateObject private var notificationManager = PushNotificationManager.shared
    @EnvironmentObject var translationManager: TranslationManager
    @State private var localPreferences: NotificationPreferences = .defaults
    @State private var isSaving = false
    @State private var saveError: String?

    var body: some View {
        List {
            // Authorization Status Section
            Section {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(notificationManager.isAuthorized ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
                            .frame(width: 50, height: 50)

                        Image(systemName: notificationManager.isAuthorized ? "bell.badge.fill" : "bell.slash.fill")
                            .font(.title2)
                            .foregroundColor(notificationManager.isAuthorized ? .green : .red)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(notificationManager.isAuthorized ?
                             translationManager.t("Notifications Enabled") :
                             translationManager.t("Notifications Disabled"))
                            .font(.headline)

                        Text(notificationManager.isAuthorized ?
                             translationManager.t("You'll receive updates about events and the convention center.") :
                             translationManager.t("Enable notifications to stay updated."))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()
                }
                .padding(.vertical, 8)

                if !notificationManager.isAuthorized {
                    Button {
                        HapticManager.shared.buttonTap()
                        Task {
                            await notificationManager.requestAuthorization()
                        }
                    } label: {
                        HStack {
                            Spacer()
                            Text(translationManager.t("Enable Notifications"))
                                .fontWeight(.semibold)
                            Spacer()
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 14)
                        .background(Color.occcOrange)
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Notification Types Section
            if notificationManager.isAuthorized {
                Section(header: Text(translationManager.t("Notification Types"))) {
                    NotificationToggleRow(
                        icon: "calendar.badge.clock",
                        iconColor: .blue,
                        title: translationManager.t("Event Reminders"),
                        subtitle: translationManager.t("Get notified before events start"),
                        isOn: binding(for: \.eventReminders)
                    )

                    NotificationToggleRow(
                        icon: "car.fill",
                        iconColor: .green,
                        title: translationManager.t("Parking Alerts"),
                        subtitle: translationManager.t("Updates on parking availability"),
                        isOn: binding(for: \.parkingAlerts)
                    )

                    NotificationToggleRow(
                        icon: "megaphone.fill",
                        iconColor: .occcOrange,
                        title: translationManager.t("Announcements"),
                        subtitle: translationManager.t("General OCCC updates"),
                        isOn: binding(for: \.announcements)
                    )

                    NotificationToggleRow(
                        icon: "exclamationmark.triangle.fill",
                        iconColor: .red,
                        title: translationManager.t("Emergency Alerts"),
                        subtitle: translationManager.t("Critical safety information"),
                        isOn: binding(for: \.emergencyAlerts)
                    )
                    .disabled(true) // Emergency alerts always on
                }

                Section {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                        Text(translationManager.t("Emergency alerts cannot be disabled for your safety."))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                if isSaving {
                    Section {
                        HStack(spacing: 12) {
                            ProgressView()
                            Text(translationManager.t("Saving preferences..."))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                } else if let saveError = saveError {
                    Section {
                        Text(saveError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }

            // System Settings Link
            Section {
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack {
                        Image(systemName: "gear")
                            .foregroundColor(.gray)
                        Text(translationManager.t("Open System Settings"))
                            .foregroundColor(.primary)
                        Spacer()
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle(translationManager.t("Notifications"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            localPreferences = notificationManager.notificationPreferences
            Task {
                await notificationManager.checkAuthorizationStatus()
            }
        }
        .onChange(of: notificationManager.notificationPreferences) { newValue in
            localPreferences = newValue
        }
    }

    private func binding(for keyPath: WritableKeyPath<NotificationPreferences, Bool>) -> Binding<Bool> {
        Binding(
            get: { localPreferences[keyPath: keyPath] },
            set: { newValue in
                localPreferences[keyPath: keyPath] = newValue
                persistPreferences(localPreferences)
            }
        )
    }

    private func persistPreferences(_ preferences: NotificationPreferences) {
        guard notificationManager.isAuthorized else { return }
        var updated = preferences
        updated.emergencyAlerts = true
        localPreferences = updated
        isSaving = true
        saveError = nil
        Task {
            do {
                try await notificationManager.updateNotificationPreferences(updated)
                await MainActor.run {
                    saveError = nil
                    isSaving = false
                }
            } catch {
                await MainActor.run {
                    saveError = translationManager.t("Unable to update preferences. Please try again.")
                    localPreferences = notificationManager.notificationPreferences
                    isSaving = false
                }
            }
        }
    }
}

// MARK: - Notification Toggle Row
struct NotificationToggleRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 36, height: 36)

                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundColor(iconColor)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(.primary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(.occcOrange)
                .onChange(of: isOn) { _ in
                    HapticManager.shared.buttonTap()
                }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Notification Badge View
/// Small badge showing unread notification count
struct NotificationBadge: View {
    let count: Int

    var body: some View {
        if count > 0 {
            ZStack {
                Circle()
                    .fill(Color.red)
                    .frame(width: 18, height: 18)

                Text(count > 99 ? "99+" : "\(count)")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Notification Bell Button
/// Button that opens notification center with badge
struct NotificationBellButton: View {
    @StateObject private var notificationManager = PushNotificationManager.shared
    @State private var showNotifications = false

    var body: some View {
        Button {
            HapticManager.shared.buttonTap()
            showNotifications = true
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "bell.fill")
                    .font(.title3)
                    .foregroundColor(.occcGray)

                if notificationManager.unreadCount > 0 {
                    NotificationBadge(count: notificationManager.unreadCount)
                        .offset(x: 8, y: -8)
                }
            }
        }
        .sheet(isPresented: $showNotifications) {
            NotificationCenterView()
        }
    }
}

// MARK: - In-App Notification Banner
/// Banner that appears at top of screen for foreground notifications
struct InAppNotificationBanner: View {
    let notification: OCCCNotification
    let onDismiss: () -> Void
    let onTap: () -> Void

    @State private var offset: CGFloat = -100
    @State private var opacity: Double = 0

    var body: some View {
        VStack {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(notification.type.color.opacity(0.2))
                        .frame(width: 40, height: 40)

                    Image(systemName: notification.type.icon)
                        .foregroundColor(notification.type.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(notification.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .lineLimit(1)

                    Text(notification.body)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Button {
                    dismissBanner()
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(8)
                        .background(Color.gray.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding(16)
            .modifier(NotificationGlassStyle())
            .padding(.horizontal)
            .offset(y: offset)
            .opacity(opacity)
            .onTapGesture {
                dismissBanner()
                onTap()
            }
            .gesture(
                DragGesture()
                    .onEnded { value in
                        if value.translation.height < -50 {
                            dismissBanner()
                        }
                    }
            )

            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                offset = 0
                opacity = 1
            }

            // Auto-dismiss after 5 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                dismissBanner()
            }
        }
    }

    private func dismissBanner() {
        withAnimation(.easeOut(duration: 0.3)) {
            offset = -100
            opacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            onDismiss()
        }
    }
}

// MARK: - Preview
#Preview {
    NotificationCenterView()
        .environmentObject(TranslationManager())
}

#Preview("Settings") {
    NavigationStack {
        NotificationSettingsView()
            .environmentObject(TranslationManager())
    }
}
