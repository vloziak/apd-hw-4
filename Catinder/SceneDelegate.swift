import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    private let config = AppConfig()
    private lazy var catService: CatService = config.makeCatService()
    private let favoritesStore = FavoritesStore()
    private let breedFilterStore = BreedFilterStore()

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        if config.shouldReset {
            favoritesStore.removeAll()
            breedFilterStore.reset()
        }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = makeTabBarController()
        window.makeKeyAndVisible()
        self.window = window
    }

    private func makeTabBarController() -> UITabBarController {
        let discovery = DiscoveryViewController(
            service: catService,
            favoritesStore: favoritesStore,
            breedFilterStore: breedFilterStore
        )
        let discoveryNavigation = UINavigationController(rootViewController: discovery)
        discoveryNavigation.tabBarItem = UITabBarItem(
            title: "Discover",
            image: UIImage(systemName: "pawprint"),
            selectedImage: UIImage(systemName: "pawprint.fill")
        )
        discoveryNavigation.tabBarItem.accessibilityIdentifier = "nav.discovery"

        let favorites = FavoritesViewController(favoritesStore: favoritesStore)
        let favoritesNavigation = UINavigationController(rootViewController: favorites)
        favoritesNavigation.tabBarItem = UITabBarItem(
            title: "Favorites",
            image: UIImage(systemName: "heart"),
            selectedImage: UIImage(systemName: "heart.fill")
        )
        favoritesNavigation.tabBarItem.accessibilityIdentifier = "nav.favorites"

        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [discoveryNavigation, favoritesNavigation]
        tabBarController.selectedIndex = 0
        return tabBarController
    }
}
