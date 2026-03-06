import CoreLocation

/// Simple struct representing the user's geographic location.
struct UserLocation: Sendable {
    let latitude: Double
    let longitude: Double
}

/// Protocol for requesting the user's current location.
/// Abstracted to allow mock implementations for unit testing without real GPS access.
protocol LocationServiceProtocol: Sendable {
    /// Requests the user's current location, prompting for permission if needed.
    /// - Returns: A UserLocation with the user's latitude and longitude.
    /// - Throws: WeatherError.locationDenied if permission is denied or location fails.
    func requestLocation() async throws -> UserLocation
}
