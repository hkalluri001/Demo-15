import XCTest
@testable import Demo

/// Unit tests for WeatherResponse JSON decoding.
/// Verifies that valid OpenWeatherMap JSON is correctly decoded and malformed JSON throws errors.
final class WeatherResponseTests: XCTestCase {

    /// Verifies that a valid OpenWeatherMap JSON response is correctly decoded
    /// into a WeatherResponse struct with all fields populated.
    func testValidJSONDecoding() throws {
        let json = """
        {
            "name": "San Francisco",
            "main": {
                "temp": 288.5,
                "feels_like": 286.0,
                "humidity": 72,
                "pressure": 1015
            },
            "weather": [
                {
                    "id": 802,
                    "main": "Clouds",
                    "description": "scattered clouds",
                    "icon": "03d"
                }
            ],
            "wind": {
                "speed": 3.6
            },
            "sys": {
                "country": "US"
            },
            "coord": {
                "lon": -122.4194,
                "lat": 37.7749
            }
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(WeatherResponse.self, from: json)

        XCTAssertEqual(response.name, "San Francisco")
        XCTAssertEqual(response.main.temp, 288.5)
        XCTAssertEqual(response.main.feelsLike, 286.0)
        XCTAssertEqual(response.main.humidity, 72)
        XCTAssertEqual(response.weather.first?.icon, "03d")
        XCTAssertEqual(response.sys.country, "US")
        XCTAssertEqual(response.wind.speed, 3.6)
    }

    /// Verifies that malformed JSON (missing required fields) throws a decoding error
    /// instead of silently producing incorrect data.
    func testMalformedJSONDecoding() {
        let badJSON = """
        { "invalid": "data" }
        """.data(using: .utf8)!

        XCTAssertThrowsError(try JSONDecoder().decode(WeatherResponse.self, from: badJSON))
    }
}
