import UIKit

/// Anything that can be shown as a banner: a view, its optional owning child
/// view controller (SwiftUI hosting) and a way to measure its height for a width.
struct BannerContent {
    let view: UIView
    let child: UIViewController?
    let height: (CGFloat) -> CGFloat

    static func fitting(_ view: UIView) -> BannerContent {
        BannerContent(view: view, child: nil) { width in
            view.systemLayoutSizeFitting(
                CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
                withHorizontalFittingPriority: .required,
                verticalFittingPriority: .fittingSizeLevel
            ).height
        }
    }
}
