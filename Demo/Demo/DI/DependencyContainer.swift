import Foundation

/// Concrete implementation of DependencyContainerProtocol.
/// Uses lazy properties to instantiate services on first access, ensuring
/// dependencies are only created when needed and shared across the app.
final class DependencyContainer: DependencyContainerProtocol {

    /// Lazily creates a URLSession-based network service for making HTTP requests.
    lazy var networkService: NetworkServiceProtocol = NetworkServiceImpl()

    /// Lazily creates the weather API service, injecting the shared network service.
    lazy var weatherAPIService: WeatherAPIServiceProtocol = WeatherAPIServiceImpl(
        networkService: networkService
    )

    /// Lazily creates the image cache service with two-tier caching (memory + disk),
    /// injecting the shared network service for fetching icons from the network.
    lazy var imageCacheService: ImageCacheServiceProtocol = ImageCacheServiceImpl(
        networkService: networkService
    )

    /// Lazily creates the location service wrapping CLLocationManager.
    lazy var locationService: LocationServiceProtocol = LocationServiceImpl()

    /// Lazily creates the city persistence service using UserDefaults.
    lazy var cityPersistence: CityPersistenceProtocol = CityPersistenceImpl()

    /// Lazily creates the speech recognition service for voice search.
    lazy var speechRecognitionService: SpeechRecognitionServiceProtocol = SpeechRecognitionServiceImpl()
}
