import MKNavigation
import UIKit

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = mkExample()
        window.tintColor = .systemIndigo
        window.makeKeyAndVisible()
        self.window = window
    }
}

// MARK: - MKNavigation 使用示例

@MainActor func mkExample() -> MKNavigationController {
    MKNavigationController(rootViewController: Routes(style: .insetGrouped))
}

final class Routes: UITableViewController {
    private let routes = ["标准返回", "禁用侧滑", "隐藏导航栏"]
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "导航实验室"
        tableView.rowHeight = 84
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { routes.count }
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { "选择页面，尝试从屏幕左侧返回" }
    override func tableView(_ tableView: UITableView, cellForRowAt path: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: nil)
        cell.textLabel?.text = routes[path.row]
        cell.detailTextLabel?.text = ["系统按钮和手势均可用", "进入后可重新开启", "使用页面内按钮返回"][path.row]
        cell.imageView?.image = UIImage(systemName: ["chevron.backward.circle", "hand.raised", "rectangle.dashed"][path.row])
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    override func tableView(_ tableView: UITableView, didSelectRowAt path: IndexPath) {
        let page = MKExamplePage()
        page.title = routes[path.row]
        page.isSwipeBackEnabled = path.row != 1
        page.navigationBarVisibility = path.row == 2 ? .hidden : .visible
        navigationController?.pushViewController(page, animated: true)
    }
}

final class MKExamplePage: UIViewController, MKSwipeBackProviding, MKNavigationBarVisibilityProviding {
    var isSwipeBackEnabled = true
    var navigationBarVisibility: MKNavigationBarVisibility = .visible
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let toggle = UIButton(configuration: .tinted())
        toggle.setTitle(isSwipeBackEnabled ? "关闭侧滑" : "开启侧滑", for: .normal)
        toggle.addAction(UIAction { [weak self, weak toggle] _ in
            guard let self else { return }
            isSwipeBackEnabled.toggle()
            (navigationController as? MKNavigationController)?.refreshPageConfiguration()
            toggle?.setTitle(isSwipeBackEnabled ? "关闭侧滑" : "开启侧滑", for: .normal)
        }, for: .touchUpInside)
        let back = UIButton(configuration: .filled(), primaryAction: UIAction(title: "返回列表") { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        let stack = UIStackView(arrangedSubviews: [toggle, back])
        stack.axis = .vertical
        stack.spacing = 20
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        stack.centerYAnchor.constraint(equalTo: view.centerYAnchor).isActive = true
    }
}
