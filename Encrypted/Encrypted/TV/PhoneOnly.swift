import SwiftUI

/// Draws its content the way iOS draws a password field: visible on the phone, blank in any copy of the screen.
///
/// This backs up `TVLink.keyIsSafe`. Going home can start the TV copying a moment before the app is told it left, and
/// this doesn't depend on timing. iOS has no public view for it, so it borrows the one inside a secure text field.
/// If a future iOS changes that, the content still shows on the phone and `keyIsSafe` is the only guard.
struct PhoneOnly<Content: View>: UIViewControllerRepresentable {
    @ViewBuilder var content: Content

    func makeUIViewController(context: Context) -> Host { Host(content: content) }
    func updateUIViewController(_ host: Host, context: Context) { host.inner.rootView = content }

    final class Host: UIViewController {
        let inner: UIHostingController<Content>
        private let field = UITextField()

        init(content: Content) {
            inner = UIHostingController(rootView: content)
            super.init(nibName: nil, bundle: nil)
        }

        required init?(coder: NSCoder) { nil }

        /// False if this iOS no longer offers the protected view.
        private(set) var isProtected = false

        override func loadView() {
            field.isSecureTextEntry = true
            let canvas = field.subviews.first { String(describing: type(of: $0)).contains("Canvas") }
            isProtected = canvas != nil
            let root = canvas ?? UIView()
            root.subviews.forEach { $0.removeFromSuperview() }
            root.isUserInteractionEnabled = true
            view = root
        }

        override func viewDidLoad() {
            super.viewDidLoad()
            addChild(inner)
            inner.view.backgroundColor = .clear
            inner.view.frame = view.bounds
            inner.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            inner.sizingOptions = []
            inner.safeAreaRegions = []
            view.addSubview(inner.view)
            inner.didMove(toParent: self)
        }
    }
}
