import Foundation

/// Protocol for persisting and retrieving the last searched city name.
/// Abstracted behind a protocol to allow mock implementations in unit tests.
protocol CityPersistenceProtocol: Sendable {
    /// Saves the given city name as the last searched city.
    /// - Parameter city: The city name to persist.
    func saveLastCity(_ city: String)

    /// Loads the previously saved city name, if any.
    /// - Returns: The last searched city name, or nil if none was saved.
    func loadLastCity() -> String?
}

/// Concrete implementation that stores the last searched city in UserDefaults.
final class CityPersistenceImpl: CityPersistenceProtocol, @unchecked Sendable {

    private let defaults: UserDefaults
    private let key = "lastSearchedCity"

    /// Initializes with the specified UserDefaults instance.
    /// - Parameter defaults: The UserDefaults store to use (defaults to .standard).
    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Saves the city name to UserDefaults under the "lastSearchedCity" key.
    /// - Parameter city: The city name to save.
    func saveLastCity(_ city: String) {
        defaults.set(city, forKey: key)
    }

    /// Retrieves the last searched city name from UserDefaults.
    /// - Returns: The saved city name, or nil if no city was previously saved.
    func loadLastCity() -> String? {
        defaults.string(forKey: key)
    }
}
