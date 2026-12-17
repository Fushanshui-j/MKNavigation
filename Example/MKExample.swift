import UIKit
import MKNavigation

final class MKExamplePage: UIViewController, MKSwipeBackProviding, MKNavigationBarVisibilityProviding {
    var isSwipeBackEnabled: Bool { false }
    var navigationBarVisibility: MKNavigationBarVisibility { .visible }
}

@MainActor func mkExample() -> MKNavigationController {
    let nav = MKNavigationController(rootViewController: UIViewController())
    nav.loadViewIfNeeded()
    let delegate: MKNavigationDelegate = nav.pageDelegate
    assert(nav.delegate === delegate)
    nav.pushViewController(MKExamplePage(), animated: false)
    nav.refreshPageConfiguration()
    return nav
}
