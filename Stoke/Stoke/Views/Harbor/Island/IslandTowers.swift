import RealityKit
import simd

/// The later defenses. Each one looks like what it does: a harpoon, a catapult arm, a cannon, a bell, a dragon.
/// The first four stand on the corners of the second wall, so they rise clear of the houses around them.
extension HarborModels {
    /// The stone foot they share, wide enough to cover the wall's own corner tower.
    private static func footing(_ m: inout IslandMesh, _ rng: inout IslandRandom, height h: Float, wall: IslandSwatch, trim: IslandSwatch) {
        m.paint(wall, 3)
        m.lathe([[0, -0.05], [0.2, -0.05], [0.19, 0.05], [0.155, 0.1], [0.145, h - 0.06], [0.185, h - 0.01], [0.185, h + 0.02], [0, h + 0.02]], segments: 8, smoothAngle: 0.2)
        m.paint(trim, 3)
        m.cylinder(0.19, height: 0.024, at: xf(0, h - 0.02, 0), segments: 8)
        for k in 0..<8 {
            let a = (Float(k) + 0.5) / 8 * 2 * .pi
            m.paint(wall, 3 + k % 2)
            m.box([0.075, 0.06, 0.035], at: xf(sin(a) * 0.165, h + 0.045, cos(a) * 0.165, yaw: a), radius: 0.008)
            m.paint(wall, rng.shade(2) - 1)
            m.box([0.06, 0.034, 0.014], at: xf(sin(a) * 0.142, 0.14 + Float(k * 3 % 8) / 8 * (h - 0.24), cos(a) * 0.142, yaw: a), radius: 0.004)
        }
    }

    /// A giant crossbow with a red harpoon in it, aimed out to sea.
    static func harpoonTower(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let h: Float = 0.56
        footing(&m, &rng, height: h, wall: .stone, trim: .woodDark)
        m.paint(.woodDark, 3)
        m.cylinder(0.05, 0.035, height: 0.13, at: xf(0, h, 0), segments: 8)
        m.with(xf(0, h + 0.15, 0, yaw: .pi / 4, pitch: -0.2)) { m in
            m.paint(.wood, 3)
            m.box([0.06, 0.05, 0.38], at: xf(0, 0, 0), radius: 0.008)
            // The bow, in three straight pieces a side.
            m.paint(.red, 3)
            for s: Float in [-1, 1] {
                m.rod(from: [0, 0.01, 0.17], to: [s * 0.13, 0.01, 0.13], radius: 0.022, topRadius: 0.018, segments: 7)
                m.rod(from: [s * 0.13, 0.01, 0.13], to: [s * 0.23, 0.01, 0.03], radius: 0.018, topRadius: 0.01, segments: 7)
                m.paint(.canvas, 5)
                m.rod(from: [s * 0.23, 0.01, 0.03], to: [0, 0.04, -0.13], radius: 0.005, segments: 4)
                m.paint(.red, 3)
            }
            m.paint(.woodLight, 5)
            m.rod(from: [0, 0.045, -0.15], to: [0, 0.045, 0.29], radius: 0.013, segments: 7)
            m.paint(.silver, 5)
            m.cylinder(0.042, 0, height: 0.12, at: xf(0, 0.045, 0.28, pitch: .pi / 2), segments: 6)
        }
        return finish(m, name: "harpoonTower")
    }

