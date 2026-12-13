import UIKit

/// One tab — mirrors RN `BottomBarItem`.
///
/// Icons are `UIImage` (SF Symbols or assets). For SwiftUI, use the helper
/// initializers that take system image names.
@objc(SBBBottomBarItem)
public class SBBBottomBarItem: NSObject {
  @objc public var key: String
  @objc public var label: String?
  @objc public var icon: UIImage?
  @objc public var activeIcon: UIImage?
  /// Number, string via `badgeText`, or boolean via `showsDotBadge`.
  @objc public var badgeValue: NSNumber?
  @objc public var badgeText: String?
  @objc public var showsDotBadge: Bool = false
  @objc public var isDisabled: Bool = false
  @objc public var isHidden: Bool = false
  /// Marks this item as the raised center FAB.
  @objc public var isFab: Bool = false
  @objc public var accessibilityLabelOverride: String?
  @objc public var accessibilityHintOverride: String?
  @objc public var color: UIColor?
  @objc public var activeColor: UIColor?
  @objc public var badgeColor: UIColor?
  @objc public var testID: String?

  @objc public init(key: String) {
    self.key = key
    super.init()
  }

  @objc public convenience init(
    key: String,
    label: String?,
    systemImage: String?,
    activeSystemImage: String? = nil
  ) {
    self.init(key: key)
    self.label = label
    if let systemImage {
      self.icon = UIImage(systemName: systemImage)
    }
    if let activeSystemImage {
      self.activeIcon = UIImage(systemName: activeSystemImage)
    }
  }

  public var resolvedBadge: BadgeKind {
    if showsDotBadge { return .dot }
    if let badgeText { return .text(badgeText) }
    if let badgeValue { return .number(badgeValue.intValue) }
    return .none
  }
}

public enum BadgeKind {
  case none
  case dot
  case number(Int)
  case text(String)
}
