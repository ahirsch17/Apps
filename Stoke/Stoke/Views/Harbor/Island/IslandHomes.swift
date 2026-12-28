import RealityKit
import simd

/// The homes of the twelve places. Each has a shape of its own that says where it is from across the island, and
/// grows up, not out: every level stands on the same plot. Level 3 always has gold on it and a flag.
extension HarborModels {
    static func placeHome(_ roof: HarborChapter.Roof, level: Int, site: Site) -> Entity {
        var rng = IslandRandom(site.seed + "-home")
        var m = IslandMesh()
        var markers: [Entity] = []
        let n = min(max(level, 1), 3)
        switch roof {
        case .red: appleHouse(&m, &rng, n, &markers)
        case .gold: farmhouse(&m, &rng, n, &markers)
        case .blue: gearHouse(&m, &rng, n, &markers)
        case .green: blockHouse(&m, &rng, n, &markers)
        case .pink: pagoda(&m, &rng, n, &markers)
        case .slate: villa(&m, &rng, n, &markers)
        case .orange: tentHouse(&m, &rng, n, &markers)
        case .night: observatory(&m, &rng, n, &markers)
        case .sea: boatHouse(&m, &rng, n, &markers)
        case .rose: mushroomHouse(&m, &rng, n, &markers)
        case .brown: longhouse(&m, &rng, n, &markers)
        case .lavender: studioHouse(&m, &rng, n, &markers)
        }
        return finish(m, markers, name: "home-\(roof)")
    }

    /// The same footprint under every home, so a level only ever adds height.
    private static func lot(_ m: inout IslandMesh, _ swatch: IslandSwatch) {
        m.slab(0.56, 0.52, height: 0.03, swatch: swatch)
    }

    /// A roof panel from one point of a cross-section to another, running `depth` along z.
    private static func panel(_ m: inout IslandMesh, _ a: SIMD2<Float>, _ b: SIMD2<Float>, depth: Float, z: Float = 0, thick: Float = 0.024) {
        let mid = (a + b) / 2, way = b - a
        m.box([simd_length(way) + 0.012, thick, depth], at: xf(mid.x, mid.y, z, roll: atan2(way.y, way.x)), radius: 0.006)
    }

    /// A flag on a gold ball, for the best house of its kind.
    private static func crown(_ m: inout IslandMesh, _ p: SIMD3<Float>, _ markers: inout [Entity]) {
        markers.append(banner(&m, at: p, pole: 0.13, scale: 1.2))
    }

    // MARK: Orchard: people live in the apples