    /// A long arm on a frame, with a boulder in the spoon and more beside it.
    static func catapult(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let h: Float = 0.34
        footing(&m, &rng, height: h, wall: .stoneWarm, trim: .stoneDark)
        m.with(xf(0, h + 0.03, 0, yaw: -.pi / 4)) { m in
            m.paint(.wood, 3)
            for s: Float in [-1, 1] {
                m.box([0.035, 0.04, 0.34], at: xf(s * 0.085, 0.03, 0), radius: 0.006)
                m.rod(from: [s * 0.085, 0.03, 0.11], to: [s * 0.085, 0.24, 0.02], radius: 0.017, segments: 6)
                m.rod(from: [s * 0.085, 0.03, -0.07], to: [s * 0.085, 0.24, 0.02], radius: 0.017, segments: 6)
                m.wheel([s * 0.125, 0.045, 0.12], radius: 0.055, yaw: .pi / 2, swatch: .woodDark)
                m.wheel([s * 0.125, 0.045, -0.12], radius: 0.055, yaw: .pi / 2, swatch: .woodDark)
            }
            m.paint(.red, 3)
            m.rod(from: [-0.12, 0.24, 0.02], to: [0.12, 0.24, 0.02], radius: 0.02, segments: 8)
            m.paint(.woodLight, 3)
            m.rod(from: [0, 0.12, 0.12], to: [0, 0.47, -0.2], radius: 0.022, topRadius: 0.017, segments: 7)
            m.paint(.iron, 3)
            m.box([0.1, 0.09, 0.08], at: xf(0, 0.11, 0.13), radius: 0.01)
            m.paint(.woodDark, 3)
            m.lathe([[0, 0], [0.05, 0.01], [0.078, 0.05], [0.066, 0.05], [0, 0.02]], segments: 10, at: xf(0, 0.465, -0.2))
            m.rock([0, 0.49, -0.2], size: 0.085, rng: &rng)
        }
        return finish(m, name: "catapult")
    }

    /// A fat black cannon on a red carriage, over a stack of balls.
    static func cannonTower(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let h: Float = 0.48
        footing(&m, &rng, height: h, wall: .stone, trim: .brass)
        m.with(xf(0, h + 0.02, 0, yaw: 0.75 * .pi)) { m in
            m.paint(.red, 3)
            for s: Float in [-1, 1] {
                m.box([0.03, 0.09, 0.2], at: xf(s * 0.075, 0.07, -0.02), radius: 0.008)
                m.wheel([s * 0.1, 0.05, 0.05], radius: 0.055, yaw: .pi / 2, swatch: .woodDark)
            }
            m.with(xf(0, 0.14, -0.02, pitch: .pi / 2 - 0.25)) { m in
                m.paint(.ink, 3)
                m.lathe([[0, -0.16], [0.05, -0.15], [0.078, -0.1], [0.07, 0.1], [0.06, 0.22], [0.078, 0.23], [0.078, 0.27], [0.045, 0.27], [0.04, 0.2], [0, 0.2]], segments: 14, smoothAngle: 0.5)
                m.sphere(0.026, at: xf(0, -0.175, 0), segments: 8, rings: 5)
                m.paint(.brass, 4)
                m.torus(0.074, 0.011, at: xf(0, 0.0, 0), segments: 16, sides: 5)
                m.torus(0.068, 0.01, at: xf(0, 0.14, 0), segments: 16, sides: 5)
            }
        }
        m.paint(.ink, 3)
        for p: SIMD3<Float> in [[0.19, 0.03, 0.12], [0.24, 0.03, 0.06], [0.24, 0.03, 0.15], [0.225, 0.085, 0.11]] { m.sphere(0.036, at: xf(p), segments: 10, rings: 7) }
        return finish(m, name: "cannonTower")
    }

    /// A great gold bell under a blue roof.
    static func stormBell(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let h: Float = 0.42
        footing(&m, &rng, height: h, wall: .plaster, trim: .seaBlue)
        m.paint(.woodDark, 3)
        for x: Float in [-1, 1] { for z: Float in [-1, 1] { m.cylinder(0.018, height: 0.34, at: xf(x * 0.12, h, z * 0.12), segments: 7) } }
        m.box([0.3, 0.03, 0.03], at: xf(0, h + 0.32, 0), radius: 0.004)
        m.paint(.brass, 4)
        m.lathe([[0, 0.05], [0.085, 0.045], [0.108, 0.03], [0.112, 0.04], [0.086, 0.09], [0.07, 0.17], [0.045, 0.215], [0, 0.225]], segments: 16, at: xf(0, h + 0.05, 0), smoothAngle: 1)
        m.sphere(0.028, at: xf(0, h + 0.075, 0), segments: 8, rings: 6)
        m.torus(0.022, 0.008, at: xf(0, h + 0.29, 0, pitch: .pi / 2), segments: 10, sides: 5)
        m.paint(.seaBlue, 3)
        m.lathe([[0, 0], [0.25, 0], [0.25, 0.02], [0.12, 0.09], [0, 0.2]], segments: 4, at: xf(0, h + 0.34, 0), smoothAngle: 0.1, startAngle: .pi / 4)
        let flag = banner(&m, at: [0, h + 0.53, 0], pole: 0.12, scale: 1.2)
        return finish(m, [flag], name: "stormBell")
    }

