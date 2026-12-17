import UIKit

/// 在导航栈创建或压入页面时读取。可在导航控制器子类中覆盖 navigationConfiguration。
@MainActor
public struct MKNavigationConfiguration {
    public var hidesBottomBarWhenPushed = true
    public var backButtonDisplayMode: UINavigationItem.BackButtonDisplayMode = .minimal
    public var largeTitleDisplayMode: UINavigationItem.LargeTitleDisplayMode = .never
    public var leftItemsSupplementBackButton = true
    public var installsBackAction = true

    public init() {}
}
