import RealityKit
import simd

extension IslandMesh {
    /// A bare trunk with a few broken branches.
    mutating func deadTree(_ base: SIMD3<Float>, height: Float, rng: inout IslandRandom) {
        let a = rng.range(0, 2 * .pi)
        let lean = SIMD3<Float>(cos(a), 0, sin(a)) * height * rng.range(0.06, 0.2)
        let mid = base + lean * 0.4 + SIMD3(0, height * 0.55, 0), top = base + lean + SIMD3(0, height, 0)
        paint(.driftwood, rng.shade(1) - 1)
        rod(from: base - SIMD3(0, 0.02, 0), to: mid, radius: 0.028, topRadius: 0.019, segments: 6)
        rod(from: mid, to: top, radius: 0.019, topRadius: 0.006, segments: 5)
        for k in 0..<4 {
            let t = 0.4 + Float(k) * 0.14
            let from = t < 0.55 ? simd_mix(base, mid, SIMD3(repeating: t / 0.55)) : simd_mix(mid, top, SIMD3(repeating: (t - 0.55) / 0.45))
            let b = a + 1 + Float(k) * 2.2
            let reach = height * rng.range(0.16, 0.3) * (1.2 - t * 0.6)
            rod(from: from, to: from + SIMD3(cos(b) * reach, reach * 0.65, sin(b) * reach), radius: 0.011, topRadius: 0.003, segments: 4)
        }
    }

    /// Dry thorny scrub.
    mutating func bramble(_ base: SIMD3<Float>, size: Float, rng: inout IslandRandom) {
        for k in 0..<7 {
            paint(k % 2 == 0 ? .driftwood : .thatchDark, rng.shade(1) - 1)
            let a = Float(k) * 0.9 + rng.jitter(0.3)
            let r = size * rng.range(0.6, 1)
            rod(from: base, to: base + SIMD3(cos(a) * r, size * rng.range(0.35, 0.9), sin(a) * r), radius: 0.006, topRadius: 0.002, segments: 3)
        }
    }

    /// A lantern post lying where it fell.
    mutating func fallenPost(_ base: SIMD3<Float>, yaw: Float) {
        let d = SIMD3<Float>(cos(yaw), 0, sin(yaw))
        paint(.woodDark, 2)
        rod(from: base + SIMD3(0, 0.012, 0), to: base + d * 0.22 + SIMD3(0, 0.014, 0), radius: 0.011, segments: 5)
        paint(.iron, 3)
        box([0.045, 0.04, 0.045], at: xf(base + d * 0.25 + SIMD3(0, 0.018, 0), yaw: yaw, roll: 0.5), radius: 0.006)
    }

    /// Broken blocks and boards scattered around a point.
    mutating func rubble(radius: Float, count: Int, swatch: IslandSwatch, rng: inout IslandRandom, ground: (SIMD2<Float>) -> Float) {
        for _ in 0..<count {
            let a = rng.range(0, 2 * .pi), r = radius * rng.unit().squareRoot()
            let p = SIMD2(cos(a) * r, sin(a) * r)
            paint(swatch, rng.shade(2) - 1)
            let s = rng.range(0.03, 0.065)
            box([s * 1.5, s, s], at: xf(p.x, ground(p) + s * 0.3, p.y, yaw: rng.range(0, 3), pitch: rng.jitter(0.5), roll: rng.jitter(0.6)), radius: 0.007)
        }
    }

    /// A wall of uneven columns along x. `heights` gives each column's top, 0 for a gap.
    mutating func raggedWall(from a: SIMD2<Float>, to b: SIMD2<Float>, heights: [Float], thick: Float, swatch: IslandSwatch, shade: Int, rng: inout IslandRandom) {
        let n = heights.count
        let yaw = -atan2(b.y - a.y, b.x - a.x)
        let step = simd_distance(a, b) / Float(n)
        for (k, h) in heights.enumerated() where h > 0.015 {
            let p = a + (b - a) * ((Float(k) + 0.5) / Float(n))
            paint(swatch, shade + rng.pick(3) - 1)
            box([step * 1.02, h, thick], at: xf(p.x, h / 2, p.y, yaw: yaw), radius: 0.006)
        }
    }
}

