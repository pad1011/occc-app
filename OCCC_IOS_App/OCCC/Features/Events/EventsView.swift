import SwiftUI

struct EventsView: View {
    @StateObject var viewModel: EventsViewModel
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var analytics: AnalyticsTracker
    @State private var selectedViewMode: EventViewMode = .list

    var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 0) {
                    // Offline Banner (real-time network status)
                    OfflineBanner()
                        .padding(.horizontal)
                        .padding(.top, 4)

                    if appState.isDemoMode {
                        DemoModeBanner()
                            .padding(.horizontal)
                            .padding(.top, 4)
                    }

                    // Warning Banner (e.g., showing cached data)
                    if viewModel.showWarningBanner {
                        WarningBanner(
                            message: viewModel.warningMessage ?? "",
                            icon: "clock.arrow.circlepath",
                            dismissAction: {
                                viewModel.dismissWarning()
                            }
                        )
                        .padding(.horizontal)
                        .padding(.top, 4)
                    }

                    // View Mode Picker
                    Picker(translationManager.t("View"), selection: $selectedViewMode) {
                        ForEach(EventViewMode.allCases, id: \.self) { mode in
                            Text(translationManager.t(mode.rawValue)).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    // Error State or Content
                    if viewModel.hasError, let error = viewModel.error {
                        ErrorStateView(error: error) {
                            await viewModel.retry()
                        }
                    } else if viewModel.events.isEmpty && !viewModel.isLoading {
                        EmptyStateView(
                            icon: "calendar.badge.exclamationmark",
                            title: translationManager.t("No events found"),
                            message: translationManager.t("There are no events scheduled for this time period."),
                            actionTitle: translationManager.t("Refresh"),
                            action: {
                                Task {
                                    await viewModel.loadEvents()
                                }
                            }
                        )
                    } else {
                        // Content based on view mode
                        switch selectedViewMode {
                        case .grid:
                            EventCalendarGridView(
                                events: viewModel.events,
                                selectedDate: $viewModel.selectedDate,
                                onDateSelect: { date in
                                    viewModel.selectDate(date)
                                }
                            )

                        case .list:
                            EventListView(
                                events: viewModel.filteredEvents,
                                onEventTap: { event in
                                    viewModel.selectedEvent = event
                                }
                            )

                        case .map:
                            EventMapView(events: viewModel.events)
                        }
                    }
                }

                // Loading overlay with skeleton
                if viewModel.isLoading && viewModel.events.isEmpty {
                    ScrollView {
                        VStack(spacing: 16) {
                            SkeletonEventsList(count: 5)
                        }
                        .padding()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground).opacity(0.95))
                }
            }
            .navigationTitle(translationManager.t("Events"))
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $viewModel.searchQuery, prompt: translationManager.t("Search events..."))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        analytics.track(event: .tap(name: "events_filters_open"))
                        viewModel.showFilters = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                    .accessibilityLabel(translationManager.t("Show filters"))
                    .accessibilityHint(translationManager.t("Double tap to refine events"))
                }
            }
            .sheet(isPresented: $viewModel.showFilters) {
                EventFiltersSheet(
                    dateRange: $viewModel.dateRange,
                    selectedCategories: $viewModel.selectedCategories,
                    onApply: {
                        Task {
                            await viewModel.applyFilters()
                        }
                        viewModel.showFilters = false
                    }
                )
            }
            .sheet(item: $viewModel.selectedEvent) { event in
                EventDetailView(event: event)
            }
            .refreshable {
                await viewModel.loadEvents()
            }
            .onSubmit(of: .search) {
                analytics.track(event: .search(query: viewModel.searchQuery))
            }
        }
        .task {
            await viewModel.loadEvents()
        }
    }
}

enum EventViewMode: String, CaseIterable {
    case grid = "Grid"
    case list = "List"
    case map = "Map"
}

// MARK: - Calendar Grid View
struct EventCalendarGridView: View {
    let events: [Event]
    @Binding var selectedDate: Date
    let onDateSelect: (Date) -> Void

