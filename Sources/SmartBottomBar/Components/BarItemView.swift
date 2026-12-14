import UIKit

final class BarItemView: UIControl {
  var itemKey: String = ""
  var onTap: (() -> Void)?
  var onLongPress: (() -> Void)?

  private let iconView = UIImageView()
  private let titleLabel = UILabel()
  private let badge = BadgeView()
  private let selectionCircle = UIView()
  private var stack = UIStackView()
  private var currentFeedback: SBBPressFeedback?
  private var iconWidth: NSLayoutConstraint!
  private var iconHeight: NSLayoutConstraint!
  private var circleWidth: NSLayoutConstraint!
  private var circleHeight: NSLayoutConstraint!
  private var stackCenterY: NSLayoutConstraint!
  private var stackBottom: NSLayoutConstraint!
  private var wantsSelectionCircle = false
  private var selectionFill: UIColor = .clear
  private var usesTemplateIcon = true

  override init(frame: CGRect) {
    super.init(frame: frame)
    clipsToBounds = false
    accessibilityTraits = .button
    isAccessibilityElement = true

    selectionCircle.isUserInteractionEnabled = false
    selectionCircle.isHidden = true
    selectionCircle.translatesAutoresizingMaskIntoConstraints = false
    insertSubview(selectionCircle, at: 0)

    iconView.contentMode = .scaleAspectFit
    iconView.translatesAutoresizingMaskIntoConstraints = false
    titleLabel.font = .systemFont(ofSize: 10, weight: .medium)
    titleLabel.textAlignment = .center
    titleLabel.numberOfLines = 1
    titleLabel.lineBreakMode = .byTruncatingTail
    titleLabel.adjustsFontForContentSizeCategory = false
    titleLabel.clipsToBounds = false
    titleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
    titleLabel.setContentHuggingPriority(.required, for: .vertical)

    stack.axis = .vertical
    stack.alignment = .center
    stack.spacing = 4
    stack.isUserInteractionEnabled = false
    stack.translatesAutoresizingMaskIntoConstraints = false
    stack.addArrangedSubview(iconView)
    stack.addArrangedSubview(titleLabel)
    addSubview(stack)

    badge.translatesAutoresizingMaskIntoConstraints = false
    addSubview(badge)

    iconWidth = iconView.widthAnchor.constraint(equalToConstant: SBBTheme.defaultIconSize)
    iconHeight = iconView.heightAnchor.constraint(equalToConstant: SBBTheme.defaultIconSize)
    circleWidth = selectionCircle.widthAnchor.constraint(equalToConstant: 44)
    circleHeight = selectionCircle.heightAnchor.constraint(equalToConstant: 44)
    stackCenterY = stack.centerYAnchor.constraint(equalTo: centerYAnchor)
    stackBottom = stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2)
    stackBottom.isActive = false

    NSLayoutConstraint.activate([
      widthAnchor.constraint(greaterThanOrEqualToConstant: SBBTheme.minHit),
      heightAnchor.constraint(greaterThanOrEqualToConstant: SBBTheme.minHit),
      stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 2),
      stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -2),
      stack.centerXAnchor.constraint(equalTo: centerXAnchor),
      stackCenterY,
      stack.topAnchor.constraint(greaterThanOrEqualTo: topAnchor, constant: 2),
      iconWidth, iconHeight,
      selectionCircle.centerXAnchor.constraint(equalTo: centerXAnchor),
      selectionCircle.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
      circleWidth, circleHeight,
      badge.topAnchor.constraint(equalTo: iconView.topAnchor, constant: -4),
      badge.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: -8),
    ])

    addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(handleLong(_:))))
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError() }

  override func layoutSubviews() {
    super.layoutSubviews()
    updateSelectionCircleSize()
  }

  func configure(
    item: SBBBottomBarItem,
    active: Bool,
    colors: ResolvedPalette,
    labelPosition: SBBLabelPosition,
    iconSize: CGFloat,
    badgeMax: Int,
    pressFeedback: SBBPressFeedback?,
    showSelectionCircle: Bool,
    labelFont: UIFont?,
    activeLabelFont: UIFont?,
    itemFont: UIFont?,
    itemActiveFont: UIFont?,
    selectionFill: UIColor?,
    compact: Bool,
    vertical: Bool,
    pinToBottom: Bool = false
  ) {
    itemKey = item.key
    currentFeedback = pressFeedback
    isEnabled = !item.isDisabled
    alpha = item.isDisabled ? 0.4 : 1
    wantsSelectionCircle = showSelectionCircle
    self.selectionFill = selectionFill ?? colors.indicator

    let iconColor = active ? (item.activeColor ?? colors.active) : (item.color ?? colors.inactive)
    let labelColor = active ? (item.activeColor ?? colors.label) : (item.color ?? colors.inactiveLabel)
    let image = (active && item.activeIcon != nil) ? item.activeIcon : item.icon
    usesTemplateIcon = item.templateIcon
    if usesTemplateIcon {
      iconView.image = image?.withRenderingMode(.alwaysTemplate)
      iconView.tintColor = iconColor
    } else {
      iconView.image = image?.withRenderingMode(.alwaysOriginal)
      iconView.tintColor = nil
    }
    iconWidth.constant = iconSize
    iconHeight.constant = iconSize

    let showLabel = labelPosition != .hidden && !(compact && !active) && !(item.label ?? "").isEmpty
    titleLabel.isHidden = !showLabel
    titleLabel.text = item.label
    titleLabel.textColor = labelColor
    if active {
      titleLabel.font = itemActiveFont ?? activeLabelFont ?? itemFont ?? labelFont
        ?? .systemFont(ofSize: 10, weight: .semibold)
    } else {
      titleLabel.font = itemFont ?? labelFont ?? .systemFont(ofSize: 10, weight: .medium)
    }

    stack.axis = (!vertical && labelPosition == .beside) ? .horizontal : .vertical
    stack.spacing = vertical ? 8 : 4
    stackCenterY.isActive = !pinToBottom
    stackBottom.isActive = pinToBottom

    selectionCircle.isHidden = !showSelectionCircle || !active
    selectionCircle.backgroundColor = self.selectionFill
    updateSelectionCircleSize()

    bringSubviewToFront(stack)
    bringSubviewToFront(badge)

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

  private func updateSelectionCircleSize() {
    guard wantsSelectionCircle, !selectionCircle.isHidden else { return }
    let w = bounds.width
    let h = bounds.height
    guard w > 1, h > 1 else { return }
    let side = max(48, min(w - 2, max(h, w * 0.72)))
    circleWidth.constant = side
    circleHeight.constant = side
    selectionCircle.layer.cornerRadius = side / 2
    selectionCircle.clipsToBounds = true
    selectionCircle.backgroundColor = selectionFill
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
