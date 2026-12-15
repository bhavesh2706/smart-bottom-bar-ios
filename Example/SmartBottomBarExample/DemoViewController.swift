import UIKit
import SmartBottomBar

final class DemoViewController: UIViewController {
  private let titleLabel = UILabel()
  private let chipScroll = UIScrollView()
  private let chipStack = UIStackView()
  private var chipButtons: [UIButton] = []
  private let bar = SmartBottomBarView()
  private var selectedTab = "home"
  private var selectedVariantIndex = 4

  private let variants: [SBBBottomBarVariant] = [
    .flat, .curved, .floating, .wave, .liquidGlass, .notchedFab, .material, .segmented, .sidebar,
  ]
  private let variantTitles = [
    "Flat", "Curved", "Floating", "Wave", "Liquid Glass", "Notched FAB", "Material", "Segmented", "Sidebar",
  ]

  private var barLeading: NSLayoutConstraint!
  private var barTrailing: NSLayoutConstraint!
  private var barBottom: NSLayoutConstraint!
  private var barTop: NSLayoutConstraint!
  private var lastAppliedBottomInset: CGFloat = -1

  /// Soft gradient so Liquid Glass blur is actually visible.
  private let sceneGradient = CAGradientLayer()

  override func viewDidLoad() {
    super.viewDidLoad()
    overrideUserInterfaceStyle = .light
    view.backgroundColor = UIColor(hex: 0xE8EEF7)

    let env = ProcessInfo.processInfo.environment
    if let tab = env["SBB_TAB"], !tab.isEmpty { selectedTab = tab }
    if let raw = env["SBB_VARIANT"], let value = Int(raw) {
      selectedVariantIndex = max(0, min(value, variants.count - 1))
    }

    sceneGradient.colors = [
      UIColor(hex: 0xD6E4FF).cgColor,
      UIColor(hex: 0xF2F2F7).cgColor,
      UIColor(hex: 0xFFE4EC).cgColor,
    ]
    sceneGradient.startPoint = CGPoint(x: 0, y: 0)
    sceneGradient.endPoint = CGPoint(x: 1, y: 1)
    view.layer.insertSublayer(sceneGradient, at: 0)

    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    titleLabel.font = .systemFont(ofSize: 22, weight: .semibold)
    titleLabel.textAlignment = .center
    titleLabel.text = "Selected: \(selectedTab)"
    view.addSubview(titleLabel)

    setupChipPicker()

    let config = makeConfig(variant: variants[selectedVariantIndex])
    bar.configuration = config
    bar.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(bar)

    barLeading = bar.leadingAnchor.constraint(equalTo: view.leadingAnchor)
    barTrailing = bar.trailingAnchor.constraint(equalTo: view.trailingAnchor)
    barBottom = bar.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    barTop = bar.topAnchor.constraint(equalTo: view.topAnchor)
    barTop.isActive = false

    NSLayoutConstraint.activate([
      titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -24),
      chipScroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      chipScroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      // Clear status bar / Dynamic Island so chip titles never collide with the clock.
      chipScroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
      chipScroll.heightAnchor.constraint(equalToConstant: 52),
      barLeading, barTrailing, barBottom,
    ])