    @State private var displayedMonth: Date = Date()
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(spacing: 16) {
            // Month Navigation
            HStack {
                Button {
                    withAnimation {
                        if let newMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayedMonth) {
                            displayedMonth = newMonth
                        }
                    }
                } label: {
                    Image(systemName: "chevron.left")
                }
                .accessibilityLabel(translationManager.t("Previous month"))
                .accessibilityHint(translationManager.t("Double tap to view the previous month"))

                Spacer()

                Text(monthYearString)
                    .font(.headline)

                Spacer()

                Button {
                    withAnimation {
                        if let newMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayedMonth) {
                            displayedMonth = newMonth
                        }
                    }
                } label: {
                    Image(systemName: "chevron.right")
                }
                .accessibilityLabel(translationManager.t("Next month"))
                .accessibilityHint(translationManager.t("Double tap to view the next month"))
            }
            .padding(.horizontal)

            // Day Headers
            HStack {
                ForEach(["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"], id: \.self) { day in
                    Text(day)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal)

            // Calendar Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(daysInMonth, id: \.self) { date in
                    if let date = date {
                        CalendarDayCell(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            hasEvents: hasEvents(on: date)
                        ) {
                            selectedDate = date
                            onDateSelect(date)
                        }
                    } else {
                        Color.clear
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
            .padding(.horizontal)

            // Events for selected date
            Divider()

            Text(selectedDateString)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

            EventListView(
                events: eventsForSelectedDate,
                onEventTap: { _ in }
            )
        }
    }

    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: displayedMonth)
    }

    private var selectedDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: selectedDate)
    }

    private var daysInMonth: [Date?] {
        let calendar = Calendar.current
        guard let interval = calendar.dateInterval(of: .month, for: displayedMonth) else {
            return []
        }
        let firstDay = interval.start

        var days: [Date?] = []

        // Add empty cells for days before the first of the month
        let firstWeekday = calendar.component(.weekday, from: firstDay)
        for _ in 1..<firstWeekday {
            days.append(nil)
        }

        // Add all days in the month
        var currentDate = firstDay
        while currentDate < interval.end {
            days.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }

        return days
    }

    private func hasEvents(on date: Date) -> Bool {
        events.contains { event in
            Calendar.current.isDate(event.startDate, inSameDayAs: date) ||
            (event.startDate <= date && event.endDate >= date)
        }
    }

    private var eventsForSelectedDate: [Event] {
        events.filter { event in
            Calendar.current.isDate(event.startDate, inSameDayAs: selectedDate) ||
            (event.startDate <= selectedDate && event.endDate >= selectedDate)
        }
    }
}

struct CalendarDayCell: View {
    let date: Date
    let isSelected: Bool
    let hasEvents: Bool
    let onTap: () -> Void

    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }

    private var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(dayNumber)
                    .font(.system(size: 16, weight: isSelected || isToday ? .bold : .regular))
                    .foregroundColor(textColor)

                if hasEvents {
                    Circle()
                        .fill(Color.occcCoral)
                        .frame(width: 6, height: 6)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 6, height: 6)
                }
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
            .background(
                Circle()
                    .fill(backgroundColor)
            )
        }
        .buttonStyle(.plain)
    }

    private var textColor: Color {
        if isSelected {
            return .white
        } else if isToday {
            return .occcCoral
        }
        return .primary
    }

    private var backgroundColor: Color {
        if isSelected {
            return .occcCoral
        }
        return .clear
    }
}

