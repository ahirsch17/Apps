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
            /// New land joined to the island, by district.
            case land(Int)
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
            /// A small thing that turned up along the way.
            case keepsake(HarborKeepsakes.Kind, level: Int, look: Int)
        }

        let id: String
        let item: Item
        let position: SIMD3<Float>
        let yaw: Float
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
    /// How many districts have joined the first island.
    let landStage: Int
    /// Repairs done, 0...`HarborState.repairCount`. The whole island greens as it rises.
    let repairs: Int
    /// Mended places on the first island. The ground recovers around these first.
    let mended: [SIMD2<Float>]

    static let maxVillagersShown = 14
    static let maxCratesShown = 16
    /// Four crates on the beach for every week of food in store.
    static let cratesPerWeekOfFood = 4.0

    // MARK: Ground

    /// Height of the island's top at a point, or 0 (the sea) off the land raised by `stage`.
    static func groundHeight(x: Float, z: Float, stage: Int = 0) -> Float {
        var height = HarborLand.main.ground(x, z) ?? 0
        for district in HarborLand.districts.prefix(max(stage, 0)) {
            height = max(height, district.mass.ground(x, z) ?? 0)
        }
        for center in isletCenters.values {
            let d2 = (x - center.x) * (x - center.x) + (z - center.y) * (z - center.y)
            if d2 < isletRadius * isletRadius {
                height = max(height, isletY + isletH * (1 - d2 / (isletRadius * isletRadius)).squareRoot())
            }
            let grassR = isletRadius * 0.8
            if d2 < grassR * grassR {
                height = max(height, isletGrassY + isletH * (1 - d2 / (grassR * grassR)).squareRoot())
            }
        }
        return height
    }

    // MARK: Side-quest islets

    static let isletRadius: Float = 0.85
    static let isletH: Float = 0.32
    static let isletY: Float = -0.1
    /// Sits above the sand so the grass shows, like the main island.
    static let isletGrassY: Float = -0.04
    static let isletCenters: [HarborBranch: SIMD2<Float>] = [
        .shipyard: [-3.75, 1.35],
        .trainingGround: [3.7, -1.5],
        .market: [-2.3, -3.35],
    ]
    /// Up to four buildings per islet; later tiers replace nothing and simply aren't drawn.
    static let isletSpots: [SIMD2<Float>] = [[-0.28, -0.12], [0.3, -0.1], [0.0, 0.36], [0.02, -0.46]]

    static func onGround(_ x: Float, _ z: Float, stage: Int = 0) -> SIMD3<Float> {
        SIMD3(x, groundHeight(x: x, z: z, stage: stage), z)
    }

    // MARK: Slots

    /// Spots in the old village, one per land build in the repair plan, filled in order. Later builds go on new land.
    /// At least 0.6 apart and clear of landmarks.
    static let landSlots: [SIMD2<Float>] = [
        [-1.1, 0.8], [-0.5, -0.4], [0.6, -1.0], [1.2, 0.0], [-1.3, -0.6], [-0.3, -1.4], [0.6, 0.9],
    ]

    /// Spots around the rim for landmarks, one per goal week.
    static let landmarkSlots: [SIMD2<Float>] = [
        [2.0, -1.2], [-2.1, 0.6], [-1.9, -1.4], [0.3, -2.2], [1.9, 1.0],
        [-0.9, -2.2], [1.3, -2.0], [-2.3, -0.4], [-1.4, 1.6], [2.3, 0.0],
    ]

    // MARK: New land

    /// Past the first island, builds take the even spots on new land and landmarks the odd ones, so neither
    /// shifts when the other grows.
    static func newLand(build index: Int) -> (spot: SIMD2<Float>, district: Int)? { newLand(2 * index) }
    static func newLand(landmark index: Int) -> (spot: SIMD2<Float>, district: Int)? { newLand(2 * index + 1) }
    private static func newLand(_ k: Int) -> (spot: SIMD2<Float>, district: Int)? {
        k >= 0 && k < HarborLand.spots.count ? HarborLand.spots[k] : nil
    }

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

    /// Districts raised so far: one midway through the repairs, one when they're done, then as they fill.
    static func landStage(completed: [HarborProject], current: HarborProject, landmarks: [HarborLandmark]) -> Int {
        var stage = completed.count >= HarborState.repairCount ? 2 : completed.count >= 6 ? 1 : 0
        let builds = completed.reduce(needsLand(current.kind) ? 1 : 0) { $0 + (needsLand($1.kind) ? 1 : 0) }
        if builds > landSlots.count, let last = newLand(build: builds - landSlots.count - 1) { stage = max(stage, last.district + 1) }
        let raised = landmarks.count - (landmarks.first?.kind == .raft ? 1 : 0)
        if raised > landmarkSlots.count, let last = newLand(landmark: plot(slot: raised - 1) - landmarkSlots.count) { stage = max(stage, last.district + 1) }
        return stage
    }

    // MARK: Shipwreck camp and defenses

    /// The camp sits on the front-left beach, clear of build and landmark slots, the pier and the boat lanes.
    static let hullSpot: SIMD2<Float> = [-1.85, 2.35]
    static let wreckageSpot: SIMD2<Float> = [-1.3, 2.55]
    static let campfireSpot: SIMD2<Float> = [-0.95, 2.1]
    static let leanToSpot: SIMD2<Float> = [-0.5, 1.72]
    static let fishingSpot: SIMD2<Float> = [-2.55, 1.25]
    static let raftSpot: SIMD2<Float> = [-0.62, 2.68]
    static let campWalkSpots: [SIMD2<Float>] = [[-1.0, 1.8], [-0.7, 2.25], [-1.45, 2.05], [-0.3, 2.1], [-2.15, 1.5]]

    /// Lookout on the right-hand shore, nets across the water off the camp's headland, the tower on the shore behind.
    static let lookoutSpot: SIMD2<Float> = [2.55, 0.85]
    static let netsCenter: SIMD2<Float> = [-2.95, 2.8]
    static let signalTowerSpot: SIMD2<Float> = [2.45, -0.72]

    static let pierRoot: SIMD3<Float> = [0.6, 0.12, 2.35]
    static let pierLength: Float = 1.5
    static let craftsSpot: SIMD2<Float> = [0.15, 1.45]

    /// Where the day's visitor sits until it moves in: on the sand beside the pier.
    static let visitorSpot: SIMD2<Float> = [0.12, 2.2]

    /// Room for the newest animals along the beach, clear of everything that gets built.
    static let animalSpots: [SIMD2<Float>] = {
        let taken: [SIMD2<Float>] = landmarkSlots + landSlots + HarborKeepsakes.mainSpots + campWalkSpots
            + [craftsSpot, visitorSpot, hullSpot, wreckageSpot, campfireSpot, leanToSpot, fishingSpot, raftSpot, lookoutSpot, signalTowerSpot, [pierRoot.x, pierRoot.z]]
        var spots: [SIMD2<Float>] = []
        // From the front of the island round to the back, where they're seen first.
        for k in 0..<72 {
            let turn = Float((k + 1) / 2) * (k % 2 == 0 ? 1 : -1) * 5 * .pi / 180
            let angle = .pi / 2 + turn
            for reach: Float in [0.93, 0.86, 0.78] {
                let p = SIMD2(cos(angle), sin(angle)) * HarborLand.main.sand.shore(angle) * reach
                guard groundHeight(x: p.x, z: p.y) > 0.03, !taken.contains(where: { simd_distance($0, p) < 0.3 }),
                      !spots.contains(where: { simd_distance($0, p) < 0.3 }) else { continue }
                spots.append(p)
                break
            }
        }
        return Array(spots.prefix(14))
    }()

    /// Where moored boat `i` waits beside the pier.
    static func mooring(_ index: Int) -> SIMD3<Float> {
        let side: Float = index % 2 == 0 ? 0.55 : -0.55
        // Hulls are 0.6 long; tighter spacing makes neighbours overlap at the pier.
        let along = Float(index / 2) * 0.8 + 0.6
        return [pierRoot.x + side, 0, pierRoot.z + along]
    }

    static func make(_ state: HarborState) -> HarborLayout {
        var placements: [Placement] = []
        var landIndex = 0
        var boats: [HarborBoat] = []
        let campStage = state.isCampStage
        let stage = campStage ? 0 : landStage(of: state)
        var mended: [SIMD2<Float>] = []

        func ground(_ x: Float, _ z: Float) -> SIMD3<Float> { onGround(x, z, stage: stage) }

        /// The next free spot for a build. Nil only after many years, when every district is full.
        func nextLandSpot() -> SIMD2<Float>? {
            defer { landIndex += 1 }
            return landIndex < landSlots.count ? landSlots[landIndex] : newLand(build: landIndex - landSlots.count)?.spot
        }

        for index in 0..<min(stage, HarborLand.districts.count) {
            let center = HarborLand.districts[index].mass.center
            placements.append(Placement(id: "land-\(index)", item: .land(index), position: [center.x, 0, center.y], yaw: 0))
        }

        func yaw(for spot: SIMD2<Float>) -> Float {
            // Face roughly toward the harbor mouth (the camera side), with a little variety.
            atan2(-spot.x, 3 - spot.y) + Float((Int(abs(spot.x * 10)) % 3) - 1) * 0.12
        }

        if let camp = state.camp {
            func put(_ id: String, _ item: Placement.Item, _ spot: SIMD2<Float>, yaw: Float) {
                placements.append(Placement(id: id, item: item, position: ground(spot.x, spot.y), yaw: yaw))
            }
            put("camp-hull", .wreckHull, hullSpot, yaw: 0.9)
            if campStage { put("camp-wreckage", .wreckage(salvaged: camp.isBuilt(.salvage)), wreckageSpot, yaw: -0.3) }
            put("camp-fire", .campfire(lit: camp.isFireLit), campfireSpot, yaw: 0)
            if camp.isBuilt(.leanTo) { put("camp-leanto", .leanTo, leanToSpot, yaw: 0.35) }
            if camp.isBuilt(.fishingSpot) { put("camp-fishing", .fishingSpot, fishingSpot, yaw: -1.1) }
            if !camp.launched, campStage ? camp.isBuilt(.leanTo) : camp.raftFraction > 0.05 {
                put("camp-raft", .raftFrame(fraction: camp.raftFraction), raftSpot, yaw: 0.25)
            }
        }
        if !campStage {
            for kind in state.defenses.built {
                let spot: SIMD2<Float> = switch kind {
                case .lookout: lookoutSpot
                case .nets: netsCenter
                case .signalTower: signalTowerSpot
                }
                let position: SIMD3<Float> = kind == .nets ? [spot.x, 0, spot.y] : ground(spot.x, spot.y)
                placements.append(Placement(id: "defense-\(kind.rawValue)", item: .defense(kind), position: position, yaw: kind == .nets ? 0 : yaw(for: spot)))
            }
        }

        if !campStage {
            for item in HarborKeepsakes.placed(points: state.defenses.points, stage: stage) {
                placements.append(Placement(id: "keepsake-\(item.index)", item: .keepsake(item.kind, level: item.level, look: item.look), position: ground(item.spot.x, item.spot.y), yaw: yaw(for: item.spot)))
            }
        }

        // Homes stay where they were built and grow in place.
        var levels: [Int: Int] = [:]
        for project in state.completedProjects {
            if let home = project.upgrades { levels[home] = max(levels[home] ?? 1, project.level) }
        }
        var homeSpots: [Int: SIMD2<Float>] = [:]

        for project in state.completedProjects where !campStage {
            switch project.kind {
            case .pier:
                placements.append(Placement(id: "project-\(project.index)", item: .project(.pier), position: pierRoot, yaw: 0))
                mended.append([pierRoot.x, pierRoot.z - 0.5])
            case .rowboat, .fishingBoat, .sailboat:
                boats.append(HarborBoat(index: boats.count, kind: project.kind, mooring: mooring(boats.count), crewed: boats.count < state.economy.fishers))
                if project.isRepair { mended.append(craftsSpot) }
            case .homeUpgrade: break
            default:
                guard let spot = nextLandSpot() else { continue }
                if project.isRepair { mended.append(spot) }
                if project.isHome { homeSpots[project.index] = spot }
                let level = levels[project.index] ?? 1
                let roof = project.isHome && !project.isRepair ? HarborChapter.locate(project.index - HarborState.repairCount).chapter.roof : nil
                placements.append(Placement(
                    id: "project-\(project.index)",
                    item: project.feature.map { .feature($0) } ?? (level > 1 || roof != nil ? .home(level: level, roof: roof) : .project(project.kind)),
                    position: ground(spot.x, spot.y),
                    yaw: yaw(for: spot)
                ))
            }
        }

        let current = state.currentProject
        if !campStage {
            var position: SIMD3<Float>? = nil
            var turn: Float = 0
            switch current.kind {
            case .pier:
                position = pierRoot
            case .rowboat, .fishingBoat, .sailboat:
                // Boats are built on the beach beside the pier, then launched.
                position = ground(craftsSpot.x, craftsSpot.y)
            case .homeUpgrade:
                if let spot = current.upgrades.flatMap({ homeSpots[$0] }) {
                    position = ground(spot.x, spot.y)
                    turn = yaw(for: spot)
                }
            default:
                if let spot = nextLandSpot() {
                    position = ground(spot.x, spot.y)
                    turn = yaw(for: spot)
                }
            }
            if let position {
                placements.append(Placement(
                    id: "scaffold-\(current.index)",
                    item: .scaffold(current.kind, fraction: state.projectFraction),
                    position: position,
                    yaw: turn
                ))
            }
        }

        // Whatever hasn't been repaired yet still lies there in pieces, each on the spot where it will stand again.
        var wrecks = boats.count + (!campStage && current.isBoat ? 1 : 0)
        for index in (campStage ? 0 : current.index + 1)..<max(HarborState.repairCount, current.index + 1) where index < HarborState.repairCount {
            let project = HarborState.project(at: index, founder: state.founder)
            let id = "ruin-\(index)"
            switch project.kind {
            case .pier:
                placements.append(Placement(id: id, item: .ruin(.pier), position: pierRoot, yaw: 0))
            case .rowboat, .fishingBoat, .sailboat:
                placements.append(Placement(id: id, item: .ruin(project.kind), position: mooring(wrecks), yaw: 0.5 + Float(wrecks) * 1.3))
                wrecks += 1
            default:
                guard let spot = nextLandSpot() else { continue }
                placements.append(Placement(id: id, item: .ruin(project.kind), position: ground(spot.x, spot.y), yaw: yaw(for: spot)))
            }
        }

        let raftFirst = state.landmarks.first?.kind == .raft
        for (place, landmark) in state.landmarks.enumerated() {
            // Only the newest part of a wonder is drawn: it stands on all the ones before it.
            if landmark.wonder != nil, landmark.part < HarborWonder.parts, place + 1 < state.landmarks.count { continue }
            // A raft rests on the beach where it was built; the landmarks after it keep the usual slots.
            let slot = raftFirst ? landmark.index - 1 : landmark.index
            guard let spot = landmark.kind == .raft ? raftSpot
                : slot < landmarkSlots.count ? landmarkSlots[slot]
                : newLand(landmark: plot(slot: slot) - landmarkSlots.count)?.spot else { continue }
            if landmark.kind != .raft, slot < landmarkSlots.count { mended.append(spot) }
            placements.append(Placement(
                id: placementID(for: landmark),
                item: landmark.wonder.map { .wonder($0, part: landmark.part) } ?? .landmark(landmark.kind),
                position: ground(spot.x, spot.y),
                yaw: landmark.kind == .raft ? 0.25 : yaw(for: spot)
            ))
        }
        let raised = state.landmarks.count - (raftFirst ? 1 : 0)
        for slot in max(raised, 0)..<max(landmarkSlots.count, raised) {
            let spot = landmarkSlots[slot]
            let kind = HarborState.landmark(at: slot, founder: state.founder).kind
            placements.append(Placement(id: "ruin-landmark-\(slot)", item: .ruinedLandmark(kind), position: ground(spot.x, spot.y), yaw: yaw(for: spot)))
        }

        let crates = campStage ? 0 : min(Int(min(state.weeksOfFood, 100) * cratesPerWeekOfFood), maxCratesShown)
        for i in 0..<crates {
            let x = pierRoot.x - 0.95 + Float(i % 4) * 0.17
            let z = pierRoot.z - 0.45 + Float((i / 4) % 2) * 0.17
            let level = Float(i / 8)
            var spot = ground(x, z)
            spot.y += level * 0.15
            placements.append(Placement(id: "crate-\(i)", item: .crate, position: spot, yaw: 0))
        }

        for branch in HarborBranch.allCases {
            let builds = state.branchBuilds.filter { $0.branch == branch }
            guard !builds.isEmpty, let center = isletCenters[branch] else { continue }
            placements.append(Placement(id: "islet-\(branch.rawValue)", item: .islet(branch), position: [center.x, 0, center.y], yaw: 0))
            for build in builds.prefix(isletSpots.count) {
                let spot = center + isletSpots[build.tier]
                placements.append(Placement(
                    id: "branch-\(build.id)",
                    item: .branch(branch, tier: build.tier),
                    position: ground(spot.x, spot.y),
                    yaw: yaw(for: spot)
                ))
            }
        }

        for (n, animal) in state.animals.enumerated().suffix(animalSpots.count) {
            let spot = animalSpots[n % animalSpots.count]
            placements.append(Placement(id: "animal-\(n)", item: .animal(animal), position: ground(spot.x, spot.y), yaw: yaw(for: spot)))
        }
        if let visitor = state.visitor {
            placements.append(Placement(id: "animal-\(state.animals.count)", item: .animal(visitor), position: ground(visitorSpot.x, visitorSpot.y), yaw: 0.3))
        }

        var walk = landSlots.prefix(max(min(landIndex, landSlots.count), 4)).map { ground($0.x + 0.3, $0.y + 0.3) }
        walk.append(ground(pierRoot.x, pierRoot.z - 0.3))
        walk.append(ground(-0.2, 1.2))
        for district in HarborLand.districts.prefix(stage) {
            walk += district.spots.prefix(3).map { ground($0.x + 0.33, $0.y + 0.1) }
        }
        if campStage {
            walk = campWalkSpots.map { ground($0.x, $0.y) }
        } else if state.camp != nil {
            walk.append(contentsOf: campWalkSpots.prefix(2).map { ground($0.x, $0.y) })
        }

        return HarborLayout(
            founder: state.founder,
            placements: placements,
            boats: boats,
            villagers: min(state.villagers, maxVillagersShown),
            workers: workers(state, placements: placements, stage: stage),
            sharks: state.sharks,
            walkSpots: walk,
            landStage: stage,
            repairs: campStage ? 0 : state.repairs,
            mended: mended
        )
    }
}

