import UIKit

/// The main entry point of the application using UIKit lifecycle.
/// Configures the app's scene session and delegates scene management to SceneDelegate.
@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    /// Called when the app finishes launching. Performs any initial setup required at app startup.
    /// - Parameters:
    ///   - application: The singleton app object.
    ///   - launchOptions: A dictionary indicating the reason the app was launched (if any).
    /// - Returns: true to indicate successful launch.
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        return true
    }

    /// Provides the scene configuration when a new scene session is being created.
    /// Associates the SceneDelegate class to handle the scene's lifecycle events.
    /// - Parameters:
    ///   - application: The singleton app object.
    ///   - connectingSceneSession: The session object for the new scene.
    ///   - options: Additional options for configuring the scene.
    /// - Returns: A UISceneConfiguration with SceneDelegate as the delegate class.
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}
