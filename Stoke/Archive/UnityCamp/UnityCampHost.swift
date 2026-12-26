import SwiftUI
import UIKit

/// Host for Unity-as-a-Library camp view.
/// Full embed (UnityFramework inside Stoke) is the target. Until the Xcode
/// workspace links UnityFramework, this presents a clear handoff rather than
/// silently opening a second app icon.
struct UnityCampHost: UIViewControllerRepresentable {
    final class HostController: UIViewController {
        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = UIColor(red: 0.12, green: 0.14, blue: 0.16, alpha: 1)

            let label = UILabel()
            label.text = "Unity camp embed\ncoming into Stoke"
            label.textAlignment = .center
            label.numberOfLines = 0
            label.textColor = .white
            label.font = .systemFont(ofSize: 20, weight: .semibold)
            label.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(label)
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
                label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
                label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            ])
        }

        /// Call once UnityFramework is linked:
        /// ```
        /// let uf = UnityFramework.loadUnityFramework()
        /// uf?.runEmbedded(...)
        /// view.addSubview(uf.appController.rootView)
        /// ```
        func attachUnityView(_ unityView: UIView) {
            view.subviews.forEach { $0.removeFromSuperview() }
            unityView.frame = view.bounds
            unityView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.addSubview(unityView)
        }
    }

    func makeUIViewController(context: Context) -> HostController { HostController() }
    func updateUIViewController(_ uiViewController: HostController, context: Context) {}
}
