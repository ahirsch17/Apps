import SpriteKit
import UIKit

/// SpriteKit coastal cove — Mediterranean settlement, CampInk textures, gatherers on quay paths.
final class CampScene: SKScene {

    struct Model: Equatable {
        var buildings: [BuildingKind]
        var levels: [Int]
        var palisade: Int
        var banner: Int
        var stage: CampStage
        var hearthLit: Bool
        var ghostKinds: [BuildingKind]
        var villagers: Int
        var style: SettlementSceneStyle
        var celebrateIndex: Int?
        var plantStage: Int
        var lampsLit: Bool
        var microPulse: Int
        /// Bumps when Home opens camp after the first spark — plays camera-ready ignition FX.
        var ignitionPulse: Int
        /// Quiet return-visit discovery FX (AmbientBeat.Kind.rawValue).
        var discoveryPulse: Int
        var discoveryKind: String?
    }

    var model = Model(
        buildings: [.campfire],
        levels: [1],
        palisade: 0,
        banner: 0,
        stage: .camp,
        hearthLit: true,
        ghostKinds: [],
        villagers: 0,
        style: .map,
        celebrateIndex: nil,
        plantStage: 0,
        lampsLit: false,
        microPulse: 0,
        ignitionPulse: 0,
        discoveryPulse: 0,
        discoveryKind: nil
    ) {
        didSet {
            if oldValue != model { rebuildIfNeeded(old: oldValue) }
        }
    }

    var onDeposit: ((Bool) -> Void)?
    var onSelectBuilding: ((Int) -> Void)?
    var onSelectNextPlot: (() -> Void)?
    var onSelectExtra: ((CampExtra) -> Void)?

    private let world = SKNode()
    /// Layer 1 — ocean / sky
    private let oceanLayer = SKNode()
    /// Layer 2 — shoreline + cliffs
    private let shoreLayer = SKNode()
    /// Layer 3 — pathways, debris, fence ruins
    private let groundLayer = SKNode()
    /// Layer 4 — quay, buildings, breakwater
    private let structuresLayer = SKNode()
    /// Layer 5 — palms, rocks, props
    private let decorLayer = SKNode()
    /// Layer 6 — villagers
    private let actorsLayer = SKNode()
    /// Layer 7 — particles / micro FX
    private let fxLayer = SKNode()

    // Back-compat aliases used by older draw helpers still in this file.
    private var groundNode: SKNode { oceanLayer }
    private var midNode: SKNode { structuresLayer }
    private var frontWall: SKNode { structuresLayer }
    private var backWall: SKNode { shoreLayer }
    private var actorNode: SKNode { actorsLayer }

    private var builtSignature = ""
    private var gatherers: [GathererNode] = []
    private var treePositions: [CGPoint] = []
    private var lastSize: CGSize = .zero
    private var lastIgnitionPulse = 0
    private var lastDiscoveryPulse = 0

    private var isAbandonedStart: Bool {
        !model.hearthLit || model.stage <= .ruins || model.buildings.count <= 1
    }

    private var yardRect: CGRect {
        let s = size
        return CGRect(
            x: s.width * 0.17,
            y: s.height * (1 - 0.85),
            width: s.width * 0.66,
            height: s.height * 0.35
        )
    }