/// What the last islanders left behind, and the work of putting it right. Each ruin has the footprint of the
/// thing that will stand there, so a repair reads as the same place coming back.
extension HarborModels {
    static func workSite(_ kind: HarborProject.Kind, fraction: Double, project: HarborProject, founder: HarborFounder?, site: Site) -> Entity {
        let work = scaffold(kind, fraction: kind == .hut ? 0 : fraction, totalPlanks: project.planks, site: site)
        if kind == .pier {
            work.addChild(brokenPier(site, from: Float(fraction)))
        } else if kind == .hut {
            work.addChild(shell(founder: founder, raised: Float(fraction), derelict: project.isRepair, site: site))
        } else if project.isRepair, !project.isBoat, fraction < 0.5 {
            work.addChild(ruin(kind, founder: founder, site: site))
        }
        return work
    }

    /// The walls of a home. At `raised` 0 they're a ruin; every plank lifts them, and the rafters go on near the end.
    static func shell(founder: HarborFounder?, raised: Float, derelict: Bool, site: Site) -> Entity {
        var rng = IslandRandom(site.seed.filter(\.isNumber) + "-shell")
        var m = IslandMesh()
        let w: Float = 0.38, d: Float = 0.31, full: Float = 0.24
        let swatch: IslandSwatch = founder == .builder ? .stoneWarm : founder == .ranger ? .wood : .woodLight
        let old: IslandSwatch = founder == .builder ? .stone : .driftwood
        m.paint(.stoneDark, 1)
        m.box([w + 0.05, 0.03, d + 0.05], at: xf(0, 0.005, 0), radius: 0.008)
        m.paint(.earth, 2)
        m.box([w - 0.03, 0.006, d - 0.03], at: xf(0, 0.022, 0))
        func heights(_ n: Int, door: Bool = false) -> [Float] {
            (0..<n).map { k in
                let broken = derelict ? (rng.chance(0.22) ? 0 : rng.range(0.04, full * 0.8)) : 0.02
                if door && k == n / 2 { return 0 }
                return broken + (full - broken) * min(1, raised * 1.2)
            }
        }
        let wall = raised > 0.25 ? swatch : old
        let shade = raised > 0.25 ? 3 : 2
        let x = w / 2, z = d / 2
        m.raggedWall(from: [-x, -z], to: [x, -z], heights: heights(6), thick: 0.035, swatch: wall, shade: shade, rng: &rng)
        m.raggedWall(from: [-x, z], to: [x, z], heights: heights(7, door: true), thick: 0.035, swatch: wall, shade: shade, rng: &rng)
        m.raggedWall(from: [-x, -z], to: [-x, z], heights: heights(5), thick: 0.035, swatch: wall, shade: shade, rng: &rng)
        m.raggedWall(from: [x, -z], to: [x, z], heights: heights(5), thick: 0.035, swatch: wall, shade: shade, rng: &rng)
        if raised < 0.4, derelict {
            // The roof fell in. Its beams lie across the walls.
            m.paint(.woodDark, 2)
            m.rod(from: [-0.2, 0.02, 0.12], to: [0.1, 0.24, -0.12], radius: 0.013, segments: 5)
            m.rod(from: [0.2, 0.02, 0.02], to: [-0.08, 0.2, -0.13], radius: 0.012, segments: 5)
            m.rubble(radius: 0.3, count: 12, swatch: old, rng: &rng) { site.groundY($0) ?? 0 }
            for k in 0..<3 { m.tuft([-0.1 + Float(k) * 0.1, 0.02, rng.jitter(0.1)], rng: &rng, swatch: .thatchDark) }
        }
        if raised > 0.7 {
            m.paint(.woodLight, 2)
            for k in 0..<4 {
                let rz = -z + Float(k) * d / 3
                for s: Float in [-1, 1] { m.rod(from: [s * (x + 0.02), full, rz], to: [0, full + 0.17, rz], radius: 0.009, segments: 4) }
            }
            m.rod(from: [0, full + 0.17, -z], to: [0, full + 0.17, z], radius: 0.01, segments: 4)
        }
        return finish(m, name: "shell")
    }

