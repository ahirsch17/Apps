import Combine
import RealityKit
import SwiftUI
import UIKit

/// The 3D harbor. Everything placed comes from `HarborLayout`; this view only draws it and keeps it alive:
/// boats go out fishing, villagers stroll, gulls loop, chimneys smoke, sharks circle, and new builds drop in.
struct HarborSceneView: UIViewRepresentable {
    enum Style {
        /// Full screen: drag to turn, pinch to zoom.
        case full
        /// A preview card on Home: no gestures, a slow drift.
        case card
    }

    var state: HarborState
    var style: Style = .full
    /// When set, the camera flies to this landmark and it rises out of the ground.
    var revealLandmark: Int?

    func makeCoordinator() -> Coordinator { Coordinator(style: style) }

    /// Every island being drawn, so the share card can show the real one. Weak: opening and closing the
    /// full-screen island must not leave the card pointing at a view that's gone.
    @MainActor private static let drawn = NSHashTable<ARView>.weakObjects()

    /// A picture of the player's island as it looks right now. Nil when no island has been drawn yet.
    @MainActor static func picture() async -> UIImage? {
        guard let view = drawn.allObjects.first(where: { $0.window != nil && $0.bounds.width > 0 }) else { return nil }
        return await withCheckedContinuation { continuation in
            view.snapshot(saveToHDR: false) { continuation.resume(returning: $0) }
        }
    }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.renderOptions = [.disableMotionBlur, .disableDepthOfField, .disableCameraGrain, .disablePersonOcclusion]
        view.environment.background = .color(IslandEnvironment.hazeColor)
        IslandEnvironment.applySkyLighting(to: view)
        view.isAccessibilityElement = true
        if style == .full {
            let overlay = TiltShiftOverlay(top: 0.13, bottom: 0.08)
            overlay.frame = view.bounds
            overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            view.addSubview(overlay)
        }
        context.coordinator.attach(to: view)
        context.coordinator.apply(state, animated: false)
        Self.drawn.add(view)
        return view
    }

    func updateUIView(_ view: ARView, context: Context) {
        view.accessibilityLabel = Self.accessibilitySummary(state)
        context.coordinator.apply(state, animated: true)
        if let revealLandmark {
            context.coordinator.reveal(landmark: revealLandmark)
        } else {
            context.coordinator.endReveal()
        }
    }

    static func dismantleUIView(_ view: ARView, coordinator: Coordinator) {
        coordinator.detach()
    }

    static func accessibilitySummary(_ state: HarborState) -> String {
        if let camp = state.camp, state.isCampStage {
            var parts = ["Shipwreck camp", camp.isFireLit ? "the fire is lit" : "no fire yet"]
            parts += camp.built.filter { $0 != .campfire && $0 != .raft }.map { camp.name($0) }
            parts.append(state.villagers == 1 ? "one castaway" : "\(state.villagers) castaways")
            return parts.joined(separator: ", ")
        }
        var parts = [state.repairs < HarborState.repairCount ? "Village with \(state.repairs) of \(HarborState.repairCount) repairs done" : "Harbor with \(state.completedProjects.count) builds", "\(state.landmarks.count) landmarks", "\(state.boats) boats", "\(state.villagers) villagers"]
        if !state.defenses.built.isEmpty { parts.append(state.defenses.built.map(\.name).joined(separator: ", ")) }
        if state.sharks > 0 { parts.append("\(state.sharks) sharks circling") }
        return parts.joined(separator: ", ")
    }

    /// Living bits of one placed piece, found once when it's built.
    private struct Animated {
        var smoke: [(puffs: [ModelEntity], seed: Float)] = []
        var blades: [Entity] = []
        /// Turns flat, like a carousel.
        var spinners: [Entity] = []
        var flags: [Entity] = []
        var foam: [Entity] = []
        var fires: [Fire] = []
    }

    /// A flame that flickers, the light it throws, and embers that drift up from it.
    private struct Fire {
        let flame: Entity?
        let light: PointLight?
        let embers: [ModelEntity]
        let seed: Float
    }

    @MainActor
    final class Coordinator: NSObject {
        let style: Style
        private weak var view: ARView?
        private let anchor = AnchorEntity(world: .zero)
        private let world = Entity()
        private let camera = PerspectiveCamera()
        private var placed: [String: Entity] = [:]
        private var placedItems: [String: HarborLayout.Placement.Item] = [:]
        private var placedPositions: [String: SIMD3<Float>] = [:]
        private var animated: [String: Animated] = [:]
        private var boats: [Int: (entity: Entity, boat: HarborBoat, wake: Entity, flags: [Entity])] = [:]
        private var walkers: [Walker] = []
        private var sharks: [Entity] = []
        private var gulls: [(entity: Entity, path: IslandEnvironment.GullPath)] = []
        private var walkSpots: [SIMD3<Float>] = []
        private var landStage = 0
        private var health = IslandTerrain.Health(repairs: 0, mended: [])
        private var sharkLane: [Float] = []
        private var sea = Entity()
        private let sun = IslandEnvironment.sun()
        private var updates: Cancellable?
        private var time: Double = 0
        private var revealed: Set<Int> = []
        /// The raft's first trip, played once when its reveal starts.
        private var raftTrip: (entity: Entity, start: Double)?
        private var lastLandmarkCount = -1
        private var lastState: HarborState?
        private var lastLayout: HarborLayout?
        private var lastProjectCount = -1
        private var island = Entity()
        private var seaFoam: [Entity] = []
        private var founder: HarborFounder?
        private var built = false
        /// A shipwreck before its camp is finished: the camp is the whole story.
        private var wildIsland = false

        private var yaw: Float = -0.25
        private var distance: Float = 8.2
        private var focus: SIMD3<Float> = [0, 0.2, 0.5]
        private var cameraOverride: (target: SIMD3<Float>, until: Double)?
        private var bursts: [(root: Entity, bits: [(entity: ModelEntity, way: SIMD3<Float>)], start: Double)] = []

        /// Most chimneys that get animated smoke; past this the harbor is busy enough.
        private static let maxSmokingChimneys = 28

        init(style: Style) {
            self.style = style
        }

        func attach(to view: ARView) {
            self.view = view
            view.scene.addAnchor(anchor)
            anchor.addChild(world)
            world.addChild(island)
            anchor.addChild(sun)

            camera.camera.fieldOfViewInDegrees = style == .card ? 34 : 40
            // Portrait full screen is narrow; start far enough out that the islets and moorings are in frame.
            distance = style == .card ? 8.2 : 15
            if style == .full {
                // Look a little toward the pier so the island sits in the upper part, above the build panel.
                focus = [0, 0.2, 1.5]
                currentLook = focus
            }
            #if DEBUG
            if let demoYaw = DemoMode.yaw, style == .full { yaw = demoYaw }
            if let demoDistance = DemoMode.distance, style == .full { distance = demoDistance }
            #endif
            anchor.addChild(camera)
            placeCamera(animated: false)

            if style == .full {
                view.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(pan(_:))))
                view.addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(pinch(_:))))
            }

            updates = view.scene.subscribe(to: SceneEvents.Update.self) { [weak self] event in
                MainActor.assumeIsolated { self?.tick(dt: event.deltaTime) }
            }
        }

        func detach() {
            updates?.cancel()
            updates = nil
        }

        // MARK: Diffing

        func apply(_ state: HarborState, animated isAnimated: Bool) {
            // SwiftUI calls this on every redraw, about once a second while live. Most of the time nothing here moved.
            guard state != lastState else { return }
            lastState = state
            let layout = HarborLayout.make(state)
            guard layout != lastLayout || state.isCampStage != wildIsland || state.completedProjects.count != lastProjectCount else { return }
            lastLayout = layout
            lastProjectCount = state.completedProjects.count
            walkSpots = layout.walkSpots
            let firstBuild = !built
            let newHealth = IslandTerrain.Health(repairs: layout.repairs, mended: layout.mended)
            let landChanged = firstBuild || layout.landStage != landStage
            let restyled = firstBuild || layout.founder != founder || state.isCampStage != wildIsland
            built = true
            founder = layout.founder
            wildIsland = state.isCampStage
            landStage = layout.landStage
            frame(camp: wildIsland)
            if landChanged {
                // New land changes the coast, so the sea is repainted around it.
                sea.removeFromParent()
                sea = IslandEnvironment.sea(stage: landStage)
                seaFoam = ["foam-inner", "foam-outer"].compactMap { sea.findEntity(named: $0) }
                world.addChild(sea)
                sharkLane = HarborLand.sharkLane(stage: landStage)
                sun.shadow = DirectionalLightComponent.Shadow(maximumDistance: 18 + Float(min(landStage, 12)), depthBias: 2.0)
            }
            if restyled || newHealth != health {
                // Every repair brings the ground around it back to life.
                health = newHealth
                island.removeFromParent()
                island = IslandTerrain.island(founder: founder, health: health)
                world.addChild(island)
            }
            if restyled {
                // A new founder restyles the whole island, so every piece is rebuilt in its look.
                placed.values.forEach { $0.removeFromParent() }
                placed = [:]
                placedItems = [:]
                placedPositions = [:]
                animated = [:]
            }

            var wanted = Set<String>()
            /// What just went up, so the camera can go and look at it.
            var fresh: [(item: HarborLayout.Placement.Item, position: SIMD3<Float>)] = []
            for placement in layout.placements {
                wanted.insert(placement.id)
                // An unchanged item is left alone, so any drop-in keeps playing. New land can lift the ground under one.
                if placed[placement.id] != nil, placedItems[placement.id] == placement.item, placedPositions[placement.id] == placement.position {
                    continue
                }
                let isNew = placed[placement.id] == nil
                placed[placement.id]?.removeFromParent()
                let (yawJitter, scale) = jitter(for: placement)
                let site = HarborModels.Site(seed: placement.id, position: placement.position, yaw: placement.yaw + yawJitter, ground: { [landStage] p in
                    let h = HarborLayout.groundHeight(x: p.x, z: p.y, stage: landStage)
                    return h > 0.01 ? h : nil
                })
                let entity = makeEntity(placement.item, project: state.currentProject, site: site)
                entity.position = placement.position
                entity.orientation = simd_quatf(angle: site.yaw, axis: [0, 1, 0])
                entity.scale = SIMD3(repeating: scale)
                world.addChild(entity)
                placed[placement.id] = entity
                placedItems[placement.id] = placement.item
                placedPositions[placement.id] = placement.position
                animated[placement.id] = collectAnimated(entity, id: placement.id)
                // The raft takes over from its frame on the sand rather than rising out of the ground.
                if isAnimated && isNew && placement.item != .landmark(.raft) {
                    dropIn(entity, landmark: {
                        switch placement.item {
                        case .landmark, .wonder, .land: return true
                        default: return false
                        }
                    }())
                } else if isAnimated, !restyled {
                    switch placement.item {
                    // Every point visibly nudges the thing being built.
                    case .scaffold, .raftFrame: settle(entity, from: 0.92)
                    case .keepsake, .home, .campfire, .wreckage: settle(entity, from: 0.3)
                    case .wonder: settle(entity, from: 0.6)
                    case .animal: settle(entity, from: 0.2)
                    default: break
                    }
                }
                if isAnimated, !restyled, Self.weight(placement.item, isNew: isNew) > 0 { fresh.append((placement.item, placement.position)) }
            }
            for (id, entity) in placed where !wanted.contains(id) {
                entity.removeFromParent()
                placed[id] = nil
                placedItems[id] = nil
                placedPositions[id] = nil
                animated[id] = nil
            }

            if isAnimated, layout.boats.count > boats.count, let boat = layout.boats.last { fresh.append((.project(boat.kind), boat.mooring)) }
            celebrate(fresh)
            syncBoats(layout.boats, animated: isAnimated)
            syncWalkers(layout.workers)
            syncSharks(count: layout.sharks)
            syncGulls(count: state.isCampStage ? 1 : min(2 + state.completedProjects.count / 5, 6))

            if isAnimated, style == .full, lastLandmarkCount >= 0, state.landmarks.count > lastLandmarkCount, let newest = state.landmarks.last {
                revealed.insert(newest.index)
                if let entity = placed[HarborLayout.placementID(for: newest)] {
                    cameraOverride = (entity.position(relativeTo: world) + [0, 0.3, 0], time + 4.5)
                }
            }
            lastLandmarkCount = state.landmarks.count
            #if DEBUG
            var models = 0, vertices = 0
            visit(world) { entity in
                guard let model = (entity as? ModelEntity)?.model else { return }
                models += 1
                vertices += model.mesh.contents.models.reduce(0) { $0 + $1.parts.reduce(0) { $0 + $1.positions.count } }
            }
            print("[Harbor] \(style) model entities: \(models), vertices: \(vertices)")
            #endif
        }

        /// Seeded wobble so nothing sits grid-perfect; the same id always gets the same turn and size.
        private func jitter(for placement: HarborLayout.Placement) -> (yaw: Float, scale: Float) {
            var rng = IslandRandom("place-" + placement.id)
            switch placement.item {
            case .project(let kind):
                if kind == .pier { return (0, 1) }
                return (rng.jitter(0.14), rng.range(0.94, 1.05))
            case .landmark: return (rng.jitter(0.07), rng.range(0.97, 1.03))
            // Plots are 0.72 apart, so a wonder fills its own without leaning on the houses next door.
            case .wonder: return (rng.jitter(0.07), 0.86)
            case .feature: return (rng.jitter(0.14), 1)
            case .animal: return (rng.jitter(0.6), 1)
            case .branch: return (rng.jitter(0.12), rng.range(0.95, 1.04))
            case .crate: return (rng.jitter(0.35), rng.range(0.9, 1.05))
            // The same turn and size at every level, so an upgrade grows out of the house that was there.
            case .home: return (rng.jitter(0.14), rng.range(0.94, 1.05))
            case .ruin, .ruinedLandmark, .land: return (0, 1)
            case .scaffold, .islet, .wreckHull, .campfire, .raftFrame, .defense: return (0, 1)
            case .keepsake: return (rng.jitter(0.5), 1)
            case .wreckage, .leanTo, .fishingSpot: return (rng.jitter(0.1), rng.range(0.96, 1.04))
            }
        }

        private func makeEntity(_ item: HarborLayout.Placement.Item, project: HarborProject, site: HarborModels.Site) -> Entity {
            let key = "\(site.seed)|\(item)|\(founder?.rawValue ?? "-")|\(site.position)|\(site.yaw)|\(landStage)"
            return ModelCache.entity(key) {
                switch item {
                case .project(let kind): return HarborModels.project(kind, founder: founder, site: site)
                case .landmark(let kind): return HarborModels.landmark(kind, site: site, founder: founder)
                case .scaffold(let kind, let fraction): return HarborModels.workSite(kind, fraction: fraction, project: project, founder: founder, site: site)
                case .crate: return HarborModels.crate(seed: site.seed)
                case .branch(let branch, let tier): return HarborModels.branchBuild(branch, tier: tier, site: site)
                case .islet(let branch): return islet(branch)
                case .home(let level, let roof): return HarborModels.home(level: level, founder: founder, site: site, roof: roof)
                case .feature(let feature): return HarborModels.feature(feature, site: site)
                case .wonder(let wonder, let part): return HarborModels.wonder(wonder, part: part, site: site)
                case .animal(let animal): return HarborModels.animal(animal, onIsland: true)
                case .ruin(let kind): return HarborModels.ruin(kind, founder: founder, site: site)
                case .ruinedLandmark(let kind): return HarborModels.ruinedLandmark(kind, site: site)
                case .land(let index): return IslandTerrain.district(index, founder: founder, stage: landStage)
                case .wreckHull: return HarborModels.wreckHull(site)
                case .wreckage(let salvaged): return HarborModels.wreckage(site, salvaged: salvaged, founder: founder)
                case .campfire(let lit): return HarborModels.campfire(site, lit: lit)
                case .leanTo: return HarborModels.leanTo(site, founder: founder)
                case .fishingSpot: return HarborModels.fishingSpot(site, founder: founder)
                case .raftFrame(let fraction): return HarborModels.raftFrame(site, fraction: fraction)
                case .defense(let kind): return HarborModels.defense(kind, site: site)
                case .keepsake(let kind, let level, let look): return HarborModels.keepsake(kind, level: level, look: look, founder: founder, site: site)
                }
            }
        }

        private func islet(_ branch: HarborBranch) -> Entity {
            let root = Entity()
            let caps = IslandTerrain.isletCaps(branch)
            let shore: (Float) -> Float = { caps.sand.shore($0) }
            root.addChild(IslandEnvironment.shallowsDisc(shore: shore, reach: 0.35))
            root.addChild(IslandEnvironment.foam(shore: shore, name: "foam", columns: 48))
            root.addChild(HarborModels.islet(branch, founder: founder))
            return root
        }

        private func collectAnimated(_ entity: Entity, id: String) -> Animated {
            var result = Animated()
            var smokers = animated.values.reduce(0) { $0 + $1.smoke.count }
            var seedRng = IslandRandom("smoke-" + id)
            var flame: Entity?
            var light: PointLight?
            var emberMarker: Entity?
            visit(entity) { child in
                switch child.name {
                case "flame": flame = child
                case "firelight": light = child as? PointLight
                case "embers": emberMarker = child
                default: break
                }
            }
            if flame != nil || emberMarker != nil {
                var embers: [ModelEntity] = []
                if let emberMarker {
                    embers = IslandEnvironment.embers()
                    embers.forEach { emberMarker.addChild($0) }
                }
                result.fires.append(Fire(flame: flame, light: light, embers: embers, seed: seedRng.unit() * 10))
            }
            visit(entity) { child in
                switch child.name {
                case "smoke":
                    guard smokers < Self.maxSmokingChimneys else { return }
                    smokers += 1
                    let puffs = IslandEnvironment.puffs()
                    puffs.forEach { child.addChild($0) }
                    result.smoke.append((puffs, seedRng.unit()))
                case "blades": result.blades.append(child)
                case "spin": result.spinners.append(child)
                case "flag":
                    child.addChild(Self.flag())
                    result.flags.append(child)
                case "foam-inner", "foam-outer": result.foam.append(child)
                default: break
                }
            }
            return result
        }

        private func visit(_ entity: Entity, _ body: (Entity) -> Void) {
            body(entity)
            for child in entity.children { visit(child, body) }
        }

        private static func flag() -> Entity {
            var m = IslandMesh()
            m.paint(.red)
            m.prism([[0, 0], [0.09, -0.02], [0, -0.05]], depth: 0.004)
            return m.entity(name: "flag-cloth")
        }

        private func dropIn(_ entity: Entity, landmark: Bool) {
            let final = entity.transform
            var start = final
            start.scale = [0.01, 0.01, 0.01]
            start.translation.y += landmark ? -0.4 : 0.3
            entity.transform = start
            entity.move(to: final, relativeTo: entity.parent, duration: landmark ? 1.6 : 0.45, timingFunction: .easeOut)
        }

        private func settle(_ entity: Entity, from scale: Float) {
            let final = entity.transform
            entity.transform.scale = final.scale * scale
            entity.move(to: final, relativeTo: entity.parent, duration: scale > 0.8 ? 0.3 : 0.5, timingFunction: .easeOut)
        }

        // MARK: Celebrating

        /// How much something new is worth looking at. 0 for the comings and goings nobody needs to be shown.
        private static func weight(_ item: HarborLayout.Placement.Item, isNew: Bool) -> Int {
            switch item {
            case .project, .home, .feature, .branch, .defense: 3
            // The day's visitor turning up isn't news here. It moving in is.
            case .animal: isNew ? 0 : 2
            case .campfire(let lit): lit ? 3 : 0
            case .wreckage(let salvaged): salvaged ? 3 : 0
            case .leanTo, .fishingSpot: 3
            case .keepsake: 2
            case .land: isNew ? 1 : 0
            default: 0
            }
        }

        /// The camera goes to whatever just went up, and it lands with a burst. Never over a landmark's own reveal.
        private func celebrate(_ fresh: [(item: HarborLayout.Placement.Item, position: SIMD3<Float>)]) {
            guard let best = fresh.max(by: { Self.weight($0.item, isNew: true) < Self.weight($1.item, isNew: true) }) else { return }
            for thing in fresh.prefix(4) { burst(at: thing.position, big: Self.weight(thing.item, isNew: true) > 2) }
            guard cameraOverride?.until != .infinity else { return }
            // The Home card has a panel over its lower edge, so aim low to lift the build clear of it.
            cameraOverride = (best.position + [0, style == .card ? 0.02 : 0.1, style == .card ? 0.25 : 0], time + 4)
        }

        private static let burstMesh = MeshResource.generateBox(size: 0.032, cornerRadius: 0.008)
        private static let burstMaterials = [IslandSwatch.yellow, .red, .white, .seafoam].map { UnlitMaterial(color: $0.uiColor) }

        private func burst(at position: SIMD3<Float>, big: Bool) {
            guard !UIAccessibility.isReduceMotionEnabled else { return }
            let root = Entity()
            root.position = position + [0, 0.12, 0]
            let count = big ? 26 : 12
            let bits = (0..<count).map { k in
                let a = Float(k) * 2.4
                let out: Float = (big ? 0.5 : 0.32) * (0.6 + 0.4 * Float(k % 3) / 2)
                let bit = ModelEntity(mesh: Self.burstMesh, materials: [Self.burstMaterials[k % Self.burstMaterials.count]])
                root.addChild(bit)
                return (entity: bit, way: SIMD3<Float>(cos(a) * out, (big ? 1.25 : 0.9) + 0.12 * Float(k % 4), sin(a) * out))
            }
            world.addChild(root)
            // The drop-in lands first; the burst answers it.
            bursts.append((root, bits, time + 0.3))
        }

        private func animateBursts() {
            for burst in bursts {
                let t = Float(time - burst.start)
                for (k, bit) in burst.bits.enumerated() {
                    guard t > 0 else { bit.entity.scale = .zero; continue }
                    bit.entity.position = bit.way * t - [0, 1.5 * t * t, 0]
                    bit.entity.orientation = simd_quatf(angle: t * (5 + Float(k % 5)), axis: simd_normalize([1, Float(k % 3), 0.5]))
                    bit.entity.scale = SIMD3(repeating: max(0.001, 1 - t / 1.3))
                }
                if t > 1.3 { burst.root.removeFromParent() }
            }
            bursts.removeAll { time - $0.start > 1.3 }
        }

        private func syncBoats(_ wanted: [HarborBoat], animated: Bool) {
            for boat in wanted where boats[boat.index] == nil {
                let entity = HarborModels.boat(boat.kind, seed: "boat-\(boat.index)")
                entity.position = boat.mooring
                let wake = Self.wake()
                world.addChild(wake)
                world.addChild(entity)
                var flags: [Entity] = []
                visit(entity) { child in
                    if child.name == "flag" {
                        child.addChild(Self.flag())
                        flags.append(child)
                    }
                }
                boats[boat.index] = (entity, boat, wake, flags)
                if animated { dropIn(entity, landmark: false) }
            }
            for boat in wanted {
                guard let entry = boats[boat.index] else { continue }
                boats[boat.index]?.boat = boat
                let aboard = entry.entity.findEntity(named: "crew")
                if boat.crewed, aboard == nil {
                    let fisher = HarborModels.villager(boat.index * 3 + 1)
                    fisher.name = "crew"
                    fisher.position = [0, 0.05, -0.12]
                    entry.entity.addChild(fisher)
                } else if !boat.crewed {
                    aboard?.removeFromParent()
                }
            }
            let wantedIndexes = Set(wanted.map(\.index))
            for (index, entry) in boats where !wantedIndexes.contains(index) {
                entry.entity.removeFromParent()
                entry.wake.removeFromParent()
                boats[index] = nil
            }
        }

        private static func wake() -> Entity {
            var m = IslandMesh()
            m.foam()
            m.ring(inner: 0.0, outer: 0.1, segments: 14, at: xf(0, 0, -0.2, scale: [0.9, 1, 3.2]))
            m.ring(inner: 0.11, outer: 0.135, segments: 18, at: xf(0, 0, 0.02, scale: [1.3, 1, 2.6]))
            return m.entity(name: "wake")
        }

        private func syncWalkers(_ wanted: [HarborWorker]) {
            guard !walkSpots.isEmpty else { return }
            let count = wanted.count
            defer {
                for i in walkers.indices where walkers[i].job != wanted[i] { walkers[i].take(wanted[i]) }
            }
            while walkers.count < count {
                let index = walkers.count
                let entity = HarborModels.villager(index)
                let start = walkSpots[index % walkSpots.count]
                entity.position = start
                world.addChild(entity)
                walkers.append(Walker(entity: entity, seed: UInt64(index + 1), from: start, to: start, pause: Double(index) * 0.7))
            }
            while walkers.count > count {
                walkers.removeLast().entity.removeFromParent()
            }
        }

        private func syncSharks(count: Int) {
            while sharks.count < count {
                let fin = HarborModels.sharkFin()
                world.addChild(fin)
                sharks.append(fin)
            }
            while sharks.count > count {
                sharks.removeLast().removeFromParent()
            }
        }

        private func syncGulls(count: Int) {
            while gulls.count < count {
                let gull = IslandEnvironment.gull(seed: gulls.count)
                world.addChild(gull)
                gulls.append((gull, IslandEnvironment.gullPath(gulls.count)))
            }
            while gulls.count > count {
                gulls.removeLast().entity.removeFromParent()
            }
        }

        // MARK: Reveal

        func reveal(landmark index: Int) {
            guard !revealed.contains(index), let landmark = lastState?.landmarks.first(where: { $0.index == index }) else { return }
            let id = HarborLayout.placementID(for: landmark)
            guard let entity = placed[id] else { return }
            revealed.insert(index)
            if placedItems[id] == .landmark(.raft) {
                // No drop-in for the raft: it sails out and comes back with the catch.
                raftTrip = (entity, time + 0.8)
                cameraOverride = (entity.position(relativeTo: world) + [0, -0.2, 0.6], .infinity)
                return
            }
            if entity.transform.scale.x > 0.5 {
                // A wonder's later parts rise out of what's already there.
                if landmark.part > 1 { settle(entity, from: 0.6) } else { dropIn(entity, landmark: true) }
            }
            // Aim below the landmark so it sits in the top half, clear of the reveal card. Held until dismissed.
            cameraOverride = (entity.position(relativeTo: world) + [0, -0.3, 0], .infinity)
        }

        /// SwiftUI calls this on every redraw, so it only ends a reveal, never a look at something new.
        func endReveal() {
            if cameraOverride?.until == .infinity { cameraOverride = nil }
        }

        // MARK: Animation

        private var skippedTime = 0.0
        private var skipThisFrame = false

        private func tick(dt frame: Double) {
            // The Home card is small and up for a whole workout: half the frames look the same and cost half the battery.
            if style == .card {
                skipThisFrame.toggle()
                if skipThisFrame { skippedTime = frame; return }
            }
            let dt = min(frame + skippedTime, 1.0 / 20)
            skippedTime = 0
            time += dt
            let t = Float(time)

            for (_, entry) in boats {
                animateBoat(entry)
            }
            for i in walkers.indices {
                walkers[i].step(dt: dt, spots: walkSpots, stage: landStage)
            }
            for (i, fin) in sharks.enumerated() {
                let angle = t * 0.22 + Float(i) * 2.1
                // The lane hugs the coast as the land grows, so a fin never cuts through it.
                let bin = (angle / (2 * .pi)).truncatingRemainder(dividingBy: 1) * Float(sharkLane.count)
                let k = Int(bin), n = max(sharkLane.count, 1)
                let shore = sharkLane.isEmpty ? 5.2 : simd_mix(sharkLane[k % n], sharkLane[(k + 1) % n], bin - Float(k))
                let radius = shore + 0.25 * sin(t * 0.3 + Float(i))
                fin.position = [cos(angle) * radius, 0, sin(angle) * radius]
                fin.orientation = simd_quatf(angle: -angle, axis: [0, 1, 0])
            }
            for (i, gull) in gulls.enumerated() {
                IslandEnvironment.animateGull(gull.entity, path: gull.path, time: t, index: i)
            }
            breathe(seaFoam, t: t, phase: 0)
            for (id, parts) in animated {
                for blades in parts.blades {
                    blades.orientation = simd_quatf(angle: t * 0.6, axis: [0, 0, 1])
                }
                for spinner in parts.spinners { spinner.orientation = simd_quatf(angle: t * 0.5, axis: [0, 1, 0]) }
                for smoke in parts.smoke {
                    IslandEnvironment.animatePuffs(smoke.puffs, time: t, seed: smoke.seed)
                }
                for (k, flag) in parts.flags.enumerated() {
                    flag.orientation = simd_quatf(angle: 0.25 * sin(t * 1.7 + Float(k) + Float(id.count)), axis: [0, 1, 0])
                }
                if !parts.foam.isEmpty { breathe(parts.foam, t: t, phase: Float(id.count)) }
                for fire in parts.fires { flicker(fire, t: t) }
            }

            if !bursts.isEmpty { animateBursts() }
            if let trip = raftTrip { sailRaft(trip, t: time) }

            if style == .card {
                yaw = -0.25 + 0.12 * sin(t * 0.05)
            }
            placeCamera(animated: true)
        }

        /// Flames stretch and sway out of step with each other; the light breathes with them.
        private func flicker(_ fire: Fire, t: Float) {
            let s = fire.seed
            let n = 0.5 * sin(t * 9.1 + s) + 0.3 * sin(t * 13.7 + s * 2) + 0.2 * sin(t * 23.3 + s * 3)
            if let flame = fire.flame {
                flame.scale = [1 + 0.06 * n, 1 + 0.18 * n, 1 + 0.06 * n]
                flame.orientation = simd_quatf(angle: 0.08 * sin(t * 3.1 + s), axis: [0, 0, 1])
            }
            fire.light?.light.intensity = (style == .card ? 700 : 900) * (1 + 0.25 * n)
            IslandEnvironment.animateEmbers(fire.embers, time: t, seed: s)
        }

        /// Out past the reef on a slow loop and back to the beach, once, while the reveal card is up.
        private func sailRaft(_ trip: (entity: Entity, start: Double), t: Double) {
            guard let boat = trip.entity.findEntity(named: "raft-boat") else { raftTrip = nil; return }
            let duration = 9.0
            let p = Float(min((t - trip.start) / duration, 1))
            if p >= 1 {
                boat.position = .zero
                boat.orientation = simd_quatf(angle: 0, axis: [0, 1, 0])
                raftTrip = nil
                return
            }
            // Out and back along a teardrop: away from shore (local +z), around, and home.
            let a = p * 2 * .pi
            let reach: Float = 1.3
            let x = 0.45 * sin(a)
            let z = reach * (1 - cos(a)) / 2
            let bob = 0.012 * sin(Float(t) * 2.4)
            boat.position = [x, bob, z]
            let dx = 0.45 * cos(a), dz = reach * sin(a) / 2
            boat.orientation = simd_quatf(angle: atan2(dx, dz), axis: [0, 1, 0]) * simd_quatf(angle: 0.05 * sin(Float(t) * 1.7), axis: [0, 0, 1])
        }

        /// Foam rings swell and settle like slow lapping waves.
        private func breathe(_ rings: [Entity], t: Float, phase: Float) {
            for ring in rings {
                let outer = ring.name == "foam-outer"
                let s = outer ? 1 + 0.025 * sin(t * 0.55 + phase + 1.2) : 1 + 0.008 * sin(t * 0.8 + phase)
                ring.scale = [s, 1, s]
            }
        }

        private func animateBoat(_ entry: (entity: Entity, boat: HarborBoat, wake: Entity, flags: [Entity])) {
            let entity = entry.entity, boat = entry.boat
            let t = Float(time)
            let bob = 0.012 * sin(t * 1.3 + Float(boat.index))
            let roll = 0.045 * sin(t * 0.9 + Float(boat.index) * 2)
            let pitch = 0.02 * sin(t * 0.7 + Float(boat.index))
            for (k, flag) in entry.flags.enumerated() {
                flag.orientation = simd_quatf(angle: 0.3 * sin(t * 2 + Float(k + boat.index)), axis: [0, 1, 0])
            }
            let phase = (time / HarborBoat.tripSeconds + boat.phaseOffset).truncatingRemainder(dividingBy: 1)
            guard boat.crewed, phase >= 0.5 else {
                entity.position = boat.mooring + [0, bob, 0]
                entity.orientation = simd_quatf(angle: roll, axis: [0, 0, 1]) * simd_quatf(angle: pitch, axis: [1, 0, 0])
                entry.wake.scale = .zero
                return
            }
            // At sea: out sideways from the pier, round, and home from the open water, eased at both ends.
            let raw = Float((phase - 0.5) * 2)
            let s = raw * raw * (3 - 2 * raw)
            let side: Float = boat.index % 2 == 0 ? 1 : -1
            func loop(_ s: Float) -> SIMD3<Float> {
                let reach = 2.5 * sin(s * .pi), a = s * 1.35
                return boat.mooring + [side * cos(a) * reach, 0, sin(a) * reach]
            }
            entity.position = loop(s) + [0, bob, 0]
            let way = loop(min(s + 0.01, 1)) - loop(max(s - 0.01, 0))
            // Swing out of the mooring and back into it instead of snapping round.
            let swing = min(1, min(raw, 1 - raw) * 9)
            let turn = simd_slerp(simd_quatf(angle: 0, axis: [0, 1, 0]), simd_quatf(angle: atan2(way.x, way.z), axis: [0, 1, 0]), swing)
            entity.orientation = turn * simd_quatf(angle: roll, axis: [0, 0, 1]) * simd_quatf(angle: pitch, axis: [1, 0, 0])
            // The wake only shows while under way, strongest mid-trip.
            let speed = 6 * raw * (1 - raw)
            entry.wake.position = SIMD3(entity.position.x, 0.004, entity.position.z)
            entry.wake.orientation = turn
            entry.wake.scale = SIMD3(repeating: max(0.001, min(1, speed)))
        }

        private var framed: (camp: Bool, stage: Int)?

        /// Until a shipwreck's camp is finished it's the story, with the broken village behind it. After that the
        /// camera steps back each time new land joins, so growth is something you see.
        private func frame(camp: Bool) {
            guard framed?.camp != camp || framed?.stage != landStage else { return }
            framed = (camp, landStage)
            let growth = Float(min(landStage, 12))
            switch (camp, style) {
            case (true, .card): focus = [-0.7, 0.1, 1.5]; distance = 6.0
            case (true, .full): focus = [-0.3, 0.1, 1.9]; distance = 11.5
            case (false, .card): focus = [0, 0.2, 0.3 - growth * 0.2]; distance = 8.2 + growth * 0.5
            case (false, .full): focus = [0, 0.2, 1.3 - growth * 0.1]; distance = 13 + growth * 0.8
            }
            #if DEBUG
            if let demoDistance = DemoMode.distance, style == .full { distance = demoDistance }
            #endif
        }

        private func placeCamera(animated: Bool) {
            var target = focus
            var dist = distance
            if let override = cameraOverride {
                if time < override.until {
                    target = override.target
                    dist = style == .card ? 4.6 : 6.2
                } else {
                    cameraOverride = nil
                }
            }
            var pitch: Float = style == .full ? 0.64 : 0.56
            if cameraOverride != nil { pitch = style == .card ? 0.7 : 0.9 }
            let desired = target + SIMD3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist
            let current = camera.position
            let next = animated ? current + (desired - current) * 0.06 : desired
            camera.look(at: animated ? lookTarget(toward: target) : target, from: next, relativeTo: nil)
        }

        private var currentLook: SIMD3<Float> = [0, 0.2, 0.5]
        private func lookTarget(toward target: SIMD3<Float>) -> SIMD3<Float> {
            currentLook += (target - currentLook) * 0.06
            return currentLook
        }

        @objc private func pan(_ gesture: UIPanGestureRecognizer) {
            let dx = Float(gesture.translation(in: gesture.view).x)
            gesture.setTranslation(.zero, in: gesture.view)
            yaw -= dx * 0.006
        }

        @objc private func pinch(_ gesture: UIPinchGestureRecognizer) {
            distance = min(max(distance / Float(gesture.scale), 4.5), 30)
            gesture.scale = 1
        }
    }
}

