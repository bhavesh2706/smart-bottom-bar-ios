import UIKit

/// Per-variant bottom bar chrome. Layout rules mirror `react-native-smart-bottom-bars`.
final class VariantLayoutView: UIView {
  var onSelect: ((String) -> Void)?
  var onLongPress: ((String) -> Void)?

  // MARK: - Hierarchy

  private let barView = UIView()
  private let clipHost = UIView()
  private let blurView = UIVisualEffectView(effect: nil)
  private let tintOverlay = UIView()
  /// Full-width rectangular body under shaped tops so side tabs (Profile) never float on the scene.
  private let bodyFill = UIView()
  private var bodyFillTop: NSLayoutConstraint!
  private let highlightBorder = UIView()
  private let contentRow = UIStackView()
  private let leftPod = UIStackView()
  private let rightPod = UIStackView()
  private let gapView = UIView()
  private let indicator = UIView()
  private let lens = UIView()
  private let bubble = UIView()
  private let bubbleIcon = UIImageView()
  private let topHairline = UIView()
  private let fab = FabButtonView()
  /// Perfect circular white cradle behind the Curved FAB (uniform ring).
  private let cradleDisc = UIView()
  private let shapeMask = CAShapeLayer()

  private var itemViews: [BarItemView] = []
  private var currentState: BarEngineState?
  private var lastSignature = ""

  /// Lip of the FAB cup, measured from the top of the bar. Peaks stay above this.
  private static let cradleMouthY: CGFloat = 14
  private static let cradleFillet: CGFloat = 12
  private static let cradleGap: CGFloat = 8

  private static func cradleRadius(fab: CGFloat) -> CGFloat { fab * 0.5 + cradleGap }
  private static func cradleOverflow(fab: CGFloat) -> CGFloat {
    max(0, fab * 0.5 - cradleMouthY)
  }

  private var barTop: NSLayoutConstraint!
  private var barLeading: NSLayoutConstraint!
  private var barTrailing: NSLayoutConstraint!
  private var barBottom: NSLayoutConstraint!
  private var barHeight: NSLayoutConstraint!
  private var barWidth: NSLayoutConstraint!
  private var gapWidth: NSLayoutConstraint!
  private var fabTop: NSLayoutConstraint!
  private var fabCenterX: NSLayoutConstraint!
  private var fabCenterY: NSLayoutConstraint!
  private var cradleSize: NSLayoutConstraint!
  private var cradleCenterY: NSLayoutConstraint!
  private var contentPadLeading: NSLayoutConstraint!
  private var contentPadTrailing: NSLayoutConstraint!
  private var contentPadTop: NSLayoutConstraint!
  private var contentPadBottom: NSLayoutConstraint!
  private var podsEqualWidth: NSLayoutConstraint!

  override init(frame: CGRect) {
    super.init(frame: frame)
    clipsToBounds = false
    backgroundColor = .clear

    setupBarShell()
    setupChrome()
    setupContent()
    setupFab()
    setupConstraints()
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError() }

  // MARK: - Setup

  private func setupBarShell() {
    barView.translatesAutoresizingMaskIntoConstraints = false
    barView.clipsToBounds = false
    addSubview(barView)

    clipHost.translatesAutoresizingMaskIntoConstraints = false
    clipHost.clipsToBounds = true
    barView.addSubview(clipHost)

    blurView.translatesAutoresizingMaskIntoConstraints = false
    blurView.isUserInteractionEnabled = false
    clipHost.addSubview(blurView)

    tintOverlay.translatesAutoresizingMaskIntoConstraints = false
    tintOverlay.isUserInteractionEnabled = false
    clipHost.addSubview(tintOverlay)

    bodyFill.translatesAutoresizingMaskIntoConstraints = false
    bodyFill.isUserInteractionEnabled = false
    bodyFill.isHidden = true
    // Behind clipHost shaped chrome, above clear barView — guarantees full-width fill.
    barView.insertSubview(bodyFill, at: 0)

    highlightBorder.translatesAutoresizingMaskIntoConstraints = false
    highlightBorder.isUserInteractionEnabled = false
    highlightBorder.backgroundColor = .clear
    highlightBorder.layer.borderWidth = 1 / UIScreen.main.scale * 2
    barView.addSubview(highlightBorder)

    topHairline.translatesAutoresizingMaskIntoConstraints = false
    topHairline.isUserInteractionEnabled = false
    topHairline.isHidden = true
    clipHost.addSubview(topHairline)
  }

  private func setupChrome() {
    indicator.translatesAutoresizingMaskIntoConstraints = false
    indicator.layer.cornerRadius = 1.5
    indicator.isHidden = true
    barView.addSubview(indicator)

    lens.translatesAutoresizingMaskIntoConstraints = false
    lens.isHidden = true
    lens.isUserInteractionEnabled = false
    // Behind items, above chrome fill.
    barView.insertSubview(lens, aboveSubview: clipHost)

    bubble.translatesAutoresizingMaskIntoConstraints = false
    bubble.isHidden = true
    bubble.isUserInteractionEnabled = false
    addSubview(bubble)

    bubbleIcon.translatesAutoresizingMaskIntoConstraints = false
    bubbleIcon.contentMode = .scaleAspectFit
    bubble.addSubview(bubbleIcon)
  }

