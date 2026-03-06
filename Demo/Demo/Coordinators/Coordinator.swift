import UIKit

/// Base protocol for the Coordinator pattern.
/// Coordinators manage navigation flow and screen creation, keeping view controllers
/// decoupled from navigation logic.
protocol Coordinator: AnyObject {
    /// Holds references to child coordinators to prevent them from being deallocated.
    var childCoordinators: [Coordinator] { get set }
    /// The navigation controller used to push/present view controllers.
    var navigationController: UINavigationController { get }
    /// Starts the coordinator's navigation flow by creating and displaying its initial screen.
    func start()
}
