import RealityKit
import simd

/// The wall around a ring of plots, with a gate where each avenue goes through. It goes up with the fortress:
/// rubble, a fence, sharpened logs, then stone, then towers, then gold.
extension HarborModels {
    /// Half the width of a gateway.
    private static let gateway: Float = 0.27

    static func wall(ring: Int, tier: Int) -> Entity {
        var rng = IslandRandom("wall-\(ring)")
        var m = IslandMesh()
        m.detail = 0.7
        var markers: [Entity] = []
        let out = HarborPlan.wall(ring: ring)
        for side in 0..<4 {
            m.with(xf(0, 0, 0, yaw: Float(side) * .pi / 2)) { m in
                for s: Float in [-1, 1] {
                    let length = out - gateway
                    m.with(xf(s * (gateway + length / 2), 0, out)) { m in run(&m, &rng, length: length, tier: tier) }
                }
                if tier > 0 { gatePosts(&m, out: out, tier: tier) }
            }
        }
        for x: Float in [-1, 1] { for z: Float in [-1, 1] { corner(&m, &rng, at: [x * out, z * out], ring: ring, tier: tier) } }
        // Flags at the front gate of the outermost walls.
        if tier >= 3 { for s: Float in [-1, 1] { markers.append(banner(&m, at: [s * (gateway + 0.02), wallHeight(tier) + 0.08, out], pole: 0.16, scale: 1.2)) } }
        return finish(m, markers, name: "wall")
    }

    private static func wallHeight(_ tier: Int) -> Float {
        switch tier {
        case ...0: 0.06
        case 1: 0.12
        case 2: 0.17
        case 3: 0.14
        case 4: 0.18
        case 5, 6: 0.2
        default: 0.22
        }
    }

    private static func masonry(_ tier: Int) -> (wall: IslandSwatch, trim: IslandSwatch, roof: IslandSwatch) {
        switch tier {
        case ...5: (.stone, .stoneDark, .red)
        case 6: (.stoneWarm, .stoneDark, .seaBlue)
        case 7: (.plaster, .brass, .yellow)
        default: (.white, .brass, .yellow)
        }
    }

    /// One straight stretch, centered, running along x.
    private static func run(_ m: inout IslandMesh, _ rng: inout IslandRandom, length: Float, tier: Int) {
        let h = wallHeight(tier)
        switch tier {
        case ...0:
            // Footings of the old wall, with most of it gone.
            let count = Int(length / 0.13)
            for k in 0..<count where !rng.chance(0.4) {
                m.paint(.stoneDark, rng.shade(2))
                m.box([0.11, rng.range(0.03, 0.1), 0.08], at: xf(-length / 2 + (Float(k) + 0.5) * length / Float(count), 0.02, 0, yaw: rng.jitter(0.12)), radius: 0.012)
            }
        case 1:
            let count = max(Int((length / 0.2).rounded()), 1)
            for k in 0...count {
                m.paint(.wood, rng.shade(1))
                m.box([0.03, h, 0.03], at: xf(-length / 2 + Float(k) * length / Float(count), h / 2, 0), radius: 0.004)
            }
            m.paint(.woodLight, 2)
            for y: Float in [0.42, 0.8] { m.box([length, 0.018, 0.014], at: xf(0, h * y, 0)) }
        case 2:
            let count = max(Int((length / 0.078).rounded()), 1), step = length / Float(count)
            for k in 0..<count {
                let x = -length / 2 + (Float(k) + 0.5) * step
                m.paint(.wood, rng.shade(2))
                m.cylinder(0.038, height: h, at: xf(x, 0, 0), segments: 7, caps: false)
                m.paint(.woodLight, 4)
                m.cylinder(0.038, 0, height: 0.055, at: xf(x, h, 0), segments: 7, caps: false)
            }
            m.paint(.woodDark, 2)
            m.box([length, 0.022, 0.02], at: xf(0, h * 0.62, -0.04))
        default:
            let look = masonry(tier)
            m.paint(look.wall, 3)
            m.box([length, h, 0.085], at: xf(0, h / 2, 0), radius: 0.008)
            m.paint(look.trim, 3)
            m.box([length, 0.022, 0.105], at: xf(0, h - 0.018, 0), radius: 0.005)
            m.paint(look.wall, 1)
            m.box([length, 0.035, 0.105], at: xf(0, 0.017, 0), radius: 0.005)
            for face: Float in [-1, 1] {
                for _ in 0..<Int(length / 0.3) {
                    m.paint(look.wall, rng.shade(2) - 1)
                    m.box([0.07, 0.034, 0.008], at: xf(rng.jitter(length / 2 - 0.05), rng.range(0.05, h - 0.05), face * 0.043), radius: 0.003)
                }
            }
            if tier >= 4 { teeth(&m, at: xf(0, h - 0.004, 0), length: length - 0.02, thick: 0.085, swatch: look.wall, size: 0.06) }
        }
    }

