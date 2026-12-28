import Foundation
import simd

/// Where everything in the harbor stands. Pure and deterministic so it can be tested without RealityKit,
/// and so the same harbor always looks the same.
struct HarborLayout: Equatable {
    struct Placement: Equatable {
        enum Item: Equatable {
            case project(HarborProject.Kind)
            case landmark(HarborLandmark.Kind)
            /// The project being built now; `fraction` 0...1.
            case scaffold(HarborProject.Kind, fraction: Double)
            case crate
            /// A side-quest building, on its branch's islet.
            case branch(HarborBranch, tier: Int)
            /// The little island a side-quest branch is built on.
            case islet(HarborBranch)
            /// A home that's been upgraded, or one in the colors of its place.
            case home(level: Int, roof: HarborChapter.Roof?)
            case feature(HarborFeature)
            /// Something huge, with this many of its four parts up.
            case wonder(HarborWonder, part: Int)
            /// Moved in, or still waiting at the shore.
            case animal(HarborAnimal)
            /// What the last islanders left where a build will be repaired.
            case ruin(HarborProject.Kind)
            case ruinedLandmark(HarborLandmark.Kind)
            /// The wall around a ring of plots, as strong as the fortress it belongs to.
            case wall(ring: Int, tier: Int)
            /// A plot with nothing on it yet, pegged out so you can see what's coming.
            case plot(half: Float)
            /// The broken hull a shipwreck start washed up in.
            case wreckHull
            /// Crates and hull planks strewn on the beach; `salvaged` once they're sorted into a neat pile.
            case wreckage(salvaged: Bool)
            case campfire(lit: Bool)
            case leanTo
            case fishingSpot
            /// The raft taking shape on the beach, before it launches.
            case raftFrame(fraction: Double)
            case defense(HarborDefenses.Kind)
            /// The village's stores, piled on the square. More of them, the fuller they are.
            case stockpile(level: Int)
            /// The fortress in the middle. Level 0 is the ruin it's built on.
            case fortress(level: Int)
            /// A small thing that turned up along the way.
            case keepsake(HarborKeepsakes.Kind, level: Int, look: Int)
        }

        let id: String
        let item: Item
        let position: SIMD3<Float>
        let yaw: Float
        /// Boarded up until there's food again.
        var closed = false
    }

    let founder: HarborFounder?
    let placements: [Placement]
    let boats: [HarborBoat]
    let villagers: Int
    /// The people drawn ashore, the busiest first. Fishers are drawn in their boats.
    let workers: [HarborWorker]
    let sharks: Int
    /// Points villagers stroll between.
    let walkSpots: [SIMD3<Float>]
    /// How many times the island has grown.
    let landStage: Int
    /// Repairs done, 0...`HarborState.repairCount`. The whole island greens as it rises.
    let repairs: Int
    /// Mended places on the first island. The ground recovers around these first.
    let mended: [SIMD2<Float>]
    /// Which chapter each place on the street plan is, in the order they're built. Decides the look of its ground.
    var places: [Int] = []

    static let maxVillagersShown = 32
    static let stockpileLevels = 5
    static let maxCratesShown = 16

    // MARK: Ground

    /// Height of the island's top at a point, or 0 (the sea) off the land raised by `stage`.
    static func groundHeight(x: Float, z: Float, stage: Int = 0) -> Float {
        if let ground = HarborLand.ground(x, z, stage: stage) { return ground }
        for branch in HarborBranch.allCases {
            if let ground = HarborLand.isletGround(x, z, center: HarborLand.isletCenter(branch, stage: stage)) { return ground }
        }
        return 0
    }

    // MARK: Side-quest islets

    /// Up to four buildings per islet; later tiers replace nothing and simply aren't drawn.
    static let isletSpots: [SIMD2<Float>] = [[-0.28, 0.26], [0.28, 0.26], [-0.28, -0.28], [0.28, -0.28]]

