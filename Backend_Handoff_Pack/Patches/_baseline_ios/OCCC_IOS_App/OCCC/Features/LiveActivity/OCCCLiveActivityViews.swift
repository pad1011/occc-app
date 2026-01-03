import SwiftUI
import WidgetKit
import ActivityKit

// MARK: - Event Live Activity Views

/// Lock Screen view for Event Live Activity
@available(iOS 16.2, *)
struct EventLiveActivityLockScreenView: View {
    let context: ActivityViewContext<OCCCEventActivityAttributes>

    var body: some View {
        HStack(spacing: 16) {
            // Event icon with status indicator
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: context.attributes.eventIcon)
                    .font(.system(size: 24))
                    .foregroundColor(statusColor)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.eventTitle)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .lineLimit(1)

                Text(context.attributes.eventLocation)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack(spacing: 8) {
                    Image(systemName: statusIcon)
                        .font(.caption)
                    Text(statusText)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundColor(statusColor)
            }

            Spacer()

            // Time remaining or progress
            VStack(alignment: .trailing, spacing: 4) {
                if context.state.eventStatus == .inProgress {
                    Text(context.attributes.endTime, style: .timer)
                        .font(.title2)
                        .fontWeight(.bold)
                        .monospacedDigit()
                    Text("remaining")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                } else if context.state.eventStatus == .upcoming {
                    Text(context.attributes.startTime, style: .relative)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("until start")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
    }

    private var statusColor: Color {
        switch context.state.eventStatus {
        case .upcoming: return .blue
        case .inProgress: return .green
        case .breakTime: return .orange
        case .ending: return .red
        case .ended: return .gray
        }
    }

    private var statusIcon: String {
        switch context.state.eventStatus {
        case .upcoming: return "clock"
        case .inProgress: return "play.circle.fill"
        case .breakTime: return "pause.circle.fill"
        case .ending: return "exclamationmark.circle.fill"
        case .ended: return "checkmark.circle.fill"
        }
    }

    private var statusText: String {
        switch context.state.eventStatus {
        case .upcoming: return "Starting Soon"
        case .inProgress: return "In Progress"
        case .breakTime: return "On Break"
        case .ending: return "Ending Soon"
        case .ended: return "Ended"
        }
    }
}

/// Dynamic Island compact leading view
@available(iOS 16.2, *)
struct EventDynamicIslandLeadingView: View {
    let context: ActivityViewContext<OCCCEventActivityAttributes>

    var body: some View {
        Image(systemName: context.attributes.eventIcon)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(.orange)
    }
}

/// Dynamic Island compact trailing view
@available(iOS 16.2, *)
struct EventDynamicIslandTrailingView: View {
    let context: ActivityViewContext<OCCCEventActivityAttributes>

    var body: some View {
        if context.state.eventStatus == .inProgress {
            Text(context.attributes.endTime, style: .timer)
                .font(.system(size: 14, weight: .semibold))
                .monospacedDigit()
                .foregroundColor(.white)
        } else {
            Text(context.attributes.startTime, style: .time)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
        }
    }
}

/// Dynamic Island expanded view
@available(iOS 16.2, *)
struct EventDynamicIslandExpandedView: View {
    let context: ActivityViewContext<OCCCEventActivityAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            HStack {
                Image(systemName: context.attributes.eventIcon)
                    .font(.title3)
                    .foregroundColor(.orange)

                Text(context.attributes.eventTitle)
                    .font(.headline)
                    .lineLimit(1)

                Spacer()

                if context.state.eventStatus == .inProgress {
                    LiveIndicator()
                }
            }

            Divider()
                .background(Color.white.opacity(0.2))

            // Event details
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Label(context.attributes.eventLocation, systemImage: "mappin.circle.fill")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    if let nextSession = context.state.nextSessionTitle {
                        Label(nextSession, systemImage: "arrow.right.circle")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }

                Spacer()

