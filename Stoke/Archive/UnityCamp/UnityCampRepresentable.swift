import SwiftUI
import UIKit

private final class TouchThroughView: UIView {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let hit = super.hitTest(point, with: event), hit !== self else { return nil }
        // Only claim real controls. SwiftUI hosting roots carry gesture recognizers on the
        // full-screen view — treating those as interactive freezes Unity pan/tap.
        return Self.isInteractive(hit, stopAt: self) ? hit : nil
    }

    private static func isInteractive(_ view: UIView, stopAt root: UIView) -> Bool {
        var current: UIView? = view
        while let v = current, v !== root {
            if v is UIControl { return true }
            if v.accessibilityTraits.contains(.button) { return true }
            let name = NSStringFromClass(type(of: v))
            if name.contains("Button") { return true }
            current = v.superview
        }
        return false
    }
}

@MainActor
enum CampLauncher {
    private static var chromeHost: UIViewController?
    private static var chromeView: UIView?
    private static weak var program: ProgramStore?
    private static var chromeRetries = 0

    /// App Store path: CampInk SpriteKit is original Stoke art. Unity/Quaternius stays experimental.
    static var preferOwnedSpriteKitCamp = true

    static func open(program: ProgramStore, showSpriteKit: Binding<Bool>) {
        Self.program = program
        CampSession.shared.resetVisit()
        if !preferOwnedSpriteKitCamp, UnityBridge.isUnityAvailable() {
            UnityBridge.shared().actionHandler = { action in
                Task { @MainActor in
                    handleAction(action as String)
                }
            }
            UnityBridge.shared().showCamp()
            sync(program: program)
            chromeRetries = 0
            scheduleChrome(program: program)
        } else {
            showSpriteKit.wrappedValue = true
        }
    }

    private static func scheduleChrome(program: ProgramStore) {
        DispatchQueue.main.asyncAfter(deadline: .now() + (chromeRetries == 0 ? 0.05 : 0.2)) {
            if UnityBridge.shared().unityWindow() != nil {
                attachChrome(program: program)
                sync(program: program)
                return
            }
            chromeRetries += 1
            if chromeRetries < 20 {
                scheduleChrome(program: program)
            }
        }
    }

    /// v3|xp|target|week|wood|stone|permits|helpers|canBuild|kinds|costs|nextKind|nextW|nextS|nextTitle|palisade
    static func sync(program: ProgramStore) {
        let camp = program.settlement
        let kinds = camp.placedBuildings.enumerated().map { index, kind in
            "\(kind.rawValue):\(camp.level(ofPlaced: index))"
        }.joined(separator: ",")

        var costParts: [String] = []
        for (index, kind) in camp.placedBuildings.enumerated() {
            guard let option = camp.upgradeOptions.first(where: {
                if case .building(let i) = $0.target { return i == index }
                return false
            }) else {
                costParts.append("\(kind.rawValue):0:0:0:")
                continue
            }
            let ready = option.isReady ? 1 : 0
            let block: String = {
                if option.isReady { return "" }
                if let b = option.block {
                    switch b {
                    case .needsCampLevel(let level):
                        return "Raise_HQ_to_Lv_\(level)"
                    case .needsBuildings(let count):
                        return "Build_\(count)_more_first"
                    }
                }
                if !option.affordable { return "Need_more_wood_or_stone" }
                return "Locked"
            }()
            costParts.append("\(kind.rawValue):\(option.cost.wood):\(option.cost.stone):\(ready):\(block)")
        }

        let helpers = camp.mapVillagers
        let nextTitle = camp.nextKind.title.replacingOccurrences(of: " ", with: "_")
        let payload = [
            "v3",
            "\(Int(program.weekPoints.rounded()))",
            "\(program.periodTarget)",
            "\(program.weekNumber)",
            "\(camp.woodOnHand)",
            "\(camp.stoneOnHand)",
            "\(camp.permits)",
            "\(helpers)",
            camp.canBuildNext ? "1" : "0",
            kinds,
            costParts.joined(separator: ","),
            camp.nextKind.rawValue,
            "\(camp.nextCost.wood)",
            "\(camp.nextCost.stone)",
            nextTitle,
            "\(camp.level(of: .palisade))",
        ].joined(separator: "|")

        UnityBridge.shared().syncHostState(payload)
    }

    private static func handleAction(_ action: String) {
        guard let program else { return }
        let session = CampSession.shared

        if action.hasPrefix("sheet|") {
            let parts = action.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard parts.count >= 2 else { return }
            if parts[1] == "0" {
                session.applySheet(open: false)
                return
            }
            // sheet|1|title|meta|wood|stone|can|isBuild|block|kind
            func decode(_ s: String) -> String { s.replacingOccurrences(of: "_", with: " ") }
            let title = parts.count > 2 ? decode(parts[2]) : ""
            let meta = parts.count > 3 ? decode(parts[3]) : ""
            let wood = parts.count > 4 ? Int(parts[4]) ?? 0 : 0
            let stone = parts.count > 5 ? Int(parts[5]) ?? 0 : 0
            let can = parts.count > 6 ? parts[6] == "1" : false
            let isBuild = parts.count > 7 ? parts[7] == "1" : false
            let block = parts.count > 8 ? decode(parts[8]) : ""
            let kind = parts.count > 9 ? parts[9] : ""
            session.applySheet(
                open: true,
                title: title,
                meta: meta,
                wood: wood,
                stone: stone,
                canAct: can,
                isBuild: isBuild,
                block: block,
                kind: kind
            )
            return
        }
        if action == "focus|1" {
            session.focusOpen = true
            return
        }
        if action == "focus|0" {
            session.applySheet(open: false)
            return
        }
        if action == "build" {
            performBuild(program: program)
            return
        }
        if action.hasPrefix("upgrade|") {
            let raw = String(action.dropFirst("upgrade|".count))
            performUpgrade(program: program, kindRaw: raw)
        }
    }

