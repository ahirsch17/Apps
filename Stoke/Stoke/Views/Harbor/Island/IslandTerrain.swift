import RealityKit
import simd

/// The land: the main island, the side-quest islets and the little overflow mounds, plus the island's
/// own plants and rocks. Shapes follow `HarborLayout.groundHeight` (ellipsoid caps) with a gently wobbly
/// coastline. Grass only ever bulges outward, so things placed by the layout sink a hair rather than float.
@MainActor
enum IslandTerrain {
    struct Cap {
        var radius: Float
        var height: Float
        var y: Float
        /// Coastline wobble around the cap, as a radius multiplier.
        var wobble: (Float) -> Float

        func height(_ x: Float, _ z: Float) -> Float? {
            let r = (x * x + z * z).squareRoot()
            let rf = r / (radius * wobble(atan2(z, x)))
            guard rf < 1 else { return nil }
            return y + height * (1 - rf * rf).squareRoot()
        }
    }

    static func wobble(seed: Float, amount: Float, outwardOnly: Bool) -> (Float) -> Float {
        { a in
            let n = sin(3 * a + seed) * 0.5 + sin(5 * a + seed * 2.3) * 0.3 + sin(9 * a + seed * 0.7) * 0.2
            return outwardOnly ? 1 + amount * (n * 0.5 + 0.5) : 1 + amount * n
        }
    }

    static let sand = Cap(radius: 3.1, height: 0.4, y: -0.15, wobble: wobble(seed: 0.7, amount: 0.05, outwardOnly: true))
    static let grass = Cap(radius: 2.7, height: 0.5, y: -0.1, wobble: wobble(seed: 2.1, amount: 0.035, outwardOnly: true))

    static func isletCaps(_ branch: HarborBranch) -> (sand: Cap, grass: Cap) {
        let seed = Float(HarborBranch.allCases.firstIndex(of: branch) ?? 0) * 1.7 + 0.4
        let r = HarborLayout.isletRadius
        return (
            Cap(radius: r, height: HarborLayout.isletH, y: HarborLayout.isletY, wobble: wobble(seed: seed, amount: 0.08, outwardOnly: true)),
            Cap(radius: r * 0.8, height: HarborLayout.isletH, y: HarborLayout.isletGrassY, wobble: wobble(seed: seed + 1, amount: 0.05, outwardOnly: true))
        )
    }

    static func moundCaps(seed: Float) -> (sand: Cap, grass: Cap) {
        let r = HarborLayout.moundRadius
        return (
            Cap(radius: r, height: 0.22, y: -0.1, wobble: wobble(seed: seed, amount: 0.1, outwardOnly: true)),
            Cap(radius: r * 0.78, height: 0.22, y: HarborLayout.moundTop - 0.22, wobble: wobble(seed: seed + 1, amount: 0.06, outwardOnly: true))
        )
    }

    /// Ground under a point of the main island (nil over water).
    static func mainHeight(_ x: Float, _ z: Float) -> Float? {
        let h = max(sand.height(x, z) ?? -1, grass.height(x, z) ?? -1)
        return h > 0 ? h : nil
    }

    static func isOnGrass(_ x: Float, _ z: Float, cap: Cap = grass, margin: Float = 0.06) -> Bool {
        guard let h = cap.height(x, z) else { return false }
        // Above the sand by a margin, so flowers don't sit on the beach.
        return h > (sand.height(x, z) ?? -1) + margin
    }

    /// Where the sand meets the water around the main island, as a radius per angle.
    static func shoreRadius(_ angle: Float, cap: Cap = sand) -> Float {
        // Solve y + h * sqrt(1 - rf^2) = 0.
        let k = -cap.y / cap.height
        return cap.radius * cap.wobble(angle) * (1 - k * k).squareRoot()
    }

    // MARK: Meshes

