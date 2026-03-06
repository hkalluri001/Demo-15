import UIKit
import SwiftUI

/// Coordinator responsible for the weather search screen.
/// Creates the WeatherViewModel with injected dependencies, wraps the SwiftUI
/// WeatherSearchView in a UIHostingController, and sets it as the root of the navigation stack.
final class WeatherCoordinator: Coordinator {

    var childCoordinators: [Coordinator] = []
    let navigationController: UINavigationController
    private let dependencyContainer: DependencyContainerProtocol

    /// Initializes the WeatherCoordinator with navigation controller and dependency container.
    /// - Parameters:
    ///   - navigationController: The navigation controller to push the weather screen onto.
    ///   - dependencyContainer: The container providing services needed by the WeatherViewModel.
    init(navigationController: UINavigationController, dependencyContainer: DependencyContainerProtocol) {
        self.navigationController = navigationController
        self.dependencyContainer = dependencyContainer
    }

    /// Creates the WeatherViewModel with all required service dependencies,
    /// wraps the SwiftUI WeatherSearchView in a UIHostingController,
    /// and sets it as the root view controller of the navigation stack.
    func start() {
        let viewModel = WeatherViewModel(
            weatherAPIService: dependencyContainer.weatherAPIService,
            imageCacheService: dependencyContainer.imageCacheService,
            locationService: dependencyContainer.locationService,
            cityPersistence: dependencyContainer.cityPersistence,
            speechRecognitionService: dependencyContainer.speechRecognitionService
        )

        let weatherView = WeatherSearchView(viewModel: viewModel)
        let hostingController = UIHostingController(rootView: weatherView)
        hostingController.title = "Weather"

        navigationController.setNavigationBarHidden(true, animated: false)
        navigationController.setViewControllers([hostingController], animated: false)
    }
}