// MARK: - Event List View
struct EventListView: View {
    let events: [Event]
    let onEventTap: (Event) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(events) { event in
                    Button {
                        onEventTap(event)
                    } label: {
                        EventRowView(event: event)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
    }
}

struct EventRowView: View {
    let event: Event
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 16) {
            // Event Badge/Image
            ZStack(alignment: .topTrailing) {
                if let imageURL = event.imageURL {
                    CachedAsyncImage(url: imageURL) {
                        Rectangle().fill(Color.occcGray.opacity(0.1))
                    }
                } else {
                    ZStack {
                        Color.occcOrange.opacity(0.1)
                        Image(systemName: "calendar")
                            .font(.title2)
                            .foregroundColor(.occcOrange)
                    }
                }

                // Date Badge Overlay
                VStack(spacing: 0) {
                    Text(event.startDate.formatted(.dateTime.day()))
                        .font(.footnote.weight(.bold))
                    Text(event.startDate.formatted(.dateTime.month(.abbreviated)).uppercased())
                        .font(.caption2.weight(.black))
                }
                .padding(6)
                .background(Color.white)
                .cornerRadius(8)
                .padding(6)
                .shadow(color: Color.black.opacity(0.1), radius: 3)
                .accessibilityHidden(true)
            }
            .frame(width: 85, height: 85)
            .cornerRadius(16)
            .clipped()
            .accessibilityHidden(true)

            // Event Details
            VStack(alignment: .leading, spacing: 6) {
                Text(event.title)
                    .font(.headline)
                    .foregroundColor(.occcGray)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                    Text(event.timeRange)
                        .font(.caption)
                }
                .foregroundColor(.secondary)

                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.caption)
                        .foregroundColor(.occcOrange) // Icons can use standard orange
                    Text(event.location.displayName)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.occcOrangeAccessible) // Small text uses accessible orange
                }
            }
            .accessibilityHidden(true)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.secondary.opacity(0.5))
                .accessibilityHidden(true)
        }
        .padding(12)
        .padding(12)
        .background(.ultraThinMaterial)
        .background(
            LinearGradient(colors: [Color.white.opacity(0.6), Color.white.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .cornerRadius(24)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
        .accessibilityHint(translationManager.t("Double tap to view event details"))
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 5)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.6), lineWidth: 1)
        )
    }

    private var accessibilityDescription: String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short

        let dateString = dateFormatter.string(from: event.startDate)
        return "\(event.title), \(dateString), at \(event.location.displayName)"
    }
}

// MARK: - Event Map View
struct EventMapView: View {
    let events: [Event]
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var translationManager: TranslationManager
    @State private var selectedEvent: Event?

    var body: some View {
        ZStack {
            // Use the interactive Concept3D map
            EventMapWebView()
                .ignoresSafeArea(edges: .bottom)

            // Event List Overlay at bottom
            VStack {
                Spacer()

                // Scrollable event cards at bottom
                VStack(spacing: 0) {
                    // Handle bar
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.4))
                        .frame(width: 40, height: 5)
                        .padding(.top, 8)
                        .padding(.bottom, 12)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(events) { event in
                                EventMapCard(event: event) {
                                    selectedEvent = event
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 16)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 10, y: -5)
                )
            }
        }
        .sheet(item: $selectedEvent) { event in
            EventDetailView(event: event)
        }
    }
}

// MARK: - Event Map Card
struct EventMapCard: View {
    let event: Event
    let onTap: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    // Date badge
                    VStack(spacing: 0) {
                        Text(event.startDate.formatted(.dateTime.day()))
                            .font(.system(size: 16, weight: .bold))
                        Text(event.startDate.formatted(.dateTime.month(.abbreviated)).uppercased())
                            .font(.system(size: 9, weight: .black))
                    }
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        LinearGradient(colors: [.occcOrange, .occcDarkOrange], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .cornerRadius(10)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(event.title)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.occcGray)
                            .lineLimit(1)

                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 10))
                            Text(event.location.displayName)
                                .font(.system(size: 11))
                        }
                        .foregroundColor(.occcOrange)
                    }
                }
            }
            .padding(12)
            .frame(width: 220)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Event Map WebView (Concept3D)
struct EventMapWebView: View {
    @StateObject private var viewModel = Concept3DMapViewModel()
    @State private var isLoading = true

    var body: some View {
        ZStack {
            Concept3DWebView(
                configuration: Concept3DMapConfiguration(
                    showSearch: true,
                    showZoomControls: true,
                    showLayerToggle: false,
                    showDirections: true,
                    hideHeader: true,
                    hideFooter: true
                ),
                isLoading: $isLoading,
                onEvent: { event in
                    viewModel.handleMapEvent(event)
                },
                navigateToLocation: $viewModel.navigateToLocation,
                showDirectionsTo: $viewModel.showDirectionsTo
            )

            if isLoading {
                ZStack {
                    Color.black.opacity(0.2)
                    VStack(spacing: 12) {
                        ProgressView()
                            .scaleEffect(1.2)
                            .tint(.white)
                        Text("Loading Map...")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                    }
                    .padding(24)
                    .background(.ultraThinMaterial)
                    .cornerRadius(16)
                }
            }
        }
    }
}

