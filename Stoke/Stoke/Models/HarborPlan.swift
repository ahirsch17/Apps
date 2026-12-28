import Foundation
import simd

/// The street plan of the base: the fortress in the middle, then square rings of plots, each with a wall around it.
/// Two avenues cross at the fortress and leave through a gate in every wall. Everything lines up and faces the sea.
enum HarborPlan {
    enum Role: Equatable { case home, work, landmark, defense }

    struct Plot: Equatable {
        let spot: SIMD2<Float>
        let ring: Int
        let role: Role
        /// The place it belongs to, counted from the first one after the repairs. Nil in the old village.
        var place: Int? = nil
    }

    static let rings = 9
    /// Half the width of a plot. Landmark plots on the outer corners are bigger, for things that take a month to raise.
    static let plotHalf: Float = 0.36
    static let cornerHalf: Float = 0.5
    static let avenueHalf: Float = 0.2
    /// The paved square the fortress stands on.
    static let plazaHalf: Float = 1.0

    /// How far out the middle of a ring's plots is.
    static func center(ring: Int) -> Float { ring <= 1 ? 1.42 : 2.38 + 1.3 * Float(ring - 2) }
    /// How far out the wall around a ring stands.
    static func wall(ring: Int) -> Float { center(ring: ring) + (ring <= 1 ? 0.48 : 0.46) }
    /// The strip of garden outside a wall, from the second on.
    static func belt(ring: Int) -> Float { center(ring: ring) + 0.7 }

    /// How much land has to be raised before a ring can be built on.
    static func stage(ring: Int) -> Int { max(0, 2 * (ring - 2)) }
    /// The outermost ring there is land for.
    static func openRings(stage: Int) -> Int { min(2 + max(stage, 0) / 2, rings) }
    /// Walls standing: the old village's two, then one more each time a new ring is properly lived in.
    static func walls(stage: Int) -> Int { min(2 + (max(stage, 0) - 1) / 2, rings) }

    // MARK: Plots

    /// Where plots sit along one half of a side, from the avenue out. The corner isn't included.
    private static func offsets(ring: Int) -> [Float] {
        switch ring {
        case 1: return [0.6]
        case 2: return [0.6, 1.49]
        default:
            let from: Float = 0.6, to = center(ring: ring) - 1
            let gaps = max(Int((to - from) / 0.82), 1)
            return (0...gaps).map { from + (to - from) * Float($0) / Float(gaps) }
        }
    }

    /// The front of the base first, and the middle of each row before its ends.
    private static func frontFirst(_ a: SIMD2<Float>, _ b: SIMD2<Float>) -> Bool {
        if abs(a.y - b.y) > 0.01 { return a.y > b.y }
        if abs(abs(a.x) - abs(b.x)) > 0.01 { return abs(a.x) < abs(b.x) }
        return a.x > b.x
    }

    private static func ringPlots(_ ring: Int) -> [Plot] {
        let c = center(ring: ring), corner = ring > 2 ? c - 0.08 : c
        let corners: [SIMD2<Float>] = [[corner, corner], [-corner, corner], [-corner, -corner], [corner, -corner]]
        var sides: [SIMD2<Float>] = []
        for o in offsets(ring: ring) {
            for s: Float in [1, -1] { sides += [[s * o, c], [s * o, -c], [c, s * o], [-c, s * o]] }
        }
        switch ring {
        case 1:
            return (sides + corners).sorted(by: frontFirst).map { Plot(spot: $0, ring: 1, role: .home) }
        case 2:
            let gate: Float = 0.6
            let guards: [SIMD2<Float>] = [[gate, c], [-gate, c]]
            let gates: [SIMD2<Float>] = [[c, gate], [-c, gate], [c, -gate], [-c, -gate], [gate, -c], [-gate, -c]]
            let work = sides.filter { p in !(guards + gates).contains { simd_distance($0, p) < 0.01 } }.sorted(by: frontFirst)
            return guards.map { Plot(spot: $0, ring: 2, role: .defense) } + (corners + gates).map { Plot(spot: $0, ring: 2, role: .landmark) }
                + work.map { Plot(spot: $0, ring: 2, role: .work) }
        default:
            // Round the ring from the front gate, so the plots of one place stand side by side.
            func along(_ p: SIMD2<Float>) -> Float {
                let a = atan2(p.x, p.y)
                return a < 0 ? a + 2 * .pi : a
            }
            return corners.map { Plot(spot: $0, ring: ring, role: .landmark) } + sides.sorted { along($0) < along($1) }.map { Plot(spot: $0, ring: ring, role: .work) }
        }
    }

