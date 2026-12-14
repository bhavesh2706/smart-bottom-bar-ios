import UIKit

final class FabButtonView: UIControl {
  var itemKey: String = ""
  var onTap: (() -> Void)?
  var onLongPress: (() -> Void)?

  private let iconView = UIImageView()
  private var sizeConstraint: NSLayoutConstraint?
  private var currentFeedback: SBBPressFeedback?

  override init(frame: CGRect) {
    super.init(frame: frame)
    layer.cornerRadius = SBBTheme.defaultFabSize / 2
    iconView.contentMode = .scaleAspectFit
    iconView.translatesAutoresizingMaskIntoConstraints = false
    iconView.isUserInteractionEnabled = false
    addSubview(iconView)

    let size = widthAnchor.constraint(equalToConstant: SBBTheme.defaultFabSize)
    sizeConstraint = size
    NSLayoutConstraint.activate([
      size,
      heightAnchor.constraint(equalTo: widthAnchor),
      iconView.centerXAnchor.constraint(equalTo: centerXAnchor),
      iconView.centerYAnchor.constraint(equalTo: centerYAnchor),
      iconView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.45),
      iconView.heightAnchor.constraint(equalTo: iconView.widthAnchor),
    ])

    addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(handleLong(_:))))
    accessibilityTraits = .button
    isAccessibilityElement = true
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError() }

  func configure(
    item: SBBBottomBarItem,
    active: Bool,
    colors: ResolvedPalette,
    size: CGFloat,
    pressFeedback: SBBPressFeedback?,
    shadow: Bool
  ) {
    itemKey = item.key
    currentFeedback = pressFeedback
    sizeConstraint?.constant = size
    layer.cornerRadius = size / 2
    backgroundColor = item.selectedBackgroundColor ?? colors.fab
    let image = (active && item.activeIcon != nil) ? item.activeIcon : item.icon
    if item.templateIcon {
      iconView.image = image?.withRenderingMode(.alwaysTemplate)
      iconView.tintColor = colors.fabIcon
    } else {
      iconView.image = image?.withRenderingMode(.alwaysOriginal)
      iconView.tintColor = nil
    }
    SBBTheme.applyShadow(to: layer, enabled: shadow, level: .raised)
    accessibilityLabel = item.accessibilityLabelOverride ?? item.label ?? item.key
    isEnabled = !item.isDisabled
    alpha = item.isDisabled ? 0.5 : 1
  }

  override var isHighlighted: Bool {
    didSet {
      guard isHighlighted, currentFeedback?.disabled != true else {
        if !isHighlighted { transform = .identity }
        return
      }
      let scale = currentFeedback?.scale.map { CGFloat(truncating: $0) } ?? 0.94
      transform = CGAffineTransform(scaleX: scale, y: scale)
    }
  }

  @objc private func handleTap() { onTap?() }
  @objc private func handleLong(_ g: UILongPressGestureRecognizer) {
    if g.state == .began { onLongPress?() }
  }
}
