import SwiftUI

struct SearchView: View {
    @StateObject var viewModel: SearchViewModel
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var analytics: AnalyticsTracker
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)

                    TextField(translationManager.t("Search rooms, places..."), text: $viewModel.searchQuery)
                        .textFieldStyle(.plain)
                        .focused($isSearchFocused)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .onSubmit {
                            Task {
                                analytics.track(event: .search(query: viewModel.searchQuery))
                                await viewModel.search()
                            }
                        }

                    if !viewModel.searchQuery.isEmpty {
                        Button {
                            viewModel.clearSearch()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear search")
                        .accessibilityHint("Double tap to clear your search query")
                    }
                }
                .padding()
                .background(Color.occcLightGray)
                .cornerRadius(10)
                .padding()

                // Content
                if viewModel.searchQuery.isEmpty {
                    // Recent Searches & Categories
                    RecentAndCategoriesView(
                        recentSearches: viewModel.recentSearches,
                        suggestedSearches: appState.isDemoMode ? DemoContent.suggestedSearches : [],
                        onRecentTap: { query in
                            viewModel.searchQuery = query
                            Task {
                                await viewModel.search()
                            }
                        },
                        onSuggestedTap: { query in
                            viewModel.searchQuery = query
                            Task {
                                await viewModel.search()
                            }
                        },
                        onCategoryTap: { category in
                            Task {
                                await viewModel.searchByCategory(category)
                            }
                        }
                    )
                } else if viewModel.isSearching {
                    // Loading with skeleton
                    VStack(spacing: 12) {
                        ForEach(0..<5, id: \.self) { index in
                            SkeletonSearchResult()
                                .shimmer(delay: Double(index) * 0.1)
                        }
                    }
                    .padding(.horizontal)
                } else if let error = viewModel.error {
                    ErrorStateView(error: error) {
                        await viewModel.retry()
                    }
                } else if viewModel.results.isEmpty && !viewModel.searchQuery.isEmpty {
                    // No Results
                    NoResultsView(query: viewModel.searchQuery)
                } else {
                    // Search Results
                    SearchResultsListView(
                        results: viewModel.results,
                        onResultTap: { poi in
                            viewModel.selectedPOI = poi
                        }
                    )
                }
            }
            .navigationTitle(translationManager.t("Search"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(translationManager.t("Cancel")) {
                        dismiss()
                    }
                }
            }
            .sheet(item: $viewModel.selectedPOI) { poi in
                POIDetailSheet(poi: poi) {
                    viewModel.selectedPOI = nil
                    // Start navigation
                }
                .presentationDetents([.medium])
            }
        }
        .onAppear {
            isSearchFocused = true
            analytics.track(event: .screenView(name: "search"))
        }
    }
}

// MARK: - Recent Searches and Categories
struct RecentAndCategoriesView: View {
    let recentSearches: [String]
    let suggestedSearches: [String]
    let onRecentTap: (String) -> Void
    let onSuggestedTap: (String) -> Void
    let onCategoryTap: (POICategory) -> Void
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Recent Searches
                if !recentSearches.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(translationManager.t("Recent Searches"))
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(recentSearches, id: \.self) { query in
                            Button {
                                onRecentTap(query)
                            } label: {
                                HStack {
                                    Image(systemName: "clock")
                                        .foregroundColor(.secondary)
                                    Text(query)
                                        .foregroundColor(.primary)
                                    Spacer()
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 8)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Recent search: \(query)")
                            .accessibilityHint("Double tap to search again")
                        }
                    }
                }

                Divider()
                    .padding(.horizontal)

                if !suggestedSearches.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(translationManager.t("Suggested Searches"))
                            .font(.headline)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(suggestedSearches, id: \.self) { suggestion in
                                    SuggestedSearchChip(text: translationManager.t(suggestion)) {
                                        onSuggestedTap(suggestion)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    Divider()
                        .padding(.horizontal)
                }

                // Browse by Category
                VStack(alignment: .leading, spacing: 12) {
                    Text(translationManager.t("Browse by Category"))
                        .font(.headline)
                        .padding(.horizontal)

                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(POICategory.allCases, id: \.self) { category in
                            CategoryButton(category: category) {
                                onCategoryTap(category)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }
}

struct CategoryButton: View {
    let category: POICategory
    let action: () -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: category.iconName)
                    .foregroundColor(.occcCoral)
                Text(translationManager.t(category.rawValue))
                    .font(.subheadline)
                    .foregroundColor(.primary)
                Spacer()
            }
            .padding()
            .glassButton(cornerRadius: 14)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(translationManager.t("Browse") + " " + translationManager.t(category.rawValue))
        .accessibilityHint(translationManager.t("Double tap to search for") + " " + translationManager.t(category.rawValue))
    }
}

struct SuggestedSearchChip: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.caption.weight(.semibold))
                .foregroundColor(.occcOrange)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .glassButton(cornerRadius: 16)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityHint("Double tap to search")
    }
}

