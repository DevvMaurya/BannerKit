# BannerKit

Customizable in-app notification banners for **UIKit and SwiftUI**, designed to adapt to
iPhone, iPad and foldable iPhone (iPhone Duo) layouts. iOS 15+, no dependencies.

## Install
Xcode → File → Add Package Dependencies → your repo URL.

## Use

```swift
import BannerKit

// UIKit or SwiftUI: same call
BannerManager.shared.show(BannerItem(title: "Saved", message: "Your changes are live", kind: .success))
```

SwiftUI binding style:

```swift
@State private var banner: BannerItem?

Button("Show") { banner = BannerItem(title: "Hello") }
    .banner(item: $banner)
```

Fully custom content:

```swift
BannerManager.shared.show { MySwiftUIBanner() }      // SwiftUI view
BannerManager.shared.show(view: MyUIKitBannerView())  // UIView (Auto Layout)
```

## Customize

```swift
var style = BannerStyle()
style.cornerRadius = 24
style.blurStyle = .systemThinMaterial
style.titleFont = UIFontMetrics(forTextStyle: .headline)
    .scaledFont(for: .systemFont(ofSize: 17, weight: .bold))

var config = BannerConfiguration()
config.position = .bottom
config.maxWidth = 420
config.alignment = .trailing

BannerManager.shared.show(BannerItem(title: "Hi", style: style), configuration: config)
BannerManager.shared.defaultConfiguration = config   // app-wide default
```

## How foldable / large-screen support works
- Layout depends only on the window bounds and safe area, never on a device model.
  It is re-run whenever either changes (rotation, fold/unfold, Split View, Stage Manager).
- `maxWidth` + `alignment` keep the banner from stretching across a wide inner display.
- `exclusionRectsProvider` lets you keep the banner clear of any region (e.g. a hinge area).
- Dynamic Type, Reduce Motion, VoiceOver announcement and RTL are handled.

## Tests
Layout tests are UIKit-based, so run them on an iOS simulator:

    xcodebuild test -scheme BannerKit -destination 'platform=iOS Simulator,name=<any installed iPhone>'

## Roadmap ideas
Pause-on-touch timer, drag-to-dismiss with velocity, per-scene queues, action buttons, snapshot tests.
