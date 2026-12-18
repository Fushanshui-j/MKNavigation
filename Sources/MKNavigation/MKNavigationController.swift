import UIKit

@MainActor
open class MKNavigationController: UINavigationController {

    /// 当前导航栈唯一的代理，外部只读。替换 delegate 会中断导航栏和返回手势同步。
    public let pageDelegate = MKNavigationDelegate()

    open var navigationConfiguration: MKNavigationConfiguration { .init() }

    @objc dynamic open var defaultNavigationBarAppearance: UINavigationBarAppearance {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        return appearance
    }

    @objc dynamic open func applyNavigationAppearance() {
        let appearance = defaultNavigationBarAppearance
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.compactScrollEdgeAppearance = appearance
    }

    @objc dynamic open override func viewDidLoad() {
        super.viewDidLoad()

        applyNavigationAppearance()

        pageDelegate.navigationController = self
        delegate = pageDelegate

        interactivePopGestureRecognizer?.delegate = pageDelegate
        if #available(iOS 26.0, *) {
            interactiveContentPopGestureRecognizer?.delegate = pageDelegate
        }

        if let page = topViewController {
            pageDelegate.configure(page)
        }

        pageDelegate.updatePopGestureState()
    }

    @objc dynamic open override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard transitionCoordinator == nil else { return }
        pageDelegate.syncAfterAppearance()
    }

    @objc dynamic open override func pushViewController(_ viewController: UIViewController, animated: Bool) {
        let isRoot = viewControllers.isEmpty
        viewController.configureMKBackButton(navigationConfiguration, isRoot: isRoot)
        viewController.hidesBottomBarWhenPushed = !isRoot && navigationConfiguration.hidesBottomBarWhenPushed
        super.pushViewController(viewController, animated: animated)
    }

    @objc dynamic open override func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) {
        for (index, page) in viewControllers.enumerated() {
            page.configureMKBackButton(navigationConfiguration, isRoot: index == 0)
        }
        super.setViewControllers(viewControllers, animated: animated)
    }

    /// 页面显示期间修改配置时，沿用代理的处理入口。
    public func refreshPageConfiguration() {
        guard transitionCoordinator == nil,
              let page = topViewController else { return }
        pageDelegate.configure(page)
        pageDelegate.updatePopGestureState()
    }
}

extension UINavigationController {
    open override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if let topVC = topViewController {
            return topVC.supportedInterfaceOrientations
        }
        return .portrait
    }

    open override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        if let topVC = topViewController {
            return topVC.preferredInterfaceOrientationForPresentation
        }
        return .unknown
    }

    open override var childForStatusBarHidden: UIViewController? {
        topViewController
    }

    open override var childForStatusBarStyle: UIViewController? {
        topViewController
    }
}

extension UIViewController {
    /// 配置当前页面导航栏返回按钮
    /// - Parameter isRoot: 是否导航栏的 rootViewController
    public func configureMKBackButton(_ config: MKNavigationConfiguration, isRoot: Bool) {
        navigationItem.largeTitleDisplayMode = config.largeTitleDisplayMode
        navigationItem.backButtonDisplayMode = config.backButtonDisplayMode
        let identifier = UIAction.Identifier("mk.navigation.back")
        if isRoot || !config.installsBackAction {
            // 重建导航栈后，原来的子页面可能成为根页面。
            if navigationItem.backAction?.identifier == identifier {
                navigationItem.backAction = nil
            }
            return
        }
        navigationItem.leftItemsSupplementBackButton = config.leftItemsSupplementBackButton
        guard !navigationItem.hidesBackButton, navigationItem.backAction == nil else { return }
        navigationItem.backAction = UIAction(identifier: identifier) { [weak self] _ in
            self?.didTapBacktrack()
        }
    }

    /// 使用系统导航栏的返回按钮时,页面可以通过 didTapBacktrack 拦截点击事件,默认实现 navigationController?.popViewController(animated: true)
    @objc dynamic open func didTapBacktrack() {
        navigationController?.popViewController(animated: true)
    }
}
