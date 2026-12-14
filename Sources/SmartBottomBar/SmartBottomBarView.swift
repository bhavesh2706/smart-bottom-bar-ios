import UIKit

/// Pure UIKit bottom bar — usable from Swift and Objective-C.
@objc(SBBSmartBottomBarView)
public final class SmartBottomBarView: UIView {
  @objc public var configuration: SBBSmartBottomBarConfiguration = SBBSmartBottomBarConfiguration() {
    didSet { reload() }
  }

  private var engine: BarEngine?
  private let layoutView = VariantLayoutView()
  private var heightConstraint: NSLayoutConstraint?
  private var widthConstraint: NSLayoutConstraint?

  public override init(frame: CGRect) {
    super.init(frame: frame)
    commonInit()
  }

  public required init?(coder: NSCoder) {
    super.init(coder: coder)
    commonInit()
  }

  @objc public convenience init(configuration: SBBSmartBottomBarConfiguration) {
    self.init(frame: .zero)
    self.configuration = configuration
  }

  private func commonInit() {
    clipsToBounds = false
    backgroundColor = .clear
    accessibilityTraits = .tabBar

    layoutView.translatesAutoresizingMaskIntoConstraints = false
    addSubview(layoutView)
    layoutView.onSelect = { [weak self] key in
      self?.select(key: key)
    }
    layoutView.onLongPress = { [weak self] key in
      self?.engine?.handleLongPress(key: key)
    }

    let h = heightAnchor.constraint(equalToConstant: SBBTheme.iosTabHeight + 34)
    heightConstraint = h
    let w = widthAnchor.constraint(equalToConstant: SBBTheme.defaultSidebarWidth)
    widthConstraint = w
    w.isActive = false

    NSLayoutConstraint.activate([
      layoutView.leadingAnchor.constraint(equalTo: leadingAnchor),
      layoutView.trailingAnchor.constraint(equalTo: trailingAnchor),
      layoutView.topAnchor.constraint(equalTo: topAnchor),
      layoutView.bottomAnchor.constraint(equalTo: bottomAnchor),
      h,
    ])

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(keyboardWillChange(_:)),
      name: UIResponder.keyboardWillChangeFrameNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(keyboardWillHide(_:)),
      name: UIResponder.keyboardWillHideNotification,
      object: nil
    )
  }

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  public override func didMoveToWindow() {
    super.didMoveToWindow()
    reload()
  }

  public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    super.traitCollectionDidChange(previousTraitCollection)
    reload()
  }

  /// Whether the resolved variant is the vertical sidebar rail.
  @objc public var isSidebarLayout: Bool {
    engine?.state.variant == .sidebar || configuration.variant == .sidebar
  }

  /// Force a rebuild after mutating `configuration` properties in place.
  @objc public func reload(layoutPass: Bool = false) {
    let bounds = window?.bounds ?? UIScreen.main.bounds
    if engine == nil {
      engine = BarEngine(configuration: configuration, trait: traitCollection, bounds: bounds)
    } else {
      engine?.update(configuration: configuration, trait: traitCollection, bounds: bounds)
    }
    guard let state = engine?.state else { return }

    let withFab = state.wantsFab && state.fab != nil
    let raised = withFab && !(state.variant == .liquidGlass && state.glass.fabPlacement == .embedded)
    let cradleOverflow = max(0, state.fabSize * 0.5 - 14)
    let bumpExtra: CGFloat = {
      guard state.variant == .curved, withFab else { return 0 }
      return cradleOverflow
    }()
    let waveExtra: CGFloat = {
      if state.variant != .wave { return 0 }
      return withFab ? cradleOverflow : state.bubbleSize * 0.42
    }()
    let fabExtra: CGFloat = {
      guard raised else { return 0 }
      let base = max(state.fabExtra, state.fabSize * 0.45)
      switch state.variant {
      case .segmented: return state.fabSize * 0.28
      case .material: return state.fabSize * 0.55
      case .curved, .wave: return 0
      default: return base
      }
    }()
    let topExtra = max(fabExtra, waveExtra, bumpExtra)

    let floatMargin: CGFloat = {
      switch state.variant {
      case .liquidGlass: return max(state.floatingMargin, 14)
      case .floating: return max(state.floatingMargin, 14)
      case .segmented: return 10
      default: return 0
      }
    }()

    if state.variant == .sidebar {
      heightConstraint?.isActive = false
      widthConstraint?.constant = state.sidebarWidth + state.insets.left
      widthConstraint?.isActive = true
    } else {
      widthConstraint?.isActive = false
      heightConstraint?.isActive = true
      // Capsule/bar + float gap + home-indicator inset + raised FAB/wave headroom.
      let totalHeight = state.barHeight + state.insets.bottom + topExtra + floatMargin
      heightConstraint?.constant = totalHeight
    }

    layoutView.apply(state)

    let totalHeight = heightConstraint?.constant ?? bounds.height
    let hiddenOffset = totalHeight + 24
    let targetY: CGFloat
    if !state.isVisible, state.translateOnHide {
      targetY = hiddenOffset
    } else if state.offsetByKeyboard {
      targetY = -state.keyboardOffset
    } else {
      targetY = 0
    }

    let applyTransform = {
      self.transform = CGAffineTransform(translationX: 0, y: targetY)
      self.alpha = (!state.isVisible && !state.translateOnHide) ? 0 : 1
      self.isUserInteractionEnabled = state.isVisible
    }
    if layoutPass {
      applyTransform()
      layoutView.layoutIfNeeded()
    } else {
      BarHelpers.animate(reduceMotion: state.reduceMotion, animations: applyTransform) { [weak self] _ in
        // Constraint animation ends on the final frame; rebuild the cup mask there.
        self?.layoutView.layoutIfNeeded()
      }
    }
  }

  @objc public func select(key: String) {
    _ = engine?.handlePress(key: key)
    reload()
  }

  @objc public var activeKey: String? {
    get { configuration.activeKey ?? engine?.state.activeKey }
    set {
      configuration.activeKey = newValue
      reload()
    }
  }

  @objc private func keyboardWillChange(_ note: Notification) {
    guard configuration.keyboardBehavior != .none else { return }
    guard
      let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
    else { return }
    let converted = convert(frame, from: nil)
    let overlap = max(0, bounds.maxY - converted.origin.y)
    engine?.setKeyboard(visible: overlap > 0, height: overlap)
    reload()
  }

  @objc private func keyboardWillHide(_ note: Notification) {
    engine?.setKeyboard(visible: false, height: 0)
    reload()
  }
}
