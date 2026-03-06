import Foundation

/// Top-level response model matching the OpenWeatherMap API JSON structure.
/// Contains city name, temperature data, weather conditions, wind, country info, and coordinates.
struct WeatherResponse: Codable, Equatable {
    let name: String
    let main: MainWeather
    let weather: [WeatherCondition]
    let wind: Wind
    let sys: Sys
    let coord: Coordinate

    /// Contains temperature, feels-like, humidity, and pressure data.
    struct MainWeather: Codable, Equatable {
        let temp: Double
        let feelsLike: Double
        let humidity: Int
        let pressure: Int

        /// Maps the "feels_like" JSON key to the Swift camelCase property.
        enum CodingKeys: String, CodingKey {
            case temp
            case feelsLike = "feels_like"
            case humidity
            case pressure
        }
    }

    /// Represents a single weather condition (e.g., "Clear", "Clouds") with its icon code.
    struct WeatherCondition: Codable, Equatable {
        let id: Int
        let main: String
        let description: String
        let icon: String
    }

    /// Contains wind speed information.
    struct Wind: Codable, Equatable {
        let speed: Double
    }

    /// Contains country code information (e.g., "US").
    struct Sys: Codable, Equatable {
        let country: String?
    }

    /// Contains geographic coordinates (longitude and latitude) for the city.
    struct Coordinate: Codable, Equatable {
        let lon: Double
        let lat: Double
    }
}
