import Combine
import RealityKit
import SwiftUI
import UIKit

/// The 3D harbor. Everything placed comes from `HarborLayout`; this view only draws it and keeps it alive:
/// boats go out fishing, villagers stroll, gulls loop, chimneys smoke, sharks circle, and new builds drop in.
struct HarborSceneView: UIViewRepresentable {
    enum Style {
        /// Full screen: drag to turn, pinch to zoom, tap a building for its name.
        case full
        /// A preview card on Home: no gestures, a slow drift.
        case card
    }

    var state: HarborState
    var style: Style = .full
    /// When set, the camera flies to this landmark and it rises out of the ground.
    var revealLandmark: Int?
    /// Keeps the camera on the fortress, for watching a new level land.
    var watchesFortress = false
    /// Opens with every building coming down onto its plot.
    var movesIn = false
    /// When this goes up, the camera goes to the plot being built on.
    var siteVisits = 0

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
        if movesIn { context.coordinator.moveIn() }
        Self.drawn.add(view)
        return view
    }

    func updateUIView(_ view: ARView, context: Context) {
        view.accessibilityLabel = Self.accessibilitySummary(state)
        context.coordinator.watchesFortress = watchesFortress
        context.coordinator.apply(state, animated: true)
        context.coordinator.visitSite(siteVisits)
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
        if state.fortress.shown > 0 { parts.insert("\(HarborFortress.levels[state.fortress.shown - 1].name), level \(state.fortress.shown)", at: 0) }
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
        private var placedClosed: Set<String> = []
        private var animalIDs: [String] = []
        private var placedPositions: [String: SIMD3<Float>] = [:]
        private var animated: [String: Animated] = [:]
        private var boats: [Int: (entity: Entity, boat: HarborBoat, wake: Entity, flags: [Entity])] = [:]
        private var walkers: [Walker] = []
        private var sharks: [Entity] = []
        private var gulls: [(entity: Entity, path: IslandEnvironment.GullPath)] = []
        private var walkSpots: [SIMD3<Float>] = []
        private var landStage = 0
        /// Which chapter each place is, for the color of its ground.
        private var places: [Int] = []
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
        /// The camera stays on the fortress, whatever else goes up.
        var watchesFortress = false
        private var rising: Rising?
        private var fortressHeight: Float = 1
        private var dust: [(root: Entity, bits: [(entity: ModelEntity, way: SIMD3<Float>, size: Float)], start: Double)] = []
        /// When something heavy last hit the ground.
        private var struckAt = -10.0
        private var shake = SIMD3<Float>.zero
        private var deliveries: [(root: Entity, from: SIMD3<Float>, start: Double)] = []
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
                view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tap(_:))))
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
                // A bigger island changes the coast, so the sea is repainted around it.
                sea.removeFromParent()
                sea = IslandEnvironment.sea(stage: landStage)
                seaFoam = ["foam-inner", "foam-outer"].compactMap { sea.findEntity(named: $0) }
                world.addChild(sea)
                sharkLane = HarborLand.sharkLane(stage: landStage)
                sun.shadow = DirectionalLightComponent.Shadow(maximumDistance: 18 + Float(min(landStage, 12)), depthBias: 2.0)
            }
            if restyled || landChanged || newHealth != health || layout.places != places {
                places = layout.places
                // Every repair brings the ground around it back to life.
                health = newHealth
                island.removeFromParent()
                island = IslandTerrain.island(founder: founder, health: health, stage: landStage, places: places)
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
                if placed[placement.id] != nil, placedItems[placement.id] == placement.item, placedPositions[placement.id] == placement.position, placedClosed.contains(placement.id) == placement.closed {
                    continue
                }
                let isNew = placed[placement.id] == nil
                // A new fortress takes the old one's place in front of you.
                var oldFortress: Entity?
                if case .fortress = placement.item, isAnimated, !restyled { oldFortress = placed[placement.id] }
                if oldFortress == nil { placed[placement.id]?.removeFromParent() }
                let site = HarborModels.Site(seed: placement.id, position: placement.position, yaw: placement.yaw + turn(for: placement), ground: { [landStage] p in
                    let h = HarborLayout.groundHeight(x: p.x, z: p.y, stage: landStage)
                    return h > 0.001 ? h : nil
                })
                let entity = makeEntity(placement.item, project: state.currentProject, site: site)
                fit(entity, to: placement, yaw: site.yaw)
                let reopened = placedClosed.contains(placement.id) && !placement.closed
                if placement.closed {
                    board(entity)
                    placedClosed.insert(placement.id)
                } else {
                    placedClosed.remove(placement.id)
                }
                world.addChild(entity)
                placed[placement.id] = entity
                placedItems[placement.id] = placement.item
                placedPositions[placement.id] = placement.position
                animated[placement.id] = collectAnimated(entity, id: placement.id)
                if case .fortress = placement.item { fortressHeight = entity.visualBounds(relativeTo: entity).max.y * HarborLayout.fortressScale }
                if let oldFortress {
                    raise(entity, over: oldFortress)
                    continue
                }
                // The raft takes over from its frame on the sand rather than rising out of the ground.
                if isAnimated && isNew && placement.item != .landmark(.raft) {
                    dropIn(entity, landmark: {
                        switch placement.item {
                        case .landmark, .wonder: return true
                        default: return false
                        }
                    }())
                } else if isAnimated, !restyled {
                    if reopened {
                        settle(entity, from: 0.8)
                        raiseDust(at: placement.position, reach: 0.4, count: 6)
                    }
                    switch placement.item {
                    // Every point visibly nudges the thing being built.
                    case .scaffold, .raftFrame: settle(entity, from: 0.92)
                    case .keepsake, .home, .campfire, .wreckage: settle(entity, from: 0.3)
                    case .wonder: settle(entity, from: 0.6)
                    case .animal: settle(entity, from: 0.2)
                    case .wall: rise(entity)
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
            animalIDs = placed.keys.filter { $0.hasPrefix("animal-") }.sorted()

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
            print("[Harbor] people: \(state.villagers), at sea: \(state.economy.fishers), ashore: \(layout.workers.count), hauling: \(layout.workers.filter { $0.stops.count > 1 }.count), tending: \(layout.workers.filter { $0.task != nil }.count)")
            print("[Harbor] \(style) model entities: \(models), vertices: \(vertices)")
            #endif
        }

        /// Buildings stand square to the streets. Only living things, and what the sea threw up, turn as they like.
        private func turn(for placement: HarborLayout.Placement) -> Float {
            var rng = IslandRandom("place-" + placement.id)
            switch placement.item {
            case .animal: return rng.jitter(0.6)
            case .wreckage, .leanTo, .fishingSpot: return rng.jitter(0.1)
            default: return 0
            }
        }

        /// Boards across the front, and no smoke, wheels or flags until it opens again.
        private func board(_ entity: Entity) {
            let box = entity.visualBounds(relativeTo: entity)
            var idle: [Entity] = []
            visit(entity) { if ["smoke", "spin", "blades", "flag"].contains($0.name) { idle.append($0) } }
            idle.forEach { $0.name = "idle" }
            // Cold and gray, so it reads as shut from any side and any distance.
            visit(entity) { child in
                guard let model = child as? ModelEntity, var look = model.model else { return }
                look.materials = look.materials.map { material in
                    guard var surface = material as? PhysicallyBasedMaterial else { return SimpleMaterial(color: .init(white: 0.2, alpha: 1), roughness: 1, isMetallic: false) }
                    surface.baseColor.tint = UIColor(red: 0.42, green: 0.45, blue: 0.52, alpha: 1)
                    surface.emissiveIntensity = 0
                    return surface
                }
                model.model = look
            }
            entity.addChild(HarborModels.boards(width: min(max(box.extents.x, 0.3), 0.75), height: min(max(box.max.y * 0.7, 0.3), 0.5), front: box.max.z, seed: entity.name))
        }

        /// How wide a piece should stand on its plot. Nil for things that keep the size they were made.
        static func width(_ item: HarborLayout.Placement.Item) -> Float? {
            switch item {
            case .project(let kind): kind == .pier ? nil : kind == .hut ? 0.58 : 0.64
            // A better house is a bigger house, with grass left around it.
            case .home(let level, _): [0.56, 0.61, 0.66][min(max(level, 1), 3) - 1]
            case .feature: 0.64
            case .landmark(let kind): kind == .raft ? nil : 0.7
            case .wonder: 0.84
            case .branch: 0.5
            case .ruin(let kind): [.pier, .rowboat, .fishingBoat, .sailboat].contains(kind) ? nil : 0.54
            case .ruinedLandmark: 0.58
            default: nil
            }
        }

        /// Scales a building to fill its plot and centers it there, so every row lines up.
        private func fit(_ entity: Entity, to placement: HarborLayout.Placement, yaw: Float) {
            entity.position = placement.position
            entity.orientation = simd_quatf(angle: yaw, axis: [0, 1, 0])
            if case .fortress = placement.item { entity.scale = SIMD3(repeating: HarborLayout.fortressScale) }
            guard let width = Self.width(placement.item) else { return }
            let box = entity.visualBounds(relativeTo: entity)
            let widest = max(box.extents.x, box.extents.z)
            guard widest > 0.01 else { return }
            let scale = min(max(width / widest, 0.6), 1.5)
            entity.scale = SIMD3(repeating: scale)
            entity.position -= SIMD3(box.center.x, 0, box.center.z) * scale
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
                case .wall(let ring, let tier): return HarborModels.wall(ring: ring, tier: tier)
                case .plot(let half): return HarborModels.emptyPlot(half: half)
                case .wreckHull: return HarborModels.wreckHull(site)
                case .wreckage(let salvaged): return HarborModels.wreckage(site, salvaged: salvaged, founder: founder)
                case .campfire(let lit): return HarborModels.campfire(site, lit: lit)
                case .leanTo: return HarborModels.leanTo(site, founder: founder)
                case .fishingSpot: return HarborModels.fishingSpot(site, founder: founder)
                case .raftFrame(let fraction): return HarborModels.raftFrame(site, fraction: fraction)
                case .defense(let kind): return HarborModels.defense(kind, site: site)
                case .fortress(let level): return HarborModels.fortress(level: level, site: site)
                case .stockpile(let level): return HarborModels.stockpile(level: level)
                case .keepsake(let kind, let level, let look): return HarborModels.keepsake(kind, level: level, look: look, founder: founder, site: site)
                }
            }
        }

        private func islet(_ branch: HarborBranch) -> Entity {
            let root = Entity()
            let slab = LandSlab(half: [HarborLand.isletHalf, HarborLand.isletHalf])
            let shore: (Float) -> Float = { slab.edge($0) }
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

        /// A new wall waits for the fortress to land, then comes up out of the ground.
        private func rise(_ entity: Entity) {
            let final = entity.transform
            entity.transform.translation.y -= 0.6
            DispatchQueue.main.asyncAfter(deadline: .now() + (rising == nil ? 0 : 1.5)) { [weak entity] in
                guard let entity, entity.parent != nil else { return }
                entity.move(to: final, relativeTo: entity.parent, duration: 0.7, timingFunction: .easeOut)
            }
        }

        // MARK: Moving in

        /// Pieces waiting to come down onto their plots, and when each does.
        private var arrivals: [(entity: Entity, rest: Transform, at: Double, heavy: Bool, landed: Bool)] = []
        private var movedInAt: Double?

        /// The whole village comes down piece by piece, from the fortress out, while the camera draws back.
        func moveIn() {
            guard !UIAccessibility.isReduceMotionEnabled else { return }
            movedInAt = time
            for (id, entity) in placed {
                guard let item = placedItems[id] else { continue }
                let p = entity.position, out = max(abs(p.x), abs(p.z))
                let wait: Float
                var heavy = false
                switch item {
                case .wall(let ring, _): wait = HarborPlan.wall(ring: ring)
                case .project(.pier), .plot, .fortress, .wreckHull, .campfire, .leanTo, .fishingSpot: continue
                default:
                    wait = out + 0.12 * (atan2(p.x, p.z) / .pi + 1)
                    heavy = Self.width(item) != nil
                }
                arrivals.append((entity, entity.transform, time + 0.9 + Double(min(wait, 9)) * (landStage > 4 ? 0.6 : 1.0), heavy, false))
                // Tiny, not hidden: a hidden piece only loads when it's first shown, and all of them at once is a stall.
                entity.scale = entity.scale * 0.01
            }
        }

        private func animateArrivals() {
            for k in arrivals.indices {
                let s = Float(time - arrivals[k].at)
                guard s > 0 else { continue }
                var place = arrivals[k].rest
                let fall: Float = 0.32
                if s < fall {
                    let q = s / fall
                    place.translation.y += 1.3 * (1 - q * q)
                } else {
                    if !arrivals[k].landed {
                        arrivals[k].landed = true
                        if arrivals[k].heavy {
                            raiseDust(at: place.translation, reach: 0.42, count: 7)
                            if style == .full { UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.6) }
                        }
                    }
                    let after = s - fall, squash = 0.16 * exp(-7 * after) * cos(after * 20)
                    place.scale *= SIMD3(1 + squash * 0.5, 1 - squash, 1 + squash * 0.5)
                }
                arrivals[k].entity.transform = s > 1.2 ? arrivals[k].rest : place
            }
            arrivals.removeAll { time - $0.at > 1.2 }
        }

        // MARK: The fortress

        /// The old fortress shakes itself to pieces and the new one slams down in its place.
        private struct Rising {
            let old: Entity
            let new: Entity
            let oldRest: Transform
            let newRest: Transform
            let oldHeight: Float
            let start: Double
            var puffs = 0
            var landed = false

            static let falls: Float = 1.05
            static let lands: Float = 1.35
            static let settled: Float = 2.7
        }

        private func raise(_ new: Entity, over old: Entity) {
            if let rising {
                rising.old.removeFromParent()
                rising.new.removeFromParent()
            }
            rising = nil
            guard !UIAccessibility.isReduceMotionEnabled else {
                old.removeFromParent()
                return settle(new, from: 0.85)
            }
            rising = Rising(old: old, new: new, oldRest: old.transform, newRest: new.transform,
                            oldHeight: old.visualBounds(relativeTo: old.parent).extents.y, start: time)
            new.isEnabled = false
        }

        private func animateRising() {
            guard var now = rising else { return }
            defer { rising = now.landed && Float(time - now.start) > Rising.settled ? nil : now }
            let t = Float(time - now.start)
            if t < Rising.falls {
                // Shaking harder and harder as it goes down into its own dust.
                let p = t / Rising.falls, down = p * p
                now.old.position = now.oldRest.translation + [0.02 * p * sin(t * 71), -down * now.oldHeight * 0.95, 0.02 * p * cos(t * 59)]
                now.old.orientation = now.oldRest.rotation * simd_quatf(angle: 0.05 * p * sin(t * 37), axis: [0, 0, 1])
                if now.puffs < 3, t > Float(now.puffs) * 0.3 {
                    raiseDust(at: now.oldRest.translation, reach: 0.55 + 0.1 * Float(now.puffs), count: 14)
                    now.puffs += 1
                }
                return
            }
            now.old.removeFromParent()
            now.new.isEnabled = true
            var place = now.newRest
            if t < Rising.lands {
                let q = (t - Rising.falls) / (Rising.lands - Rising.falls)
                place.translation.y += 3.2 * (1 - q * q)
                place.scale = now.newRest.scale * SIMD3(0.96, 1.08, 0.96)
            } else {
                if !now.landed {
                    now.landed = true
                    struckAt = time
                    raiseDust(at: now.newRest.translation, reach: 1.15, count: 30)
                    burst(at: now.newRest.translation + [0, 0.5, 0], big: true)
                    if style == .full { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
                }
                // It squashes as it hits and springs back up.
                let s = t - Rising.lands
                let squash = 0.2 * exp(-4.5 * s) * cos(s * 17)
                place.scale = now.newRest.scale * SIMD3(1 + squash * 0.5, 1 - squash, 1 + squash * 0.5)
                if t > Rising.settled { place = now.newRest }
            }
            now.new.transform = place
        }

        private static let dustMesh = MeshResource.generateSphere(radius: 1)
        private static let dustMaterials: [PhysicallyBasedMaterial] = [SIMD3<Float>(0.93, 0.87, 0.75), [0.86, 0.79, 0.66]].map {
            var m = PhysicallyBasedMaterial()
            m.baseColor = .init(tint: UIColor(red: CGFloat($0.x), green: CGFloat($0.y), blue: CGFloat($0.z), alpha: 1))
            m.roughness = .init(floatLiteral: 1)
            return m
        }

        /// A ring of dust rolling out along the ground.
        private func raiseDust(at position: SIMD3<Float>, reach: Float, count: Int) {
            let root = Entity()
            root.position = position
            let bits = (0..<count).map { k in
                let a = Float(k) / Float(count) * 2 * .pi + Float(k % 3) * 0.2
                let out = reach * (0.75 + 0.25 * Float(k * 5 % 7) / 6)
                let bit = ModelEntity(mesh: Self.dustMesh, materials: [Self.dustMaterials[k % 2]])
                bit.scale = .zero
                root.addChild(bit)
                return (entity: bit, way: SIMD3<Float>(cos(a) * out, 0.1 + 0.16 * Float(k % 4) / 3, sin(a) * out), size: 0.07 + 0.05 * Float(k * 3 % 5) / 4)
            }
            world.addChild(root)
            dust.append((root, bits, time))
        }

        private func animateDust() {
            let life = 1.1
            for cloud in dust {
                let p = Float(min((time - cloud.start) / life, 1)), out = 1 - (1 - p) * (1 - p)
                for bit in cloud.bits {
                    bit.entity.position = SIMD3(bit.way.x * (0.45 + 0.55 * out), bit.way.y * out, bit.way.z * (0.45 + 0.55 * out))
                    bit.entity.scale = SIMD3(repeating: max(0.0001, bit.size * min(p * 6, 1) * (1 - p * p)))
                }
                if p >= 1 { cloud.root.removeFromParent() }
            }
            dust.removeAll { time - $0.start >= life }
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

        private var siteVisits = 0

        /// Something was picked to build: here's where it's going.
        func visitSite(_ count: Int) {
            guard count > siteVisits else { return }
            siteVisits = count
            guard cameraOverride?.until != .infinity, let site = placed.first(where: { $0.key.hasPrefix("scaffold-") })?.value else { return }
            // The panel covers the lower half, so aim in front of the plot to lift it clear.
            let front = SIMD3<Float>(sin(yaw), 0, cos(yaw)) * 0.9
            cameraOverride = (site.position(relativeTo: world) + [0, 0.1, 0] + front, time + 3.5)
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

        /// What a hauler just set down pops up over the spot, so the village's trade can be seen arriving.
        private func deliver(_ goods: HarborGoods, at position: SIMD3<Float>) {
            guard !UIAccessibility.isReduceMotionEnabled, deliveries.count < 6 else { return }
            let root = Entity()
            root.position = position + [0, 0.3, 0]
            let load = ModelCache.entity("cargo-\(goods)") { HarborModels.cargo(goods) }
            load.position -= [0, 0.15, 0.1]
            root.addChild(load)
            root.scale = SIMD3(repeating: 0.001)
            world.addChild(root)
            deliveries.append((root, root.position, time))
        }

        private func animateDeliveries() {
            for delivery in deliveries {
                let t = Float(time - delivery.start) / 1.4
                delivery.root.position = delivery.from + [0, 0.35 * t, 0]
                delivery.root.orientation = simd_quatf(angle: t * 4, axis: [0, 1, 0])
                delivery.root.scale = SIMD3(repeating: max(0.001, 1.6 * min(t * 6, 1) * min((1 - t) * 3, 1)))
                if t >= 1 { delivery.root.removeFromParent() }
            }
            deliveries.removeAll { time - $0.start >= 1.4 }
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
                    fisher.scale = SIMD3(repeating: 0.8)
                    // Both hands on the oars.
                    for arm in ["arm-l", "arm-r"] { fisher.findEntity(named: arm)?.orientation = simd_quatf(angle: -1.1, axis: [1, 0, 0]) }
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
            // A grown-up can't take a child's place: whoever's turn it is comes in fresh.
            for i in walkers.indices where i < count && walkers[i].job.isChild != wanted[i].isChild {
                let old = walkers[i].entity, entity = HarborModels.villager(i, child: wanted[i].isChild)
                entity.position = old.position
                old.removeFromParent()
                world.addChild(entity)
                walkers[i] = Walker(entity: entity, seed: UInt64(i + 1), from: entity.position, to: entity.position, pause: Double(i) * 0.2)
            }
            while walkers.count < count {
                let index = walkers.count
                let entity = HarborModels.villager(index, child: wanted[index].isChild)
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
            moveTag()
            #if DEBUG
            if let demoTap = DemoMode.tap, style == .full, time > 9, !demoTapped, let view {
                demoTapped = true
                showName(at: CGPoint(x: demoTap.x * view.bounds.width, y: demoTap.y * view.bounds.height))
            }
            if DemoMode.tapsVillager, style == .full, time > 12, !demoTapped, let view, let walker = walkers.first(where: { $0.job.cargo != nil }) ?? walkers.first,
               let at = view.project(walker.entity.position + [0, 0.15, 0]) {
                demoTapped = true
                showName(at: at)
            }
            #endif
            let t = Float(time)

            for (_, entry) in boats {
                animateBoat(entry)
            }
            for i in walkers.indices {
                walkers[i].step(dt: dt, spots: walkSpots, stage: landStage)
                if let goods = walkers[i].delivered {
                    walkers[i].delivered = nil
                    deliver(goods, at: walkers[i].entity.position)
                }
            }
            animateDeliveries()
            for (i, fin) in sharks.enumerated() {
                // Each shark prowls its own stretch of the front bay, where it can be seen.
                let lane = Float(i), phase = t * 0.28 + lane * 2.1
                let middle: Float = .pi / 2 + [-0.22, 0.22, 0][i % 3]
                let angle = middle + 0.07 * sin(phase)
                // The lane hugs the coast as the land grows, so a fin never cuts through it.
                let bin = (angle / (2 * .pi)).truncatingRemainder(dividingBy: 1) * Float(sharkLane.count)
                let k = Int(bin), n = max(sharkLane.count, 1)
                let shore = sharkLane.isEmpty ? 5.2 : simd_mix(sharkLane[k % n], sharkLane[(k + 1) % n], bin - Float(k))
                let base = shore + [-0.25, -0.25, -0.3][i % 3]
                let radius = base + 0.18 * cos(phase)
                let here = SIMD3<Float>(cos(angle) * radius, 0, sin(angle) * radius)
                let ahead = angle + 0.07 * 0.05 * cos(phase), out = base + 0.18 * cos(phase + 0.05)
                let way = SIMD3<Float>(cos(ahead) * out, 0, sin(ahead) * out) - here
                fin.position = here + [0, 0.015 * sin(t * 1.6 + lane), 0]
                if simd_length(way) > 1e-5 { fin.orientation = simd_quatf(angle: atan2(way.x, way.z), axis: [0, 1, 0]) }
            }
            // The animals look about and hop in their own time.
            for (n, id) in animalIDs.enumerated() {
                guard let animal = placed[id] else { continue }
                let seed = Float(n) * 1.7
                animal.orientation = simd_quatf(angle: 0.6 * sin(t * 0.5 + seed), axis: [0, 1, 0])
                guard let body = animal.children.first else { continue }
                let beat = (t + seed).truncatingRemainder(dividingBy: 4.5 + Float(n % 3))
                let hop: Float = beat < 1 ? abs(sin(beat * 2 * .pi)) : 0
                body.position.y = 0.05 * hop
                body.orientation = simd_quatf(angle: 0.06 * sin(t * 2.2 + seed), axis: [0, 0, 1])
            }
            if let dragon = placed["defense-\(HarborDefenses.Kind.seaDragon.rawValue)"] {
                dragon.orientation = simd_quatf(angle: 0.35 * sin(t * 0.3), axis: [0, 1, 0]) * simd_quatf(angle: 0.04 * sin(t * 1.1), axis: [0, 0, 1])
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
            if !dust.isEmpty { animateDust() }
            if rising != nil { animateRising() }
            if !arrivals.isEmpty { animateArrivals() }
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
            case (true, .card): focus = [-1.3, 0.1, 3.3]; distance = 6.0
            case (true, .full): focus = [-0.8, 0.1, 3.3]; distance = 11.5
            case (false, .card): focus = [0, 0.2, 1.0 + growth * 0.08]; distance = 9.6 + growth * 1.0
            // Leans toward the front beach, so the pier, the boats and the animals are in view.
            case (false, .full): focus = [0, 0.2, 2.0 + growth * 0.22]; distance = 17.5 + growth * 1.55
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
            var turn = yaw
            if let movedInAt {
                // Starts close on the empty square and draws back as the rings fill.
                let t = Float(min((time - movedInAt) / 7, 1)), eased = t * t * (3 - 2 * t)
                dist *= 0.62 + 0.38 * eased
                turn -= 0.5 * (1 - eased)
                if t >= 1 { self.movedInAt = nil }
            }
            if watchesFortress {
                // Low and close, so it towers, with the lower half left free for the card. Taller ones get more room.
                let spot = HarborLayout.fortressSpot
                target = [spot.x, 0.2, spot.y]
                dist = 4.5 + 1.7 * fortressHeight
                pitch = 0.4
                turn = -0.22 + 0.1 * sin(Float(time) * 0.3)
            }
            let desired = target + SIMD3(sin(turn) * cos(pitch), sin(pitch), cos(turn) * cos(pitch)) * dist
            let current = camera.position - shake
            let since = Float(time - struckAt)
            shake = since < 0.7 ? SIMD3(sin(since * 83), cos(since * 97), sin(since * 61)) * 0.09 * exp(-7 * since) : .zero
            let next = animated ? current + (desired - current) * 0.06 : desired
            camera.look(at: animated ? lookTarget(toward: target) : target, from: next + shake, relativeTo: nil)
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

        // MARK: Names

        private var tag: (view: UIView, entity: Entity, top: SIMD3<Float>, until: Double)?
        #if DEBUG
        private var demoTapped = false
        #endif

        @objc private func tap(_ gesture: UITapGestureRecognizer) {
            guard rising == nil, movedInAt == nil, !watchesFortress else { return }
            showName(at: gesture.location(in: gesture.view))
        }

        /// The building under the finger gives a little hop and says what it is. A tap on open ground puts the name away.
        private func showName(at point: CGPoint) {
            tag?.view.removeFromSuperview()
            tag = nil
            guard let view, let state = lastState, let layout = lastLayout, let ray = view.ray(through: point) else { return }
            var nearest: (label: HarborLabel, entity: Entity, box: BoundingBox, reach: Float)?
            func consider(_ entity: Entity?, _ label: HarborLabel?) {
                guard let entity, let label else { return }
                // The model alone: smoke drifting off a chimney isn't part of the house.
                let body = entity.children.first { $0.name.hasSuffix("-mesh") } ?? entity
                let box = body.visualBounds(relativeTo: entity)
                let from = entity.convert(position: ray.origin, from: nil), to = entity.convert(position: ray.origin + ray.direction, from: nil)
                guard let reach = Self.reach(of: box, from: from, along: to - from), reach < nearest?.reach ?? .infinity else { return }
                nearest = (label, entity, box, reach)
            }
            for placement in layout.placements { if let label = state.label(for: placement) { consider(placed[placement.id], label) } }
            for (index, entry) in boats { consider(entry.entity, state.label(forBoat: index)) }
            for fin in sharks { consider(fin, HarborLabel(title: "A shark", detail: "Meet this week's goal to drive it off.")) }
            // People are small, so a finger near one finds them before the house behind.
            let person = walkers.indices.compactMap { i -> (index: Int, gap: CGFloat)? in
                let feet = walkers[i].entity.position
                guard let at = view.project(feet + [0, 0.15, 0]) else { return nil }
                let gap = hypot(at.x - point.x, at.y - point.y)
                return gap < 18 ? (i, gap) : nil
            }.min { $0.gap < $1.gap }
            if let person {
                let walker = walkers[person.index]
                nearest = (state.label(forWorker: person.index, walker.job), walker.entity, walker.entity.visualBounds(relativeTo: walker.entity), 0)
            }
            guard let hit = nearest else { return }
            UISelectionFeedbackGenerator().selectionChanged()
            if person == nil, !sharks.contains(where: { $0 === hit.entity }) { settle(hit.entity, from: 0.93) }
            let host = UIHostingController(rootView: HarborNameTag(label: hit.label))
            host.view.backgroundColor = .clear
            host.view.isUserInteractionEnabled = false
            host.view.frame.size = host.sizeThatFits(in: CGSize(width: min(view.bounds.width - 32, 300), height: 200))
            view.addSubview(host.view)
            UIAccessibility.post(notification: .announcement, argument: [hit.label.title, hit.label.detail].compactMap { $0 }.joined(separator: ". "))
            tag = (host.view, hit.entity, [hit.box.center.x, hit.box.max.y, hit.box.center.z], time + 3.5)
            moveTag()
        }

        /// Keeps the name over its building while the camera moves, and inside the screen.
        private func moveTag() {
            guard let tag, let view else { return }
            guard time < tag.until, tag.entity.parent != nil, let point = view.project(tag.entity.convert(position: tag.top, to: nil)) else {
                tag.view.removeFromSuperview()
                self.tag = nil
                return
            }
            let half = tag.view.bounds.size.width / 2 + 12, tall = tag.view.bounds.size.height
            tag.view.center = CGPoint(
                x: min(max(point.x, half), max(view.bounds.width - half, half)),
                y: max(point.y - tall / 2 - 4, view.safeAreaInsets.top + 64 + tall / 2)
            )
            tag.view.alpha = CGFloat(min((tag.until - time) / 0.25, 1))
        }

        /// How far along the ray the box starts, in steps of the ray's own length. Nil when it misses.
        nonisolated static func reach(of box: BoundingBox, from origin: SIMD3<Float>, along way: SIMD3<Float>) -> Float? {
            var near: Float = 0, far = Float.infinity
            for axis in 0..<3 {
                guard abs(way[axis]) > 1e-6 else {
                    if origin[axis] < box.min[axis] || origin[axis] > box.max[axis] { return nil }
                    continue
                }
                let a = (box.min[axis] - origin[axis]) / way[axis], b = (box.max[axis] - origin[axis]) / way[axis]
                near = max(near, min(a, b))
                far = min(far, max(a, b))
            }
            return near <= far ? near : nil
        }
    }
}

private struct HarborNameTag: View {
    let label: HarborLabel

    var body: some View {
        VStack(spacing: 2) {
            Text(label.title).font(Logbook.heading(17)).foregroundStyle(Logbook.ink)
            if let detail = label.detail { Text(detail).font(Logbook.text(14)).foregroundStyle(Logbook.inkSoft) }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .islandChip(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
        .padding(10)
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
    private(set) var job = HarborWorker(role: nil, stops: [], facing: nil, cargo: nil)
    private var tool: Entity?
    private var cargo: Entity?
    /// Set down this frame, for the scene to celebrate.
    var delivered: HarborGoods?
    private var leg = 0
    private var clock: Float = 0
    /// How far through a pair of steps, in radians. It goes by the ground covered, so feet don't slide.
    private var stride: Float = 0
    /// 1 at full pace, 0 standing: legs and arms ease in and out of the walk.
    private var pace: Float = 0
    private var heading: Float = 0
    private let body: Entity
    private let legs: [Entity]
    private let arms: [Entity]
    private let size: Float

    /// A pair of steps covers this much ground for someone full grown.
    private static let pairOfSteps: Float = 0.15
    /// Meters per second. People amble; the old camp's sprinting looked wrong.
    private static let speed: Float = 0.17

    init(entity: Entity, seed: UInt64, from: SIMD3<Float>, to: SIMD3<Float>, pause: Double) {
        self.entity = entity
        self.seed = seed
        self.from = from
        self.to = to
        self.pause = pause
        body = entity.findEntity(named: "body") ?? entity
        legs = ["leg-l", "leg-r"].compactMap { entity.findEntity(named: $0) }
        arms = ["arm-l", "arm-r"].compactMap { entity.findEntity(named: $0) }
        size = body.scale.x
        clock = Float(seed % 7) * 1.3
        stride = Float(seed % 5)
        heading = Float(seed % 6)
    }

    mutating func take(_ job: HarborWorker) {
        // The same task somewhere new: walk there with the same tools.
        let sameTools = self.job.role == job.role && self.job.cargo == job.cargo && self.job.task == job.task
        self.job = job
        guard !sameTools || tool == nil && cargo == nil else { return settle() }
        tool?.removeFromParent()
        cargo?.removeFromParent()
        tool = switch (job.role, job.task) {
        case (.builder, _): HarborModels.hammer()
        case (.lookout, _), (_, .watch): HarborModels.spyglass()
        case (_, .dig): HarborModels.hoe()
        case (_, .sweep): HarborModels.broom()
        default: nil
        }
        cargo = job.cargo.map { HarborModels.cargo($0) }
        if let tool { (arms.last ?? body).addChild(tool) }
        if let cargo { body.addChild(cargo) }
        cargo?.isEnabled = false
        settle()
    }

    /// Workers start at their post, so the island is busy the moment it opens. Haulers start partway along.
    private mutating func settle() {
        lean(0)
        guard let post = job.stops.first else { return }
        leg = 0
        from = post
        to = post
        progress = 1
        pause = 0
        entity.position = post
        if job.stops.count > 1 {
            to = job.stops[1]
            leg = 1
            progress = Float(next() % 80) / 100
            entity.position = from + (to - from) * progress
            cargo?.isEnabled = true
            heading = atan2(to.x - from.x, to.z - from.z)
        } else if let facing = job.facing {
            heading = atan2(facing.x - post.x, facing.y - post.z)
        }
        entity.orientation = simd_quatf(angle: heading, axis: [0, 1, 0])
    }

    // MARK: Limbs

    private static func swing(_ angle: Float) -> simd_quatf { simd_quatf(angle: angle, axis: [1, 0, 0]) }

    /// Negative swings an arm or a leg forward.
    private func arm(_ side: Int, _ forward: Float, out: Float = 0) {
        guard side < arms.count else { return }
        arms[side].orientation = simd_quatf(angle: side == 0 ? -out : out, axis: [0, 0, 1]) * Self.swing(-forward)
    }

    private func lean(_ angle: Float, turn: Float = 0) {
        body.orientation = simd_quatf(angle: turn, axis: [0, 1, 0]) * Self.swing(angle)
    }

    private var isCarrying: Bool { cargo?.isEnabled == true }

    /// Legs scissor and arms swing against them. With `pace` at 0 everyone just stands.
    private func pose() {
        let s = sin(stride) * pace
        if legs.count == 2 {
            legs[0].orientation = Self.swing(-0.62 * s)
            legs[1].orientation = Self.swing(0.62 * s)
        }
        if isCarrying {
            arm(0, 1.15)
            arm(1, 1.15)
        } else {
            arm(0, -0.55 * s, out: 0.06)
            arm(1, 0.55 * s, out: 0.06)
        }
        // Highest as the legs pass each other, lowest at full stretch.
        body.position.y = size * (0.006 * abs(cos(stride)) - 0.006) * pace
        lean((isCarrying ? -0.06 : 0.05) * pace, turn: 0.07 * s)
    }

    // MARK: Standing

    private mutating func work(dt: Double) {
        clock += Float(dt)
        switch (job.role, job.task) {
        case (.builder, _):
            // Four blows, then a look at the work.
            let beat = clock.truncatingRemainder(dividingBy: 3.4)
            let lift = beat < 2.4 ? abs(sin(beat / 0.6 * .pi)) : 0
            arm(1, 0.7 + 1.7 * lift)
            arm(0, 0.35)
            lean(0.14 - 0.16 * lift)
        case (.lookout, _), (_, .watch):
            arm(1, 2.0)
            arm(0, 0.1, out: 0.35)
            lean(0, turn: 0.8 * sin(clock * 0.35))
        case (_, .dig):
            let lift = max(sin(clock * 2.6), 0)
            arm(1, 0.6 + 1.3 * lift)
            arm(0, 0.7 + 1.1 * lift)
            lean(0.3 - 0.25 * lift)
        case (_, .sweep):
            let s = sin(clock * 2.8)
            arm(1, 0.75 + 0.3 * s)
            arm(0, 0.75 - 0.3 * s)
            lean(0.14, turn: 0.35 * s)
        case (_, .cheer):
            // Hands up and a hop, then a rest.
            let beat = clock.truncatingRemainder(dividingBy: 5)
            let up: Float = beat < 2.2 ? min(beat * 4, 1) * min((2.2 - beat) * 4, 1) : 0
            arm(0, 0.1 + 2.5 * up, out: 0.1 + 0.35 * up + 0.15 * sin(clock * 11) * up)
            arm(1, 0.1 + 2.5 * up, out: 0.1 + 0.35 * up - 0.15 * sin(clock * 11) * up)
            body.position.y = 0.022 * abs(sin(clock * 6)) * up
            lean(0, turn: 0.1 * sin(clock * 0.8))
        default:
            let reach = max(sin(clock * 1.4), 0)
            arm(0, 0.5 + 0.7 * reach)
            arm(1, 0.5 + 0.7 * reach)
            lean(0.14 * reach)
        }
    }

    /// Between walks: a look round, and now and then a wave.
    private mutating func rest(dt: Double) {
        clock += Float(dt)
        pace = max(pace - Float(dt) * 5, 0)
        pose()
        guard pace == 0, !isCarrying else { return }
        lean(0.015 * sin(clock * 1.8), turn: 0.45 * sin(clock * 0.9))
        let beat = clock.truncatingRemainder(dividingBy: 9)
        if beat < 1.8 {
            let up = min(beat * 4, 1) * min((1.8 - beat) * 4, 1)
            arm(1, 2.7 * up, out: 0.1 + (0.25 + 0.3 * sin(clock * 10)) * up)
        }
    }

    // MARK: Walking

    mutating func step(dt: Double, spots: [SIMD3<Float>], stage: Int) {
        if job.stops.count == 1 { return work(dt: dt) }
        guard !spots.isEmpty || !job.stops.isEmpty else { return }
        if pause > 0 {
            pause -= dt
            return rest(dt: dt)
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
            // No walking on water or through walls: they look for somewhere the streets lead straight to.
            var dry = false
            for _ in 0..<12 where !dry {
                to = spots[Int(next() % UInt64(spots.count))] + [Float(next() % 11) / 100 - 0.05, 0, Float(next() % 11) / 100 - 0.05]
                dry = simd_distance(from, to) > 0.2 && !HarborLayout.crossesFortress([from.x, from.z], [to.x, to.z]) && (1...16).allSatisfy { k in
                    let p = from + (to - from) * (Float(k) / 16)
                    return HarborPlan.isStreet([p.x, p.z], stage: stage) && HarborLayout.groundHeight(x: p.x, z: p.z, stage: stage) > 0.03
                }
            }
            to.y = HarborLayout.groundHeight(x: to.x, z: to.z, stage: stage)
            if !dry { to = from }
            progress = dry ? 0 : 1
            // Children hardly stop.
            pause = (job.isChild ? 0.3 : 1.5) + Double(next() % 40) / (job.isChild ? 25 : 10)
            return
        }
        let direction = to - from, length = max(simd_length(direction), 0.001)
        // Turn on the spot first if it's a long way round, then walk.
        let wanted = atan2(direction.x, direction.z)
        var turn = (wanted - heading).truncatingRemainder(dividingBy: 2 * .pi)
        if turn > .pi { turn -= 2 * .pi } else if turn < -.pi { turn += 2 * .pi }
        let most = Float(dt) * 6
        heading += min(max(turn, -most), most)
        entity.orientation = simd_quatf(angle: heading, axis: [0, 1, 0])
        let going: Float = abs(turn) > 0.9 ? 0 : 1
        pace += min(max(going - pace, -Float(dt) * 5), Float(dt) * 5)

        let moved = Self.speed * (job.isChild ? 1.7 : isCarrying ? 0.85 : 1) * pace * Float(dt)
        progress = min(progress + moved / length, 1)
        var position = from + direction * progress
        position.y = HarborLayout.groundHeight(x: position.x, z: position.z, stage: stage)
        entity.position = position
        stride += moved / (Self.pairOfSteps * size) * 2 * .pi
        if stride > 200 * .pi { stride -= 200 * .pi }
        pose()
        if progress >= 1, job.stops.count > 1 {
            if isCarrying, leg == job.stops.count - 1 { delivered = job.cargo }
            cargo?.isEnabled = false
            pause = 1.2 + Double(next() % 20) / 10
        }
    }

    private mutating func next() -> UInt64 {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return seed >> 33
    }
}
