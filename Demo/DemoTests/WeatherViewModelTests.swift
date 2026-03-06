import XCTest
@testable import Demo

/// Unit tests for WeatherViewModel covering search, location, error handling, and persistence.
@MainActor
final class WeatherViewModelTests: XCTestCase {

    private var mockWeatherAPI: MockWeatherAPIService!
    private var mockImageCache: MockImageCacheService!
    private var mockLocation: MockLocationService!
    private var mockPersistence: MockCityPersistence!
    private var mockSpeechRecognition: MockSpeechRecognitionService!
    private var viewModel: WeatherViewModel!

    /// Sets up fresh mock dependencies and a new ViewModel instance before each test.
    override func setUp() {
        super.setUp()
        mockWeatherAPI = MockWeatherAPIService()
        mockImageCache = MockImageCacheService()
        mockLocation = MockLocationService()
        mockPersistence = MockCityPersistence()
        mockSpeechRecognition = MockSpeechRecognitionService()

        viewModel = WeatherViewModel(
            weatherAPIService: mockWeatherAPI,
            imageCacheService: mockImageCache,
            locationService: mockLocation,
            cityPersistence: mockPersistence,
            speechRecognitionService: mockSpeechRecognition
        )
    }

    // MARK: - Tests

    /// Verifies that searching with a valid city name fetches and displays weather data.
    func testSearchWeatherSuccess() async throws {
        mockWeatherAPI.mockResponse = Self.sampleResponse
        viewModel.cityName = "New York"

        viewModel.searchWeather()

        // Allow async task to complete
        try await Task.sleep(nanoseconds: 500_000_000)

        XCTAssertNotNil(viewModel.weather)
        XCTAssertEqual(viewModel.weather?.name, "New York")
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.showError)
    }

    /// Verifies that searching with an empty/whitespace city name shows a validation error.
    func testSearchWeatherEmptyCity() {
        viewModel.cityName = "   "
        viewModel.searchWeather()

        XCTAssertTrue(viewModel.showError)
        XCTAssertNil(viewModel.weather)
    }

    /// Verifies that a "city not found" API error is displayed to the user.
    func testSearchWeatherCityNotFound() async throws {
        mockWeatherAPI.mockError = WeatherError.cityNotFound
        viewModel.cityName = "InvalidCity123"

        viewModel.searchWeather()

        try await Task.sleep(nanoseconds: 500_000_000)

        XCTAssertTrue(viewModel.showError)
        XCTAssertEqual(viewModel.errorMessage, WeatherError.cityNotFound.errorDescription)
    }

    /// Verifies that when location is granted, weather is fetched for the user's coordinates.
    func testLocationGrantedFetchesWeather() async throws {
        mockLocation.mockLocation = UserLocation(latitude: 40.7128, longitude: -74.0060)
        mockWeatherAPI.mockResponse = Self.sampleResponse

        viewModel.onAppear()

        try await Task.sleep(nanoseconds: 500_000_000)

        XCTAssertNotNil(viewModel.weather)
        XCTAssertEqual(viewModel.cityName, "New York")
    }

    /// Verifies that when location is denied, the app falls back to the last persisted city.
    func testLocationDeniedFallsBackToLastCity() async throws {
        mockLocation.mockError = WeatherError.locationDenied
        mockPersistence.savedCity = "Chicago"
        mockWeatherAPI.mockResponse = Self.sampleResponse

        viewModel.onAppear()

        try await Task.sleep(nanoseconds: 1_000_000_000)

        XCTAssertEqual(viewModel.cityName, "Chicago")
    }

    /// Verifies that a successful search saves the city name to persistence.
    func testPersistenceOnSuccessfulSearch() async throws {
        mockWeatherAPI.mockResponse = Self.sampleResponse
        viewModel.cityName = "Boston"

        viewModel.searchWeather()

        try await Task.sleep(nanoseconds: 500_000_000)

        XCTAssertEqual(mockPersistence.savedCity, "Boston")
    }

    // MARK: - Helpers

    /// A sample WeatherResponse used as mock data across all tests.
    private static let sampleResponse = WeatherResponse(
        name: "New York",
        main: .init(temp: 295.0, feelsLike: 293.0, humidity: 60, pressure: 1013),
        weather: [.init(id: 800, main: "Clear", description: "clear sky", icon: "01d")],
        wind: .init(speed: 5.0),
        sys: .init(country: "US"),
        coord: .init(lon: -74.006, lat: 40.7128)
    )
}
