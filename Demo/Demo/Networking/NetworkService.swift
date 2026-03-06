import Foundation

/// Protocol for a generic network data fetching service.
/// Abstracted to allow mock implementations for unit testing.
protocol NetworkServiceProtocol: Sendable {
    /// Fetches raw data from the given URL.
    /// - Parameter url: The URL to fetch data from.
    /// - Returns: The raw response data.
    /// - Throws: A WeatherError based on the HTTP status code, or a network error.
    func fetchData(from url: URL) async throws -> Data
}

/// Concrete implementation using URLSession to perform HTTP requests.
/// Handles HTTP status codes and maps them to appropriate WeatherError cases.
final class NetworkServiceImpl: NetworkServiceProtocol {

    private let session: URLSession

    /// Initializes with the specified URLSession.
    /// - Parameter session: The URLSession to use for requests (defaults to .shared).
    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Performs an HTTP GET request and validates the response status code.
    /// - Parameter url: The URL to fetch data from.
    /// - Returns: The response body data on success (HTTP 2xx).
    /// - Throws: WeatherError.unauthorized (401), .cityNotFound (404),
    ///           .serverError (5xx), or .unknown for other status codes.
    func fetchData(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw WeatherError.unknown("Invalid response")
        }

        switch httpResponse.statusCode {
        case 200...299:
            return data
        case 401:
            throw WeatherError.unauthorized
        case 404:
            throw WeatherError.cityNotFound
        case 500...599:
            throw WeatherError.serverError
        default:
            throw WeatherError.unknown("HTTP \(httpResponse.statusCode)")
        }
    }
}
