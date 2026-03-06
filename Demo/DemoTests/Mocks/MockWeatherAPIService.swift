import Foundation
@testable import Demo

/// Mock implementation of WeatherAPIServiceProtocol for unit testing.
/// Returns a pre-configured WeatherResponse or throws a pre-configured error.
final class MockWeatherAPIService: WeatherAPIServiceProtocol, @unchecked Sendable {
    /// The weather response to return. Force-unwrapped, so must be set before calling fetch methods.
    var mockResponse: WeatherResponse?
    /// The error to throw. If nil, returns mockResponse instead.
    var mockError: Error?

    /// Simulates fetching weather by city name.
    /// - Parameter city: The city name (ignored in mock).
    /// - Returns: The pre-configured mock response.
    /// - Throws: The pre-configured mock error, if set.
    func fetchWeather(forCity city: String) async throws -> WeatherResponse {
        if let error = mockError {
            throw error
        }
        return mockResponse!
    }

    /// Simulates fetching weather by coordinates.
    /// - Parameters:
    ///   - lat: The latitude (ignored in mock).
    ///   - lon: The longitude (ignored in mock).
    /// - Returns: The pre-configured mock response.
    /// - Throws: The pre-configured mock error, if set.
    func fetchWeather(lat: Double, lon: Double) async throws -> WeatherResponse {
        if let error = mockError {
            throw error
        }
        return mockResponse!
    }
}
