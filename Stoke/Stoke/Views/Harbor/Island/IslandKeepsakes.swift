import RealityKit
import simd

/// The small things that turn up as points come in (see `HarborKeepsakes`), each with three stages.
extension HarborModels {
    static func keepsake(_ kind: HarborKeepsakes.Kind, level: Int, look: Int = 0, founder: HarborFounder?, site: Site) -> Entity {
        var rng = IslandRandom(site.seed + "-keepsake")
        var m = IslandMesh()
        m.recolor = recolor(kind, look: look)
        m.detail = 0.65
        /// A point on the ground beside the middle of the piece.
        func at(_ x: Float, _ z: Float) -> SIMD3<Float> { SIMD3(x, site.groundY([x, z]) ?? 0, z) }

        switch kind {
        case .flowers:
            m.paint(.earth, 2)
            m.cylinder(0.13, 0.115, height: 0.014, at: xf(at(0, 0) - SIMD3(0, 0.004, 0)), segments: 14)
            for k in 0..<(4 + level * 2) {
                let a = Float(k) * 2.4
                let r = 0.03 + 0.025 * Float(k % 4)
                m.flowers(at(cos(a) * r, sin(a) * r) + SIMD3(0, 0.008, 0), rng: &rng)
            }
            if level >= 2 { for k in 0..<5 { m.flowers(at(cos(Float(k) * 1.26) * 0.17, sin(Float(k) * 1.26) * 0.17), rng: &rng) } }
            if level >= 3 { for x: Float in [-0.09, 0.09] { m.bush(at(x, -0.06), size: 0.055, rng: &rng, flowers: true) } }
        case .tree:
            let size: Float = [0.6, 0.85, 1.12][min(level, 3) - 1]
            switch founder {
            case .ranger: m.pine(at(0, 0), height: 0.72 * size, rng: &rng)
            case .builder: m.roundTree(at(0, 0), size: size, rng: &rng)
            default: m.palm(at(0, 0), height: 0.72 * size, rng: &rng)
            }
            if level >= 3 {
                m.bush(at(0.09, 0.07), size: 0.05, rng: &rng, flowers: true)
                m.flowers(at(-0.09, 0.08), rng: &rng)
            }
        case .hens:
            m.paint(.thatch, 3)
            m.cylinder(0.045, 0.055, height: 0.022, at: xf(at(-0.07, -0.05)), segments: 9)
            m.hen(at(0.02, 0.03), yaw: 0.6, scale: 1, body: .white)
            if level >= 2 { m.hen(at(-0.08, 0.06), yaw: -0.9, scale: 0.95, body: .terracotta) }
            if level >= 3 { for k in 0..<4 { m.hen(at(0.07 + 0.035 * Float(k % 2), -0.05 + 0.04 * Float(k)), yaw: Float(k) * 0.8, scale: 0.45, body: .yellow) } }
        case .lantern:
            m.lantern(at(0, 0), height: 0.34)
            if level >= 2 { m.lantern(at(0.15, 0.05), height: 0.3) }
            if level >= 3 { m.lantern(at(-0.14, 0.07), height: 0.3) }
            for k in 0..<3 { m.tuft(at(rng.jitter(0.08), rng.jitter(0.08)), rng: &rng) }
        case .garden:
            let rows = level >= 2 ? 4 : 3
            for r in 0..<rows {
                let z = (Float(r) - Float(rows - 1) / 2) * 0.062
                m.paint(.earth, 1 + r % 2)
                m.box([0.26, 0.022, 0.042], at: xf(at(0, z) + SIMD3(0, 0.006, 0)), radius: 0.008)
                for k in 0..<5 {
                    let p = at((Float(k) - 2) * 0.05, z) + SIMD3(0, 0.02, 0)
                    let pumpkin = level >= 3 && (k + r) % 2 == 0
                    m.paint(pumpkin ? .orange : r % 2 == 0 ? .leaf : .leafLight, rng.shade(2))
                    m.sphere(pumpkin ? 0.021 : 0.015, at: xf(p), scale: [1, 0.85, 1], segments: 7, rings: 4)
                }
            }
            if level >= 2 { m.fence(from: at(-0.16, -0.15), to: at(0.16, -0.15), rng: &rng) }
        case .goat:
            m.goat(at(0, 0), yaw: 0.7, scale: 1, body: .white)
            if level >= 2 { m.goat(at(-0.15, 0.07), yaw: -0.5, scale: 0.95, body: .driftwood) }
            if level >= 3 { m.goat(at(0.1, 0.13), yaw: 1.9, scale: 0.6, body: .paper) }
            for k in 0..<4 { m.tuft(at(cos(Float(k) * 1.6) * 0.1, sin(Float(k) * 1.6) * 0.1), rng: &rng) }
        case .bench:
            m.bench(at(0, 0), yaw: 0.1)
            if level >= 2 {
                m.pottedPlant(at(-0.12, 0.01), rng: &rng)
                m.pottedPlant(at(0.12, 0.01), rng: &rng)
            }
            if level >= 3 {
                let p = at(0.02, -0.06)
                m.paint(.woodLight)
                m.cylinder(0.007, height: 0.27, at: xf(p), segments: 6)
                for k in 0..<8 {
                    m.paint(k % 2 == 0 ? .red : .canvas)
                    let a = Float(k) / 8 * 2 * .pi, b = Float(k + 1) / 8 * 2 * .pi
                    let top = p + SIMD3(0, 0.31, 0)
                    m.flatTriangle(top, p + SIMD3(cos(b) * 0.16, 0.24, sin(b) * 0.16), p + SIMD3(cos(a) * 0.16, 0.24, sin(a) * 0.16), facing: [0, 1, 0])
                }
            }
        case .pond:
            m.paint(.water, 4)
            m.cylinder(0.135, height: 0.012, at: xf(at(0, 0) - SIMD3(0, 0.001, 0)), segments: 18)
            for k in 0..<13 {
                let a = Float(k) / 13 * 2 * .pi
                m.rock(at(cos(a) * 0.145, sin(a) * 0.145) - SIMD3(0, 0.006, 0), size: rng.range(0.022, 0.034), rng: &rng, swatch: .stone)
            }
            for k in 0..<4 { m.tuft(at(-0.12 + 0.03 * Float(k), -0.15), rng: &rng) }
            if level >= 2 {
                m.duck(at(0.03, 0.03) + SIMD3(0, 0.013, 0), yaw: 0.5)
                m.duck(at(-0.05, -0.01) + SIMD3(0, 0.013, 0), yaw: -0.4)
            }
            if level >= 3 {
                for k in 0..<4 {
                    let a = Float(k) * 1.7 + 0.8
                    let p = at(cos(a) * 0.09, sin(a) * 0.09) + SIMD3(0, 0.013, 0)
                    m.paint(.leafLight, 2 + k % 2)
                    m.cylinder(0.021, height: 0.003, at: xf(p), segments: 8)
                    if k % 2 == 0 { m.paint(.pink); m.sphere(0.01, at: xf(p + SIMD3(0, 0.008, 0)), segments: 6, rings: 3) }
                }
            }
        }
        return finish(m, name: "keepsake")
    }

