import SwiftUI

// MARK: - ViewModel
@MainActor
class WeatherViewModel: ObservableObject {
    @Published var currentTemp: Int = 72
    @Published var highTemp: Int = 82
    @Published var lowTemp: Int = 68
    @Published var condition: String = "Clear Skies"
    @Published var forecast: [DailyForecast] = []
    @Published var currentDetails: WeatherDetails?
    @Published var isLoading = false
    @Published var error: DataError?

    private let repository: WeatherRepositoryProtocol

    init(repository: WeatherRepositoryProtocol = WeatherRepository()) {
        self.repository = repository
    }
    
    func loadWeather() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        if !FeatureFlags.isEnabled(.weather) {
            forecast = []
            currentDetails = nil
            return
        }

        if AppConfig.isDemoMode {
            let snapshot = DemoContent.weatherSnapshot
            currentTemp = snapshot.currentTemp
            highTemp = snapshot.highTemp
            lowTemp = snapshot.lowTemp
            condition = snapshot.condition
            forecast = snapshot.forecast
            currentDetails = snapshot.details
            return
        }

        guard AppEnvironment.liveDataEnabled else {
            error = .offline(cachedData: false)
            forecast = []
            currentDetails = nil
            return
        }

        do {
            let response = try await repository.fetchWeather()
            currentTemp = response.currentTemp
            highTemp = response.highTemp
            lowTemp = response.lowTemp
            condition = response.condition
            currentDetails = WeatherDetails(
                humidity: response.details.humidity,
                windSpeed: response.details.windSpeed,
                feelsLike: response.details.feelsLike,
                uvIndex: response.details.uvIndex
            )
            forecast = response.forecast.map { item in
                DailyForecast(
                    date: item.date,
                    highTemp: item.highTemp,
                    lowTemp: item.lowTemp,
                    condition: item.condition,
                    iconName: item.iconName
                )
            }
        } catch {
            if let apiError = error as? APIError {
                self.error = DataError.from(apiError)
            } else {
                self.error = .unknown(underlying: error)
            }
            forecast = []
            currentDetails = nil
        }
    }
}

// MARK: - Views
struct WeatherDetailView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @EnvironmentObject var translationManager: TranslationManager
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var analytics: AnalyticsTracker
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Gradient
                LinearGradient(colors: [Color.blue.opacity(0.3), Color.occcOrange.opacity(0.1), Color.white], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 32) {
                        if appState.isDemoMode {
                            DemoModeBanner()
                        }

                        if let error = viewModel.error {
                            ErrorStateView(error: error, retryAction: {
                                await viewModel.loadWeather()
                            })
                        } else {
                        // Current Weather Hero
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.occcGold.opacity(0.15))
                                    .frame(width: 140, height: 140)
                                    .blur(radius: 20)

                                Image(systemName: "sun.max.fill")
                                    .font(.system(size: 80))
                                    .symbolRenderingMode(.multicolor)
                                    .shadow(color: .occcGold.opacity(0.5), radius: 20)
                            }
                            
                            VStack(spacing: 4) {
                                Text("\(viewModel.currentTemp)°")
                                    .font(.system(size: 96, weight: .bold, design: .rounded))
                                    .foregroundColor(.occcGray)
                                
                                Text(translationManager.t(viewModel.condition))
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.occcGray.opacity(0.8))
                                
                                HStack(spacing: 12) {
                                    Label("H: \(viewModel.highTemp)°", systemImage: "arrow.up")
                                    Label("L: \(viewModel.lowTemp)°", systemImage: "arrow.down")
                                }
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.occcGray.opacity(0.6))
                            }
                        }
                        .padding(.top, 40)
                    
                    // Detailed Stats Grid
                    if let details = viewModel.currentDetails {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            WeatherStatCard(title: translationManager.t("FEELS LIKE"), value: "\(details.feelsLike)°", icon: "thermometer")
                            WeatherStatCard(title: translationManager.t("HUMIDITY"), value: "\(details.humidity)%", icon: "humidity")
                            WeatherStatCard(title: translationManager.t("WIND"), value: "\(details.windSpeed) mph", icon: "wind")
                            WeatherStatCard(title: translationManager.t("UV INDEX"), value: "\(details.uvIndex)", icon: "sun.min")
                        }
                        .padding(.horizontal)
                    }
                    
                        // 7-Day Forecast
                        VStack(alignment: .leading, spacing: 20) {
                            Text(translationManager.t("7-Day Forecast"))
                                .font(.title3)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            VStack(spacing: 16) {
                                ForEach(viewModel.forecast) { day in
                                    HStack {
                                        Text(day.date.formatted(.dateTime.weekday(.abbreviated)))
                                            .font(.headline)
                                            .frame(width: 50, alignment: .leading)
                                        
                                        Image(systemName: day.iconName)
                                            .font(.title3)
                                            .symbolRenderingMode(.multicolor)
                                            .frame(width: 40)
                                        
                                        Spacer()
                                        
                                        HStack(spacing: 12) {
                                            Text("\(day.lowTemp)°")
                                                .foregroundColor(.secondary)
                                            
                                            // Temperature Bar
                                            ZStack(alignment: .leading) {
                                                Capsule()
                                                    .fill(Color.occcGray.opacity(0.1))
                                                    .frame(width: 100, height: 6)
                                                
                                                Capsule()
                                                    .fill(LinearGradient(colors: [.green, .occcOrange, .occcRedOrange], startPoint: .leading, endPoint: .trailing))
                                                    .frame(width: 70, height: 6)
                                                    .offset(x: 15)
                                            }
                                            
                                            Text("\(day.highTemp)°")
                                                .fontWeight(.bold)
                                        }
                                        .font(.subheadline)
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.6))
                                    .cornerRadius(20)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    }
                    .padding(.bottom, 40)
                }
            }
            .background(Color.clear)
            .navigationTitle(translationManager.t("Weather"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(translationManager.t("Done")) {
                        dismiss()
                    }
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
        }
        .task {
            await viewModel.loadWeather()
            analytics.track(event: .screenView(name: "weather"))
        }
    }
}

struct WeatherStatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(.occcOrange)
                Text(title)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.occcGray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.7))
                .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
    }
}
