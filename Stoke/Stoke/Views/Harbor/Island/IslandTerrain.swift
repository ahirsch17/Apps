import RealityKit
import simd

/// The land: the main island, the districts that join it and the side-quest islets, plus their plants and
/// rocks. Shapes come from `HarborLand`, the same ones the layout stands buildings on, so nothing floats.
@MainActor
enum IslandTerrain {
    typealias Cap = LandCap

    /// How far the land has recovered at a point, 0 (dry and dead) to 1 (green).
    struct Health: Equatable {
        var repairs: Int
        var mended: [SIMD2<Float>]

        static let full = Health(repairs: HarborState.repairCount, mended: [])

        func at(_ p: SIMD2<Float>) -> Float {
            var v = pow(Float(repairs) / Float(HarborState.repairCount), 1.3)
            for spot in mended {
                let t = max(0, 1 - simd_distance(spot, p) / 1.15)
                v += t * t * (3 - 2 * t) * 1.1
            }
            return min(v, 1)
        }
    }

    static func isletCaps(_ branch: HarborBranch) -> (sand: Cap, grass: Cap) {
        let seed = Float(HarborBranch.allCases.firstIndex(of: branch) ?? 0) * 1.7 + 0.4
        let r = HarborLayout.isletRadius
        return (
            Cap(radius: r, height: HarborLayout.isletH, y: HarborLayout.isletY, seed: seed, ripple: 0.08),
            Cap(radius: r * 0.8, height: HarborLayout.isletH, y: HarborLayout.isletGrassY, seed: seed + 1, ripple: 0.05)
        )
    }

