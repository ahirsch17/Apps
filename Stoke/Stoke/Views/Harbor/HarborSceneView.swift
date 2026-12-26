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
        var parts = ["Harbor with \(state.completedProjects.count) builds", "\(state.landmarks.count) landmarks", "\(state.boats) boats", "\(state.villagers) villagers"]
        if !state.defenses.built.isEmpty { parts.append(state.defenses.built.map(\.name).joined(separator: ", ")) }
        if state.sharks > 0 { parts.append("\(state.sharks) sharks circling") }
        return parts.joined(separator: ", ")
    }

    /// Living bits of one placed piece, found once when it's built.
    private struct Animated {
        var smoke: [(puffs: [ModelEntity], seed: Float)] = []
        var blades: [Entity] = []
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
        private var animated: [String: Animated] = [:]
        private var boats: [Int: (entity: Entity, boat: HarborBoat, wake: Entity, flags: [Entity])] = [:]
        private var walkers: [Walker] = []
        private var sharks: [Entity] = []
        private var gulls: [(entity: Entity, path: IslandEnvironment.GullPath)] = []
        private var walkSpots: [SIMD3<Float>] = []
        private var mounds: [SIMD2<Float>] = []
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
        /// The island has no path or lanterns yet: a shipwreck's first week.
        private var wildIsland = false

        private var yaw: Float = -0.25
        private var distance: Float = 8.2
        private var focus: SIMD3<Float> = [0, 0.2, 0.5]
        private var cameraOverride: (target: SIMD3<Float>, until: Double)?

        /// Most chimneys that get animated smoke; past this the harbor is busy enough.
        private static let maxSmokingChimneys = 28

        init(style: Style) {
            self.style = style
        }

        func attach(to view: ARView) {
            self.view = view
            view.scene.addAnchor(anchor)
            anchor.addChild(world)
            let sea = IslandEnvironment.sea()
            world.addChild(sea)
            seaFoam = ["foam-inner", "foam-outer"].compactMap { sea.findEntity(named: $0) }
            world.addChild(island)
            anchor.addChild(IslandEnvironment.sun())

            camera.camera.fieldOfViewInDegrees = style == .card ? 34 : 40
            // Portrait full screen is narrow; start far enough out that the islets and moorings are in frame.
            distance = style == .card ? 7.4 : 11.5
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
            frameCamp(state.isCampStage)
            mounds = layout.placements.compactMap { $0.item == .mound ? SIMD2($0.position.x, $0.position.z) : nil }
            if layout.founder != founder || !built || state.isCampStage != wildIsland {
                // A new founder restyles the whole island, so every piece is rebuilt in its look.
                built = true
                founder = layout.founder
                wildIsland = state.isCampStage
                island.removeFromParent()
                island = HarborModels.island(founder: founder, settled: !wildIsland)
                world.addChild(island)
                placed.values.forEach { $0.removeFromParent() }
                placed = [:]
                placedItems = [:]
                animated = [:]
            }

            var wanted = Set<String>()
            for placement in layout.placements {
                wanted.insert(placement.id)
                // Positions are fixed per id, so an unchanged item is left alone (and any drop-in keeps playing).
                if placed[placement.id] != nil, placedItems[placement.id] == placement.item {
                    continue
                }
                let isNew = placed[placement.id] == nil
                placed[placement.id]?.removeFromParent()
                let (yawJitter, scale) = jitter(for: placement)
                let site = HarborModels.Site(seed: placement.id, position: placement.position, yaw: placement.yaw + yawJitter, ground: { [mounds] p in
                    Self.groundHeight(p, mounds: mounds)
                })
                let entity = makeEntity(placement.item, project: state.currentProject, site: site)
                entity.position = placement.position
                entity.orientation = simd_quatf(angle: site.yaw, axis: [0, 1, 0])
                entity.scale = SIMD3(repeating: scale)
                world.addChild(entity)
                placed[placement.id] = entity
                placedItems[placement.id] = placement.item
                animated[placement.id] = collectAnimated(entity, id: placement.id)
                // The raft takes over from its frame on the sand rather than rising out of the ground.
                if isAnimated && isNew && placement.item != .landmark(.raft) {
                    dropIn(entity, landmark: { if case .landmark = placement.item { return true } else { return false } }())
                }
            }
            for (id, entity) in placed where !wanted.contains(id) {
                entity.removeFromParent()
                placed[id] = nil
                placedItems[id] = nil
                animated[id] = nil
            }

            syncBoats(layout.boats, animated: isAnimated)
            syncWalkers(count: layout.villagers)
            syncSharks(count: layout.sharks)
            syncGulls(count: state.isCampStage ? 1 : min(2 + state.completedProjects.count / 5, 6))

            if isAnimated, style == .full, lastLandmarkCount >= 0, state.landmarks.count > lastLandmarkCount, let newest = state.landmarks.last {
                revealed.insert(newest.index)
                if let entity = placed["landmark-\(newest.index)"] {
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
            case .branch: return (rng.jitter(0.12), rng.range(0.95, 1.04))
            case .crate: return (rng.jitter(0.35), rng.range(0.9, 1.05))
            case .mound: return (rng.range(0, 2 * .pi), 1)
            case .scaffold, .islet, .wreckHull, .campfire, .raftFrame, .defense: return (0, 1)
            case .wreckage, .leanTo, .fishingSpot: return (rng.jitter(0.1), rng.range(0.96, 1.04))
            }
        }

        /// Land height for yard props: the island, the islets and any overflow mounds.
        private static func groundHeight(_ p: SIMD2<Float>, mounds: [SIMD2<Float>]) -> Float? {
            var h = max(IslandTerrain.mainHeight(p.x, p.y) ?? 0, HarborLayout.groundHeight(x: p.x, z: p.y))
            let r = HarborLayout.moundRadius
            for center in mounds {
                let d = simd_distance(center, p)
                guard d < r else { continue }
                let sand = -0.1 + 0.22 * max(0, 1 - (d * d) / (r * r)).squareRoot()
                let gr = r * 0.78
                let grass = d < gr ? (HarborLayout.moundTop - 0.22) + 0.22 * max(0, 1 - (d * d) / (gr * gr)).squareRoot() : -1
                h = max(h, sand, grass)
            }
            return h > 0.01 ? h : nil
        }

        private func makeEntity(_ item: HarborLayout.Placement.Item, project: HarborProject, site: HarborModels.Site) -> Entity {
            let key = "\(site.seed)|\(item)|\(founder?.rawValue ?? "-")|\(site.position)|\(site.yaw)"
            return ModelCache.entity(key) {
                switch item {
                case .project(let kind): return HarborModels.project(kind, founder: founder, site: site)
                case .landmark(let kind): return HarborModels.landmark(kind, site: site, founder: founder)
                case .scaffold(let kind, let fraction): return HarborModels.scaffold(kind, fraction: fraction, totalPlanks: project.planks, site: site)
                case .crate: return HarborModels.crate(seed: site.seed)
                case .branch(let branch, let tier): return HarborModels.branchBuild(branch, tier: tier, site: site)
                case .islet(let branch): return islet(branch)
                case .mound: return mound(site)
                case .wreckHull: return HarborModels.wreckHull(site)
                case .wreckage(let salvaged): return HarborModels.wreckage(site, salvaged: salvaged, founder: founder)
                case .campfire(let lit): return HarborModels.campfire(site, lit: lit)
                case .leanTo: return HarborModels.leanTo(site, founder: founder)
                case .fishingSpot: return HarborModels.fishingSpot(site, founder: founder)
                case .raftFrame(let fraction): return HarborModels.raftFrame(site, fraction: fraction)
                case .defense(let kind): return HarborModels.defense(kind, site: site)
                }
            }
        }

        private func islet(_ branch: HarborBranch) -> Entity {
            let root = Entity()
            let caps = IslandTerrain.isletCaps(branch)
            let shore: (Float) -> Float = { IslandTerrain.shoreRadius($0, cap: caps.sand) }
            root.addChild(IslandEnvironment.shallowsDisc(shore: shore, reach: 0.35))
            root.addChild(IslandEnvironment.foam(shore: shore, name: "foam", columns: 48))
            root.addChild(HarborModels.islet(branch, founder: founder))
            return root
        }

        private func mound(_ site: HarborModels.Site) -> Entity {
            let root = Entity()
            var rng = IslandRandom(site.seed)
            let caps = IslandTerrain.moundCaps(seed: rng.range(0, 6))
            let shore: (Float) -> Float = { IslandTerrain.shoreRadius($0, cap: caps.sand) }
            root.addChild(IslandEnvironment.shallowsDisc(shore: shore, reach: 0.22, columns: 28))
            root.addChild(IslandEnvironment.foam(shore: shore, name: "foam", columns: 32))
            root.addChild(HarborModels.mound(site, founder: founder))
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

        private func syncWalkers(count: Int) {
            guard !walkSpots.isEmpty else { return }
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
            guard !revealed.contains(index), let entity = placed["landmark-\(index)"] else { return }
            revealed.insert(index)
            if placedItems["landmark-\(index)"] == .landmark(.raft) {
                // No drop-in for the raft: it sails out and comes back with the catch.
                raftTrip = (entity, time + 0.8)
                cameraOverride = (entity.position(relativeTo: world) + [0, -0.2, 0.6], .infinity)
                return
            }
            if entity.transform.scale.x > 0.5 {
                dropIn(entity, landmark: true)
            }
            // Aim below the landmark so it sits in the top half, clear of the reveal card. Held until dismissed.
            cameraOverride = (entity.position(relativeTo: world) + [0, -0.3, 0], .infinity)
        }

        func endReveal() {
            cameraOverride = nil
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
                walkers[i].step(dt: dt, spots: walkSpots)
            }
            for (i, fin) in sharks.enumerated() {
                let angle = t * 0.22 + Float(i) * 2.1
                // Outside the side-quest islets, so a fin never cuts through land.
                let radius: Float = 5.2 + 0.3 * sin(t * 0.3 + Float(i))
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
                for smoke in parts.smoke {
                    IslandEnvironment.animatePuffs(smoke.puffs, time: t, seed: smoke.seed)
                }
                for (k, flag) in parts.flags.enumerated() {
                    flag.orientation = simd_quatf(angle: 0.25 * sin(t * 1.7 + Float(k) + Float(id.count)), axis: [0, 1, 0])
                }
                if !parts.foam.isEmpty { breathe(parts.foam, t: t, phase: Float(id.count)) }
                for fire in parts.fires { flicker(fire, t: t) }
            }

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
            guard phase >= 0.5 else {
                entity.position = boat.mooring + [0, bob, 0]
                entity.orientation = simd_quatf(angle: roll, axis: [0, 0, 1]) * simd_quatf(angle: pitch, axis: [1, 0, 0])
                entry.wake.scale = .zero
                return
            }
            // At sea: a slow loop that leaves from and returns to the mooring, eased at both ends.
            let raw = Float((phase - 0.5) * 2)
            let s = raw * raw * (3 - 2 * raw)
            let side: Float = boat.index % 2 == 0 ? 1 : -1
            let radius: Float = 1.5
            let center = boat.mooring + [side * radius, 0, 0.9]
            let angle = s * 2 * .pi
            let start = atan2(boat.mooring.z - center.z, boat.mooring.x - center.x)
            let a = start - side * angle
            entity.position = center + [cos(a) * radius, bob, sin(a) * radius]
            let heading = atan2(side * sin(a), -side * cos(a))
            let turn = simd_quatf(angle: heading, axis: [0, 1, 0])
            entity.orientation = turn * simd_quatf(angle: roll, axis: [0, 0, 1]) * simd_quatf(angle: pitch, axis: [1, 0, 0])
            // The wake only shows while under way, strongest mid-trip.
            let speed = 6 * raw * (1 - raw)
            entry.wake.position = SIMD3(entity.position.x, 0.004, entity.position.z)
            entry.wake.orientation = turn
            entry.wake.scale = SIMD3(repeating: max(0.001, min(1, speed)))
        }

        private var framingCamp = false

        /// In a shipwreck's first week the camp on the front beach is the whole story, so frame it closer.
        private func frameCamp(_ camp: Bool) {
            guard camp != framingCamp else { return }
            framingCamp = camp
            switch (camp, style) {
            case (true, .card): focus = [-1.2, 0.1, 2.45]; distance = 4.6
            case (true, .full): focus = [-1.1, 0.1, 2.9]; distance = 6.4
            case (false, .card): focus = [0, 0.2, 0.5]; distance = 7.4
            case (false, .full): focus = [0, 0.2, 1.5]; distance = 11.5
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
                    dist = 6.2
                } else {
                    cameraOverride = nil
                }
            }
            var pitch: Float = 0.52
            if cameraOverride != nil { pitch = 0.9 }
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
            distance = min(max(distance / Float(gesture.scale), 4.5), 15)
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

/// A villager who strolls between spots at a gentle pace and stops to look around.
private struct Walker {
    let entity: Entity
    var seed: UInt64
    var from: SIMD3<Float>
    var to: SIMD3<Float>
    var progress: Float = 1
    var pause: Double
    var stride: Float = 0

    /// Meters per second. People amble; the old camp's sprinting looked wrong.
    static let speed: Float = 0.14

    mutating func step(dt: Double, spots: [SIMD3<Float>]) {
        guard !spots.isEmpty else { return }
        if pause > 0 {
            pause -= dt
            entity.findEntity(named: "body")?.position.y = 0
            return
        }
        if progress >= 1 {
            from = entity.position
            to = spots[Int(next() % UInt64(spots.count))] + [Float(next() % 21) / 100 - 0.1, 0, Float(next() % 21) / 100 - 0.1]
            to.y = HarborLayout.groundHeight(x: to.x, z: to.z)
            progress = 0
            pause = 1.5 + Double(next() % 40) / 10
            return
        }
        let length = max(simd_distance(from, to), 0.001)
        progress = min(progress + Self.speed * Float(dt) / length, 1)
        var position = from + (to - from) * progress
        position.y = HarborLayout.groundHeight(x: position.x, z: position.z)
        entity.position = position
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