    /// Leaning piles and the odd plank, from where the good decking ends.
    static func brokenPier(_ site: Site, from fraction: Float) -> Entity {
        var rng = IslandRandom("broken-pier")
        var m = IslandMesh()
        let length = HarborLayout.pierLength
        for k in 0..<5 {
            let z = Float(k) / 4 * (length - 0.05) + 0.02
            for side: Float in [-0.17, 0.17] {
                let lean = SIMD2(rng.jitter(0.09), rng.jitter(0.09)), h = rng.range(0.04, 0.2)
                let missing = rng.chance(0.2)
                guard z > fraction * length, !missing else { continue }
                m.paint(.driftwood, rng.shade(1) - 1)
                m.rod(from: [side, -0.42, z], to: [side + lean.x, h, z + lean.y], radius: 0.024, topRadius: 0.02, segments: 6)
            }
        }
        for k in 0..<5 {
            let z = 0.08 + Float(k) * 0.27
            let yaw = rng.jitter(0.5), roll = rng.jitter(0.35), x = rng.jitter(0.06)
            guard z > fraction * length + 0.05 else { continue }
            m.paint(.driftwood, rng.shade(1) - 1)
            m.box([0.34, 0.024, 0.075], at: xf(x, -0.02 - Float(k % 2) * 0.05, z, yaw: yaw, roll: roll), radius: 0.005)
        }
        return finish(m, name: "broken-pier")
    }

    static func ruin(_ kind: HarborProject.Kind, founder: HarborFounder?, site: Site) -> Entity {
        var rng = IslandRandom("ruin-\(kind.rawValue)-\(site.seed.filter(\.isNumber))")
        var m = IslandMesh()
        let ground: (SIMD2<Float>) -> Float = { site.groundY($0) ?? 0 }
        switch kind {
        case .hut, .homeUpgrade: return shell(founder: founder, raised: 0, derelict: true, site: site)
        case .pier: return brokenPier(site, from: 0)
        case .feature: break
        case .rowboat, .fishingBoat, .sailboat:
            // Gone down at its mooring, one side still showing.
            let big: Float = kind == .rowboat ? 0.5 : 0.62
            hull(&m, length: big, width: big * 0.4, depth: 0.15, body: .driftwood, trim: .stoneDark, at: xf(0, -0.015, 0, pitch: 0.24, roll: 0.62))
            if kind != .rowboat {
                m.paint(.woodDark, 1)
                m.rod(from: [0, 0, 0], to: [-0.22, kind == .sailboat ? 0.48 : 0.3, 0.05], radius: 0.013, topRadius: 0.008, segments: 5)
                m.paint(.driftwood, 2)
                m.rod(from: [-0.14, 0.26, -0.12], to: [-0.12, 0.2, 0.18], radius: 0.008, segments: 4)
            }
            m.foam()
            m.ring(inner: big * 0.42, outer: big * 0.47, segments: 18, at: xf(0, 0.008, 0, scale: [0.75, 1, 1.05]))
        case .netRack, .dryingRack:
            m.paint(.driftwood, 1)
            m.rod(from: [-0.2, 0, 0], to: [-0.27, 0.26, 0.05], radius: 0.015, segments: 5)
            m.rod(from: [0.2, 0, 0], to: [0.22, 0.12, -0.02], radius: 0.015, segments: 5)
            m.rod(from: [-0.24, 0.2, 0.05], to: [0.16, 0.015, 0.1], radius: 0.01, segments: 5)
            m.rod(from: [-0.1, 0.012, -0.12], to: [0.24, 0.012, -0.05], radius: 0.01, segments: 5)
            m.paint(.rope, 1)
            for k in 0..<6 {
                let x = -0.22 + Float(k) * 0.06
                m.rod(from: [x, 0.19 - Float(k) * 0.028, 0.055], to: [x + rng.jitter(0.03), 0.02, 0.09 + rng.jitter(0.03)], radius: 0.003, segments: 3)
            }
        case .market:
            m.paint(.driftwood, 1)
            m.box([0.4, 0.1, 0.18], at: xf(0, 0.04, -0.02, yaw: 0.1, roll: 0.16), radius: 0.01)
            m.rod(from: [-0.2, 0, -0.1], to: [-0.22, 0.34, -0.09], radius: 0.012, segments: 5)
            m.rod(from: [0.2, 0, -0.1], to: [0.3, 0.2, -0.05], radius: 0.012, segments: 5)
            for k in 0..<4 {
                m.paint(k % 2 == 0 ? .terracotta : .canvas, 1)
                m.box([0.075, 0.01, 0.24], at: xf(-0.17 + Float(k) * 0.08, 0.26 - Float(k) * 0.05, 0.04, pitch: 0.5, roll: -0.5), radius: 0.003)
            }
            m.rubble(radius: 0.28, count: 7, swatch: .driftwood, rng: &rng, ground: ground)
        case .boardwalk:
            for k in 0..<7 where k != 2 && k != 5 {
                let x = -0.3 + Float(k) * 0.1
                m.paint(founder == .builder ? .stoneDark : .driftwood, rng.shade(1) - 1)
                m.box([0.085, 0.025, 0.3], at: xf(x, ground([x, 0]) + 0.015, rng.jitter(0.05), yaw: rng.jitter(0.5), roll: rng.jitter(0.25)), radius: 0.005)
            }
        case .quarry:
            m.rock([-0.1, -0.02, -0.08], size: 0.17, rng: &rng)
            m.rock([0.12, -0.02, 0.02], size: 0.1, rng: &rng)
            m.paint(.driftwood, 1)
            m.rod(from: [-0.26, 0, 0.16], to: [-0.2, 0.3, 0.12], radius: 0.014, segments: 5)
            m.rod(from: [-0.18, 0.02, 0.2], to: [0.2, 0.03, 0.14], radius: 0.012, segments: 5)
            m.rubble(radius: 0.3, count: 9, swatch: .stoneDark, rng: &rng, ground: ground)
        case .lumberCamp:
            for k in 0..<4 {
                let p = SIMD2<Float>(-0.2 + Float(k) * 0.13, k % 2 == 0 ? -0.12 : 0.1)
                m.paint(.driftwood, rng.shade(1) - 1)
                m.cylinder(0.045, 0.04, height: 0.05, at: xf(p.x, ground(p), p.y), segments: 8)
            }
            for k in 0..<3 {
                m.paint(.driftwood, rng.shade(1))
                m.cylinder(0.028, height: 0.34, at: xf(-0.18 + Float(k) * 0.12, 0.028, -0.05, yaw: rng.range(-0.8, 0.8), pitch: .pi / 2), segments: 7)
            }
        }
        for _ in 0..<4 {
            let p = SIMD2(rng.jitter(0.28), rng.jitter(0.24))
            if !(kind == .rowboat || kind == .fishingBoat || kind == .sailboat) {
                m.tuft([p.x, ground(p), p.y], rng: &rng, swatch: .thatchDark)
            }
        }
        return finish(m, name: "ruin")
    }

