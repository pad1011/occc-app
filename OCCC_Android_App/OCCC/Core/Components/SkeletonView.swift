import SwiftUI

// MARK: - Shimmer Effect Modifier
struct ShimmerModifier: ViewModifier {
    @State private var isAnimating = false
    let duration: Double
    let delay: Double

    init(duration: Double = 1.5, delay: Double = 0) {
        self.duration = duration
        self.delay = delay
    }

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geo in
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(0.4),
                            Color.white.opacity(0)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width * 2)
                    .offset(x: isAnimating ? geo.size.width : -geo.size.width)
                }
            )
            .clipped()
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    withAnimation(
                        .linear(duration: duration)
                        .repeatForever(autoreverses: false)
                    ) {
                        isAnimating = true
                    }
                }
            }
    }
}

extension View {
    /// Adds a shimmer animation effect
    func shimmer(duration: Double = 1.5, delay: Double = 0) -> some View {
        modifier(ShimmerModifier(duration: duration, delay: delay))
    }
}

// MARK: - Base Skeleton Shape
struct SkeletonShape: View {
    let cornerRadius: CGFloat

    init(cornerRadius: CGFloat = 8) {
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color.gray.opacity(0.2))
    }
}

// MARK: - Skeleton Text Line
struct SkeletonText: View {
    let width: CGFloat?
    let height: CGFloat

    init(width: CGFloat? = nil, height: CGFloat = 16) {
        self.width = width
        self.height = height
    }

    var body: some View {
        SkeletonShape(cornerRadius: 4)
            .frame(width: width, height: height)
            .shimmer()
    }
}

// MARK: - Skeleton Circle
struct SkeletonCircle: View {
    let size: CGFloat

    init(size: CGFloat = 40) {
        self.size = size
    }

    var body: some View {
        Circle()
            .fill(Color.gray.opacity(0.2))
            .frame(width: size, height: size)
            .shimmer()
    }
}

// MARK: - Skeleton Event Card (matches BentoEventCard layout)
struct SkeletonEventCard: View {
    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 16) {
            // Date Badge Skeleton
            SkeletonShape(cornerRadius: 16)
                .frame(width: 64, height: 64)
                .shimmer(delay: 0)

            VStack(alignment: .leading, spacing: 8) {
                // Tag line
                SkeletonText(width: 100, height: 10)
                    .shimmer(delay: 0.1)

                // Title
                SkeletonText(width: 180, height: 18)
                    .shimmer(delay: 0.2)

                // Location
                SkeletonText(width: 120, height: 14)
                    .shimmer(delay: 0.3)
            }

            Spacer()

            // Chevron placeholder
            SkeletonShape(cornerRadius: 2)
                .frame(width: 8, height: 14)
                .shimmer(delay: 0.4)
        }
        .padding(16)
        .skeletonGlass(cornerRadius: 28)
    }
}

// MARK: - Skeleton Service Card (matches ServiceFeatureCard layout)
struct SkeletonServiceCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Icon circle
            SkeletonCircle(size: 48)
                .shimmer(delay: 0)

            VStack(alignment: .leading, spacing: 4) {
                // Title
                SkeletonText(width: 100, height: 16)
                    .shimmer(delay: 0.1)

                // Subtitle
                SkeletonText(width: 80, height: 12)
                    .shimmer(delay: 0.2)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .skeletonGlass(cornerRadius: 28)
    }
}

