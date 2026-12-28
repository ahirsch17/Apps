import RealityKit
import simd

/// The ground everything stands on: a flat square island with a beach, painted with the streets and plots of
/// `HarborPlan`, plus the side-quest islands. Heights come from `HarborLand`, the same ones the layout uses.
@MainActor
enum IslandTerrain {
    /// How far the land has recovered at a point, 0 (dry and dead) to 1 (green).
    struct Health: Equatable {
        var repairs: Int
        var mended: [SIMD2<Float>]

        /// Once the whole village is mended it's green everywhere, so single places stop mattering.
        init(repairs: Int, mended: [SIMD2<Float>]) {
            self.repairs = repairs
            self.mended = repairs >= HarborState.repairCount ? [] : mended
        }

        static let full = Health(repairs: HarborState.repairCount, mended: [])

        func at(_ p: SIMD2<Float>) -> Float {
            if repairs >= HarborState.repairCount { return 1 }
            var v = pow(Float(repairs) / Float(HarborState.repairCount), 1.3)
            for spot in mended {
                let t = max(0, 1 - simd_distance(spot, p) / 1.15)
                v += t * t * (3 - 2 * t) * 1.1
            }
            return min(v, 1)
        }
    }

    static func grassSwatch(_ founder: HarborFounder?) -> IslandSwatch {
        switch founder {
        case .builder: .meadow
        case .ranger: .forest
        default: .grass
        }
    }

    // MARK: Colors

    private static let dryGrass = SIMD3<Float>(0.67, 0.59, 0.42)
    private static let deadGrass = SIMD3<Float>(0.57, 0.49, 0.37)

    /// The color of the ground: parched and patchy where nothing's mended, the founder's green where it is.
    static func groundColor(_ p: SIMD2<Float>, green: SIMD3<Float>, health: Health) -> SIMD3<Float> {
        let n = sin(p.x * 2.3 + 1.1) * cos(p.y * 1.9 - 0.4) * 0.6 + sin(p.x * 5.1 - p.y * 4.3) * 0.4
        // The edge between dry and green is ragged, so recovery creeps instead of drawing a circle.
        var v = health.at(p)
        if v < 1 { v = max(0, min(1, v + n * 0.14)) }
        v = v * v * (3 - 2 * v)
        // Mown in squares, so the grid shows even where nothing is built.
        let mown: Float = (Int((p.x / 0.41).rounded(.down)) + Int((p.y / 0.41).rounded(.down))) & 1 == 0 ? 1.025 : 0.975
        let dry = simd_mix(dryGrass, deadGrass, SIMD3(repeating: 0.5 + n * 0.5))
        return simd_mix(dry, green * mown, SIMD3(repeating: v))
    }

    /// How a place's ground looks: its color, how strongly it covers the grass, and the pattern worked into it.
    private enum Pattern { case plain, rows, checks, speckle, rings }
    private static func ground(place: Int) -> (color: SIMD3<Float>, pattern: Pattern) {
        switch place % HarborChapter.all.count {
        case 0: ([0.55, 0.72, 0.36], .rows)        // orchard: mown alleys
        case 1: ([0.86, 0.72, 0.38], .rows)        // hill farm: stubble and furrows
        case 2: ([0.66, 0.63, 0.60], .checks)      // craft lane: cobbles
        case 3: ([0.88, 0.70, 0.52], .plain)       // schoolyard: swept clay
        case 4: ([0.72, 0.84, 0.80], .rings)       // hot springs: raked pale gravel
        case 5: ([0.60, 0.50, 0.40], .rows)        // vineyard: dark soil
        case 6: ([0.95, 0.80, 0.58], .checks)      // fairground: sawdust and boards
        case 7: ([0.40, 0.52, 0.56], .speckle)     // star hill: blue heather
        case 8: ([0.74, 0.66, 0.54], .checks)      // old port: decking
        case 9: ([0.62, 0.76, 0.46], .speckle)     // rose gardens: petals on the lawn
        case 10: ([0.72, 0.56, 0.40], .speckle)    // stables: straw
        default: ([0.78, 0.70, 0.84], .checks)     // arts quarter: painted tiles
        }
    }