    static func onGround(_ x: Float, _ z: Float, stage: Int = 0) -> SIMD3<Float> {
        SIMD3(x, groundHeight(x: x, z: z, stage: stage), z)
    }

    // MARK: Slots

    /// Room for builds inside the first two walls: homes around the fortress, then workshops.
    static let landSlots: [SIMD2<Float>] = (HarborPlan.homes + HarborPlan.works).filter { $0.ring <= 2 }.map(\.spot)

    /// The fortress stands where the avenues cross.
    static let fortressSpot: SIMD2<Float> = .zero
    static let fortressScale: Float = 1.2
    static let fortressRadius: Float = 0.56 * fortressScale

    /// Whether walking from `a` to `b` would mean walking through the fortress.
    static func crossesFortress(_ a: SIMD2<Float>, _ b: SIMD2<Float>) -> Bool {
        let way = b - a
        let t = simd_length_squared(way) > 0 ? min(max(simd_dot(fortressSpot - a, way) / simd_length_squared(way), 0), 1) : 0
        return simd_distance(a + way * t, fortressSpot) < fortressRadius
    }

    /// The nearest place to `p` that's outside the walls.
    static func outsideFortress(_ p: SIMD2<Float>) -> SIMD2<Float> {
        let away = p - fortressSpot, distance = simd_length(away), clear = fortressRadius + 0.05
        guard distance < clear else { return p }
        return distance > 0.001 ? fortressSpot + away / distance * clear : fortressSpot + [0, clear]
    }

    /// Corners and gates of the second ring, one per goal week.
    static let landmarkSlots: [SIMD2<Float>] = HarborPlan.landmarks.filter { $0.ring <= 2 }.map(\.spot)

    private static func needsLand(_ kind: HarborProject.Kind) -> Bool {
        switch kind {
        case .pier, .rowboat, .fishingBoat, .sailboat, .homeUpgrade: false
        default: true
        }
    }

    /// The place a landmark stands. A wonder's four parts share one.
    static func plot(slot: Int) -> Int {
        slot < landmarkSlots.count ? slot : landmarkSlots.count + (slot - landmarkSlots.count) / HarborWonder.parts
    }

    static func placementID(for landmark: HarborLandmark) -> String {
        landmark.wonder == nil ? "landmark-\(landmark.index)" : "wonder-\(landmark.index - landmark.part + 1)"
    }

    static func landStage(of state: HarborState) -> Int {
        landStage(completed: state.completedProjects, current: state.currentProject, landmarks: state.landmarks)
    }

    /// Times the island has grown: once midway through the repairs, again when they're done, then as it fills.
    static func landStage(completed: [HarborProject], current: HarborProject, landmarks: [HarborLandmark]) -> Int {
        let early = completed.count >= HarborState.repairCount ? 2 : completed.count >= 6 ? 1 : 0
        var homes = 0, works = 0
        for project in completed + [current] where needsLand(project.kind) {
            if project.isHome { homes += 1 } else { works += 1 }
        }
        let raised = landmarks.count - (landmarks.first?.kind == .raft ? 1 : 0)
        return max(early, HarborPlan.stage(homes: homes, works: works, landmarks: raised > 0 ? plot(slot: raised - 1) + 1 : 0))
    }

    // MARK: Shipwreck camp and defenses

    // Everything on the front beach is given for the first island, and moves out with the shore as it grows.

    /// The camp has the beach left of the pier.
    static let hullSpot: SIMD2<Float> = [-2.55, 3.95]
    static let wreckageSpot: SIMD2<Float> = [-1.85, 3.72]
    static let campfireSpot: SIMD2<Float> = [-1.42, 4.0]
    static let leanToSpot: SIMD2<Float> = [-1.0, 3.68]
    static let fishingSpot: SIMD2<Float> = [-3.1, 4.05]
    static let raftSpot: SIMD2<Float> = [-0.85, 4.22]
    static let campWalkSpots: [SIMD2<Float>] = [[-1.15, 3.98], [-1.65, 4.12], [-0.45, 3.75], [-2.05, 4.12], [-0.6, 3.95]]

