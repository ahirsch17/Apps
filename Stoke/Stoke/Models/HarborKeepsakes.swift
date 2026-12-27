import Foundation
import simd

/// Small things that turn up on the island as points come in: a flower bed, a hen, a lantern. Builds take longer and
/// longer to finish; these keep landing every few minutes, so one workout always changes the island several times.
/// Worked out from harbor points like everything else, so the same points always leave the same things in the same places.
enum HarborKeepsakes {
    enum Kind: Int, CaseIterable {
        case flowers, tree, hens, lantern, garden, goat, bench, pond

        /// What each visit adds: the thing itself, then two improvements in the same spot.
        func name(level: Int) -> String {
            let names = switch self {
            case .flowers: ["Flower bed", "Wildflowers", "Rose bushes"]
            case .tree: ["Young tree", "Taller tree", "Shade tree"]
            case .hens: ["Hen", "Second hen", "Chicks"]
            case .lantern: ["Lantern", "Second lantern", "Third lantern"]
            case .garden: ["Vegetable patch", "Bigger patch", "Pumpkins"]
            case .goat: ["Goat", "Second goat", "Kid goat"]
            case .bench: ["Bench", "Potted plants", "Parasol"]
            case .pond: ["Pond", "Ducks", "Water lilies"]
            }
            return names[min(max(level, 1), names.count) - 1]
        }

        /// Once a spot is fully grown, later visits change what grows or stands there. Goes round and round.
        func name(look: Int) -> String {
            let names = switch self {
            case .flowers: ["Red flowers", "White flowers", "Yellow flowers", "Pink flowers"]
            case .tree: ["Blossom tree", "Autumn tree", "Golden tree", "Red tree"]
            case .hens: ["Black hens", "Golden hens", "Gray hens", "Brown hens"]
            case .lantern: ["Red lanterns", "Blue lanterns", "Green lanterns", "Yellow lanterns"]
            case .garden: ["Tomatoes", "Squash", "Cauliflower", "Beets"]
            case .goat: ["Black goats", "Brown goats", "Gray goats", "Golden goats"]
            case .bench: ["Blue bench", "Red bench", "Green bench", "Yellow bench"]
            case .pond: ["White ducks", "Brown ducks", "Gray ducks", "Black ducks"]
            }
            return names[(max(look, 1) - 1) % names.count]
        }
    }

    struct Placed: Equatable {
        /// Which spot it stands on. Stable for the life of the island.
        let index: Int
        let kind: Kind
        let level: Int
        let spot: SIMD2<Float>
        /// 0 is how it first grew. After that it counts up, one for each new look.
        var look = 0
    }

    /// At an easy pace this is 15 minutes, at tempo about 8, going hard 5.
    static let pointsEach = 15.0
    static let maxLevel = 3
    static let mainSpotCount = 24
    static let districtSpotCount = 8

    static func earned(points: Double) -> Int { max(Int(((points + 1e-9) / pointsEach).rounded(.down)), 0) }

    // MARK: Where they stand

    /// Free ground between the builds on the first island, nearest the pier first.
    static let mainSpots: [SIMD2<Float>] = {
        var taken: [(p: SIMD2<Float>, r: Float)] = HarborLayout.landSlots.map { ($0, 0.42) }
        taken += HarborLayout.landmarkSlots.map { ($0, 0.44) }
        taken += [HarborLayout.craftsSpot, HarborLayout.hullSpot, HarborLayout.wreckageSpot, HarborLayout.campfireSpot, HarborLayout.leanToSpot, HarborLayout.raftSpot].map { ($0, 0.4) }
        taken += [HarborLayout.lookoutSpot, HarborLayout.signalTowerSpot, HarborLayout.fishingSpot].map { ($0, 0.32) }
        taken.append(([HarborLayout.pierRoot.x, HarborLayout.pierRoot.z - 0.1], 0.4))
        taken += [SIMD2<Float>(-0.35, 1.98), SIMD2<Float>(0, 1.98)].map { ($0, 0.26) }
        return open(on: HarborLand.main, step: 0.11, spacing: 0.36, limit: mainSpotCount, toward: [0, 1.0], taken: taken)
    }()