    private static func placeColor(_ place: Int, at p: SIMD2<Float>) -> SIMD3<Float> {
        let (color, pattern) = ground(place: place)
        let fleck = sin(p.x * 91.7 + p.y * 47.3) * cos(p.y * 83.1 - p.x * 29.9)
        switch pattern {
        case .plain: return color * (1 + 0.03 * fleck)
        case .rows: return color * (sin(p.x * 52) > 0 ? 1.06 : 0.9)
        case .checks: return color * ((Int((p.x / 0.11).rounded(.down)) + Int((p.y / 0.11).rounded(.down))) & 1 == 0 ? 1.05 : 0.93)
        case .rings: return color * (sin(simd_length(p - SIMD2((p.x / 0.8).rounded(), (p.y / 0.8).rounded()) * 0.8) * 60) > 0 ? 1.04 : 0.94)
        case .speckle:
            guard fleck > 0.62 else { return color }
            return place % HarborChapter.all.count == 9 ? [0.92, 0.55, 0.60] : place % HarborChapter.all.count == 10 ? [0.90, 0.76, 0.46] : [0.66, 0.62, 0.82]
        }
    }

    private static func paving(_ founder: HarborFounder?) -> SIMD3<Float> {
        switch founder {
        case .builder: [0.86, 0.82, 0.74]
        case .ranger: [0.76, 0.62, 0.45]
        default: [0.90, 0.82, 0.66]
        }
    }

    /// Streets and plots over the grass. `soft` is the width of a pixel, for clean edges.
    private static func paved(_ p: SIMD2<Float>, over ground: SIMD3<Float>, stone: SIMD3<Float>, plots: [HarborPlan.Plot], places: [Int], health: Health, soft: Float) -> SIMD3<Float> {
        func cover(_ inside: Float) -> Float { min(max(inside / soft + 0.5, 0), 1) }
        let far = max(abs(p.x), abs(p.y))
        // One main street in from the sea, and the square the fortress stands on. The other ways stay grass,
        // so the base doesn't read as a grid of crossings.
        let front = p.y > -0.04 ? cover(HarborPlan.avenueHalf - abs(p.x)) : 0
        let street = max(front, cover(HarborPlan.plazaHalf - far))
        // Until the village is mended the old paving is half lost under dirt.
        let kept = 0.45 + 0.55 * health.at(p)
        var c = ground
        if street > 0 {
            // Slabs with a darker line between them, laid in courses.
            let size: Float = 0.2
            let row = (p.y / size).rounded(.down)
            let q = SIMD2(p.x / size + (Int(row) & 1 == 0 ? 0 : 0.5), p.y / size)
            let inSlab = simd_abs(q - SIMD2(q.x.rounded(.down), q.y.rounded(.down)) - 0.5)
            let line = max(inSlab.x, inSlab.y) > 0.46 ? Float(0.88) : 1
            let shade = 1 + 0.035 * sin(q.x.rounded(.down) * 12.9 + row * 78.2)
            c = simd_mix(c, stone * line * shade, SIMD3(repeating: street * kept))
            let edge = min(abs(HarborPlan.avenueHalf - abs(p.x)) + (far < HarborPlan.plazaHalf ? 1 : 0), abs(HarborPlan.plazaHalf - far) + (abs(p.x) < HarborPlan.avenueHalf ? 1 : 0))
            if edge < 0.022 { c = simd_mix(c, stone * 0.8, SIMD3(repeating: kept)) }
        }
        // A place's ground runs on between its plots, so each one reads as a block of its own.
        for plot in plots {
            guard let place = plot.place else { continue }
            let d = simd_abs(p - plot.spot), out = max(d.x, d.y), reach = HarborPlan.plotHalf + 0.09
            guard street < 0.5, out < reach + soft else { continue }
            c = simd_mix(c, placeColor(places.indices.contains(place) ? places[place] : place, at: p), SIMD3(repeating: cover(reach - out) * 0.45))
        }
        // A soft worn patch under each building, with no hard square around the plot.
        for plot in plots {
            let d = simd_abs(p - plot.spot), out = max(d.x, d.y), half = HarborPlan.half(plot) * 0.72
            guard out < half + soft else { continue }
            let earth = SIMD3<Float>(0.72, 0.66, 0.48)
            c = simd_mix(c, earth, SIMD3(repeating: cover(half - out) * 0.28 * health.at(p)))
        }
        return c
    }

