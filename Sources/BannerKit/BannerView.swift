import UIKit

/// The built-in banner. You can also instantiate it yourself and show it with
/// `BannerManager.show(view:)`, or skip it entirely and show your own view.
public final class BannerView: UIView {
    public let item: BannerItem

    private let cardView = UIView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()

    public init(item: BannerItem) {
        self.item = item
        super.init(frame: .zero)
        setUp()
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func setUp() {
        let style = item.style

        // Shadow lives on self; clipping (corner radius / blur) lives on cardView.
        layer.shadowOpacity = style.shadowOpacity
        layer.shadowRadius = style.shadowRadius
        layer.shadowOffset = style.shadowOffset

        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = style.backgroundColor
        cardView.layer.cornerRadius = style.cornerRadius
        cardView.layer.cornerCurve = .continuous
        cardView.layer.borderWidth = style.borderWidth
        cardView.layer.masksToBounds = true
        addSubview(cardView)
        pin(cardView, to: self)

        if let blurStyle = style.blurStyle {
            let blur = UIVisualEffectView(effect: UIBlurEffect(style: blurStyle))
            blur.translatesAutoresizingMaskIntoConstraints = false
            cardView.addSubview(blur)
            pin(blur, to: cardView)
        }

        titleLabel.text = item.title
        titleLabel.font = style.titleFont
        titleLabel.textColor = style.titleColor
        titleLabel.numberOfLines = 0
        titleLabel.adjustsFontForContentSizeCategory = true

        messageLabel.text = item.message
        messageLabel.font = style.messageFont
        messageLabel.textColor = style.messageColor
        messageLabel.numberOfLines = 0
        messageLabel.adjustsFontForContentSizeCategory = true
        messageLabel.isHidden = (item.message ?? "").isEmpty

        let textStack = UIStackView(arrangedSubviews: [titleLabel, messageLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        let root = UIStackView()
        root.axis = .horizontal
        root.alignment = .center
        root.spacing = style.iconBadgeColor == nil ? 12 : 14
        root.translatesAutoresizingMaskIntoConstraints = false

        if let image = resolveIcon(style: style) {
            root.addArrangedSubview(makeIconView(image: image, style: style))
        }
        root.addArrangedSubview(textStack)

        cardView.addSubview(root)
        let insets = style.contentInsets
        NSLayoutConstraint.activate([
            root.topAnchor.constraint(equalTo: cardView.topAnchor, constant: insets.top),
            root.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -insets.bottom),
            root.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: insets.leading),
            root.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -insets.trailing)
        ])

        isAccessibilityElement = true
        accessibilityLabel = [item.title, item.message].compactMap { $0 }.joined(separator: ", ")

        updateDynamicColors()
    }

    // MARK: Icon

    private func resolveIcon(style: BannerStyle) -> UIImage? {
        if let custom = item.icon { return custom }
        guard let name = item.kind.defaultIconName else { return nil }
        let config = UIImage.SymbolConfiguration(
            pointSize: style.iconBadgeColor == nil ? style.iconSize : style.iconGlyphSize,
            weight: style.iconBadgeColor == nil ? .regular : .heavy
        )
        return UIImage(systemName: name, withConfiguration: config)
            ?? UIImage(systemName: "info.circle.fill")
    }

    private func makeIconView(image: UIImage, style: BannerStyle) -> UIView {
        guard let badgeColor = style.iconBadgeColor else {
            let iconView = UIImageView(image: image)
            iconView.tintColor = style.iconTintColor
            iconView.contentMode = .scaleAspectFit
            iconView.setContentHuggingPriority(.required, for: .horizontal)
            iconView.setContentCompressionResistancePriority(.required, for: .horizontal)
            NSLayoutConstraint.activate([
                iconView.widthAnchor.constraint(equalToConstant: style.iconSize),
                iconView.heightAnchor.constraint(equalToConstant: style.iconSize)
            ])
            return iconView
        }

        let badge = UIView()
        badge.backgroundColor = badgeColor
        badge.layer.cornerRadius = style.iconBadgeCornerRadius
        badge.layer.cornerCurve = .continuous
        badge.setContentHuggingPriority(.required, for: .horizontal)
        badge.setContentCompressionResistancePriority(.required, for: .horizontal)

        let glyph = UIImageView(image: image.withRenderingMode(.alwaysTemplate))
        glyph.tintColor = style.iconGlyphColor
        glyph.contentMode = .scaleAspectFit
        glyph.translatesAutoresizingMaskIntoConstraints = false
        badge.addSubview(glyph)

        NSLayoutConstraint.activate([
            badge.widthAnchor.constraint(equalToConstant: style.iconBadgeSize),
            badge.heightAnchor.constraint(equalToConstant: style.iconBadgeSize),
            glyph.centerXAnchor.constraint(equalTo: badge.centerXAnchor),
            glyph.centerYAnchor.constraint(equalTo: badge.centerYAnchor),
            glyph.widthAnchor.constraint(equalToConstant: style.iconGlyphSize),
            glyph.heightAnchor.constraint(equalToConstant: style.iconGlyphSize)
        ])
        return badge
    }

    // MARK: Dynamic colors (CGColors don't follow Dark Mode on their own)

    private func updateDynamicColors() {
        let style = item.style
        layer.shadowColor = style.shadowColor.resolvedColor(with: traitCollection).cgColor
        cardView.layer.borderColor = style.borderColor?.resolvedColor(with: traitCollection).cgColor
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        updateDynamicColors()
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: item.style.cornerRadius).cgPath
    }

    public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateDynamicColors()
    }

    private func pin(_ child: UIView, to parent: UIView) {
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: parent.topAnchor),
            child.bottomAnchor.constraint(equalTo: parent.bottomAnchor),
            child.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: parent.trailingAnchor)
        ])
    }
}