    applyBarPinning(for: variants[selectedVariantIndex])
    updateChipSelection()
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    applySafeAreaInsets(force: true)
    if ProcessInfo.processInfo.environment["SBB_AUTOPLAY"] == "1" {
      startAutoplayDemo()
    }
  }

  /// Scripted Shorts / README demo: all nine variants, Wave tab tour, FAB re-tap.
  private func startAutoplayDemo() {
    titleLabel.text = "SmartBottomBar"
    var steps: [() -> Void] = []

    func selectVariant(_ index: Int) {
      selectedVariantIndex = index
      updateChipSelection()
      applyBarPinning(for: variants[index])
      let config = makeConfig(variant: variants[index])
      let insets = view.safeAreaInsets
      config.insets = SBBEdgeInsets(
        top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right
      )
      config.sceneColor = UIColor(hex: 0xE8EEF7)
      bar.configuration = config
      bar.reload()
      view.layoutIfNeeded()
      titleLabel.text = variantTitles[index]
    }

    func selectTab(_ key: String) {
      selectedTab = key
      bar.configuration.activeKey = key
      bar.reload()
      titleLabel.text = "\(variantTitles[selectedVariantIndex]) · \(key)"
    }

    // Hold each style, then a deeper Wave + Curved + Glass pass.
    for index in 0..<variants.count {
      let i = index
      steps.append { selectVariant(i) }
    }
    steps.append { selectVariant(3); selectTab("home") }      // Wave
    steps.append { selectTab("search") }
    steps.append { selectTab("alerts") }
    steps.append { selectTab("profile") }
    steps.append { selectTab("add") }                         // FAB
    steps.append { selectVariant(1); selectTab("home") }      // Curved
    steps.append { selectTab("profile") }
    steps.append { selectVariant(4); selectTab("home") }      // Liquid Glass
    steps.append { selectTab("search") }
    steps.append { selectTab("alerts") }
    steps.append { selectVariant(0); selectTab("home") }      // Flat close

    // ~45s reel — fits YouTube Shorts while holding each style long enough to read.
    let stepDuration: TimeInterval = 2.0
    for (offset, step) in steps.enumerated() {
      DispatchQueue.main.asyncAfter(deadline: .now() + 1.0 + Double(offset) * stepDuration) {
        // Instant layout — animating height/mask mid-switch caused empty/broken frames.
        UIView.performWithoutAnimation {
          step()
          self.view.layoutIfNeeded()
        }
      }
    }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    sceneGradient.frame = view.bounds
    applySafeAreaInsets(force: false)
  }

  private func applySafeAreaInsets(force: Bool) {
    let insets = view.safeAreaInsets
    // Skip the pre-layout 0-bottom pass so we don't stamp zero into config.
    guard insets.bottom > 0 || insets.top > 0 else { return }
    guard force || abs(insets.bottom - lastAppliedBottomInset) > 0.5 else { return }
    lastAppliedBottomInset = insets.bottom
    bar.configuration.insets = SBBEdgeInsets(
      top: insets.top,
      left: insets.left,
      bottom: insets.bottom,
      right: insets.right
    )
    bar.configuration.sceneColor = UIColor(hex: 0xE8EEF7)
    bar.reload()
  }

  // MARK: - Scrollable chips

  private func setupChipPicker() {
    chipScroll.translatesAutoresizingMaskIntoConstraints = false
    chipScroll.showsHorizontalScrollIndicator = true
    chipScroll.alwaysBounceHorizontal = true
    chipScroll.indicatorStyle = .black
    chipScroll.clipsToBounds = true
    chipScroll.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
    chipScroll.contentInsetAdjustmentBehavior = .never
    view.addSubview(chipScroll)

    chipStack.axis = .horizontal
    chipStack.spacing = 8
    chipStack.alignment = .center
    chipStack.translatesAutoresizingMaskIntoConstraints = false
    chipScroll.addSubview(chipStack)

    NSLayoutConstraint.activate([
      chipStack.leadingAnchor.constraint(equalTo: chipScroll.contentLayoutGuide.leadingAnchor),
      chipStack.trailingAnchor.constraint(equalTo: chipScroll.contentLayoutGuide.trailingAnchor),
      chipStack.topAnchor.constraint(equalTo: chipScroll.contentLayoutGuide.topAnchor),
      chipStack.bottomAnchor.constraint(equalTo: chipScroll.contentLayoutGuide.bottomAnchor),
      chipStack.heightAnchor.constraint(equalTo: chipScroll.frameLayoutGuide.heightAnchor),
    ])

    for (index, title) in variantTitles.enumerated() {
      // Plain UIButton — Configuration was vertically clipping titles inside the pill.
      let button = UIButton(type: .system)
      button.tag = index
      button.setTitle(title, for: .normal)
      button.setTitleColor(.label, for: .normal)
      button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
      button.titleLabel?.lineBreakMode = .byClipping
      // Keep vertical insets smaller than (height - font) so titles never clip.
      button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
      button.backgroundColor = UIColor.white.withAlphaComponent(0.55)
      button.layer.cornerRadius = 18
      button.layer.cornerCurve = .continuous
      button.clipsToBounds = true
      button.addTarget(self, action: #selector(chipTapped(_:)), for: .touchUpInside)
      button.heightAnchor.constraint(equalToConstant: 40).isActive = true
      chipStack.addArrangedSubview(button)
      chipButtons.append(button)
    }
  }

  private func updateChipSelection() {
    for (index, button) in chipButtons.enumerated() {
      let selected = index == selectedVariantIndex
      button.backgroundColor = selected ? .white : UIColor.white.withAlphaComponent(0.45)
      button.layer.shadowOpacity = selected ? 0.14 : 0
      button.layer.shadowRadius = 6
      button.layer.shadowOffset = CGSize(width: 0, height: 2)
      // No scale transform — it was clipping chip titles against the scroll view.
      button.transform = .identity
    }
    let button = chipButtons[selectedVariantIndex]
    chipScroll.layoutIfNeeded()
    // Pad inside the button bounds so neighbors stay visible without shoving
    // the first/last chip under the screen edge.
    let rect = button.convert(button.bounds.insetBy(dx: -12, dy: 0), to: chipScroll)
    chipScroll.scrollRectToVisible(rect, animated: true)
  }

  @objc private func chipTapped(_ sender: UIButton) {
    selectedVariantIndex = sender.tag
    updateChipSelection()
    let variant = variants[selectedVariantIndex]
    applyBarPinning(for: variant)
    let config = makeConfig(variant: variant)
    let insets = view.safeAreaInsets
    config.insets = SBBEdgeInsets(
      top: insets.top,
      left: insets.left,
      bottom: insets.bottom,
      right: insets.right
    )
    config.sceneColor = UIColor(hex: 0xE8EEF7)
    UIView.performWithoutAnimation {
      bar.configuration = config
      bar.reload(layoutPass: true)
      view.layoutIfNeeded()
    }
  }

  // MARK: - Config

  private func makeItems() -> [SBBBottomBarItem] {
    let home = SBBBottomBarItem(
      key: "home", label: "Home",
      systemImage: "house", activeSystemImage: "house.fill"
    )
    home.badgeValue = 3
    let search = SBBBottomBarItem(key: "search", label: "Search", systemImage: "magnifyingglass")
    let add = SBBBottomBarItem(key: "add", label: "Add", systemImage: "plus")
    add.isFab = true
    let alerts = SBBBottomBarItem(
      key: "alerts", label: "Alerts",
      systemImage: "bell", activeSystemImage: "bell.fill"
    )
    alerts.showsDotBadge = true
    let profile = SBBBottomBarItem(
      key: "profile", label: "Profile",
      systemImage: "person.circle", activeSystemImage: "person.circle.fill"
    )
    return [home, search, add, alerts, profile]
  }

  private func makeConfig(variant: SBBBottomBarVariant) -> SBBSmartBottomBarConfiguration {
    let config = SBBSmartBottomBarConfiguration()
    config.items = makeItems()
    config.variant = variant
    config.activeKey = selectedTab
    config.safeArea = true
    config.colorScheme = .light
    config.breakpoint = 0
    config.sceneColor = UIColor(hex: 0xE8EEF7)
    config.floatingMargin = 16
    config.shadow = true

    let colors = SBBBarColorOverrides()
    switch variant {
    case .material:
      colors.active = UIColor(hex: 0x6750A4)
      colors.label = UIColor(hex: 0x6750A4)
      colors.fab = UIColor(hex: 0x6750A4)
      colors.bar = UIColor(hex: 0xE8DEF8)
      // Contrasting disc on the lavender bar (not the same as bar fill).
      colors.indicator = UIColor(hex: 0xD0BCFF)
      // Fixed labels so every tab keeps a readable title; selection is the filled circle.
      config.materialMode = .fixed
      config.labelPosition = .below
    case .liquidGlass:
      colors.active = UIColor(hex: 0x007AFF)
      colors.label = UIColor(hex: 0x007AFF)
      colors.fab = UIColor(hex: 0xE91E63)
      // Opaque enough that the selection circle reads as a filled disc, not a tiny tint.
      colors.indicator = UIColor(red: 0, green: 122 / 255, blue: 1, alpha: 0.28)
      config.glass.fabPlacement = .raised
      config.glass.intensity = .clear
      config.floatingMargin = 22
    case .floating:
      colors.active = UIColor(hex: 0xFF2D55)
      colors.label = UIColor(hex: 0xFF2D55)
      colors.fab = UIColor(hex: 0xFF2D55)
      colors.indicator = UIColor(hex: 0xFF2D55).withAlphaComponent(0.18)
      colors.bar = .white
      config.floatingMargin = 20
    case .segmented:
      colors.active = UIColor(hex: 0x111111)
      colors.label = UIColor(hex: 0x111111)
      colors.fab = UIColor(hex: 0x111111)
      colors.bar = .white
      colors.background = UIColor(hex: 0xC7C7CC)
      colors.indicator = .white
      config.labelPosition = .below
    case .flat:
      colors.active = UIColor(hex: 0xE91E63)
      colors.label = UIColor(hex: 0xE91E63)
      colors.fab = UIColor(hex: 0xE91E63)
      colors.indicator = UIColor(hex: 0xE91E63).withAlphaComponent(0.16)
      colors.bar = .white
      colors.border = UIColor.black.withAlphaComponent(0.14)
      config.shadow = false
    case .curved:
      colors.active = UIColor(hex: 0xE91E63)
      colors.label = UIColor(hex: 0xE91E63)
      colors.fab = UIColor(hex: 0xE91E63)
      colors.indicator = UIColor(hex: 0xE91E63).withAlphaComponent(0.16)
      colors.bar = .white
    case .notchedFab:
      colors.active = UIColor(hex: 0xFF375F)
      colors.label = UIColor(hex: 0xFF375F)
      colors.fab = UIColor(hex: 0xFF375F)
      colors.indicator = UIColor(hex: 0xFF375F).withAlphaComponent(0.16)
      colors.bar = .white
    case .wave:
      colors.active = UIColor(hex: 0x5B5BD6)
      colors.label = UIColor(hex: 0x5B5BD6)
      colors.fab = UIColor(hex: 0x5B5BD6)
      colors.indicator = UIColor(hex: 0x5B5BD6).withAlphaComponent(0.20)
      colors.bar = .white
    case .sidebar:
      colors.active = UIColor(hex: 0x007AFF)
      colors.label = UIColor(hex: 0x007AFF)
      colors.fab = UIColor(hex: 0x007AFF)
      colors.indicator = UIColor(hex: 0x007AFF).withAlphaComponent(0.16)
      colors.bar = .white
      config.labelPosition = .beside
    }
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

  private func applyBarPinning(for variant: SBBBottomBarVariant) {
    barTop.isActive = false
    if variant == .sidebar {
      // Keep the chip picker readable — rail starts below it.
      barTop = bar.topAnchor.constraint(equalTo: chipScroll.bottomAnchor, constant: 10)
      barTop.isActive = true
      barTrailing.isActive = false
    } else {
      barTrailing.isActive = true
    }
  }
}
