import UIKit

/// 导航控制器持有的代理，统一管理页面显隐、交互转场取消和两种返回手势。
/// 通过 navigationController.pageDelegate 访问，不要替换系统 delegate 或手动伪造转场回调。
@MainActor
public final class MKNavigationDelegate: NSObject, UINavigationControllerDelegate, UIGestureRecognizerDelegate {
    public internal(set) weak var navigationController: UINavigationController?

    private var isTransitioning = false

    public func navigationController(_ navigationController: UINavigationController, willShow viewController: UIViewController, animated: Bool) {
        isTransitioning = true
        configure(viewController, animated: animated)

        guard let coordinator = navigationController.transitionCoordinator,
              coordinator.isInteractive else { return }

        // 松手取消返回时，随回退动画恢复来源页的导航栏显隐。
        coordinator.notifyWhenInteractionChanges { [weak self] context in
            guard context.isCancelled, let source = context.viewController(forKey: .from) else { return }
            self?.configure(source, animated: animated)
        }

        // 取消可能不触发 didShow，等回退动画结束后再开放手势。
        coordinator.animate(alongsideTransition: nil) { [weak self] context in
            guard context.isCancelled, let self else { return }
            self.isTransitioning = false
            if let source = context.viewController(forKey: .from) {
                self.configure(source)
            }
            self.updatePopGestureState()
        }
    }

    public func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        isTransitioning = false
        // 按实际显示的页面校准配置。
        configure(viewController)
        updatePopGestureState()
    }

    public func configure(_ viewController: UIViewController, animated: Bool = false) {
        guard let navigationController else {
            return
        }

        // 当前页面导航栏显隐
        let visibility = (viewController as? any MKNavigationBarVisibilityProviding)?.navigationBarVisibility ?? .visible

        navigationController.setNavigationBarHidden(visibility == .hidden, animated: animated)

        // 该页面成为前一个页面时，下一页的系统返回按钮只显示图标。
        if let controller = navigationController as? MKNavigationController {
            viewController.navigationItem.backButtonDisplayMode = controller.navigationConfiguration.backButtonDisplayMode
        }
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let navigationController else {
            return false
        }

        var isPopGesture = gestureRecognizer === navigationController.interactivePopGestureRecognizer
        if #available(iOS 26.0, *) {
            isPopGesture = isPopGesture || gestureRecognizer === navigationController.interactiveContentPopGestureRecognizer
        }
        guard isPopGesture else { return true }

        let swipeEnabled = (navigationController.topViewController as? any MKSwipeBackProviding)?.isSwipeBackEnabled ?? true
        return !isTransitioning
        && navigationController.viewControllers.count > 1
        && swipeEnabled
    }

    public func updatePopGestureState() {
        guard let navigationController else {
            return
        }

        let swipeEnabled = (navigationController.topViewController as? any MKSwipeBackProviding)?.isSwipeBackEnabled ?? true
        let canPop = navigationController.viewControllers.count > 1 && swipeEnabled

        navigationController.interactivePopGestureRecognizer?.isEnabled = canPop
        if #available(iOS 26.0, *) {
            navigationController.interactiveContentPopGestureRecognizer?.isEnabled = canPop
        }
    }

    /// 导航控制器显示后，校准转场状态和返回手势。
    func syncAfterAppearance() {
        isTransitioning = false
        updatePopGestureState()
    }
}
