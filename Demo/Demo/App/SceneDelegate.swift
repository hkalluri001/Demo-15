import UIKit

/// Manages the app's UI window and initializes the coordinator-based navigation flow.
/// Acts as the entry point for setting up the root view controller and dependency injection.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var appCoordinator: AppCoordinator?

    /// Called when a new scene is about to connect to the app.
    /// Sets up the UIWindow, creates the navigation controller, initializes the DependencyContainer,
    /// and starts the AppCoordinator to begin the navigation flow.
    /// - Parameters:
    ///   - scene: The scene object being connected (expected to be UIWindowScene).
    ///   - session: The session associated with the scene.
    ///   - connectionOptions: Options for configuring the scene.
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        let navigationController = UINavigationController()
        navigationController.navigationBar.prefersLargeTitles = true

        let container = DependencyContainer()
        let coordinator = AppCoordinator(
            navigationController: navigationController,
            dependencyContainer: container
        )

        self.window = window
        self.appCoordinator = coordinator

        window.rootViewController = navigationController
        window.makeKeyAndVisible()

        coordinator.start()
    }
}
