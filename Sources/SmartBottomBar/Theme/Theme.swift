import UIKit

public enum SBBTheme {
  public static let minHit: CGFloat = 44
  /// Content height only (safe-area inset is added separately for edge-bleed styles).
  /// Kept near the RN twin so labels aren't stranded above a tall empty chin.
  public static let iosTabHeight: CGFloat = 56
  /// Wave / Curved / Notched need a little more for the cradle mouth + labels.
  public static let defaultBarHeight: CGFloat = 64
  public static let materialBarHeight: CGFloat = 70
  public static let segmentedHeight: CGFloat = 68
  public static let defaultFabSize: CGFloat = 56
  public static let defaultIconSize: CGFloat = 24
  public static let defaultSidebarWidth: CGFloat = 84
  public static let floatingMargin: CGFloat = 12
  public static let waveBubble: CGFloat = 64
  public static let notchRadius: CGFloat = 36
  public static let defaultAnimationDuration: TimeInterval = 0.22
  /// Selection disc around the icon — never scales with the full cell height.
  public static let selectionCircleSize: CGFloat = 32

  public static func defaultBarHeight(for variant: SBBBottomBarVariant) -> CGFloat {
    switch variant {
    case .material: return materialBarHeight
    case .segmented: return segmentedHeight
    // Icon-well (36) + label gap (6) + label (~12) + chrome pads ≈ 66+.
    case .flat: return 66
    case .floating: return 74
    case .liquidGlass: return 76
    case .curved, .notchedFab, .wave, .sidebar: return defaultBarHeight
    }
  }

  public static func defaultShadow(for variant: SBBBottomBarVariant) -> Bool {
    switch variant {
    case .floating, .liquidGlass, .material, .curved, .notchedFab, .wave:
      return true
    case .flat, .segmented, .sidebar:
      return false
    }
  }

  public static func applyShadow(to layer: CALayer, enabled: Bool, level: ShadowLevel = .soft) {
    guard enabled else {
      layer.shadowOpacity = 0
      layer.shadowRadius = 0
      layer.shadowOffset = .zero
      layer.shadowPath = nil
      layer.masksToBounds = false
      return
    }
    layer.shadowColor = UIColor.black.cgColor
    layer.masksToBounds = false
    switch level {
    case .raised:
      layer.shadowOpacity = 0.22
      layer.shadowRadius = 16
      layer.shadowOffset = CGSize(width: 0, height: 8)
    case .soft:
      layer.shadowOpacity = 0.12
      layer.shadowRadius = 10
      layer.shadowOffset = CGSize(width: 0, height: 4)
    }
  }

  public enum ShadowLevel {
    case soft
    case raised
  }
}

public enum SBBPalette {
  private static let light = ResolvedPalette(
    scheme: .light,
    background: UIColor(hex: 0xF2F2F7),
    bar: .white,
    scene: UIColor(hex: 0xF2F2F7),
    active: UIColor(hex: 0x007AFF),
    inactive: UIColor(hex: 0x636366),
    label: UIColor(hex: 0x007AFF),
    inactiveLabel: UIColor(hex: 0x3A3A3C),
    badge: UIColor(hex: 0xFF3B30),
    badgeText: .white,
    indicator: UIColor(hex: 0x007AFF),
    border: UIColor(white: 0.24, alpha: 0.18),
    glassTint: UIColor(white: 1, alpha: 0.78),
    glassHighlight: UIColor(white: 1, alpha: 0.95),
    fab: UIColor(hex: 0x007AFF),
    fabIcon: .white
  )

  private static let dark = ResolvedPalette(
    scheme: .dark,
    background: .black,
    bar: UIColor(hex: 0x1C1C1E),
    scene: .black,
    active: UIColor(hex: 0x0A84FF),
    inactive: UIColor(hex: 0x8E8E93),
    label: UIColor(hex: 0x0A84FF),
    inactiveLabel: UIColor(hex: 0xAEAEB2),
    badge: UIColor(hex: 0xFF453A),
    badgeText: .white,
    indicator: UIColor(hex: 0x0A84FF),
    border: UIColor(white: 0.33, alpha: 0.55),
    glassTint: UIColor(white: 0.17, alpha: 0.82),
    glassHighlight: UIColor(white: 1, alpha: 0.38),
    fab: UIColor(hex: 0x0A84FF),
    fabIcon: .white
  )

