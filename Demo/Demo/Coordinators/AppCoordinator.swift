import UIKit

/// Root coordinator of the application.
/// Responsible for initializing and starting the WeatherCoordinator as the first child flow.
final class AppCoordinator: Coordinator {

    var childCoordinators: [Coordinator] = []
    let navigationController: UINavigationController
    private let dependencyContainer: DependencyContainerProtocol

    /// Initializes the AppCoordinator with a navigation controller and dependency container.
    /// - Parameters:
    ///   - navigationController: The root navigation controller for the app.
    ///   - dependencyContainer: The container providing all app service dependencies.
    init(navigationController: UINavigationController, dependencyContainer: DependencyContainerProtocol) {
        self.navigationController = navigationController
        self.dependencyContainer = dependencyContainer
    }

    /// Starts the app flow by creating and launching the WeatherCoordinator.
    /// The WeatherCoordinator is retained as a child coordinator and immediately started.
    func start() {
        let weatherCoordinator = WeatherCoordinator(
            navigationController: navigationController,
            dependencyContainer: dependencyContainer
        )
        childCoordinators.append(weatherCoordinator)
        weatherCoordinator.start()
    }
}