    static func isOnGrass(_ mass: LandMass, _ p: SIMD2<Float>, margin: Float = 0.06) -> Bool {
        let l = p - mass.center
        guard let h = mass.grass.height(l.x, l.y) else { return false }
        // Above the sand by a margin, so flowers don't sit on the beach.
        return h > (mass.sand.height(l.x, l.y) ?? -1) + margin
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
            let r = cap.radius * cap.coast(a) * rf
            return SIMD3(cos(a) * r, cap.y + cap.height * max(0, 1 - rf * rf).squareRoot(), sin(a) * r)
        }, paintFor: { i, j in
            let t = (Float(i) + 0.5) / Float(rows - 1)
            let a = (Float(j) + 0.5) / Float(columns) * 2 * .pi
            let rf = sin(t * .pi / 2)
            let r = cap.radius * cap.coast(a) * rf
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

    private static let dryGrass = SIMD3<Float>(0.67, 0.59, 0.42)
    private static let deadGrass = SIMD3<Float>(0.57, 0.49, 0.37)

    /// The colour of the ground: parched and patchy where nothing's mended, the founder's green where it is.
    static func groundColor(_ p: SIMD2<Float>, green: SIMD3<Float>, health: Health) -> SIMD3<Float> {
        let n = sin(p.x * 2.3 + 1.1) * cos(p.y * 1.9 - 0.4) * 0.6 + sin(p.x * 5.1 - p.y * 4.3) * 0.4
        // The edge between dry and green is ragged, so recovery creeps instead of drawing a circle.
        var v = health.at(p)
        if v < 1 { v = max(0, min(1, v + n * 0.14)) }
        v = v * v * (3 - 2 * v)
        let dry = simd_mix(dryGrass, deadGrass, SIMD3(repeating: 0.5 + n * 0.5))
        return simd_mix(dry, green * (1 + n * 0.022), SIMD3(repeating: v))
    }

    /// A grass dome with its own painted texture, so the colour can change smoothly across it.
    static func grassEntity(_ mass: LandMass, founder: HarborFounder?, health: Health, texels: Int) -> ModelEntity {
        let cap = mass.grass
        var mesh = IslandMesh()
        mesh.surface(rows: 16, columns: 96, wrap: true, point: { i, j in
            let rf = sin(Float(i) / 15 * .pi / 2)
            let a = Float(j) / 96 * 2 * .pi
            let r = cap.radius * cap.coast(a) * rf
            return SIMD3(cos(a) * r, cap.y + cap.height * max(0, 1 - rf * rf).squareRoot(), sin(a) * r)
        })
        let half = cap.radius * 1.5
        let green = grassSwatch(founder).color
        var pixels = [UInt8](repeating: 255, count: texels * texels * 4)
        for y in 0..<texels {
            for x in 0..<texels {
                let p = mass.center + SIMD2((Float(x) + 0.5) / Float(texels) * 2 - 1, (Float(y) + 0.5) / Float(texels) * 2 - 1) * half
                let c = simd_clamp(groundColor(p, green: green, health: health), .zero, .one)
                let i = (y * texels + x) * 4
                pixels[i] = UInt8(c.x * 255)
                pixels[i + 1] = UInt8(c.y * 255)
                pixels[i + 2] = UInt8(c.z * 255)
            }
        }
        var material = PhysicallyBasedMaterial()
        if let image = IslandImages.cgImage(width: texels, height: texels, rgba: pixels), let texture = IslandImages.texture(image, mipmaps: true) {
            material.baseColor = .init(tint: .white, texture: .init(texture))
        } else {
            material.baseColor = .init(tint: grassSwatch(founder).uiColor)
        }
        material.roughness = .init(floatLiteral: 0.9)
        material.metallic = .init(floatLiteral: 0)
        material.specular = .init(floatLiteral: 0.2)
        return mesh.entity(name: "grass", material: material) { SIMD2($0.x / half * 0.5 + 0.5, 0.5 - $0.z / half * 0.5) }
    }

    /// The first island. `camp` is a shipwreck's first week, before anyone has touched the village.
    static func island(founder: HarborFounder?, health: Health) -> Entity {
        let root = Entity()
        root.name = "island"
        let mass = HarborLand.main
        root.addChild(grassEntity(mass, founder: founder, health: health, texels: 256))
        var mesh = IslandMesh()
        addCap(&mesh, mass.sand, rows: 16, columns: 96, seed: "sand", paint: sandPaint)
        IslandScatter.decorate(&mesh, founder: founder, health: health)
        root.addChild(mesh.entity(name: "island-mesh"))
        return root
    }

    /// New land, in its own coordinates: open, green and waiting for people.
    static func district(_ index: Int, founder: HarborFounder?, stage: Int) -> Entity {
        let district = HarborLand.districts[index]
        let mass = district.mass
        let root = Entity()
        root.name = "district"
        root.addChild(IslandEnvironment.foam(shore: { mass.sand.shore($0) }, name: "foam", columns: 64))
        root.addChild(grassEntity(mass, founder: founder, health: .full, texels: 64))
        var mesh = IslandMesh()
        addCap(&mesh, mass.sand, rows: 12, columns: 64, seed: "district-\(index)", paint: sandPaint)
        var rng = IslandRandom("district-\(index)-\(founder?.rawValue ?? "none")")
        let blocked = district.spots + HarborKeepsakes.spots(inDistrict: index) + HarborLayout.landSlots + HarborLayout.landmarkSlots + [HarborLayout.lookoutSpot, HarborLayout.signalTowerSpot]
        for k in 0..<46 {
            let a = rng.range(0, 2 * .pi)
            let r = mass.grass.radius * mass.grass.coast(a) * rng.range(0.05, 1).squareRoot() * 0.94
            let local = SIMD2(cos(a) * r, sin(a) * r)
            let p = local + mass.center
            var item = IslandRandom("district-\(index)-\(k)")
            let clear: Float = k < 12 ? 0.33 : 0.27
            guard !blocked.contains(where: { simd_distance($0, p) < clear }), isOnGrass(mass, p, margin: 0.03),
                  !HarborLayout.isletCenters.values.contains(where: { simd_distance($0, p) < HarborLayout.isletRadius }) else { continue }
            let base = SIMD3(local.x, HarborLayout.groundHeight(x: p.x, z: p.y, stage: stage), local.y)
            switch k {
            case 0..<12: IslandScatter.tree(&mesh, base, k: k, founder: founder, rng: &item)
            case 12..<18: mesh.bush(base, size: item.range(0.05, 0.08), rng: &item, flowers: k % 2 == 0)
            case 18..<27: mesh.flowers(base, rng: &item)
            default: mesh.tuft(base, rng: &item)
            }
        }
        for k in 0..<7 {
            let a = rng.range(0, 2 * .pi)
            let r = mass.sand.shore(a) + rng.range(-0.15, 0.08)
            let p = SIMD2(cos(a) * r, sin(a) * r) + mass.center
            guard HarborLayout.groundHeight(x: p.x, z: p.y, stage: stage) < 0.16 else { continue }
            var item = IslandRandom("district-rock-\(index)-\(k)")
            mesh.rock(SIMD3(cos(a) * r, -0.03, sin(a) * r), size: item.range(0.07, 0.15), rng: &item)
        }
        root.addChild(mesh.entity(name: "district-mesh"))
        return root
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
}

/// The main island's own trees, rocks, flowers and paths. Where each one stands is seeded by founder and never
/// moves; what it looks like depends on how far the ground there has recovered. All of it is kept clear of the slots.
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
        zones.append(Zone(center: HarborLayout.lookoutSpot, radius: 0.24))
        zones.append(Zone(center: HarborLayout.signalTowerSpot, radius: 0.24))
        zones += [HarborLayout.hullSpot, HarborLayout.wreckageSpot, HarborLayout.campfireSpot, HarborLayout.leanToSpot, HarborLayout.raftSpot].map { Zone(center: $0, radius: 0.36) }
        zones.append(Zone(center: [HarborLayout.pierRoot.x, HarborLayout.pierRoot.z - 0.1], radius: 0.32))
        // Fish crates stack beside the pier.
        for x in stride(from: Float(-0.4), through: 0.2, by: 0.2) {
            zones.append(Zone(center: [x, 1.98], radius: 0.2))
        }
        zones += HarborKeepsakes.mainSpots.map { Zone(center: $0, radius: 0.17) }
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

    static func tree(_ mesh: inout IslandMesh, _ p: SIMD3<Float>, k: Int, founder: HarborFounder?, rng: inout IslandRandom) {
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

    static func decorate(_ mesh: inout IslandMesh, founder: HarborFounder?, health: IslandTerrain.Health) {
        let mass = HarborLand.main
        let name = founder?.rawValue ?? "none"
        var rng = IslandRandom("island-\(name)")
        var taken: [SIMD2<Float>] = []

        func ground(_ p: SIMD2<Float>) -> Float? { mass.ground(p.x, p.y) }
        /// A free spot between two fractions of the way to the grass's edge, so planting follows the coastline.
        func spot(_ from: Float, _ to: Float, spacing: Float, pad: Float = 0) -> SIMD3<Float>? {
            for _ in 0..<30 {
                let a = rng.range(0, 2 * .pi)
                let r = rng.range(from * from, to * to).squareRoot() * mass.grass.radius * mass.grass.coast(a)
                let p = SIMD2(cos(a) * r, sin(a) * r)
                guard isFree(p, pad: pad), IslandTerrain.isOnGrass(mass, p, margin: 0.03), let y = ground(p),
                      !taken.contains(where: { simd_distance($0, p) < spacing }),
                      !path.contains(where: { simd_distance($0, p) < 0.1 }) else { continue }
                taken.append(p)
                return SIMD3(p.x, y, p.y)
            }
            return nil
        }
        func vigor(_ p: SIMD3<Float>) -> Float { health.at([p.x, p.z]) }

        // The path is relaid as repairs go on. Until then only a few stones show through the dirt.
        let laid = Int(Float(path.count) * min(1, Float(health.repairs) / 6))
        for (k, p) in path.enumerated() where isFree(p, pad: -0.1) || k < 3 {
            var item = IslandRandom("path-\(name)-\(k)")
            let q = p + SIMD2(item.jitter(0.035), item.jitter(0.035))
            guard k < laid || k % 5 == 2, let y = ground(q) else { continue }
            switch founder {
            case .builder:
                for o: Float in [-0.045, 0.045] {
                    mesh.steppingStone(SIMD3(q.x + o, y, q.y + o * 0.3), rng: &item, swatch: .stoneWarm)
                }
            case .ranger:
                mesh.paint(.woodLight, item.shade(2))
                mesh.cylinder(0.045, height: 0.018, at: xf(q.x, y - 0.006, q.y), segments: 8)
            default:
                mesh.steppingStone(SIMD3(q.x, y, q.y), rng: &item, swatch: .sandWet)
            }
        }
        for (k, p) in path.enumerated() where k % 9 == 4 {
            let q = p + SIMD2(0.11, 0.02)
            guard isFree(q, pad: 0.02), let y = ground(q) else { continue }
            if k < laid {
                mesh.lantern(SIMD3(q.x, y, q.y), height: 0.3)
            } else {
                mesh.fallenPost(SIMD3(q.x, y, q.y), yaw: Float(k))
            }
            taken.append(q)
        }

        // Trees: bare trunks until the ground around them recovers.
        let treeCount = founder == .ranger ? 26 : founder == .builder ? 15 : 14
        for k in 0..<treeCount {
            let interior = founder == .ranger && k >= 14
            guard let p = spot(interior ? 0.3 : 0.74, interior ? 0.8 : 0.95, spacing: 0.3, pad: 0.03) else { continue }
            var item = IslandRandom("tree-\(name)-\(k)")
            if vigor(p) > 0.4 {
                tree(&mesh, p, k: k, founder: founder, rng: &item)
            } else {
                mesh.deadTree(p, height: item.range(0.4, 0.68), rng: &item)
            }
        }

        // Boulders along the shore, some wading in the shallows, and a few stacks standing off it.
        for k in 0..<(founder == .builder ? 20 : 15) {
            let a = rng.range(0, 2 * .pi)
            let r = mass.sand.shore(a) + rng.range(-0.25, 0.16)
            let p = SIMD2(cos(a) * r, sin(a) * r)
            guard isFree(p), !(p.y > 2.0 && p.x > -0.2 && p.x < 1.5) else { continue }
            var item = IslandRandom("rock-\(name)-\(k)")
            let y = ground(p) ?? -0.02
            let size = item.range(0.08, 0.2)
            mesh.rock(SIMD3(p.x, y - size * 0.25, p.y), size: size, rng: &item, swatch: item.chance(0.3) ? .stone : .stoneDark, squash: item.range(0.6, 1.1))
            if item.chance(0.6) {
                mesh.rock(SIMD3(p.x + item.jitter(0.14), y - 0.03, p.y + item.jitter(0.14)), size: size * 0.5, rng: &item)
            }
        }

        // Weeds and brambles where it's dry; bushes and flowers once it isn't.
        for k in 0..<18 {
            guard let p = spot(0.1, 0.9, spacing: 0.16, pad: -0.04) else { continue }
            var item = IslandRandom("bush-\(name)-\(k)")
            if vigor(p) > 0.45 {
                mesh.bush(p, size: item.range(0.05, 0.08), rng: &item, flowers: k % 3 == 0)
            } else {
                mesh.bramble(p, size: item.range(0.07, 0.12), rng: &item)
            }
        }
        for k in 0..<(founder == .builder ? 26 : 20) {
            guard let p = spot(0.08, 0.9, spacing: 0.14, pad: -0.08), vigor(p) > 0.6 else { continue }
            var item = IslandRandom("flower-\(name)-\(k)")
            mesh.flowers(p, rng: &item)
        }
        // Tufts and clover don't claim space, so they never crowd out the bigger props.
        for k in 0..<150 {
            let a = rng.range(0, 2 * .pi)
            let r = rng.range(0.01, 0.9).squareRoot() * mass.grass.radius * mass.grass.coast(a)
            let p = SIMD2(cos(a) * r, sin(a) * r)
            guard isFree(p, pad: -0.12), IslandTerrain.isOnGrass(mass, p), let y = ground(p),
                  !path.contains(where: { simd_distance($0, p) < 0.07 }) else { continue }
            var item = IslandRandom("tuft-\(name)-\(k)")
            let green = health.at(p) > 0.5
            if k % 3 == 0 {
                guard green else { continue }
                mesh.paint(.leafLight, item.shade(1) + 1)
                for c in 0..<3 {
                    let q = p + SIMD2(item.jitter(0.025), item.jitter(0.025))
                    mesh.sphere(0.014, at: xf(q.x, y + 0.002 + Float(c) * 0.0005, q.y), scale: [1, 0.35, 1], segments: 6, rings: 3)
                }
            } else {
                mesh.tuft(SIMD3(p.x, y, p.y), rng: &item, swatch: green ? .grassDark : .thatchDark)
            }
        }

        switch founder {
        case .ranger:
            for k in 0..<12 {
                guard let p = spot(0.2, 0.85, spacing: 0.1, pad: -0.05) else { continue }
                var item = IslandRandom("wood-\(k)")
                if k < 5 {
                    mesh.paint(.wood, 2)
                    mesh.cylinder(0.05, 0.045, height: 0.05, at: xf(p), segments: 9)
                    mesh.paint(.woodLight, 4)
                    mesh.cylinder(0.042, height: 0.052, at: xf(p), segments: 9)
                } else if vigor(p) > 0.45 {
                    mesh.mushroom(p, rng: &item)
                    mesh.mushroom(p + SIMD3(0.025, 0, 0.015), rng: &item)
                }
            }
        case .builder:
            // Low dry-stone walls along the field edges, with gaps knocked in them until they're mended.
            for w in 0..<5 {
                let a = rng.range(0, 2 * .pi)
                for s in 0..<6 {
                    let aa = a + Float(s) * 0.07
                    let r = mass.grass.radius * mass.grass.coast(aa) * 0.84
                    let p = SIMD2(cos(aa) * r, sin(aa) * r)
                    guard isFree(p, pad: 0.02), let y = ground(p) else { break }
                    var item = IslandRandom("wall-\(w)-\(s)")
                    let whole = health.at(p) > 0.5
                    if !whole && s % 3 == 1 { continue }
                    mesh.paint(.stoneWarm, item.shade(2) - (whole ? 0 : 1))
                    mesh.box([0.1, 0.06, 0.07], at: xf(SIMD3(p.x, y + (whole ? 0.02 : 0.005), p.y), yaw: item.range(0, 3), roll: item.jitter(whole ? 0.1 : 0.4)), radius: 0.02)
                }
            }
            for k in 0..<3 {
                guard let p = spot(0.2, 0.75, spacing: 0.2), vigor(p) > 0.6 else { continue }
                mesh.bench(p, yaw: Float(k) * 2.1)
            }
        default:
            for k in 0..<5 {
                let a = rng.range(-2.6, 0.2)
                let r = mass.sand.shore(a) - 0.12
                let p = SIMD2(cos(a) * r, sin(a) * r)
                guard isFree(p), let y = ground(p) else { continue }
                var item = IslandRandom("drift-\(k)")
                mesh.paint(.driftwood, item.shade(2))
                mesh.cylinder(0.018, 0.012, height: item.range(0.18, 0.28), at: xf(p.x, y, p.y, yaw: item.range(0, 6), pitch: .pi / 2 - 0.05), segments: 6)
            }
            for k in 0..<3 {
                guard let p = spot(0.85, 0.97, spacing: 0.15), vigor(p) > 0.4 else { continue }
                var item = IslandRandom("gear-\(k)")
                if item.chance(0.5) { mesh.netPile(p, rng: &item) } else { mesh.barrel(p, rng: &item, tipped: item.chance(0.5)) }
            }
        }
    }
}
