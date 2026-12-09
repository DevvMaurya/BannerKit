# BannerKit demo app

1. Xcode → File → New → Project → iOS → App. Name it `BannerDemo`, Interface: SwiftUI,
   and save it inside this `Example` folder.
2. Delete the generated `BannerDemoApp.swift` and `ContentView.swift`.
3. Drag the three files from `DemoSources/` into the project (check "Copy items if needed" off,
   and tick the BannerDemo target).
4. File → Add Package Dependencies → Add Local… → choose the repo root (the folder containing
   `Package.swift`) and add the `BannerKit` library to the BannerDemo target.
5. Run on an iPhone simulator, then an iPad simulator. Rotate and try Split View.
   If a Duo simulator is available, test it folded and unfolded.
