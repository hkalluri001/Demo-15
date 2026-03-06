import Foundation

/// Protocol defining all service dependencies required throughout the app.
/// Used for dependency injection so that concrete implementations can be swapped
/// with mocks during testing.
protocol DependencyContainerProtocol {
    /// Provides the low-level network data fetching service.
    var networkService: NetworkServiceProtocol { get }
    /// Provides the weather-specific API service for fetching weather data.
    var weatherAPIService: WeatherAPIServiceProtocol { get }
    /// Provides the image caching service for loading and caching weather icons.
    var imageCacheService: ImageCacheServiceProtocol { get }
    /// Provides the location service for accessing the user's current GPS coordinates.
    var locationService: LocationServiceProtocol { get }
    /// Provides the persistence service for saving/loading the last searched city.
    var cityPersistence: CityPersistenceProtocol { get }
    /// Provides the speech recognition service for voice search.
    var speechRecognitionService: SpeechRecognitionServiceProtocol { get }
}