extension HarborLayout {
    /// Puts everyone ashore to work: hammering at the build, hauling the catch, bringing planks, minding the racks.
    fileprivate static func workers(_ state: HarborState, placements: [Placement], stage: Int) -> [HarborWorker] {
        let ashore = min(max(state.villagers - state.economy.fishers, 0), maxVillagersShown)
        var workers: [HarborWorker] = []

        func dry(_ p: SIMD2<Float>) -> Bool { groundHeight(x: p.x, z: p.y, stage: stage) > 0.03 }
        func dryPath(_ a: SIMD2<Float>, _ b: SIMD2<Float>) -> Bool {
            (0...10).allSatisfy { dry(a + (b - a) * Float($0) / 10) }
        }
        /// A dry place to stand beside something, starting on the side that faces the pier.
        func beside(_ p: SIMD3<Float>, turn: Float = 0, reach: Float = 0.36) -> SIMD2<Float>? {
            let center = SIMD2(p.x, p.z)
            let facing = atan2(pierRoot.x - p.x, pierRoot.z - 0.5 - p.z)
            return stride(from: Float(0), to: 2 * .pi, by: .pi / 4).lazy
                .map { center + SIMD2(sin(facing + turn + $0), cos(facing + turn + $0)) * reach }
                .first(where: dry)
        }
        func add(_ role: HarborEconomy.Role?, at stops: [SIMD2<Float>], facing: SIMD3<Float>? = nil, cargo: HarborWorker.Cargo? = nil) {
            guard workers.count < ashore else { return }
            workers.append(HarborWorker(role: role, stops: stops.map { onGround($0.x, $0.y, stage: stage) },
                                        facing: facing.map { SIMD2($0.x, $0.z) }, cargo: cargo))
        }

        let jobs = Dictionary(uniqueKeysWithValues: state.jobs.map { ($0.role, $0.count) })
        let site = placements.first { if case .scaffold = $0.item { true } else { false } }?.position
        let racks = placements.first { $0.item == .project(.dryingRack) || $0.item == .landmark(.smokehouse) }?.position
        let crates = SIMD2<Float>(pierRoot.x - 0.7, pierRoot.z - 0.62)

        if let site {
            for i in 0..<(jobs[.builder] ?? 0) {
                if let spot = beside(site, turn: Float(i) * 1.9) { add(.builder, at: [spot], facing: site) }
            }
        }
        // The trader brings planks up from the beach once there's spare fish to swap.
        if jobs[.trader] != nil {
            let end = site.flatMap { beside($0, turn: 0.9, reach: 0.45) }
            if let end, state.economy.isTrading, dryPath(crates, end) {
                add(.trader, at: [crates, end], cargo: .planks)
            } else {
                add(.trader, at: [crates], facing: pierRoot)
            }
        }
        // Someone meets the boats and carries the catch up to the racks, or to the village green.
        if state.economy.fishers > 0 {
            let landing = SIMD2<Float>(pierRoot.x, pierRoot.z - 0.3)
            let end = racks.flatMap { beside($0, turn: -0.7) } ?? SIMD2(-0.2, 1.2)
            if dryPath(landing, end) { add(nil, at: [landing, end], cargo: .fish) }
        }
        if jobs[.smoker] != nil, let racks, let spot = beside(racks) { add(.smoker, at: [spot], facing: racks) }
        if jobs[.lookout] != nil, let spot = beside(onGround(lookoutSpot.x, lookoutSpot.y), reach: 0.3) {
            add(.lookout, at: [spot], facing: [lookoutSpot.x * 3, 0, lookoutSpot.y * 3 + 3])
        }
        while workers.count < ashore { workers.append(HarborWorker(role: nil, stops: [], facing: nil, cargo: nil)) }
        return workers
    }
}

/// Someone ashore. No stops means they stroll; one means they stay at it; two means they haul between them.
struct HarborWorker: Equatable {
    enum Cargo: Equatable { case fish, planks }

    let role: HarborEconomy.Role?
    let stops: [SIMD3<Float>]
    /// What they look at while they work.
    let facing: SIMD2<Float>?
    /// Carried from the first stop to the second.
    let cargo: Cargo?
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
