import UIKit
import SmartBottomBar

final class DemoViewController: UIViewController {
  private let titleLabel = UILabel()
  private let variantControl = UISegmentedControl(items: [
    "flat", "curved", "float", "wave", "glass", "notch", "mat", "seg", "side",
  ])
  private let bar = SmartBottomBarView()
  private var selectedTab = "home"
  private let variants: [SBBBottomBarVariant] = [
    .flat, .curved, .floating, .wave, .liquidGlass, .notchedFab, .material, .segmented, .sidebar,
  ]

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = UIColor(hex: 0xF2F2F7)

    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)
    titleLabel.textAlignment = .center
    titleLabel.text = "Selected: home"
    view.addSubview(titleLabel)

    variantControl.translatesAutoresizingMaskIntoConstraints = false
    variantControl.selectedSegmentIndex = 4
    variantControl.addTarget(self, action: #selector(variantChanged), for: .valueChanged)
    view.addSubview(variantControl)

    let config = makeConfig(variant: .liquidGlass)
    bar.configuration = config
    bar.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(bar)

    NSLayoutConstraint.activate([
      titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
      variantControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
      variantControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
      variantControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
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

  private func makeItems() -> [SBBBottomBarItem] {
    let home = SBBBottomBarItem(
      key: "home",
      label: "Home",
      systemImage: "house",
      activeSystemImage: "house.fill"
    )
    home.badgeValue = 3

    let search = SBBBottomBarItem(
      key: "search",
      label: "Search",
      systemImage: "magnifyingglass"
    )

    let add = SBBBottomBarItem(key: "add", label: "Add", systemImage: "plus")
    add.isFab = true

    let alerts = SBBBottomBarItem(
      key: "alerts",
      label: "Alerts",
      systemImage: "bell",
      activeSystemImage: "bell.fill"
    )
    alerts.showsDotBadge = true

    let profile = SBBBottomBarItem(
      key: "profile",
      label: "Profile",
      systemImage: "person.circle",
      activeSystemImage: "person.circle.fill"
    )

    return [home, search, add, alerts, profile]
  }

  private func makeConfig(variant: SBBBottomBarVariant) -> SBBSmartBottomBarConfiguration {
    let config = SBBSmartBottomBarConfiguration()
    config.items = makeItems()
    config.variant = variant
    config.activeKey = selectedTab
    config.safeArea = true
    config.colorScheme = .auto
    config.breakpoint = 768
    config.sceneColor = view.backgroundColor

    let colors = SBBBarColorOverrides()
    colors.active = UIColor(hex: 0xE91E63)
    colors.label = UIColor(hex: 0xE91E63)
    colors.fab = UIColor(hex: 0xE91E63)
    config.colors = colors

    config.onChange = { [weak self] key, _ in
      guard let self else { return }
      self.selectedTab = key
      self.titleLabel.text = "Selected: \(key)"
      self.bar.configuration.activeKey = key
      self.bar.reload()
    }
    config.onDoubleTap = { [weak self] key, _ in
      self?.titleLabel.text = "Scroll to top: \(key)"
    }
    return config
  }

  @objc private func variantChanged() {
    let index = max(0, min(variantControl.selectedSegmentIndex, variants.count - 1))
    let variant = variants[index]
    let config = makeConfig(variant: variant)
    let insets = view.safeAreaInsets
    config.insets = SBBEdgeInsets(
      top: 0,
      left: insets.left,
      bottom: insets.bottom,
      right: insets.right
    )
    bar.configuration = config
    bar.reload()
  }
}
