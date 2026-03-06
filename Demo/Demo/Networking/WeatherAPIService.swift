import Foundation

/// Protocol for fetching weather data from the OpenWeatherMap API.
/// Provides methods to fetch weather by city name or by geographic coordinates.
protocol WeatherAPIServiceProtocol: Sendable {
    /// Fetches weather data for the specified city name.
    /// - Parameter city: The name of the city (e.g., "New York").
    /// - Returns: A decoded WeatherResponse containing the city's weather data.
    /// - Throws: WeatherError if the city is invalid, not found, or a network/decoding error occurs.
    func fetchWeather(forCity city: String) async throws -> WeatherResponse

    /// Fetches weather data for the specified geographic coordinates.
    /// - Parameters:
    ///   - lat: The latitude of the location.
    ///   - lon: The longitude of the location.
    /// - Returns: A decoded WeatherResponse containing the location's weather data.
    /// - Throws: WeatherError if coordinates are invalid or a network/decoding error occurs.
    func fetchWeather(lat: Double, lon: Double) async throws -> WeatherResponse
}

/// Concrete implementation that uses NetworkService to fetch raw data and decodes it
/// into WeatherResponse models using JSONDecoder.
final class WeatherAPIServiceImpl: WeatherAPIServiceProtocol {

    private let networkService: NetworkServiceProtocol

    /// Initializes with a network service for performing HTTP requests.
    /// - Parameter networkService: The network service to use for data fetching.
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }

    /// Builds the city-based API URL, fetches data via NetworkService, and decodes the JSON response.
    /// - Parameter city: The city name to search for.
    /// - Returns: The decoded WeatherResponse.
    /// - Throws: WeatherError.invalidCity if URL construction fails, .decodingFailed if JSON is malformed.
    func fetchWeather(forCity city: String) async throws -> WeatherResponse {
        guard let url = APIEndpoint.weatherByCity(city).url else {
            throw WeatherError.invalidCity
        }
        let data = try await networkService.fetchData(from: url)
        do {
            return try JSONDecoder().decode(WeatherResponse.self, from: data)
        } catch {
            throw WeatherError.decodingFailed
        }
    }

    /// Builds the coordinate-based API URL, fetches data via NetworkService, and decodes the JSON response.
    /// - Parameters:
    ///   - lat: The latitude of the location.
    ///   - lon: The longitude of the location.
    /// - Returns: The decoded WeatherResponse.
    /// - Throws: WeatherError.unknown if URL construction fails, .decodingFailed if JSON is malformed.
    func fetchWeather(lat: Double, lon: Double) async throws -> WeatherResponse {
        guard let url = APIEndpoint.weatherByCoordinates(lat: lat, lon: lon).url else {
            throw WeatherError.unknown("Invalid coordinates")
        }
        let data = try await networkService.fetchData(from: url)
        do {
            return try JSONDecoder().decode(WeatherResponse.self, from: data)
        } catch {
            throw WeatherError.decodingFailed
        }
    }
}
