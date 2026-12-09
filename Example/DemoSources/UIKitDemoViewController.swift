import SwiftUI
import UIKit
import BannerKit

final class UIKitDemoViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let button = UIButton(type: .system)
        button.setTitle("Show banner from UIKit", for: .normal)
        button.addTarget(self, action: #selector(showBanner), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(button)
        NSLayoutConstraint.activate([
            button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            button.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc private func showBanner() {
        BannerManager.shared.show(
            BannerItem(title: "Hello from UIKit", message: "Same API as SwiftUI.", kind: .success)
        )
    }
}

struct UIKitDemoView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIKitDemoViewController { UIKitDemoViewController() }
    func updateUIViewController(_ uiViewController: UIKitDemoViewController, context: Context) {}
}