    /// Three humps, a long neck and a friendly face, looking in at the village.
    static func seaDragon(_ site: Site) -> Entity {
        var m = IslandMesh()
        let skin: IslandSwatch = .seafoam
        func hump(_ x: Float, _ z: Float, _ r: Float) {
            m.paint(skin, 2)
            m.torus(r, r * 0.42, at: xf(x, -r * 0.25, z, pitch: .pi / 2), segments: 20, sides: 9)
            m.paint(.orange, 3)
            for k in 0..<5 {
                let a = 0.5 + Float(k) / 4 * (.pi - 1)
                m.cylinder(r * 0.17, 0, height: r * 0.34, at: xf(x + cos(a) * r * 1.38, -r * 0.25 + sin(a) * r * 1.38, z, roll: a - .pi / 2), segments: 5)
            }
            m.foam()
            for s: Float in [-1, 1] { m.ring(inner: r * 0.45, outer: r * 0.62, segments: 14, at: xf(x + s * r, 0.006, z)) }
        }
        hump(0.2, 0, 0.17)
        hump(0.58, 0, 0.12)
        // The tail comes up past the last hump, with a fin on it.
        m.paint(skin, 2)
        m.rod(from: [0.82, -0.06, 0], to: [0.92, 0.14, 0], radius: 0.035, topRadius: 0.018, segments: 8)
        m.paint(.orange, 3)
        for s: Float in [-1, 1] { m.sphere(0.055, at: xf(0.935 + s * 0.03, 0.18, 0, roll: -s * 0.6), scale: [0.45, 1.1, 0.25], segments: 9, rings: 6) }
        // The neck, thick at the water and bending in towards the beach.
        let neck: [SIMD3<Float>] = [[-0.16, -0.08, 0], [-0.22, 0.12, 0], [-0.24, 0.3, 0], [-0.2, 0.46, 0.0], [-0.22, 0.56, -0.03]]
        for k in 0..<(neck.count - 1) {
            let r = 0.085 - Float(k) * 0.009
            m.paint(skin, 2)
            m.rod(from: neck[k], to: neck[k + 1], radius: r, topRadius: r - 0.009, segments: 12)
            m.sphere(r - 0.008, at: xf(neck[k + 1]), segments: 12, rings: 7)
            m.paint(.orange, 3)
            let mid = (neck[k] + neck[k + 1]) / 2
            m.cylinder(0.026, 0, height: 0.055, at: xf(mid + [0, 0, r * 0.85], pitch: .pi / 2), segments: 5)
            m.paint(.yellow, 4)
            m.sphere(r * 0.72, at: xf(mid + [0, 0, -r * 0.42]), scale: [0.8, 0.9, 0.7], segments: 9, rings: 6)
        }
        // The head looks back at the island (-z).
        m.with(xf(-0.22, 0.62, -0.05, yaw: .pi)) { m in
            m.paint(skin, 2)
            m.sphere(0.098, at: xf(0, 0, 0), scale: [1, 0.92, 1.05], segments: 14, rings: 9)
            m.sphere(0.07, at: xf(0, -0.03, 0.1), scale: [1.05, 0.72, 1.1], segments: 12, rings: 8)
            m.paint(.ink, 3)
            for s: Float in [-1, 1] { m.sphere(0.009, at: xf(s * 0.026, -0.008, 0.172), segments: 6, rings: 4) }
            m.box([0.075, 0.006, 0.01], at: xf(0, -0.05, 0.168), radius: 0.002)
            for s: Float in [-1, 1] {
                m.paint(.white, 5)
                m.sphere(0.034, at: xf(s * 0.055, 0.052, 0.062), segments: 10, rings: 7)
                m.paint(.ink, 2)
                m.sphere(0.017, at: xf(s * 0.058, 0.055, 0.088), segments: 8, rings: 5)
                m.paint(.yellow, 4)
                m.rod(from: [s * 0.045, 0.075, -0.01], to: [s * 0.075, 0.165, -0.035], radius: 0.017, topRadius: 0.004, segments: 7)
                m.paint(.orange, 3)
                m.sphere(0.05, at: xf(s * 0.115, 0.02, -0.03, yaw: s * 0.5, roll: s * 0.5), scale: [1, 0.55, 0.2], segments: 9, rings: 6)
            }
        }
        m.foam()
        m.ring(inner: 0.09, outer: 0.125, segments: 18, at: xf(-0.18, 0.006, 0))
        return finish(m, name: "seaDragon")
    }

