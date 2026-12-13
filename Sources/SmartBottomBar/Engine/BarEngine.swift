import UIKit

/// Resolved runtime state — equivalent of RN `useBarEngine`.
public struct BarEngineState {
  public var variant: SBBBottomBarVariant
  public var colors: ResolvedPalette
  public var insets: ResolvedInsets
  public var reduceTransparency: Bool
  public var reduceMotion: Bool
  public var rtl: Bool
  public var shown: [SBBBottomBarItem]
  public var activeKey: String?
  public var visibleIndex: Int
  public var barHeight: CGFloat
  public var fabSize: CGFloat
  public var iconSize: CGFloat
  public var pressFeedback: SBBPressFeedback?
  public var badgeMax: Int
  public var floatingMargin: CGFloat
  public var bubbleSize: CGFloat
  public var fab: SBBBottomBarItem?
  public var wantsFab: Bool
  public var left: [SBBBottomBarItem]
  public var right: [SBBBottomBarItem]
  public var shadow: Bool
  public var fabExtra: CGFloat
  public var isVisible: Bool
  public var translateOnHide: Bool
  public var offsetByKeyboard: Bool
  public var keyboardOffset: CGFloat
  public var labelPosition: SBBLabelPosition
  public var materialMode: SBBMaterialMode
  public var placement: SBBBarPlacement
  public var sceneColor: UIColor
  public var sidebarWidth: CGFloat
  public var glass: SBBGlassConfig
  public var testID: String
  public var config: SBBSmartBottomBarConfiguration
}

public final class BarEngine {
  public private(set) var state: BarEngineState
  private var uncontrolledKey: String?
  private var keyboardVisible = false
  private var keyboardHeight: CGFloat = 0

  public init(configuration: SBBSmartBottomBarConfiguration, trait: UITraitCollection, bounds: CGRect) {
    self.state = BarEngine.makeState(
      configuration: configuration,
      trait: trait,
      bounds: bounds,
      uncontrolledKey: nil,
      keyboardVisible: false,
      keyboardHeight: 0
    )
    self.uncontrolledKey = state.activeKey
  }

  public func update(
    configuration: SBBSmartBottomBarConfiguration,
    trait: UITraitCollection,
    bounds: CGRect
  ) {
    state = BarEngine.makeState(
      configuration: configuration,
      trait: trait,
      bounds: bounds,
      uncontrolledKey: uncontrolledKey,
      keyboardVisible: keyboardVisible,
      keyboardHeight: keyboardHeight
    )
    if configuration.activeKey == nil, configuration.activeIndex == nil {
      uncontrolledKey = state.activeKey
    }
  }

  public func setKeyboard(visible: Bool, height: CGFloat) {
    keyboardVisible = visible
    keyboardHeight = height
  }

  @discardableResult
  public func handlePress(key: String) -> Bool {
    let items = state.config.items
    guard let index = items.firstIndex(where: { $0.key == key }) else { return false }
    let item = items[index]
    guard !item.isDisabled else { return false }

    state.config.hapticFeedback?(key, .press)
    state.config.onPress?(key, index)

    if key == state.activeKey {
      state.config.hapticFeedback?(key, .doubleTap)
      state.config.onDoubleTap?(key, index)
      state.config.onScrollToTop?(key)
      return false
    }

    if state.config.activeKey == nil, state.config.activeIndex == nil {
      uncontrolledKey = key
    }
    state.config.onChange?(key, index)
    return true
  }

  public func handleLongPress(key: String) {
    let items = state.config.items
    guard let index = items.firstIndex(where: { $0.key == key }) else { return }
    let item = items[index]
    guard !item.isDisabled else { return }
    state.config.hapticFeedback?(key, .longPress)
    state.config.onLongPress?(key, index)
  }

  // MARK: - Resolve

