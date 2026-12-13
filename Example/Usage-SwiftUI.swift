import SwiftUI
import SmartBottomBar

@available(iOS 14.0, *)
struct DemoSwiftUIView: View {
  @State private var tab = "home"

  private var items: [SBBBottomBarItem] {
    let home = SBBBottomBarItem(key: "home", label: "Home", systemImage: "house", activeSystemImage: "house.fill")
    home.badgeValue = 3
    let search = SBBBottomBarItem(key: "search", label: "Search", systemImage: "magnifyingglass")
    let add = SBBBottomBarItem(key: "add", label: "Add", systemImage: "plus")
    add.isFab = true
    let alerts = SBBBottomBarItem(key: "alerts", label: "Alerts", systemImage: "bell")
    let profile = SBBBottomBarItem(key: "profile", label: "Profile", systemImage: "person.circle")
    return [home, search, add, alerts, profile]
  }

  var body: some View {
    ZStack(alignment: .bottom) {
      Color(UIColor(hex: 0xF2F2F7)).ignoresSafeArea()
      Text("Selected: \(tab)")
        .font(.title2)

      SmartBottomBar(items: items, activeKey: $tab, variant: .floating) { config in
        config.colorScheme = .auto
        let colors = SBBBarColorOverrides()
        colors.active = UIColor(hex: 0x007AFF)
        config.colors = colors
      }
    }
  }
}