// MARK: - No Results View
struct NoResultsView: View {
    let query: String
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(.secondary)

            Text(translationManager.t("No results for") + " \"\(query)\"")
                .font(.headline)

            Text(translationManager.t("Try searching for a room name, room code, or point of interest"))
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }
}

// MARK: - Search Results List
struct SearchResultsListView: View {
    let results: [POI]
    let onResultTap: (POI) -> Void
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        List {
            ForEach(results) { poi in
                Button {
                    onResultTap(poi)
                } label: {
                    SearchResultRow(poi: poi)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(accessibilityLabel(for: poi))
                .accessibilityHint("Double tap to view details and get directions")
            }
        }
        .listStyle(.plain)
    }

    private func accessibilityLabel(for poi: POI) -> String {
        let roomLabel = poi.roomCode.map { ", \(translationManager.t("Room")) \($0)" } ?? ""
        return "\(poi.name)\(roomLabel), \(poi.location.floor.displayName)"
    }
}

struct SearchResultRow: View {
    let poi: POI
    @State private var isFavorite: Bool = false
    @EnvironmentObject var translationManager: TranslationManager

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: poi.type.iconName)
                .font(.title3)
                .foregroundColor(.occcCoral)
                .frame(width: 40, height: 40)
                .background(Color.occcCoral.opacity(0.1))
                .clipShape(Circle())

            // Details
            VStack(alignment: .leading, spacing: 2) {
                Text(poi.name)
                    .font(.headline)

                HStack {
                    if let roomCode = poi.roomCode {
                        Text(translationManager.t("Room") + " \(roomCode)")
                    }
                    Text("•")
                    Text(poi.location.floor.displayName)
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }

            Spacer()

            // Actions
            HStack(spacing: 16) {
                Button {
                    toggleFavorite()
                } label: {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .foregroundColor(isFavorite ? .occcOrange : .secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
                .accessibilityHint("Double tap to \(isFavorite ? "remove from" : "save to") your favorites")

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 4)
        .onAppear {
            loadFavoriteStatus()
        }
    }

    private func loadFavoriteStatus() {
        let favorites = Set(UserDefaults.standard.array(forKey: "favorites") as? [String] ?? [])
        isFavorite = favorites.contains(poi.id)
    }

    private func toggleFavorite() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        var favorites = Set(UserDefaults.standard.array(forKey: "favorites") as? [String] ?? [])

        if isFavorite {
            favorites.remove(poi.id)
        } else {
            favorites.insert(poi.id)
        }

        UserDefaults.standard.set(Array(favorites), forKey: "favorites")
        withAnimation(.spring(response: 0.3)) {
            isFavorite.toggle()
        }
    }
}

// MARK: - View Model
@MainActor
class SearchViewModel: ObservableObject {
    @Published var searchQuery = ""
    @Published var results: [POI] = []
    @Published var recentSearches: [String] = []
    @Published var selectedPOI: POI?
    @Published var isSearching = false
    @Published var error: DataError?

    private let searchPOIUseCase: SearchPOIUseCase

    init(searchPOIUseCase: SearchPOIUseCase) {
        self.searchPOIUseCase = searchPOIUseCase
        loadRecentSearches()
    }

    func search() async {
        guard !searchQuery.isEmpty else {
            results = []
            return
        }

        isSearching = true
        error = nil
        defer { isSearching = false }

        do {
            results = try await searchPOIUseCase.execute(query: searchQuery)
            saveRecentSearch(searchQuery)
        } catch {
            self.error = mapError(error)
            results = []
        }
    }

    func searchByCategory(_ category: POICategory) async {
        isSearching = true
        error = nil
        defer { isSearching = false }

        do {
            results = try await searchPOIUseCase.getByCategory(category)
        } catch {
            self.error = mapError(error)
            results = []
        }
    }

    func clearSearch() {
        searchQuery = ""
        results = []
        error = nil
    }

    func retry() async {
        await search()
    }

    private func loadRecentSearches() {
        recentSearches = UserDefaults.standard.stringArray(forKey: "recentSearches") ?? []
    }

    private func saveRecentSearch(_ query: String) {
        var searches = recentSearches
        searches.removeAll { $0 == query }
        searches.insert(query, at: 0)
        if searches.count > 5 {
            searches = Array(searches.prefix(5))
        }
        recentSearches = searches
        UserDefaults.standard.set(searches, forKey: "recentSearches")
    }

    private func mapError(_ error: Error) -> DataError {
        if let dataError = error as? DataError {
            return dataError
        }
        return DataError.unknown(underlying: error)
    }
}

#Preview {
    SearchView(viewModel: SearchViewModel(
        searchPOIUseCase: SearchPOIUseCase(repository: MockPOIRepository())
    ))
    .environmentObject(AppState())
    .environmentObject(TranslationManager())
    .environmentObject(AnalyticsTracker.shared)
}
