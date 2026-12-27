import RealityKit
import simd

/// Twelve huge things, each raised in four parts. Every part keeps all that stood before it, so a goal week always adds.
extension HarborModels {
    static func wonder(_ wonder: HarborWonder, part: Int, site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        func ring(_ n: Int, _ radius: Float, _ turn: Float = 0, _ body: (Float, Float, Float) -> Void) {
            for k in 0..<n { let a = Float(k) / Float(n) * 2 * .pi + turn; body(cos(a) * radius, sin(a) * radius, a) }
        }
        func turning(_ name: String, _ position: SIMD3<Float>, _ build: (inout IslandMesh) -> Void) {
            var piece = IslandMesh()
            build(&piece)
            let entity = piece.entity(name: name)
            entity.position = position
            markers.append(entity)
        }
        /// Blocks standing up around the top of a round wall.
        func battlements(_ n: Int, _ radius: Float, y: Float, x: Float = 0, z: Float = 0, swatch: IslandSwatch = .stone) {
            ring(n, radius) { px, pz, a in
                m.paint(swatch, 4)
                m.box([0.03, 0.04, 0.03], at: xf(x + px, y + 0.02, z + pz, yaw: -a), radius: 0.004)
            }
        }
        // Unfinished ones have poles and a pile of what comes next beside them.
        if part < HarborWonder.parts {
            m.crate([0.4, site.groundY([0.4, 0.2]) ?? 0, 0.2], size: 0.1, yaw: 0.4, rng: &rng)
            for k in 0..<3 { m.paint(.woodLight, rng.shade(1)); m.box([0.26, 0.022, 0.05], at: xf(-0.36, (site.groundY([-0.36, 0.27]) ?? 0) + 0.012 + Float(k) * 0.024, 0.27, yaw: rng.jitter(0.12)), radius: 0.004) }
        }

        switch wonder {
        case .castle:
            m.paint(.stoneDark, 2)
            m.cylinder(0.46, 0.42, height: 0.17, at: xf(0, -0.06, 0), segments: 20)
            m.paint(.stone, 2)
            m.box([0.16, 0.1, 0.12], at: xf(0, 0.05, 0.42), radius: 0.01)
            if part >= 2 {
                let c: [SIMD2<Float>] = [[-1, -1], [1, -1], [1, 1], [-1, 1]]
                for k in 0..<4 {
                    let a = c[k] * 0.27, b = c[(k + 1) % 4] * 0.27, mid = (a + b) / 2
                    let along = k % 2 == 0
                    m.paint(.stone)
                    m.box(along ? [0.5, 0.2, 0.05] : [0.05, 0.2, 0.5], at: xf(mid.x, 0.21, mid.y), radius: 0.005)
                    for j in 0..<7 { let t = (Float(j) + 0.5) / 7, p = a + (b - a) * t; m.paint(.stone, 4); m.box([0.035, 0.035, 0.035], at: xf(p.x, 0.325, p.y), radius: 0.004) }
                    m.paint(.stone, 2)
                    m.cylinder(0.082, 0.076, height: 0.31, at: xf(a.x, 0.1, a.y), segments: 12)
                    battlements(7, 0.07, y: 0.41, x: a.x, z: a.y)
                }
                m.paint(.woodDark)
                m.box([0.13, 0.15, 0.02], at: xf(0, 0.17, 0.297), radius: 0.02)
            }
            if part >= 3 {
                m.paint(.stoneWarm)
                m.box([0.28, 0.5, 0.26], at: xf(0, 0.36, -0.04), radius: 0.008)
                for x: Float in [-0.11, 0, 0.11] { for z: Float in [-0.15, 0.07] { m.paint(.stone, 4); m.box([0.045, 0.045, 0.04], at: xf(x, 0.63, z), radius: 0.004) } }
                for (x, y) in [(-0.07, 0.42), (0.07, 0.42), (0, 0.54)] as [(Float, Float)] { m.glow(); m.box([0.035, 0.065, 0.01], at: xf(x, y, 0.092), radius: 0.003) }
            }
            if part >= 4 {
                for (x, z) in [(-0.27, -0.27), (0.27, -0.27), (0.27, 0.27), (-0.27, 0.27)] as [(Float, Float)] {
                    m.paint(.seaBlue)
                    m.cylinder(0.1, 0, height: 0.2, at: xf(x, 0.42, z), segments: 12)
                    markers.append(marker("flag", [x, 0.69, z]))
                    m.paint(.brass); m.cylinder(0.005, height: 0.09, at: xf(x, 0.61, z), segments: 4)
                }
                m.paint(.stoneWarm)
                m.cylinder(0.09, height: 0.32, at: xf(0, 0.6, -0.05), segments: 14)
                m.glow(); m.box([0.035, 0.06, 0.01], at: xf(0, 0.81, 0.04))
                m.paint(.seaBlue)
                m.cylinder(0.13, 0, height: 0.3, at: xf(0, 0.92, -0.05), segments: 14)
                m.paint(.brass); m.cylinder(0.006, height: 0.14, at: xf(0, 1.2, -0.05), segments: 4)
                markers.append(marker("flag", [0, 1.33, -0.05]))
            }

        case .greatTree:
            m.paint(.earth, 2)
            m.dome(0.4, at: xf(0, -0.05, 0), scale: [1, 0.3, 1], segments: 20)
            if part == 1 { m.roundTree([0, 0.06, 0], size: 0.6, rng: &rng) }
            ring(8, 0.36) { x, z, _ in m.rock([x, -0.02, z], size: 0.05, rng: &rng, swatch: .stone) }
            if part >= 2 {
                m.paint(.wood, 2)
                m.lathe([[0, 0], [0.2, 0.02], [0.12, 0.14], [0.095, 0.4], [0.1, 0.62], [0.07, 0.78], [0, 0.8]], segments: 12)
                ring(6, 1) { x, z, a in m.rod(from: [x * 0.1, 0.1, z * 0.1], to: [x * 0.32, 0, z * 0.32], radius: 0.045, topRadius: 0.015, segments: 6) }
                ring(5, 1, 0.4) { x, z, _ in m.rod(from: [x * 0.05, 0.62, z * 0.05], to: [x * 0.27, 0.86, z * 0.27], radius: 0.04, topRadius: 0.018, segments: 6) }
                door(&m, at: xf(0, 0.06, 0.128), w: 0.08, h: 0.13, swatch: .red)
            }
            if part >= 3 {
                ring(7, 0.27) { x, z, a in m.paint(Int(a * 3) % 2 == 0 ? .leaf : .leafLight, rng.shade(1)); m.sphere(0.2, at: xf(x, 0.93 + rng.jitter(0.05), z), scale: [1, 0.8, 1], segments: 12, rings: 7) }
                m.paint(.leafLight)
                m.sphere(0.27, at: xf(0, 1.12, 0), scale: [1, 0.8, 1], segments: 14, rings: 8)
            }
            if part >= 4 {
                m.paint(.woodLight)
                m.cylinder(0.24, height: 0.025, at: xf(0, 0.46, 0), segments: 16)
                m.torus(0.23, 0.007, at: xf(0, 0.54, 0), segments: 20, sides: 4)
                ring(10, 0.23) { x, z, _ in m.box([0.01, 0.08, 0.01], at: xf(x, 0.51, z)) }
                for k in 0..<16 { let a = Float(k) * 0.3; m.box([0.09, 0.012, 0.035], at: xf(cos(a) * 0.165, 0.05 + Float(k) * 0.026, sin(a) * 0.165, yaw: -a), radius: 0.003) }
                ring(9, 0.34) { x, z, a in
                    let y: Float = 0.7 + 0.05 * Float(Int(a * 5) % 3)
                    m.paint(.rope); m.rod(from: [x, y, z], to: [x, y + 0.16, z], radius: 0.003, segments: 3)
                    m.glow(); m.sphere(0.026, at: xf(x, y, z), segments: 8, rings: 5)
                }
            }

        case .ferrisWheel:
            m.paint(.wood)
            m.box([0.8, 0.09, 0.42], at: xf(0, 0.0, 0), radius: 0.01)
            m.fence(from: [-0.38, 0.045, 0.19], to: [-0.1, 0.045, 0.19], rng: &rng, swatch: .paper)
            m.fence(from: [0.1, 0.045, 0.19], to: [0.38, 0.045, 0.19], rng: &rng, swatch: .paper)
            if part >= 2 {
                m.paint(.red)
                for z: Float in [-0.1, 0.1] { for x: Float in [-0.24, 0.24] { m.rod(from: [x, 0.04, z * 1.5], to: [0, 0.66, z], radius: 0.018, segments: 6) } }
                m.paint(.brass)
                m.rod(from: [0, 0.66, -0.13], to: [0, 0.66, 0.13], radius: 0.026, segments: 9)
            }
            if part >= 3 {
                turning("blades", [0, 0.66, 0]) { w in
                    for z: Float in [-0.055, 0.055] {
                        w.paint(.canvas)
                        w.torus(0.5, 0.013, at: xf(0, 0, z, pitch: .pi / 2), segments: 32, sides: 5)
                        w.torus(0.27, 0.007, at: xf(0, 0, z, pitch: .pi / 2), segments: 24, sides: 4)
                        for k in 0..<8 { let a = Float(k) * .pi / 4; w.rod(from: [0, 0, z], to: [cos(a) * 0.5, sin(a) * 0.5, z], radius: 0.007, segments: 4) }
                    }
                    guard part >= 4 else { return }
                    for k in 0..<8 {
                        let a = Float(k) * .pi / 4, c = SIMD3<Float>(cos(a) * 0.5, sin(a) * 0.5, 0)
                        w.paint([IslandSwatch.red, .yellow, .seaBlue, .seafoam][k % 4])
                        w.sphere(0.058, at: xf(c), scale: [1, 1, 0.85], segments: 12, rings: 7)
                        w.glow()
                        for z: Float in [-0.048, 0.048] { w.sphere(0.026, at: xf(c + [0, 0, z]), scale: [1, 1, 0.3], segments: 8, rings: 4) }
                        let b = a + .pi / 8
                        w.sphere(0.017, at: xf(cos(b) * 0.5, sin(b) * 0.5, 0.06), segments: 6, rings: 4)
                    }
                }
            }
            if part >= 4 {
                m.paint(.yellow)
                m.box([0.13, 0.15, 0.1], at: xf(-0.31, 0.12, 0.1), radius: 0.006)
                m.paint(.red)
                m.cylinder(0.12, 0, height: 0.09, at: xf(-0.31, 0.2, 0.1, yaw: .pi / 4), segments: 4)
            }

        case .pagoda:
            m.paint(.stone, 2)
            m.box([0.72, 0.12, 0.72], at: xf(0, 0.01, 0), radius: 0.01)
            m.box([0.58, 0.06, 0.58], at: xf(0, 0.09, 0), radius: 0.008)
            for k in 0..<3 { m.box([0.18, 0.03, 0.05], at: xf(0, 0.02 + Float(k) * 0.03, 0.4 - Float(k) * 0.04)) }
            func storey(_ y: Float, _ w: Float, last: Bool) {
                m.paint(.paper)
                m.box([w, 0.17, w], at: xf(0, y + 0.085, 0), radius: 0.004)
                m.paint(.red)
                for x: Float in [-1, 0, 1] { for z: Float in [-1, 1] { m.cylinder(0.014, height: 0.17, at: xf(x * w / 2, y, z * w / 2), segments: 7); m.cylinder(0.014, height: 0.17, at: xf(z * w / 2, y, x * w / 2), segments: 7) } }
                m.glow()
                for s: Float in [-1, 1] { m.box([w * 0.22, 0.08, 0.008], at: xf(s * w * 0.25, y + 0.09, w / 2 + 0.002)); m.box([0.008, 0.08, w * 0.22], at: xf(w / 2 + 0.002, y + 0.09, s * w * 0.25)) }
                let r = w * 0.98
                m.lathe([[0, y + 0.17], [r, y + 0.185], [r * 0.98, y + 0.205], [r * 0.6, y + 0.235], [r * (last ? 0.2 : 0.42), y + (last ? 0.36 : 0.3)], [0, y + (last ? 0.42 : 0.3)]], segments: 4, smoothAngle: 0.1, startAngle: .pi / 4, paints: { _ in IslandPaint(.shirt4, 2) })
                for x: Float in [-1, 1] { for z: Float in [-1, 1] { m.paint(.brass); m.sphere(0.017, at: xf(x * r * 0.69, y + 0.21, z * r * 0.69), segments: 6, rings: 4) } }
            }
            if part >= 2 { storey(0.12, 0.44, last: false) }
            if part >= 3 { storey(0.4, 0.35, last: false) }
            if part >= 4 {
                storey(0.67, 0.27, last: true)
                m.paint(.brass)
                m.cylinder(0.009, height: 0.26, at: xf(0, 1.05, 0), segments: 6)
                for k in 0..<4 { m.torus(0.036 - Float(k) * 0.006, 0.007, at: xf(0, 1.12 + Float(k) * 0.04, 0), segments: 12, sides: 4) }
                m.lantern([-0.3, 0.06, 0.3], height: 0.18); m.lantern([0.3, 0.06, 0.3], height: 0.18)
            }

        case .clockTower:
            m.paint(.stoneDark, 2)
            m.box([0.5, 0.17, 0.5], at: xf(0, 0.035, 0), radius: 0.012)
            door(&m, at: xf(0, 0.0, 0.256), w: 0.1, h: 0.11, swatch: .red)
            if part >= 2 {
                m.paint(.terracotta)
                m.box([0.3, 0.62, 0.3], at: xf(0, 0.43, 0), radius: 0.006)
                m.paint(.stoneWarm)
                for x: Float in [-1, 1] { for z: Float in [-1, 1] { m.box([0.045, 0.64, 0.045], at: xf(x * 0.145, 0.44, z * 0.145), radius: 0.005) } }
                for y: Float in [0.3, 0.52] { window(&m, &rng, at: xf(0, y, 0.155), w: 0.05, h: 0.1); window(&m, &rng, at: xf(0.155, y, 0, yaw: .pi / 2), w: 0.05, h: 0.1) }
            }
            if part >= 3 {
                m.paint(.stoneWarm)
                m.box([0.38, 0.04, 0.38], at: xf(0, 0.76, 0), radius: 0.006)
                m.box([0.33, 0.26, 0.33], at: xf(0, 0.9, 0), radius: 0.006)
                m.box([0.38, 0.03, 0.38], at: xf(0, 1.04, 0), radius: 0.006)
            }
            if part >= 4 {
                for k in 0..<4 {
                    m.with(xf(0, 0.9, 0, yaw: Float(k) * .pi / 2)) { m in
                        m.paint(.brass); m.cylinder(0.115, height: 0.014, at: xf(0, 0, 0.163, pitch: .pi / 2), segments: 22)
                        m.paint(.white, 5); m.cylinder(0.1, height: 0.014, at: xf(0, 0, 0.167, pitch: .pi / 2), segments: 22)
                        m.paint(.ink)
                        for h in 0..<12 { let a = Float(h) * .pi / 6; m.box([0.007, 0.016, 0.004], at: xf(sin(a) * 0.084, cos(a) * 0.084, 0.182, roll: -a)) }
                        m.box([0.012, 0.055, 0.004], at: xf(-0.018, 0.018, 0.183, roll: 0.8)); m.box([0.009, 0.075, 0.004], at: xf(0.018, 0.03, 0.184, roll: -0.55))
                    }
                }
                m.paint(.slate)
                m.cylinder(0.27, 0, height: 0.4, at: xf(0, 1.055, 0, yaw: .pi / 4), segments: 4)
                m.paint(.brass); m.cylinder(0.007, height: 0.13, at: xf(0, 1.43, 0), segments: 5)
                markers.append(marker("flag", [0, 1.55, 0]))
            }

        case .glassPalace:
            m.paint(.stoneWarm, 2)
            m.cylinder(0.45, 0.43, height: 0.12, at: xf(0, -0.05, 0), segments: 24)
            ring(10, 0.38) { x, z, _ in m.flowers([x, 0.07, z], rng: &rng) }
            if part >= 2 {
                if part >= 3 { m.paint(.shallows, 5); m.cylinder(0.29, height: 0.28, at: xf(0, 0.07, 0), segments: 16) }
                m.paint(.white)
                ring(16, 0.3) { x, z, _ in m.cylinder(0.011, height: 0.29, at: xf(x, 0.07, z), segments: 5) }
                for y: Float in [0.08, 0.21, 0.36] { m.torus(0.3, 0.011, at: xf(0, y, 0), segments: 24, sides: 5) }
            }
            if part >= 3 {
                m.paint(.shallows, 5)
                m.dome(0.29, at: xf(0, 0.36, 0), segments: 20, rings: 7)
                m.paint(.white)
                ring(8, 1) { x, z, _ in
                    for k in 0..<5 {
                        let p = Float(k) / 5 * .pi / 2, q = Float(k + 1) / 5 * .pi / 2
                        m.rod(from: [x * cos(p) * 0.297, 0.36 + sin(p) * 0.297, z * cos(p) * 0.297], to: [x * cos(q) * 0.297, 0.36 + sin(q) * 0.297, z * cos(q) * 0.297], radius: 0.008, segments: 4)
                    }
                }
            }
            if part >= 4 {
                for s: Float in [-1, 1] {
                    m.paint(.shallows, 5); m.cylinder(0.12, height: 0.17, at: xf(s * 0.33, 0.07, 0.12), segments: 12); m.dome(0.12, at: xf(s * 0.33, 0.24, 0.12), segments: 14)
                    m.paint(.white); m.torus(0.122, 0.009, at: xf(s * 0.33, 0.24, 0.12), segments: 16, sides: 4)
                    m.paint(.brass); m.sphere(0.018, at: xf(s * 0.33, 0.37, 0.12), segments: 7, rings: 5)
                }
                m.paint(.white); m.cylinder(0.08, height: 0.09, at: xf(0, 0.64, 0), segments: 10); m.dome(0.08, at: xf(0, 0.73, 0), segments: 12)
                m.paint(.brass); m.cylinder(0.006, height: 0.12, at: xf(0, 0.8, 0), segments: 5); m.sphere(0.022, at: xf(0, 0.92, 0), segments: 8, rings: 5)
                door(&m, at: xf(0, 0.07, 0.3), w: 0.11, h: 0.17, swatch: .brass)
                ring(6, 0.28, 0.26) { x, z, _ in m.paint(.leaf); m.sphere(0.055, at: xf(x, 0.16, z), scale: [1, 1.6, 1], segments: 8, rings: 5) }
            }

        case .tallShip:
            m.paint(.woodDark)
            for z: Float in [-0.26, 0, 0.26] { m.box([0.34, 0.15, 0.05], at: xf(0, 0.03, z), radius: 0.008) }
            m.paint(.wood)
            m.box([0.04, 0.05, 0.86], at: xf(0, 0.12, 0), radius: 0.006)
            if part == 1 { boatFrame(&m, ribs: 7, length: 0.84, at: xf(0, 0.14, 0)) }
            if part >= 2 {
                hull(&m, length: 0.94, width: 0.34, depth: 0.24, body: .seaBlue, trim: .paper, at: xf(0, 0.25, 0))
                m.paint(.woodLight)
                m.box([0.2, 0.09, 0.17], at: xf(0, 0.42, -0.29), radius: 0.008)
                for x: Float in [-0.06, 0.06] { m.glow(); m.box([0.035, 0.035, 0.006], at: xf(x, 0.42, -0.203)) }
            }
            if part >= 3 {
                m.paint(.woodDark)
                m.rod(from: [0, 0.36, 0.38], to: [0, 0.5, 0.66], radius: 0.013, segments: 5)
                for (z, h) in [(0.22, 0.75), (-0.03, 0.95), (-0.27, 0.65)] as [(Float, Float)] {
                    m.cylinder(0.017, 0.009, height: h, at: xf(0, 0.34, z), segments: 7)
                    for t: Float in [0.45, 0.82] { m.rod(from: [-0.2 * (1.25 - t * 0.6), 0.34 + h * t, z], to: [0.2 * (1.25 - t * 0.6), 0.34 + h * t, z], radius: 0.008, segments: 5) }
                }
                m.paint(.rope)
                m.rod(from: [0, 1.29, -0.03], to: [0, 0.5, 0.66], radius: 0.003, segments: 3); m.rod(from: [0, 1.29, -0.03], to: [0, 0.4, -0.45], radius: 0.003, segments: 3)
            }
            if part >= 4 {
                for (z, h) in [(0.22, 0.75), (-0.03, 0.95), (-0.27, 0.65)] as [(Float, Float)] {
                    for (lo, hi) in [(0.12, 0.44), (0.5, 0.81)] as [(Float, Float)] {
                        let w = 0.36 * (1.2 - lo * 0.6)
                        m.paint(.canvas, 4)
                        // A square sail with a belly in it.
                        let tall = h * (hi - lo), y = 0.34 + h * (lo + hi) / 2
                        m.surface(rows: 7, columns: 7, wrap: false, point: { i, j in
                            let u = Float(j) / 6 * 2 - 1, v = Float(i) / 6 * 2 - 1
                            return [u * w / 2 * (1 - 0.08 * (v + 1)), y + v * tall / 2, z + 0.012 + 0.07 * (1 - u * u) * (1 - v * v * 0.8)]
                        }, up: [0, 0, 1])
                        m.surface(rows: 7, columns: 7, wrap: false, point: { i, j in
                            let u = Float(j) / 6 * 2 - 1, v = Float(i) / 6 * 2 - 1
                            return [u * w / 2 * (1 - 0.08 * (v + 1)), y + v * tall / 2, z + 0.009 + 0.07 * (1 - u * u) * (1 - v * v * 0.8)]
                        }, up: [0, 0, -1])
                    }
                }
                for (z, y) in [(0.22, 1.09), (-0.03, 1.29), (-0.27, 0.99)] as [(Float, Float)] { markers.append(marker("flag", [0, y, z])) }
            }

        case .greatHall:
            for k in 0..<3 { m.paint(.stoneWarm, 2 + k % 2); m.box([0.84 - Float(k) * 0.07, 0.05, 0.62 - Float(k) * 0.07], at: xf(0, -0.01 + Float(k) * 0.045, 0), radius: 0.005) }
            if part >= 2 {
                m.paint(.plaster, 2); m.box([0.46, 0.38, 0.28], at: xf(0, 0.29, -0.02), radius: 0.005)
                m.paint(.stoneWarm, 5)
                for x in 0..<6 { for z: Float in [-0.2, 0.2] { m.cylinder(0.03, 0.025, height: 0.38, at: xf(-0.3 + Float(x) * 0.12, 0.1, z), segments: 10); m.box([0.07, 0.02, 0.07], at: xf(-0.3 + Float(x) * 0.12, 0.485, z)) } }
                door(&m, at: xf(0, 0.1, 0.123), w: 0.13, h: 0.26, swatch: .red)
            }
            if part >= 3 {
                m.paint(.stoneWarm, 4); m.box([0.76, 0.05, 0.52], at: xf(0, 0.52, 0), radius: 0.005)
                m.prism([[-0.38, 0], [0.38, 0], [0, 0.2]], depth: 0.48, at: xf(0, 0.54, 0))
                roof(&m, &rng, w: 0.76, d: 0.48, baseY: 0.545, rise: 0.2, swatch: .terracotta, rows: 6, overhang: 0.03, thick: 0.02)
            }
            if part >= 4 {
                m.paint(.brass)
                m.sphere(0.055, at: xf(0, 0.62, 0.245), scale: [1, 1, 0.3], segments: 14, rings: 6)
                m.sphere(0.032, at: xf(0, 0.79, 0.24), segments: 9, rings: 6)
                for x: Float in [-0.38, 0.38] { m.sphere(0.03, at: xf(x, 0.585, 0.24), segments: 8, rings: 5) }
                for x: Float in [-0.33, 0.33] {
                    m.paint(.stone); m.cylinder(0.05, 0.035, height: 0.13, at: xf(x, 0.05, 0.31), segments: 9)
                    m.glow(); m.sphere(0.042, at: xf(x, 0.21, 0.31), scale: [1, 1.3, 1], segments: 9, rings: 6)
                }
                for x: Float in [-0.18, 0.18] { m.paint(.seaBlue); m.box([0.055, 0.24, 0.008], at: xf(x, 0.33, 0.235), radius: 0.003); m.paint(.yellow); m.sphere(0.015, at: xf(x, 0.36, 0.24), scale: [1, 1, 0.3], segments: 7, rings: 4) }
            }

        case .skyGarden:
            for k in 0..<min(part, 4) {
                let w = 0.8 - Float(k) * 0.19, y = Float(k) * 0.24
                m.paint(.stoneWarm, 2 + k % 2); m.box([w, 0.28, w], at: xf(0, y + 0.1, 0), radius: 0.008)
                m.paint(.grass); m.box([w - 0.03, 0.02, w - 0.03], at: xf(0, y + 0.245, 0))
                for side in 0..<4 {
                    m.with(xf(0, y, 0, yaw: Float(side) * .pi / 2)) { m in
                        let n = max(2, 5 - k)
                        for j in 0..<n {
                            let x = -w / 2 + (Float(j) + 0.5) * w / Float(n)
                            m.paint(.leaf, rng.shade(1)); m.sphere(0.05, at: xf(x, 0.26, w / 2 - 0.035), scale: [1.3, 0.8, 0.8], segments: 8, rings: 5)
                            m.box([0.045, 0.12 + rng.jitter(0.03), 0.014], at: xf(x + 0.02, 0.19, w / 2 + 0.006), radius: 0.006)
                            m.paint([IslandSwatch.pink, .yellow, .red, .white][(j + side) % 4]); m.sphere(0.018, at: xf(x, 0.305, w / 2 - 0.02), segments: 6, rings: 4); m.sphere(0.014, at: xf(x + 0.02, 0.15, w / 2 + 0.015), segments: 6, rings: 4)
                        }
                        m.paint(.ink); m.box([0.07, 0.11, 0.006], at: xf(0, 0.06, w / 2 + 0.002), radius: 0.003)
                    }
                }
            }
            if part >= 4 {
                m.roundTree([0, 0.97, 0], size: 0.55, rng: &rng)
                m.paint(.shallows, 5)
                for k in 0..<4 { let w = 0.8 - Float(k) * 0.19, y = Float(k) * 0.24; m.box([0.055, 0.25, 0.012], at: xf(0, y + 0.13, w / 2 + 0.012), radius: 0.003); m.box([0.055, 0.012, 0.11], at: xf(0, y + 0.258, w / 2 - 0.045)) }
            }

        case .observatory:
            m.paint(.stone, 2); m.cylinder(0.44, 0.42, height: 0.14, at: xf(0, -0.05, 0), segments: 24)
            for k in 0..<3 { m.paint(.stone, 3); m.box([0.2, 0.03, 0.05], at: xf(0, 0.01 + Float(k) * 0.03, 0.47 - Float(k) * 0.04)) }
            if part >= 2 {
                m.paint(.plaster); m.cylinder(0.31, 0.29, height: 0.36, at: xf(0, 0.09, 0), segments: 24)
                m.paint(.seaBlue); for y: Float in [0.12, 0.44] { m.torus(0.3, 0.014, at: xf(0, y, 0), segments: 26, sides: 5) }
                door(&m, at: xf(0, 0.09, 0.305), w: 0.1, h: 0.17, swatch: .seaBlue)
                for a: Float in [0.75, 2.4, 3.6, 5.7] { window(&m, &rng, at: xf(cos(a) * 0.303, 0.29, sin(a) * 0.303, yaw: .pi / 2 - a), w: 0.06, h: 0.1) }
            }
            if part >= 3 {
                m.paint(.silver); m.cylinder(0.32, height: 0.03, at: xf(0, 0.45, 0), segments: 26)
                m.paint(.slate, 4); m.dome(0.3, at: xf(0, 0.48, 0), segments: 26, rings: 9)
                m.paint(.ink)
                for k in 1..<8 { let p = Float(k) / 10 * .pi / 2 + 0.12; m.box([0.09, 0.012, 0.06], at: xf(0, 0.48 + sin(p) * 0.3, cos(p) * 0.3, pitch: .pi / 2 - p)) }
            }
            if part >= 4 {
                m.with(xf(0, 0.62, 0.1, pitch: 0.75)) { m in
                    m.paint(.brass); m.cylinder(0.052, 0.062, height: 0.44, segments: 16)
                    m.paint(.ink); m.torus(0.063, 0.011, at: xf(0, 0.43, 0), segments: 18, sides: 5)
                    m.glow(); m.cylinder(0.052, height: 0.008, at: xf(0, 0.436, 0), segments: 16)
                }
                for s: Float in [-1, 1] { m.paint(.plaster); m.cylinder(0.1, height: 0.2, at: xf(s * 0.33, 0.07, -0.05), segments: 14); m.paint(.slate, 4); m.dome(0.105, at: xf(s * 0.33, 0.27, -0.05), segments: 14); m.paint(.brass); m.sphere(0.016, at: xf(s * 0.33, 0.385, -0.05), segments: 6, rings: 4) }
            }

        case .stoneSailor:
            m.paint(.stoneDark, 2); m.box([0.6, 0.2, 0.6], at: xf(0, 0.03, 0), radius: 0.012)
            m.paint(.stone); m.box([0.46, 0.12, 0.46], at: xf(0, 0.18, 0), radius: 0.01)
            m.paint(.brass); m.box([0.2, 0.05, 0.01], at: xf(0, 0.18, 0.233), radius: 0.003)
            let y0: Float = 0.24
            if part >= 2 {
                m.paint(.stoneWarm, 3)
                for x: Float in [-0.075, 0.075] { m.box([0.11, 0.07, 0.19], at: xf(x, y0 + 0.035, 0.03), radius: 0.025, bands: 2); m.cylinder(0.055, 0.06, height: 0.27, at: xf(x, y0 + 0.04, 0), segments: 11); m.torus(0.06, 0.013, at: xf(x, y0 + 0.2, 0), segments: 13, sides: 5) }
            }
            if part >= 3 {
                m.paint(.stoneWarm, 4)
                m.lathe([[0, y0 + 0.25], [0.18, y0 + 0.25], [0.15, y0 + 0.42], [0.165, y0 + 0.58], [0.08, y0 + 0.65], [0, y0 + 0.66]], segments: 16)
                m.paint(.brass); for k in 0..<4 { m.sphere(0.012, at: xf(0.03, y0 + 0.33 + Float(k) * 0.07, 0.165), segments: 6, rings: 4) }
                m.paint(.stoneWarm, 4); m.rod(from: [-0.14, y0 + 0.57, 0], to: [-0.2, y0 + 0.31, 0.05], radius: 0.05, topRadius: 0.04, segments: 9)
            }
            if part >= 4 {
                m.paint(.stoneWarm, 4); m.rod(from: [0.14, y0 + 0.57, 0], to: [0.27, y0 + 0.82, 0.08], radius: 0.05, topRadius: 0.04, segments: 9)
                m.paint(.stoneWarm, 5); m.sphere(0.045, at: xf(0.28, y0 + 0.85, 0.085), segments: 9, rings: 6); m.sphere(0.045, at: xf(-0.2, y0 + 0.29, 0.055), segments: 9, rings: 6)
                m.sphere(0.105, at: xf(0, y0 + 0.75, 0), segments: 14, rings: 9)
                m.paint(.stone, 5); m.sphere(0.095, at: xf(0, y0 + 0.7, 0.035), scale: [0.95, 0.85, 0.8], segments: 12, rings: 7)
                m.paint(.stoneWarm, 5); m.sphere(0.02, at: xf(0, y0 + 0.76, 0.108), segments: 7, rings: 5)
                m.paint(.ink); for x: Float in [-0.037, 0.037] { m.sphere(0.011, at: xf(x, y0 + 0.79, 0.093), segments: 6, rings: 4) }
                m.paint(.stoneDark); m.cylinder(0.11, height: 0.03, at: xf(0, y0 + 0.82, 0), segments: 16); m.cylinder(0.13, 0.12, height: 0.06, at: xf(0, y0 + 0.85, 0), segments: 16)
                m.paint(.iron); m.torus(0.03, 0.006, at: xf(0.28, y0 + 1.0, 0.085, pitch: .pi / 2), segments: 10, sides: 4); m.cylinder(0.045, height: 0.012, at: xf(0.28, y0 + 0.88, 0.085), segments: 8); m.cylinder(0.05, 0.015, height: 0.03, at: xf(0.28, y0 + 0.965, 0.085), segments: 8)
                m.glow(); m.cylinder(0.034, height: 0.075, at: xf(0.28, y0 + 0.89, 0.085), segments: 8)
            }

        case .greatBeacon:
            m.paint(.stoneDark, 2)
            m.lathe([[0, -0.05], [0.46, -0.05], [0.4, 0.1], [0.32, 0.18], [0, 0.18]], segments: 8, smoothAngle: 0.1)
            door(&m, at: xf(0, 0.07, 0.36), w: 0.1, h: 0.12, swatch: .seaBlue)
            if part >= 2 { m.lathe([[0, 0.18], [0.25, 0.18], [0.225, 0.4], [0.2, 0.62], [0.18, 0.84], [0, 0.84]], segments: 16, paints: { IslandPaint($0 % 2 == 1 ? .plaster : .seaBlue, 3) }); for y: Float in [0.33, 0.58, 0.76] { m.glow(); m.box([0.04, 0.06, 0.02], at: xf(0, y, 0.24 - (y - 0.18) * 0.1), radius: 0.004) } }
            if part >= 3 {
                m.paint(.stoneWarm); m.cylinder(0.2, 0.26, height: 0.06, at: xf(0, 0.84, 0), segments: 16)
                m.paint(.brass); m.torus(0.25, 0.009, at: xf(0, 0.98, 0), segments: 24, sides: 4); ring(14, 0.25) { x, z, _ in m.cylinder(0.006, height: 0.08, at: xf(x, 0.9, z), segments: 4) }
                m.paint(.plaster); m.cylinder(0.13, height: 0.16, at: xf(0, 0.9, 0), segments: 14)
            }
            if part >= 4 {
                m.paint(.brass); m.cylinder(0.16, 0.17, height: 0.03, at: xf(0, 1.06, 0), segments: 16)
                m.glow(); m.cylinder(0.105, height: 0.2, at: xf(0, 1.09, 0), segments: 14)
                m.paint(.brass); ring(8, 0.12) { x, z, _ in m.cylinder(0.01, height: 0.2, at: xf(x, 1.09, z), segments: 5) }
                m.paint(.red); m.dome(0.17, at: xf(0, 1.29, 0), scale: [1, 1.1, 1], segments: 16, rings: 6)
                m.paint(.brass); m.sphere(0.03, at: xf(0, 1.49, 0), segments: 9, rings: 6)
                let lamp = PointLight()
                lamp.light.color = IslandPaint.glowColor
                lamp.light.intensity = 4500
                lamp.light.attenuationRadius = 2.8
                lamp.position = [0, 1.2, 0.25]
                markers.append(lamp)
            }
        }
        return finish(m, markers, name: "wonder")
    }
}