    // MARK: Meshes

    /// A slab's surface as rings from the middle out: how far along, and how high.
    private static func rings(_ mesh: inout IslandMesh, _ slab: LandSlab, _ rows: [(reach: Float, y: Float)], columns: Int, paint: ((Int) -> IslandPaint)? = nil) {
        let edges = (0..<columns).map { slab.edge(Float($0) / Float(columns) * 2 * .pi) }
        mesh.surface(rows: rows.count, columns: columns, wrap: true, point: { i, j in
            let a = Float(j) / Float(columns) * 2 * .pi, r = edges[j % columns] * rows[i].reach
            return SIMD3(slab.center.x + cos(a) * r, rows[i].y, slab.center.y + sin(a) * r)
        }, paintFor: paint.map { paint in { i, _ in paint(i) } })
    }

    /// Beach sloping into the water.
    private static func sand(_ mesh: inout IslandMesh, _ slab: LandSlab, columns: Int) {
        let half = min(slab.half.x, slab.half.y), top = HarborLand.sandHeight
        func at(_ d: Float) -> Float { 1 - d / half }
        rings(&mesh, slab, [(0, top), (at(0.3), top), (at(0.2), top * 0.89), (at(0.12), top * 0.64), (at(0.05), top * 0.3), (1, 0.002), (at(-0.12), -0.07)], columns: columns) {
            IslandPaint($0 >= 4 ? .sandWet : .sand, 3)
        }
    }

    /// The bank the grass sits on, so the island reads as one thick block.
    private static func bank(_ mesh: inout IslandMesh, _ slab: LandSlab, columns: Int) {
        let half = slab.half.x, top = HarborLand.grassHeight
        rings(&mesh, slab, [(1 - 0.004 / half, top - 0.03), (1, top - 0.05), (1 + 0.02 / half, 0.03)], columns: columns) { _ in IslandPaint(.earth, 4) }
    }

    /// The flat grass top with its own painted texture.
    private static func lawn(_ slab: LandSlab, columns: Int, texels: Int, color: (SIMD2<Float>, Float) -> SIMD3<Float>) -> ModelEntity {
        var mesh = IslandMesh()
        let half = slab.half.x, top = HarborLand.grassHeight
        rings(&mesh, slab, [(0, top), (0.5, top), (1 - 0.05 / half, top), (1 - 0.015 / half, top - 0.008), (1, top - 0.032)], columns: columns)
        let reach = half * 1.02, texel = reach * 2 / Float(texels)
        var pixels = [UInt8](repeating: 255, count: texels * texels * 4)
        for y in 0..<texels {
            for x in 0..<texels {
                let p = slab.center + SIMD2(Float(x) + 0.5, Float(y) + 0.5) * texel - reach
                let c = simd_clamp(color(p, texel), .zero, .one) * 255
                let i = (y * texels + x) * 4
                pixels[i] = UInt8(c.x)
                pixels[i + 1] = UInt8(c.y)
                pixels[i + 2] = UInt8(c.z)
            }
        }
        var material = PhysicallyBasedMaterial()
        if let image = IslandImages.cgImage(width: texels, height: texels, rgba: pixels), let texture = IslandImages.texture(image, mipmaps: true) {
            material.baseColor = .init(tint: .white, texture: .init(texture))
        }
        material.roughness = .init(floatLiteral: 0.9)
        material.metallic = .init(floatLiteral: 0)
        material.specular = .init(floatLiteral: 0.2)
        let middle = slab.center
        return mesh.entity(name: "grass", material: material) { SIMD2(($0.x - middle.x) / reach * 0.5 + 0.5, 0.5 - ($0.z - middle.y) / reach * 0.5) }
    }

