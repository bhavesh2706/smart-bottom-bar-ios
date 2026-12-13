import UIKit
import SmartBottomBar

/// Drop-in UIKit usage (Swift).
final class DemoViewController: UIViewController {
  private let bar = SmartBottomBarView()
  private var selectedTab = "home"

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = UIColor(hex: 0xF2F2F7)

    let home = SBBBottomBarItem(key: "home", label: "Home", systemImage: "house", activeSystemImage: "house.fill")
    home.badgeValue = 3
    let search = SBBBottomBarItem(key: "search", label: "Search", systemImage: "magnifyingglass")
    let add = SBBBottomBarItem(key: "add", label: "Add", systemImage: "plus")
    add.isFab = true
    let alerts = SBBBottomBarItem(key: "alerts", label: "Alerts", systemImage: "bell")
    alerts.showsDotBadge = true
    let profile = SBBBottomBarItem(key: "profile", label: "Profile", systemImage: "person.circle")

    let config = SBBSmartBottomBarConfiguration()
    config.items = [home, search, add, alerts, profile]
    config.variant = .liquidGlass
    config.activeKey = selectedTab
    config.safeArea = true
    config.colorScheme = .auto
    config.colors = {
      let c = SBBBarColorOverrides()
      c.active = UIColor(hex: 0xE91E63)
      c.label = UIColor(hex: 0xE91E63)
      c.fab = UIColor(hex: 0xE91E63)
      return c
    }()
    config.onChange = { [weak self] key, _ in
      self?.selectedTab = key
      self?.bar.configuration.activeKey = key
      self?.bar.reload()
    }

    // Prefer real safe-area insets from the host.
    if #available(iOS 11.0, *) {
      let insets = view.safeAreaInsets
      config.insets = SBBEdgeInsets(
        top: 0,
        left: insets.left,
        bottom: insets.bottom,
        right: insets.right
      )
    }

    bar.configuration = config
    bar.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(bar)
    NSLayoutConstraint.activate([
      bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      bar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      bar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    let insets = view.safeAreaInsets
    bar.configuration.insets = SBBEdgeInsets(
      top: 0,
      left: insets.left,
      bottom: insets.bottom,
      right: insets.right
    )
    bar.reload()
  }
}