    /// The lookout and the signal tower guard the front gate, one each side. The nets lie off the camp.
    static let lookoutSpot = HarborPlan.guards[0].spot
    static let signalTowerSpot = HarborPlan.guards[1].spot
    static let netsCenter: SIMD2<Float> = [-2.7, 5.15]
    /// The dragon swims off the beach to the right, outside the boats' way.
    static let dragonSpot: SIMD2<Float> = [3.3, 5.5]

    /// The pier carries the front avenue out to sea.
    static let pierRoot: SIMD3<Float> = [0, 0.12, 4.25]
    static let pierLength: Float = 1.5
    static let craftsSpot: SIMD2<Float> = [1.5, 3.9]
    /// The near corner of the fish crates, stacked right of the pier.
    static let cratesSpot: SIMD2<Float> = [0.4, 3.68]

    /// Where the day's visitor sits until it moves in: on the sand beside the pier.
    static let visitorSpot: SIMD2<Float> = [0.42, 4.12]

    /// Room for the newest animals, in rows on the beach right of the pier.
    static let animalSpots: [SIMD2<Float>] = [3.62, 3.9, 4.16].enumerated().flatMap { row, z in
        (0..<4).map { SIMD2(2.08 + Float($0) * 0.33 - (row == 1 ? 0.12 : 0), z) }
    }

    /// Where moored boat `i` waits beside the pier.
    static func mooring(_ index: Int, stage: Int = 0) -> SIMD3<Float> {
        let side: Float = index % 2 == 0 ? 0.55 : -0.55
        // Hulls are 0.6 long; tighter spacing makes neighbours overlap at the pier.
        let along = Float(index / 2) * 0.8 + 0.6
        return [pierRoot.x + side, 0, pierRoot.z + along + HarborLand.shift(stage: stage)]
    }

