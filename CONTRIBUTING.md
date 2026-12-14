# Contributing

Thanks for helping improve **SmartBottomBar**. The library ships with **zero third-party dependencies** (UIKit / SwiftUI only) and mirrors [`react-native-smart-bottom-bars`](https://github.com/bhavesh2706/smart-bottom-bar) — please keep both invariants.

## Ways to help

- **Report a bug** — open an [issue](https://github.com/bhavesh2706/smart-bottom-bar-ios/issues) with the variant, iOS version, device or simulator, a minimal `SBBSmartBottomBarConfiguration` snippet, and a screenshot or screen recording.
- **Request a feature** — describe the use case first (what your users need), then the API you have in mind.
- **Send a PR** — small, focused changes are reviewed fastest.

## Prerequisites

- Xcode 15+
- CocoaPods 1.11+
- iOS 15.0 deployment target
- An iOS Simulator (and ideally a physical device) for UI checks

## Setup

```sh
git clone https://github.com/bhavesh2706/smart-bottom-bar-ios.git
cd smart-bottom-bar-ios

cd Example
pod install
open SmartBottomBarExample.xcworkspace
```

Run the **SmartBottomBarExample** scheme on a simulator. Env vars for screenshot automation:

| Variable | Meaning |
| --- | --- |
| `SBB_VARIANT` | Variant index `0…8` (Flat → Sidebar) |
| `SBB_TAB` | Active tab key (`home`, `search`, `alerts`, `profile`, …) |

```sh
SIMCTL_CHILD_SBB_VARIANT=3 SIMCTL_CHILD_SBB_TAB=home \
  xcrun simctl launch <UDID> com.bhaveshbarot.SmartBottomBarExample
```

## Project layout

```
Sources/SmartBottomBar/
  SmartBottomBarView.swift       UIKit entry (@objc)
  SmartBottomBar+SwiftUI.swift   SwiftUI wrapper
  Models/                        Items, enums, configuration
  Theme/                         Heights, palettes, shadows
  Engine/                        Selection, insets, keyboard, resolve
  Components/                    Tab cell, FAB, badge
  Variants/VariantLayoutView.swift   Nine visual layouts
Example/                         Demo app + Swift / SwiftUI / ObjC samples
media/                           README GIFs and screenshots
SmartBottomBar.podspec
```

Variant chrome stays in `VariantLayoutView`; selection / insets / palette live in `BarEngine`. Prefer extending a shared component over adding one-off variant code.

## Verify every change

```sh
# Podspec syntax
pod spec lint SmartBottomBar.podspec --quick --allow-warnings

# Example build
cd Example
pod install
xcodebuild -workspace SmartBottomBarExample.xcworkspace \
  -scheme SmartBottomBarExample \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  -configuration Debug build
```

For UI or behavior changes, also run the example on a **simulator** (and a **device** when safe-area / blur matter).

### UI checklist

Use the example chips and check each affected variant with:

- [ ] **light** and **dark** appearance
- [ ] **center FAB** on and off
- [ ] tapping every tab, the FAB, and re-tapping the active tab
- [ ] keyboard hide / offset if you touched that path
- [ ] Dynamic Type / large content if you touched labels
- [ ] RTL if you touched layout
- [ ] **Wave / Curved** — silhouette stable across tabs; first chip tap matches a later visit; labels fully visible above the home indicator; bar still edge-bleeds into the safe area

## Working rules

1. **No regressions** — re-check flows that already worked, not just the new one.
2. **Zero third-party deps** — never add a CocoaPods / SPM dependency beyond system frameworks.
3. **Opt-in, backward compatible** — new `@objc` properties are optional; defaults keep today's look and behavior.
4. **Safe area as data** — accept `SBBEdgeInsets` / `safeArea`; do not wrap hosts in extra safe-area containers that double-pad.
5. **Accessibility** — keep 44×44 targets, selected / disabled traits, badge announcements, Reduce Motion / Reduce Transparency.
6. **Consistency** — reuse existing names (`colors.fab`, `selectionStyle`, …) before inventing new ones, and document every new prop in the README.
7. **Commits** — author as **BhaveshBarot \<bhaveshbarot2706@gmail.com\>** for library history.

## Adding a variant

1. Add the case to `SBBBottomBarVariant` in `BottomBarTypes.swift`.
2. Height / palette / shadow defaults in `Theme.swift` if they differ.
3. Layout branch in `VariantLayoutView`.
4. Chip + sample in `Example/SmartBottomBarExample/DemoViewController.swift`.
5. README row under **Variants**.

## Pull requests

- Keep diffs focused; one feature or fix per PR.
- Describe **what** changed, **why**, and **how you tested** (pod lint, build, devices / variants checked). Screenshots or GIFs for visual changes.
- Local notes, IDE / agent files, DerivedData and secrets are gitignored — never force-add them.

## License

By contributing you agree that your contributions are licensed under the [MIT License](LICENSE).
