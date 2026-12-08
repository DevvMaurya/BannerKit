import UIKit

/// Window that lets every touch outside the banner fall through to the app below.
final class BannerWindow: UIWindow {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let hit = super.hitTest(point, with: event)
        return hit === rootViewController?.view ? nil : hit
    }
}

/// Root controller of the banner window. It re-lays out the banner every time its
/// bounds or safe area change. That covers rotation, split view, Stage Manager and
/// folding/unfolding, without any device-specific code.
final class BannerContainerViewController: UIViewController {
    private let configuration: BannerConfiguration
    private let host = UIView()
    private var content: BannerContent?
    private var onTap: (() -> Void)?
    private var onSwipeDismiss: (() -> Void)?

    init(configuration: BannerConfiguration) {
        self.configuration = configuration
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        host.backgroundColor = .clear
        host.isHidden = true
        view.addSubview(host)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutBanner()
    }

    // MARK: Present / dismiss

    func show(_ content: BannerContent, onTap: (() -> Void)?, onSwipeDismiss: @escaping () -> Void) {
        self.content = content
        self.onTap = onTap
        self.onSwipeDismiss = onSwipeDismiss

        if let child = content.child { addChild(child) }
        content.view.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(content.view)
        NSLayoutConstraint.activate([
            content.view.topAnchor.constraint(equalTo: host.topAnchor),
            content.view.bottomAnchor.constraint(equalTo: host.bottomAnchor),
            content.view.leadingAnchor.constraint(equalTo: host.leadingAnchor),
            content.view.trailingAnchor.constraint(equalTo: host.trailingAnchor)
        ])
        content.child?.didMove(toParent: self)

        installGestures()
        view.layoutIfNeeded()
        layoutBanner()
        host.isHidden = false

        if UIAccessibility.isReduceMotionEnabled {
            host.alpha = 0
        } else {
            host.transform = hiddenTransform()
        }
        UIView.animate(
            withDuration: configuration.animationDuration,
            delay: 0,
            usingSpringWithDamping: 0.85,
            initialSpringVelocity: 0.5,
            options: [.allowUserInteraction]
        ) {
            self.host.transform = .identity
            self.host.alpha = 1
        }
    }

    func dismissBanner(animated: Bool, completion: @escaping () -> Void) {
        let finish: () -> Void = { [weak self] in
            if let self = self, let content = self.content {
                if let child = content.child {
                    child.willMove(toParent: nil)
                    child.view.removeFromSuperview()
                    child.removeFromParent()
                }
                content.view.removeFromSuperview()
                self.content = nil
            }
            completion()
        }

        guard animated else { return finish() }
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseIn, .beginFromCurrentState]) {
            if UIAccessibility.isReduceMotionEnabled {
                self.host.alpha = 0
            } else {
                self.host.transform = self.hiddenTransform()
            }
        } completion: { _ in
            finish()
        }
    }

    // MARK: Layout

    private func layoutBanner() {
        guard let content = content, view.bounds.width > 0 else { return }

        var exclusions: [CGRect] = []
        if let scene = view.window?.windowScene, let provider = configuration.exclusionRectsProvider {
            exclusions = provider(scene)
        }

        let frame = BannerLayout.frame(
            in: view.bounds,
            safeArea: view.safeAreaInsets,
            configuration: configuration,
            exclusions: exclusions,
            isRTL: view.effectiveUserInterfaceLayoutDirection == .rightToLeft,
            height: content.height
        )
        // bounds + center (not frame) because host may carry an animation transform.
        host.bounds = CGRect(origin: .zero, size: frame.size)
        host.center = CGPoint(x: frame.midX, y: frame.midY)
    }

    private func hiddenTransform() -> CGAffineTransform {
        let minY = host.center.y - host.bounds.height / 2
        let maxY = host.center.y + host.bounds.height / 2
        let dy: CGFloat = configuration.position == .top
            ? -(maxY + 40)
            : (view.bounds.height - minY + 40)
        return CGAffineTransform(translationX: 0, y: dy)
    }

    // MARK: Gestures

    private func installGestures() {
        if onTap != nil {
            host.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        }
        if configuration.allowsSwipeToDismiss {
            let swipe = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe))
            swipe.direction = configuration.position == .top ? .up : .down
            host.addGestureRecognizer(swipe)
        }
    }

    @objc private func handleTap() { onTap?() }
    @objc private func handleSwipe() { onSwipeDismiss?() }
}
