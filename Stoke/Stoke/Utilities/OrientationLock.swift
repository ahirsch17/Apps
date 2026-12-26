import UIKit

/// Camp map is landscape; the rest of Stoke stays portrait.
enum OrientationLock {
    static var mask: UIInterfaceOrientationMask = .portrait

    @MainActor
    static func lock(_ mask: UIInterfaceOrientationMask) {
        self.mask = mask
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
        scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask))
        UIViewController.attemptRotationToDeviceOrientation()
    }
}
