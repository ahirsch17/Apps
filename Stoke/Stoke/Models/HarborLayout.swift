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
            /// A patch of land under a build that didn't fit on the main island.
            case mound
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
    let sharks: Int
    /// Points villagers stroll between.
    let walkSpots: [SIMD3<Float>]

    static let maxVillagersShown = 14
    static let maxCratesShown = 16
    static let fishPerCrate = 10
    static let islandRadius: Float = 2.7

    // MARK: Ground

    /// Height of the island's top at a point, or 0 (the sea) off the island.
    static func groundHeight(x: Float, z: Float) -> Float {
        let r2 = x * x + z * z
        let grassR: Float = 2.7, grassH: Float = 0.5, grassY: Float = -0.1
        let sandR: Float = 3.1, sandH: Float = 0.4, sandY: Float = -0.15
        var height: Float = 0
        if r2 < sandR * sandR { height = max(height, sandY + sandH * (1 - r2 / (sandR * sandR)).squareRoot()) }
        if r2 < grassR * grassR { height = max(height, grassY + grassH * (1 - r2 / (grassR * grassR)).squareRoot()) }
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

    static func onGround(_ x: Float, _ z: Float) -> SIMD3<Float> {
        SIMD3(x, groundHeight(x: x, z: z), z)
    }

    // MARK: Slots

    /// Spots on the island for everyday builds, filled in order. At least 0.6 apart and clear of landmarks.
    static let landSlots: [SIMD2<Float>] = [
        [-1.1, 0.8], [-0.5, -0.4], [0.6, -1.0], [1.2, 0.0], [-1.3, -0.6], [-0.3, -1.4],
        [0.6, 0.9], [-0.4, 0.5], [1.25, -0.95], [-1.0, -1.3], [0.1, -0.45], [-1.6, 0.1],
    ]

    /// Spots around the rim for landmarks, one per goal week.
    static let landmarkSlots: [SIMD2<Float>] = [
        [2.0, -1.2], [-2.1, 0.6], [-1.9, -1.4], [0.3, -2.2], [1.9, 1.0],
        [-0.9, -2.2], [1.3, -2.0], [-2.3, -0.4], [-1.4, 1.6], [2.3, 0.0],
    ]

    /// Past the first island, builds and landmarks each get a small mound of land, spiralling outward.
    /// Builds take the even spots and landmarks the odd ones, so neither shifts when the other grows.
    static func overflowSpot(_ index: Int) -> SIMD2<Float> { overflowSpots[2 * index] }
    static func overflowLandmarkSpot(_ index: Int) -> SIMD2<Float> { overflowSpots[2 * index + 1] }

    static let moundRadius: Float = 0.42
    /// Ground height on top of a mound.
    static let moundTop: Float = 0.16

    /// Sunflower-spiral spots (golden angle, even density, about a metre apart) clear of the side-quest
    /// islets and of the boats' loops off the pier. Dense so a long history stays in view.
    private static let overflowSpots: [SIMD2<Float>] = {
        var spots: [SIMD2<Float>] = []
        var k = 0
        let goldenAngle = Float.pi * (3 - Float(5).squareRoot())
        while spots.count < 2400 {
            let angle = Float(k) * goldenAngle + 0.4
            let radius = (3.9 * 3.9 + 0.4 * Float(k)).squareRoot()
            let spot = SIMD2(cos(angle) * radius, sin(angle) * radius)
            k += 1
            let nearIslet = isletCenters.values.contains { simd_distance($0, spot) < isletRadius + moundRadius + 0.2 }
            let inBoatLanes = spot.x > -3.4 && spot.x < 4.6 && spot.y > 1.8
            if !nearIslet && !inBoatLanes { spots.append(spot) }
        }
        return spots
    }()

    // MARK: Shipwreck camp and defenses

    /// The camp sits on the front-left beach, clear of build and landmark slots, the pier and the boat lanes.
    static let hullSpot: SIMD2<Float> = [-1.85, 2.35]
    static let wreckageSpot: SIMD2<Float> = [-1.3, 2.55]
    static let campfireSpot: SIMD2<Float> = [-0.95, 2.1]
    static let leanToSpot: SIMD2<Float> = [-0.5, 1.72]
    static let fishingSpot: SIMD2<Float> = [-2.55, 1.25]
    static let raftSpot: SIMD2<Float> = [-0.62, 2.68]
    static let campWalkSpots: [SIMD2<Float>] = [[-1.0, 1.8], [-0.7, 2.25], [-1.45, 2.05], [-0.3, 2.1], [-2.15, 1.5]]

    /// Lookout on the right-hand shore, nets across the water beyond it, the tower on the headland behind.
    static let lookoutSpot: SIMD2<Float> = [2.55, 0.85]
    static let netsCenter: SIMD2<Float> = [3.35, 0.95]
    static let signalTowerSpot: SIMD2<Float> = [2.45, -0.72]

    static let pierRoot: SIMD3<Float> = [0.6, 0.12, 2.35]
    static let pierLength: Float = 1.5
    static let craftsSpot: SIMD2<Float> = [0.15, 1.45]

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
        var overflowIndex = 0
        var boats: [HarborBoat] = []

        func nextLandSpot() -> SIMD2<Float> {
            defer { landIndex += 1 }
            if landIndex < landSlots.count { return landSlots[landIndex] }
            defer { overflowIndex += 1 }
            return overflowSpot(overflowIndex)
        }

        /// Ground at `spot`, adding a mound first when it's out in the water.
        func land(_ spot: SIMD2<Float>, id: String) -> SIMD3<Float> {
            let ground = onGround(spot.x, spot.y)
            guard ground.y <= 0 else { return ground }
            placements.append(Placement(id: "mound-\(id)", item: .mound, position: [spot.x, 0, spot.y], yaw: 0))
            return [spot.x, moundTop, spot.y]
        }

        func yaw(for spot: SIMD2<Float>) -> Float {
            // Face roughly toward the harbor mouth (the camera side), with a little variety.
            atan2(-spot.x, 3 - spot.y) + Float((Int(abs(spot.x * 10)) % 3) - 1) * 0.12
        }

        let campStage = state.isCampStage
        if let camp = state.camp {
            func put(_ id: String, _ item: Placement.Item, _ spot: SIMD2<Float>, yaw: Float) {
                placements.append(Placement(id: id, item: item, position: onGround(spot.x, spot.y), yaw: yaw))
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
                let position: SIMD3<Float> = kind == .nets ? [spot.x, 0, spot.y] : onGround(spot.x, spot.y)
                placements.append(Placement(id: "defense-\(kind.rawValue)", item: .defense(kind), position: position, yaw: kind == .nets ? 0 : yaw(for: spot)))
            }
        }

        for project in state.completedProjects where !campStage {
            switch project.kind {
            case .pier:
                placements.append(Placement(id: "project-\(project.index)", item: .project(.pier), position: pierRoot, yaw: 0))
            case .rowboat, .fishingBoat, .sailboat:
                boats.append(HarborBoat(index: boats.count, kind: project.kind, mooring: mooring(boats.count)))
            default:
                let spot = nextLandSpot()
                let id = "project-\(project.index)"
                placements.append(Placement(
                    id: id,
                    item: .project(project.kind),
                    position: land(spot, id: id),
                    yaw: yaw(for: spot)
                ))
            }
        }

        let current = state.currentProject
        if !campStage {
        let scaffoldPosition: SIMD3<Float>
        var scaffoldYaw: Float = 0
        switch current.kind {
        case .pier:
            scaffoldPosition = pierRoot
        case .rowboat, .fishingBoat, .sailboat:
            // Boats are built on the beach beside the pier, then launched.
            scaffoldPosition = onGround(craftsSpot.x, craftsSpot.y)
        default:
            let spot = landIndex < landSlots.count ? landSlots[landIndex] : overflowSpot(overflowIndex)
            scaffoldPosition = land(spot, id: "scaffold-\(current.index)")
            scaffoldYaw = yaw(for: spot)
        }
        placements.append(Placement(
            id: "scaffold-\(current.index)",
            item: .scaffold(current.kind, fraction: state.projectFraction),
            position: scaffoldPosition,
            yaw: scaffoldYaw
        ))
        }
        let raftFirst = state.landmarks.first?.kind == .raft

        for landmark in state.landmarks {
            // A raft rests on the beach where it was built; the landmarks after it keep the usual slots.
            let slot = raftFirst ? landmark.index - 1 : landmark.index
            let spot = landmark.kind == .raft ? raftSpot
                : slot < landmarkSlots.count ? landmarkSlots[slot]
                : overflowLandmarkSpot(slot - landmarkSlots.count)
            placements.append(Placement(
                id: "landmark-\(landmark.index)",
                item: .landmark(landmark.kind),
                position: land(spot, id: "landmark-\(landmark.index)"),
                yaw: landmark.kind == .raft ? 0.25 : yaw(for: spot)
            ))
        }

        let crates = campStage ? 0 : min(state.fish / fishPerCrate, maxCratesShown)
        for i in 0..<crates {
            let x = pierRoot.x - 0.95 + Float(i % 4) * 0.17
            let z = pierRoot.z - 0.45 + Float((i / 4) % 2) * 0.17
            let level = Float(i / 8)
            var spot = onGround(x, z)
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
                    position: onGround(spot.x, spot.y),
                    yaw: yaw(for: spot)
                ))
            }
        }

        var walk = landSlots.prefix(max(landIndex, 4)).map { onGround($0.x + 0.3, $0.y + 0.3) }
        walk.append(onGround(pierRoot.x, pierRoot.z - 0.3))
        walk.append(onGround(-0.2, 1.2))
        if campStage {
            walk = campWalkSpots.map { onGround($0.x, $0.y) }
        } else if state.camp != nil {
            walk.append(contentsOf: campWalkSpots.prefix(2).map { onGround($0.x, $0.y) })
        }

        return HarborLayout(
            founder: state.founder,
            placements: placements,
            boats: boats,
            villagers: min(state.villagers, maxVillagersShown),
            sharks: state.sharks,
            walkSpots: walk
        )
    }
}

struct HarborBoat: Equatable {
    let index: Int
    let kind: HarborProject.Kind
    let mooring: SIMD3<Float>

    /// Boats take turns at sea: odd boats are out fishing on a slow loop while even ones rest, then they swap.
    static let tripSeconds: Double = 90

    /// Where in its trip cycle this boat starts. Boats on the same side of the pier leave half a cycle
    /// apart, so they are never out on their overlapping loops at the same time.
    var phaseOffset: Double {
        Double(index / 2) * 0.5 + Double(index % 2) * 0.25
    }
}
