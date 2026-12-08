import SwiftUI
import UIKit

@MainActor
public final class BannerManager {
    public static let shared = BannerManager()

    /// Used when a `show` call doesn't pass its own configuration.
    public var defaultConfiguration = BannerConfiguration()

    private struct Entry {
        let id = UUID()
        let content: BannerContent
        let configuration: BannerConfiguration
        let duration: TimeInterval?
        let onTap: (() -> Void)?
        let haptic: UINotificationFeedbackGenerator.FeedbackType?
        let announcement: String?
        weak var scene: UIWindowScene?
    }

    private var queue: [Entry] = []
    private var current: Entry?
    private var window: BannerWindow?
    private var container: BannerContainerViewController?
    private var dismissTask: Task<Void, Never>?
    private var isDismissing = false

    private init() {}

    // MARK: Public API

    /// Built-in banner.
    public func show(_ item: BannerItem, configuration: BannerConfiguration? = nil, scene: UIWindowScene? = nil) {
        let view = BannerView(item: item)
        let announcement = [item.title, item.message].compactMap { $0 }.joined(separator: ". ")
        enqueue(
            content: .fitting(view), duration: item.duration, configuration: configuration,
            scene: scene, onTap: item.onTap, haptic: item.kind.haptic, announcement: announcement
        )
    }

    /// Your own UIKit view. Use Auto Layout so its height can be derived from a given width.
    public func show(
        view: UIView,
        duration: TimeInterval? = 3,
        configuration: BannerConfiguration? = nil,
        scene: UIWindowScene? = nil,
        onTap: (() -> Void)? = nil
    ) {
        enqueue(
            content: .fitting(view), duration: duration, configuration: configuration,
            scene: scene, onTap: onTap, haptic: nil, announcement: nil
        )
    }

    /// Your own SwiftUI view.
    public func show<Content: View>(
        duration: TimeInterval? = 3,
        configuration: BannerConfiguration? = nil,
        scene: UIWindowScene? = nil,
        onTap: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) {
        let host = UIHostingController(rootView: content())
        host.view.backgroundColor = .clear
        let bannerContent = BannerContent(view: host.view, child: host) { width in
            host.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude)).height
        }
        enqueue(
            content: bannerContent, duration: duration, configuration: configuration,
            scene: scene, onTap: onTap, haptic: nil, announcement: nil
        )
    }

    public func dismiss(animated: Bool = true) {
        dismissCurrent(animated: animated)
    }

    public func dismissAll(animated: Bool = true) {
        queue.removeAll()
        dismissCurrent(animated: animated)
    }

    // MARK: Queue

    private func enqueue(
        content: BannerContent,
        duration: TimeInterval?,
        configuration: BannerConfiguration?,
        scene: UIWindowScene?,
        onTap: (() -> Void)?,
        haptic: UINotificationFeedbackGenerator.FeedbackType?,
        announcement: String?
    ) {
        let config = configuration ?? defaultConfiguration
        let entry = Entry(
            content: content, configuration: config, duration: duration,
            onTap: onTap, haptic: haptic, announcement: announcement, scene: scene
        )

        if config.policy == .replaceCurrent {
            queue = [entry]
            if current != nil {
                dismissCurrent(animated: true) // next banner appears after the dismiss completes
                return
            }
        } else {
            queue.append(entry)
        }
        presentNextIfNeeded()
    }

    private func presentNextIfNeeded() {
        guard current == nil, !isDismissing else { return }
        while !queue.isEmpty {
            let entry = queue.removeFirst()
            guard let scene = entry.scene ?? Self.activeScene() else { continue }
            present(entry, in: scene)
            return
        }
    }

    private func present(_ entry: Entry, in scene: UIWindowScene) {
        current = entry
        let id = entry.id

        let window = BannerWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.backgroundColor = .clear
        let container = BannerContainerViewController(configuration: entry.configuration)
        window.rootViewController = container
        window.isHidden = false
        window.layoutIfNeeded()
        self.window = window
        self.container = container

        var tapHandler: (() -> Void)?
        if let tap = entry.onTap {
            tapHandler = { [weak self] in
                tap()
                self?.dismiss(ifCurrent: id)
            }
        }
        container.show(entry.content, onTap: tapHandler) { [weak self] in
            self?.dismiss(ifCurrent: id)
        }

        if entry.configuration.playsHaptics, let haptic = entry.haptic {
            UINotificationFeedbackGenerator().notificationOccurred(haptic)
        }
        if let text = entry.announcement {
            UIAccessibility.post(notification: .announcement, argument: text)
        }

        if let duration = entry.duration {
            dismissTask = Task { [weak self] in
                try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
                guard !Task.isCancelled else { return }
                self?.dismiss(ifCurrent: id)
            }
        }
    }

    private func dismiss(ifCurrent id: UUID) {
        guard current?.id == id else { return }
        dismissCurrent(animated: true)
    }

    private func dismissCurrent(animated: Bool) {
        guard let container = container, current != nil, !isDismissing else { return }
        isDismissing = true
        dismissTask?.cancel()
        dismissTask = nil
        container.dismissBanner(animated: animated) { [weak self] in
            guard let self = self else { return }
            self.window?.isHidden = true
            self.window = nil
            self.container = nil
            self.current = nil
            self.isDismissing = false
            self.presentNextIfNeeded()
        }
    }

    private static func activeScene() -> UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.first { $0.activationState == .foregroundActive }
            ?? scenes.first { $0.activationState == .foregroundInactive }
            ?? scenes.first
    }
}
