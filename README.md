# MKNavigation

UIKit 导航栏显示、返回按钮和交互式返回手势管理。支持 iOS 16 及以上，使用 Swift 6.2 工具链。

## 远端接入

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKNavigation.git`，选择 Branch 并填写 `master`，把 `MKNavigation` 产品添加到应用 target。

使用 CocoaPods 时，将以下声明放进 Podfile 的应用 target，执行 `pod install` 后打开工作区。多个组件共用的依赖只声明一次。

```ruby
pod 'MKNavigation', :git => 'https://github.com/Fushanshui-j/MKNavigation.git', :branch => 'master'
```

## 本地接入

Swift Package Manager 在 Xcode 选择 Add Package Dependencies → Add Local，选择本目录，将 MKNavigation 添加到应用目标。

CocoaPods 在应用 target 中加入以下内容，按实际目录调整路径并执行 `pod install`。

```ruby
pod 'MKNavigation', :path => '../MKNavigation'
```

## 运行案例 · 验证侧滑与按钮返回

以下步骤使用 UIKit App。将 [MKExample.swift](Example/MKExample.swift) 加入应用 target，在 SceneDelegate 已创建 UIWindow、调用 makeKeyAndVisible() 之前设置根控制器。示例文件没有独立的 Xcode 工程，每次只加入当前组件的示例。

```swift
window?.rootViewController = mkExample()
```

示例会直接压入第二页。为了让两页容易区分，可把示例中创建 nav 的那一行改成下面四行，并在创建 MKExamplePage 后给它设置标题和背景色。

```swift
let root = UIViewController()
root.title = "首页"
root.view.backgroundColor = .systemBackground
let nav = MKNavigationController(rootViewController: root)
```

将原来的 `nav.pushViewController(MKExamplePage(), animated: false)` 替换为以下代码。

```swift
let page = MKExamplePage()
page.title = "详情"
page.view.backgroundColor = .secondarySystemBackground
nav.pushViewController(page, animated: false)
```

| 修改 MKExamplePage 后重新启动 | 验证方法 |
| --- | --- |
| 保持默认值 | 详情页可见返回箭头，边缘侧滑被禁用，点击箭头返回首页 |
| 将 isSwipeBackEnabled 改为 true | 从左侧滑动一小段再取消，仍停留在详情页。再次完整滑动返回首页 |
| 保持允许侧滑，将 navigationBarVisibility 改为 .hidden | 详情页隐藏导航栏，取消侧滑后仍隐藏，完成返回后首页恢复显示 |

隐藏导航栏并禁用侧滑时，页面需要自行提供返回入口。iOS 26 及以上还应验证内容区域的返回手势。

### 自定义导航策略

下面的子类保留底栏，并将返回按钮动作交给页面。将示例中的导航控制器类型替换为 MKDemoNavigationController 即可对比。底栏效果需要在 UITabBarController 中观察。

```swift
final class MKDemoNavigationController: MKNavigationController {
    override var navigationConfiguration: MKNavigationConfiguration {
        var config = super.navigationConfiguration
        config.hidesBottomBarWhenPushed = false
        config.installsBackAction = false
        return config
    }
}
```

`pageDelegate` 对外只读。调用 `loadViewIfNeeded()` 后，可以用 `nav.delegate === nav.pageDelegate` 检查代理绑定。页面配置动态变化时优先调用 `nav.refreshPageConfiguration()`，避免手动触发 willShow 或 didShow。

## 按页面配置返回行为

导航控制器决定整栈默认策略，具体页面通过协议提供当前状态。下面的编辑页在存在未保存修改时禁用侧滑，保存完成后恢复。两个方法在页面位于栈顶且转场完成时调用。

```swift
import UIKit
import MKNavigation

final class DraftPage: UIViewController, MKSwipeBackProviding {
    private var dirty = false
    var isSwipeBackEnabled: Bool { !dirty }

    func setDirty(_ value: Bool) {
        dirty = value
        (navigationController as? MKNavigationController)?.refreshPageConfiguration()
    }
}
```

禁用侧滑不会禁用返回按钮。若未保存内容也需要拦截点击，请为页面配置 `navigationItem.backAction` 并在确认后执行 pop。组件安装默认动作时会保留已有的 backAction。

| 配置 | 默认值 | 生效范围 |
| --- | --- | --- |
| `backButtonDisplayMode` | `.minimal` | 上一页的 navigationItem 决定下一页返回文字 |
| `hidesBottomBarWhenPushed` | true | push 非根页面时设置 |
| `largeTitleDisplayMode` | `.never` | 创建导航栈或压入页面时设置 |
| `leftItemsSupplementBackButton` | true | 左侧业务按钮可与系统返回按钮并存 |
| `installsBackAction` | true | 为没有自定义动作且未隐藏返回键的非根页面补充动作 |

如果看到两个返回入口，先检查是否同时配置了自定义左侧箭头和系统返回按钮。`pageDelegate` 同时管理边缘返回与 iOS 26 起的内容区域返回。根页面、转场期间以及禁止侧滑的页面都不能发起新的返回手势。

## 示例源码与扩展点

通过子类覆盖 defaultNavigationBarAppearance 设置主题，覆盖 navigationConfiguration 调整返回按钮、是否注入 backAction 和底栏隐藏策略。页面遵循 MKSwipeBackProviding 和 MKNavigationBarVisibilityProviding 即可控制侧滑和显隐。动态修改后调用 refreshPageConfiguration()。

pageDelegate 是公开只读的 MKNavigationDelegate 实例。导航控制器在 viewDidLoad 中把它设为导航代理和返回手势代理。请保留这些关联，避免破坏转场取消后的状态恢复。自定义返回按钮时可关闭 installsBackAction。

[示例源码](Example/MKExample.swift)

```swift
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
```

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