    private var gatePoint: CGPoint {
        let tip = plotPoint(index: min(max(model.buildings.count - 1, 1), 3))
        return CGPoint(x: tip.x, y: tip.y + 2)
    }

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        anchorPoint = CGPoint(x: 0, y: 0)
        scaleMode = .resizeFill
        if world.parent == nil {
            addChild(world)
            // Fixed draw order = modular z-bands; nodes still y-sort within their layer.
            oceanLayer.zPosition = 0
            shoreLayer.zPosition = 100
            groundLayer.zPosition = 200
            structuresLayer.zPosition = 300
            decorLayer.zPosition = 400
            actorsLayer.zPosition = 500
            fxLayer.zPosition = 600
            world.addChild(oceanLayer)
            world.addChild(shoreLayer)
            world.addChild(groundLayer)
            world.addChild(structuresLayer)
            world.addChild(decorLayer)
            world.addChild(actorsLayer)
            world.addChild(fxLayer)
        }
        rebuild(force: true)
    }

    override func didChangeSize(_ oldSize: CGSize) {
        guard size != lastSize, size.width > 8, size.height > 8 else { return }
        lastSize = size
        rebuild(force: true)
    }

    override func update(_ currentTime: TimeInterval) {
        for g in gatherers {
            g.tick(time: currentTime)
            g.zPosition = 200 + g.position.y
            if g.position.y < gatePoint.y + 4 {
                g.zPosition = 900 + g.position.y
            }
        }
    }

    private func rebuildIfNeeded(old: Model) {
        let sig = signature(model)
        if sig != builtSignature || size != lastSize {
            rebuild(force: true)
        } else if old.villagers != model.villagers {
            // First neighbors after a cold cove — walk in from the shore, don't teleport.
            let arrive = old.villagers == 0 && model.villagers > 0 && model.hearthLit
            rebuildGatherers(arriveFromShore: arrive)
        } else if old.microPulse != model.microPulse {
            playMicroPulse()
        }
        if model.ignitionPulse > lastIgnitionPulse, model.hearthLit {
            lastIgnitionPulse = model.ignitionPulse
            playIgnitionCeremony()
        }
        if model.discoveryPulse > lastDiscoveryPulse {
            lastDiscoveryPulse = model.discoveryPulse
            playDiscoveryFX(kindRaw: model.discoveryKind)
        }
    }

    private func signature(_ m: Model) -> String {
        "\(m.buildings.map(\.rawValue))|\(m.levels)|\(m.palisade)|\(m.banner)|\(m.stage.rawValue)|\(m.hearthLit)|\(m.ghostKinds.map(\.rawValue))|\(m.style)|\(m.plantStage)|\(m.lampsLit)|\(Int(size.width))x\(Int(size.height))"
    }

    private func rebuild(force: Bool) {
        guard size.width > 8, size.height > 8 else { return }
        if !force, signature(model) == builtSignature { return }
        builtSignature = signature(model)
        lastSize = size

        oceanLayer.removeAllChildren()
        shoreLayer.removeAllChildren()
        groundLayer.removeAllChildren()
        structuresLayer.removeAllChildren()
        decorLayer.removeAllChildren()
        fxLayer.removeAllChildren()
        treePositions = []

        // 1–2: sky, open bay, one crescent beach (no dam walls / side beaches)
        drawWaterWorld()
        drawDistantHeadlands()
        // 3: pathways / debris / fences (especially rich while abandoned)
        drawGroundDetails()
        // 4: dock, rock piles, buildings
        drawQuay()
        drawBreakwater()
        drawBoats()
        drawBuildings()
        drawBanner()
        if model.lampsLit { drawHarborLamps() }
        // 5: palms / rocks on the sand only
        drawCoastalDecor()
        // 7: soft ambient shore FX (no fire particles while cold)
        drawAmbientFX()
        // 6: villagers (none while cold / empty)
        rebuildGatherers(arriveFromShore: false)
        if model.ignitionPulse > lastIgnitionPulse, model.hearthLit {
            lastIgnitionPulse = model.ignitionPulse
            playIgnitionCeremony()
        }
    }

    // MARK: First-spark ignition (camera already focused by CampSheetView)

    /// Cold ash → flame catch → smoke → warm light. Villagers walk in separately (0 → N).
    private func playIgnitionCeremony() {
        guard model.style == .map else { return }
        let fire = plotPoint(index: 0)

        // Ignition flash at the pit
        let flash = SKShapeNode(circleOfRadius: 10)
        flash.fillColor = UIColor(red: 1, green: 0.85, blue: 0.45, alpha: 0.95)
        flash.strokeColor = .clear
        flash.position = CGPoint(x: fire.x, y: fire.y + 16)
        flash.zPosition = 80
        flash.setScale(0.2)
        fxLayer.addChild(flash)
        flash.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 2.4, duration: 0.35),
                SKAction.fadeOut(withDuration: 0.55),
            ]),
            SKAction.removeFromParent(),
        ]))

        // Smoke column rising
        spawnIgnitionSmoke(at: CGPoint(x: fire.x, y: fire.y + 22))

        // Tiny ember glow only — never a screen-wide circle.
        let ember = SKShapeNode(circleOfRadius: 18)
        ember.fillColor = UIColor(red: 1, green: 0.55, blue: 0.2, alpha: 0.35)
        ember.strokeColor = .clear
        ember.blendMode = .add
        ember.position = CGPoint(x: fire.x, y: fire.y + 14)
        ember.zPosition = 3
        ember.alpha = 0
        fxLayer.addChild(ember)
        ember.run(SKAction.sequence([
            SKAction.fadeAlpha(to: 1, duration: 0.5),
            SKAction.fadeAlpha(to: 0.25, duration: 1.2),
        ]))

        // Grow the flame if the campfire sprite is already placed
        if let building = midNode.childNode(withName: "building-0") as? SKSpriteNode {
            if let flame = building.childNode(withName: "flame") {
                flame.setScale(0.15)
                flame.alpha = 0.2
                flame.run(SKAction.group([
                    SKAction.scale(to: 1.0, duration: 0.85),
                    SKAction.fadeAlpha(to: 0.85, duration: 0.7),
                ]))
            } else {
                attachAnimatedFlame(
                    to: building,
                    level: 1,
                    buildingScale: building.xScale,
                    weak: true
                )
                if let flame = building.childNode(withName: "flame") {
                    flame.setScale(0.1)
                    flame.run(SKAction.scale(to: 1.0, duration: 0.9))
                }
            }
        }

        // Soft life flecks after the fire catches
        for i in 0..<5 {
            let mote = SKShapeNode(circleOfRadius: CGFloat.random(in: 1.4...2.4))
            mote.fillColor = UIColor(red: 1, green: 0.72, blue: 0.35, alpha: 0.7)
            mote.strokeColor = .clear
            mote.position = CGPoint(
                x: fire.x + CGFloat.random(in: -36...36),
                y: fire.y + CGFloat.random(in: 8...40)
            )
            mote.alpha = 0
            mote.zPosition = 40
            fxLayer.addChild(mote)
            mote.run(SKAction.sequence([
                SKAction.wait(forDuration: 0.4 + Double(i) * 0.12),
                SKAction.fadeAlpha(to: 0.85, duration: 0.25),
                SKAction.group([
                    SKAction.moveBy(x: CGFloat.random(in: -6...6), y: 18, duration: 1.1),
                    SKAction.fadeOut(withDuration: 1.1),
                ]),
                SKAction.removeFromParent(),
            ]))
        }

    }

    private func spawnIgnitionSmoke(at point: CGPoint) {
        for i in 0..<10 {
            let puff = SKShapeNode(circleOfRadius: CGFloat.random(in: 5...9))
            puff.fillColor = UIColor(white: 0.78, alpha: 0.35)
            puff.strokeColor = .clear
            puff.position = point
            puff.zPosition = CGFloat(60 + i)
            puff.setScale(0.4)
            fxLayer.addChild(puff)
            let driftX = CGFloat.random(in: -10...14)
            puff.run(SKAction.sequence([
                SKAction.wait(forDuration: Double(i) * 0.11),
                SKAction.group([
                    SKAction.moveBy(x: driftX, y: CGFloat.random(in: 48...78), duration: 2.2),
                    SKAction.scale(to: CGFloat.random(in: 1.6...2.4), duration: 2.2),
                    SKAction.fadeOut(withDuration: 2.2),
                ]),
                SKAction.removeFromParent(),
            ]))
        }
        // Ongoing soft smoke while the ceremony settles
        run(SKAction.sequence([
            SKAction.wait(forDuration: 0.8),
            SKAction.run { [weak self] in
                self?.spawnSoftSmokeLoop(at: point)
            },
        ]))
    }

    private func spawnSoftSmokeLoop(at point: CGPoint) {
        guard model.hearthLit else { return }
        let puff = SKShapeNode(circleOfRadius: 6)
        puff.fillColor = UIColor(white: 0.82, alpha: 0.22)
        puff.strokeColor = .clear
        puff.position = point
        puff.zPosition = 55
        fxLayer.addChild(puff)
        puff.run(SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: 6, y: 42, duration: 2.4),
                SKAction.scale(to: 1.8, duration: 2.4),
                SKAction.fadeOut(withDuration: 2.4),
            ]),
            SKAction.removeFromParent(),
        ]))
    }

    /// Quiet “something changed while you were away” — no banners, just place-aware FX.
    private func playDiscoveryFX(kindRaw: String?) {
        guard model.style == .map else { return }
        let kind = kindRaw.flatMap(AmbientBeat.Kind.init(rawValue:)) ?? .smokePuff
        let fire = plotPoint(index: 0)
        let dock = CGPoint(x: size.width * 0.62, y: size.height * 0.28)
        let garden = plotPoint(index: min(max(model.buildings.count, 2), SettlementLayout.plots.count - 1))
        let repair = repairPoint()

        switch kind {
        case .hearthFlicker, .smokePuff:
            spawnIgnitionSmoke(at: CGPoint(x: fire.x, y: fire.y + 22))
        case .dockRepair:
            burst(at: dock)
            softDust(at: dock, color: UIColor(red: 0.75, green: 0.62, blue: 0.42, alpha: 0.7))
        case .scaffoldDust:
            softDust(at: repair, color: UIColor(white: 0.85, alpha: 0.55))
            burst(at: repair)
        case .plantSprout:
            softDust(at: garden, color: UIColor(red: 0.45, green: 0.72, blue: 0.38, alpha: 0.65))
        case .villagerArrive:
            softDust(at: CGPoint(x: fire.x - 24, y: fire.y - 4), color: UIColor(white: 0.9, alpha: 0.4))
        case .lampWarm:
            softDust(at: fire, color: UIColor(red: 1, green: 0.75, blue: 0.35, alpha: 0.5))
        case .weekSettled, .sagaUnlock:
            spawnIgnitionSmoke(at: CGPoint(x: fire.x, y: fire.y + 18))
            softDust(at: repair, color: UIColor(white: 0.88, alpha: 0.45))
        }
    }

    private func softDust(at point: CGPoint, color: UIColor) {
        for i in 0..<6 {
            let speck = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...4))
            speck.fillColor = color
            speck.strokeColor = .clear
            speck.position = point
            speck.zPosition = CGFloat(30 + i)
            fxLayer.addChild(speck)
            let angle = CGFloat(i) / 6 * .pi * 2
            speck.run(SKAction.sequence([
                SKAction.group([
                    SKAction.move(by: CGVector(dx: cos(angle) * 22, dy: sin(angle) * 14 + 8), duration: 0.7),
                    SKAction.fadeOut(withDuration: 0.7),
                ]),
                SKAction.removeFromParent(),
            ]))
        }
    }

    private func playMicroPulse() {
        guard model.style != .porthole else { return }
        let fire = plotPoint(index: 0)
        let puff = SKShapeNode(circleOfRadius: 6)
        puff.fillColor = UIColor(white: 0.85, alpha: 0.35)
        puff.strokeColor = .clear
        puff.position = CGPoint(x: fire.x, y: fire.y + 28)
        puff.zPosition = 50
        fxLayer.addChild(puff)
        puff.run(SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: 4, y: 22, duration: 0.7),
                SKAction.fadeOut(withDuration: 0.7),
                SKAction.scale(to: 1.8, duration: 0.7),
            ]),
            SKAction.removeFromParent(),
        ]))
        if model.hearthLit {
            let spark = SKShapeNode(circleOfRadius: 2.2)
            spark.fillColor = UIColor(red: 1, green: 0.7, blue: 0.3, alpha: 0.9)
            spark.strokeColor = .clear
            spark.position = CGPoint(x: fire.x, y: fire.y + 20)
            spark.zPosition = 51
            fxLayer.addChild(spark)
            spark.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: CGFloat.random(in: -8...8), y: 18, duration: 0.45),
                    SKAction.fadeOut(withDuration: 0.45),
                ]),
                SKAction.removeFromParent(),
            ]))
        }
    }

    private func drawWaterWorld() {
        let night = model.stage >= .village
        let fill = CGFloat(model.stage.waterFill)

        // Open sky — no green ridge wall cutting the bay in half.
        let skyH = size.height * (model.style == .porthole ? 0.30 : 0.38)
        let sky = SKSpriteNode(texture: CampInk.skyTexture(size: CGSize(width: size.width, height: skyH), night: night, alpine: false))
        sky.size = CGSize(width: size.width, height: skyH)
        sky.anchorPoint = CGPoint(x: 0.5, y: 1)
        sky.position = CGPoint(x: size.width / 2, y: size.height)
        sky.zPosition = 0
        groundNode.addChild(sky)

        let water = SKSpriteNode(texture: CampInk.waterTexture(size: size, night: night))
        water.size = size
        water.anchorPoint = .zero
        water.position = .zero
        water.zPosition = 2
        groundNode.addChild(water)

        // ONE crescent beach across the bottom. Ends stay on the sand line —
        // no side tongues climbing the frame like a second beach / dam wall.
        let shore = crescentBeachPath()
        let bankH = size.height * 0.42
        let bankTex = CampInk.shoreBankTexture(size: CGSize(width: size.width, height: bankH))
        let bankSprite = SKSpriteNode(texture: bankTex)
        bankSprite.size = CGSize(width: size.width, height: bankH)
        bankSprite.anchorPoint = .zero
        bankSprite.position = .zero
        bankSprite.zPosition = 5
        let mask = SKShapeNode(path: shore)
        mask.fillColor = .white
        mask.strokeColor = .clear
        let crop = SKCropNode()
        crop.zPosition = 5
        crop.maskNode = mask
        crop.addChild(bankSprite)
        shoreLayer.addChild(crop)

        let foam = SKShapeNode(path: crescentFoamPath())
        foam.strokeColor = UIColor.white.withAlphaComponent(0.28 + 0.14 * fill)
        foam.fillColor = .clear
        foam.lineWidth = 2.4
        foam.lineCap = .round
        foam.zPosition = 6
        shoreLayer.addChild(foam)

        // Small rocky islets in the open water — not attached side beaches.
        let islets: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (0.30, 0.36, 32, 12),
            (0.70, 0.40, 38, 14),
            (0.52, 0.33, 22, 9),
        ]
        for (i, spot) in islets.enumerated() {
            let rock = SKShapeNode(ellipseOf: CGSize(width: spot.2, height: spot.3))
            rock.fillColor = UIColor(red: 0.58, green: 0.56, blue: 0.50, alpha: 0.95)
            rock.strokeColor = UIColor.black.withAlphaComponent(0.18)
            rock.lineWidth = 0.6
            rock.position = CGPoint(x: size.width * spot.0, y: size.height * spot.1)
            rock.zPosition = 8 + CGFloat(i) * 0.1
            shoreLayer.addChild(rock)
            let cap = SKShapeNode(ellipseOf: CGSize(width: spot.2 * 0.45, height: spot.3 * 0.4))
            cap.fillColor = UIColor.white.withAlphaComponent(0.16)
            cap.strokeColor = .clear
            cap.position = CGPoint(x: rock.position.x - 4, y: rock.position.y + 2)
            cap.zPosition = rock.zPosition + 0.01
            shoreLayer.addChild(cap)
        }
    }

    /// Low sandy shelf across the bottom — gentle bay curve, not a tall mound / dam.
    private func crescentBeachPath() -> CGPath {
        let p = CGMutablePath()
        let w = size.width
        let h = size.height
        // Shoreline stays in the lower ~22% so water owns the middle of the frame.
        p.move(to: CGPoint(x: 0, y: 0))
        p.addLine(to: CGPoint(x: w, y: 0))
        p.addLine(to: CGPoint(x: w, y: h * 0.14))
        p.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.18), control: CGPoint(x: w * 0.90, y: h * 0.15))
        p.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.22), control: CGPoint(x: w * 0.60, y: h * 0.23))
        p.addQuadCurve(to: CGPoint(x: w * 0.28, y: h * 0.18), control: CGPoint(x: w * 0.40, y: h * 0.23))
        p.addQuadCurve(to: CGPoint(x: 0, y: h * 0.14), control: CGPoint(x: w * 0.10, y: h * 0.15))
        p.closeSubpath()
        return p
    }

    private func crescentFoamPath() -> CGPath {
        let p = CGMutablePath()
        let w = size.width
        let h = size.height
        p.move(to: CGPoint(x: w, y: h * 0.14))
        p.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.18), control: CGPoint(x: w * 0.90, y: h * 0.15))
        p.addQuadCurve(to: CGPoint(x: w * 0.50, y: h * 0.22), control: CGPoint(x: w * 0.60, y: h * 0.23))
        p.addQuadCurve(to: CGPoint(x: w * 0.28, y: h * 0.18), control: CGPoint(x: w * 0.40, y: h * 0.23))
        p.addQuadCurve(to: CGPoint(x: 0, y: h * 0.14), control: CGPoint(x: w * 0.10, y: h * 0.15))
        return p
    }

    /// Soft far islands tucked under the sky band — thin horizon silhouettes only.
    private func drawDistantHeadlands() {
        let left = SKShapeNode(ellipseOf: CGSize(width: size.width * 0.28, height: size.height * 0.045))
        left.fillColor = UIColor(red: 0.36, green: 0.48, blue: 0.44, alpha: 0.42)
        left.strokeColor = .clear
        left.position = CGPoint(x: size.width * 0.20, y: size.height * 0.62)
        left.zPosition = 3
        oceanLayer.addChild(left)

        let right = SKShapeNode(ellipseOf: CGSize(width: size.width * 0.32, height: size.height * 0.05))
        right.fillColor = UIColor(red: 0.34, green: 0.46, blue: 0.42, alpha: 0.38)
        right.strokeColor = .clear
        right.position = CGPoint(x: size.width * 0.78, y: size.height * 0.63)
        right.zPosition = 3
        oceanLayer.addChild(right)
    }

    /// Pathways, broken fences, scattered debris — denser while the cove is abandoned.
    private func drawGroundDetails() {
        guard model.style != .porthole else { return }
        let fire = plotPoint(index: 0)
        // Soft isometric path from dock root toward the hearth
        let pathTex = CampInk.pathStoneTexture()
        let pathPoints: [CGPoint] = [
            CGPoint(x: fire.x + 18, y: fire.y - 8),
            CGPoint(x: fire.x + 36, y: fire.y - 2),
            CGPoint(x: fire.x + 52, y: fire.y + 8),
            CGPoint(x: fire.x + 68, y: fire.y + 16),
            CGPoint(x: fire.x + 82, y: fire.y + 22),
        ]
        for (i, p) in pathPoints.enumerated() {
            let stone = SKSpriteNode(texture: pathTex)
            stone.size = CGSize(width: 18, height: 11)
            stone.position = p
            stone.zPosition = p.y * 0.01
            stone.alpha = isAbandonedStart ? 0.7 : 0.9
            stone.zRotation = CGFloat(i % 3) * 0.08
            groundLayer.addChild(stone)
        }

        // Broken fence segments around the clearing (on sand, not climbing side banks)
        let fenceSpots: [(CGFloat, CGFloat, Int, CGFloat)] = [
            (0.22, 0.14, 0, -0.08),
            (0.34, 0.16, 1, 0.05),
            (0.58, 0.16, 0, 0.10),
            (0.72, 0.14, 1, -0.06),
        ]
        for spot in fenceSpots {
            let fence = SKSpriteNode(texture: CampInk.brokenFenceTexture(variant: spot.2))
            fence.size = CampInk.Scale.fence
            fence.setScale(model.style == .map ? 1.15 : 0.9)
            fence.anchorPoint = CGPoint(x: 0.5, y: 0)
            fence.position = CGPoint(x: size.width * spot.0, y: size.height * spot.1)
            fence.zRotation = spot.3
            fence.zPosition = fence.position.y * 0.01
            fence.alpha = isAbandonedStart ? 0.95 : 0.55
            groundLayer.addChild(fence)
        }

        // Wooden debris + crates
        let debrisSpots: [(CGFloat, CGFloat, Int)] = [
            (0.34, 0.10, 0),
            (0.46, 0.13, 1),
            (0.58, 0.11, 0),
            (0.28, 0.12, 1),
            (0.72, 0.12, 0),
        ]
        let debrisCount = isAbandonedStart ? debrisSpots.count : 2
        for spot in debrisSpots.prefix(debrisCount) {
            let d = SKSpriteNode(texture: CampInk.debrisTexture(variant: spot.2))
            d.size = CampInk.Scale.debris
            d.setScale(model.style == .map ? 1.2 : 0.95)
            d.anchorPoint = CGPoint(x: 0.5, y: 0)
            d.position = CGPoint(x: size.width * spot.0, y: size.height * spot.1)
            d.zPosition = d.position.y * 0.01
            groundLayer.addChild(d)
        }
    }

    /// Palms + coastal rocks on the banks (sparse while abandoned, fuller as plants grow).
    private func drawCoastalDecor() {
        let plants = max(model.plantStage, isAbandonedStart ? 1 : (model.hearthLit ? 1 : 0))
        // Feet on the low sand shelf only — never climbing side walls.
        let palmSpots: [(CGFloat, CGFloat, Int)] = [
            (0.08, 0.12, 0),
            (0.14, 0.14, 1),
            (0.88, 0.12, 0),
            (0.94, 0.14, 1),
            (0.20, 0.11, 1),
            (0.82, 0.11, 0),
        ]
        let palmCount = model.style == .porthole ? min(2, 1 + plants) : min(palmSpots.count, 2 + plants * 2)
        for spot in palmSpots.prefix(palmCount) {
            let palm = SKSpriteNode(texture: CampInk.palmTexture(variant: spot.2))
            palm.size = CampInk.Scale.palm
            palm.setScale(model.style == .porthole ? 0.55 : (0.85 + CGFloat(plants) * 0.06))
            palm.anchorPoint = CGPoint(x: 0.5, y: 0)
            palm.position = CGPoint(x: size.width * spot.0, y: size.height * spot.1)
            palm.zPosition = palm.position.y
            decorLayer.addChild(palm)
            treePositions.append(CGPoint(x: palm.position.x, y: palm.position.y + 4))
        }

        let rockSpots: [(CGFloat, CGFloat, Int)] = [
            (0.40, 0.14, 0),
            (0.52, 0.12, 1),
            (0.76, 0.16, 0),
            (0.30, 0.16, 1),
        ]
        for spot in rockSpots.prefix(isAbandonedStart ? 4 : 2) {
            let rock = SKSpriteNode(texture: CampInk.rockTexture(variant: spot.2))
            rock.size = CampInk.Scale.rock
            rock.setScale(model.style == .map ? 1.1 : 0.85)
            rock.anchorPoint = CGPoint(x: 0.5, y: 0)
            rock.position = CGPoint(x: size.width * spot.0, y: size.height * spot.1)
            rock.zPosition = rock.position.y
            decorLayer.addChild(rock)
        }

        // Sparse coastal scrub + flowers once the cove is waking
        if plants >= 1 {
            let bushSpots: [(CGFloat, CGFloat)] = [(0.18, 0.13), (0.78, 0.12), (0.48, 0.10)]
            for spot in bushSpots.prefix(isAbandonedStart ? 1 : bushSpots.count) {
                let bush = SKSpriteNode(texture: CampInk.bushTexture(variant: Int(spot.0 * 10) % 2))
                bush.size = CampInk.Scale.bush
                bush.setScale(model.style == .map ? 1.1 : 0.85)
                bush.anchorPoint = CGPoint(x: 0.5, y: 0)
                bush.position = CGPoint(x: size.width * spot.0, y: size.height * spot.1)
                bush.zPosition = bush.position.y
                decorLayer.addChild(bush)
            }
        }
        if plants >= 2 {
            for (i, fx) in [0.36, 0.62, 0.54].enumerated() {
                let flower = SKSpriteNode(texture: CampInk.flowerTexture(variant: i % 2))
                flower.size = CampInk.Scale.flower
                flower.anchorPoint = CGPoint(x: 0.5, y: 0)
                flower.position = CGPoint(x: size.width * fx, y: size.height * 0.11)
                flower.zPosition = flower.position.y
                decorLayer.addChild(flower)
            }
        }
        // Harbor props once something stands beyond the cold fire
        if model.buildings.count > 1 || model.hearthLit {
            let barrel = SKSpriteNode(texture: CampInk.barrelTexture())
            barrel.size = CampInk.Scale.barrel
            barrel.anchorPoint = CGPoint(x: 0.5, y: 0)
            barrel.position = CGPoint(x: size.width * 0.60, y: size.height * 0.16)
            barrel.zPosition = barrel.position.y
            decorLayer.addChild(barrel)
            let crate = SKSpriteNode(texture: CampInk.cratePropTexture())
            crate.size = CampInk.Scale.crate
            crate.anchorPoint = CGPoint(x: 0.5, y: 0)
            crate.position = CGPoint(x: size.width * 0.66, y: size.height * 0.15)
            crate.zPosition = crate.position.y
            decorLayer.addChild(crate)
        }
        if model.lampsLit {
            for fx in [0.30, 0.70] as [CGFloat] {
                let lamp = SKSpriteNode(texture: CampInk.lanternTexture(lit: true))
                lamp.size = CampInk.Scale.lantern
                lamp.anchorPoint = CGPoint(x: 0.5, y: 0)
                lamp.position = CGPoint(x: size.width * fx, y: size.height * 0.18)
                lamp.zPosition = lamp.position.y + 2
                decorLayer.addChild(lamp)
            }
        }
    }

    /// Pier into the bay — individual flat planks (top-down), not edge-on strips or a blank slab.
    private func drawQuay() {
        let fire = plotPoint(index: 0)
        // Root on sand just seaward of the fire; tip into turquoise.
        let start = CGPoint(x: fire.x + size.width * 0.05, y: min(fire.y + size.height * 0.02, size.height * 0.20))
        let tipTarget = CGPoint(x: size.width * 0.74, y: size.height * 0.34)
        let broken = isAbandonedStart || model.stage <= .ruins || (!model.hearthLit && model.palisade == 0)

        let dx = tipTarget.x - start.x
        let dy = tipTarget.y - start.y
        let len = max(hypot(dx, dy), 1)
        let ux = dx / len
        let uy = dy / len
        let px = -uy
        let py = ux
        let halfW: CGFloat = broken ? 10 : 14
        let runLen = broken ? len * 0.58 : len
        let tipPt = CGPoint(x: start.x + ux * runLen, y: start.y + uy * runLen)
        let plankDepth: CGFloat = 5.2
        let plankCount = max(Int(runLen / plankDepth), broken ? 8 : 14)

        // Soft under-pier water tint (no black ring)
        let under = SKShapeNode(path: pierDeckPath(start: start, tip: tipPt, ux: ux, uy: uy, px: px, py: py, halfW: halfW, yBias: -2.5))
        under.fillColor = UIColor(red: 0.12, green: 0.28, blue: 0.34, alpha: 0.22)
        under.strokeColor = .clear
        under.zPosition = 16
        midNode.addChild(under)

        for i in 0..<plankCount {
            if broken, i > 0, i % 4 == 3 { continue }
            let t0 = CGFloat(i) / CGFloat(plankCount)
            let t1 = CGFloat(i + 1) / CGFloat(plankCount)
            let a = CGPoint(x: start.x + ux * runLen * t0, y: start.y + uy * runLen * t0)
            let b = CGPoint(x: start.x + ux * runLen * t1, y: start.y + uy * runLen * t1)
            let hw0 = halfW * (1 - t0 * 0.12)
            let hw1 = halfW * (1 - t1 * 0.12)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: a.x + px * hw0, y: a.y + py * hw0))
            path.addLine(to: CGPoint(x: b.x + px * hw1, y: b.y + py * hw1))
            path.addLine(to: CGPoint(x: b.x - px * hw1, y: b.y - py * hw1))
            path.addLine(to: CGPoint(x: a.x - px * hw0, y: a.y - py * hw0))
            path.closeSubpath()
            let tone = 0.58 + CGFloat(i % 4) * 0.035
            let board = SKShapeNode(path: path)
            board.fillColor = UIColor(red: tone, green: tone * 0.72, blue: tone * 0.48, alpha: 0.98)
            board.strokeColor = UIColor(red: 0.30, green: 0.20, blue: 0.12, alpha: 0.35)
            board.lineWidth = 0.6
            board.zPosition = 20 + CGFloat(i) * 0.01
            midNode.addChild(board)

            // Nail dots / grain tick
            if i % 2 == 0 {
                let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
                for side in [-0.55, 0.55] as [CGFloat] {
                    let nail = SKShapeNode(circleOfRadius: 0.7)
                    nail.fillColor = UIColor(red: 0.28, green: 0.20, blue: 0.12, alpha: 0.55)
                    nail.strokeColor = .clear
                    nail.position = CGPoint(x: mid.x + px * hw0 * side, y: mid.y + py * hw0 * side)
                    nail.zPosition = board.zPosition + 0.02
                    midNode.addChild(nail)
                }
            }
        }

        // Edge rails
        for side in [-1.0, 1.0] as [CGFloat] {
            let rail = SKShapeNode()
            let rp = CGMutablePath()
            rp.move(to: CGPoint(x: start.x + px * halfW * side, y: start.y + py * halfW * side))
            rp.addLine(to: CGPoint(x: tipPt.x + px * halfW * 0.88 * side, y: tipPt.y + py * halfW * 0.88 * side))
            rail.path = rp
            rail.strokeColor = UIColor(red: 0.40, green: 0.28, blue: 0.16, alpha: 0.7)
            rail.lineWidth = 1.6
            rail.zPosition = 22
            midNode.addChild(rail)
        }

        // Pilings
        let piles = broken ? 4 : 6
        for i in 0..<piles {
            let t = CGFloat(i) / CGFloat(max(piles - 1, 1))
            let cx = start.x + ux * runLen * t
            let cy = start.y + uy * runLen * t
            for side in [-1.0, 1.0] as [CGFloat] {
                let pile = SKShapeNode(rectOf: CGSize(width: 3.4, height: 8), cornerRadius: 0.8)
                pile.fillColor = UIColor(red: 0.34, green: 0.24, blue: 0.15, alpha: 0.95)
                pile.strokeColor = .clear
                pile.position = CGPoint(
                    x: cx + px * halfW * 1.02 * side,
                    y: cy + py * halfW * 1.02 * side - 4
                )
                pile.zPosition = 17
                midNode.addChild(pile)
            }
        }

        if broken {
            for i in 0..<4 {
                let floater = SKShapeNode(path: {
                    let p = CGMutablePath()
                    let w: CGFloat = 11 - CGFloat(i)
                    p.move(to: CGPoint(x: -w / 2, y: -1.4))
                    p.addLine(to: CGPoint(x: w / 2, y: -1.4))
                    p.addLine(to: CGPoint(x: w / 2 - 1, y: 1.4))
                    p.addLine(to: CGPoint(x: -w / 2 + 1, y: 1.4))
                    p.closeSubpath()
                    return p
                }())
                floater.fillColor = UIColor(red: 0.55, green: 0.40, blue: 0.26, alpha: 0.85)
                floater.strokeColor = .clear
                floater.zRotation = 0.25 + CGFloat(i) * 0.4
                floater.position = CGPoint(
                    x: tipPt.x + ux * (6 + CGFloat(i) * 7) + px * CGFloat(i % 3 - 1) * 6,
                    y: tipPt.y + uy * (6 + CGFloat(i) * 7) - 2
                )
                floater.zPosition = 19
                midNode.addChild(floater)
            }
        } else {
            let bollard = SKShapeNode(circleOfRadius: 2.6)
            bollard.fillColor = UIColor(red: 0.32, green: 0.24, blue: 0.16, alpha: 1)
            bollard.strokeColor = UIColor.white.withAlphaComponent(0.2)
            bollard.lineWidth = 0.6
            bollard.position = tipPt
            bollard.zPosition = 23
            midNode.addChild(bollard)
        }
    }

    private func pierDeckPath(
        start: CGPoint,
        tip: CGPoint,
        ux: CGFloat,
        uy: CGFloat,
        px: CGFloat,
        py: CGFloat,
        halfW: CGFloat,
        yBias: CGFloat
    ) -> CGPath {
        _ = (ux, uy)
        let p = CGMutablePath()
        p.move(to: CGPoint(x: start.x + px * halfW, y: start.y + py * halfW + yBias))
        p.addLine(to: CGPoint(x: tip.x + px * halfW * 0.88, y: tip.y + py * halfW * 0.88 + yBias))
        p.addLine(to: CGPoint(x: tip.x - px * halfW * 0.88, y: tip.y - py * halfW * 0.88 + yBias))
        p.addLine(to: CGPoint(x: start.x - px * halfW, y: start.y - py * halfW + yBias))
        p.closeSubpath()
        return p
    }

    private func drawBreakwater() {
        let level = model.palisade
        let ruined = model.stage <= .ruins || (level == 0 && model.stage <= .camp)
        let baseX = size.width * 0.82
        let baseY = size.height * 0.22
        let stoneColors: [UIColor] = [
            UIColor(red: 0.70, green: 0.68, blue: 0.60, alpha: 1),
            UIColor(red: 0.62, green: 0.60, blue: 0.54, alpha: 1),
            UIColor(red: 0.74, green: 0.70, blue: 0.62, alpha: 1),
            UIColor(red: 0.56, green: 0.55, blue: 0.50, alpha: 1),
        ]
        if ruined {
            // Low rocky scatter on the waterline — never a stacked dam wall.
            let rubble: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] = [
                (-18, 0.00, 16, 8, 0.2), (2, 0.02, 14, 7, -0.3),
                (20, 0.01, 12, 7, 0.35), (-6, 0.05, 10, 6, -0.15),
            ]
            for (i, r) in rubble.enumerated() {
                let block = SKShapeNode(ellipseOf: CGSize(width: r.2, height: r.3))
                block.fillColor = stoneColors[i % stoneColors.count]
                block.strokeColor = UIColor.black.withAlphaComponent(0.18)
                block.lineWidth = 0.5
                block.zRotation = r.4
                block.position = CGPoint(x: baseX + r.0, y: baseY + size.height * 0.08 * r.1)
                block.zPosition = 25 + CGFloat(i) * 0.1
                frontWall.addChild(block)
            }
            return
        }
        let courses = 3 + min(level, 4)
        let courseH: CGFloat = 10
        for c in 0..<courses {
            let w = 28 + CGFloat(c) * 2
            let course = SKShapeNode(rectOf: CGSize(width: w, height: courseH), cornerRadius: 2)
            course.fillColor = stoneColors[c % stoneColors.count]
            course.strokeColor = UIColor.black.withAlphaComponent(0.2)
            course.lineWidth = 0.6
            course.position = CGPoint(x: baseX, y: baseY + CGFloat(c) * (courseH - 1))
            course.zPosition = 26 + CGFloat(c)
            frontWall.addChild(course)
        }
        if model.stage >= .empire {
            let light = SKShapeNode(rectOf: CGSize(width: 6, height: 22), cornerRadius: 1)
            light.fillColor = UIColor(red: 0.88, green: 0.86, blue: 0.80, alpha: 1)
            light.strokeColor = .clear
            light.position = CGPoint(x: baseX, y: baseY + CGFloat(courses) * 9 + 8)
            light.zPosition = 40
            frontWall.addChild(light)
            let beam = SKShapeNode(circleOfRadius: 5)
            beam.fillColor = UIColor(red: 1, green: 0.92, blue: 0.55, alpha: model.lampsLit ? 0.55 : 0.2)
            beam.strokeColor = .clear
            beam.position = CGPoint(x: baseX, y: baseY + CGFloat(courses) * 9 + 20)
            beam.zPosition = 41
            frontWall.addChild(beam)
        }
    }

    private func drawHarborLamps() {
        guard model.style != .porthole else { return }
        for index in [1, 2, 3] where index < model.buildings.count {
            let p = plotPoint(index: index)
            let pole = SKShapeNode(rectOf: CGSize(width: 2, height: 16), cornerRadius: 0.5)
            pole.fillColor = UIColor(red: 0.35, green: 0.28, blue: 0.20, alpha: 1)
            pole.strokeColor = .clear
            pole.position = CGPoint(x: p.x + 16, y: p.y + 10)
            pole.zPosition = 110 + p.y
            midNode.addChild(pole)
            let glow = SKShapeNode(circleOfRadius: 5)
            glow.fillColor = UIColor(red: 1, green: 0.85, blue: 0.45, alpha: 0.45)
            glow.strokeColor = .clear
            glow.position = CGPoint(x: p.x + 16, y: p.y + 20)
            glow.zPosition = 111 + p.y
            midNode.addChild(glow)
        }
    }

    /// Boats in the bay off the pier — drawn with CampInk hull art, not bare ovals.
    private func drawBoats() {
        guard model.style != .porthole else { return }
        let waterX = size.width * 0.76
        let waterY = size.height * 0.32
        let scale: CGFloat = model.style == .map ? 1.35 : 1.0

        if model.stage <= .ruins || !model.hearthLit {
            let canoe = SKSpriteNode(texture: CampInk.boatTexture(variant: 0))
            canoe.size = CampInk.Scale.boat
            canoe.setScale(scale)
            canoe.zRotation = 0.7
            canoe.alpha = 0.92
            canoe.position = CGPoint(x: waterX - 18, y: waterY - 4)
            canoe.zPosition = 19
            midNode.addChild(canoe)
            return
        }

        let skiff = SKSpriteNode(texture: CampInk.boatTexture(variant: 0))
        skiff.size = CampInk.Scale.boat
        skiff.setScale(scale)
        skiff.position = CGPoint(x: waterX, y: waterY)
        skiff.zPosition = 19
        midNode.addChild(skiff)

        // Painter line to the pier tip
        let line = SKShapeNode()
        let lp = CGMutablePath()
        lp.move(to: CGPoint(x: waterX - 14, y: waterY + 2))
        lp.addLine(to: CGPoint(x: size.width * 0.70, y: size.height * 0.30))
        line.path = lp
        line.strokeColor = UIColor(red: 0.55, green: 0.45, blue: 0.30, alpha: 0.55)
        line.lineWidth = 1.0
        line.zPosition = 18
        midNode.addChild(line)

        if model.stage >= .outpost {
            let boat = SKSpriteNode(texture: CampInk.boatTexture(variant: 1))
            boat.size = CampInk.Scale.boat
            boat.setScale(scale * 1.1)
            boat.position = CGPoint(x: waterX - 30, y: waterY + 16)
            boat.zPosition = 19
            midNode.addChild(boat)
        }
    }

    // MARK: Buildings

    private func drawBuildings() {
        let scale: CGFloat = {
            switch model.style {
            case .porthole: return 0.64
            case .card: return 1.0
            case .map: return 1.35
            }
        }()

        for (index, kind) in model.buildings.enumerated() {
            let level = index < model.levels.count ? max(model.levels[index], 1) : 1
            let anchor = plotPoint(index: index)
            let cold = kind == .campfire && !model.hearthLit
            let tex = cold
                ? CampInk.coldBeaconTexture()
                : CampInk.buildingTexture(kind: kind, level: level)
            let node = SKSpriteNode(texture: tex)
            node.size = CampInk.Scale.building
            node.setScale(scale * buildingLevelScale(kind: kind, level: level))
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            node.position = anchor
            node.zPosition = 100 + anchor.y
            node.name = "building-\(index)"
            midNode.addChild(node)

            if kind == .campfire, model.hearthLit {
                let flameScale = scale * buildingLevelScale(kind: kind, level: level)
                // Early fire stays small / lame; higher beacon levels grow the flame.
                attachAnimatedFlame(to: node, level: level, buildingScale: flameScale, weak: level <= 1)
            }

            if model.celebrateIndex == index {
                let target = scale * buildingLevelScale(kind: kind, level: level)
                node.setScale(0.2)
                node.run(SKAction.sequence([
                    SKAction.scale(to: target, duration: 0.45),
                ]))
                burst(at: anchor)
            }
        }

        // Ruined / unfinished pads so missing roofs are obvious.
        if model.style != .porthole {
            let ghosts: [BuildingKind] = {
                if !model.ghostKinds.isEmpty { return model.ghostKinds }
                // Abandoned start with no ghosts wired yet — still show a lean-to wreck + foundation.
                return isAbandonedStart ? [.shelter, .lodge] : []
            }()
            for (offset, kind) in ghosts.enumerated() {
                let index = model.buildings.count + offset
                guard index < SettlementLayout.plots.count else { break }
                let p = plotPoint(index: index)
                let ruin = SKSpriteNode(texture: CampInk.ruinPadTexture(kind: kind))
                ruin.size = CampInk.Scale.building
                ruin.setScale(scale * (kind == .shelter ? 1.0 : 0.92))
                ruin.anchorPoint = CGPoint(x: 0.5, y: 0)
                ruin.position = p
                ruin.alpha = offset == 0 ? 0.98 : (isAbandonedStart ? 0.78 : 0.72)
                ruin.zPosition = 90 + p.y
                ruin.name = offset == 0 ? "nextPlot" : "ghost-\(index)"
                midNode.addChild(ruin)
            }
        }
    }

    /// Soft shore sparkle / foam flecks — keeps the cove alive without fire while abandoned.
    private func drawAmbientFX() {
        guard model.style != .porthole else { return }
        for i in 0..<4 {
            let fleck = SKShapeNode(circleOfRadius: CGFloat.random(in: 1.2...2.0))
            fleck.fillColor = UIColor.white.withAlphaComponent(0.22)
            fleck.strokeColor = .clear
            fleck.position = CGPoint(
                x: size.width * (0.42 + CGFloat(i) * 0.1),
                y: size.height * (0.34 + CGFloat(i % 2) * 0.06)
            )
            fleck.zPosition = CGFloat(i)
            fleck.alpha = 0
            fxLayer.addChild(fleck)
            let wait = SKAction.wait(forDuration: Double(i) * 0.55)
            let pulse = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.55, duration: 0.7),
                SKAction.fadeAlpha(to: 0.05, duration: 1.1),
            ])
            fleck.run(SKAction.sequence([wait, SKAction.repeatForever(pulse)]))
        }
    }

    private func buildingLevelScale(kind: BuildingKind, level: Int) -> CGFloat {
        switch kind {
        case .campfire: return 0.92 + 0.02 * CGFloat(level - 1)
        case .shelter: return 1.12 + 0.08 * CGFloat(level - 1)
        case .lodge: return 1.10 + 0.06 * CGFloat(level - 1)
        default: return 1.0 + 0.06 * CGFloat(level - 1)
        }
    }

    private func attachAnimatedFlame(to building: SKSpriteNode, level: Int, buildingScale: CGFloat, weak: Bool = false) {
        let frames = CampInk.flameTextures(level: max(level, 1))
        let flame = SKSpriteNode(texture: frames[0])
        let flameSize: CGSize = weak ? CGSize(width: 16, height: 18) : CGSize(width: 28, height: 34)
        flame.size = flameSize
        flame.anchorPoint = CGPoint(x: 0.5, y: 0)
        flame.position = CGPoint(x: 0, y: weak ? 18 : 22)
        flame.alpha = weak ? 0.7 : 1
        flame.zPosition = 5
        flame.name = "flame"
        let animate = SKAction.animate(with: frames, timePerFrame: weak ? 0.14 : 0.09, resize: false, restore: true)
        flame.run(SKAction.repeatForever(animate))

        let glow = SKSpriteNode(
            color: UIColor(red: 1, green: 0.55, blue: 0.15, alpha: weak ? 0.18 : 0.35),
            size: CGSize(width: weak ? 20 : 36, height: weak ? 10 : 16)
        )
        glow.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        glow.position = CGPoint(x: 0, y: weak ? 14 : 18)
        glow.zPosition = 1
        glow.blendMode = .add
        glow.run(SKAction.repeatForever(SKAction.sequence([
            SKAction.fadeAlpha(to: weak ? 0.08 : 0.2, duration: 0.35),
            SKAction.fadeAlpha(to: weak ? 0.22 : 0.45, duration: 0.4),
        ])))

        building.addChild(glow)
        building.addChild(flame)

        if !weak, let embers = emberEmitter() {
            embers.position = CGPoint(x: 0, y: 28)
            embers.zPosition = 6
            building.addChild(embers)
        }
        _ = buildingScale
    }

    private func emberEmitter() -> SKEmitterNode? {
        let e = SKEmitterNode()
        e.particleBirthRate = 14
        e.numParticlesToEmit = 0
        e.particleLifetime = 0.9
        e.particleLifetimeRange = 0.4
        e.particlePositionRange = CGVector(dx: 8, dy: 2)
        e.emissionAngle = .pi / 2
        e.emissionAngleRange = 0.6
        e.particleSpeed = 18
        e.particleSpeedRange = 10
        e.particleAlpha = 0.9
        e.particleAlphaSpeed = -1.0
        e.particleScale = 0.045
        e.particleScaleRange = 0.02
        e.particleScaleSpeed = -0.02
        e.particleColor = UIColor(red: 1, green: 0.75, blue: 0.35, alpha: 1)
        e.particleColorBlendFactor = 1
        e.particleBlendMode = .add
        let size = CGSize(width: 8, height: 8)
        let img = UIGraphicsImageRenderer(size: size).image { ctx in
            UIColor.white.setFill()
            ctx.cgContext.fillEllipse(in: CGRect(origin: .zero, size: size))
        }
        e.particleTexture = SKTexture(image: img)
        return e
    }


    private func burst(at point: CGPoint) {
        for i in 0..<6 {
            let speck = SKShapeNode(circleOfRadius: 2.5)
            speck.fillColor = UIColor(red: 0.85, green: 0.7, blue: 0.45, alpha: 1)
            speck.strokeColor = .clear
            speck.position = point
            speck.zPosition = CGFloat(i)
            fxLayer.addChild(speck)
            let angle = CGFloat(i) / 6 * .pi * 2
            speck.run(SKAction.sequence([
                SKAction.group([
                    SKAction.move(by: CGVector(dx: cos(angle) * 28, dy: sin(angle) * 18), duration: 0.55),
                    SKAction.fadeOut(withDuration: 0.55),
                ]),
                SKAction.removeFromParent(),
            ]))
        }
    }

    private func drawBanner() {
        guard model.banner > 0 else { return }
        let p = plotPoint(index: 0)
        let pole = SKShapeNode(rectOf: CGSize(width: 3, height: 36), cornerRadius: 1)
        pole.fillColor = CampInk.Ink.woodDeep
        pole.strokeColor = .clear
        pole.position = CGPoint(x: p.x + 22, y: p.y + 20)
        pole.zPosition = 100 + p.y - 1
        midNode.addChild(pole)
        let flag = SKShapeNode(rectOf: CGSize(width: 16, height: 10), cornerRadius: 1)
        flag.fillColor = model.banner >= 2
            ? UIColor(red: 0.80, green: 0.25, blue: 0.22, alpha: 1)
            : UIColor(red: 0.78, green: 0.42, blue: 0.28, alpha: 1)
        flag.strokeColor = .clear
        flag.position = CGPoint(x: p.x + 31, y: p.y + 34)
        flag.zPosition = 100 + p.y
        midNode.addChild(flag)
    }

    // MARK: Gatherers

    private func rebuildGatherers(arriveFromShore: Bool) {
        actorNode.removeAllChildren()
        gatherers.removeAll()
        guard model.style != .porthole, model.villagers > 0, model.hearthLit else { return }

        let fire = plotPoint(index: 0)
        let home = dropOffPoint()
        let gate = gatePoint
        let forage = forageSpots()
        let repair = repairPoint()
        let n = min(model.villagers, model.style == .map ? 8 : 6)
        let delivering = model.palisade > 0 || model.buildings.count > 1

        for i in 0..<n {
            let role: GathererNode.Role = {
                switch i % 3 {
                case 0: return .warmer
                case 1: return .repairer
                default: return .forager
                }
            }()
            let roleHome: CGPoint = {
                switch role {
                case .warmer: return CGPoint(x: fire.x + (i.isMultiple(of: 2) ? -18 : 20), y: fire.y - 6)
                case .repairer: return repair
                case .forager: return home
                }
            }()
            let g = GathererNode(
                index: i,
                role: role,
                home: roleHome,
                gate: gate,
                trees: forage,
                repair: repair,
                fire: fire,
                carryingWood: role != .warmer && i.isMultiple(of: 2),
                delivering: delivering || role == .forager,
                scale: model.style == .map ? 1.0 : 0.9
            )
            g.onDeposit = { [weak self] wood in self?.onDeposit?(wood) }
            if arriveFromShore {
                let fromLeft = i.isMultiple(of: 2)
                g.position = CGPoint(
                    x: fromLeft ? -30 : size.width + 30,
                    y: size.height * 0.11 + CGFloat(i) * 4
                )
                g.alpha = 0
                let delay = 0.55 + Double(i) * 0.35
                g.run(SKAction.sequence([
                    SKAction.wait(forDuration: delay),
                    SKAction.group([
                        SKAction.fadeIn(withDuration: 0.35),
                        SKAction.move(to: roleHome, duration: 1.4),
                    ]),
                    SKAction.run { [weak g] in g?.beginLooping() },
                ]))
            } else {
                g.beginLooping()
            }
            actorNode.addChild(g)
            gatherers.append(g)
        }
    }

    private func dropOffPoint() -> CGPoint {
        if let i = model.buildings.firstIndex(of: .lodge) {
            let p = plotPoint(index: i)
            return CGPoint(x: p.x, y: p.y + 4)
        }
        if let i = model.buildings.firstIndex(of: .farm) {
            let p = plotPoint(index: i)
            return CGPoint(x: p.x, y: p.y + 4)
        }
        if let i = model.buildings.firstIndex(of: .shelter) {
            let p = plotPoint(index: i)
            return CGPoint(x: p.x + 14, y: p.y + 2)
        }
        let fire = plotPoint(index: 0)
        return CGPoint(x: fire.x, y: fire.y - 8)
    }

    /// Damaged shelter ruin / next pad — where a repairer loops.
    private func repairPoint() -> CGPoint {
        if let i = model.buildings.firstIndex(of: .shelter) {
            let p = plotPoint(index: i)
            return CGPoint(x: p.x + 10, y: p.y + 2)
        }
        // Ghost shelter sits on the next empty plot while abandoned / early.
        let index = min(max(model.buildings.count, 1), SettlementLayout.plots.count - 1)
        let p = plotPoint(index: index)
        return CGPoint(x: p.x + 8, y: p.y + 2)
    }

    private func forageSpots() -> [CGPoint] {
        // Beach only — SK y above ~0.20 is open water. Never send walkers into the bay.
        let sandMaxY = size.height * 0.17
        let sandStops: [CGPoint] = [
            CGPoint(x: size.width * 0.22, y: size.height * 0.10),
            CGPoint(x: size.width * 0.36, y: size.height * 0.12),
            CGPoint(x: size.width * 0.52, y: size.height * 0.11),
            CGPoint(x: size.width * 0.66, y: size.height * 0.13),
            plotPoint(index: 0),
        ]
        var spots = treePositions.filter { $0.y <= sandMaxY }
        spots.append(contentsOf: sandStops)
        return spots.map { CGPoint(x: $0.x, y: min($0.y, sandMaxY)) }
    }

    // MARK: Plot mapping (UIKit fractions → SpriteKit y-up)

    private func plotPoint(index: Int) -> CGPoint {
        let plots = model.style == .porthole ? SettlementLayout.portholePlots : SettlementLayout.plots
        let plot = plots[min(index, plots.count - 1)]
        // Keep feet on the dirt — previous map lift floated silhouettes above the yard.
        // Plant feet on sand — little/no lift so sprites don't hover over the pier.
        let lift: CGFloat = {
            switch model.style {
            case .card: return 8
            case .map: return 2
            case .porthole: return 4
            }
        }()
        // UIKit: y grows down. SK: y grows up. plot.y is UIKit fraction from top.
        let uiY = size.height * plot.y
        let skY = size.height - uiY - lift
        return CGPoint(x: size.width * plot.x, y: max(skY, 8))
    }

    // MARK: Touches

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let loc = touch.location(in: self)

        // Buildings
        for (index, _) in model.buildings.enumerated() {
            let p = plotPoint(index: index)
            let hit = CGRect(x: p.x - 32, y: p.y - 4, width: 64, height: 70)
            if hit.contains(loc) {
                onSelectBuilding?(index)
                return
            }
        }
        if model.buildings.count < SettlementLayout.plots.count {
            let p = plotPoint(index: model.buildings.count)
            let hit = CGRect(x: p.x - 28, y: p.y - 4, width: 56, height: 56)
            if hit.contains(loc) {
                onSelectNextPlot?()
                return
            }
        }
        // Fence / banner extras
        if model.palisade > 0, yardRect.insetBy(dx: -20, dy: -20).contains(loc),
           !yardRect.insetBy(dx: 30, dy: 30).contains(loc) {
            onSelectExtra?(.palisade)
            return
        }
        if model.banner > 0 {
            let p = plotPoint(index: 0)
            let hit = CGRect(x: p.x + 10, y: p.y + 10, width: 40, height: 40)
            if hit.contains(loc) {
                onSelectExtra?(.banner)
            }
        }
    }
}