    static func ruinedLandmark(_ kind: HarborLandmark.Kind, site: Site) -> Entity {
        var rng = IslandRandom("ruined-\(kind.rawValue)")
        var m = IslandMesh()
        let ground: (SIMD2<Float>) -> Float = { site.groundY($0) ?? 0 }
        switch kind {
        case .lighthouse, .watchtower, .bellTower, .windmill:
            // A tower snapped off part way up, one side higher than the other.
            let n = 12
            let radius: Float = kind == .lighthouse ? 0.17 : 0.15
            let tall: Float = kind == .lighthouse ? 0.52 : kind == .watchtower ? 0.3 : 0.38
            for k in 0..<n {
                let a = Float(k) / Float(n) * 2 * .pi
                let side = 0.5 + 0.5 * cos(a + 2.4)
                var y: Float = 0
                let top = tall * (0.25 + 0.75 * side) * rng.range(0.85, 1.1)
                var course = 0
                while y < top {
                    let h = min(0.085, top - y + 0.01)
                    let faded = kind == .lighthouse && (course / 2) % 2 == 1
                    m.paint(faded ? .terracotta : kind == .lighthouse ? .stoneWarm : .stoneDark, rng.shade(1) - 1)
                    m.box([2 * .pi * radius / Float(n) * 1.08, h, 0.05], at: xf(cos(a) * radius, y + h / 2, sin(a) * radius, yaw: .pi / 2 - a), radius: 0.006)
                    y += h
                    course += 1
                }
            }
            if kind == .windmill {
                m.paint(.driftwood, 1)
                m.rod(from: [-0.32, 0.02, 0.24], to: [0.3, 0.05, 0.3], radius: 0.012, segments: 5)
                m.rod(from: [0.02, 0.02, 0.1], to: [-0.06, 0.05, 0.42], radius: 0.012, segments: 5)
            }
            m.rubble(radius: 0.36, count: 12, swatch: .stoneDark, rng: &rng, ground: ground)
        case .boatyard, .marketHall, .smokehouse:
            let w: Float = 0.54, d: Float = 0.38
            func heights(_ n: Int) -> [Float] { (0..<n).map { _ in rng.chance(0.25) ? 0 : rng.range(0.05, 0.26) } }
            let swatch: IslandSwatch = kind == .smokehouse ? .stoneDark : .stone
            m.raggedWall(from: [-w / 2, -d / 2], to: [w / 2, -d / 2], heights: heights(8), thick: 0.045, swatch: swatch, shade: 2, rng: &rng)
            m.raggedWall(from: [-w / 2, -d / 2], to: [-w / 2, d / 2], heights: heights(6), thick: 0.045, swatch: swatch, shade: 2, rng: &rng)
            m.raggedWall(from: [w / 2, -d / 2], to: [w / 2, d / 2], heights: heights(6), thick: 0.045, swatch: swatch, shade: 2, rng: &rng)
            m.paint(.woodDark, 1)
            m.rod(from: [-0.26, 0.02, 0.2], to: [0.12, 0.26, -0.18], radius: 0.015, segments: 5)
            m.rod(from: [0.26, 0.02, 0.16], to: [0.0, 0.2, -0.19], radius: 0.014, segments: 5)
            m.rubble(radius: 0.36, count: 12, swatch: swatch, rng: &rng, ground: ground)
        case .harborWall, .bridge, .townSquare, .raft, .wonder:
            m.raggedWall(from: [-0.34, 0], to: [0.34, 0], heights: (0..<9).map { _ in rng.chance(0.3) ? 0 : rng.range(0.05, 0.17) }, thick: 0.12, swatch: .stoneDark, shade: 2, rng: &rng)
            m.rubble(radius: 0.38, count: 14, swatch: .stoneDark, rng: &rng, ground: ground)
        }
        for _ in 0..<4 {
            let p = SIMD2(rng.jitter(0.34), rng.jitter(0.3))
            m.tuft([p.x, ground(p), p.y], rng: &rng, swatch: .thatchDark)
        }
        return finish(m, name: "ruined-landmark")
    }

