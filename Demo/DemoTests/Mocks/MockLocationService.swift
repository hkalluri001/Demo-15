import Foundation
@testable import Demo

/// Mock implementation of LocationServiceProtocol for unit testing.
/// Returns a pre-configured location or throws a pre-configured error.
final class MockLocationService: LocationServiceProtocol, @unchecked Sendable {
    /// The location to return. Defaults to (0, 0) if nil.
    var mockLocation: UserLocation?
    /// The error to throw. If nil, returns mockLocation instead.
    var mockError: Error?

    /// Simulates a location request by returning mockLocation or throwing mockError.
    /// - Returns: The pre-configured mock location.
    /// - Throws: The pre-configured mock error, if set.
    func requestLocation() async throws -> UserLocation {
        if let error = mockError {
            throw error
        }
        return mockLocation ?? UserLocation(latitude: 0, longitude: 0)
    }
}