// MARK: - Gatherer actor

private final class GathererNode: SKSpriteNode {
    enum Role {
        /// Loops near the Shore Fire — presence, not labor.
        case warmer
        /// Walks the ruined shelter / scrap pile — simple repair beat.
        case repairer
        /// Forage trip to trees / quay pads.
        case forager
    }

    let index: Int
    let role: Role
    let home: CGPoint
    let gate: CGPoint
    let trees: [CGPoint]
    let repair: CGPoint
    let fire: CGPoint
    let carryingWood: Bool
    let delivering: Bool
    var onDeposit: ((Bool) -> Void)?

    private let tripSeconds: Double
    private var lastTrip = -1
    private let stagger: Double
    private var walkPhase = 0.0
    private var looping = false
    private var loopAnchor = 0.0

    init(
        index: Int,
        role: Role,
        home: CGPoint,
        gate: CGPoint,
        trees: [CGPoint],
        repair: CGPoint,
        fire: CGPoint,
        carryingWood: Bool,
        delivering: Bool,
        scale: CGFloat
    ) {
        self.index = index
        self.role = role
        self.home = home
        self.gate = gate
        self.trees = trees.isEmpty ? [gate] : trees
        self.repair = repair
        self.fire = fire
        self.carryingWood = carryingWood
        self.delivering = delivering
        self.stagger = Double(index) * 2.6
        self.tripSeconds = role == .warmer ? 7 : (role == .repairer ? 9 : 10)
        let tex = CampInk.walkerTexture(faceLeft: true, laden: false, wood: carryingWood, frameB: false)
        super.init(texture: tex, color: .clear, size: CampInk.Scale.walker)
        self.setScale(scale)
        anchorPoint = CGPoint(x: 0.5, y: 0)
        position = home
    }

    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { nil }