    private static func performBuild(program: ProgramStore) {
        let camp = program.settlement
        let session = CampSession.shared
        if let kind = camp.buildNext() {
            session.didMutateThisVisit = true
            session.flash("\(kind.title) placed")
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            session.applySheet(open: false)
        }
        sync(program: program)
    }

    private static func performUpgrade(program: ProgramStore, kindRaw: String) {
        let camp = program.settlement
        let session = CampSession.shared
        guard let kind = BuildingKind(rawValue: kindRaw),
              let index = camp.placedBuildings.firstIndex(of: kind) else {
            sync(program: program)
            return
        }
        let before = camp.level(ofPlaced: index)
        if camp.upgrade(.building(index)) {
            session.didMutateThisVisit = true
            session.flash("\(kind.title) → Lv \(before + 1)")
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        sync(program: program)
        // Refresh sheet costs after upgrade
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            // Unity will re-push sheet if still focused; otherwise leave closed
        }
    }

    private static func attachChrome(program: ProgramStore) {
        guard let window = UnityBridge.shared().unityWindow() else { return }
        removeChrome()

        let hud = CampUnityHUD(
            onPrimaryAction: {
                let session = CampSession.shared
                if session.sheetIsBuild {
                    performBuild(program: program)
                } else if !session.sheetKind.isEmpty {
                    performUpgrade(program: program, kindRaw: session.sheetKind)
                }
            },
            onDismissSheet: {
                CampSession.shared.applySheet(open: false)
                UnityBridge.shared().sendCampMessage("HostClearFocus", message: "")
            }
        )
        .environment(program)

        let host = UIHostingController(rootView: hud)
        host.view.backgroundColor = .clear
        host.view.isOpaque = false

        let wrap = TouchThroughView(frame: window.bounds)
        wrap.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        wrap.backgroundColor = .clear
        wrap.isMultipleTouchEnabled = true
        host.view.backgroundColor = .clear
        host.view.isOpaque = false
        host.view.isMultipleTouchEnabled = true
        // Critical: hosting view must not eat touches outside controls
        host.view.isUserInteractionEnabled = true
        host.view.frame = wrap.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        wrap.addSubview(host.view)

        // Belt-and-suspenders: UIKit back control (SwiftUI hits can miss TouchThrough)
        let back = UIButton(type: .system)
        back.accessibilityIdentifier = "camp.back"
        back.setTitle("  Home", for: .normal)
        back.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        back.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        back.tintColor = UIColor(red: 0.22, green: 0.18, blue: 0.16, alpha: 1)
        back.backgroundColor = UIColor.white.withAlphaComponent(0.94)
        back.layer.cornerRadius = 18
        back.layer.shadowColor = UIColor.black.cgColor
        back.layer.shadowOpacity = 0.12
        back.layer.shadowRadius = 6
        back.layer.shadowOffset = CGSize(width: 0, height: 2)
        back.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 14)
        back.addAction(UIAction { _ in
            removeChrome()
            UnityBridge.shared().actionHandler = nil
            UnityBridge.shared().hideCamp()
            CampSession.shared.resetVisit()
        }, for: .touchUpInside)
        back.translatesAutoresizingMaskIntoConstraints = false
        wrap.addSubview(back)
        NSLayoutConstraint.activate([
            back.leadingAnchor.constraint(equalTo: wrap.safeAreaLayoutGuide.leadingAnchor, constant: 12),
            back.topAnchor.constraint(equalTo: wrap.safeAreaLayoutGuide.topAnchor, constant: 6),
            back.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
        ])
        wrap.bringSubviewToFront(back)

        let close = UIButton(type: .system)
        close.accessibilityIdentifier = "camp.close"
        close.setImage(UIImage(systemName: "xmark"), for: .normal)
        close.tintColor = UIColor(red: 0.22, green: 0.18, blue: 0.16, alpha: 1)
        close.backgroundColor = UIColor.white.withAlphaComponent(0.94)
        close.layer.cornerRadius = 22
        close.layer.shadowColor = UIColor.black.cgColor
        close.layer.shadowOpacity = 0.12
        close.layer.shadowRadius = 6
        close.layer.shadowOffset = CGSize(width: 0, height: 2)
        close.addAction(UIAction { _ in
            removeChrome()
            UnityBridge.shared().actionHandler = nil
            UnityBridge.shared().hideCamp()
            CampSession.shared.resetVisit()
        }, for: .touchUpInside)
        close.translatesAutoresizingMaskIntoConstraints = false
        wrap.addSubview(close)
        NSLayoutConstraint.activate([
            close.trailingAnchor.constraint(equalTo: wrap.safeAreaLayoutGuide.trailingAnchor, constant: -12),
            close.topAnchor.constraint(equalTo: wrap.safeAreaLayoutGuide.topAnchor, constant: 6),
            close.widthAnchor.constraint(equalToConstant: 44),
            close.heightAnchor.constraint(equalToConstant: 44),
        ])
        wrap.bringSubviewToFront(close)


        window.addSubview(wrap)
        window.bringSubviewToFront(wrap)

        chromeHost = host
        chromeView = wrap

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            sync(program: program)
        }
    }

    private static func removeChrome() {
        chromeView?.removeFromSuperview()
        chromeView = nil
        chromeHost = nil
    }
}
