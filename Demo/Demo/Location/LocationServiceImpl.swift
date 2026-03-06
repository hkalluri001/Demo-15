import CoreLocation

/// Concrete implementation of LocationServiceProtocol using CLLocationManager.
/// Uses async/await with CheckedContinuation to bridge CLLocationManager's delegate-based API.
final class LocationServiceImpl: NSObject, LocationServiceProtocol, CLLocationManagerDelegate, @unchecked Sendable {

    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<UserLocation, Error>?

    /// Initializes the location manager with kilometer-level accuracy and sets self as delegate.
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// Requests the user's current location using async/await.
    /// If authorization is not determined, prompts the user for "When In Use" permission.
    /// If already authorized, immediately requests a one-time location update.
    /// If denied/restricted, throws WeatherError.locationDenied.
    /// - Returns: A UserLocation with the user's coordinates.
    /// - Throws: WeatherError.locationDenied if location access is not available.
    func requestLocation() async throws -> UserLocation {
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation

            let status = manager.authorizationStatus
            switch status {
            case .notDetermined:
                manager.requestWhenInUseAuthorization()
            case .authorizedWhenInUse, .authorizedAlways:
                manager.requestLocation()
            default:
                self.continuation = nil
                continuation.resume(throwing: WeatherError.locationDenied)
            }
        }
    }

    // MARK: - CLLocationManagerDelegate

    /// Called when the location manager successfully receives location data.
    /// Resumes the async continuation with the first location's coordinates.
    /// - Parameters:
    ///   - manager: The location manager providing the update.
    ///   - locations: An array of CLLocation objects (uses the first one).
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        let userLocation = UserLocation(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude
        )
        continuation?.resume(returning: userLocation)
        continuation = nil
    }

    /// Called when the location manager fails to retrieve a location.
    /// Resumes the async continuation with a locationDenied error.
    /// - Parameters:
    ///   - manager: The location manager that failed.
    ///   - error: The error that occurred.
    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        continuation?.resume(throwing: WeatherError.locationDenied)
        continuation = nil
    }

    /// Called when the user changes location authorization status.
    /// If authorized, requests location. If denied/restricted, resumes continuation with error.
    /// - Parameter manager: The location manager whose authorization changed.
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        guard continuation != nil else { return }

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            continuation?.resume(throwing: WeatherError.locationDenied)
            continuation = nil
        default:
            break
        }
    }
}
