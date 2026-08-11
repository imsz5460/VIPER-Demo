import UIKit

// MARK: - 主界面：三阶段架构对比
///
/// 三个 Tab 对应 MVVM → Presenter → VIPER 三个演化阶段。
/// VIPER Tab 默认使用旧版 Router（MovieListRouterImpl），可通过修改此处切换为 V2 体验 A/B 测试。

final class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
    }

    private func setupTabs() {
        // 阶段一：MVVM
        let mvvmVC = MovieListViewController_MVVM()
        let mvvmNav = UINavigationController(rootViewController: mvvmVC)
        mvvmNav.tabBarItem = UITabBarItem(
            title: "MVVM",
            image: UIImage(systemName: "1.circle.fill"),
            tag: 0
        )

        // 阶段二：引入 Presenter
        let presenterVC = MovieListViewController_Presenter()
        let presenterNav = UINavigationController(rootViewController: presenterVC)
        presenterNav.tabBarItem = UITabBarItem(
            title: "+Presenter",
            image: UIImage(systemName: "2.circle.fill"),
            tag: 1
        )

        // 阶段三：完整 VIPER
        // 传入旧版 Router；可替换为 MovieListRouterV2 体验 A/B 测试
        let router = MovieListRouterImpl(sourceViewController: mvvmNav)
        let viperVC = MovieListViewController_VIPER(router: router)
        let viperNav = UINavigationController(rootViewController: viperVC)
        viperNav.tabBarItem = UITabBarItem(
            title: "VIPER",
            image: UIImage(systemName: "3.circle.fill"),
            tag: 2
        )

        viewControllers = [mvvmNav, presenterNav, viperNav]
        selectedIndex = 0
    }
}
