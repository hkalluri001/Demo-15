import Foundation
@testable import Demo

/// Mock implementation of NetworkServiceProtocol for unit testing.
/// Returns pre-configured mock data or throws a pre-configured error.
final class MockNetworkService: NetworkServiceProtocol, @unchecked Sendable {
    /// The data to return from fetchData. Returns empty Data if nil.
    var mockData: Data?
    /// The error to throw from fetchData. If nil, returns mockData instead.
    var mockError: Error?

    /// Returns mockData or throws mockError, simulating a network response.
    /// - Parameter url: The URL (ignored in mock).
    /// - Returns: The pre-configured mock data.
    /// - Throws: The pre-configured mock error, if set.
    func fetchData(from url: URL) async throws -> Data {
        if let error = mockError {
            throw error
        }
        return mockData ?? Data()
    }
}
