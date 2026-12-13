import UIKit

/// Renders all nine variants with shared tab / FAB primitives.
final class VariantLayoutView: UIView {
  var onSelect: ((String) -> Void)?
  var onLongPress: ((String) -> Void)?

  private let barView = UIView()
  private let contentRow = UIStackView()
  private let indicator = UIView()
  private let bubble = UIView()
  private let lens = UIView()
  private let curveBump = UIView()
  private let notchBite = UIView()
  private let fab = FabButtonView()
  private var itemViews: [BarItemView] = []
  private var indicatorLeading: NSLayoutConstraint?
  private var indicatorWidth: NSLayoutConstraint?
  private var bubbleLeading: NSLayoutConstraint?
  private var lensLeading: NSLayoutConstraint?
  private var lensWidth: NSLayoutConstraint?
  private var barHeightConstraint: NSLayoutConstraint?
  private var barTopConstraint: NSLayoutConstraint?
  private var currentState: BarEngineState?

  override init(frame: CGRect) {
    super.init(frame: frame)
    clipsToBounds = false

    barView.translatesAutoresizingMaskIntoConstraints = false
    barView.clipsToBounds = false
    addSubview(barView)

    curveBump.isHidden = true
    curveBump.translatesAutoresizingMaskIntoConstraints = false
    barView.addSubview(curveBump)

    notchBite.isHidden = true
    notchBite.translatesAutoresizingMaskIntoConstraints = false
    barView.addSubview(notchBite)

    indicator.isHidden = true
    indicator.layer.cornerRadius = 2
    indicator.translatesAutoresizingMaskIntoConstraints = false
    barView.addSubview(indicator)

    lens.isHidden = true
    lens.translatesAutoresizingMaskIntoConstraints = false
    barView.addSubview(lens)

    bubble.isHidden = true
    bubble.translatesAutoresizingMaskIntoConstraints = false
    addSubview(bubble)

    contentRow.axis = .horizontal
    contentRow.alignment = .fill
    contentRow.distribution = .fillEqually
    contentRow.translatesAutoresizingMaskIntoConstraints = false
    barView.addSubview(contentRow)

    fab.isHidden = true
    fab.translatesAutoresizingMaskIntoConstraints = false
    addSubview(fab)
    fab.onTap = { [weak self] in
      guard let key = self?.fab.itemKey else { return }
      self?.onSelect?(key)
    }
    fab.onLongPress = { [weak self] in
      guard let key = self?.fab.itemKey else { return }
      self?.onLongPress?(key)
    }

    let barH = barView.heightAnchor.constraint(equalToConstant: SBBTheme.iosTabHeight)
    barHeightConstraint = barH
    let barTop = barView.topAnchor.constraint(equalTo: topAnchor)
    barTopConstraint = barTop

    let indLeading = indicator.leadingAnchor.constraint(equalTo: barView.leadingAnchor)
    let indWidth = indicator.widthAnchor.constraint(equalToConstant: 28)
    indicatorLeading = indLeading
    indicatorWidth = indWidth

    let bubLeading = bubble.leadingAnchor.constraint(equalTo: leadingAnchor)
    bubbleLeading = bubLeading

    let lensL = lens.leadingAnchor.constraint(equalTo: barView.leadingAnchor, constant: 6)
    let lensW = lens.widthAnchor.constraint(equalToConstant: 40)
    lensLeading = lensL
    lensWidth = lensW

    NSLayoutConstraint.activate([
      barTop,
      barView.leadingAnchor.constraint(equalTo: leadingAnchor),
      barView.trailingAnchor.constraint(equalTo: trailingAnchor),
      barView.bottomAnchor.constraint(equalTo: bottomAnchor),
      barH,
      contentRow.leadingAnchor.constraint(equalTo: barView.leadingAnchor),
      contentRow.trailingAnchor.constraint(equalTo: barView.trailingAnchor),
      contentRow.topAnchor.constraint(equalTo: barView.topAnchor),
      contentRow.bottomAnchor.constraint(equalTo: barView.bottomAnchor),
      indicator.topAnchor.constraint(equalTo: barView.topAnchor),
      indicator.heightAnchor.constraint(equalToConstant: 3),
      indLeading,
      indWidth,
      bubble.topAnchor.constraint(equalTo: topAnchor),
      bubble.widthAnchor.constraint(equalToConstant: SBBTheme.waveBubble),
      bubble.heightAnchor.constraint(equalToConstant: SBBTheme.waveBubble),
      bubLeading,
      lens.topAnchor.constraint(equalTo: barView.topAnchor, constant: 6),
      lens.bottomAnchor.constraint(equalTo: barView.bottomAnchor, constant: -6),
      lensL,
      lensW,
      curveBump.centerXAnchor.constraint(equalTo: barView.centerXAnchor),
      curveBump.bottomAnchor.constraint(equalTo: barView.topAnchor, constant: 18),
      curveBump.widthAnchor.constraint(equalToConstant: 76),
      curveBump.heightAnchor.constraint(equalToConstant: 40),
      notchBite.centerXAnchor.constraint(equalTo: barView.centerXAnchor),
      notchBite.topAnchor.constraint(equalTo: barView.topAnchor, constant: -18),
      notchBite.widthAnchor.constraint(equalToConstant: 66),
      notchBite.heightAnchor.constraint(equalToConstant: 36),
      fab.centerXAnchor.constraint(equalTo: centerXAnchor),
      fab.topAnchor.constraint(equalTo: topAnchor),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError() }

  func apply(_ state: BarEngineState) {
    currentState = state
    let withFab = state.wantsFab && state.fab != nil
    let raisedFab = withFab && !(state.variant == .liquidGlass && state.glass.fabPlacement == .embedded)
    let extra = raisedFab ? state.fabExtra : (state.variant == .wave && !withFab ? state.bubbleSize * 0.38 : 0)

    barHeightConstraint?.constant = state.barHeight
    barTopConstraint?.constant = extra
    backgroundColor = .clear

    // Margins for floating / glass / segmented
    var leading: CGFloat = 0
    var trailing: CGFloat = 0
    var bottom: CGFloat = 0
    switch state.variant {
    case .floating, .liquidGlass:
      leading = state.floatingMargin
      trailing = state.floatingMargin
      bottom = state.floatingMargin
    case .segmented:
      leading = 12
      trailing = 12
      bottom = 0
    default:
      break
    }
    layoutMargins = UIEdgeInsets(top: 0, left: leading, bottom: bottom, right: trailing)

    // Bar chrome
    switch state.variant {
    case .liquidGlass:
      let alpha = BarHelpers.glassOpacity(state.glass.intensity)
      barView.backgroundColor = state.reduceTransparency
        ? state.colors.bar
        : state.colors.glassTint.withAlphaComponent(state.colors.glassTint.cgColor.alpha * alpha)
      let radius = state.glass.cornerRadius.map { CGFloat(truncating: $0) } ?? state.barHeight / 2
      barView.layer.cornerRadius = radius
      barView.layer.borderWidth = 1 / UIScreen.main.scale
      barView.layer.borderColor = state.colors.border.cgColor
      SBBTheme.applyShadow(to: barView.layer, enabled: state.shadow, level: .raised)
    case .floating:
      barView.backgroundColor = state.colors.bar
      barView.layer.cornerRadius = 28
      barView.layer.borderWidth = 0
      SBBTheme.applyShadow(to: barView.layer, enabled: state.shadow, level: .raised)
    case .segmented:
      barView.backgroundColor = state.colors.background
      barView.layer.cornerRadius = state.barHeight / 2
      barView.layer.borderWidth = 0
      SBBTheme.applyShadow(to: barView.layer, enabled: state.shadow, level: .soft)
    case .flat:
      barView.backgroundColor = state.colors.bar
      barView.layer.cornerRadius = 0
      barView.layer.borderWidth = 0
      barView.layer.maskedCorners = []
      // top hairline via border
      barView.layer.borderWidth = 0
      SBBTheme.applyShadow(to: barView.layer, enabled: state.shadow, level: .soft)
    default:
      barView.backgroundColor = state.colors.bar
      barView.layer.cornerRadius = 0
      barView.layer.borderWidth = 0
      SBBTheme.applyShadow(to: barView.layer, enabled: state.shadow, level: .soft)
    }

    curveBump.isHidden = !(state.variant == .curved && withFab)
    if !curveBump.isHidden {
      curveBump.backgroundColor = state.colors.bar
      curveBump.layer.cornerRadius = 38
      SBBTheme.applyShadow(to: curveBump.layer, enabled: state.shadow, level: .soft)
    }

    notchBite.isHidden = !(state.variant == .notchedFab && withFab)
    if !notchBite.isHidden {
      notchBite.backgroundColor = state.sceneColor
      notchBite.layer.cornerRadius = 33
    }

    // Items — left | FAB spacer | right, or a single row (RTL-aware).
    if withFab {
      rebuildItems(
        left: state.rtl ? state.right.reversed() : state.left,
        right: state.rtl ? state.left.reversed() : state.right,
        withCenterSpacer: true,
        state: state
      )
    } else {
      rebuildItems(
        left: BarHelpers.maybeReverse(state.shown, rtl: state.rtl),
        right: [],
        withCenterSpacer: false,
        state: state
      )
    }

    // Indicator / bubble / lens
    indicator.isHidden = !(state.variant == .flat && !withFab)
    bubble.isHidden = !(state.variant == .wave && !withFab)
    lens.isHidden = !(state.variant == .liquidGlass && !withFab)

    layoutIfNeeded()
    updateSelectionChrome(state: state, withFab: withFab, animated: true)

    // FAB
    if withFab, let fabItem = state.fab {
      fab.isHidden = false
      fab.configure(
        item: fabItem,
        active: fabItem.key == state.activeKey,
        colors: state.colors,
        size: state.variant == .liquidGlass && state.glass.fabPlacement == .embedded
          ? min(state.fabSize, state.barHeight - 14)
          : state.fabSize,
        pressFeedback: state.pressFeedback,
        shadow: true
      )
    } else {
      fab.isHidden = true
    }

    // Sidebar: vertical
    if state.variant == .sidebar {
      contentRow.axis = .vertical
      contentRow.distribution = .fill
      widthAnchor.constraint(equalToConstant: state.sidebarWidth).isActive = true
    } else {
      contentRow.axis = .horizontal
      contentRow.distribution = .fillEqually
    }

    accessibilityIdentifier = state.testID
  }

  private func rebuildItems(
    left: [SBBBottomBarItem],
    right: [SBBBottomBarItem],
    withCenterSpacer: Bool,
    state: BarEngineState
  ) {
    contentRow.arrangedSubviews.forEach {
      contentRow.removeArrangedSubview($0)
      $0.removeFromSuperview()
    }
    itemViews.removeAll()

    func make(_ item: SBBBottomBarItem, compact: Bool) -> BarItemView {
      let view = BarItemView()
      view.onTap = { [weak self] in self?.onSelect?(item.key) }
      view.onLongPress = { [weak self] in self?.onLongPress?(item.key) }
      let active = item.key == state.activeKey
      view.configure(
        item: item,
        active: active,
        colors: state.colors,
        labelPosition: state.variant == .wave ? .hidden : state.labelPosition,
        iconSize: state.iconSize,
        badgeMax: state.badgeMax,
        pressFeedback: state.pressFeedback,
        showPill: state.variant == .material,
        compact: compact || state.materialMode == .shifting,
        vertical: state.variant == .sidebar
      )
      // Segmented selected capsule
      if state.variant == .segmented, active {
        view.backgroundColor = state.colors.bar
        view.layer.cornerRadius = max(0, state.barHeight / 2 - 3)
      } else if state.variant == .segmented {
        view.backgroundColor = .clear
        view.layer.cornerRadius = 0
      }
      itemViews.append(view)
      return view
    }

    left.forEach { contentRow.addArrangedSubview(make($0, compact: withCenterSpacer)) }
    if withCenterSpacer {
      let spacer = UIView()
      spacer.translatesAutoresizingMaskIntoConstraints = false
      spacer.widthAnchor.constraint(greaterThanOrEqualToConstant: state.fabSize * 0.9).isActive = true
      contentRow.addArrangedSubview(spacer)
    }
    right.forEach { contentRow.addArrangedSubview(make($0, compact: withCenterSpacer)) }
  }

  private func updateSelectionChrome(state: BarEngineState, withFab: Bool, animated: Bool) {
    let tabs = withFab ? state.left.count + state.right.count + 1 : max(state.shown.count, 1)
    let width = max(barView.bounds.width, bounds.width - layoutMargins.left - layoutMargins.right)
    guard width > 0 else { return }
    let tabWidth = width / CGFloat(tabs)
    var visualIndex = state.visibleIndex
    if state.rtl { visualIndex = tabs - 1 - visualIndex }

    let updates = {
      if !self.indicator.isHidden {
        let indW = min(28, max(16, tabWidth * 0.28))
        self.indicatorWidth?.constant = indW
        self.indicatorLeading?.constant = tabWidth * CGFloat(visualIndex) + (tabWidth - indW) / 2
        self.indicator.backgroundColor = state.colors.indicator
      }
      if !self.bubble.isHidden {
        let bubble = state.bubbleSize
        self.bubble.bounds.size = CGSize(width: bubble, height: bubble)
        self.bubble.layer.cornerRadius = bubble / 2
        self.bubble.backgroundColor = state.colors.bar
        self.bubbleLeading?.constant = tabWidth * CGFloat(visualIndex) + (tabWidth - bubble) / 2
        SBBTheme.applyShadow(to: self.bubble.layer, enabled: true, level: .soft)
        // Active icon overlay on bubble uses first item view tint already in row
      }
      if !self.lens.isHidden {
        let inset: CGFloat = 6
        let lensW = max(40, tabWidth - inset * 2)
        self.lensWidth?.constant = lensW
        self.lensLeading?.constant = tabWidth * CGFloat(visualIndex) + inset
        self.lens.backgroundColor = state.colors.indicator
        self.lens.layer.cornerRadius = max(8, (state.barHeight - inset * 2) / 2)
      }
      self.layoutIfNeeded()
    }

    BarHelpers.animate(reduceMotion: state.reduceMotion || !animated, animations: updates)
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    guard let state = currentState else { return }
    let withFab = state.wantsFab && state.fab != nil
    updateSelectionChrome(state: state, withFab: withFab, animated: false)
  }
}
