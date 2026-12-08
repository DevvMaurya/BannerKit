import UIKit

public struct BannerItem: Identifiable {
    public enum Kind {
        case info, success, warning, error, custom

        var defaultIconName: String? {
            switch self {
            case .info: return "info.circle.fill"
            case .success: return "checkmark.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            case .error: return "xmark.octagon.fill"
            case .custom: return nil
            }
        }

        var tint: UIColor {
            switch self {
            case .info: return .systemBlue
            case .success: return .systemGreen
            case .warning: return .systemOrange
            case .error: return .systemRed
            case .custom: return .label
            }
        }

        var haptic: UINotificationFeedbackGenerator.FeedbackType? {
            switch self {
            case .success: return .success
            case .warning: return .warning
            case .error: return .error
            case .info, .custom: return nil
            }
        }

        public var defaultStyle: BannerStyle {
            var style = BannerStyle()
            style.iconTintColor = tint
            return style
        }
    }

    public let id = UUID()
    public var title: String
    public var message: String?
    public var kind: Kind
    /// Overrides the icon implied by `kind`.
    public var icon: UIImage?
    public var style: BannerStyle
    /// Seconds on screen. `nil` keeps the banner until dismissed (tap, swipe or code).
    public var duration: TimeInterval?
    public var onTap: (() -> Void)?

    public init(
        title: String,
        message: String? = nil,
        kind: Kind = .info,
        icon: UIImage? = nil,
        style: BannerStyle? = nil,
        duration: TimeInterval? = 3,
        onTap: (() -> Void)? = nil
    ) {
        self.title = title
        self.message = message
        self.kind = kind
        self.icon = icon
        self.style = style ?? kind.defaultStyle
        self.duration = duration
        self.onTap = onTap
    }
}