    // MARK: Upgrades

    /// Poles and fresh boards around a home that's getting bigger. The house stands inside, still lived in.
    static func upgradeFrame(fraction: Double, site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let h: Float = 0.7
        m.paint(.woodLight, 2)
        for x: Float in [-0.36, 0.36] { for z: Float in [-0.35, 0.35] {
            let y = site.groundY([x, z]) ?? 0
            m.rod(from: [x, y, z], to: [x, h, z], radius: 0.01, segments: 5)
        } }
        for z: Float in [-0.35, 0.35] { for y: Float in [0.34, h - 0.02] {
            m.rod(from: [-0.38, y, z], to: [0.38, y, z], radius: 0.008, segments: 4)
        } }
        for i in 0..<Int(fraction * 12) {
            m.paint(i % 3 == 0 ? .woodLight : .wood, rng.shade(2))
            m.box([0.13, 0.018, 0.07], at: xf(-0.32 + Float(i % 6) * 0.128, i < 6 ? 0.35 : h - 0.01, 0.35, yaw: rng.jitter(0.03)), radius: 0.004)
        }
        for i in 0..<3 {
            m.paint(.wood, rng.shade(2))
            m.box([0.28, 0.024, 0.05], at: xf(0.1, 0.015 + Float(i) * 0.025, 0.42, yaw: rng.jitter(0.1)), radius: 0.004)
        }
        return finish(m, name: "upgrade-frame")
    }

    /// A home in one of the places has that place's own shape, whoever built it. The first homes keep the founder's.
    /// Upgrades build up, not out, so a better house always looks bigger on the same plot.
    /// Level 2 is a tall timbered house. Level 3 is a stone manor with a tower, a gold ridge and a flag.
    static func home(level: Int, founder: HarborFounder?, site: Site, roof: HarborChapter.Roof? = nil) -> Entity {
        if let roof { return placeHome(roof, level: level, site: site) }
        guard level > 1 else { return project(.hut, founder: founder, site: site) }
        return founder == .ranger ? treeLodge(grand: level > 2, site: site, roof: nil) : townhouse(grand: level > 2, founder: founder, site: site, roof: nil)
    }

