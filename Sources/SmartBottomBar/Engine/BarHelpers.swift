import UIKit

enum BarHelpers {
  static func visibleItems(_ items: [SBBBottomBarItem]) -> [SBBBottomBarItem] {
    items.filter { !$0.isHidden }
  }

  static func indexInSource(_ items: [SBBBottomBarItem], key: String) -> Int {
    items.firstIndex { $0.key == key } ?? -1
  }

  static func resolveFabItem(items: [SBBBottomBarItem], fabKey: String?) -> SBBBottomBarItem? {
    guard !items.isEmpty else { return nil }
    if let fabKey {
      return items.first { $0.key == fabKey }
    }
    if let flagged = items.first(where: { $0.isFab }) {
      return flagged
    }
    return items[items.count / 2]
  }

  static func splitAroundFab(
    items: [SBBBottomBarItem],
    fab: SBBBottomBarItem?
  ) -> (left: [SBBBottomBarItem], right: [SBBBottomBarItem], fab: SBBBottomBarItem?) {
    guard let fab else {
      return (items, [], nil)
    }
    guard let index = items.firstIndex(where: { $0.key == fab.key }) else {
      return (items, [], fab)
    }
    return (Array(items[..<index]), Array(items[(index + 1)...]), fab)
  }

  static func resolveRtl(_ mode: NSNumber?) -> Bool {
    if let mode {
      return mode.boolValue
    }
    return UIApplication.shared.userInterfaceLayoutDirection == .rightToLeft
  }

  static func maybeReverse<T>(_ list: [T], rtl: Bool) -> [T] {
    rtl ? list.reversed() : list
  }

  static func fallbackInsets(bounds: CGRect, isPad: Bool) -> ResolvedInsets {
    if isPad {
      return ResolvedInsets(top: 0, left: 0, bottom: 20, right: 0)
    }
    if bounds.height >= 812 {
      return ResolvedInsets(top: 0, left: 0, bottom: 34, right: 0)
    }
    return .zero
  }

  static func mergeInsets(
    insets: SBBEdgeInsets?,
    fallback: ResolvedInsets,
    safeArea: Bool
  ) -> ResolvedInsets {
    let base = safeArea ? fallback : ResolvedInsets.zero
    guard let insets else { return base }
    // Never let an early 0 inset (pre-safe-area layout) wipe the home-indicator
    // fallback — that was clipping tab labels into the bottom edge.
    if safeArea {
      return ResolvedInsets(
        top: max(insets.top, base.top),
        left: max(insets.left, base.left),
        bottom: max(insets.bottom, base.bottom),
        right: max(insets.right, base.right)
      )
    }
    return ResolvedInsets(
      top: insets.top,
      left: insets.left,
      bottom: insets.bottom,
      right: insets.right
    )
  }

  static func formatBadge(_ kind: BadgeKind, max: Int = 99) -> String {
    switch kind {
    case .none: return ""
    case .dot: return ""
    case .number(let n): return n > max ? "\(max)+" : "\(n)"
    case .text(let s): return s
    }
  }

  static func itemA11yLabel(_ item: SBBBottomBarItem) -> String {
    if let override = item.accessibilityLabelOverride { return override }
    guard let label = item.label, !label.isEmpty else { return item.key }
    switch item.resolvedBadge {
    case .none: return label
    case .dot: return "\(label), new notifications"
    case .number(let n): return "\(label), \(n) notifications"
    case .text(let t): return "\(label), \(t) notifications"
    }
  }

  static func glassOpacity(_ intensity: SBBGlassIntensity) -> CGFloat {
    intensity == .clear ? 0.62 : 1
  }

  static func animate(
    reduceMotion: Bool,
    duration: TimeInterval = SBBTheme.defaultAnimationDuration,
    animations: @escaping () -> Void,
    completion: ((Bool) -> Void)? = nil
  ) {
    if reduceMotion {
      animations()
      completion?(true)
      return
    }
    UIView.animate(
      withDuration: duration,
      delay: 0,
      usingSpringWithDamping: 0.85,
      initialSpringVelocity: 0.4,
      options: [.beginFromCurrentState, .allowUserInteraction],
      animations: animations,
      completion: completion
    )
  }
}
