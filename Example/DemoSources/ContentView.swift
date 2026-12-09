import SwiftUI
import BannerKit

struct ContentView: View {
    @State private var banner: BannerItem?
    @State private var atBottom = false
    @State private var alignment: BannerAlignment = .center
    @State private var showUIKitSheet = false

    private var configuration: BannerConfiguration {
        var c = BannerConfiguration()
        c.position = atBottom ? .bottom : .top
        c.alignment = alignment
        return c
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Layout") {
                    Toggle("Show at bottom", isOn: $atBottom)
                    Picker("Alignment", selection: $alignment) {
                        Text("Leading").tag(BannerAlignment.leading)
                        Text("Center").tag(BannerAlignment.center)
                        Text("Trailing").tag(BannerAlignment.trailing)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Built-in kinds") {
                    Button("Info") { show(.info, "Heads up", "Something you should know.") }
                    Button("Success") { show(.success, "Saved", "Your changes are live.") }
                    Button("Warning") { show(.warning, "Low storage", "Free up space soon.") }
                    Button("Error") { show(.error, "Upload failed", "Check your connection and try again.") }
                }

                Section("Customization") {
                    Button("Blurred, rounded style") {
                        var style = BannerStyle()
                        style.blurStyle = .systemThinMaterial
                        style.backgroundColor = .clear
                        style.cornerRadius = 28
                        BannerManager.shared.show(
                            BannerItem(title: "Custom style", message: "Blur + big corners", kind: .info, style: style),
                            configuration: configuration
                        )
                    }
                    Button("Custom SwiftUI banner") {
                        BannerManager.shared.show(configuration: configuration) {
                            HStack(spacing: 12) {
                                Image(systemName: "bell.badge.fill").foregroundColor(.pink)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Custom SwiftUI view").font(.headline)
                                    Text("Any SwiftUI content works.").font(.subheadline).foregroundColor(.secondary)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding()
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                        }
                    }
                    Button("Tappable banner (sticky)") {
                        BannerManager.shared.show(
                            BannerItem(title: "Tap me", message: "I stay until tapped or swiped.", duration: nil, onTap: {
                                print("Banner tapped")
                            }),
                            configuration: configuration
                        )
                    }
                }

                Section("Behavior") {
                    Button("Queue three banners") {
                        for i in 1...3 { show(.info, "Banner \(i)", "Shown one after another.") }
                    }
                    Button("Using .banner(item:) binding") {
                        banner = BannerItem(title: "From a binding", message: "Set a @State to show.", kind: .success)
                    }
                    Button("Dismiss all", role: .destructive) { BannerManager.shared.dismissAll() }
                }

                Section("UIKit") {
                    Button("Open UIKit screen") { showUIKitSheet = true }
                }
            }
            .navigationTitle("BannerKit Demo")
        }
        .navigationViewStyle(.stack)
        .banner(item: $banner, configuration: configuration)
        .sheet(isPresented: $showUIKitSheet) { UIKitDemoView() }
    }

    private func show(_ kind: BannerItem.Kind, _ title: String, _ message: String) {
        BannerManager.shared.show(BannerItem(title: title, message: message, kind: kind), configuration: configuration)
    }
}