    private static func townhouse(grand: Bool, founder: HarborFounder?, site: Site, roof color: IslandSwatch?) -> Entity {
        var rng = IslandRandom(site.seed + "-upgrade")
        var m = IslandMesh()
        var markers: [Entity] = []
        let builder = founder == .builder
        let top: IslandSwatch = color ?? (builder ? .slate : .terracotta)
        let w: Float = grand ? 0.4 : 0.36, d: Float = grand ? 0.36 : 0.32
        let y0: Float = 0.04, h: Float = grand ? 0.25 : 0.22
        m.paint(.stoneDark, 2)
        m.box([w + 0.07, y0 + 0.06, d + 0.07], at: xf(0, (y0 - 0.06) / 2, 0), radius: 0.014)

        // Ground floor: painted boards or plaster, then solid stone.
        let base: IslandSwatch = grand ? .stone : builder ? .stoneWarm : rng.pick([.woodLight, .seafoam, .seaBlue])
        m.paint(base, 3)
        m.box([w, h, d], at: xf(0, y0 + h / 2, 0), radius: 0.01)
        if grand || builder {
            for x: Float in [-1, 1] { for z: Float in [-1, 1] { for k in 0..<4 {
                let big = k % 2 == 0
                m.paint(.stoneDark, 3 + k % 2)
                m.box([big ? 0.06 : 0.042, 0.054, big ? 0.042 : 0.06], at: xf(x * (w / 2 - 0.01), y0 + 0.03 + Float(k) * 0.06, z * (d / 2 - 0.01)), radius: 0.006)
            } } }
        }
        door(&m, at: xf(0, y0, d / 2 + 0.008), w: 0.1, h: 0.16, swatch: grand ? .red : .woodDark)
        for x: Float in [-0.125, 0.125] { window(&m, &rng, at: xf(x, y0 + 0.13, d / 2 + 0.006), w: 0.06, h: 0.075, flowers: true) }

        // Upper floor, hanging out over the street, with dark timbers across it.
        let floor = y0 + h, uw = w + 0.08, ud = d + 0.07, uh: Float = grand ? 0.22 : 0.19
        m.paint(.woodDark, 2)
        m.box([uw + 0.02, 0.03, ud + 0.02], at: xf(0, floor + 0.01, 0), radius: 0.006)
        let rise: Float = grand ? 0.31 : 0.27
        house(&m, w: uw, d: ud, h: uh, y0: floor + 0.02, rise: rise - 0.02, wall: .plaster, shade: 4)
        let mid = floor + 0.02 + uh / 2, front = ud / 2 + 0.003
        m.paint(.woodDark, 2)
        for s: Float in [-1, 1] {
            for x in [uw / 2 - 0.012, 0.055] { m.box([0.024, uh, 0.014], at: xf(s * x, mid, front)) }
            m.rod(from: [s * (uw / 2 - 0.02), mid - uh / 2, front], to: [s * (uw / 2 - 0.075), mid + uh / 2, front], radius: 0.009, segments: 4)
            for z in [-ud / 2 + 0.012, 0, ud / 2 - 0.012] { m.box([0.014, uh, 0.024], at: xf(s * (uw / 2 + 0.003), mid, z)) }
        }
        m.box([uw, 0.024, 0.016], at: xf(0, mid + uh / 2, front))
        m.box([0.022, rise * 0.7, 0.012], at: xf(0, mid + uh / 2 + rise * 0.35, ud / 2))
        for x: Float in [-0.115, 0.115] { window(&m, &rng, at: xf(x, mid + 0.005, front + 0.004), w: 0.06, h: 0.08, shutters: top) }
        window(&m, &rng, at: xf(0, mid + 0.005, front + 0.004), w: 0.055, h: 0.08)
        for s: Float in [-1, 1] { window(&m, &rng, at: xf(s * (uw / 2 + 0.006), mid, 0.08, yaw: s * .pi / 2), w: 0.06, h: 0.08) }
        let eaves = floor + 0.01 + uh
        self.roof(&m, &rng, w: uw, d: ud, baseY: eaves, rise: rise, swatch: top, rows: 6, overhang: 0.05, thick: 0.024, round: 0.006, ridge: grand ? .brass : .woodDark)
        markers.append(chimney(&m, at: [-0.12, eaves + 0.08, -0.1], height: rise * 0.85, swatch: .stone))

        if grand {
            // A round corner tower with a pointed cap, taller than the ridge.
            let r: Float = 0.092, tall = eaves + 0.15
            m.with(xf(uw / 2 - 0.01, 0, ud / 2 - 0.05)) { m in
                m.paint(.stone, 4)
                m.lathe([[0, -0.04], [r * 1.15, -0.04], [r * 1.1, 0.06], [r, 0.1], [r, tall], [0, tall]], segments: 12, smoothAngle: 0.5)
                m.paint(.stoneDark, 3)
                m.cylinder(r * 1.14, height: 0.028, at: xf(0, tall - 0.02, 0), segments: 12)
                m.paint(top, 3)
                m.lathe([[0, tall], [r * 1.42, tall], [r * 0.7, tall + 0.13], [0, tall + 0.3]], segments: 12, smoothAngle: 0.5)
                for y in [0.2, floor + 0.12, tall - 0.08] { window(&m, &rng, at: xf(0, y, r + 0.002), w: 0.045, h: 0.07, trim: .stoneDark) }
                m.paint(.brass, 4)
                m.sphere(0.017, at: xf(0, tall + 0.3, 0), segments: 6, rings: 4)
            }
            markers.append(banner(&m, at: [uw / 2 - 0.01, tall + 0.3, ud / 2 - 0.05], pole: 0.13, scale: 1.3))
            m.lantern([-0.1, 0, d / 2 + 0.09], height: 0.2)
        }
        return finish(m, markers, name: "townhouse")
    }