    static func make(_ state: HarborState) -> HarborLayout {
        var placements: [Placement] = []
        var boats: [HarborBoat] = []
        let campStage = state.isCampStage
        let stage = campStage ? 0 : landStage(of: state)
        var mended: [SIMD2<Float>] = []

        func ground(_ x: Float, _ z: Float) -> SIMD3<Float> { onGround(x, z, stage: stage) }

        let out = HarborLand.shift(stage: stage)
        /// A place on the front beach, wherever the shore is now.
        func shore(_ p: SIMD2<Float>) -> SIMD2<Float> { p + [0, out] }
        let pier = pierRoot + [0, 0, out]

        /// Each repair has its own plot, where its ruin lies, whatever order they're done in.
        let plan = HarborState.plan(for: state.founder).map(\.0)
        func landRepairs(home: Bool) -> [Int] { plan.indices.filter { needsLand(plan[$0]) && (plan[$0] == .hut) == home } }
        let homeRepairs = landRepairs(home: true), workRepairs = landRepairs(home: false)
        var homesUp = homeRepairs.count, worksUp = workRepairs.count
        func repairSpot(_ k: Int) -> SIMD2<Float>? {
            homeRepairs.firstIndex(of: k).map { HarborPlan.homes[$0].spot } ?? workRepairs.firstIndex(of: k).map { HarborPlan.works[$0].spot }
        }

        /// The next free plot for a build. Nil only after many years, when every ring is full.
        func landSpot(for project: HarborProject) -> SIMD2<Float>? {
            if let repair = project.repair { return repairSpot(repair) }
            let home = project.isHome
            let plots = home ? HarborPlan.homes : HarborPlan.works
            let index = home ? homesUp : worksUp
            if home { homesUp += 1 } else { worksUp += 1 }
            return index < plots.count ? plots[index].spot : nil
        }

        for ring in 1...HarborPlan.walls(stage: stage) {
            placements.append(Placement(id: "wall-\(ring)", item: .wall(ring: ring, tier: state.fortress.shown), position: [0, HarborLand.grassHeight, 0], yaw: 0))
        }

        if let camp = state.camp {
            func put(_ id: String, _ item: Placement.Item, _ spot: SIMD2<Float>, yaw: Float) {
                placements.append(Placement(id: id, item: item, position: ground(spot.x, spot.y), yaw: yaw))
            }
            put("camp-hull", .wreckHull, shore(hullSpot), yaw: 0.9)
            if campStage { put("camp-wreckage", .wreckage(salvaged: camp.isBuilt(.salvage)), shore(wreckageSpot), yaw: -0.3) }
            put("camp-fire", .campfire(lit: camp.isFireLit), shore(campfireSpot), yaw: 0)
            if camp.isBuilt(.leanTo) { put("camp-leanto", .leanTo, shore(leanToSpot), yaw: 0.35) }
            if camp.isBuilt(.fishingSpot) { put("camp-fishing", .fishingSpot, shore(fishingSpot), yaw: -1.1) }
            if !camp.launched, campStage ? camp.isBuilt(.leanTo) : camp.raftFraction > 0.05 {
                put("camp-raft", .raftFrame(fraction: camp.raftFraction), shore(raftSpot), yaw: 0.25)
            }
        }
        if !campStage {
            for kind in state.defenses.built {
                let spot: SIMD2<Float> = switch kind {
                case .lookout: lookoutSpot
                case .nets: shore(netsCenter)
                case .signalTower: signalTowerSpot
                case .harpoonTower: HarborPlan.wallTowers[0]
                case .catapult: HarborPlan.wallTowers[1]
                case .cannonTower: HarborPlan.wallTowers[2]
                case .stormBell: HarborPlan.wallTowers[3]
                case .seaDragon: shore(dragonSpot)
                }
                let position: SIMD3<Float> = kind == .nets || kind == .seaDragon ? [spot.x, 0, spot.y] : ground(spot.x, spot.y)
                placements.append(Placement(id: "defense-\(kind.rawValue)", item: .defense(kind), position: position, yaw: 0))
            }
        }

        if !campStage {
            for item in HarborKeepsakes.placed(points: state.defenses.points, stage: stage) {
                placements.append(Placement(id: "keepsake-\(item.index)", item: .keepsake(item.kind, level: item.level, look: item.look), position: ground(item.spot.x, item.spot.y), yaw: 0))
            }
        }

        placements.append(Placement(id: "fortress", item: .fortress(level: state.fortress.shown), position: ground(fortressSpot.x, fortressSpot.y), yaw: 0))
        if state.fortress.shown > 0 { mended.append(fortressSpot) }

        // Homes stay where they were built and grow in place.
        var levels: [Int: Int] = [:]
        for project in state.completedProjects {
            if let home = project.upgrades { levels[home] = max(levels[home] ?? 1, project.level) }
        }
        var homeSpots: [Int: SIMD2<Float>] = [:]

        for project in state.completedProjects where !campStage {
            switch project.kind {
            case .pier:
                placements.append(Placement(id: "project-\(project.index)", item: .project(.pier), position: pier, yaw: 0))
                mended.append([pier.x, pier.z - 0.9])
            case .rowboat, .fishingBoat, .sailboat:
                boats.append(HarborBoat(index: boats.count, kind: project.kind, mooring: mooring(boats.count, stage: stage), crewed: boats.count < state.economy.fishers))
                if project.isRepair { mended.append(shore(craftsSpot)) }
            case .homeUpgrade: break
            default:
                guard let spot = landSpot(for: project) else { continue }
                if project.isRepair { mended.append(spot) }
                if project.isHome { homeSpots[project.index] = spot }
                let level = levels[project.index] ?? 1
                let roof = project.isHome ? project.chapter.map { HarborChapter.all[$0].roof } : nil
                placements.append(Placement(
                    id: "project-\(project.index)",
                    item: project.feature.map { .feature($0) } ?? (level > 1 || roof != nil ? .home(level: level, roof: roof) : .project(project.kind)),
                    position: ground(spot.x, spot.y),
                    yaw: 0
                ))
            }
        }

        let current = state.currentProject
        if !campStage {
            var position: SIMD3<Float>? = nil
            switch current.kind {
            case .pier:
                position = pier
            case .rowboat, .fishingBoat, .sailboat:
                // Boats are built on the beach beside the pier, then launched.
                position = ground(craftsSpot.x, craftsSpot.y + out)
            case .homeUpgrade:
                if let spot = current.upgrades.flatMap({ homeSpots[$0] }) {
                    position = ground(spot.x, spot.y)
                }
            default:
                if let spot = landSpot(for: current) {
                    position = ground(spot.x, spot.y)
                }
            }
            if let position {
                placements.append(Placement(
                    // Named for what it is, so a change of plan is drawn even at the same height on the same plot.
                    id: "scaffold-\(current.index)-\(state.order.code(at: current.index))-\(current.chapter ?? -1)",
                    item: .scaffold(current.kind, fraction: state.projectFraction),
                    position: position,
                    yaw: 0
                ))
            }
        }

        // Whatever hasn't been repaired yet still lies there in pieces, each on the spot where it will stand again.
        var wrecks = boats.count + (!campStage && current.isBoat ? 1 : 0)
        let upNext = campStage ? 0 : min(current.index + 1, HarborState.repairCount)
        for repair in (upNext..<HarborState.repairCount).map(state.order.repair(at:)).sorted() {
            let project = state.order.project(at: state.order.position(ofRepair: repair))
            let id = "ruin-\(repair)"
            switch project.kind {
            case .pier:
                placements.append(Placement(id: id, item: .ruin(.pier), position: pier, yaw: 0))
            case .rowboat, .fishingBoat, .sailboat:
                placements.append(Placement(id: id, item: .ruin(project.kind), position: mooring(wrecks, stage: stage), yaw: 0.5 + Float(wrecks) * 1.3))
                wrecks += 1
            default:
                guard let spot = repairSpot(repair) else { continue }
                placements.append(Placement(id: id, item: .ruin(project.kind), position: ground(spot.x, spot.y), yaw: 0))
            }
        }

        let raftFirst = state.landmarks.first?.kind == .raft
        for (place, landmark) in state.landmarks.enumerated() {
            // Only the newest part of a wonder is drawn: it stands on all the ones before it.
            if landmark.wonder != nil, landmark.part < HarborWonder.parts, place + 1 < state.landmarks.count { continue }
            // A raft rests on the beach where it was built; the landmarks after it keep the usual slots.
            let slot = raftFirst ? landmark.index - 1 : landmark.index
            guard let spot = landmark.kind == .raft ? shore(raftSpot)
                : plot(slot: slot) < HarborPlan.landmarks.count ? HarborPlan.landmarks[plot(slot: slot)].spot : nil else { continue }
            if landmark.kind != .raft, slot < landmarkSlots.count { mended.append(spot) }
            placements.append(Placement(
                id: placementID(for: landmark),
                item: landmark.wonder.map { .wonder($0, part: landmark.part) } ?? .landmark(landmark.kind),
                position: ground(spot.x, spot.y),
                yaw: landmark.kind == .raft ? 0.25 : 0
            ))
        }
        let raised = state.landmarks.count - (raftFirst ? 1 : 0)
        for slot in max(raised, 0)..<max(landmarkSlots.count, raised) {
            let spot = landmarkSlots[slot]
            let kind = HarborState.landmark(at: slot, founder: state.founder).kind
            placements.append(Placement(id: "ruin-landmark-\(slot)", item: .ruinedLandmark(kind), position: ground(spot.x, spot.y), yaw: 0))
        }

        let crates = campStage ? 0 : min(Int((state.economy.capacity > 0 ? state.storesFraction : min(state.weeksOfFood / 4, 1)) * Double(maxCratesShown)), maxCratesShown)
        for i in 0..<crates {
            let x = cratesSpot.x + Float(i % 4) * 0.17
            let z = cratesSpot.y + out + Float((i / 4) % 2) * 0.17
            let level = Float(i / 8)
            var spot = ground(x, z)
            spot.y += level * 0.15
            placements.append(Placement(id: "crate-\(i)", item: .crate, position: spot, yaw: 0))
        }

        // The same stores again up on the square, where the whole village walks past them.
        if !campStage, state.economy.capacity > 0 {
            let level = min(Int((state.storesFraction * Double(stockpileLevels)).rounded(.up)), stockpileLevels)
            let spot = HarborPlan.stockpile
            placements.append(Placement(id: "stockpile", item: .stockpile(level: level), position: ground(spot.x, spot.y), yaw: 0))
        }

        for branch in HarborBranch.allCases {
            let builds = state.branchBuilds.filter { $0.branch == branch }
            guard !builds.isEmpty else { continue }
            let center = HarborLand.isletCenter(branch, stage: stage)
            placements.append(Placement(id: "islet-\(branch.rawValue)", item: .islet(branch), position: [center.x, 0, center.y], yaw: 0))
            for build in builds.prefix(isletSpots.count) {
                let spot = center + isletSpots[build.tier]
                placements.append(Placement(
                    id: "branch-\(build.id)",
                    item: .branch(branch, tier: build.tier),
                    position: ground(spot.x, spot.y),
                    yaw: 0
                ))
            }
        }

        for (n, animal) in state.animals.enumerated().suffix(animalSpots.count) {
            let spot = shore(animalSpots[n % animalSpots.count])
            placements.append(Placement(id: "animal-\(n)", item: .animal(animal), position: ground(spot.x, spot.y), yaw: 0))
        }
        if let visitor = state.visitor {
            placements.append(Placement(id: "animal-\(state.animals.count)", item: .animal(visitor), position: ground(visitorSpot.x, visitorSpot.y + out), yaw: 0.3))
        }

        // When the stores have run dry the newest workshops shut first, and the oldest open first.
        if state.economy.closed > 0 {
            let shops = placements.indices.filter {
                switch placements[$0].item {
                case .feature: true
                case .project(let kind): kind != .pier && kind != .hut
                default: false
                }
            }
            for i in shops.suffix(Int((Double(shops.count) * state.economy.closed).rounded(.up))) { placements[i].closed = true }
        }

        // Pegs on every plot still waiting for something.
        if !campStage {
            let filled = Set(placements.map { SIMD2($0.position.x, $0.position.z) })
            let open = HarborPlan.openRings(stage: stage)
            for (n, plot) in HarborPlan.plots.enumerated() {
                guard plot.ring <= open else { break }
                if !filled.contains(plot.spot) {
                    placements.append(Placement(id: "plot-\(n)", item: .plot(half: HarborPlan.half(plot)), position: ground(plot.spot.x, plot.spot.y), yaw: 0))
                }
            }
        }

        var walk: [SIMD3<Float>]
        if campStage {
            walk = campWalkSpots.map { ground($0.x, $0.y) }
        } else {
            walk = HarborPlan.crossings(stage: stage).map { ground($0.x, $0.y) }
            walk += [ground(0.05, pier.z - 0.45), ground(-0.05, pier.z - 0.3), ground(1.15, pier.z - 0.2)]
            if state.camp != nil { walk += campWalkSpots.prefix(2).map { ground($0.x, $0.y + out) } }
        }

        return HarborLayout(
            founder: state.founder,
            placements: placements,
            boats: boats,
            villagers: min(state.villagers, maxVillagersShown),
            workers: workers(state, placements: placements, pier: pier, stage: stage),
            sharks: state.sharks,
            walkSpots: walk,
            landStage: stage,
            repairs: campStage ? 0 : state.repairs,
            mended: mended,
            places: (0...HarborPlan.lastPlace).map { state.order.chapter(place: $0).index }
        )
    }
}