    /// The top of a wall tower. Each wall has its own, so the rings of a big village don't all look alike.
    static func wallTower(_ m: inout IslandMesh, _ rng: inout IslandRandom, x: Float, z: Float, ring: Int, height h: Float, wall: IslandSwatch, roof: IslandSwatch, trim: IslandSwatch) {
        let r: Float = 0.105
        switch ring % 5 {
        case 1: tower(&m, &rng, x: x, z: z, radius: r, height: h, wall: wall, roof: roof, trim: trim, base: 0)
        case 2:
            // Open battlements with a fire bowl.
            tower(&m, &rng, x: x, z: z, radius: r * 1.1, height: h + 0.06, wall: wall, roof: nil, trim: trim, base: 0)
            m.paint(.iron, 3)
            m.lathe([[0, 0], [0.03, 0], [0.055, 0.045], [0.045, 0.045], [0, 0.02]], segments: 8, at: xf(x, h + 0.09, z))
            m.glow()
            m.cylinder(0.034, 0, height: 0.09, at: xf(x, h + 0.12, z), segments: 7)
        case 3:
            // An onion dome.
            tower(&m, &rng, x: x, z: z, radius: r, height: h, wall: wall, roof: nil, trim: trim, base: 0)
            m.paint(roof, 3)
            m.lathe([[0, 0], [0.07, 0], [0.105, 0.055], [0.1, 0.1], [0.055, 0.155], [0.02, 0.19], [0, 0.25]], segments: 14, at: xf(x, h + 0.03, z), smoothAngle: 1)
            m.paint(.brass, 4)
            m.sphere(0.018, at: xf(x, h + 0.28, z), segments: 8, rings: 5)
        case 4:
            // Square, with a steep pyramid.
            m.paint(wall, 3)
            m.box([r * 1.8, h + 0.04, r * 1.8], at: xf(x, (h + 0.04) / 2, z), radius: 0.01)
            m.paint(trim, 3)
            m.box([r * 2.15, 0.028, r * 2.15], at: xf(x, h + 0.04, z), radius: 0.006)
            m.paint(roof, 3)
            m.lathe([[0, 0], [r * 1.5, 0], [0, 0.27]], segments: 4, at: xf(x, h + 0.054, z), smoothAngle: 0.1, startAngle: .pi / 4)
            m.paint(.brass, 4)
            m.sphere(0.018, at: xf(x, h + 0.325, z), segments: 8, rings: 5)
        default:
            // A wooden hood on posts.
            tower(&m, &rng, x: x, z: z, radius: r, height: h - 0.02, wall: wall, roof: nil, trim: trim, base: 0)
            m.paint(.woodDark, 3)
            for k in 0..<4 {
                let a = Float(k) * .pi / 2 + .pi / 4
                m.cylinder(0.01, height: 0.13, at: xf(x + cos(a) * 0.085, h, z + sin(a) * 0.085), segments: 5)
            }
            m.paint(roof, 3)
            m.lathe([[0, 0], [0.15, 0], [0.15, 0.015], [0, 0.12]], segments: 6, at: xf(x, h + 0.13, z), smoothAngle: 0.1)
        }
    }
}
