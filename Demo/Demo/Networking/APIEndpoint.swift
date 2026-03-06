import Foundation

/// Enum representing all API endpoints used in the app.
/// Builds complete URLs with query parameters for OpenWeatherMap API requests.
enum APIEndpoint {
    private static let baseURL = "https://api.openweathermap.org/data/2.5"
    private static let apiKey = "fc829eb804c9dcfdaa3047cbf9867140"

    /// Fetches weather data by city name (e.g., "New York").
    case weatherByCity(String)
    /// Fetches weather data by geographic coordinates (latitude and longitude).
    case weatherByCoordinates(lat: Double, lon: Double)
    /// Fetches the weather condition icon image by its icon code (e.g., "01d").
    case weatherIcon(String)

    /// Constructs the full URL for the endpoint, including query parameters and API key.
    /// - Returns: The complete URL, or nil if URL construction fails.
    var url: URL? {
        switch self {
        case .weatherByCity(let city):
            var components = URLComponents(string: "\(Self.baseURL)/weather")
            components?.queryItems = [
                URLQueryItem(name: "q", value: city),
                URLQueryItem(name: "appid", value: Self.apiKey)
            ]
            return components?.url

        case .weatherByCoordinates(let lat, let lon):
            var components = URLComponents(string: "\(Self.baseURL)/weather")
            components?.queryItems = [
                URLQueryItem(name: "lat", value: String(lat)),
                URLQueryItem(name: "lon", value: String(lon)),
                URLQueryItem(name: "appid", value: Self.apiKey)
            ]
            return components?.url

        case .weatherIcon(let iconCode):
            return URL(string: "https://openweathermap.org/img/wn/\(iconCode)@2x.png")
        }
    }
}