extension HarborLayout {
    /// Puts everyone ashore to work: hammering at the build, hauling the catch, bringing planks, minding the racks.
    fileprivate static func workers(_ state: HarborState, placements: [Placement], pier: SIMD3<Float>, stage: Int) -> [HarborWorker] {
        let ashore = min(max(state.villagers - state.economy.fishers, 0), maxVillagersShown)
        var workers: [HarborWorker] = []

        func dry(_ p: SIMD2<Float>) -> Bool { groundHeight(x: p.x, z: p.y, stage: stage) > 0.03 }
        func dryPath(_ a: SIMD2<Float>, _ b: SIMD2<Float>) -> Bool {
            !crossesFortress(a, b) && (0...10).allSatisfy {
                let p = a + (b - a) * Float($0) / 10
                return dry(p) && HarborPlan.isStreet(p, stage: stage)
            }
        }
        /// A dry place to stand beside something, starting on the side that faces the pier.
        func beside(_ p: SIMD3<Float>, turn: Float = 0, reach: Float = 0.42) -> SIMD2<Float>? {
            let center = SIMD2(p.x, p.z)
            let facing = atan2(pier.x - p.x, pier.z - 0.5 - p.z)
            return stride(from: Float(0), to: 2 * .pi, by: .pi / 4).lazy
                .map { center + SIMD2(sin(facing + turn + $0), cos(facing + turn + $0)) * reach }
                .first(where: dry)
        }
        func add(_ role: HarborEconomy.Role?, at stops: [SIMD2<Float>], facing: SIMD3<Float>? = nil, cargo: HarborGoods? = nil, task: HarborWorker.Task? = nil) {
            guard workers.count < ashore else { return }
            workers.append(HarborWorker(role: role, stops: stops.map { onGround($0.x, $0.y, stage: stage) },
                                        facing: facing.map { SIMD2($0.x, $0.z) }, cargo: cargo, task: task))
        }

        let jobs = Dictionary(uniqueKeysWithValues: state.jobs.map { ($0.role, $0.count) })
        let site = placements.first { if case .scaffold = $0.item { true } else { false } }?.position
        let racks = placements.first { $0.item == .project(.dryingRack) || $0.item == .landmark(.smokehouse) }?.position
        let crates = SIMD2<Float>(0.2, pier.z - 0.36)
        /// Loads go up the front avenue to the square, where the streets meet.
        let square = SIMD2<Float>(0.1, HarborPlan.plazaHalf - 0.12)

        if let site {
            for i in 0..<(jobs[.builder] ?? 0) {
                if let spot = beside(site, turn: Float(i) * 1.9) { add(.builder, at: [spot], facing: site) }
            }
        }
        // The trader brings planks up from the beach once there's spare fish to swap.
        if jobs[.trader] != nil {
            if state.economy.isTrading, dryPath(crates, square) {
                add(.trader, at: [crates, square], cargo: .planks)
            } else {
                add(.trader, at: [crates], facing: pier)
            }
        }
        // Someone meets the boats and carries the catch up to the square.
        if state.economy.fishers > 0 {
            let landing = SIMD2<Float>(-0.1, pier.z - 0.2), end = SIMD2<Float>(-0.12, square.y)
            if dryPath(landing, end) { add(nil, at: [landing, end], cargo: .fish) }
        }
        if jobs[.smoker] != nil, let racks, let spot = beside(racks) { add(.smoker, at: [spot], facing: racks) }
        if jobs[.lookout] != nil, let spot = beside(onGround(lookoutSpot.x, lookoutSpot.y), reach: 0.42) {
            add(.lookout, at: [spot], facing: [lookoutSpot.x, 0, lookoutSpot.y * 6])
        }
        // Two thirds of the rest keep the workshops going, newest first: some carry what's made to the square, some
        // see to the place itself. Nobody works at one that's boarded up.
        let shops: [(at: SIMD3<Float>, goods: HarborGoods?, work: HarborWork)] = placements.reversed().compactMap { shop in
            guard !shop.closed else { return nil }
            switch shop.item {
            case .feature(let feature): return (shop.position, feature.goods, feature.work)
            case .project(let kind): return kind.work.map { (shop.position, kind.goods, $0) }
            default: return nil
            }
        }
        let spare = max(ashore - workers.count, 0)
        let lanes: [Float] = [-0.17, 0.17, 0.04, -0.05, 0.15]
        var carried: [HarborGoods] = [], upMainStreet = 0
        func isOnMainStreet(_ p: SIMD3<Float>) -> Bool { abs(p.x) < p.z }
        // Up to three come up the main street, the rest from the other sides.
        for shop in shops.filter({ isOnMainStreet($0.at) }) + shops.filter({ !isOnMainStreet($0.at) }) {
            guard carried.count < min(spare / 3, lanes.count) else { break }
            guard let goods = shop.goods, !carried.contains(goods), !isOnMainStreet(shop.at) || upMainStreet < 3 else { continue }
            // Out of the side street onto the avenue, then straight in through the gates.
            let lane = lanes[carried.count], x = shop.at.x, z = shop.at.z, end = HarborPlan.plazaHalf - 0.08 - 0.03 * Float(carried.count)
            let door: SIMD2<Float> = abs(x) < abs(z) ? [lane, z] : [x, lane]
            let drop: SIMD2<Float> = abs(x) < abs(z) ? [lane, z < 0 ? -end : end] : [x < 0 ? -end : end, lane]
            guard dryPath(door, drop) else { continue }
            carried.append(goods)
            if isOnMainStreet(shop.at) { upMainStreet += 1 }
            add(nil, at: [door, drop], cargo: goods)
        }
        var tending = 0
        for shop in shops where tending < min(spare / 3, 7) {
            guard let spot = beside(shop.at, reach: 0.43) else { continue }
            tending += 1
            add(nil, at: [spot], facing: shop.at, task: HarborWorker.Task(shop.work))
        }
        var strolling = 0
        while workers.count < ashore {
            strolling += 1
            workers.append(HarborWorker(role: nil, stops: [], facing: nil, cargo: nil, isChild: strolling % 3 == 2))
        }
        return workers
    }
}