                // Time info
                VStack(alignment: .trailing, spacing: 4) {
                    if context.state.eventStatus == .inProgress {
                        Text(context.attributes.endTime, style: .timer)
                            .font(.title2)
                            .fontWeight(.bold)
                            .monospacedDigit()
                    }

                    Text("\(context.attributes.startTime.formatted(.dateTime.hour().minute())) - \(context.attributes.endTime.formatted(.dateTime.hour().minute()))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
    }
}

// MARK: - Navigation Live Activity Views

/// Lock Screen view for Navigation Live Activity
@available(iOS 16.2, *)
struct NavigationLiveActivityLockScreenView: View {
    let context: ActivityViewContext<OCCCNavigationActivityAttributes>

    var body: some View {
        VStack(spacing: 12) {
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.blue)
                        .frame(width: geometry.size.width * context.state.progressPercentage, height: 8)
                }
            }
            .frame(height: 8)

            HStack(spacing: 16) {
                // Destination icon
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.2))
                        .frame(width: 44, height: 44)

                    Image(systemName: context.attributes.destinationIcon)
                        .font(.system(size: 20))
                        .foregroundColor(.blue)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(context.state.currentStep)
                        .font(.headline)
                        .lineLimit(2)

                    if let nextStep = context.state.nextStep {
                        Text("Then: \(nextStep)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(context.state.distanceRemaining)
                        .font(.title3)
                        .fontWeight(.bold)

                    Text(context.state.estimatedArrival, style: .time)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
    }
}

/// Dynamic Island compact view for navigation
@available(iOS 16.2, *)
struct NavigationDynamicIslandCompactView: View {
    let context: ActivityViewContext<OCCCNavigationActivityAttributes>

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "arrow.turn.up.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.blue)

            Text(context.state.distanceRemaining)
                .font(.system(size: 12, weight: .semibold))
                .monospacedDigit()
        }
    }
}

// MARK: - Parking Live Activity Views

/// Lock Screen view for Parking Live Activity
@available(iOS 16.2, *)
struct ParkingLiveActivityLockScreenView: View {
    let context: ActivityViewContext<OCCCParkingActivityAttributes>

    var body: some View {
        HStack(spacing: 16) {
            // Car icon
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.2))
                    .frame(width: 50, height: 50)

                Image(systemName: "car.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.orange)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.lotName)
                    .font(.headline)

                Text(context.attributes.vehicleLocation)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                HStack(spacing: 4) {
                    Circle()
                        .fill(lotStatusColor)
                        .frame(width: 8, height: 8)
                    Text(lotStatusText)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("$\(context.state.estimatedCost, specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)

                Text(context.attributes.entryTime, style: .timer)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }
        }
        .padding()
    }

    private var lotStatusColor: Color {
        switch context.state.lotStatus {
        case .available: return .green
        case .filling: return .yellow
        case .full: return .red
        }
    }

    private var lotStatusText: String {
        switch context.state.lotStatus {
        case .available: return "Spaces Available"
        case .filling: return "Filling Up"
        case .full: return "Lot Full"
        }
    }
}

// MARK: - Helper Views

/// Animated "LIVE" indicator
struct LiveIndicator: View {
    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Color.red)
                .frame(width: 6, height: 6)
                .opacity(isAnimating ? 1.0 : 0.3)

            Text("LIVE")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(.red)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.red.opacity(0.15))
        .cornerRadius(8)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }
}

// MARK: - Preview Helpers

#if DEBUG
@available(iOS 16.1, *)
extension OCCCEventActivityAttributes {
    static var preview: OCCCEventActivityAttributes {
        OCCCEventActivityAttributes(
            eventId: "preview-1",
            eventTitle: "MegaCon Orlando 2025",
            eventLocation: "West Hall A",
            startTime: Date(),
            endTime: Date().addingTimeInterval(3600 * 8),
            eventIcon: "star.fill"
        )
    }
}

@available(iOS 16.1, *)
extension OCCCEventActivityAttributes.ContentState {
    static var previewInProgress: OCCCEventActivityAttributes.ContentState {
        OCCCEventActivityAttributes.ContentState(
            eventStatus: .inProgress,
            currentLocation: "West Hall A",
            nextSessionTitle: "Panel: Comic Art Masters",
            nextSessionTime: Date().addingTimeInterval(1800),
            attendeeCount: 15000
        )
    }
}
#endif
