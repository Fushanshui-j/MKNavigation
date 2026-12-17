# MKNavigation

UIKit 导航栏显示、返回按钮和交互式返回手势管理。支持 iOS 16 及以上，使用 Swift 6.2 工具链。

## 运行完整示例

```bash
git clone https://github.com/Fushanshui-j/MKNavigation.git
open MKNavigation/Example/MKNavigationExample.xcodeproj
```

用支持 Swift 6.2 的 Xcode 打开[示例工程](Example/MKNavigationExample.xcodeproj)，选择 **MKNavigationExample** 和 iOS 16 或更高版本的 iPhone 模拟器，按 **⌘R**。工程直接引用仓库内的组件源码。首次解析第三方依赖时需要联网，真机运行还需选择签名团队。

[查看完整示例源码](Example/Example.swift) · 集成到已有 App 时，只需参考页面和调用逻辑，保留自己项目的 App 入口。

<img src="Docs/Example.jpg" width="280" alt="MKNavigation 示例在 iPhone 模拟器中的运行效果">

### 操作步骤与预期结果

从「导航实验室」选择一个入口。三行共用同一个详情控制器，差别来自 push 前设置的两个协议属性。

| 页面 | 先尝试 | 再尝试 |
| --- | --- | --- |
| 标准返回 | 从左边缘滑动一小段后取消 | 再次滑动完成返回，确认根页能继续 push |
| 禁用侧滑 | 直接滑动应留在详情 | 点「开启侧滑」，再次滑动返回 |
| 隐藏导航栏 | 查看顶部是否仍有系统栏 | 关闭侧滑后用「返回列表」退出 |

`Routes` 负责设置初始状态。`MKExamplePage` 在用户点击后先切换 isSwipeBackEnabled，再调用 `refreshPageConfiguration()`。隐藏导航栏时保留页面内的退出按钮。iOS 26 及以上还可以从内容区域开始手势，对比关闭侧滑前后的行为。

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKNavigation.git`，选择分支 `master`，将 `MKNavigation` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKNavigation.git", branch: "master")

// target.dependencies
.product(name: "MKNavigation", package: "MKNavigation")
```

### CocoaPods

```ruby
pod 'MKNavigation', :git => 'https://github.com/Fushanshui-j/MKNavigation.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## 自定义导航策略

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

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