// MARK: - Skeleton Small Card (matches BentoSmallCard layout)
struct SkeletonSmallCard: View {
    var body: some View {
        HStack(spacing: 14) {
            // Icon circle
            SkeletonCircle(size: 40)
                .shimmer(delay: 0)

            // Title
            SkeletonText(width: 120, height: 16)
                .shimmer(delay: 0.1)

            Spacer()

            // Chevron
            SkeletonShape(cornerRadius: 2)
                .frame(width: 6, height: 12)
                .shimmer(delay: 0.2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .skeletonGlass(cornerRadius: 24)
    }
}

// MARK: - Skeleton List Row (matches MoreListRow layout)
struct SkeletonListRow: View {
    var body: some View {
        HStack(spacing: 16) {
            // Icon circle
            SkeletonCircle(size: 36)
                .shimmer(delay: 0)

            // Title
            SkeletonText(width: 140, height: 16)
                .shimmer(delay: 0.1)

            Spacer()

            // Chevron
            SkeletonShape(cornerRadius: 2)
                .frame(width: 6, height: 12)
                .shimmer(delay: 0.2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .skeletonGlass(cornerRadius: 20)
    }
}

// MARK: - Skeleton Map Card (matches BentoMapCard layout)
struct SkeletonMapCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Icon circle
            SkeletonCircle(size: 44)
                .shimmer(delay: 0)

            Spacer()

            // Title
            SkeletonText(width: 100, height: 20)
                .shimmer(delay: 0.1)

            // Subtitle
            SkeletonText(width: 120, height: 14)
                .shimmer(delay: 0.2)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .skeletonGlass(cornerRadius: 28)
    }
}

// MARK: - Skeleton Weather Card (matches BentoWelcomeCard layout)
struct SkeletonWeatherCard: View {
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                // Location
                SkeletonText(width: 80, height: 12)
                    .shimmer(delay: 0)

                // Temperature
                SkeletonText(width: 60, height: 48)
                    .shimmer(delay: 0.1)

                // Condition
                SkeletonText(width: 100, height: 14)
                    .shimmer(delay: 0.2)
            }

            Spacer()

            // Weather icon
            SkeletonCircle(size: 70)
                .shimmer(delay: 0.3)
        }
        .padding(16)
        .skeletonGlass(cornerRadius: 24)
    }
}

// MARK: - Skeleton Search Result
struct SkeletonSearchResult: View {
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            SkeletonCircle(size: 32)
                .shimmer(delay: 0)

            VStack(alignment: .leading, spacing: 4) {
                // Title
                SkeletonText(width: 150, height: 16)
                    .shimmer(delay: 0.1)

                // Subtitle
                SkeletonText(width: 100, height: 12)
                    .shimmer(delay: 0.2)
            }

            Spacer()
        }
        .padding(12)
        .skeletonGlass(cornerRadius: 16)
    }
}

// MARK: - Full Page Loading Skeleton
struct SkeletonLoadingView: View {
    let message: String?

    init(message: String? = nil) {
        self.message = message
    }

    var body: some View {
        VStack(spacing: 16) {
            // Animated loading indicator
            SkeletonCircle(size: 60)
                .shimmer()

            if let message = message {
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .skeletonGlass(cornerRadius: 20)
        .padding(40)
    }
}

// MARK: - Skeleton Glass Effect Modifier
struct SkeletonGlassModifier: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            // iOS 26: Native Liquid Glass for skeleton
            content
                .glassEffect(.clear)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            // Fallback: Subtle glass background
            content
                .background(.ultraThinMaterial.opacity(0.5))
                .background(Color.gray.opacity(0.05))
                .cornerRadius(cornerRadius)
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(Color.white.opacity(0.3), lineWidth: 0.5)
                )
        }
    }
}

extension View {
    /// Applies skeleton-appropriate glass effect
    func skeletonGlass(cornerRadius: CGFloat = 20) -> some View {
        modifier(SkeletonGlassModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Events List Skeleton
struct SkeletonEventsList: View {
    let count: Int

    init(count: Int = 3) {
        self.count = count
    }

    var body: some View {
        VStack(spacing: 16) {
            ForEach(0..<count, id: \.self) { index in
                SkeletonEventCard()
                    .shimmer(delay: Double(index) * 0.1)
            }
        }
    }
}

// MARK: - Services Grid Skeleton
struct SkeletonServicesGrid: View {
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(0..<4, id: \.self) { index in
                SkeletonServiceCard()
                    .shimmer(delay: Double(index) * 0.1)
            }
        }
    }
}

// MARK: - Preview Provider
#Preview("Skeleton Components") {
    ScrollView {
        VStack(spacing: 24) {
            Text("Skeleton Loading Views")
                .font(.title2)
                .fontWeight(.bold)

            Group {
                Text("Event Card").font(.caption).foregroundColor(.secondary)
                SkeletonEventCard()

                Text("Service Card").font(.caption).foregroundColor(.secondary)
                SkeletonServiceCard()

                Text("Small Card").font(.caption).foregroundColor(.secondary)
                SkeletonSmallCard()

                Text("List Row").font(.caption).foregroundColor(.secondary)
                SkeletonListRow()

                Text("Weather Card").font(.caption).foregroundColor(.secondary)
                SkeletonWeatherCard()

                Text("Search Result").font(.caption).foregroundColor(.secondary)
                SkeletonSearchResult()
            }
        }
        .padding()
    }
    .background(Color(uiColor: .systemGroupedBackground))
}
