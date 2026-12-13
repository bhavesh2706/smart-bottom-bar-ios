import UIKit

final class BadgeView: UIView {
  private let label = UILabel()
  private var widthConstraint: NSLayoutConstraint?
  private var heightConstraint: NSLayoutConstraint?

  override init(frame: CGRect) {
    super.init(frame: frame)
    isUserInteractionEnabled = false
    clipsToBounds = true
    label.font = .systemFont(ofSize: 10, weight: .bold)
    label.textAlignment = .center
    label.translatesAutoresizingMaskIntoConstraints = false
    addSubview(label)

    let w = widthAnchor.constraint(equalToConstant: 16)
    let h = heightAnchor.constraint(equalToConstant: 16)
    widthConstraint = w
    heightConstraint = h

    NSLayoutConstraint.activate([
      label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
      label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
      label.topAnchor.constraint(equalTo: topAnchor, constant: 1),
      label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -1),
      w,
      h,
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError() }

  func configure(kind: BadgeKind, max: Int, fill: UIColor, textColor: UIColor) {
    backgroundColor = fill
    label.textColor = textColor
    switch kind {
    case .none:
      isHidden = true
    case .dot:
      isHidden = false
      label.text = nil
      layer.cornerRadius = 4
      widthConstraint?.constant = 8
      heightConstraint?.constant = 8
    case .number, .text:
      isHidden = false
      label.text = BarHelpers.formatBadge(kind, max: max)
      layer.cornerRadius = 8
      widthConstraint?.constant = Swift.max(16, CGFloat((label.text?.count ?? 1) * 8 + 8))
      heightConstraint?.constant = 16
    }
  }
}