    private static func appleHouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .grass)
        func home(_ p: SIMD3<Float>, _ r: Float, door hasDoor: Bool) {
            m.apple(p, radius: r)
            // On the skin, which bulges: everything sits a little proud of it.
            if hasDoor { door(&m, at: xf(p + [0, -r * 0.86, r * 0.93]), w: r * 0.42, h: r * 0.8, swatch: .woodDark) }
            for s: Float in [-1, 1] { window(&m, &rng, at: xf(p + [s * sin(0.62) * r * 0.97, r * 0.14, cos(0.62) * r * 0.97], yaw: s * 0.62), w: r * 0.25, h: r * 0.27, trim: .paper) }
        }
        switch n {
        case 1: home([0, 0.2, 0], 0.2, door: true)
        case 2:
            home([0, 0.22, 0], 0.225, door: true)
            home([0.02, 0.53, 0], 0.125, door: false)
        default:
            home([0, 0.23, 0], 0.235, door: true)
            m.paint(.brass, 4)
            m.torus(0.17, 0.014, at: xf(0, 0.43, 0), segments: 20, sides: 5)
            home([0, 0.58, 0], 0.165, door: false)
            crown(&m, [-0.02, 0.71, 0], &markers)
        }
        m.barrel([-0.22, 0.03, 0.2], size: 0.9, rng: &rng)
        m.apple([0.2, 0.065, 0.2], radius: 0.04)
    }

    // MARK: Hill farm: a barn with a silo, then a windmill

    private static func farmhouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .earth)
        let h: Float = [0.14, 0.23, 0.3][n - 1], w: Float = 0.17
        let line: [SIMD2<Float>] = [[-w, 0.03], [w, 0.03], [w, h], [w * 0.68, h + 0.13], [0, h + 0.19], [-w * 0.68, h + 0.13], [-w, h]]
        m.with(xf(-0.08, 0, 0)) { m in
            m.paint(.white, 3)
            m.prism(line, depth: 0.4)
            m.paint(.yellow, 3)
            panel(&m, [w + 0.02, h - 0.02], line[3], depth: 0.45)
            panel(&m, line[3], line[4], depth: 0.45)
            panel(&m, line[4], line[5], depth: 0.45)
            panel(&m, line[5], [-w - 0.02, h - 0.02], depth: 0.45)
            // Big double doors with a cross on each.
            m.paint(.red, 3)
            m.box([0.17, 0.13, 0.014], at: xf(0, 0.095, 0.202), radius: 0.003)
            m.paint(.white, 5)
            for s: Float in [-1, 1] { for a: Float in [-1, 1] { m.box([0.1, 0.01, 0.006], at: xf(s * 0.043, 0.095, 0.212, roll: a * 0.96)) } }
            window(&m, &rng, at: xf(0, h + 0.06, 0.202), w: 0.065, h: 0.06, trim: .red)
            if n > 1 { for x: Float in [-0.1, 0.1] { window(&m, &rng, at: xf(x, h - 0.03, 0.202), w: 0.045, h: 0.05, trim: .red) } }
        }
        let tall: Float = [0.3, 0.46, 0.66][n - 1]
        m.paint(n == 3 ? .paper : .silver, 3)
        m.cylinder(n == 3 ? 0.1 : 0.08, n == 3 ? 0.07 : 0.08, height: tall, at: xf(0.19, 0, 0.02), segments: 14)
        if n == 3 {
            // The silo has become a windmill.
            m.paint(.red, 3)
            m.lathe([[0, tall], [0.095, tall], [0.04, tall + 0.09], [0, tall + 0.11]], segments: 12, at: xf(0.19, 0, 0.02))
            let pivot = marker("blades", [0.19, tall - 0.03, 0.13])
            var b = IslandMesh()
            b.paint(.brass, 4)
            b.sphere(0.02, segments: 8, rings: 5)
            for k in 0..<4 {
                b.with(xf(0, 0, 0, roll: Float(k) * .pi / 2)) { b in
                    b.paint(.woodDark)
                    b.box([0.012, 0.22, 0.01], at: xf(0, 0.11, 0))
                    b.paint(.canvas, 4)
                    b.box([0.055, 0.15, 0.006], at: xf(0.03, 0.14, 0.002))
                }
            }
            pivot.addChild(b.entity(name: "sails"))
            markers.append(pivot)
            crown(&m, [-0.08, h + 0.19, 0], &markers)
        } else {
            m.paint(.red, 3)
            m.dome(0.085, at: xf(0.19, tall, 0.02), segments: 12, rings: 4)
        }
        m.paint(.yellow, 2)
        m.box([0.1, 0.07, 0.07], at: xf(0.18, 0.065, 0.2), radius: 0.008)
    }

    // MARK: Craft lane: a tall workshop with a gear on the front

    private static func gear(_ m: inout IslandMesh, _ at: float4x4, _ r: Float, _ swatch: IslandSwatch) {
        m.with(at) { m in
            m.paint(swatch, 4)
            m.torus(r * 0.78, r * 0.2, at: xf(0, 0, 0, pitch: .pi / 2), segments: 18, sides: 5)
            for k in 0..<8 { m.box([r * 0.3, r * 0.34, r * 0.3], at: xf(0, 0, 0, roll: Float(k) * .pi / 4) * xf(0, r * 0.98, 0), radius: 0.003) }
            for k in 0..<2 { m.box([r * 1.5, r * 0.2, r * 0.2], at: xf(0, 0, 0, roll: Float(k) * .pi / 2)) }
            m.sphere(r * 0.24, segments: 8, rings: 5)
        }
    }

    private static func gearHouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .stone)
        let h: Float = [0.2, 0.34, 0.48][n - 1]
        m.with(xf(-0.04, 0, 0)) { m in
            house(&m, w: 0.34, d: 0.36, h: h, y0: 0.03, rise: 0.17, wall: .terracotta, shade: 3)
            HarborModels.roof(&m, &rng, w: 0.34, d: 0.36, baseY: 0.03 + h, rise: 0.17, swatch: .seaBlue, rows: 4)
            m.paint(.woodDark, 2)
            for y in stride(from: Float(0.2), through: h, by: 0.14) { m.box([0.355, 0.018, 0.375], at: xf(0, y, 0)) }
            door(&m, at: xf(-0.09, 0.03, 0.182), w: 0.09, h: 0.14, swatch: .seaBlue)
            window(&m, &rng, at: xf(0.07, 0.11, 0.182), w: 0.1, h: 0.08)
            for k in 1..<max(n, 1) { for x: Float in [-0.09, 0.09] where k < n - 1 || x < 0 || n == 2 { window(&m, &rng, at: xf(x, 0.12 + Float(k) * 0.14, 0.182), w: 0.06, h: 0.065) } }
        }
        gear(&m, xf(-0.04, h + 0.06, 0.2), [0.085, 0.1, 0.115][n - 1], .brass)
        if n > 1 { gear(&m, xf(0.09, h - 0.07, 0.2), 0.055, .iron) }
        // Brick stacks up one side, more of them as the work grows.
        for k in 0..<n {
            let tall = h + 0.16 + Float(k) * 0.07, z = 0.12 - Float(k) * 0.13
            m.paint(.terracotta, 1)
            m.cylinder(0.048, 0.036, height: tall, at: xf(0.2, 0, z), segments: 10)
            m.paint(.stoneDark, 2)
            m.cylinder(0.046, height: 0.028, at: xf(0.2, tall - 0.01, z), segments: 10)
            if k < 2 { markers.append(marker("smoke", [0.2, tall + 0.04, z])) }
        }
        if n == 3 { crown(&m, [-0.04, h + 0.19, -0.1], &markers) }
    }

    // MARK: Schoolyard: toy blocks and pencils

    private static func pencil(_ m: inout IslandMesh, x: Float, z: Float, height h: Float, _ swatch: IslandSwatch) {
        m.paint(.pink, 3)
        m.cylinder(0.036, height: 0.035, at: xf(x, 0.02, z), segments: 6)
        m.paint(.silver, 4)
        m.cylinder(0.038, height: 0.022, at: xf(x, 0.055, z), segments: 6)
        m.paint(swatch, 3)
        m.cylinder(0.036, height: h - 0.077, at: xf(x, 0.077, z), segments: 6)
        m.paint(.skin1, 4)
        m.cylinder(0.036, 0.012, height: 0.06, at: xf(x, h, z), segments: 6)
        m.paint(.ink, 2)
        m.cylinder(0.012, 0, height: 0.022, at: xf(x, h + 0.06, z), segments: 6)
    }

    private static func blockHouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .meadow)
        let colors: [IslandSwatch] = [.red, .seaBlue, .yellow]
        var y: Float = 0.03
        for k in 0..<n {
            let s: Float = [0.27, 0.23, 0.19][k]
            m.with(xf(0, y + s / 2, 0, yaw: [0, 0.22, -0.18][k])) { m in
                m.paint(colors[k], 3)
                m.box([s, s, s], radius: 0.02)
                m.paint(.paper, 4)
                for a in 0..<4 { m.box([s * 0.76, s * 0.76, 0.006], at: xf(0, 0, 0, yaw: Float(a) * .pi / 2) * xf(0, 0, s / 2 + 0.001), radius: 0.003) }
                if k == 0 {
                    door(&m, at: xf(0, -s / 2, s / 2 + 0.006), w: 0.09, h: 0.15, swatch: .seaBlue)
                } else {
                    window(&m, &rng, at: xf(0, 0, s / 2 + 0.006), w: s * 0.4, h: s * 0.4, trim: colors[k])
                }
                // An A on one side, a ball on the other.
                m.paint(colors[k], 2)
                m.with(xf(s / 2 + 0.008, 0, 0, yaw: .pi / 2)) { m in
                    for t: Float in [-1, 1] { m.box([0.02, s * 0.58, 0.006], at: xf(t * s * 0.12, 0, 0, roll: t * 0.4)) }
                    m.box([s * 0.26, 0.018, 0.006], at: xf(0, -s * 0.07, 0))
                }
                m.sphere(s * 0.22, at: xf(-s / 2 - 0.004, 0, 0), scale: [0.12, 1, 1], segments: 12, rings: 7)
            }
            y += s
        }
        let top: Float = [0.19, 0.17, 0.14][n - 1]
        m.paint(.shirt4, 3)
        m.lathe([[0, y - 0.004], [top * 1.25, y - 0.004], [0, y + 0.15]], segments: 4, smoothAngle: 0.1, startAngle: .pi / 4)
        let pencils: [IslandSwatch] = [.yellow, .orange, .seafoam, .red]
        for (k, p) in ([[-0.21, 0.19], [0.21, 0.19], [0.21, -0.19], [-0.21, -0.19]] as [SIMD2<Float>]).enumerated() where k <= n {
            pencil(&m, x: p.x, z: p.y, height: 0.17 + Float(n) * 0.06 + Float(k % 2) * 0.04, pencils[k])
        }
        if n == 3 { crown(&m, [0, y + 0.14, 0], &markers) }
    }

    // MARK: Hot springs: roofs that turn up at the corners

    private static func pagoda(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .stone)
        var y: Float = 0.03
        for k in 0..<(n + 1) {
            let w = 0.31 - Float(k) * 0.055, h: Float = k == 0 ? 0.15 : 0.09
            m.paint(.white, 3)
            m.box([w, h, w], at: xf(0, y + h / 2, 0), radius: 0.006)
            m.paint(.red, 2)
            for x: Float in [-1, 1] { for z: Float in [-1, 1] { m.cylinder(0.013, height: h, at: xf(x * w / 2, y, z * w / 2), segments: 6) } }
            if k == 0 {
                door(&m, at: xf(0, y, w / 2 + 0.004), w: 0.1, h: 0.12, swatch: .red)
                for x: Float in [-0.1, 0.1] { window(&m, &rng, at: xf(x, y + 0.075, w / 2 + 0.003), w: 0.045, h: 0.06, trim: .woodDark) }
            } else {
                window(&m, &rng, at: xf(0, y + h / 2, w / 2 + 0.003), w: w * 0.4, h: 0.045, trim: .woodDark)
            }
            y += h
            // Square, dipping in the middle and lifting at the edge.
            let r = w * 1.04
            m.paint(.pink, 2)
            m.lathe([[0, y - 0.006], [r * 0.8, y - 0.006], [r, y + 0.022], [r * 0.99, y + 0.034], [r * 0.72, y + 0.03], [r * 0.4, y + 0.07], [0, y + 0.085]], segments: 4, smoothAngle: 0.1, startAngle: .pi / 4)
            m.paint(.brass, 4)
            for a in 0..<4 {
                let t = Float(a) * .pi / 2 + .pi / 4
                m.sphere(0.013, at: xf(cos(t) * r, y + 0.035, sin(t) * r), segments: 6, rings: 4)
            }
            y += 0.06
        }
        m.paint(.brass, 4)
        m.lathe([[0, y], [0.03, y], [0.014, y + 0.03], [0.022, y + 0.05], [0, y + 0.1]], segments: 8)
        if n == 3 { crown(&m, [0, y + 0.08, 0], &markers) }
        for x: Float in [-0.21, 0.21] {
            m.paint(.red, 3)
            m.sphere(0.03, at: xf(x, 0.14, 0.2), scale: [1, 1.2, 1], segments: 9, rings: 6)
            m.post(x, 0.17, 0.2, radius: 0.007)
        }
    }

    // MARK: Vineyard: a villa with a square tower

    private static func hipped(_ m: inout IslandMesh, x: Float, z: Float, y: Float, w: Float, d: Float, rise: Float, _ swatch: IslandSwatch) {
        m.paint(swatch, 3)
        m.lathe([[0, 0], [0.707, 0], [0.707, 0.09], [0, 1]], segments: 4, at: xf(x, y, z, scale: [w, rise, d]), smoothAngle: 0.1, startAngle: .pi / 4)
    }

    private static func villa(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .stoneWarm)
        let h: Float = [0.16, 0.24, 0.3][n - 1], tall: Float = [0.29, 0.45, 0.62][n - 1]
        m.paint(.plaster, 3)
        m.box([0.32, h, 0.3], at: xf(0.06, 0.03 + h / 2, -0.06), radius: 0.008)
        hipped(&m, x: 0.06, z: -0.06, y: 0.03 + h, w: 0.38, d: 0.36, rise: 0.11, .slate)
        m.paint(.plaster, 4)
        m.box([0.15, tall, 0.15], at: xf(-0.17, 0.03 + tall / 2, -0.02), radius: 0.006)
        m.paint(.slate, 1)
        m.box([0.17, 0.018, 0.17], at: xf(-0.17, tall - 0.08, -0.02), radius: 0.003)
        hipped(&m, x: -0.17, z: -0.02, y: 0.03 + tall, w: 0.2, d: 0.2, rise: 0.09, .slate)
        window(&m, &rng, at: xf(-0.17, tall - 0.02, 0.057), w: 0.05, h: 0.06, trim: .shirt5)
        if n > 1 { window(&m, &rng, at: xf(-0.17, 0.2, 0.057), w: 0.045, h: 0.06, trim: .shirt5) }
        // An arcade of arches, with vines and grapes hanging from it.
        for x: Float in [-0.06, 0.05, 0.16] {
            m.paint(.stoneDark, 1)
            m.box([0.07, 0.1, 0.01], at: xf(x + 0.02, 0.08, 0.092))
            m.cylinder(0.035, height: 0.01, at: xf(x + 0.02, 0.13, 0.087, pitch: .pi / 2), segments: 12)
            if n > 1 { window(&m, &rng, at: xf(x + 0.02, h - 0.02, 0.093), w: 0.04, h: 0.055, trim: .shirt5) }
        }
        m.paint(.woodDark)
        for x: Float in [-0.07, 0.24] { m.cylinder(0.01, height: 0.17, at: xf(x, 0.02, 0.22), segments: 6) }
        m.box([0.36, 0.016, 0.16], at: xf(0.085, 0.19, 0.16), radius: 0.003)
        m.paint(.leaf, 3)
        for k in 0..<6 { m.sphere(0.036, at: xf(-0.06 + Float(k) * 0.06, 0.205, 0.17 + Float(k % 2) * 0.04), scale: [1.2, 0.5, 1.2], segments: 8, rings: 5) }
        for x: Float in [0.0, 0.17] { m.grapes([x, 0.185, 0.225], grain: 0.0155) }
        if n == 3 {
            m.paint(.brass, 4)
            m.box([0.185, 0.02, 0.185], at: xf(-0.17, 0.035 + tall, -0.02), radius: 0.004)
            crown(&m, [-0.17, tall + 0.11, -0.02], &markers)
        }
    }

    // MARK: Fairground: a big top to live in

    private static func tentHouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .meadow)
        let stripes = 14
        func drum(_ r: Float, _ y: Float, _ h: Float) {
            m.lathe([[r, y], [r, y + h]], segments: stripes, smoothAngle: 0.1, paints: { IslandPaint($0 % 2 == 0 ? .orange : .white) })
        }
        let h: Float = [0.15, 0.17, 0.19][n - 1]
        drum(0.225, 0.02, h)
        m.stripedCone(0.27, height: [0.21, 0.17, 0.17][n - 1], y: 0.02 + h, a: .orange, b: .white, stripes: stripes)
        var top = 0.02 + h + [0.21, 0.1, 0.1][n - 1]
        for k in 1..<n + 0 where n > 1 {
            let r = 0.15 - Float(k - 1) * 0.045
            drum(r, top - 0.03, 0.13)
            m.stripedCone(r * 1.25, height: k == n - 1 ? 0.18 : 0.12, y: top + 0.1, a: k % 2 == 1 ? .seaBlue : .red, b: .white, stripes: stripes)
            top += k == n - 1 ? 0.28 : 0.17
        }
        // The flap is pulled back over a round-topped door.
        m.paint(.red, 3)
        m.box([0.13, 0.15, 0.03], at: xf(0, 0.09, 0.222), radius: 0.012)
        door(&m, at: xf(0, 0.02, 0.238), w: 0.085, h: 0.125, swatch: .yellow)
        m.paint(.yellow, 5)
        m.star(xf(0, 0.2, 0.245), radius: 0.04)
        m.paint(.brass, 4)
        m.sphere(0.022, at: xf(0, top, 0), segments: 8, rings: 5)
        if n == 3 { crown(&m, [0, top, 0], &markers) } else { markers.append(marker("flag", [0, top + 0.06, 0])); m.post(0, 0, 0.07, radius: 0.006, y: top) }
        // A ball for the act.
        m.paint(.red, 3)
        m.sphere(0.045, at: xf(0.21, 0.075, 0.2), segments: 12, rings: 8)
        m.paint(.yellow, 4)
        m.torus(0.044, 0.007, at: xf(0.21, 0.075, 0.2, pitch: 0.4), segments: 16, sides: 4)
    }

    // MARK: Star hill: a dome with a telescope out of it

    private static func observatory(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .stoneDark)
        let h: Float = [0.15, 0.3, 0.44][n - 1], r: Float = 0.19
        m.paint(.white, 3)
        m.cylinder(r * 1.04, r * 0.96, height: h, at: xf(0, 0.02, 0), segments: 18)
        for k in 1...n {
            m.paint(k == n ? .brass : .slateDark, 3)
            m.cylinder(r * 1.06, height: 0.02, at: xf(0, 0.02 + h * Float(k) / Float(n) - 0.02, 0), segments: 18)
        }
        m.paint(.slateDark, 3)
        m.dome(r, at: xf(0, 0.02 + h, 0), segments: 18, rings: 6)
        // The slit, and what looks out of it.
        m.paint(.ink, 1)
        for k in 0..<5 {
            let a = 0.3 + Float(k) * 0.26
            m.box([0.07, 0.055, 0.012], at: xf(0, 0.02 + h + sin(a) * r, cos(a) * r, pitch: -a), radius: 0.002)
        }
        let eye: SIMD3<Float> = [0, 0.02 + h + 0.1, 0.08], way = simd_normalize(SIMD3<Float>(0, 0.75, 1))
        m.paint(.brass, 4)
        m.rod(from: eye, to: eye + way * 0.2, radius: 0.03, topRadius: 0.036, segments: 12)
        m.paint(.white, 5)
        m.rod(from: eye + way * 0.19, to: eye + way * 0.215, radius: 0.042, segments: 12)
        m.paint(.yellow, 4)
        for (a, b, s) in [(1.0, 0.5, 0.036), (-0.9, 0.7, 0.044), (0.75, 1.0, 0.026), (-0.5, 0.25, 0.026)] as [(Float, Float, Float)] {
            m.star(xf(sin(a) * cos(b) * r, 0.02 + h + sin(b) * r, cos(a) * cos(b) * r, yaw: a, pitch: -b), radius: s)
        }
        door(&m, at: xf(0, 0.02, r * 1.03), w: 0.085, h: 0.125, swatch: .slateDark)
        for k in 0..<n { for s: Float in [-1, 1] { window(&m, &rng, at: xf(s * sin(0.75) * r, 0.1 + Float(k) * 0.145, cos(0.75) * r, yaw: s * 0.75), w: 0.045, h: 0.06, trim: .slateDark) } }
        if n == 3 { crown(&m, [0, 0.02 + h + r * 0.96, -0.05], &markers) }
    }

    // MARK: Old port: a boat turned over for a roof

    private static func boatHouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .sand)
        let h: Float = [0.13, 0.26, 0.38][n - 1]
        for k in 0..<Int(h / 0.032) {
            m.paint(.white, 3 + k % 2)
            m.box([0.36, 0.03, 0.27], at: xf(0, 0.046 + Float(k) * 0.032, 0), radius: 0.004)
        }
        let y = 0.03 + h
        // The hull, keel up, with a painted waterline.
        m.paint(.seafoam, 2)
        m.dome(0.19, at: xf(0, y, 0), scale: [1.48, 1, 1], segments: 20, rings: 6)
        m.paint(.white, 4)
        m.cylinder(0.194, 0.191, height: 0.034, at: xf(0, y, 0, scale: [1.48, 1, 1]), segments: 20)
        m.paint(.red, 3)
        func keel(_ k: Int) -> SIMD3<Float> {
            let a = Float(k) / 14 * .pi
            return [-cos(a) * 0.284, y + sin(a) * 0.194, 0]
        }
        for k in 0..<14 { m.rod(from: keel(k), to: keel(k + 1), radius: 0.015, segments: 6) }
        door(&m, at: xf(-0.08, 0.03, 0.138), w: 0.085, h: 0.12, swatch: .seaBlue)
        for k in 0..<n {
            for x: Float in k == 0 ? [0.08] : [-0.09, 0.09] {
                m.paint(.brass, 4)
                m.torus(0.032, 0.008, at: xf(x, 0.1 + Float(k) * 0.125, 0.139, pitch: .pi / 2), segments: 14, sides: 5)
                m.glow()
                m.cylinder(0.03, height: 0.006, at: xf(x, 0.1 + Float(k) * 0.125, 0.136, pitch: .pi / 2), segments: 14)
            }
        }
        // An anchor against the wall, and a ring buoy.
        m.paint(.iron, 2)
        m.rod(from: [0.22, 0.04, 0.2], to: [0.22, 0.2, 0.17], radius: 0.011, segments: 6)
        m.rod(from: [0.17, 0.165, 0.177], to: [0.27, 0.165, 0.177], radius: 0.008, segments: 6)
        for s: Float in [-1, 1] { m.rod(from: [0.22, 0.045, 0.2], to: [0.22 + s * 0.055, 0.09, 0.195], radius: 0.011, topRadius: 0.006, segments: 6) }
        m.torus(0.02, 0.006, at: xf(0.22, 0.215, 0.167, pitch: .pi / 2), segments: 12, sides: 4)
        for k in 0..<8 {
            let a = Float(k) * .pi / 4
            m.paint(k % 2 == 0 ? .red : .white, 3)
            m.sphere(0.022, at: xf(-0.21 + cos(a) * 0.045, 0.085 + sin(a) * 0.045, 0.2), segments: 7, rings: 5)
        }
        if n == 3 {
            // A crow's nest through the keel.
            m.paint(.woodDark, 2)
            m.cylinder(0.014, height: 0.3, at: xf(0, y + 0.15, 0), segments: 7)
            m.paint(.brass, 3)
            m.lathe([[0, 0], [0.045, 0], [0.06, 0.055], [0.05, 0.055], [0, 0.02]], segments: 10, at: xf(0, y + 0.31, 0))
            crown(&m, [0, y + 0.42, 0], &markers)
        }
    }

    // MARK: Rose gardens: mushrooms

    private static func mushroomHouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .grass)
        func mushroom(_ x: Float, _ z: Float, _ r: Float, _ h: Float, _ swatch: IslandSwatch, door hasDoor: Bool) {
            m.paint(.paper, 3)
            m.lathe([[0, 0], [r * 0.7, 0], [r * 0.56, h * 0.3], [r * 0.5, h * 0.8], [r * 0.6, h], [0, h]], segments: 14, at: xf(x, 0.02, z), smoothAngle: 1)
            m.paint(.canvas, 2)
            m.cylinder(r * 0.6, r * 0.96, height: r * 0.12, at: xf(x, 0.02 + h - r * 0.1, z), segments: 18)
            m.paint(swatch, 3)
            m.dome(r, at: xf(x, 0.02 + h, z), scale: [1, 0.82, 1], segments: 18, rings: 6)
            m.paint(.white, 5)
            for (a, b, s) in [(0.2, 0.45, 0.17), (1.3, 0.75, 0.2), (-0.9, 0.6, 0.19), (2.6, 0.5, 0.18), (-2.2, 0.55, 0.2), (0.3, 1.15, 0.17), (0.75, 0.2, 0.12), (-0.4, 0.15, 0.11)] as [(Float, Float, Float)] {
                m.sphere(r * s, at: xf(x + sin(a) * cos(b) * r, 0.02 + h + sin(b) * r * 0.82, z + cos(a) * cos(b) * r, yaw: a, pitch: -b * 0.9), scale: [1, 1, 0.3], segments: 10, rings: 6)
            }
            if hasDoor { door(&m, at: xf(x, 0.02, z + r * 0.62), w: r * 0.44, h: min(h * 0.62, 0.14), swatch: .shirt4) }
            if h > 0.24 { window(&m, &rng, at: xf(x, 0.02 + h * 0.72, z + r * 0.52), w: r * 0.26, h: r * 0.28, trim: .woodLight, flowers: true) }
        }
        switch n {
        case 1: mushroom(0, 0, 0.23, 0.17, .terracotta, door: true)
        case 2:
            mushroom(-0.04, -0.03, 0.215, 0.33, .terracotta, door: true)
            mushroom(0.18, 0.13, 0.1, 0.12, .pink, door: true)
        default:
            mushroom(-0.03, -0.06, 0.21, 0.52, .terracotta, door: true)
            mushroom(0.18, 0.12, 0.11, 0.26, .pink, door: true)
            mushroom(-0.2, 0.14, 0.08, 0.13, .yellow, door: true)
            m.paint(.brass, 4)
            m.torus(0.125, 0.012, at: xf(-0.03, 0.3, -0.06), segments: 18, sides: 5)
            crown(&m, [-0.03, 0.7, -0.06], &markers)
        }
        m.bush([-0.2, 0.02, -0.18], size: 0.08, rng: &rng, flowers: true)
        m.bush([0.21, 0.02, -0.17], size: 0.08, rng: &rng, flowers: true)
    }

    // MARK: Stables: a log A-frame under a horseshoe

    private static func longhouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .earth)
        let wall: Float = [0.02, 0.15, 0.27][n - 1], peak = wall + 0.37
        if n > 1 { logWalls(&m, w: 0.38, d: 0.36, y0: 0.03, rows: Int(wall / 0.045), r: 0.025) }
        m.paint(.woodLight, 3)
        m.prism([[-0.2, wall], [0.2, wall], [0, peak - 0.02]], depth: 0.36, at: xf(0, 0.02, 0))
        for k in 0..<4 {
            m.paint(.wood, 1 + k % 2)
            let y = 0.05 + Float(k) * 0.075, half = 0.2 * (1 - y / (peak - wall))
            m.box([half * 2, 0.012, 0.37], at: xf(0, wall + y, 0))
        }
        m.paint(.woodDark, 3)
        panel(&m, [0.27, wall - 0.03], [-0.015, peak + 0.03], depth: 0.46, thick: 0.034)
        panel(&m, [-0.27, wall - 0.03], [0.015, peak + 0.03], depth: 0.46, thick: 0.034)
        // The rafters cross at both ends.
        m.paint(.wood, 4)
        for z: Float in [-0.235, 0.235] { for s: Float in [-1, 1] { m.rod(from: [s * 0.285, wall - 0.05, z], to: [-s * 0.055, peak + 0.1, z], radius: 0.015, segments: 6) } }
        door(&m, at: xf(0, 0.03, n > 1 ? 0.21 : 0.19), w: 0.11, h: 0.14, swatch: .red)
        if n > 1 { for x: Float in [-0.13, 0.13] { window(&m, &rng, at: xf(x, 0.12, 0.212), w: 0.05, h: 0.055, trim: .woodLight) } }
        // A horseshoe, open side up.
        let shoe: SIMD3<Float> = [0, wall + (n > 1 ? 0.13 : 0.22), 0.21], r: Float = n > 1 ? 0.065 : 0.05
        m.paint(n == 3 ? .brass : .silver, 5)
        for k in 0..<10 {
            let a = -0.35 - Float(k) / 10 * (.pi - 0.7) - 0.0, b = -0.35 - Float(k + 1) / 10 * (.pi - 0.7)
            m.rod(from: shoe + [cos(a) * r, sin(a) * r, 0], to: shoe + [cos(b) * r, sin(b) * r, 0], radius: 0.014, segments: 6)
        }
        for s: Float in [-1, 1] { m.rod(from: shoe + [s * r * 0.94, -r * 0.34, 0], to: shoe + [s * r * 0.8, r * 0.75, 0], radius: 0.014, segments: 6) }
        if n == 3 { crown(&m, [0, peak + 0.04, 0], &markers) }
        m.paint(.yellow, 2)
        m.cylinder(0.05, height: 0.09, at: xf(0.24, 0.08, 0.2, roll: .pi / 2), segments: 12)
    }

    // MARK: Arts quarter: crooked boxes and a paintbrush

    private static func studioHouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, _ n: Int, _ markers: inout [Entity]) {
        lot(&m, .paper)
        let colors: [IslandSwatch] = [.shirt5, .yellow, .seafoam, .pink]
        var y: Float = 0.03
        for k in 0...n {
            let w: Float = [0.3, 0.25, 0.22, 0.18][k], h: Float = [0.17, 0.14, 0.14, 0.13][k], x: Float = [-0.05, 0.01, -0.07, -0.02][k]
            m.with(xf(x, y, 0, yaw: [0, 0.3, -0.25, 0.2][k], roll: [0, -0.05, 0.06, -0.05][k])) { m in
                m.paint(colors[k], 3)
                m.box([w, h, w * 0.95], at: xf(0, h / 2, 0), radius: 0.012)
                m.paint(colors[(k + 1) % 4], 3)
                m.box([w + 0.03, 0.022, w * 0.95 + 0.03], at: xf(0, h, 0), radius: 0.006)
                if k == 0 {
                    door(&m, at: xf(-0.07, 0, w * 0.475 + 0.003), w: 0.08, h: 0.13, swatch: .orange)
                    window(&m, &rng, at: xf(0.06, h / 2 + 0.01, w * 0.475 + 0.002), w: 0.08, h: 0.075)
                } else {
                    window(&m, &rng, at: xf(0, h / 2, w * 0.475 + 0.002), w: k % 2 == 0 ? 0.05 : 0.09, h: 0.07)
                }
                // Paint running down from the roof.
                m.paint(colors[(k + 1) % 4], 4)
                for (t, long) in [(-0.4, 0.05), (-0.28, 0.08), (0.38, 0.065)] as [(Float, Float)] { m.box([0.022, long, 0.01], at: xf(t * w, h - long / 2, w * 0.475 + 0.003), radius: 0.005) }
            }
            y += h + 0.008
        }
        // A brush as tall as the house, bristles up.
        let tall = y * 0.72
        m.paint(.red, 3)
        m.rod(from: [0.2, 0.02, 0.17], to: [0.2, tall, 0.15], radius: 0.018, topRadius: 0.026, segments: 9)
        m.paint(n == 3 ? .brass : .silver, 4)
        m.rod(from: [0.2, tall, 0.15], to: [0.2, tall + 0.06, 0.148], radius: 0.03, segments: 10)
        m.paint(.seaBlue, 3)
        m.lathe([[0, 0], [0.03, 0], [0.043, 0.04], [0.028, 0.09], [0, 0.125]], segments: 10, at: xf(0.2, tall + 0.06, 0.148), smoothAngle: 1)
        if n == 3 { crown(&m, [-0.02, y, 0], &markers) }
    }
}