  private static func makeState(
    configuration: SBBSmartBottomBarConfiguration,
    trait: UITraitCollection,
    bounds: CGRect,
    uncontrolledKey: String?,
    keyboardVisible: Bool,
    keyboardHeight: CGFloat
  ) -> BarEngineState {
    var variant = configuration.variant
    if configuration.breakpoint > 0, bounds.width >= configuration.breakpoint {
      variant = .sidebar
    }

    let colors = SBBPalette.resolve(
      preference: configuration.colorScheme,
      trait: trait,
      variant: variant,
      overrides: configuration.colors
    )

    let isPad = UIDevice.current.userInterfaceIdiom == .pad
    let fallback = BarHelpers.fallbackInsets(bounds: bounds, isPad: isPad)
    let insets = BarHelpers.mergeInsets(
      insets: configuration.insets,
      fallback: fallback,
      safeArea: configuration.safeArea
    )

    let reduceTransparency = UIAccessibility.isReduceTransparencyEnabled
    let reduceMotion = UIAccessibility.isReduceMotionEnabled
    let rtl = BarHelpers.resolveRtl(configuration.rtl)
    let shown = BarHelpers.visibleItems(configuration.items)

    let activeKey = resolveActiveKey(
      configuration: configuration,
      shown: shown,
      uncontrolledKey: uncontrolledKey
    )
    let visibleIndex = max(0, shown.firstIndex { $0.key == activeKey } ?? 0)

    let wantsFab = configuration.fabKey != nil || shown.contains { $0.isFab }
    let fab = wantsFab ? BarHelpers.resolveFabItem(items: shown, fabKey: configuration.fabKey) : nil
    let split = BarHelpers.splitAroundFab(items: shown, fab: fab)
    let fabSize = configuration.fabSize
    let fabExtra = (wantsFab && fab != nil) ? fabSize * 0.42 : 0
    let shadow = configuration.shadow?.boolValue ?? SBBTheme.defaultShadow(for: variant)
    let barHeight: CGFloat = {
      if let height = configuration.height {
        return CGFloat(truncating: height)
      }
      return SBBTheme.defaultBarHeight(for: variant)
    }()

    let hiddenByKeyboard = keyboardVisible && configuration.keyboardBehavior == .hide
    let offsetByKeyboard = keyboardVisible && configuration.keyboardBehavior == .offset
    let isVisible = configuration.isVisible && !hiddenByKeyboard

    let floatingMargin: CGFloat = {
      if let margin = configuration.floatingMargin {
        return CGFloat(truncating: margin)
      }
      return SBBTheme.floatingMargin
    }()

    return BarEngineState(
      variant: variant,
      colors: colors,
      insets: insets,
      reduceTransparency: reduceTransparency,
      reduceMotion: reduceMotion,
      rtl: rtl,
      shown: shown,
      activeKey: activeKey,
      visibleIndex: visibleIndex,
      barHeight: barHeight,
      fabSize: fabSize,
      iconSize: configuration.iconSize,
      pressFeedback: configuration.pressFeedback,
      badgeMax: configuration.badgeMax,
      floatingMargin: floatingMargin,
      bubbleSize: configuration.bubbleSize,
      fab: fab,
      wantsFab: wantsFab,
      left: split.left,
      right: split.right,
      shadow: shadow,
      fabExtra: fabExtra,
      isVisible: isVisible,
      translateOnHide: configuration.translateOnHide,
      offsetByKeyboard: offsetByKeyboard,
      keyboardOffset: offsetByKeyboard ? keyboardHeight : 0,
      labelPosition: configuration.labelPosition,
      materialMode: configuration.materialMode,
      placement: configuration.placement,
      sceneColor: configuration.sceneColor ?? colors.scene,
      sidebarWidth: configuration.sidebarWidth,
      glass: configuration.glass,
      testID: configuration.testID,
      config: configuration
    )
  }

  private static func resolveActiveKey(
    configuration: SBBSmartBottomBarConfiguration,
    shown: [SBBBottomBarItem],
    uncontrolledKey: String?
  ) -> String? {
    if let key = configuration.activeKey {
      return key
    }
    if let idx = configuration.activeIndex?.intValue,
       configuration.items.indices.contains(idx) {
      return configuration.items[idx].key
    }
    if let uncontrolledKey, shown.contains(where: { $0.key == uncontrolledKey }) {
      return uncontrolledKey
    }
    if let key = configuration.defaultActiveKey {
      return key
    }
    if let idx = configuration.defaultActiveIndex?.intValue,
       configuration.items.indices.contains(idx) {
      return configuration.items[idx].key
    }
    return shown.first?.key
  }
}