/// Built pieces, shared between the Home card and the full harbor so neither rebuilds the other's meshes.
@MainActor
private enum ModelCache {
    private static var prototypes: [String: Entity] = [:]
    private static let limit = 500

    static func entity(_ key: String, build: () -> Entity) -> Entity {
        if let prototype = prototypes[key] { return prototype.clone(recursive: true) }
        let built = build()
        if prototypes.count >= limit { prototypes.removeAll() }
        prototypes[key] = built
        return built.clone(recursive: true)
    }
}

/// A villager with a job to do, or one who strolls between spots at a gentle pace and stops to look around.
@MainActor
private struct Walker {
    let entity: Entity
    var seed: UInt64
    var from: SIMD3<Float>
    var to: SIMD3<Float>
    var progress: Float = 1
    var pause: Double
    var stride: Float = 0
    private(set) var job = HarborWorker(role: nil, stops: [], facing: nil, cargo: nil)
    private var tool: Entity?
    private var cargo: Entity?
    private var leg = 0
    private var clock: Float = 0

    init(entity: Entity, seed: UInt64, from: SIMD3<Float>, to: SIMD3<Float>, pause: Double) {
        self.entity = entity
        self.seed = seed
        self.from = from
        self.to = to
        self.pause = pause
        clock = Float(seed % 7)
    }

