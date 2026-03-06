import Foundation
@testable import Demo

/// Mock implementation of CityPersistenceProtocol for unit testing.
/// Stores the city name in memory instead of UserDefaults.
final class MockCityPersistence: CityPersistenceProtocol, @unchecked Sendable {
    /// The in-memory stored city name, used to verify save/load behavior.
    var savedCity: String?

    /// Saves the city name to the in-memory property.
    /// - Parameter city: The city name to save.
    func saveLastCity(_ city: String) {
        savedCity = city
    }

    /// Returns the in-memory stored city name.
    /// - Returns: The saved city name, or nil if none was saved.
    func loadLastCity() -> String? {
        return savedCity
    }
}
