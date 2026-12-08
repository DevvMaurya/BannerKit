import SwiftUI

public extension View {
    /// Shows a banner whenever `item` is set. The binding is reset to `nil` right away;
    /// `BannerManager` owns the banner's lifetime from then on.
    func banner(item: Binding<BannerItem?>, configuration: BannerConfiguration? = nil) -> some View {
        modifier(BannerModifier(item: item, configuration: configuration))
    }
}

private struct BannerModifier: ViewModifier {
    @Binding var item: BannerItem?
    let configuration: BannerConfiguration?

    func body(content: Content) -> some View {
        content.onChangeCompat(of: item?.id) { _ in
            guard let pending = item else { return }
            item = nil
            BannerManager.shared.show(pending, configuration: configuration)
        }
    }
}

private extension View {
    @ViewBuilder
    func onChangeCompat<V: Equatable>(of value: V, _ action: @escaping (V) -> Void) -> some View {
        if #available(iOS 17.0, *) {
            onChange(of: value) { _, new in action(new) }
        } else {
            onChange(of: value, perform: action)
        }
    }
}
