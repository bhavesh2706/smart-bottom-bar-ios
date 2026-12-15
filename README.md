# SmartBottomBar

[![CocoaPods](https://img.shields.io/cocoapods/v/SmartBottomBar.svg)](https://cocoapods.org/pods/SmartBottomBar)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![platforms](https://img.shields.io/badge/platform-iOS%2015%2B-lightgrey.svg)
![languages](https://img.shields.io/badge/Swift%20%7C%20SwiftUI%20%7C%20ObjC-supported-brightgreen.svg)
![dependencies](https://img.shields.io/badge/deps-0-brightgreen.svg)
[![YouTube demo](https://img.shields.io/badge/YouTube-Watch%20demo-FF0000?logo=youtube&logoColor=white)](https://youtube.com/shorts/HEwR31zqtgI)

One native **iOS bottom tab bar**, **nine styles** — flat, curved, floating, wave, **Liquid Glass**, notched FAB, Material 3, segmented and a tablet sidebar. Center FAB, badges, dark mode, RTL and full theming. **Zero third-party dependencies.** Works from **Swift**, **SwiftUI**, and **Objective-C**.

The CocoaPods twin of [`react-native-smart-bottom-bars`](https://www.npmjs.com/package/react-native-smart-bottom-bars).

**[GitHub](https://github.com/bhavesh2706/smart-bottom-bar-ios) · [Issues](https://github.com/bhavesh2706/smart-bottom-bar-ios/issues) · [Video demo](https://youtube.com/shorts/HEwR31zqtgI) · [Example app](Example/) · [Contributing](CONTRIBUTING.md)**

## Preview

Recorded on the iOS Simulator: every variant with the center FAB, plus Wave tab switches.

<p align="center">
  <img src="media/demo.gif" alt="SmartBottomBar: all nine variants and Wave tab switches on iOS Simulator" width="280" />
</p>

**[▶ Watch the full demo on YouTube](https://youtube.com/shorts/HEwR31zqtgI)** — all nine styles, center FAB, badges, Wave / Curved / Liquid Glass tour.

## Features

- **9 styles, one API** — switch with `variant` on `SBBSmartBottomBarConfiguration`.
- **Center FAB** — mark an item with `isFab` / `fabKey` (2 tabs + FAB + 2 tabs); raised on every horizontal style, or embedded inside Liquid Glass.
- **Liquid Glass** — frosted capsule with a selection lens. Respects Reduce Transparency.
- **Theming** — brand colors for light and dark, fonts, icon size, selection style, badges, press feedback, margins and shapes.
- **Any icon image** — SF Symbols, PNG/JPEG/HEIC/PDF, Asset Catalog SVG (as `UIImage`). No image libraries.
- **Production details** — safe-area insets as data, keyboard hide/offset, RTL, tablet sidebar breakpoint.
- **Accessible** — 44×44 hit targets, selected / disabled traits, badge announcements, Reduce Motion / Reduce Transparency.
- **Light & fast** — pure UIKit drawing, no SVG runtime, **zero** CocoaPods dependencies beyond system frameworks.

## Install (CocoaPods)

```ruby
platform :ios, '15.0'
use_frameworks!

target 'YourApp' do
  pod 'SmartBottomBar',
      :git => 'https://github.com/bhavesh2706/smart-bottom-bar-ios.git',
      :tag => '1.0.0'

  # Local path while developing the library:
  # pod 'SmartBottomBar', :path => '../smartBottomBariOS'
end
```

```sh
pod install
```

| Language | Import |
| --- | --- |
| Swift / SwiftUI | `import SmartBottomBar` |
| Objective-C | `@import SmartBottomBar;` |

## Quick start (Swift / UIKit)

```swift
import SmartBottomBar

let home = SBBBottomBarItem(
  key: "home",
  label: "Home",
  systemImage: "house",
  activeSystemImage: "house.fill"
)
home.badgeValue = 3

let add = SBBBottomBarItem(key: "add", label: "Add", systemImage: "plus")
add.isFab = true

let search = SBBBottomBarItem(key: "search", label: "Search", systemImage: "magnifyingglass")
let alerts = SBBBottomBarItem(key: "alerts", label: "Alerts", systemImage: "bell")
alerts.badgeDot = true
let profile = SBBBottomBarItem(key: "profile", label: "Profile", systemImage: "person.crop.circle")

let config = SBBSmartBottomBarConfiguration()
config.items = [home, search, add, alerts, profile]
config.variant = .liquidGlass
config.activeKey = "home"
config.safeArea = true
config.insets = SBBEdgeInsets(
  top: view.safeAreaInsets.top,
  left: view.safeAreaInsets.left,
  bottom: view.safeAreaInsets.bottom,
  right: view.safeAreaInsets.right
)
config.onChange = { key, index in
  // drive your navigation
}

let bar = SmartBottomBarView(configuration: config)
view.addSubview(bar)
// pin leading / trailing / bottom to the view (not inside another SafeAreaView)
```

That's it — change `variant` to try every style. Remove `isFab` for a plain five-tab bar.

## SwiftUI

```swift
import SwiftUI
import SmartBottomBar

struct RootView: View {
  @State private var tab = "home"
  var body: some View {
    ZStack(alignment: .bottom) {
      Text(tab).frame(maxWidth: .infinity, maxHeight: .infinity)
      SmartBottomBar(items: items, activeKey: $tab, variant: .floating)
    }
  }
}
```

## Objective-C

```objc
@import SmartBottomBar;

SBBBottomBarItem *home = [[SBBBottomBarItem alloc] initWithKey:@"home"
                                                         label:@"Home"
                                                   systemImage:@"house"
                                             activeSystemImage:@"house.fill"];

SBBSmartBottomBarConfiguration *config = [SBBSmartBottomBarConfiguration new];
config.items = @[ home /*, … */ ];
config.variant = SBBBottomBarVariantLiquidGlass;
config.activeKey = @"home";
config.onChange = ^(NSString *key, NSInteger index) { /* … */ };

SBBSmartBottomBarView *bar = [[SBBSmartBottomBarView alloc] initWithConfiguration:config];
```

See [Example/Usage-Swift.swift](Example/Usage-Swift.swift), [Example/Usage-SwiftUI.swift](Example/Usage-SwiftUI.swift), and [Example/Usage-ObjectiveC.m](Example/Usage-ObjectiveC.m).

## Variants

| `variant` | Look | Best for |
| --- | --- | --- |
| `flat` (default) | iOS / UITabBar style, sliding indicator | Any app, closest to native |
| `curved` | Center FAB in a smooth cradle | Apps with a primary action |
| `floating` | Detached rounded pill with shadow | Modern, content-first screens |
| `wave` | Hills + cradle (FAB) or bubble lift | Playful, consumer apps |
| `liquidGlass` | Translucent capsule + lens | Media / photo-heavy screens |
| `notchedFab` | FAB sitting in a cutout | Classic "create" action layout |
| `material` | Material 3 nav bar with pill indicator | Material-styled apps |
| `segmented` | Compact equal-width capsules | Few tabs, utility apps |
| `sidebar` | Vertical navigation rail | Tablets, foldables, landscape |

## Recipes

### Safe area

Pass insets as data — don't also wrap the bar in a safe-area container (that double-pads). Edge-bleed styles (`flat`, `curved`, `wave`, `notchedFab`, `material`) paint under the home indicator; labels stay above it.

```swift
config.safeArea = true
config.insets = SBBEdgeInsets(
  top: view.safeAreaInsets.top,
  left: view.safeAreaInsets.left,
  bottom: view.safeAreaInsets.bottom,
  right: view.safeAreaInsets.right
)
// refresh in viewSafeAreaInsetsDidChange / traitCollectionDidChange
```

Without `insets`, the bar falls back to **34pt** on notched iPhones when `safeArea` is `true`.

### Center FAB

```swift
let add = SBBBottomBarItem(key: "add", label: "Add", systemImage: "plus")
add.isFab = true
config.items = [home, search, add, alerts, profile]
config.fabSize = 56
// Liquid Glass: keep the FAB inside the capsule
config.glass.fabPlacement = .embedded
```

### Brand colors & dark mode

```swift
let colors = SBBBarColorOverrides()
colors.active = UIColor(hex: 0xE91E63)
colors.label = UIColor(hex: 0xE91E63)
colors.fab = UIColor(hex: 0xE91E63)
colors.fabIcon = .white
let dark = SBBBarColorOverrides()
dark.active = UIColor(hex: 0xFF6090)
dark.label = UIColor(hex: 0xFF6090)
dark.fab = UIColor(hex: 0xFF6090)
colors.dark = dark
config.colors = colors
config.colorScheme = .auto // .auto | .light | .dark
```

### Fonts, shapes & press feedback

```swift
config.labelFont = UIFont(name: "AvenirNext-Medium", size: 11)
config.activeLabelFont = UIFont(name: "AvenirNext-DemiBold", size: 11)
config.iconSize = 26
config.selectionStyle = .circle // Wave / Curved+FAB stay color-only
config.pressFeedback = SBBPressFeedback(scale: 0.92, opacity: 0.7)
config.floatingMargin = 20
config.bubbleSize = 56
```

### Badges

```swift
home.badgeValue = 120          // shows "99+" when badgeMax is 99
alerts.badgeDot = true
shop.badgeText = "new"
shop.badgeColor = UIColor(hex: 0x34C759)
config.badgeMax = 9
```

### Keyboard & visibility

```swift
config.keyboardBehavior = .hide // .hide | .offset | .none
config.isVisible = !hideTabBar
config.translateOnHide = true
```

### Tablet / foldable

```swift
config.variant = .floating
config.breakpoint = 768
config.sidebarWidth = 84
```

## Configuration reference

| Prop | Type | Notes |
| --- | --- | --- |
| `items` | `[SBBBottomBarItem]` | keys, labels, SF Symbol / `UIImage`, badges, `isFab` |
| `variant` | `SBBBottomBarVariant` | nine styles |
| `activeKey` / `onChange` | controlled selection | re-tap fires `onDoubleTap` / `onScrollToTop` |
| `insets` / `safeArea` | safe area as data | pass `view.safeAreaInsets` |
| `colors` / `colorScheme` | theming | `.auto` / `.light` / `.dark` |
| `labelFont` / `activeLabelFont` | `UIFont?` | custom font family / size / weight |
| `selectionStyle` | `.circle` / `.none` | Wave is always color-only |
| `keyboardBehavior` | hide / offset / none | default hide |
| `glass` | liquid glass options | intensity, tint, FAB raised/embedded |
| `breakpoint` | `CGFloat` | auto-switch to sidebar (e.g. `768`) |
| `hapticFeedback` | block | host owns haptics |

## Custom icons

```swift
// SF Symbol
let home = SBBBottomBarItem(key: "home", label: "Home", systemImage: "house", activeSystemImage: "house.fill")

// Asset catalog / PNG / JPEG / PDF / Asset Catalog SVG
let search = SBBBottomBarItem(key: "search", label: "Search", imageNamed: "ic_search", templateIcon: true)

// Full-color bitmap (no tint)
let logo = SBBBottomBarItem(key: "brand", label: "Brand", image: myUIImage, templateIcon: false)
```

> **SVG note:** Keep the pod dependency-free. Use Asset Catalog SVG/PDF (Xcode renders to `UIImage`), or pass a `UIImage` you rendered yourself. Raw `.svg` file parsing is intentionally not bundled.

## Example

```sh
cd Example
pod install
open SmartBottomBarExample.xcworkspace
```

The example [Podfile](Example/Podfile) points at the parent pod via `:path => '../'`.

## Architecture

```
SmartBottomBarView (UIKit, @objc)
  → BarEngine (selection, insets, keyboard, palette)
  → VariantLayoutView (nine visual layouts)
SmartBottomBar (SwiftUI UIViewRepresentable)
SBB* types — Objective-C visible
```

## Requirements

- iOS **15.0+**
- Xcode 15+
- CocoaPods 1.11+
- Swift 5

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for setup, the UI checklist, and PR expectations.

## License

MIT · [Bhavesh Barot](https://github.com/bhavesh2706) · [GitHub](https://github.com/bhavesh2706/smart-bottom-bar-ios) · [YouTube](https://youtube.com/shorts/HEwR31zqtgI)