// MARK: - Event Filters Sheet
struct EventFiltersSheet: View {
    @Binding var dateRange: DateRange
    @Binding var selectedCategories: Set<String>
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        NavigationStack {
            Form {
                Section(translationManager.t("Date Range")) {
                    DatePicker(translationManager.t("Start"), selection: Binding(
                        get: { dateRange.start },
                        set: { dateRange = DateRange(start: $0, end: dateRange.end) }
                    ), displayedComponents: .date)

                    DatePicker(translationManager.t("End"), selection: Binding(
                        get: { dateRange.end },
                        set: { dateRange = DateRange(start: dateRange.start, end: $0) }
                    ), displayedComponents: .date)
                }

                Section(translationManager.t("Quick Select")) {
                    Button(translationManager.t("This Week")) {
                        dateRange = .thisWeek
                    }
                    Button(translationManager.t("This Month")) {
                        dateRange = .thisMonth
                    }
                }
            }
            .navigationTitle(translationManager.t("Filters"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(translationManager.t("Cancel")) {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(translationManager.t("Apply")) {
                        onApply()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Event Detail View
struct EventDetailView: View {
    let event: Event
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var translationManager: TranslationManager
    @ObservedObject private var scheduleStore = ScheduleStore.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Hero Image with immersive gradient
                    ZStack(alignment: .bottom) {
                        Rectangle()
                            .fill(Color.occcGray.opacity(0.1))
                            .frame(height: 280)
                            .overlay {
                                if let imageURL = event.imageURL {
                                    CachedAsyncImage(url: imageURL) {
                                        ProgressView()
                                    }
                                } else {
                                    Image(systemName: "calendar")
                                        .font(.system(size: 60))
                                        .foregroundColor(.occcOrange.opacity(0.2))
                                }
                            }
                            .clipped()
                        
                        LinearGradient(colors: [Color.white, Color.white.opacity(0)], startPoint: .bottom, endPoint: .top)
                            .frame(height: 120)
                            .padding(.top, 160)
                    }
                    .background(Color.white)

                    VStack(alignment: .leading, spacing: 16) {
                        // Title
                        Text(event.title)
                            .font(.title)
                            .fontWeight(.bold)

                        // Date & Time
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundColor(.occcCoral)
                            Text(event.dateRange)
                        }

                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.occcCoral)
                            Text(event.timeRange)
                        }

                        Divider()

                        // Location
                        HStack {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundColor(.occcCoral)

                            VStack(alignment: .leading) {
                                Text(event.location.displayName)
                                    .fontWeight(.medium)
                                if let roomCode = event.location.roomCode {
                                    Text(translationManager.t("Room") + " \(roomCode)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }

                            Spacer()

                            Button {
                                // Open Maps with the event location
                                let query = event.location.displayName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                                if let url = URL(string: "maps://?q=\(query)") {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                Text(translationManager.t("Navigate"))
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(
                                        LinearGradient(colors: [.occcOrange, .occcRedOrange], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .cornerRadius(12)
                                    .shadow(color: .occcOrange.opacity(0.3), radius: 8, y: 4)
                            }
                            .buttonStyle(.plain)
                        }

                        Divider()

                        // Description
                        if let description = event.description {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(translationManager.t("About This Event"))
                                    .font(.headline)

                                Text(description)
                                    .foregroundColor(.secondary)
                            }
                        }

                        // Website Link
                        if let websiteURL = event.websiteURL {
                            Link(destination: websiteURL) {
                                HStack {
                                    Image(systemName: "globe")
                                    Text(translationManager.t("Visit Website"))
                                }
                                .font(.subheadline)
                                .foregroundColor(.occcCoral)
                            }
                        }

                        Divider()

                        // Add to Calendar - Using EventKit integration
                        VStack(alignment: .leading, spacing: 12) {
                            EventSectionHeader(title: translationManager.t("Add to Calendar"))

                            AddToCalendarButton(event: event)
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        // Add to Calendar toolbar button
                        CalendarToolbarButton(event: event)

                        ShareLink(item: event.title) {
                            Image(systemName: "square.and.arrow.up")
                        }

                        Button {
                            scheduleStore.toggle(event: event)
                        } label: {
                            Image(systemName: scheduleStore.isScheduled(event) ? "star.fill" : "star")
                        }
                    }
                }
            }
        }
    }
}

struct CalendarExportButton: View {
    let title: String
    let icon: String

    var body: some View {
        Button {
            // Export to calendar - open appropriate calendar app
            switch title {
            case "iOS":
                // Open iOS Calendar app
                if let url = URL(string: "calshow://") {
                    UIApplication.shared.open(url)
                }
            case "Google":
                // Open Google Calendar
                if let url = URL(string: "https://calendar.google.com") {
                    UIApplication.shared.open(url)
                }
            case "Outlook":
                // Open Outlook Calendar
                if let url = URL(string: "ms-outlook://") {
                    UIApplication.shared.open(url)
                }
            default:
                break
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.caption)
            }
            .foregroundColor(.occcGray)
            .frame(width: 80, height: 70)
            .glassButton(cornerRadius: 16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - View Model
@MainActor
class EventsViewModel: ObservableObject {
    @Published var events: [Event] = []
    @Published var filteredEvents: [Event] = []
    @Published var selectedEvent: Event?
    @Published var selectedDate: Date = Date()
    @Published var searchQuery = "" {
        didSet {
            debounceSearch()
        }
    }
    @Published var dateRange: DateRange = .thisMonth
    @Published var selectedCategories: Set<String> = []
    @Published var showFilters = false
    @Published var isLoading = false
    @Published var error: DataError?
    @Published var warningMessage: String?
    @Published var dataSource: DataResult<[Event]>.DataSource = .network

    private let fetchEventsUseCase: FetchEventsUseCase
    private var searchDebounceTask: Task<Void, Never>?

    init(fetchEventsUseCase: FetchEventsUseCase) {
        self.fetchEventsUseCase = fetchEventsUseCase
    }

    private func debounceSearch() {
        searchDebounceTask?.cancel()
        searchDebounceTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 300_000_000) // 300ms debounce
            guard !Task.isCancelled else { return }
            filterEvents()
        }
    }

    var hasError: Bool {
        error != nil && events.isEmpty
    }

    var showWarningBanner: Bool {
        warningMessage != nil && !events.isEmpty
    }

    func loadEvents() async {
        isLoading = true
        error = nil
        warningMessage = nil

        do {
            events = try await fetchEventsUseCase.execute(dateRange: dateRange)
            filteredEvents = events
            dataSource = .network
        } catch let dataError as DataError {
            // Handle DataError specifically
            if case .offline(let hasCachedData) = dataError, hasCachedData {
                // We have cached data, show it with a warning
                warningMessage = "You're offline. Showing cached data."
            } else {
                error = dataError
            }
        } catch {
            // Handle other errors
            self.error = .unknown(underlying: error)
        }

        isLoading = false
    }

    func retry() async {
        await loadEvents()
    }

    func selectDate(_ date: Date) {
        selectedDate = date
        filterEvents()
    }

    func applyFilters() async {
        await loadEvents()
    }

    func dismissWarning() {
        warningMessage = nil
    }

    private func filterEvents() {
        filteredEvents = events.filter { event in
            if !searchQuery.isEmpty {
                return event.title.localizedCaseInsensitiveContains(searchQuery)
            }
            return true
        }
    }
}

struct EventSectionHeader: View {
    let title: String
    @EnvironmentObject var translationManager: TranslationManager
    
    var body: some View {
        Text(translationManager.t(title))
            .font(.system(size: 14, weight: .black))
            .textCase(.uppercase)
            .foregroundColor(.secondary)
            .padding(.top, 8)
    }
}

// MARK: - Mock Repository
final class MockEventRepository: EventRepositoryProtocol {
    func fetchEvents(dateRange: DateRange, categories: [String]?) async throws -> [Event] { [] }
    func getEvent(id: String) async throws -> Event {
        throw DataError.notFound
    }
    func searchEvents(query: String) async throws -> [Event] { [] }
    func getFeaturedEvents() async throws -> [Event] { [] }
}

#Preview {
    EventsView(viewModel: EventsViewModel(
        fetchEventsUseCase: FetchEventsUseCase(repository: MockEventRepository())
    ))
    .environmentObject(AppState())
    .environmentObject(TranslationManager())
    .environmentObject(AnalyticsTracker.shared)
}
