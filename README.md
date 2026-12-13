# SmartBottomBar (iOS)

[![CocoaPods](https://img.shields.io/badge/CocoaPods-SmartBottomBar-red.svg)](SmartBottomBar.podspec)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![platforms](https://img.shields.io/badge/platform-iOS%2015%2B-lightgrey.svg)
![languages](https://img.shields.io/badge/Swift%20%7C%20SwiftUI%20%7C%20ObjC-supported-brightgreen.svg)
![dependencies](https://img.shields.io/badge/deps-0-brightgreen.svg)

Pure native **UIKit** bottom tab bar with **nine visual variants** — the iOS CocoaPods twin of [`react-native-smart-bottom-bars`](https://www.npmjs.com/package/react-native-smart-bottom-bars).

Works from **Swift**, **SwiftUI**, and **Objective-C**. Zero third-party dependencies.

<p align="center">
  <img src="media/demo-lcd.png" alt="SmartBottomBar liquidGlass demo on iPhone Simulator" width="280" />
</p>

## Features

- **9 styles, one API** — `flat`, `curved`, `floating`, `wave`, `liquidGlass`, `notchedFab`, `material`, `segmented`, `sidebar`
- **Center FAB** — mark an item with `isFab` / `fabKey` (2 + FAB + 2)
- **Liquid Glass** — frosted capsule + selection lens; respects Reduce Transparency
- **Theming** — light/dark palettes, brand color overrides, icon size, badges
- **Production details** — safe-area insets as data, keyboard hide/offset, RTL, tablet sidebar breakpoint
- **Accessible** — 44×44 hit targets, selected/disabled traits, badge announcements, Reduce Motion

## Install (CocoaPods)

Add to your app `Podfile`:

```ruby
platform :ios, '15.0'
use_frameworks!

target 'YourApp' do
  # From git (recommended until trunk publish)
  pod 'SmartBottomBar',
      :git => 'https://github.com/bhavesh2706/smart-bottom-bar-ios.git',
      :tag => '1.0.0'

  # Or local path while developing the library
  # pod 'SmartBottomBar', :path => '../smartBottomBariOS'
end
```

Then:

```sh
pod install
```

Open the `.xcworkspace` and import:

| Language | Import |
| --- | --- |
| Swift / SwiftUI | `import SmartBottomBar` |
| Objective-C | `@import SmartBottomBar;` |

## Quick start (Swift / UIKit)

```swift
import SmartBottomBar

let home = SBBBottomBarItem(key: "home", label: "Home", systemImage: "house", activeSystemImage: "house.fill")
home.badgeValue = 3
let add = SBBBottomBarItem(key: "add", label: "Add", systemImage: "plus")
add.isFab = true

let config = SBBSmartBottomBarConfiguration()
config.items = [home, /* … */, add, /* … */]
config.variant = .liquidGlass
config.activeKey = "home"
config.onChange = { key, index in
  // drive your navigation
}

let bar = SmartBottomBarView(configuration: config)
view.addSubview(bar)
// pin leading / trailing / bottom
```

## SwiftUI

```swift
import SwiftUI
import SmartBottomBar

struct RootView: View {
  @State private var tab = "home"
  var body: some View {
    ZStack(alignment: .bottom) {
      Text(tab)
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
config.variant = SBBBottomBarVariantFlat;
config.activeKey = @"home";
config.onChange = ^(NSString *key, NSInteger index) { /* … */ };

SBBSmartBottomBarView *bar = [[SBBSmartBottomBarView alloc] initWithConfiguration:config];
```

See [Example/Usage-Swift.swift](Example/Usage-Swift.swift), [Example/Usage-SwiftUI.swift](Example/Usage-SwiftUI.swift), and [Example/Usage-ObjectiveC.m](Example/Usage-ObjectiveC.m).

## Variants

| `variant` | Look |
| --- | --- |
| `flat` (default) | iOS-style bar + sliding indicator |
| `curved` | Convex bump + raised FAB |
| `floating` | Detached rounded pill |
| `wave` | Bubble lifts the active tab |
| `liquidGlass` | Translucent capsule + lens |
| `notchedFab` | Scene-colored notch + FAB |
| `material` | Material 3 pill indicator |
| `segmented` | Equal capsules |
| `sidebar` | Vertical rail (or auto via `breakpoint`) |

## Configuration (parity with RN)

| Prop | Type | Notes |
| --- | --- | --- |
| `items` | `[SBBBottomBarItem]` | keys, labels, SF Symbol / `UIImage`, badges, `isFab` |
| `variant` | `SBBBottomBarVariant` | nine styles |
| `activeKey` / `onChange` | controlled selection | re-tap fires `onDoubleTap` / `onScrollToTop` |
| `insets` / `safeArea` | safe area as data | pass `view.safeAreaInsets` |
| `colors` / `colorScheme` | theming | `.auto` / `.light` / `.dark` |
| `keyboardBehavior` | hide / offset / none | default hide |
| `glass` | liquid glass options | intensity, tint, FAB raised/embedded |
| `breakpoint` | CGFloat | auto-switch to sidebar (e.g. `768`) |
| `hapticFeedback` | block | host owns haptics |

## Example Podfile (local)

```sh
cd Example
pod install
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

## License

MIT © Bhavesh Barot — see [LICENSE](LICENSE).
