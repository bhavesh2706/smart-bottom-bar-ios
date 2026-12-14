import UIKit

/// Full configuration — mirrors RN `SmartBottomBarProps`.
/// Use from Swift, SwiftUI, or Objective-C.
@objc(SBBSmartBottomBarConfiguration)
public class SBBSmartBottomBarConfiguration: NSObject {
  @objc public var items: [SBBBottomBarItem] = []
  @objc public var variant: SBBBottomBarVariant = .flat

  @objc public var activeKey: String?
  @objc public var defaultActiveKey: String?
  @objc public var activeIndex: NSNumber?
  @objc public var defaultActiveIndex: NSNumber?

  @objc public var insets: SBBEdgeInsets?
  @objc public var safeArea: Bool = true
  @objc public var colorScheme: SBBColorSchemePreference = .auto
  @objc public var colors: SBBBarColorOverrides?
  @objc public var iconSize: CGFloat = SBBTheme.defaultIconSize
  @objc public var pressFeedback: SBBPressFeedback?
  @objc public var badgeMax: Int = 99
  @objc public var floatingMargin: NSNumber?
  @objc public var bubbleSize: CGFloat = SBBTheme.waveBubble

  // MARK: - Typography / selection (zero extra deps)
  /// Default label font for all tabs. Overridden per-item via `SBBBottomBarItem.font`.
  @objc public var labelFont: UIFont?
  /// Font used when a tab is selected. Falls back to `labelFont`.
  @objc public var activeLabelFont: UIFont?
  /// `.circle` fills the tab slot; `.none` is color-only (Wave always uses color-only).
  @objc public var selectionStyle: SBBSelectionStyle = .circle

  /// `nil` = auto from layout direction; `@YES` / `@NO` force.
  @objc public var rtl: NSNumber?
  @objc public var glass: SBBGlassConfig = SBBGlassConfig()
  @objc public var labelPosition: SBBLabelPosition = .below
  @objc public var keyboardBehavior: SBBKeyboardBehavior = .hide
  @objc public var isVisible: Bool = true
  @objc public var translateOnHide: Bool = true
  /// Window width (pt) that auto-switches to sidebar. `0` disables.
  @objc public var breakpoint: CGFloat = 0
  @objc public var height: NSNumber?
  @objc public var fabKey: String?
  @objc public var fabSize: CGFloat = SBBTheme.defaultFabSize
  @objc public var sceneColor: UIColor?
  @objc public var materialMode: SBBMaterialMode = .fixed
  @objc public var placement: SBBBarPlacement = .docked
  /// `nil` = variant default; `@YES` / `@NO` force.
  @objc public var shadow: NSNumber?
  @objc public var sidebarWidth: CGFloat = SBBTheme.defaultSidebarWidth
  @objc public var testID: String = "smart-bottom-bar"

  // MARK: - Callbacks (block-based for ObjC + Swift)

  @objc public var onChange: ((String, Int) -> Void)?
  @objc public var onPress: ((String, Int) -> Void)?
  @objc public var onLongPress: ((String, Int) -> Void)?
  @objc public var onDoubleTap: ((String, Int) -> Void)?
  @objc public var onScrollToTop: ((String) -> Void)?
  @objc public var hapticFeedback: ((String, SBBHapticEvent) -> Void)?
}
