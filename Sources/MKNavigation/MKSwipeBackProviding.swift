import UIKit

/// 页面是否允许侧滑返回，由 UIKit 基类和 HostingController 分别提供。
@MainActor
public protocol MKSwipeBackProviding: AnyObject {
    /// 是否开启侧滑返回手势
    var isSwipeBackEnabled: Bool { get }
}

public extension MKSwipeBackProviding where Self: UIViewController {

    /// 页面离开时，恢复普通导航控制器的手势。
    func restoreSwipeBackGestureOnExit() {
        // MKNavigationController 下的开关统一由 MKNavigationDelegate 管理。
        if !(navigationController is MKNavigationController), isSwipeBackEnabled == false {
            popGesture(true)
        }
    }

    /// 页面显示后，根据配置禁用普通导航控制器的手势。
    func applySwipeBackPreferenceOnEntry() {
        if !(navigationController is MKNavigationController), isSwipeBackEnabled == false {
            popGesture(false)
        }
    }

    /// 设置返回手势
    func popGesture(_ isEnabled: Bool) {
        guard let navigationController else { return }
        let canPop = isEnabled && navigationController.viewControllers.count > 1
        navigationController.interactivePopGestureRecognizer?.isEnabled = canPop
        if #available(iOS 26.0, *) {
            navigationController.interactiveContentPopGestureRecognizer?.isEnabled = canPop
        }
    }

    /// 配置 ScrollView 与导航控制器返回手势的冲突解决方案（使用JXSegmentedView和JXPagingView/Paging时会使用到）
    /// - Description:
    ///   1. 在 iOS 26+ 系统中，启用系统的全屏返回手势
    ///   2. 在 iOS 26 以下系统中，处理 ScrollView 与边缘返回手势的优先级
    ///   3. 根页面没有可返回的页面，保持返回手势关闭
    /// - Parameter scrollView: 需要配置手势冲突解决的 ScrollView 实例
    /// - Note: 此方法应在 ScrollView 的 panGestureRecognizer 完全初始化后调用
    func setSwipeBackGesture(for scrollView: UIScrollView) {
        guard isSwipeBackEnabled,
              let navigation = navigationController else { return }
        let canPop = navigation.viewControllers.count > 1
        if #available(iOS 26.0, *) {
            navigation.interactiveContentPopGestureRecognizer?.isEnabled = canPop
        } else {
            if let interactivePopGestureRecognizer = navigation.interactivePopGestureRecognizer {
                scrollView.panGestureRecognizer.require(toFail: interactivePopGestureRecognizer)
                interactivePopGestureRecognizer.isEnabled = canPop
            }
        }
    }
}
