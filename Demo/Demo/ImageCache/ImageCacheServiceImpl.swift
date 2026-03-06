import UIKit

/// Two-tier image caching service: NSCache (memory) + FileManager (disk).
/// Memory cache auto-evicts on memory pressure. Disk cache persists across app launches.
/// Falls back to network fetch if the image is not found in either cache layer.
final class ImageCacheServiceImpl: ImageCacheServiceProtocol, @unchecked Sendable {

    private let memoryCache = NSCache<NSString, UIImage>()
    private let networkService: NetworkServiceProtocol
    private let fileManager = FileManager.default

    /// Returns the disk cache directory URL (Caches/WeatherIcons/).
    private var cacheDirectory: URL? {
        fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent("WeatherIcons")
    }

    /// Initializes the image cache and creates the disk cache directory if needed.
    /// - Parameter networkService: The network service used to fetch icons from the API.
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
        if let dir = cacheDirectory {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
    }

    /// Loads a weather icon using a two-tier cache strategy:
    /// 1. Checks NSCache (memory) for instant retrieval.
    /// 2. Checks disk cache and promotes to memory if found.
    /// 3. Fetches from the network, then saves to both memory and disk caches.
    /// - Parameter iconCode: The OpenWeatherMap icon code (e.g., "01d").
    /// - Returns: The UIImage if found or fetched successfully, nil otherwise.
    func loadImage(for iconCode: String) async -> UIImage? {
        let cacheKey = NSString(string: iconCode)

        // Check memory cache
        if let cached = memoryCache.object(forKey: cacheKey) {
            return cached
        }

        // Check disk cache
        if let diskImage = loadFromDisk(iconCode: iconCode) {
            memoryCache.setObject(diskImage, forKey: cacheKey)
            return diskImage
        }

        // Fetch from network
        guard let url = APIEndpoint.weatherIcon(iconCode).url else { return nil }
        guard let data = try? await networkService.fetchData(from: url),
              let image = UIImage(data: data) else { return nil }

        memoryCache.setObject(image, forKey: cacheKey)
        saveToDisk(data: data, iconCode: iconCode)

        return image
    }

    /// Loads an image from the disk cache directory.
    /// - Parameter iconCode: The icon code used as the filename.
    /// - Returns: The UIImage if the file exists on disk, nil otherwise.
    private func loadFromDisk(iconCode: String) -> UIImage? {
        guard let path = diskPath(for: iconCode),
              let data = try? Data(contentsOf: path) else { return nil }
        return UIImage(data: data)
    }

    /// Saves image data to the disk cache directory for persistent storage.
    /// - Parameters:
    ///   - data: The raw image data to write to disk.
    ///   - iconCode: The icon code used as the filename.
    private func saveToDisk(data: Data, iconCode: String) {
        guard let path = diskPath(for: iconCode) else { return }
        try? data.write(to: path)
    }

    /// Constructs the file URL for a cached icon on disk.
    /// - Parameter iconCode: The icon code used as the filename.
    /// - Returns: The full file URL in the WeatherIcons cache directory.
    private func diskPath(for iconCode: String) -> URL? {
        cacheDirectory?.appendingPathComponent("\(iconCode).png")
    }
}