    /// The whole island at a size.
    static func island(founder: HarborFounder?, health: Health, stage: Int, places: [Int] = []) -> Entity {
        let root = Entity()
        root.name = "island"
        let grass = HarborLand.grass(stage: stage), green = grassSwatch(founder).color, stone = paving(founder)
        let open = HarborPlan.openRings(stage: stage)
        let plots = HarborPlan.plots.prefix { $0.ring <= open }
        // Plots by the row they're in, so each pixel only looks at the few that could cover it.
        let rowSize: Float = 0.5, rows = Int(grass.half.x / rowSize) + 2
        let byRow = (-rows...rows).map { row in
            plots.filter { abs($0.spot.y - (Float(row) + 0.5) * rowSize) < HarborPlan.half($0) + rowSize / 2 + 0.15 }
        }
        root.addChild(lawn(grass, columns: 160, texels: stage < 5 ? 512 : 1024) { p, texel in
            let row = min(max(Int((p.y / rowSize).rounded(.down)) + rows, 0), byRow.count - 1)
            return paved(p, over: groundColor(p, green: green, health: health), stone: stone, plots: byRow[row], places: places, health: health, soft: texel * 1.4)
        })
        var mesh = IslandMesh()
        sand(&mesh, HarborLand.sand(stage: stage), columns: 160)
        bank(&mesh, grass, columns: 160)
        IslandScatter.decorate(&mesh, founder: founder, health: health, stage: stage)
        root.addChild(mesh.entity(name: "island-mesh"))
        return root
    }

    /// A side-quest island, in its own coordinates, with the bridge back to the avenue it faces.
    static func islet(_ branch: HarborBranch, founder: HarborFounder?) -> Entity {
        let half = HarborLand.isletHalf
        let beach = LandSlab(half: [half, half]), grass = beach.grown(-0.12)
        let root = Entity()
        root.name = "islet"
        let green = grassSwatch(founder).color, stone = paving(founder)
        root.addChild(lawn(grass, columns: 64, texels: 96) { p, texel in
            let a = simd_abs(p), base = groundColor(p, green: green, health: .full)
            return min(a.x, a.y) < 0.09 ? stone : base
        })
        var mesh = IslandMesh()
        sand(&mesh, beach, columns: 64)
        bank(&mesh, grass, columns: 64)
        var rng = IslandRandom("islet-\(branch.rawValue)")
        // The way home: +x from the shipyard, -x from the training ground, +z from the market.
        let turn: Float = switch branch { case .shipyard: .pi / 2; case .trainingGround: -.pi / 2; case .market: 0 }
        mesh.with(xf(0, 0, 0, yaw: turn)) { m in
            let from = half - 0.14, length = HarborLand.isletGap + 0.6, planks = 13
            for k in 0..<planks {
                m.paint(.wood, rng.shade(2))
                m.box([0.28, 0.03, length / Float(planks) * 0.86], at: xf(0, 0.17, from + (Float(k) + 0.5) * length / Float(planks)), radius: 0.005)
            }
            m.paint(.woodDark, 2)
            for s: Float in [-1, 1] {
                m.box([0.03, 0.03, length], at: xf(s * 0.1, 0.14, from + length / 2))
                for k in 0..<4 { m.cylinder(0.02, height: 0.42, at: xf(s * 0.14, -0.14, from + 0.06 + Float(k) * (length - 0.12) / 3), segments: 6) }
                m.box([0.016, 0.016, length], at: xf(s * 0.14, 0.27, from + length / 2))
            }
        }
        root.addChild(mesh.entity(name: "islet-mesh"))
        return root
    }
}

