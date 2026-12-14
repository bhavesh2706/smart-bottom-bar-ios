import UIKit

/// Visual variants — mirrors `react-native-smart-bottom-bars`.
@objc public enum SBBBottomBarVariant: Int, CaseIterable {
  case flat = 0
  case curved
  case floating
  case wave
  case liquidGlass
  case notchedFab
  case material
  case segmented
  case sidebar

  public var name: String {
    switch self {
    case .flat: return "flat"
    case .curved: return "curved"
    case .floating: return "floating"
    case .wave: return "wave"
    case .liquidGlass: return "liquidGlass"
    case .notchedFab: return "notchedFab"
    case .material: return "material"
    case .segmented: return "segmented"
    case .sidebar: return "sidebar"
    }
  }

  public static func from(name: String) -> SBBBottomBarVariant {
    switch name {
    case "curved": return .curved
    case "floating": return .floating
    case "wave": return .wave
    case "liquidGlass": return .liquidGlass
    case "notchedFab": return .notchedFab
    case "material": return .material
    case "segmented": return .segmented
    case "sidebar": return .sidebar
    default: return .flat
    }
  }
}

@objc public enum SBBLabelPosition: Int {
  case below = 0
  case beside
  case hidden
}

@objc public enum SBBColorSchemePreference: Int {
  case auto = 0
  case light
  case dark
}

@objc public enum SBBKeyboardBehavior: Int {
  case hide = 0
  case offset
  case none
}

@objc public enum SBBMaterialMode: Int {
  case fixed = 0
  case shifting
}

@objc public enum SBBGlassIntensity: Int {
  case clear = 0
  case regular
}

@objc public enum SBBBarPlacement: Int {
  case docked = 0
  case overlay
}

@objc public enum SBBFabPlacement: Int {
  case raised = 0
  case embedded
}

@objc public enum SBBHapticEvent: Int {
  case press = 0
  case longPress
  case doubleTap
}

/// Safe-area insets accepted as data (same contract as the RN `insets` prop).
@objc public class SBBEdgeInsets: NSObject {
  @objc public var top: CGFloat = 0
  @objc public var left: CGFloat = 0
  @objc public var bottom: CGFloat = 0
  @objc public var right: CGFloat = 0

  @objc public override init() { super.init() }

  @objc public convenience init(top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat) {
    self.init()
    self.top = top
    self.left = left
    self.bottom = bottom
    self.right = right
  }

  public var uiEdgeInsets: UIEdgeInsets {
    UIEdgeInsets(top: top, left: left, bottom: bottom, right: right)
  }
}

/// Glass capsule options for `liquidGlass`.
@objc public class SBBGlassConfig: NSObject {
  @objc public var intensity: SBBGlassIntensity = .regular
  /// `"auto"` / `"light"` / `"dark"` / hex string. Nil means auto.
  @objc public var tint: String?
  @objc public var cornerRadius: NSNumber?
  @objc public var fabPlacement: SBBFabPlacement = .raised
}

/// Pressed-state feedback. Set `disabled = YES` for none.
@objc public class SBBPressFeedback: NSObject {
  @objc public var disabled: Bool = false
  @objc public var opacity: NSNumber?
  @objc public var scale: NSNumber?
}

/// How the active tab is highlighted (Wave always forces color-only).
@objc public enum SBBSelectionStyle: Int {
  case circle = 0
  case none
}

/// Palette overrides. Top-level keys apply to both schemes; `light` / `dark` refine one.
@objc public class SBBBarColorOverrides: NSObject {
  @objc public var background: UIColor?
  @objc public var bar: UIColor?
  @objc public var scene: UIColor?
  @objc public var active: UIColor?
  @objc public var inactive: UIColor?
  @objc public var label: UIColor?
  @objc public var inactiveLabel: UIColor?
  @objc public var badge: UIColor?
  @objc public var badgeText: UIColor?
  @objc public var indicator: UIColor?
  @objc public var border: UIColor?
  @objc public var glassTint: UIColor?
  @objc public var glassHighlight: UIColor?
  @objc public var fab: UIColor?
  @objc public var fabIcon: UIColor?
  @objc public var light: SBBBarColorOverrides?
  @objc public var dark: SBBBarColorOverrides?
}

public struct ResolvedPalette {
  public var scheme: UIUserInterfaceStyle
  public var background: UIColor
  public var bar: UIColor
  public var scene: UIColor
  public var active: UIColor
  public var inactive: UIColor
  public var label: UIColor
  public var inactiveLabel: UIColor
  public var badge: UIColor
  public var badgeText: UIColor
  public var indicator: UIColor
  public var border: UIColor
  public var glassTint: UIColor
  public var glassHighlight: UIColor
  public var fab: UIColor
  public var fabIcon: UIColor
}

public struct ResolvedInsets {
  public var top: CGFloat
  public var left: CGFloat
  public var bottom: CGFloat
  public var right: CGFloat

  public static let zero = ResolvedInsets(top: 0, left: 0, bottom: 0, right: 0)

  public var uiEdgeInsets: UIEdgeInsets {
    UIEdgeInsets(top: top, left: left, bottom: bottom, right: right)
  }
}
