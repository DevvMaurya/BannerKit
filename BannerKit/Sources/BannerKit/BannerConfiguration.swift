import UIKit

public enum BannerPosition { case top, bottom }

/// Horizontal alignment used when the banner is narrower than the available width
/// (iPad, iPhone Duo unfolded, Split View, Stage Manager...).
public enum BannerAlignment { case leading, center, trailing }

public enum BannerPresentationPolicy {
    /// New banners wait for the current one to finish.
    case queue
    /// New banners dismiss the current one and drop anything still queued.
    case replaceCurrent
}

public struct BannerConfiguration {
    public var position: BannerPosition = .top
    public var alignment: BannerAlignment = .center

    /// Upper bound for banner width. On a compact screen the banner uses the full
    /// available width; on a wide screen (unfolded Duo, iPad) it stops growing here.
    public var maxWidth: CGFloat = 520

    /// Distance from the safe area edges.
    public var margins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)

    public var policy: BannerPresentationPolicy = .queue
    public var animationDuration: TimeInterval = 0.45
    public var allowsSwipeToDismiss = true
    public var playsHaptics = true

    /// Optional hook: return rectangles (in the window's coordinate space) the banner
    /// must not overlap, e.g. a hinge/crease region. If the banner would intersect one,
    /// it is moved into the widest free horizontal region.
    public var exclusionRectsProvider: ((UIWindowScene) -> [CGRect])? = nil

    public init() {}
}
