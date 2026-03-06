import UIKit
import Combine

/// ViewModel for the weather search screen. Manages the search flow, location-based
/// weather fetching, icon loading, error handling, and city persistence.
/// All dependencies are injected via init for testability.
@MainActor
final class WeatherViewModel: ObservableObject {

    /// The city name entered by the user in the search text field.
    @Published var cityName: String = ""
    /// The current weather response data, nil if no search has been performed yet.
    @Published var weather: WeatherResponse?
    /// The weather condition icon image loaded from cache or network.
    @Published var weatherIcon: UIImage?
    /// Indicates whether a network request is currently in progress.
    @Published var isLoading: Bool = false
    /// The error message text to display in the alert dialog.
    @Published var errorMessage: String = ""
    /// Controls visibility of the error alert dialog.
    @Published var showError: Bool = false
    /// Indicates whether voice recognition is currently active.
    @Published var isRecording: Bool = false

    private let weatherAPIService: WeatherAPIServiceProtocol
    private let imageCacheService: ImageCacheServiceProtocol
    private let locationService: LocationServiceProtocol
    private let cityPersistence: CityPersistenceProtocol
    private let speechRecognitionService: SpeechRecognitionServiceProtocol

    /// Initializes the ViewModel with all required service dependencies.
    /// - Parameters:
    ///   - weatherAPIService: Service for fetching weather data from the API.
    ///   - imageCacheService: Service for loading and caching weather icons.
    ///   - locationService: Service for accessing the user's GPS location.
    ///   - cityPersistence: Service for saving/loading the last searched city.
    ///   - speechRecognitionService: Service for voice-based city search.
    init(
        weatherAPIService: WeatherAPIServiceProtocol,
        imageCacheService: ImageCacheServiceProtocol,
        locationService: LocationServiceProtocol,
        cityPersistence: CityPersistenceProtocol,
        speechRecognitionService: SpeechRecognitionServiceProtocol
    ) {
        self.weatherAPIService = weatherAPIService
        self.imageCacheService = imageCacheService
        self.locationService = locationService
        self.cityPersistence = cityPersistence
        self.speechRecognitionService = speechRecognitionService
    }

    /// Called when the view appears on screen.
    /// Triggers location-based weather fetching as the initial data load.
    func onAppear() {
        Task {
            await fetchByLocation()
        }
    }

    /// Validates the city name input and fetches weather data from the API.
    /// On success, saves the city to persistence and loads the weather icon.
    /// On failure, displays an error alert with a user-friendly message.
    func searchWeather() {
        let trimmed = cityName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            showError(message: WeatherError.invalidCity.errorDescription ?? NSLocalizedString("fallback_invalid_city", comment: ""))
            return
        }

        Task {
            isLoading = true
            do {
                let response = try await weatherAPIService.fetchWeather(forCity: trimmed)
                self.weather = response
                cityPersistence.saveLastCity(trimmed)
                await loadIcon(for: response)
            } catch let error as WeatherError {
                showError(message: error.errorDescription ?? NSLocalizedString("fallback_unknown_error", comment: ""))
            } catch {
                showError(message: error.localizedDescription)
            }
            isLoading = false
        }
    }

    /// Attempts to fetch weather data using the device's current GPS location.
    /// If location access fails, falls back to loading the last searched city from persistence.
    private func fetchByLocation() async {
        isLoading = true
        do {
            let location = try await locationService.requestLocation()
            let response = try await weatherAPIService.fetchWeather(
                lat: location.latitude,
                lon: location.longitude
            )
            self.weather = response
            self.cityName = response.name
            await loadIcon(for: response)
        } catch {
            // Fall back to last saved city
            if let lastCity = cityPersistence.loadLastCity() {
                cityName = lastCity
                isLoading = false
                searchWeather()
                return
            }
        }
        isLoading = false
    }

    /// Loads the weather condition icon from the image cache service.
    /// Extracts the icon code from the first weather condition in the response.
    /// - Parameter response: The weather response containing the icon code.
    private func loadIcon(for response: WeatherResponse) async {
        guard let iconCode = response.weather.first?.icon else { return }
        weatherIcon = await imageCacheService.loadImage(for: iconCode)
    }

    /// Toggles voice search on or off. When starting, streams recognized text into cityName.
    /// When stopping, triggers a weather search with the recognized city name.
    func toggleVoiceSearch() {
        if isRecording {
            speechRecognitionService.stopRecognition()
            isRecording = false
            searchWeather()
        } else {
            Task {
                do {
                    isRecording = true
                    let stream = try await speechRecognitionService.startRecognition()
                    for await text in stream {
                        self.cityName = text
                    }
                    // Recognition ended naturally — auto-search
                    if isRecording {
                        isRecording = false
                        searchWeather()
                    }
                } catch let error as WeatherError {
                    isRecording = false
                    showError(message: error.errorDescription ?? NSLocalizedString("fallback_unknown_error", comment: ""))
                } catch {
                    isRecording = false
                    showError(message: error.localizedDescription)
                }
            }
        }
    }

    /// Sets the error message and triggers the error alert to display.
    /// - Parameter message: The user-friendly error message to show.
    private func showError(message: String) {
        errorMessage = message
        showError = true
    }
}