  private func setupContent() {
    for pod in [leftPod, rightPod] {
      pod.axis = .horizontal
      pod.alignment = .fill
      pod.distribution = .fillEqually
      pod.translatesAutoresizingMaskIntoConstraints = false
    }

    gapView.translatesAutoresizingMaskIntoConstraints = false
    gapView.backgroundColor = .clear
    contentRow.backgroundColor = .clear

    contentRow.axis = .horizontal
    contentRow.alignment = .fill
    contentRow.distribution = .fill
    contentRow.translatesAutoresizingMaskIntoConstraints = false
    contentRow.addArrangedSubview(leftPod)
    contentRow.addArrangedSubview(gapView)
    contentRow.addArrangedSubview(rightPod)
    // Content sits ABOVE the masked chrome so labels/badges are never clipped
    // by cornerRadius / shape masks.
    barView.addSubview(contentRow)
  }

  private func setupFab() {
    cradleDisc.translatesAutoresizingMaskIntoConstraints = false
    cradleDisc.isHidden = true
    cradleDisc.isUserInteractionEnabled = false
    cradleDisc.backgroundColor = .white
    addSubview(cradleDisc)

    fab.translatesAutoresizingMaskIntoConstraints = false
    fab.isHidden = true
    addSubview(fab)
    fab.onTap = { [weak self] in
      guard let key = self?.fab.itemKey else { return }
      self?.onSelect?(key)
    }
    fab.onLongPress = { [weak self] in
      guard let key = self?.fab.itemKey else { return }
      self?.onLongPress?(key)
    }
  }

