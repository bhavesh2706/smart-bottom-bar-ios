import UIKit

/// Pure UIKit bottom bar — usable from Swift and Objective-C.
///
/// ```objc
/// SBBSmartBottomBarView *bar = [[SBBSmartBottomBarView alloc] initWithFrame:CGRectZero];
/// bar.configuration = config;
/// ```
@objc(SBBSmartBottomBarView)
public final class SmartBottomBarView: UIView {
  @objc public var configuration: SBBSmartBottomBarConfiguration = SBBSmartBottomBarConfiguration() {
    didSet { reload() }
  }

  private var engine: BarEngine?
  private let layoutView = VariantLayoutView()
  private var bottomConstraint: NSLayoutConstraint?
  private var heightConstraint: NSLayoutConstraint?
  private var translateConstraint: NSLayoutConstraint?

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

  public override func layoutSubviews() {
    super.layoutSubviews()
    reload(layoutPass: true)
  }

  public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    super.traitCollectionDidChange(previousTraitCollection)
    reload()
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

    if state.placement == .overlay {
      // Host should pin to bottom; we only size ourselves.
    }

    let withFab = state.wantsFab && state.fab != nil
    let raised = withFab && !(state.variant == .liquidGlass && state.glass.fabPlacement == .embedded)
    let extra = raised ? state.fabExtra : (state.variant == .wave && !withFab ? state.bubbleSize * 0.38 : 0)
    let margin: CGFloat = {
      switch state.variant {
      case .floating, .liquidGlass: return state.floatingMargin
      case .segmented: return 6
      default: return 0
      }
    }()

    let totalHeight = state.barHeight + state.insets.bottom + extra + margin
    heightConstraint?.constant = totalHeight
    layoutMargins = UIEdgeInsets(
      top: 0,
      left: state.insets.left,
      bottom: state.insets.bottom,
      right: state.insets.right
    )

    layoutView.apply(state)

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
    } else {
      BarHelpers.animate(reduceMotion: state.reduceMotion, animations: applyTransform)
    }
  }

  @objc public func select(key: String) {
    let changed = engine?.handlePress(key: key) ?? false
    if configuration.activeKey == nil {
      // uncontrolled — engine updated internal key; refresh
      reload()
    } else if changed {
      // controlled — host should set activeKey via onChange
      reload()
    } else {
      reload()
    }
  }

  @objc public var activeKey: String? {
    get { configuration.activeKey ?? engine?.state.activeKey }
    set {
      configuration.activeKey = newValue
      reload()
    }
  }

  // MARK: - Keyboard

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