    /// The colors behind `HarborKeepsakes.Kind.name(look:)`, in the same order.
    private static func recolor(_ kind: HarborKeepsakes.Kind, look: Int) -> [IslandSwatch: IslandSwatch] {
        guard look > 0 else { return [:] }
        let (from, to): ([IslandSwatch], [IslandSwatch]) = switch kind {
        case .flowers: ([.pink, .yellow, .white, .lavender, .orange, .red], [.red, .white, .yellow, .pink])
        case .tree: ([.leaf, .leafLight, .pine, .palmLeaf, .autumn], [.pink, .autumn, .yellow, .red])
        case .hens: ([.white, .terracotta], [.ink, .thatch, .stoneDark, .wood])
        case .lantern: ([.woodDark, .iron], [.red, .seaBlue, .leaf, .yellow])
        case .garden: ([.orange], [.red, .yellow, .white, .lavender])
        case .goat: ([.white, .driftwood, .paper], [.ink, .wood, .stoneDark, .thatch])
        case .bench: ([.wood, .red], [.seaBlue, .red, .leaf, .yellow])
        case .pond: ([.yellow], [.white, .wood, .stoneDark, .ink])
        }
        let color = to[(look - 1) % to.count]
        return Dictionary(uniqueKeysWithValues: from.map { ($0, color) })
    }
}

extension IslandMesh {
    mutating func hen(_ base: SIMD3<Float>, yaw: Float, scale s: Float, body: IslandSwatch) {
        with(xf(base, yaw: yaw, scale: SIMD3(repeating: s))) { m in
            m.paint(.orange)
            for x: Float in [-0.012, 0.012] { m.cylinder(0.003, height: 0.025, at: xf(x, 0, 0), segments: 4) }
            m.paint(body)
            m.sphere(0.034, at: xf(0, 0.045, 0), scale: [0.85, 0.85, 1.15], segments: 9, rings: 6)
            m.sphere(0.019, at: xf(0, 0.082, 0.03), segments: 8, rings: 5)
            m.box([0.012, 0.034, 0.03], at: xf(0, 0.066, -0.036, pitch: -0.5), radius: 0.004)
            m.paint(.red)
            m.box([0.005, 0.014, 0.02], at: xf(0, 0.101, 0.03), radius: 0.002)
            m.paint(.orange)
            m.cylinder(0.006, 0, height: 0.016, at: xf(0, 0.081, 0.046, pitch: .pi / 2), segments: 4)
        }
    }

    mutating func goat(_ base: SIMD3<Float>, yaw: Float, scale s: Float, body: IslandSwatch) {
        with(xf(base, yaw: yaw, scale: SIMD3(repeating: s))) { m in
            m.paint(.woodDark, 2)
            for x: Float in [-0.02, 0.02] { for z: Float in [-0.036, 0.036] { m.cylinder(0.007, height: 0.055, at: xf(x, 0, z), segments: 5) } }
            m.paint(body)
            m.sphere(0.042, at: xf(0, 0.078, 0), scale: [0.8, 0.8, 1.45], segments: 10, rings: 6)
            m.rod(from: [0, 0.09, 0.05], to: [0, 0.135, 0.075], radius: 0.015, segments: 6)
            m.sphere(0.021, at: xf(0, 0.14, 0.085), scale: [0.85, 0.85, 1.35], segments: 8, rings: 5)
            m.box([0.012, 0.025, 0.012], at: xf(0, 0.105, -0.062, pitch: 0.5), radius: 0.004)
            m.paint(.stoneDark)
            for x: Float in [-0.009, 0.009] { m.rod(from: [x, 0.155, 0.078], to: [x * 1.8, 0.182, 0.06], radius: 0.004, segments: 4) }
        }
    }

    mutating func duck(_ base: SIMD3<Float>, yaw: Float) {
        with(xf(base, yaw: yaw)) { m in
            m.paint(.yellow)
            m.sphere(0.019, at: xf(0, 0.007, 0), scale: [0.85, 0.7, 1.3], segments: 8, rings: 5)
            m.sphere(0.012, at: xf(0, 0.025, 0.017), segments: 7, rings: 4)
            m.paint(.orange)
            m.box([0.008, 0.004, 0.011], at: xf(0, 0.023, 0.031), radius: 0.001)
        }
    }
}
