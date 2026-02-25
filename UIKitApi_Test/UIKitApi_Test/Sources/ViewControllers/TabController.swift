import UIKit

class TabController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
    }

    // MARK: - Tab Setup

    private func setupTabs() {
        let vc = FilmViewController()
        vc.tabBarItem.title = "Films"
        vc.tabBarItem.image = UIImage(systemName: "film.stack")

        let favVc = FavoriteFilmsCollectionViewController()
        favVc.tabBarItem.title = "Favorite films"
        favVc.tabBarItem.image = UIImage(systemName: "star.fill")

        let navHome = UINavigationController(rootViewController: vc)
        let navFav = UINavigationController(rootViewController: favVc)

        self.setViewControllers([navHome, navFav], animated: true)
    }
}