    static func addCap(_ mesh: inout IslandMesh, _ cap: Cap, rows: Int, columns: Int, seed: String, paint: @escaping (Float, Float, Float, Int) -> IslandPaint) {
        var rng = IslandRandom(seed)
        var shades: [Int] = []
        for _ in 0..<(rows * columns) { shades.append(rng.pick(3) - 1) }
        mesh.surface(rows: rows, columns: columns, wrap: true, point: { i, j in
            let t = Float(i) / Float(rows - 1)
            let a = Float(j) / Float(columns) * 2 * .pi
            let rf = sin(t * .pi / 2)
            let r = cap.radius * cap.wobble(a) * rf
            return SIMD3(cos(a) * r, cap.y + cap.height * max(0, 1 - rf * rf).squareRoot(), sin(a) * r)
        }, paintFor: { i, j in
            let t = (Float(i) + 0.5) / Float(rows - 1)
            let a = (Float(j) + 0.5) / Float(columns) * 2 * .pi
            let rf = sin(t * .pi / 2)
            let r = cap.radius * cap.wobble(a) * rf
            let y = cap.y + cap.height * max(0, 1 - rf * rf).squareRoot()
            return paint(cos(a) * r, sin(a) * r, y, shades[(i * columns + j) % shades.count])
        })
    }

    static func grassSwatch(_ founder: HarborFounder?) -> IslandSwatch {
        switch founder {
        case .builder: .meadow
        case .ranger: .forest
        default: .grass
        }
    }

    static func sandPaint(_ x: Float, _ z: Float, _ y: Float, _ jitter: Int) -> IslandPaint {
        y < 0.035 ? IslandPaint(.sandWet, 3) : IslandPaint(.sand, 3)
    }

    static func grassPaint(_ swatch: IslandSwatch) -> (Float, Float, Float, Int) -> IslandPaint {
        // Per-quad colour steps read as jagged stains up close; shading and props give the lawn its texture.
        { _, _, _, _ in IslandPaint(swatch, 3) }
    }

    /// `settled` is false on a shipwreck's first week: no path and no lanterns yet, just the wild island.
    static func island(founder: HarborFounder?, settled: Bool = true) -> Entity {
        var mesh = IslandMesh()
        addCap(&mesh, sand, rows: 16, columns: 84, seed: "sand", paint: sandPaint)
        addCap(&mesh, grass, rows: 16, columns: 84, seed: "grass", paint: grassPaint(grassSwatch(founder)))
        IslandScatter.decorate(&mesh, founder: founder, settled: settled)
        return mesh.entity(name: "island")
    }

    static func islet(_ branch: HarborBranch, founder: HarborFounder?) -> Entity {
        var mesh = IslandMesh()
        let caps = isletCaps(branch)
        addCap(&mesh, caps.sand, rows: 9, columns: 40, seed: "islet-sand-\(branch.rawValue)", paint: sandPaint)
        addCap(&mesh, caps.grass, rows: 9, columns: 40, seed: "islet-grass-\(branch.rawValue)", paint: grassPaint(grassSwatch(founder)))
        var rng = IslandRandom("islet-\(branch.rawValue)")
        let avoid = HarborLayout.isletSpots
        func free(_ p: SIMD2<Float>, _ r: Float) -> Bool { !avoid.contains { simd_distance($0, p) < r } }
        func ground(_ p: SIMD2<Float>) -> Float {
            max(caps.sand.height(p.x, p.y) ?? 0, caps.grass.height(p.x, p.y) ?? 0)
        }
        // A tree or two at the back, rocks on the rim, a few bushes and flowers.
        for k in 0..<10 {
            let a = rng.range(0, 2 * .pi)
            let rim = k < 4
            let r = rim ? rng.range(0.62, 0.8) : rng.range(0.2, 0.6)
            let p = SIMD2(cos(a) * r, sin(a) * r)
            guard free(p, rim ? 0.2 : 0.26) else { continue }
            let base = SIMD3(p.x, ground(p), p.y)
            switch k {
            case 0..<3: mesh.rock(base, size: rng.range(0.06, 0.11), rng: &rng)
            case 3:
                if founder == .ranger { mesh.pine(base, height: 0.6, rng: &rng) }
                else if founder == .builder { mesh.cypress(base, height: 0.5, rng: &rng) }
                else { mesh.palm(base, height: 0.6, rng: &rng) }
            case 4...6: mesh.bush(base, size: 0.06, rng: &rng, flowers: k == 5)
            default: mesh.flowers(base, rng: &rng)
            }
        }
        return mesh.entity(name: "islet")
    }

