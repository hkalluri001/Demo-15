import SwiftUI

/// Main screen of the weather app. Contains a search bar with a text field and search button,
/// a loading indicator, and the weather detail display. Uses GeometryReader to adapt layout
/// between portrait (vertical stack) and landscape (side-by-side) orientations.
struct WeatherSearchView: View {

    @ObservedObject var viewModel: WeatherViewModel
    @FocusState private var isTextFieldFocused: Bool
    @State private var showContent = false

    var body: some View {
        GeometryReader { geometry in
            let isLandscape = geometry.size.width > geometry.size.height

            ZStack {
                backgroundGradient
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        headerSection
                            .padding(.top, 8)

                        if isLandscape {
                            HStack(alignment: .top, spacing: 20) {
                                searchSection
                                    .frame(width: geometry.size.width * 0.4)
                                weatherContentSection
                                    .frame(maxWidth: .infinity)
                            }
                            .padding()
                        } else {
                            VStack(spacing: 20) {
                                searchSection
                                weatherContentSection
                            }
                            .padding()
                        }
                    }
                }
            }
        }
        .onTapGesture {
            isTextFieldFocused = false
        }
        .alert(NSLocalizedString("error_title", comment: ""), isPresented: $viewModel.showError) {
            Button(NSLocalizedString("ok_button", comment: ""), role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage)
        }
        .onAppear {
            viewModel.onAppear()
        }
        .onChange(of: viewModel.weather?.name) { _ in
            showContent = false
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                showContent = true
            }
        }
    }

    /// Dynamic gradient background that changes based on weather condition.
    private var backgroundGradient: some View {
        LinearGradient(
            colors: gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .animation(.easeInOut(duration: 1.0), value: viewModel.weather?.weather.first?.main)
    }

    /// Returns gradient colors based on the current weather condition.
    private var gradientColors: [Color] {
        guard let condition = viewModel.weather?.weather.first?.main.lowercased() else {
            return [Color(red: 0.05, green: 0.1, blue: 0.25), Color(red: 0.1, green: 0.2, blue: 0.4)]
        }

        let icon = viewModel.weather?.weather.first?.icon ?? ""
        let isNight = icon.hasSuffix("n")

        if isNight {
            return [Color(red: 0.05, green: 0.05, blue: 0.15), Color(red: 0.15, green: 0.1, blue: 0.3)]
        }

        switch condition {
        case "clear":
            return [Color(red: 0.05, green: 0.15, blue: 0.45), Color(red: 0.1, green: 0.3, blue: 0.6)]
        case "clouds":
            return [Color(red: 0.15, green: 0.18, blue: 0.25), Color(red: 0.25, green: 0.28, blue: 0.35)]
        case "rain", "drizzle", "thunderstorm":
            return [Color(red: 0.05, green: 0.08, blue: 0.2), Color(red: 0.1, green: 0.15, blue: 0.3)]
        case "snow":
            return [Color(red: 0.2, green: 0.25, blue: 0.35), Color(red: 0.35, green: 0.4, blue: 0.5)]
        default:
            return [Color(red: 0.05, green: 0.1, blue: 0.25), Color(red: 0.1, green: 0.2, blue: 0.4)]
        }
    }

    /// Custom header with weather title and location pin icon.
    private var headerSection: some View {
        HStack(spacing: 8) {
            Image(systemName: "location.fill")
                .font(.title2)
                .foregroundStyle(.white.opacity(0.9))
            Text("weather_title")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.bottom, 4)
    }

    /// The search bar section — frosted glass style with leading magnifying glass icon.
    private var searchSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.white.opacity(0.7))
                    .font(.body)

                TextField("search_placeholder", text: $viewModel.cityName)
                    .foregroundStyle(.white)
                    .focused($isTextFieldFocused)
                    .submitLabel(.search)
                    .onSubmit {
                        viewModel.searchWeather()
                    }
                    .tint(.white)

                if !viewModel.cityName.isEmpty {
                    Button {
                        viewModel.cityName = ""
                        withAnimation(.easeOut(duration: 0.3)) {
                            viewModel.weather = nil
                            viewModel.weatherIcon = nil
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }

                Button {
                    viewModel.toggleVoiceSearch()
                } label: {
                    Image(systemName: viewModel.isRecording ? "mic.fill" : "mic")
                        .font(.title3)
                        .foregroundStyle(viewModel.isRecording ? .red : .white)
                }

                Button {
                    isTextFieldFocused = false
                    viewModel.searchWeather()
                } label: {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        }
    }

    /// The weather content section that shows either a custom loading indicator
    /// or the weather icon and detail card with transition animation.
    @ViewBuilder
    private var weatherContentSection: some View {
        if viewModel.isLoading {
            loadingView
                .padding(.top, 40)
        } else if let weather = viewModel.weather {
            VStack(spacing: 16) {
                WeatherIconView(image: viewModel.weatherIcon)
                WeatherDetailCard(weather: weather)
            }
            .opacity(showContent ? 1 : 0)
            .offset(y: showContent ? 0 : 30)
        }
    }

    /// Custom loading view with a pulsing weather icon placeholder.
    private var loadingView: some View {
        PulsingCloudView()
    }
}

/// Extracted pulsing cloud loading indicator with repeating opacity animation.
private struct PulsingCloudView: View {
    @State private var isPulsing = false

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "cloud.sun.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 60, height: 60)
                .foregroundStyle(.white.opacity(isPulsing ? 1.0 : 0.3))
                .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isPulsing)
                .onAppear { isPulsing = true }

            Text("loading_weather")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
        }
    }
}