    mutating func take(_ job: HarborWorker) {
        // The same task somewhere new: walk there with the same tools.
        let sameTools = self.job.role == job.role && self.job.cargo == job.cargo
        self.job = job
        guard !sameTools || tool == nil && cargo == nil else { return settle() }
        tool?.removeFromParent()
        cargo?.removeFromParent()
        entity.findEntity(named: "body")?.orientation = simd_quatf(angle: 0, axis: [0, 1, 0])
        tool = switch job.role {
        case .builder: HarborModels.hammerArm()
        case .lookout: HarborModels.spyglass()
        default: nil
        }
        cargo = job.cargo.map { HarborModels.cargo($0) }
        let body = entity.findEntity(named: "body") ?? entity
        for prop in [tool, cargo] { if let prop { body.addChild(prop) } }
        cargo?.isEnabled = false
        settle()
    }

    /// Workers start at their post, so the island is busy the moment it opens.
    private mutating func settle() {
        guard let post = job.stops.first else { return }
        entity.position = post
        from = post
        to = post
        progress = 1
        leg = 0
        pause = job.stops.count > 1 ? 0.6 + Double(next() % 20) / 10 : 0
        face()
    }

    private func face() {
        guard let facing = job.facing else { return }
        entity.orientation = simd_quatf(angle: atan2(facing.x - entity.position.x, facing.y - entity.position.z), axis: [0, 1, 0])
    }