    private static func gatePosts(_ m: inout IslandMesh, out: Float, tier: Int) {
        let h = wallHeight(tier) + 0.07
        for s: Float in [-1, 1] {
            let x = s * gateway
            if tier <= 2 {
                m.paint(.woodDark, 3)
                m.box([0.055, h + 0.05, 0.055], at: xf(x, (h + 0.05) / 2, out), radius: 0.006)
            } else {
                let look = masonry(tier)
                m.paint(look.wall, 4)
                m.box([0.12, h, 0.13], at: xf(x, h / 2, out), radius: 0.01)
                m.paint(look.trim, 3)
                m.box([0.145, 0.028, 0.155], at: xf(x, h, out), radius: 0.008)
            }
        }
    }

    private static func corner(_ m: inout IslandMesh, _ rng: inout IslandRandom, at p: SIMD2<Float>, ring: Int, tier: Int) {
        let h = wallHeight(tier)
        switch tier {
        case ...0: m.rock([p.x, -0.02, p.y], size: 0.11, rng: &rng)
        case 1, 2:
            m.paint(.woodDark, 2)
            m.box([0.075, h + 0.09, 0.075], at: xf(p.x, (h + 0.09) / 2, p.y), radius: 0.008)
        case 3, 4:
            let look = masonry(tier)
            m.paint(look.wall, 4)
            m.box([0.16, h + 0.08, 0.16], at: xf(p.x, (h + 0.08) / 2, p.y), radius: 0.012)
            m.paint(look.trim, 3)
            m.box([0.185, 0.03, 0.185], at: xf(p.x, h + 0.08, p.y), radius: 0.008)
        default:
            let look = masonry(tier)
            wallTower(&m, &rng, x: p.x, z: p.y, ring: ring, height: h + 0.2, wall: look.wall, roof: look.roof, trim: look.trim)
        }
    }

    /// Four pegs and a string round a plot nobody has built on.
    static func emptyPlot(half: Float) -> Entity {
        var m = IslandMesh()
        m.detail = 0.6
        let r = half - 0.06
        for x: Float in [-1, 1] { for z: Float in [-1, 1] {
            m.paint(.woodLight, 3)
            m.box([0.022, 0.09, 0.022], at: xf(x * r, 0.045, z * r), radius: 0.003)
        } }
        m.paint(.rope, 4)
        for s: Float in [-1, 1] {
            m.box([r * 2, 0.007, 0.007], at: xf(0, 0.07, s * r))
            m.box([0.007, 0.007, r * 2], at: xf(s * r, 0.07, 0))
        }
        return finish(m, name: "plot")
    }

    /// Planks nailed across a workshop that's waiting for food, with a sign on them.
    static func boards(width w: Float, height h: Float, front z: Float, seed: String) -> Entity {
        var rng = IslandRandom("boards-" + seed)
        var m = IslandMesh()
        let at = z + 0.015
        m.paint(.woodDark, 2)
        for s: Float in [-1, 1] { m.box([0.04, h, 0.03], at: xf(s * w * 0.42, h / 2, at), radius: 0.004) }
        for k in 0..<3 {
            m.paint(.driftwood, 2 + k)
            m.box([w, h * 0.17, 0.022], at: xf(0, h * (0.24 + Float(k) * 0.28), at + 0.02, roll: rng.jitter(0.09)), radius: 0.004)
        }
        for s: Float in [-1, 1] {
            m.paint(.woodLight, 2)
            m.box([w * 1.05, 0.055, 0.022], at: xf(0, h * 0.52, at + 0.04, roll: s * atan2(h * 0.6, w)), radius: 0.004)
        }
        return finish(m, name: "boards")
    }
}
