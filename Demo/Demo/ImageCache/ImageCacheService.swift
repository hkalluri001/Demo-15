import UIKit

/// Protocol for loading and caching weather icon images.
/// Abstracted to allow mock implementations for unit testing.
protocol ImageCacheServiceProtocol: Sendable {
    /// Loads a weather icon image by its icon code (e.g., "01d").
    /// Checks memory cache, then disk cache, then falls back to network fetch.
    /// - Parameter iconCode: The OpenWeatherMap icon code.
    /// - Returns: The cached or downloaded UIImage, or nil if loading fails.
    func loadImage(for iconCode: String) async -> UIImage?
}
