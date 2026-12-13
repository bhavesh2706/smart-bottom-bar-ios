import SwiftUI
import UIKit

/// SwiftUI wrapper around the pure UIKit bar.
///
/// ```swift
/// SmartBottomBar(items: items, activeKey: $tab, variant: .liquidGlass)
/// ```
@available(iOS 15.0, *)
public struct SmartBottomBar: View {
  @Binding private var activeKey: String
  private let configuration: SBBSmartBottomBarConfiguration

  public init(
    items: [SBBBottomBarItem],
    activeKey: Binding<String>,
    variant: SBBBottomBarVariant = .flat,
    configure: ((SBBSmartBottomBarConfiguration) -> Void)? = nil
  ) {
    self._activeKey = activeKey
    let config = SBBSmartBottomBarConfiguration()
    config.items = items
    config.variant = variant
    config.activeKey = activeKey.wrappedValue
    configure?(config)
    self.configuration = config
  }

  public var body: some View {
    Representable(configuration: configuration, activeKey: $activeKey)
      .frame(maxWidth: .infinity)
      .fixedSize(horizontal: false, vertical: true)
  }

  private struct Representable: UIViewRepresentable {
    let configuration: SBBSmartBottomBarConfiguration
    @Binding var activeKey: String

    func makeUIView(context: Context) -> SmartBottomBarView {
      let view = SmartBottomBarView(configuration: configuration)
      configuration.onChange = { key, _ in
        DispatchQueue.main.async {
          activeKey = key
        }
      }
      return view
    }

    func updateUIView(_ uiView: SmartBottomBarView, context: Context) {
      configuration.activeKey = activeKey
      configuration.onChange = { key, _ in
        DispatchQueue.main.async {
          activeKey = key
        }
      }
      uiView.configuration = configuration
      uiView.reload()
    }
  }
}

@available(iOS 15.0, *)
public func SBBEdgeInsetsFromSwiftUI(_ insets: EdgeInsets) -> SBBEdgeInsets {
  let value = SBBEdgeInsets()
  value.top = insets.top
  value.left = insets.leading
  value.bottom = insets.bottom
  value.right = insets.trailing
  return value
}