    func beginLooping() {
        looping = true
        loopAnchor = 0
        position = home
    }

    func tick(time: TimeInterval) {
        guard looping else { return }
        if loopAnchor == 0 { loopAnchor = time }
        let localTime = max(0, time - loopAnchor) + stagger
        let tripIndex = Int(floor(localTime / tripSeconds))
        let u = localTime.truncatingRemainder(dividingBy: tripSeconds) / tripSeconds
        let tree = trees[(index + max(tripIndex, 0)) % trees.count]
        let sample = sample(u: u, tree: tree)

        position = sample.pos
        if sample.moving {
            walkPhase = localTime * 5.5
        }
        let frameB = sample.moving && sin(walkPhase) >= 0
        texture = CampInk.walkerTexture(
            faceLeft: sample.faceLeft,
            laden: sample.laden,
            wood: carryingWood,
            frameB: frameB
        )

        if tripIndex > lastTrip {
            if lastTrip >= 0, delivering, role == .forager {
                onDeposit?(carryingWood)
            }
            lastTrip = tripIndex
        }
    }

    private func sample(u: Double, tree: CGPoint) -> (pos: CGPoint, faceLeft: Bool, laden: Bool, moving: Bool) {
        let legs: [(CGPoint, CGPoint, ClosedRange<Double>, Bool)]
        switch role {
        case .warmer:
            let a = home
            let b = CGPoint(x: fire.x + 14, y: fire.y - 4)
            let c = CGPoint(x: fire.x - 16, y: fire.y - 10)
            legs = [
                (a, b, 0.0...0.28, false),
                (b, b, 0.28...0.55, false),
                (b, c, 0.55...0.78, false),
                (c, a, 0.78...1.0, false),
            ]
        case .repairer:
            let scrap = CGPoint(x: repair.x - 22, y: repair.y - 6)
            legs = [
                (home, repair, 0.0...0.22, false),
                (repair, repair, 0.22...0.48, true), // “hammer” linger
                (repair, scrap, 0.48...0.68, true),
                (scrap, scrap, 0.68...0.82, true),
                (scrap, home, 0.82...1.0, false),
            ]
        case .forager:
            legs = [
                (home, gate, 0.0...0.18, false),
                (gate, tree, 0.18...0.42, false),
                (tree, tree, 0.42...0.52, delivering),
                (tree, gate, 0.52...0.76, delivering),
                (gate, home, 0.76...1.0, delivering),
            ]
        }
        for (a, b, range, laden) in legs {
            if u >= range.lowerBound && u <= range.upperBound {
                let span = range.upperBound - range.lowerBound
                let local = span > 0 ? (u - range.lowerBound) / span : 0
                let t = local * local * (3 - 2 * local)
                let moving = hypot(a.x - b.x, a.y - b.y) > 2
                let pos = moving
                    ? CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
                    : a
                let dx = b.x - a.x
                let faceLeft = abs(dx) < 4 ? (tree.x < home.x) : dx < 0
                return (pos, faceLeft, laden, moving)
            }
        }
        return (home, tree.x < home.x, false, false)
    }
}