    private static let districtSpots: [[SIMD2<Float>]] = HarborLand.districts.map { district in
        let near = district.spots.map { (p: $0, r: Float(0.3)) }
        return open(on: district.mass, step: 0.12, spacing: 0.4, limit: districtSpotCount, toward: .zero, taken: near)
    }

    private static func open(on mass: LandMass, step: Float, spacing: Float, limit: Int, toward: SIMD2<Float>, taken: [(p: SIMD2<Float>, r: Float)]) -> [SIMD2<Float>] {
        let reach = Int(mass.grass.radius * 1.4 / step)
        var candidates: [SIMD2<Float>] = []
        for row in -reach...reach {
            for column in -reach...reach {
                let p = mass.center + SIMD2(Float(column), Float(row)) * step
                let l = p - mass.center
                guard let h = mass.grass.height(l.x, l.y), h > 0.12, h > (mass.sand.height(l.x, l.y) ?? -1) + 0.04,
                      !HarborLand.isBoatLane(p),
                      !taken.contains(where: { simd_distance($0.p, p) < $0.r }),
                      !HarborLayout.isletCenters.values.contains(where: { simd_distance($0, p) < HarborLayout.isletRadius + 0.2 })
                else { continue }
                candidates.append(p)
            }
        }
        candidates.sort { simd_distance_squared($0, toward) < simd_distance_squared($1, toward) }
        var result: [SIMD2<Float>] = []
        for p in candidates where result.count < limit && !result.contains(where: { simd_distance($0, p) < spacing }) { result.append(p) }
        return result
    }

    /// Spots in a district, for the terrain to keep its own trees off.
    static func spots(inDistrict index: Int) -> [SIMD2<Float>] { index < districtSpots.count ? districtSpots[index] : [] }

    // MARK: What's there

    /// The `n`th thing to turn up (from 0), whatever land is up. Three rounds of the first island, then of each district.
    static func item(_ n: Int) -> (placed: Placed, district: Int?)? {
        var n = n, base = 0
        for (section, spots) in ([mainSpots] + districtSpots).enumerated() {
            if n < spots.count * maxLevel {
                let index = n % spots.count
                let kind = Kind.allCases[(base + index) % Kind.allCases.count]
                return (Placed(index: base + index, kind: kind, level: n / spots.count + 1, spot: spots[index]), section == 0 ? nil : section - 1)
            }
            n -= spots.count * maxLevel
            base += spots.count
        }
        return nil
    }

    /// What the `n`th one is called on land raised this far. There is always a next one.
    static func name(_ n: Int, stage: Int) -> String? {
        if n < capacity(stage: stage), let item = item(n) { return item.placed.kind.name(level: item.placed.level) }
        guard n >= grownAt, !mainSpots.isEmpty else { return nil }
        let kind = Kind.allCases[(n % mainSpots.count) % Kind.allCases.count]
        return kind.name(look: (n - grownAt) / mainSpots.count + 1)
    }

    /// By here everything on the first island is fully grown. From then on each one also gives an old spot a new look,
    /// whether or not there's fresh land for it, so raising land never undoes a look.
    private static var grownAt: Int { mainSpots.count * maxLevel }

    /// How many can stand on the land raised so far.
    static func capacity(stage: Int) -> Int {
        (mainSpots.count + districtSpots.prefix(max(stage, 0)).reduce(0) { $0 + $1.count }) * maxLevel
    }

    static func placed(points: Double, stage: Int) -> [Placed] {
        var bySpot: [Int: Placed] = [:]
        for n in 0..<min(earned(points: points), capacity(stage: stage)) {
            if let item = item(n) { bySpot[item.placed.index] = item.placed }
        }
        let looks = earned(points: points) - grownAt
        if looks > 0 {
            for index in mainSpots.indices where looks > index {
                bySpot[index]?.look = (looks - index - 1) / mainSpots.count + 1
            }
        }
        return bySpot.values.sorted { $0.index < $1.index }
    }
}

