import UIKit

public struct BannerItem: Identifiable {
    public enum Kind {
        case info, success, warning, error, custom

        /// SF Symbol shown in the badge.
        var defaultIconName: String? {
            switch self {
            case .info, .warning: return "info"
            case .success: return "checkmark"
            case .error: return "exclamationmark"
            case .custom: return nil
            }
        }

        /// Border + badge color.
        var accent: UIColor {
            switch self {
            case .info: return UIColor(hex: 0x4A90E2)
            case .success: return UIColor(hex: 0x5BB563)
            case .warning: return UIColor(hex: 0xF2C14E)
            case .error: return UIColor(hex: 0xE8645E)
            case .custom: return .label
            }
        }

        /// Soft tinted card background, with a darker variant for Dark Mode.
        var tintedBackground: UIColor {
            switch self {
            case .info: return .dynamic(light: UIColor(hex: 0xE8F1FC), dark: UIColor(hex: 0x1B2D44))
            case .success: return .dynamic(light: UIColor(hex: 0xE8F5E9), dark: UIColor(hex: 0x1F3A24))
            case .warning: return .dynamic(light: UIColor(hex: 0xFEF6E4), dark: UIColor(hex: 0x3D3317))
            case .error: return .dynamic(light: UIColor(hex: 0xFCE8E6), dark: UIColor(hex: 0x3D1F1E))
            case .custom: return .secondarySystemBackground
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

        /// Preset look: tinted card, colored border, rounded-square icon badge, no shadow.
        public var defaultStyle: BannerStyle {
            var style = BannerStyle()
            guard self != .custom else { return style }

            style.backgroundColor = tintedBackground
            style.borderColor = accent
            style.borderWidth = 1.5
            style.cornerRadius = 18
            style.contentInsets = NSDirectionalEdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 16)

            style.iconTintColor = accent
            style.iconBadgeColor = accent

            style.titleFont = UIFontMetrics(forTextStyle: .callout)
                .scaledFont(for: .systemFont(ofSize: 16, weight: .medium))

            style.shadowOpacity = 0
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