    /// The first two rings as they are, then the outer ones handed out a place at a time: its workshops and homes
    /// side by side. The old village has room for the first place's workshops and the homes of the first three.
    static let plots: [Plot] = {
        let all = (1...rings).flatMap(ringPlots)
        let perPlace = (works: 4, homes: 3)
        var place = 1, given = 0
        return all.map { plot in
            guard plot.ring > 2, plot.role != .landmark else { return plot }
            let hasHomes = place >= 3
            // A workshop, then the house next to it.
            let role: Role = hasHomes && given % 2 == 1 ? .home : .work
            defer {
                given += 1
                if given == perPlace.works + (hasHomes ? perPlace.homes : 0) { place += 1; given = 0 }
            }
            return Plot(spot: plot.spot, ring: plot.ring, role: role, place: place)
        }
    }()
    /// The last place with plots of its own.
    static let lastPlace = plots.compactMap(\.place).max() ?? 0
    /// In the order they fill, so nothing already standing moves when something else goes up.
    static let homes = plots.filter { $0.role == .home }
    static let works = plots.filter { $0.role == .work }
    static let landmarks = plots.filter { $0.role == .landmark }
    static let guards = plots.filter { $0.role == .defense }

    static func half(_ plot: Plot) -> Float { plot.role == .landmark && plot.ring > 2 ? cornerHalf : plotHalf }

    /// Land needed for this many homes, workshops and landmark places. Each new ring comes with its land, and once a
    /// third of it is built on the island widens again to make room for its wall.
    static func stage(homes h: Int, works w: Int, landmarks l: Int) -> Int {
        var used = [Int](repeating: 0, count: rings + 1)
        for plot in homes.prefix(h) { used[plot.ring] += 1 }
        for plot in works.prefix(w) { used[plot.ring] += 1 }
        for plot in landmarks.prefix(l) { used[plot.ring] += 1 }
        var result = 0
        for ring in 3...rings where used[ring] > 0 {
            result = max(result, stage(ring: ring) + (used[ring] * 3 >= plotCounts[ring] ? 1 : 0))
        }
        return result
    }

    private static let plotCounts: [Int] = (0...rings).map { ring in plots.filter { $0.ring == ring }.count }

    /// Where the village's stores are stacked, just off the front avenue, in front of the houses, where the camera can see it.
    static let stockpile: SIMD2<Float> = [-0.62, 1.02]

    /// The big towers stand on the corners of the second wall.
    static let wallTowers: [SIMD2<Float>] = {
        let w = wall(ring: 2)
        return [[w, w], [-w, w], [w, -w], [-w, -w]]
    }()

    // MARK: Streets

    /// Paved, or open beach: places people can walk without going through a wall or a house.
    static func isStreet(_ p: SIMD2<Float>, stage: Int) -> Bool {
        if max(abs(p.x), abs(p.y)) < plazaHalf + 0.02 { return true }
        let grass = HarborLand.half(stage: stage)
        if p.y > grass + 0.05 { return true }
        return min(abs(p.x), abs(p.y)) < avenueHalf + 0.02 && max(abs(p.x), abs(p.y)) < grass + 0.06
    }

    /// Corners and gates people stroll between.
    static func crossings(stage: Int) -> [SIMD2<Float>] {
        let q: Float = 0.86
        // The front left corner of the square is where the stores are stacked.
        var spots: [SIMD2<Float>] = [[q, q], [q, -q], [-q, -q], [0, q], [0, -q], [q, 0], [-q, 0]]
        for ring in 1...walls(stage: stage) {
            let w = wall(ring: ring) + 0.2
            spots += [[0.06, w], [w, 0.06], [-w, -0.06], [-0.06, -w]]
            // The front avenue is the main street, so it's twice as busy.
            spots.append([-0.08, w - 0.7])
        }
        return spots
    }
}