/// Planting and stones, only where the plan has room for them: trees along the edge, flowers beside the avenues,
/// lanterns at the gates. What each looks like depends on how far the ground there has recovered.
@MainActor
enum IslandScatter {
    static func tree(_ mesh: inout IslandMesh, _ p: SIMD3<Float>, k: Int, founder: HarborFounder?, rng: inout IslandRandom) {
        switch founder {
        case .ranger: mesh.pine(p, height: rng.range(0.52, 0.86), rng: &rng)
        case .builder: mesh.cypress(p, height: rng.range(0.42, 0.64), rng: &rng)
        default: mesh.palm(p, height: rng.range(0.5, 0.78), rng: &rng)
        }
    }

    /// Trees in clumps along the sides and the back, with open shore between them. The front stays open to the sea.
    static func treeSpots(stage: Int) -> [SIMD2<Float>] {
        let g = HarborLand.half(stage: stage), row = g - 0.16
        var spots: [SIMD2<Float>] = []
        // Each clump is three trees close together, then a gap of shore.
        var o: Float = 1.2
        var clump = 0
        while o < g - 1.15 {
            // A few trees together, then a clear stretch of shore. Every other clump stands further in.
            let inward: Float = clump % 2 == 0 ? 0 : 0.28
            let n = clump % 2 == 0 ? 3 : 2
            for k in 0..<n {
                let along = o + Float(k) * 0.18
                let drift: Float = k == 1 ? 0.1 : -0.05
                for s: Float in [1, -1] {
                    spots += [[row - inward, s * along], [-row + inward, s * (along + drift)], [s * along, -row + inward]]
                }
            }
            o += 2.15
            clump += 1
        }
        let c = g * 0.9
        for x: Float in [1, -1] { for z: Float in [1, -1] {
            spots += [[x * c, z * c], [x * (c - 0.28), z * (c + 0.16)], [x * (c + 0.1), z * (c - 0.26)], [x * (c - 0.42), z * (c - 0.08)]]
        } }
        return spots
    }

    static func decorate(_ mesh: inout IslandMesh, founder: HarborFounder?, health: IslandTerrain.Health, stage: Int) {
        let name = founder?.rawValue ?? "none", top = HarborLand.grassHeight
        for (k, p) in treeSpots(stage: stage).enumerated() {
            var item = IslandRandom("tree-\(name)-\(k)")
            if health.at(p) > 0.4 {
                tree(&mesh, [p.x, top, p.y], k: k, founder: founder, rng: &item)
            } else {
                mesh.deadTree([p.x, top, p.y], height: item.range(0.45, 0.62), rng: &item)
            }
        }

        // Flowers down both sides of each avenue, between the plots, and a lantern at each gate.
        for ring in 1...HarborPlan.walls(stage: stage) {
            let wall = HarborPlan.wall(ring: ring)
            for side in 0..<4 {
                let turn = simd_quatf(angle: Float(side) * .pi / 2, axis: [0, 1, 0])
                for s: Float in [1, -1] {
                    let bed = turn.act([s * 0.31, top, wall - 0.14]), post = turn.act([s * 0.27, top, wall + 0.13])
                    var item = IslandRandom("gate-\(ring)-\(side)-\(s)")
                    if health.at([bed.x, bed.z]) > 0.55 { mesh.flowers(bed, rng: &item) } else { mesh.tuft(bed, rng: &item, swatch: .thatchDark) }
                    guard side % 2 == 0 || ring == 1 else { continue }
                    if health.at([post.x, post.z]) > 0.35 { mesh.lantern(post, height: 0.28) } else { mesh.fallenPost(post, yaw: Float(side) + s) }
                }
            }
        }

        // Boulders where the shore turns.
        let sand = HarborLand.sand(stage: stage)
        for corner in 0..<4 {
            for k in 0..<3 {
                let a = (Float(corner) + 0.5) * .pi / 2 + Float(k - 1) * 0.07
                let p = sand.center + SIMD2(cos(a), sin(a)) * (sand.edge(a) + (k == 1 ? 0.02 : -0.06))
                var item = IslandRandom("rock-\(corner)-\(k)")
                mesh.rock([p.x, -0.03, p.y], size: k == 1 ? 0.2 : 0.12, rng: &item, swatch: k == 1 ? .stoneDark : .stone, squash: 0.8)
            }
        }
    }
}
