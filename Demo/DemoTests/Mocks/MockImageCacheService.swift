import UIKit
@testable import Demo

/// Mock implementation of ImageCacheServiceProtocol for unit testing.
/// Returns a pre-configured UIImage or nil without performing any network or cache operations.
final class MockImageCacheService: ImageCacheServiceProtocol, @unchecked Sendable {
    /// The image to return from loadImage. Returns nil if not set.
    var mockImage: UIImage?

    /// Simulates image loading by returning the pre-configured mockImage.
    /// - Parameter iconCode: The icon code (ignored in mock).
    /// - Returns: The pre-configured mock image, or nil.
    func loadImage(for iconCode: String) async -> UIImage? {
        return mockImage
    }
}
