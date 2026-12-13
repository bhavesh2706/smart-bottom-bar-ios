import UIKit

final class BarItemView: UIControl {
  var itemKey: String = ""
  var onTap: (() -> Void)?
  var onLongPress: (() -> Void)?

  private let iconView = UIImageView()
  private let titleLabel = UILabel()
  private let badge = BadgeView()
  private let pill = UIView()
  private var stack = UIStackView()
  private var currentFeedback: SBBPressFeedback?

  override init(frame: CGRect) {
    super.init(frame: frame)
    accessibilityTraits = .button
    isAccessibilityElement = true

    pill.isUserInteractionEnabled = false
    pill.isHidden = true
    pill.translatesAutoresizingMaskIntoConstraints = false
    addSubview(pill)

    iconView.contentMode = .scaleAspectFit
    iconView.translatesAutoresizingMaskIntoConstraints = false
    titleLabel.font = .systemFont(ofSize: 10, weight: .medium)
    titleLabel.textAlignment = .center
    titleLabel.numberOfLines = 1
    titleLabel.adjustsFontForContentSizeCategory = true

    stack.axis = .vertical
    stack.alignment = .center
    stack.spacing = 2
    stack.isUserInteractionEnabled = false
    stack.translatesAutoresizingMaskIntoConstraints = false
    stack.addArrangedSubview(iconView)
    stack.addArrangedSubview(titleLabel)
    addSubview(stack)

    badge.translatesAutoresizingMaskIntoConstraints = false
    addSubview(badge)

    NSLayoutConstraint.activate([
      widthAnchor.constraint(greaterThanOrEqualToConstant: SBBTheme.minHit),
      heightAnchor.constraint(greaterThanOrEqualToConstant: SBBTheme.minHit),
      stack.centerXAnchor.constraint(equalTo: centerXAnchor),
      stack.centerYAnchor.constraint(equalTo: centerYAnchor),
      stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 2),
      stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -2),
      iconView.widthAnchor.constraint(equalToConstant: SBBTheme.defaultIconSize),
      iconView.heightAnchor.constraint(equalToConstant: SBBTheme.defaultIconSize),
      pill.centerXAnchor.constraint(equalTo: iconView.centerXAnchor),
      pill.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
      pill.widthAnchor.constraint(equalToConstant: 56),
      pill.heightAnchor.constraint(equalToConstant: 32),
      badge.topAnchor.constraint(equalTo: iconView.topAnchor, constant: -4),
      badge.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: -6),
    ])

    addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    let long = UILongPressGestureRecognizer(target: self, action: #selector(handleLong(_:)))
    addGestureRecognizer(long)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError() }

  func configure(
    item: SBBBottomBarItem,
    active: Bool,
    colors: ResolvedPalette,
    labelPosition: SBBLabelPosition,
    iconSize: CGFloat,
    badgeMax: Int,
    pressFeedback: SBBPressFeedback?,
    showPill: Bool,
    compact: Bool,
    vertical: Bool
  ) {
    itemKey = item.key
    currentFeedback = pressFeedback
    isEnabled = !item.isDisabled
    alpha = item.isDisabled ? 0.4 : 1

    let iconColor = active ? (item.activeColor ?? colors.active) : (item.color ?? colors.inactive)
    let labelColor = active ? (item.activeColor ?? colors.label) : (item.color ?? colors.inactiveLabel)
    let image = (active && item.activeIcon != nil) ? item.activeIcon : item.icon
    iconView.image = image?.withRenderingMode(.alwaysTemplate)
    iconView.tintColor = iconColor
    iconView.constraints.filter { $0.firstAttribute == .width || $0.firstAttribute == .height }.forEach {
      $0.constant = iconSize
    }

    let showLabel = labelPosition != .hidden && !(compact && !active) && !(item.label ?? "").isEmpty
    titleLabel.isHidden = !showLabel
    titleLabel.text = item.label
    titleLabel.textColor = labelColor

    stack.axis = (labelPosition == .beside || vertical) ? .horizontal : .vertical
    stack.spacing = vertical ? 6 : 2

    pill.isHidden = !showPill || !active
    pill.backgroundColor = colors.indicator
    pill.layer.cornerRadius = 16

    badge.configure(
      kind: item.resolvedBadge,
      max: badgeMax,
      fill: item.badgeColor ?? colors.badge,
      textColor: colors.badgeText
    )

    accessibilityLabel = BarHelpers.itemA11yLabel(item)
    accessibilityHint = item.accessibilityHintOverride
    accessibilityTraits = active ? [.button, .selected] : .button
    if item.isDisabled { accessibilityTraits.insert(.notEnabled) }
  }

  override var isHighlighted: Bool {
    didSet { applyPress(isHighlighted) }
  }

  private func applyPress(_ pressed: Bool) {
    guard pressed else {
      transform = .identity
      alpha = isEnabled ? 1 : 0.4
      return
    }
    if currentFeedback?.disabled == true { return }
    let scale = currentFeedback?.scale.map { CGFloat(truncating: $0) } ?? 0.94
    let opacity = currentFeedback?.opacity.map { CGFloat(truncating: $0) } ?? 0.7
    transform = CGAffineTransform(scaleX: scale, y: scale)
    alpha = opacity
  }

  @objc private func handleTap() { onTap?() }

  @objc private func handleLong(_ g: UILongPressGestureRecognizer) {
    if g.state == .began { onLongPress?() }
  }
}
