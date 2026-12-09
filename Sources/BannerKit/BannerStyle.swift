import UIKit

/// Visual appearance of the built-in `BannerView`. Mutate any property you like:
///
///     var style = BannerItem.Kind.success.defaultStyle   // start from a preset...
///     style.cornerRadius = 24                       // ...and tweak it
///     style.borderWidth = 0
public struct BannerStyle {
    // Card
    public var backgroundColor: UIColor = .secondarySystemBackground
    /// When set, a blur view is placed behind the content.
    public var blurStyle: UIBlurEffect.Style? = nil
    public var cornerRadius: CGFloat = 16
    public var borderColor: UIColor? = nil
    public var borderWidth: CGFloat = 0
    public var contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)

    // Text. Text-style fonts scale with Dynamic Type. If you supply a custom font
    // (e.g. Poppins), wrap it in UIFontMetrics so it scales too.
    public var titleColor: UIColor = .label
    public var messageColor: UIColor = .secondaryLabel
    public var titleFont: UIFont = .preferredFont(forTextStyle: .headline)
    public var messageFont: UIFont = .preferredFont(forTextStyle: .subheadline)

    // Icon, plain
    public var iconTintColor: UIColor = .systemBlue
    public var iconSize: CGFloat = 28

    // Icon, badge: when `iconBadgeColor` is set the icon is drawn as a glyph
    // inside a filled rounded square.
    public var iconBadgeColor: UIColor? = nil
    public var iconGlyphColor: UIColor = .white
    public var iconBadgeSize: CGFloat = 32
    public var iconBadgeCornerRadius: CGFloat = 8
    public var iconGlyphSize: CGFloat = 16

    // Shadow
    public var shadowColor: UIColor = .black
    public var shadowOpacity: Float = 0.15
    public var shadowRadius: CGFloat = 12
    public var shadowOffset = CGSize(width: 0, height: 4)

    public init() {}
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    static func dynamic(light: UIColor, dark: UIColor) -> UIColor {
        UIColor { $0.userInterfaceStyle == .dark ? dark : light }
    }
}