    static func mound(seed: String, founder: HarborFounder?) -> Entity {
        var mesh = IslandMesh()
        var rng = IslandRandom(seed)
        let caps = moundCaps(seed: rng.range(0, 6))
        addCap(&mesh, caps.sand, rows: 7, columns: 28, seed: seed + "-s", paint: sandPaint)
        addCap(&mesh, caps.grass, rows: 7, columns: 28, seed: seed + "-g", paint: grassPaint(grassSwatch(founder)))
        // A couple of rocks or tufts on the rim, clear of the build in the middle.
        for k in 0..<3 {
            let a = rng.range(0, 2 * .pi)
            let r = rng.range(0.3, 0.38)
            let p = SIMD2(cos(a) * r, sin(a) * r)
            let y = max(caps.sand.height(p.x, p.y) ?? 0, caps.grass.height(p.x, p.y) ?? 0)
            if k == 0 { mesh.rock(SIMD3(p.x, y - 0.01, p.y), size: rng.range(0.04, 0.07), rng: &rng) }
            else { mesh.tuft(SIMD3(p.x, y, p.y), rng: &rng) }
        }
        return mesh.entity(name: "mound")
    }
}

/// The main island's own trees, rocks, flowers and paths. Seeded by founder only, and kept clear of every
/// slot the layout may ever build on, so it never needs to change as the harbor grows.
@MainActor
enum IslandScatter {
    struct Zone {
        let center: SIMD2<Float>
        let radius: Float
    }

    static let zones: [Zone] = {
        var zones = HarborLayout.landSlots.map { Zone(center: $0, radius: 0.36) }
        zones += HarborLayout.landmarkSlots.map { Zone(center: $0, radius: 0.42) }
        zones.append(Zone(center: HarborLayout.craftsSpot, radius: 0.34))
        zones.append(Zone(center: [HarborLayout.pierRoot.x, HarborLayout.pierRoot.z - 0.1], radius: 0.32))
        // Fish crates stack beside the pier.
        for x in stride(from: Float(-0.4), through: 0.2, by: 0.2) {
            zones.append(Zone(center: [x, 1.98], radius: 0.2))
        }
        return zones
    }()

    static func isFree(_ p: SIMD2<Float>, pad: Float = 0) -> Bool {
        !zones.contains { simd_distance($0.center, p) < $0.radius + pad }
    }

    /// The path from the pier up into the village.
    static let path: [SIMD2<Float>] = {
        let controls: [SIMD2<Float>] = [[0.55, 2.2], [0.45, 1.75], [0.2, 1.05], [0.05, 0.4], [0.0, 0.05], [-0.7, -0.05], [-1.25, 0.25]]
        var points: [SIMD2<Float>] = []
        for k in 0..<(controls.count - 1) {
            let a = controls[k], b = controls[k + 1]
            let steps = max(1, Int(simd_distance(a, b) / 0.12))
            for s in 0..<steps { points.append(a + (b - a) * (Float(s) / Float(steps))) }
        }
        return points
    }()

