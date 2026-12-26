import SwiftUI
import SpriteKit

/// Holds one `CampScene` for the lifetime of the SwiftUI view.
@MainActor
private final class CampSceneBox: ObservableObject {
    let scene: CampScene

    init() {
        let scene = CampScene(size: CGSize(width: 320, height: 480))
        scene.scaleMode = .resizeFill
        scene.backgroundColor = .clear
        self.scene = scene
    }
}

/// SwiftUI host for `CampScene`. One scene instance is reused; only the model is updated.
struct CampSpriteHost: View {
    let buildings: [BuildingKind]
    var celebrate = false
    var style: SettlementSceneStyle = .map
    var look = CampLook()
    var villagers = 0
    var interactive = false
    /// Bumped once when the first Shore Fire ceremony should play in-scene.
    var ignitionPulse = 0
    var onSelectBuilding: ((Int) -> Void)?
    var onSelectNextPlot: (() -> Void)?
    var onSelectExtra: ((CampExtra) -> Void)?
    var onGathererDeposit: ((Bool) -> Void)?

    @StateObject private var box = CampSceneBox()

    var body: some View {
        GeometryReader { proxy in
            let width = max(proxy.size.width, 32)
            let height = max(proxy.size.height, 32)
            SpriteView(scene: box.scene, options: [.allowsTransparency])
                .frame(width: width, height: height)
                .allowsHitTesting(interactive)
                .onAppear { push(size: CGSize(width: width, height: height)) }
                .onChange(of: width) { _, _ in push(size: CGSize(width: width, height: height)) }
                .onChange(of: height) { _, _ in push(size: CGSize(width: width, height: height)) }
                .onChange(of: buildings.map(\.rawValue).joined(separator: ",")) { _, _ in
                    push(size: CGSize(width: width, height: height))
                }
                .onChange(of: look) { _, _ in push(size: CGSize(width: width, height: height)) }
                .onChange(of: villagers) { _, _ in push(size: CGSize(width: width, height: height)) }
                .onChange(of: celebrate) { _, _ in push(size: CGSize(width: width, height: height)) }
                .onChange(of: style) { _, _ in push(size: CGSize(width: width, height: height)) }
                .onChange(of: ignitionPulse) { _, _ in push(size: CGSize(width: width, height: height)) }
        }
    }

    private func push(size: CGSize) {
        let scene = box.scene
        if scene.size != size {
            scene.size = size
        }

        var levels = look.levels
        if levels.isEmpty {
            levels = Array(repeating: 1, count: max(buildings.count, 1))
        }
        while levels.count < buildings.count { levels.append(1) }

        scene.model = CampScene.Model(
            buildings: buildings,
            levels: levels,
            palisade: look.palisade,
            banner: look.banner,
            stage: look.stage,
            hearthLit: look.hearthLit,
            ghostKinds: look.ghostKinds,
            villagers: villagers,
            style: style,
            celebrateIndex: celebrate && !buildings.isEmpty ? buildings.count - 1 : nil,
            plantStage: look.plantStage,
            lampsLit: look.lampsLit,
            microPulse: look.microPulse,
            ignitionPulse: ignitionPulse,
            discoveryPulse: look.discoveryPulse,
            discoveryKind: look.discoveryKind
        )
        scene.onDeposit = onGathererDeposit
        scene.onSelectBuilding = interactive ? onSelectBuilding : nil
        scene.onSelectNextPlot = interactive ? onSelectNextPlot : nil
        scene.onSelectExtra = interactive ? onSelectExtra : nil
    }
}
