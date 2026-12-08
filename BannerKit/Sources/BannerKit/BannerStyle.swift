import UIKit

/// Visual appearance of the built-in `BannerView`. Mutate any property you like:
///
///     var style = BannerStyle()
///     style.cornerRadius = 24
///     style.blurStyle = .systemThinMaterial
public struct BannerStyle {
    public var backgroundColor: UIColor = .secondarySystemBackground
    /// When set, a blur view is placed behind the content.
    public var blurStyle: UIBlurEffect.Style? = nil

    public var titleColor: UIColor = .label
    public var messageColor: UIColor = .secondaryLabel
    public var iconTintColor: UIColor = .systemBlue

    // Text-style fonts scale with Dynamic Type. If you supply custom fonts,
    // wrap them in UIFontMetrics so they scale too.
    public var titleFont: UIFont = .preferredFont(forTextStyle: .headline)
    public var messageFont: UIFont = .preferredFont(forTextStyle: .subheadline)

    public var cornerRadius: CGFloat = 16
    public var contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
    public var iconSize: CGFloat = 28

    public var shadowColor: UIColor = .black
    public var shadowOpacity: Float = 0.15
    public var shadowRadius: CGFloat = 12
    public var shadowOffset = CGSize(width: 0, height: 4)

    public init() {}
}