    static func decorate(_ mesh: inout IslandMesh, founder: HarborFounder?, settled: Bool = true) {
        var rng = IslandRandom("island-\(founder?.rawValue ?? "none")")
        var taken: [(SIMD2<Float>, Float)] = []

        func ground(_ p: SIMD2<Float>) -> Float? { IslandTerrain.mainHeight(p.x, p.y) }
        func spot(rMin: Float, rMax: Float, spacing: Float, pad: Float = 0, grassOnly: Bool = false, tries: Int = 30) -> SIMD3<Float>? {
            for _ in 0..<tries {
                let a = rng.range(0, 2 * .pi)
                // Uniform over the annulus.
                let r = (rng.range(rMin * rMin, rMax * rMax)).squareRoot()
                let p = SIMD2(cos(a) * r, sin(a) * r)
                guard isFree(p, pad: pad), let y = ground(p) else { continue }
                if grassOnly && !IslandTerrain.isOnGrass(p.x, p.y) { continue }
                if taken.contains(where: { simd_distance($0.0, p) < max($0.1, spacing) }) { continue }
                if path.contains(where: { simd_distance($0, p) < 0.1 }) { continue }
                taken.append((p, spacing))
                return SIMD3(p.x, y, p.y)
            }
            return nil
        }

        // Path first, so nothing grows on it.
        for (k, p) in path.enumerated() where isFree(p, pad: -0.1) || k < 3 {
            guard let y = ground(p) else { continue }
            let side = SIMD2<Float>(rng.jitter(0.035), rng.jitter(0.035))
            let q = p + side
            guard settled else { continue }
            switch founder {
            case .builder:
                for o: Float in [-0.045, 0.045] {
                    mesh.steppingStone(SIMD3(q.x + o, y, q.y + o * 0.3), rng: &rng, swatch: .stoneWarm)
                }
            case .ranger:
                mesh.paint(.woodLight, rng.shade(2))
                mesh.cylinder(0.045, height: 0.018, at: xf(q.x, y - 0.006, q.y), segments: 8)
            default:
                mesh.steppingStone(SIMD3(q.x, y, q.y), rng: &rng, swatch: .sandWet)
            }
        }
        for p in path.enumerated().filter({ $0.offset % 9 == 4 }).map(\.element) {
            let q = p + SIMD2(0.11, 0.02)
            guard settled, isFree(q, pad: 0.02), let y = ground(q) else { continue }
            mesh.lantern(SIMD3(q.x, y, q.y), height: 0.3)
            taken.append((q, 0.12))
        }

        // Trees around the rim (and through the woods for the ranger).
        let treeCount = founder == .ranger ? 22 : founder == .builder ? 12 : 10
        for k in 0..<treeCount {
            let interior = founder == .ranger && k >= 12
            guard let p = spot(rMin: interior ? 0.8 : 1.95, rMax: interior ? 2.2 : 2.55, spacing: 0.3, pad: 0.05) else { continue }
            switch founder {
            case .ranger:
                if k % 4 == 3 { mesh.roundTree(p, size: rng.range(0.9, 1.15), rng: &rng, swatch: .leaf) }
                else { mesh.pine(p, height: rng.range(0.55, 0.85), rng: &rng) }
            case .builder:
                if k % 2 == 0 { mesh.cypress(p, height: rng.range(0.45, 0.6), rng: &rng) }
                else { mesh.roundTree(p, size: rng.range(0.85, 1.05), rng: &rng) }
            default:
                if k % 5 == 4 { mesh.roundTree(p, size: rng.range(0.8, 1.0), rng: &rng) }
                else { mesh.palm(p, height: rng.range(0.55, 0.75), rng: &rng) }
            }
        }

        // Boulders along the shore, some wading in the shallows.
        let rockCount = founder == .builder ? 16 : 10
        for _ in 0..<rockCount {
            let a = rng.range(0, 2 * .pi)
            let r = IslandTerrain.shoreRadius(a) + rng.range(-0.25, 0.12)
            let p = SIMD2(cos(a) * r, sin(a) * r)
            guard isFree(p), !(p.y > 2.0 && p.x > -0.2 && p.x < 1.5),
                  simd_distance(p, HarborLayout.raftSpot) > 0.4 else { continue }
            let y = ground(p) ?? -0.02
            let size = rng.range(0.07, 0.17)
            mesh.rock(SIMD3(p.x, y - size * 0.25, p.y), size: size, rng: &rng, swatch: rng.chance(0.3) ? .stone : .stoneDark)
            if rng.chance(0.5) {
                mesh.rock(SIMD3(p.x + rng.jitter(0.12), y - 0.03, p.y + rng.jitter(0.12)), size: size * 0.5, rng: &rng)
            }
        }

        // Bushes, flowers and grass.
        for k in 0..<14 {
            guard let p = spot(rMin: 0.3, rMax: 2.35, spacing: 0.16, pad: -0.04, grassOnly: true) else { continue }
            mesh.bush(p, size: rng.range(0.05, 0.08), rng: &rng, flowers: k % 3 == 0)
        }
        for _ in 0..<(founder == .builder ? 22 : 16) {
            guard let p = spot(rMin: 0.2, rMax: 2.35, spacing: 0.14, pad: -0.08, grassOnly: true) else { continue }
            mesh.flowers(p, rng: &rng)
        }
        // Grass tufts and clover don't claim space, so they never crowd out the bigger props.
        for k in 0..<130 {
            let a = rng.range(0, 2 * .pi)
            let r = rng.range(0.04, 2.5 * 2.5).squareRoot()
            let p = SIMD2(cos(a) * r, sin(a) * r)
            guard isFree(p, pad: -0.12), IslandTerrain.isOnGrass(p.x, p.y), let y = ground(p),
                  !path.contains(where: { simd_distance($0, p) < 0.07 }) else { continue }
            if k % 3 == 0 {
                mesh.paint(.leafLight, rng.shade(1) + 1)
                for c in 0..<3 {
                    let q = p + SIMD2(rng.jitter(0.025), rng.jitter(0.025))
                    mesh.sphere(0.014, at: xf(q.x, y + 0.002 + Float(c) * 0.0005, q.y), scale: [1, 0.35, 1], segments: 6, rings: 3)
                }
            } else {
                mesh.tuft(SIMD3(p.x, y, p.y), rng: &rng)
            }
        }

        switch founder {
        case .ranger:
            for k in 0..<12 {
                guard let p = spot(rMin: 0.6, rMax: 2.3, spacing: 0.1, pad: -0.05, grassOnly: true) else { continue }
                if k < 4 {
                    mesh.paint(.wood, 2)
                    mesh.cylinder(0.05, 0.045, height: 0.05, at: xf(p), segments: 9)
                    mesh.paint(.woodLight, 4)
                    mesh.cylinder(0.042, height: 0.052, at: xf(p), segments: 9)
                } else {
                    mesh.mushroom(p, rng: &rng)
                    mesh.mushroom(p + SIMD3(0.025, 0, 0.015), rng: &rng)
                }
            }
        case .builder:
            // Low dry-stone walls along the field edges.
            for _ in 0..<5 {
                let a = rng.range(0, 2 * .pi)
                let r: Float = 2.25
                var points: [SIMD3<Float>] = []
                for s in 0..<6 {
                    let aa = a + Float(s) * 0.07
                    let p = SIMD2(cos(aa) * r, sin(aa) * r)
                    guard isFree(p, pad: 0.02), let y = ground(p) else { break }
                    points.append(SIMD3(p.x, y, p.y))
                }
                for p in points {
                    mesh.paint(.stoneWarm, rng.shade(2))
                    mesh.box([0.1, 0.06, 0.07], at: xf(p + SIMD3(0, 0.02, 0), yaw: rng.range(0, 3), roll: rng.jitter(0.1)), radius: 0.02)
                }
            }
            for _ in 0..<3 {
                guard let p = spot(rMin: 0.5, rMax: 2.0, spacing: 0.2, grassOnly: true) else { continue }
                mesh.bench(p, yaw: rng.range(0, 6))
            }
        default:
            // Driftwood and a rowboat pulled up on the beach.
            for _ in 0..<3 {
                let a = rng.range(-2.6, 0.2)
                let r = IslandTerrain.shoreRadius(a) - 0.12
                let p = SIMD2(cos(a) * r, sin(a) * r)
                guard isFree(p), let y = ground(p) else { continue }
                mesh.paint(.driftwood, rng.shade(2))
                mesh.cylinder(0.018, 0.012, height: rng.range(0.18, 0.28), at: xf(p.x, y, p.y, yaw: rng.range(0, 6), pitch: .pi / 2 - 0.05), segments: 6)
            }
            let a: Float = -2.35
            let r = IslandTerrain.shoreRadius(a) - 0.18
            let p = SIMD2(cos(a) * r, sin(a) * r)
            if isFree(p), let y = ground(p) {
                HarborModels.hull(&mesh, length: 0.4, width: 0.17, depth: 0.08, body: .seaBlue, trim: .paper, at: xf(p.x, y + 0.02, p.y, yaw: a + 0.4, roll: 0.25))
            }
            for _ in 0..<3 {
                guard let p = spot(rMin: 2.2, rMax: 2.6, spacing: 0.15) else { continue }
                if rng.chance(0.5) { mesh.netPile(p, rng: &rng) } else { mesh.barrel(p, rng: &rng, tipped: rng.chance(0.5)) }
            }
        }
    }
}