/// Marks past the weekly goal, each worth a chest, so the points after it still lead somewhere.
enum GoalMarks {
    static let maxMarks = 10

    /// Small wins on the way to the weekly goal.
    static let checkpoints: [(share: Double, name: String)] = [
        (0.25, "A quarter of your goal"), (0.5, "Halfway to your goal"), (0.75, "Three quarters of your goal"),
    ]

    /// Checkpoints behind you this week.
    static func checkpointsPassed(points: Double, target: Int) -> Int {
        guard target > 0 else { return 0 }
        return checkpoints.filter { points + 1e-9 >= $0.share * Double(target) }.count
    }

    static func step(target: Int) -> Int { max(Int((Double(target) * 0.5).rounded()), 30) }

    static func reached(points: Double, target: Int) -> Int {
        guard target > 0, points + 1e-9 >= Double(target) else { return 0 }
        return min(Int((points + 1e-9 - Double(target)) / Double(step(target: target))), maxMarks)
    }

    /// The next number to aim for: the goal itself, then each mark. Nil once every mark is passed.
    static func next(points: Double, target: Int) -> Int? {
        guard target > 0 else { return nil }
        if points + 1e-9 < Double(target) { return target }
        let done = reached(points: points, target: target)
        return done < maxMarks ? target + (done + 1) * step(target: target) : nil
    }

    /// How far from the last mark to the next, 0...1.
    static func fraction(points: Double, target: Int) -> Double {
        guard let next = next(points: points, target: target) else { return target > 0 ? 1 : 0 }
        guard next > target else { return min(max(points / Double(next), 0), 1) }
        let step = Double(step(target: target))
        return min(max((points - (Double(next) - step)) / step, 0), 1)
    }
}

extension HarborState {
    /// Everything this week's next points will bring, soonest first, by the week total that brings it.
    /// Extra planks from trade or chests can only make a build come sooner than this says.
    func milestones(weekPoints: Double, target: Int, limit: Int = 14) -> [HarborMilestone] {
        var list: [HarborMilestone] = []
        let harbor = defenses.points
        // Where harbor points sit on this week's count: they start once the camp is finished.
        var offset = weekPoints - harbor
        if let camp, isCampStage {
            offset = camp.cost
            for step in ShipwreckCamp.Step.allCases {
                if let need = ShipwreckCamp.thresholds[step], need > weekPoints, need <= camp.cost {
                    list.append(HarborMilestone(at: need, name: camp.name(step)))
                }
            }
        }
        var planks = Double(planksToGo) - nextPlankFraction
        for index in currentProject.index..<(currentProject.index + 6) {
            list.append(HarborMilestone(at: offset + harbor + planks, name: Self.project(at: index, founder: founder).name))
            planks += Double(Self.plankCost(at: index + 1))
        }
        let stage = HarborLayout.landStage(of: self)
        let have = HarborKeepsakes.earned(points: harbor)
        for n in have..<(have + 8) {
            if let name = HarborKeepsakes.name(n, stage: stage) {
                list.append(HarborMilestone(at: offset + Double(n + 1) * HarborKeepsakes.pointsEach, name: name))
            }
        }
        if let next = defenses.next {
            list.append(HarborMilestone(at: offset + HarborDefenses.thresholds[next.rawValue], name: next.name))
        }
        for checkpoint in GoalMarks.checkpoints where target > 0 {
            list.append(HarborMilestone(at: checkpoint.share * Double(target), name: checkpoint.name))
        }
        if let mark = GoalMarks.next(points: weekPoints, target: target) {
            list.append(HarborMilestone(at: Double(mark), name: mark == target ? nextLandmark.name : "Bonus chest"))
        }
        return Array(list.filter { $0.at > weekPoints }.sorted { $0.at < $1.at }.prefix(limit))
    }
}