/// Someone ashore. No stops means they stroll; one means they stay at it; two means they haul between them.
struct HarborWorker: Equatable {
    /// What someone minding a workshop is doing there.
    enum Task: Equatable {
        case dig, sweep, watch, cheer
        init(_ work: HarborWork) {
            self = switch work {
            case .feeds: .dig
            case .keeps: .sweep
            case .guards: .watch
            case .cheers: .cheer
            }
        }
    }

    let role: HarborEconomy.Role?
    let stops: [SIMD3<Float>]
    /// What they look at while they work.
    let facing: SIMD2<Float>?
    /// Carried from the first stop to the second.
    let cargo: HarborGoods?
    var task: Task? = nil
    var isChild = false
}

struct HarborBoat: Equatable {
    let index: Int
    let kind: HarborProject.Kind
    let mooring: SIMD3<Float>
    /// Nobody to sail it yet, so it waits at the pier.
    let crewed: Bool

    /// Boats take turns at sea: odd boats are out fishing on a slow loop while even ones rest, then they swap.
    static let tripSeconds: Double = 90

    /// Where in its trip cycle this boat starts. Boats on the same side of the pier leave half a cycle
    /// apart, so they are never out on their overlapping loops at the same time.
    var phaseOffset: Double {
        Double(index / 2) * 0.5 + Double(index % 2) * 0.25
    }
}