    private mutating func work(dt: Double) {
        clock += Float(dt)
        let body = entity.findEntity(named: "body")
        switch job.role {
        case .builder:
            // Four blows, then a look at the work.
            let beat = clock.truncatingRemainder(dividingBy: 3.4)
            let swing = beat < 2.4 ? abs(sin(beat / 0.6 * .pi)) : 0
            tool?.orientation = simd_quatf(angle: 0.5 - 1.5 * swing, axis: [1, 0, 0])
            body?.orientation = simd_quatf(angle: 0.1 - 0.12 * swing, axis: [1, 0, 0])
        case .lookout:
            body?.orientation = simd_quatf(angle: 0.7 * sin(clock * 0.35), axis: [0, 1, 0])
        default:
            body?.orientation = simd_quatf(angle: 0.12 * max(sin(clock * 1.4), 0), axis: [1, 0, 0])
        }
    }

    /// Meters per second. People amble; the old camp's sprinting looked wrong.
    static let speed: Float = 0.14

    mutating func step(dt: Double, spots: [SIMD3<Float>], stage: Int) {
        if job.stops.count == 1 { return work(dt: dt) }
        guard !spots.isEmpty || !job.stops.isEmpty else { return }
        if pause > 0 {
            pause -= dt
            entity.findEntity(named: "body")?.position.y = 0
            return
        }
        if progress >= 1 {
            from = entity.position
            if job.stops.count > 1 {
                // Loaded on the way there, empty-handed on the way back.
                leg = (leg + 1) % job.stops.count
                to = job.stops[leg]
                cargo?.isEnabled = leg != 0
                progress = 0
                return
            }
            to = spots[Int(next() % UInt64(spots.count))] + [Float(next() % 21) / 100 - 0.1, 0, Float(next() % 21) / 100 - 0.1]
            to.y = HarborLayout.groundHeight(x: to.x, z: to.z, stage: stage)
            // No walking on water: a stroll that would cross a cove waits for another idea.
            let dry = (1...10).allSatisfy { k in
                let p = from + (to - from) * (Float(k) / 10)
                return HarborLayout.groundHeight(x: p.x, z: p.z, stage: stage) > 0.03
            }
            if !dry { to = from }
            progress = dry ? 0 : 1
            pause = 1.5 + Double(next() % 40) / 10
            return
        }
        let length = max(simd_distance(from, to), 0.001)
        progress = min(progress + Self.speed * Float(dt) / length, 1)
        var position = from + (to - from) * progress
        position.y = HarborLayout.groundHeight(x: position.x, z: position.z, stage: stage)
        entity.position = position
        if progress >= 1, job.stops.count > 1 {
            cargo?.isEnabled = false
            pause = 1.2 + Double(next() % 20) / 10
        }
        let direction = to - from
        entity.orientation = simd_quatf(angle: atan2(direction.x, direction.z), axis: [0, 1, 0])
        stride += Float(dt) * 7
        entity.findEntity(named: "body")?.position.y = abs(sin(stride)) * 0.008
    }

    private mutating func next() -> UInt64 {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return seed >> 33
    }
}
