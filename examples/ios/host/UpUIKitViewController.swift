import SwiftUI
import UIKit

/// Drop-in UIKit ViewController hosting an isomorphic `up` native app via UIHostingController.
/// Allows any existing UIKit / Storyboard / Coordinator iOS app to embed `up` screens directly.
public final class UpUIKitViewController: UIViewController {
    private var hostingController: UIHostingController<UpSwiftUIHost>?

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let host = UIHostingController(rootView: UpSwiftUIHost())
        addChild(host)
        host.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(host.view)
        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            host.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        host.didMove(toParent: self)
        self.hostingController = host
    }
}
