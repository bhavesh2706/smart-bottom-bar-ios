import UIKit

/// One tab — mirrors RN `BottomBarItem`.
///
/// Icons are `UIImage` — any format UIKit loads (PNG, JPEG, HEIC, PDF vector
/// assets, Asset Catalog SVG). Pass a rendered `UIImage` for custom SVG files
/// (no SVG runtime dependency — keeps the pod lightweight).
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
  /// Optional per-item selection disc fill (overrides palette `indicator`).
  @objc public var selectedBackgroundColor: UIColor?
  /// Per-item font. Falls back to configuration `labelFont`.
  @objc public var font: UIFont?
  @objc public var activeFont: UIFont?
  /// When `true` (default), icon is tinted with active/inactive colors.
  /// Set `false` for full-color PNG/JPEG/SVG renders.
  @objc public var templateIcon: Bool = true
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

  /// Asset catalog / bundle image (PNG, JPEG, PDF, Asset Catalog SVG, etc.).
  @objc public convenience init(
    key: String,
    label: String?,
    imageNamed: String,
    activeImageNamed: String? = nil,
    templateIcon: Bool = true
  ) {
    self.init(key: key)
    self.label = label
    self.icon = UIImage(named: imageNamed)
    if let activeImageNamed {
      self.activeIcon = UIImage(named: activeImageNamed)
    }
    self.templateIcon = templateIcon
  }

  /// Any preloaded `UIImage` (file URL, data, rendered SVG, etc.).
  @objc public convenience init(
    key: String,
    label: String?,
    image: UIImage?,
    activeImage: UIImage? = nil,
    templateIcon: Bool = true
  ) {
    self.init(key: key)
    self.label = label
    self.icon = image
    self.activeIcon = activeImage
    self.templateIcon = templateIcon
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