    /// The ranger's treehouse, with a log lodge built around the trunk, then a lookout above the leaves.
    private static func treeLodge(grand: Bool, site: Site, roof color: IslandSwatch?) -> Entity {
        let root = Entity()
        root.name = "treeLodge"
        let house = treehouse(site, roof: color)
        house.position.y = 0.12
        root.addChild(house)
        var rng = IslandRandom(site.seed + "-upgrade")
        var m = IslandMesh()
        var markers: [Entity] = []
        let w: Float = 0.42, d: Float = 0.38
        m.paint(.stoneDark, 2)
        m.box([w + 0.1, 0.08, d + 0.1], at: xf(0, 0, 0), radius: 0.014)
        logWalls(&m, w: w, d: d, y0: 0.04, rows: 6, r: 0.028)
        let top = color ?? .woodDark
        for side: Float in [-1, 1] {
            m.paint(top, 3)
            m.box([0.15, 0.022, d + 0.12], at: xf(side * (w / 2 + 0.015), 0.355, 0, roll: -side * 0.5), radius: 0.006)
        }
        door(&m, at: xf(-0.04, 0.04, d / 2 + 0.03), w: 0.1, h: 0.17, swatch: grand ? .red : .woodDark, step: .stone)
        for x: Float in [-0.15, 0.08] { window(&m, &rng, at: xf(x, 0.2, d / 2 + 0.03), w: 0.06, h: 0.07, trim: .woodLight, flowers: true) }
        if grand {
            // A mast through the leaves, with a roofed lookout on top.
            let nest: Float = 1.0
            m.paint(.woodDark, 2)
            m.rod(from: [0, 0.6, 0], to: [0, nest, 0], radius: 0.035, segments: 7)
            m.paint(.wood, 3)
            m.cylinder(0.15, height: 0.03, at: xf(0, nest, 0), segments: 10)
            m.paint(.woodLight, 3)
            m.lathe([[0.135, nest + 0.02], [0.15, nest + 0.09], [0.135, nest + 0.09], [0.12, nest + 0.03]], segments: 10)
            m.paint(.woodDark, 2)
            for k in 0..<4 {
                let a = (Float(k) + 0.5) / 4 * 2 * .pi
                m.rod(from: [cos(a) * 0.12, nest, sin(a) * 0.12], to: [cos(a) * 0.12, nest + 0.2, sin(a) * 0.12], radius: 0.01, segments: 4)
            }
            m.paint(top, 3)
            m.lathe([[0, nest + 0.2], [0.19, nest + 0.19], [0, nest + 0.36]], segments: 8)
            markers.append(banner(&m, at: [0, nest + 0.34, 0], pole: 0.14, scale: 1.3))
            m.lantern([-0.24, 0, d / 2 + 0.06], height: 0.22)
        }
        root.addChild(finish(m, markers, name: "lodge"))
        return root
    }
}

extension HarborChapter.Roof {
    var swatch: IslandSwatch {
        switch self {
        case .red: .red
        case .gold: .yellow
        case .blue: .seaBlue
        case .green: .shirt4
        case .pink: .pink
        case .slate: .slate
        case .orange: .orange
        case .night: .slateDark
        case .sea: .seafoam
        case .rose: .terracotta
        case .brown: .wood
        case .lavender: .shirt5
        }
    }
}
