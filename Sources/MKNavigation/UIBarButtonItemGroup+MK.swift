import UIKit

/**
 导航栏按钮分组指南（iOS 16 及以上）。

 在 `UIViewController` 中通过 `navigationItem` 配置按钮。先确定操作的位置，
 再将用途相关、适合一起显示或折叠的按钮放进同一组。

 以下示例假设已创建相应的 `UIBarButtonItem` 和 `UIAction`，各段可独立参考。

 ## 1. 选择按钮位置

 - **前侧** · `leadingItemGroups` 对应 `leftBarButtonItem`、`leftBarButtonItems`。
 - **尾侧** · `trailingItemGroups` 对应 `rightBarButtonItem`、`rightBarButtonItems`。

 前侧和尾侧随界面书写方向变化。在从左到右的界面中，前侧在左，尾侧在右。
 给分组属性赋值会替换同侧原有的按钮，迁移后应统一使用分组属性。

 ### 保留原有顺序

 例如要让搜索按钮位于分享按钮左边，分享按钮靠近右边缘。
 旧的右侧数组从右向左排列，迁入同一组时按阅读顺序传入。

 ```swift
 // 迁移前
 navigationItem.rightBarButtonItems = [shareItem, searchItem]

 // 迁移后
 navigationItem.trailingItemGroups = [.fixed(searchItem, shareItem)]
 ```

 ## 2. 更新按钮组

 **替换**适合切换浏览和编辑状态。每次按当前状态构造完整数组，避免重复添加。

 ```swift
 navigationItem.trailingItemGroups = isEditing
 ? [.fixed(doneItem)]
 : [.fixed(searchItem, shareItem)]
 ```

 **追加**适合保留现有操作并增加一组工具。若配置会反复执行，应先检查是否已添加。

 ```swift
 navigationItem.trailingItemGroups.append(.fixed(exportItem))
 ```

 **清空**时直接赋值空数组。分组属性没有带 `animated` 参数的设置方法。

 ```swift
 navigationItem.trailingItemGroups = []
 ```

 ## 3. 处理返回与关闭

 ### 保留系统返回按钮

 例如文件夹页面需要同时显示返回箭头和筛选按钮。在导航栈已有返回入口时，
 可开启 `leftItemsSupplementBackButton`，再添加前侧操作。

 ```swift
 navigationItem.leftItemsSupplementBackButton = true
 navigationItem.leadingItemGroups = [.fixed(filterItem)]
 ```

 ### 只显示关闭按钮

 例如模态编辑器使用关闭按钮退出。若页面之前设置了 `backAction`，
 先清除该动作，避免系统额外生成返回入口。清空前侧分组只会移除业务按钮。

 ```swift
 navigationItem.backAction = nil
 navigationItem.setHidesBackButton(true, animated: true)
 navigationItem.leadingItemGroups = [.fixed(closeItem)]
 ```

 - Important: 隐藏返回按钮不等于禁止侧滑返回。需要确认未保存内容时，应单独检查手势退出路径。

 ## 4. 空间不足时使用代表按钮

 `representativeItem` 是一个可代替整组操作的独立按钮。例如图片编辑器在宽屏下
 分别显示旋转和裁剪，空间不足时可由 UIKit 将两者收起为一个工具按钮。

 ```swift
 let toolsItem = UIBarButtonItem(
 image: UIImage(systemName: "ellipsis"),
 style: .plain,
 target: nil,
 action: nil
 )
 let tools = UIBarButtonItemGroup(
 barButtonItems: [rotateItem, cropItem],
 representativeItem: toolsItem
 )
 navigationItem.trailingItemGroups = [tools]
 ```

 - 未指定代表按钮时，UIKit 会尽量显示原按钮，可能截短文字。
 - 代表按钮没有 `action` 时，点击后系统展示组内选项。有 `action` 时，点击执行该动作。
 - 代表按钮不能同时作为组内成员。可用 `tools.isDisplayingRepresentativeItem` 查询当前显示状态。

 ## 5. 中间操作与导航栏样式

 `UINavigationItem.ItemStyle` 决定 `centerItemGroups` 的显示位置。

 - **`.navigator`**（默认）适合层级导航。中间组进入更多菜单，自定义标题使用 `titleView`。
 - **`.browser`** 适合文件浏览器，可在中间放置视图切换等浏览工具。
 - **`.editor`** 适合文档编辑器，可在中间放置撤销、重做等编辑工具。

 ```swift
 navigationItem.style = .editor
 navigationItem.centerItemGroups = [.fixed(undoItem, redoItem)]
 ```

 ## 6. 固定主操作与收纳次要操作

 ### pinnedTrailingGroup

 例如编辑器需要让保存按钮留在导航栏尾端。此属性只接收一个组，
 位置在系统搜索和更多按钮的尾侧。该组不能移入更多菜单，多按钮时建议提供代表按钮。

 ```swift
 navigationItem.pinnedTrailingGroup = .fixed(saveItem)
 ```

 ### additionalOverflowItems

 例如将复制链接和查看详情放入系统更多菜单。使用 `UIDeferredMenuElement`
 在系统请求内容时提供菜单项，并在每条执行路径上调用一次 `completion`。

 ```swift
 navigationItem.additionalOverflowItems = UIDeferredMenuElement { completion in
 completion([copyLinkAction, showDetailsAction])
 }
 ```

 - Note: 只要该属性非 `nil`，即使回调返回空数组，系统也会显示更多按钮。
 没有附加操作时设为 `nil`。其他来源的菜单项仍可能使更多按钮出现。

 ## 7. 保存用户自定义的布局

 允许用户调整工具栏时，为 `navigationItem.customizationIdentifier` 设置应用内唯一、
 跨启动稳定的标识。UIKit 据此保存和恢复布局。无需自定义时保留默认值 `nil`。

 ```swift
 navigationItem.customizationIdentifier = "document.editor.toolbar"
 ```

 根据用户可调整的范围选择组类型。

 - **固定组**（`fixed`）不能移动或移除，适合必需且位置固定的工具。
 - **可移动组**（`movable`）可以调整位置但不能移除，适合常用编辑工具。
 - **可选组**（`optional`）允许添加、移除和移动，适合按需启用的辅助工具。

 可移动组和可选组还需要各自稳定的组标识。避免使用本地化标题或每次启动生成的 UUID。
 */
public extension UIBarButtonItemGroup {
    /**
     将按钮按传入顺序组成一个固定组，适合无需折叠为代表按钮的操作。

     ```swift
     navigationItem.leadingItemGroups = [.fixed(filterItem)]
     navigationItem.trailingItemGroups = [.fixed(searchItem, shareItem)]
     ```

     - Parameter items: 按阅读顺序排列的按钮，每个按钮只能属于一个组。
     - Returns: 用户自定义布局时不可移动或移除的按钮组，`representativeItem` 为 `nil`。
     - Note: 固定组限制的是用户自定义行为。若需防止整组移入更多菜单，请使用 `pinnedTrailingGroup`。
     */
    static func fixed(_ items: UIBarButtonItem...) -> UIBarButtonItemGroup {
        UIBarButtonItemGroup(barButtonItems: items, representativeItem: nil)
    }
}