  public static func palette(
    scheme: UIUserInterfaceStyle,
    variant: SBBBottomBarVariant
  ) -> ResolvedPalette {
    let base = scheme == .dark ? dark : light
    switch variant {
    case .material:
      if scheme == .dark {
        var p = dark
        p.bar = UIColor(hex: 0x2B2930)
        p.active = UIColor(hex: 0xD0BCFF)
        p.label = UIColor(hex: 0xE6E0E9)
        p.inactive = UIColor(hex: 0xCAC4D0)
        p.inactiveLabel = UIColor(hex: 0xCAC4D0)
        p.indicator = UIColor(hex: 0x4A4458)
        p.fab = UIColor(hex: 0xD0BCFF)
        p.fabIcon = UIColor(hex: 0x381E72)
        return p
      }
      var p = light
      p.bar = UIColor(hex: 0xF7F2FA)
      p.active = UIColor(hex: 0x6750A4)
      p.label = UIColor(hex: 0x1D1B20)
      p.inactive = UIColor(hex: 0x49454F)
      p.inactiveLabel = UIColor(hex: 0x49454F)
      p.indicator = UIColor(hex: 0xD0BCFF)
      p.fab = UIColor(hex: 0x6750A4)
      return p
    case .liquidGlass:
      if scheme == .dark {
        var p = dark
        p.active = UIColor(hex: 0x409CFF)
        p.label = UIColor(hex: 0x409CFF)
        p.inactive = UIColor(hex: 0xD1D1D6)
        p.inactiveLabel = UIColor(hex: 0xD1D1D6)
        p.indicator = UIColor(white: 1, alpha: 0.14)
        p.border = UIColor(white: 1, alpha: 0.12)
        p.glassTint = UIColor(white: 0.11, alpha: 0.84)
        p.glassHighlight = UIColor(white: 1, alpha: 0.35)
        p.bar = UIColor(hex: 0x1C1C1E)
        return p
      }
      var p = light
      p.inactive = UIColor(hex: 0x3C3C43)
      p.inactiveLabel = UIColor(hex: 0x3C3C43)
      p.indicator = UIColor(red: 0, green: 122 / 255, blue: 1, alpha: 0.12)
      p.border = UIColor(white: 0, alpha: 0.08)
      p.glassTint = UIColor(white: 1, alpha: 0.86)
      p.glassHighlight = UIColor(white: 1, alpha: 0.95)
      return p
    default:
      return base
    }
  }

  public static func resolve(
    preference: SBBColorSchemePreference,
    trait: UITraitCollection,
    variant: SBBBottomBarVariant,
    overrides: SBBBarColorOverrides?
  ) -> ResolvedPalette {
    let scheme: UIUserInterfaceStyle
    switch preference {
    case .light: scheme = .light
    case .dark: scheme = .dark
    case .auto:
      scheme = trait.userInterfaceStyle == .dark ? .dark : .light
    }
    var palette = Self.palette(scheme: scheme, variant: variant)
    apply(overrides, to: &palette)
    let schemeOverrides = scheme == .dark ? overrides?.dark : overrides?.light
    apply(schemeOverrides, to: &palette)
    palette.scheme = scheme
    return palette
  }

  private static func apply(_ o: SBBBarColorOverrides?, to p: inout ResolvedPalette) {
    guard let o else { return }
    if let v = o.background { p.background = v }
    if let v = o.bar { p.bar = v }
    if let v = o.scene { p.scene = v }
    if let v = o.active { p.active = v }
    if let v = o.inactive { p.inactive = v }
    if let v = o.label { p.label = v }
    if let v = o.inactiveLabel { p.inactiveLabel = v }
    if let v = o.badge { p.badge = v }
    if let v = o.badgeText { p.badgeText = v }
    if let v = o.indicator { p.indicator = v }
    if let v = o.border { p.border = v }
    if let v = o.glassTint { p.glassTint = v }
    if let v = o.glassHighlight { p.glassHighlight = v }
    if let v = o.fab { p.fab = v }
    if let v = o.fabIcon { p.fabIcon = v }
  }
}

public extension UIColor {
  convenience init(hex: UInt32, alpha: CGFloat = 1) {
    self.init(
      red: CGFloat((hex >> 16) & 0xFF) / 255,
      green: CGFloat((hex >> 8) & 0xFF) / 255,
      blue: CGFloat(hex & 0xFF) / 255,
      alpha: alpha
    )
  }
}
