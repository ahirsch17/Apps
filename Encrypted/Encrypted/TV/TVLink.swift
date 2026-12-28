import os
import SwiftUI

/// Knows whether the TV is showing our board, and so whether secrets are safe to draw on the phone.
///
/// When a phone mirrors its screen, iOS offers the app a second, separate screen. Drawing on that screen replaces
/// the copy of the phone. Until we have drawn on it, or once we leave the app, the TV may be copying the phone.
@MainActor
final class TVLink: ObservableObject {
    static let shared = TVLink()

    /// The board is on the TV right now, drawn by us.
    @Published private(set) var showing = false { didSet { log() } }
    /// The app is in front, with nothing pulled down over it.
    @Published private(set) var inFront = true { didSet { log() } }

    /// The one rule that protects the key.
    var keyIsSafe: Bool { showing && inFront }

    init(center: NotificationCenter = .default) {
        for (name, value) in [(UIApplication.willResignActiveNotification, false), (UIApplication.didBecomeActiveNotification, true)] {
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.inFront = value }
            }
        }
        #if DEBUG
        if TestHooks.has(TestHooks.fakeTV) {
            tvAppeared(settle: .zero)
            center.addObserver(forName: TestHooks.tvOff, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.tvLeft() }
            }
            center.addObserver(forName: TestHooks.tvOn, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.tvAppeared(settle: .zero) }
            }
        }
        #endif
    }

    /// iOS keeps copying the phone for a moment after our window is up, so wait before trusting it.
    func tvAppeared(_ window: AnyHashable = 0, settle: Duration = .seconds(1)) {
        current = window
        arrival?.cancel()
        arrival = Task {
            try? await Task.sleep(for: settle)
            if !Task.isCancelled { showing = true }
        }
    }

    /// After a quick replug, the old window can say goodbye once the new one is already up. Only the newest counts.
    func tvLeft(_ window: AnyHashable = 0) {
        guard window == current else { return }
        arrival?.cancel()
        showing = false
    }

    private var arrival: Task<Void, Never>?
    private var current: AnyHashable?

    private func log() {
        #if DEBUG
        Logger(subsystem: "com.hirschengineering.encrypted", category: "tv").notice("key \(self.keyIsSafe ? "shown" : "hidden", privacy: .public)")
        #endif
    }
}

/// The TV's own window. Info.plist names this class for any second screen.
final class TVScene: NSObject, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: TVView()
            .environmentObject(GameStore.shared)
            .onAppear { [id = ObjectIdentifier(self)] in TVLink.shared.tvAppeared(id) })
        window.isHidden = false
        self.window = window
    }

    func sceneDidEnterBackground(_ scene: UIScene) { TVLink.shared.tvLeft(ObjectIdentifier(self)) }
    func sceneWillEnterForeground(_ scene: UIScene) { if window?.rootViewController?.viewIfLoaded?.window != nil { TVLink.shared.tvAppeared(ObjectIdentifier(self)) } }
    func sceneDidDisconnect(_ scene: UIScene) {
        window = nil
        TVLink.shared.tvLeft(ObjectIdentifier(self))
    }
}