  private func setupConstraints() {
    barTop = barView.topAnchor.constraint(equalTo: topAnchor)
    barLeading = barView.leadingAnchor.constraint(equalTo: leadingAnchor)
    barTrailing = barView.trailingAnchor.constraint(equalTo: trailingAnchor)
    barBottom = barView.bottomAnchor.constraint(equalTo: bottomAnchor)
    barHeight = barView.heightAnchor.constraint(equalToConstant: SBBTheme.iosTabHeight)
    barWidth = barView.widthAnchor.constraint(equalToConstant: SBBTheme.defaultSidebarWidth)
    barWidth.isActive = false

    gapWidth = gapView.widthAnchor.constraint(equalToConstant: SBBTheme.defaultFabSize + 12)
    podsEqualWidth = leftPod.widthAnchor.constraint(equalTo: rightPod.widthAnchor)

    contentPadLeading = contentRow.leadingAnchor.constraint(equalTo: barView.leadingAnchor, constant: 4)
    contentPadTrailing = contentRow.trailingAnchor.constraint(equalTo: barView.trailingAnchor, constant: -4)
    contentPadTop = contentRow.topAnchor.constraint(equalTo: barView.topAnchor)
    contentPadBottom = contentRow.bottomAnchor.constraint(equalTo: barView.bottomAnchor)
    bodyFillTop = bodyFill.topAnchor.constraint(equalTo: barView.topAnchor, constant: 0)

    fabTop = fab.topAnchor.constraint(equalTo: topAnchor)
    fabCenterX = fab.centerXAnchor.constraint(equalTo: centerXAnchor)
    fabCenterY = fab.centerYAnchor.constraint(equalTo: barView.centerYAnchor)
    fabCenterY.isActive = false
    cradleSize = cradleDisc.widthAnchor.constraint(equalToConstant: SBBTheme.defaultFabSize + 16)
    cradleCenterY = cradleDisc.centerYAnchor.constraint(equalTo: fab.centerYAnchor)

    NSLayoutConstraint.activate([
      barTop, barLeading, barTrailing, barBottom, barHeight,
      clipHost.leadingAnchor.constraint(equalTo: barView.leadingAnchor),
      clipHost.trailingAnchor.constraint(equalTo: barView.trailingAnchor),
      clipHost.topAnchor.constraint(equalTo: barView.topAnchor),
      clipHost.bottomAnchor.constraint(equalTo: barView.bottomAnchor),
      blurView.leadingAnchor.constraint(equalTo: clipHost.leadingAnchor),
      blurView.trailingAnchor.constraint(equalTo: clipHost.trailingAnchor),
      blurView.topAnchor.constraint(equalTo: clipHost.topAnchor),
      blurView.bottomAnchor.constraint(equalTo: clipHost.bottomAnchor),
      tintOverlay.leadingAnchor.constraint(equalTo: clipHost.leadingAnchor),
      tintOverlay.trailingAnchor.constraint(equalTo: clipHost.trailingAnchor),
      tintOverlay.topAnchor.constraint(equalTo: clipHost.topAnchor),
      tintOverlay.bottomAnchor.constraint(equalTo: clipHost.bottomAnchor),
      bodyFill.leadingAnchor.constraint(equalTo: barView.leadingAnchor),
      bodyFill.trailingAnchor.constraint(equalTo: barView.trailingAnchor),
      bodyFill.bottomAnchor.constraint(equalTo: barView.bottomAnchor),
      bodyFillTop,
      highlightBorder.leadingAnchor.constraint(equalTo: barView.leadingAnchor),
      highlightBorder.trailingAnchor.constraint(equalTo: barView.trailingAnchor),
      highlightBorder.topAnchor.constraint(equalTo: barView.topAnchor),
      highlightBorder.bottomAnchor.constraint(equalTo: barView.bottomAnchor),
      topHairline.leadingAnchor.constraint(equalTo: clipHost.leadingAnchor),
      topHairline.trailingAnchor.constraint(equalTo: clipHost.trailingAnchor),
      topHairline.topAnchor.constraint(equalTo: clipHost.topAnchor),
      topHairline.heightAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale),
      contentPadLeading, contentPadTrailing, contentPadTop, contentPadBottom,
      gapWidth, podsEqualWidth,
      bubbleIcon.centerXAnchor.constraint(equalTo: bubble.centerXAnchor),
      bubbleIcon.centerYAnchor.constraint(equalTo: bubble.centerYAnchor),
      bubbleIcon.widthAnchor.constraint(equalTo: bubble.widthAnchor, multiplier: 0.42),
      bubbleIcon.heightAnchor.constraint(equalTo: bubbleIcon.widthAnchor),
      fabCenterX, fabTop,
      cradleDisc.centerXAnchor.constraint(equalTo: fab.centerXAnchor),
      cradleCenterY,
      cradleSize,
      cradleDisc.heightAnchor.constraint(equalTo: cradleDisc.widthAnchor),
    ])
  }

  // MARK: - Apply

  func apply(_ state: BarEngineState) {
    currentState = state
    let withFab = state.wantsFab && state.fab != nil
    let embeddedGlassFab = state.variant == .liquidGlass && state.glass.fabPlacement == .embedded
    let raisedFab = withFab && !embeddedGlassFab
    let bumpExtra: CGFloat = {
      guard state.variant == .curved, withFab else { return 0 }
      return Self.cradleOverflow(fab: state.fabSize)
    }()
    let waveExtra: CGFloat = {
      if state.variant != .wave { return 0 }
      return withFab ? Self.cradleOverflow(fab: state.fabSize) : state.bubbleSize * 0.42
    }()
    // Segmented keeps the FAB tighter to the capsule so it doesn't float with a gap.
    let fabLift: CGFloat = {
      guard raisedFab else { return 0 }
      let base = max(state.fabExtra, state.fabSize * 0.45)
      switch state.variant {
      case .segmented: return state.fabSize * 0.28
      case .material: return state.fabSize * 0.55
      case .curved, .wave: return 0
      default: return base
      }
    }()
    let topExtra = max(fabLift, waveExtra, bumpExtra)

    let hMargin: CGFloat
    let bMargin: CGFloat
    switch state.variant {
    case .liquidGlass:
      hMargin = max(state.floatingMargin, 20)
      bMargin = max(state.floatingMargin, 14)
    case .floating:
      hMargin = max(state.floatingMargin, 18)
      bMargin = max(state.floatingMargin, 14)
    case .segmented:
      hMargin = 16
      bMargin = 10
    case .sidebar:
      hMargin = 0
      bMargin = 0
    default:
      hMargin = 0
      bMargin = 0
    }

    let safeBottom = state.insets.bottom

    if state.variant == .sidebar {
      // Host pins the rail (often below a chrome picker); only clear home-indicator.
      barTop.constant = 0
      barLeading.constant = state.insets.left
      barTrailing.isActive = false
      barBottom.constant = -state.insets.bottom
      barHeight.isActive = false
      barWidth.constant = state.sidebarWidth
      barWidth.isActive = true
    } else {
      barWidth.isActive = false
      if !barTrailing.isActive { barTrailing.isActive = true }
      if !barHeight.isActive { barHeight.isActive = true }

      // Shaped cradles paint under the home indicator. Flat/Material match RN:
      // white chrome ends above the inset (no tall empty chin under labels).
      let edgeBleed: Bool = {
        switch state.variant {
        case .curved, .notchedFab, .wave: return true
        default: return false
        }
      }()

      var height = state.barHeight
      var top = topExtra
      if (state.variant == .curved || state.variant == .wave), withFab {
        // Space above the bar equals the FAB overhang. Cup itself stays inside barHeight.
        top = Self.cradleOverflow(fab: state.fabSize)
      } else if state.variant == .wave {
        let amp: CGFloat = 16
        top = max(0, topExtra - amp)
        height += amp
      }
      if edgeBleed {
        height += safeBottom
        barBottom.constant = 0
      } else {
        barBottom.constant = -(bMargin + safeBottom)
      }
      barTop.constant = top
      barHeight.constant = height
      barLeading.constant = hMargin + state.insets.left
      barTrailing.constant = -(hMargin + state.insets.right)
    }

    rebuildIfNeeded(state: state, withFab: withFab, embeddedGlassFab: embeddedGlassFab)
    // Chrome insets after rebuild — rebuild resets stack alignment to `.fill`.
    applyChrome(state)
    applyFab(state: state, withFab: withFab, raisedFab: raisedFab, embeddedGlassFab: embeddedGlassFab, topExtra: topExtra)
    barView.bringSubviewToFront(contentRow)
    barView.bringSubviewToFront(indicator)
    // FAB must stay above the opaque bar chrome (Material was burying it).
    bringSubviewToFront(fab)
    accessibilityIdentifier = state.testID
    setNeedsLayout()
    // First chip tap lays the mask out against the previous variant's bounds,
    // then the height animation finishes without another layout. Refresh once
    // the frame has settled so Wave/Curved are correct on the first selection.
    scheduleShapeRefresh()
  }

  private var shapeRefreshScheduled = false

  private func scheduleShapeRefresh() {
    guard !shapeRefreshScheduled else { return }
    let shaped: Bool = {
      guard let state = currentState else { return false }
      switch state.variant {
      case .wave, .curved, .notchedFab: return true
      default: return false
      }
    }()
    guard shaped else { return }
    shapeRefreshScheduled = true
    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      self.shapeRefreshScheduled = false
      guard let state = self.currentState else { return }
      self.layoutIfNeeded()
      self.updateShapeMask(for: state)
    }
  }

  private func applyChrome(_ state: BarEngineState) {
    blurView.isHidden = true
    blurView.effect = nil
    tintOverlay.isHidden = false
    highlightBorder.isHidden = true
    topHairline.isHidden = true
    bodyFill.isHidden = true
    bodyFillTop.constant = 0
    clipHost.layer.mask = nil
    barView.layer.mask = nil
    barView.backgroundColor = .clear
    contentPadTop.constant = 0
    let bleedBottom = state.insets.bottom
    contentPadBottom.constant = 0
    contentRow.alignment = .fill
    leftPod.alignment = .fill
    rightPod.alignment = .fill

    switch state.variant {
    case .liquidGlass:
      let radius = state.glass.cornerRadius.map { CGFloat(truncating: $0) } ?? state.barHeight / 2
      blurView.isHidden = state.reduceTransparency
      if !state.reduceTransparency {
        blurView.effect = UIBlurEffect(style: .systemThinMaterialLight)
      }
      let clear = state.glass.intensity == .clear
      tintOverlay.backgroundColor = state.reduceTransparency
        ? state.colors.bar
        : UIColor.white.withAlphaComponent(clear ? 0.18 : 0.32)
      highlightBorder.isHidden = false
      highlightBorder.layer.borderWidth = 1.5
      highlightBorder.layer.borderColor = UIColor.white.withAlphaComponent(0.92).cgColor
      highlightBorder.layer.cornerRadius = radius
      highlightBorder.layer.cornerCurve = .continuous
      applyCorner(radius)
      SBBTheme.applyShadow(to: barView.layer, enabled: true, level: .raised)
      contentPadLeading.constant = 10
      contentPadTrailing.constant = -10
      // Room for 36pt selection disc above the icon; keep bottom of capsule tight.
      contentPadTop.constant = 8
      contentPadBottom.constant = -4
      contentRow.alignment = .fill

    case .floating:
      applyCorner(28)
      tintOverlay.backgroundColor = .white
      SBBTheme.applyShadow(to: barView.layer, enabled: true, level: .raised)
      contentPadLeading.constant = 6
      contentPadTrailing.constant = -6
      contentPadTop.constant = 8
      contentPadBottom.constant = -4
      contentRow.alignment = .fill

    case .segmented:
      applyCorner(state.barHeight / 2)
      tintOverlay.backgroundColor = UIColor(hex: 0xC7C7CC)
      SBBTheme.applyShadow(to: barView.layer, enabled: true, level: .soft)
      contentPadLeading.constant = 6
      contentPadTrailing.constant = -6
      contentPadTop.constant = 6
      contentPadBottom.constant = -4
      contentRow.alignment = .fill

    case .flat:
      applyCorner(0)
      tintOverlay.backgroundColor = .white
      topHairline.isHidden = false
      topHairline.backgroundColor = UIColor.black.withAlphaComponent(0.12)
      SBBTheme.applyShadow(to: barView.layer, enabled: false)
      contentPadLeading.constant = 0
      contentPadTrailing.constant = 0
      // Bar sits above safe area (see edgeBleed). Center icon+label in the chrome.
      contentPadTop.constant = 6
      contentPadBottom.constant = -4
      contentRow.alignment = .fill
      leftPod.alignment = .fill
      rightPod.alignment = .fill

    case .material:
      applyCorner(0)
      tintOverlay.backgroundColor = state.colors.bar
      SBBTheme.applyShadow(to: barView.layer, enabled: true, level: .soft)
      contentPadLeading.constant = 6
      contentPadTrailing.constant = -6
      contentPadTop.constant = 6
      contentPadBottom.constant = -4
      contentRow.alignment = .fill
      leftPod.alignment = .fill
      rightPod.alignment = .fill

    case .curved, .notchedFab, .wave:
      applyCorner(0)
      tintOverlay.backgroundColor = state.colors.bar
      bodyFill.isHidden = false
      bodyFill.backgroundColor = state.colors.bar
      let shadowOn = state.variant != .notchedFab && state.shadow
      SBBTheme.applyShadow(to: barView.layer, enabled: shadowOn, level: .soft)
      contentPadLeading.constant = 2
      contentPadTrailing.constant = -2
      contentPadBottom.constant = -(max(bleedBottom, 0) + 2)
      contentRow.alignment = .bottom
      leftPod.alignment = .bottom
      rightPod.alignment = .bottom
      if state.variant != .curved { cradleDisc.isHidden = true }
      if state.variant == .curved, state.wantsFab, state.fab != nil {
        cradleDisc.isHidden = true
        bodyFill.isHidden = true
        contentPadTop.constant = Self.cradleMouthY
      } else if state.variant == .wave {
        let withFab = state.wantsFab && state.fab != nil
        bodyFill.isHidden = true
        cradleDisc.isHidden = true
        bubble.isHidden = true
        contentPadTop.constant = withFab ? Self.cradleMouthY : 6
      } else if state.variant == .notchedFab {
        bodyFillTop.constant = 0
        contentPadTop.constant = 8
      }
      // Shape mask applied in layoutSubviews once bounds are known.

    case .sidebar:
      applyCorner(0)
      tintOverlay.backgroundColor = .white
      topHairline.isHidden = true
      highlightBorder.isHidden = false
      highlightBorder.layer.borderWidth = 0
      highlightBorder.layer.shadowOpacity = 0
      barView.layer.shadowOpacity = 0
      barView.layer.borderWidth = 0
      clipHost.layer.borderWidth = 1 / UIScreen.main.scale
      clipHost.layer.borderColor = UIColor.black.withAlphaComponent(0.1).cgColor
      contentPadLeading.constant = 8
      contentPadTrailing.constant = -8
      contentPadTop.constant = 24
      contentPadBottom.constant = -24
    }
  }

  private func applyCorner(_ radius: CGFloat) {
    for view in [clipHost, blurView, tintOverlay, highlightBorder] {
      view.layer.cornerRadius = radius
      view.layer.cornerCurve = .continuous
    }
    clipHost.clipsToBounds = true
    clipHost.layer.borderWidth = 0
    barView.layer.cornerRadius = radius
    barView.clipsToBounds = false
  }

  /// Distinct top-edge geometry for curved / notch / wave.
  /// Path uses bar midX only — selection never changes the silhouette.
  private func updateShapeMask(for state: BarEngineState) {
    let bounds = clipHost.bounds
    guard bounds.width > 1, bounds.height > 1 else { return }

    let withFab = state.wantsFab && state.fab != nil
    let midX = bounds.midX
    let path: UIBezierPath

    switch state.variant {
    case .curved where withFab:
      path = Self.smoothCradlePath(
        in: bounds,
        centerX: midX,
        mouthY: Self.cradleMouthY,
        radius: Self.cradleRadius(fab: state.fabSize),
        fillet: Self.cradleFillet,
        sideAmplitude: 0
      )
    case .notchedFab where withFab:
      path = Self.notchPath(in: bounds, notchRadius: state.fabSize * 0.62, midX: midX)
    case .wave:
      path = Self.smoothCradlePath(
        in: bounds,
        centerX: midX,
        mouthY: withFab ? Self.cradleMouthY : 14,
        radius: withFab ? Self.cradleRadius(fab: state.fabSize) : 0,
        fillet: Self.cradleFillet,
        sideAmplitude: withFab ? 8 : 12
      )
    default:
      clipHost.layer.mask = nil
      barView.layer.shadowPath = nil
      shapeMask.fillRule = .nonZero
      return
    }

    CATransaction.begin()
    CATransaction.setDisableActions(true)
    shapeMask.frame = bounds
    shapeMask.path = path.cgPath
    shapeMask.fillRule = .nonZero
    clipHost.layer.mask = shapeMask
    CATransaction.commit()
    if state.shadow, state.variant == .wave || state.variant == .curved {
      barView.layer.shadowPath = path.cgPath
    } else if state.variant == .notchedFab {
      barView.layer.shadowPath = nil
    }
  }

  private static func notchPath(in rect: CGRect, notchRadius: CGFloat, midX: CGFloat) -> UIBezierPath {
    let w = rect.width
    let h = rect.height
    let r = notchRadius + 2
    let path = UIBezierPath()
    path.move(to: .zero)
    path.addLine(to: CGPoint(x: midX - r, y: 0))
    path.addArc(
      withCenter: CGPoint(x: midX, y: 0),
      radius: r,
      startAngle: .pi,
      endAngle: 0,
      clockwise: false
    )
    path.addLine(to: CGPoint(x: w, y: 0))
    path.addLine(to: CGPoint(x: w, y: h))
    path.addLine(to: CGPoint(x: 0, y: h))
    path.close()
    return path
  }

  /// Smooth FAB cup: circular arc with fillet shoulders (no sharp corner).
  /// `sideAmplitude` > 0 adds matching hills on Home and Profile. Selection is not an input.
  private static func smoothCradlePath(
    in rect: CGRect,
    centerX: CGFloat,
    mouthY: CGFloat,
    radius: CGFloat,
    fillet: CGFloat,
    sideAmplitude: CGFloat
  ) -> UIBezierPath {
    let w = rect.width
    let h = rect.height
    let path = UIBezierPath()
    let y0 = max(2, mouthY)

    guard radius > 4 else {
      path.move(to: CGPoint(x: 0, y: y0))
      addSideHill(path, from: 0, to: w, base: y0, amplitude: sideAmplitude)
      path.addLine(to: CGPoint(x: w, y: h))
      path.addLine(to: CGPoint(x: 0, y: h))
      path.close()
      return path
    }

    let R = radius
    let f = min(fillet, R * 0.45)
    let cx = centerX
    let fx = cx - sqrt(R * (R + 2 * f))
    let filletY = y0 + f
    let dist = R + f
    let contact = CGPoint(
      x: cx + ((fx - cx) / dist) * R,
      y: y0 + (f / dist) * R
    )
    let leftFillet = CGPoint(x: fx, y: filletY)
    let rightFillet = CGPoint(x: 2 * cx - fx, y: filletY)
    let rightContact = CGPoint(x: 2 * cx - contact.x, y: contact.y)

    path.move(to: CGPoint(x: 0, y: y0))
    addSideHill(path, from: 0, to: fx, base: y0, amplitude: sideAmplitude)

    let leftEnd = atan2(contact.y - leftFillet.y, contact.x - leftFillet.x)
    path.addArc(
      withCenter: leftFillet,
      radius: f,
      startAngle: -.pi / 2,
      endAngle: leftEnd,
      clockwise: true
    )

    let big = CGPoint(x: cx, y: y0)
    let a0 = atan2(contact.y - big.y, contact.x - big.x)
    let a1 = atan2(rightContact.y - big.y, rightContact.x - big.x)
    // Same direction as the proven downward semicircle (clockwise: false, π → 0).
    path.addArc(withCenter: big, radius: R, startAngle: a0, endAngle: a1, clockwise: false)

    let rightStart = atan2(rightContact.y - rightFillet.y, rightContact.x - rightFillet.x)
    path.addArc(
      withCenter: rightFillet,
      radius: f,
      startAngle: rightStart,
      endAngle: -.pi / 2,
      clockwise: true
    )

    addSideHill(path, from: rightFillet.x, to: w, base: y0, amplitude: sideAmplitude)
    path.addLine(to: CGPoint(x: w, y: h))
    path.addLine(to: CGPoint(x: 0, y: h))
    path.close()
    return path
  }

  /// Hill that starts and ends flat so it meets the cradle lip without a kink.
  private static func addSideHill(
    _ path: UIBezierPath,
    from x0: CGFloat,
    to x1: CGFloat,
    base: CGFloat,
    amplitude: CGFloat
  ) {
    let span = x1 - x0
    guard span > 8, amplitude > 0.5 else {
      path.addLine(to: CGPoint(x: max(x0, x1), y: base))
      return
    }
    let steps = 40
    for i in 1...steps {
      let t = CGFloat(i) / CGFloat(steps)
      let x = x0 + span * t
      let y = base - amplitude * (1 - cos(.pi * 2 * t)) / 2
      path.addLine(to: CGPoint(x: min(x1, x), y: max(1, y)))
    }
  }

  private func rebuildIfNeeded(state: BarEngineState, withFab: Bool, embeddedGlassFab: Bool) {
    let isSidebar = state.variant == .sidebar
    let leftItems: [SBBBottomBarItem]
    let rightItems: [SBBBottomBarItem]

    if isSidebar {
      // Rail: FAB (if any) then remaining tabs top → bottom.
      var rail = BarHelpers.maybeReverse(state.shown, rtl: state.rtl)
      if withFab, let fabItem = state.fab {
        rail.removeAll { $0.key == fabItem.key }
        rail.insert(fabItem, at: 0)
      }
      leftItems = rail
      rightItems = []
    } else if withFab {
      leftItems = state.rtl ? state.right.reversed() : state.left
      rightItems = state.rtl ? state.left.reversed() : state.right
    } else {
      leftItems = BarHelpers.maybeReverse(state.shown, rtl: state.rtl)
      rightItems = []
    }

    let signature = [
      state.variant.name,
      withFab ? "fab" : "nofab",
      embeddedGlassFab ? "embed" : "raise",
      leftItems.map(\.key).joined(separator: "-"),
      rightItems.map(\.key).joined(separator: "-"),
    ].joined(separator: "|")

    let structureChanged = signature != lastSignature
    if structureChanged {
      lastSignature = signature
      clearPods()
      itemViews.removeAll()

      if isSidebar {
        contentRow.axis = .vertical
        contentRow.distribution = .fill
        contentRow.alignment = .fill
        leftPod.axis = .vertical
        leftPod.distribution = .equalSpacing
        leftPod.alignment = .fill
        leftPod.spacing = 16
        gapView.isHidden = true
        rightPod.isHidden = true
        podsEqualWidth.isActive = false
        leftItems.forEach { item in
          let cell = makeItem(item, state: state, compact: false, vertical: true)
          cell.setContentHuggingPriority(.required, for: .vertical)
          cell.setContentCompressionResistancePriority(.required, for: .vertical)
          cell.heightAnchor.constraint(greaterThanOrEqualToConstant: 72).isActive = true
          leftPod.addArrangedSubview(cell)
        }
      } else {
        contentRow.axis = .horizontal
        contentRow.distribution = .fill
        contentRow.alignment = .fill
        leftPod.axis = .horizontal
        leftPod.distribution = .fillEqually
        leftPod.alignment = .fill
        rightPod.axis = .horizontal
        rightPod.distribution = .fillEqually
        rightPod.alignment = .fill
        // Only Material shifting hides inactive labels; FAB layouts still show all labels.
        let compactLabels = state.variant == .material && state.materialMode == .shifting
        if withFab {
          gapView.isHidden = false
          rightPod.isHidden = false
          podsEqualWidth.isActive = true
          let gap: CGFloat
          if embeddedGlassFab {
            gap = min(state.fabSize, state.barHeight - 14) + 16
          } else {
            gap = state.fabSize + 12
          }
          gapWidth.constant = gap
          leftItems.forEach { leftPod.addArrangedSubview(makeItem($0, state: state, compact: compactLabels, vertical: false)) }
          rightItems.forEach { rightPod.addArrangedSubview(makeItem($0, state: state, compact: compactLabels, vertical: false)) }
        } else {
          gapView.isHidden = true
          rightPod.isHidden = true
          podsEqualWidth.isActive = false
          leftItems.forEach { leftPod.addArrangedSubview(makeItem($0, state: state, compact: compactLabels, vertical: false)) }
        }
      }
    } else {
      let compactLabels = state.variant == .material && state.materialMode == .shifting
      refreshItems(state: state, compact: compactLabels, vertical: isSidebar)
    }
  }

  private func clearPods() {
    for pod in [leftPod, rightPod] {
      pod.arrangedSubviews.forEach {
        pod.removeArrangedSubview($0)
        $0.removeFromSuperview()
      }
    }
  }

  private func makeItem(
    _ item: SBBBottomBarItem,
    state: BarEngineState,
    compact: Bool,
    vertical: Bool
  ) -> BarItemView {
    let view = BarItemView()
    view.onTap = { [weak self] in self?.onSelect?(item.key) }
    view.onLongPress = { [weak self] in self?.onLongPress?(item.key) }
    configure(view, item: item, state: state, compact: compact, vertical: vertical)
    itemViews.append(view)
    return view
  }

  private func refreshItems(state: BarEngineState, compact: Bool, vertical: Bool) {
    for view in itemViews {
      guard let item = state.shown.first(where: { $0.key == view.itemKey })
        ?? state.fab.flatMap({ $0.key == view.itemKey ? $0 : nil })
      else { continue }
      configure(view, item: item, state: state, compact: compact, vertical: vertical)
    }
  }

  private func configure(
    _ view: BarItemView,
    item: SBBBottomBarItem,
    state: BarEngineState,
    compact: Bool,
    vertical: Bool
  ) {
    let active = item.key == state.activeKey
    let hideLabel = state.variant == .wave && !(state.wantsFab && state.fab != nil)
    // Wave / Curved+FAB: color-only — selection circles were morphing chrome (esp. Profile).
    let showCircle: Bool = {
      switch state.variant {
      case .sidebar, .wave: return false
      case .curved where state.wantsFab && state.fab != nil: return false
      case .flat, .curved, .floating, .liquidGlass, .notchedFab, .material, .segmented:
        return state.config.selectionStyle != .none
      }
    }()
    let pinBottom: Bool = {
      switch state.variant {
      case .curved, .notchedFab, .wave: return true
      default: return false
      }
    }()
    view.configure(
      item: item,
      active: active,
      colors: state.colors,
      labelPosition: hideLabel ? .hidden : state.labelPosition,
      iconSize: state.iconSize,
      badgeMax: state.badgeMax,
      pressFeedback: state.pressFeedback,
      showSelectionCircle: showCircle,
      labelFont: state.config.labelFont,
      activeLabelFont: state.config.activeLabelFont,
      itemFont: item.font,
      itemActiveFont: item.activeFont,
      selectionFill: item.selectedBackgroundColor,
      compact: compact,
      vertical: vertical,
      pinToBottom: pinBottom
    )
    // Intrinsic-height cells when bottom-pinned so they don't stretch and
    // shove the selection disc into the bar's top edge.
    view.setContentHuggingPriority(pinBottom ? .required : .defaultLow, for: .vertical)
    view.setContentCompressionResistancePriority(.required, for: .vertical)
    view.backgroundColor = .clear
    view.layer.cornerRadius = 0
    view.layer.shadowOpacity = 0
  }

  private func applyFab(
    state: BarEngineState,
    withFab: Bool,
    raisedFab: Bool,
    embeddedGlassFab: Bool,
    topExtra: CGFloat
  ) {
    guard withFab, let fabItem = state.fab, state.variant != .sidebar else {
      // Sidebar draws FAB as a normal rail item.
      fab.isHidden = true
      cradleDisc.isHidden = true
      return
    }

    fab.isHidden = false
    let size: CGFloat
    if embeddedGlassFab {
      size = min(state.fabSize, state.barHeight - 14)
      fabTop.isActive = false
      fabCenterY.isActive = true
      cradleDisc.isHidden = true
    } else {
      size = state.fabSize
      fabCenterY.isActive = false
      fabTop.isActive = true
      if state.variant == .curved || state.variant == .wave {
        cradleDisc.isHidden = true
        // Concentric with the cup: center sits on the mouth line.
        let overflow = Self.cradleOverflow(fab: size)
        fabTop.constant = overflow + Self.cradleMouthY - size * 0.5
      } else {
        cradleDisc.isHidden = true
        let overlap = state.variant == .segmented ? size * 0.72 : size * 0.58
        fabTop.constant = max(2, topExtra - overlap)
      }
    }

    fab.configure(
      item: fabItem,
      active: fabItem.key == state.activeKey,
      colors: state.colors,
      size: size,
      pressFeedback: state.pressFeedback,
      shadow: false
    )
    if state.variant == .curved || state.variant == .wave {
      SBBTheme.applyShadow(to: fab.layer, enabled: true, level: .soft)
    } else {
      SBBTheme.applyShadow(to: fab.layer, enabled: true, level: .raised)
    }
    bringSubviewToFront(fab)
  }

  // MARK: - Selection chrome (lens / indicator / bubble)

  override func layoutSubviews() {
    super.layoutSubviews()
    guard let state = currentState else { return }
    updateShapeMask(for: state)
    updateSelectionChrome(state: state, animated: false)
  }

  private func updateSelectionChrome(state: BarEngineState, animated: Bool) {
    let withFab = state.wantsFab && state.fab != nil
    // Flat underline only when there is no FAB (circle already marks selection with FAB).
    let showIndicator = state.variant == .flat && !withFab
    // Item-level selectionCircle fills the tab slot — no tiny glass lens.
    let showLens = false
    let showBubble = state.variant == .wave && !withFab

    indicator.isHidden = !showIndicator
    lens.isHidden = !showLens
    bubble.isHidden = !showBubble

    let activeView = itemViews.first { $0.itemKey == state.activeKey }

    let updates = {
      if showIndicator, let activeView {
        let frame = activeView.convert(activeView.bounds, to: self.barView)
        let width = min(28, max(16, frame.width * 0.35))
        self.indicator.frame = CGRect(
          x: frame.midX - width / 2,
          y: self.contentRow.frame.minY,
          width: width,
          height: 3
        )
        self.indicator.backgroundColor = state.colors.indicator
      }

      if showBubble {
        let size = state.bubbleSize
        if let activeView {
          let frame = activeView.convert(activeView.bounds, to: self)
          self.bubble.frame = CGRect(
            x: frame.midX - size / 2,
            y: self.barView.frame.minY - size * 0.55,
            width: size,
            height: size
          )
        }
        self.bubble.backgroundColor = state.colors.bar
        self.bubble.layer.cornerRadius = size / 2
        SBBTheme.applyShadow(to: self.bubble.layer, enabled: true, level: .soft)

        if let item = state.shown.first(where: { $0.key == state.activeKey }) {
          let image = item.activeIcon ?? item.icon
          self.bubbleIcon.image = image?.withRenderingMode(.alwaysTemplate)
          self.bubbleIcon.tintColor = item.activeColor ?? state.colors.active
        }

        for view in self.itemViews {
          view.alpha = view.itemKey == state.activeKey ? 0.15 : (view.isEnabled ? 1 : 0.4)
        }
      } else {
        for view in self.itemViews where view.isEnabled {
          view.alpha = 1
        }
      }
    }

    if animated, !state.reduceMotion {
      UIView.animate(withDuration: 0.28, delay: 0, options: [.beginFromCurrentState, .curveEaseInOut], animations: updates)
    } else {
      updates()
    }
  }
}
