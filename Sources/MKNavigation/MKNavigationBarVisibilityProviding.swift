import UIKit

public enum MKNavigationBarVisibility : Hashable, CaseIterable {
    /// 可见的
    case visible
    /// 隐藏的
    case hidden
}

@MainActor
public protocol MKNavigationBarVisibilityProviding: AnyObject {
    /// 当前页面使用导航栏的方式。
    var navigationBarVisibility: MKNavigationBarVisibility { get }
}
