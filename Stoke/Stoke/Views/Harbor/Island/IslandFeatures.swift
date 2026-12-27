import RealityKit
import simd

private extension IslandMesh {
    mutating func post(_ x: Float, _ z: Float, _ height: Float, radius: Float = 0.012, y: Float = 0, swatch: IslandSwatch = .woodDark) {
        paint(swatch)
        cylinder(radius, height: height, at: xf(x, y, z), segments: 7)
    }

    /// A round or square plinth that also reaches below the ground, so nothing floats on a slope.
    mutating func plinth(_ radius: Float, height: Float, swatch: IslandSwatch = .stone, segments: Int = 18) {
        paint(swatch, 2)
        cylinder(radius * 1.03, radius, height: height + 0.05, at: xf(0, -0.05, 0), segments: segments)
    }

    mutating func slab(_ w: Float, _ d: Float, height: Float, swatch: IslandSwatch = .stone) {
        paint(swatch, 2)
        box([w, height + 0.05, d], at: xf(0, (height - 0.05) / 2, 0), radius: 0.01)
    }

    /// A striped cone, like a tent or a carousel top.
    mutating func stripedCone(_ radius: Float, height: Float, y: Float, x: Float = 0, z: Float = 0, a: IslandSwatch, b: IslandSwatch, stripes: Int = 14) {
        for k in 0..<stripes {
            let p = Float(k) / Float(stripes) * 2 * .pi, q = Float(k + 1) / Float(stripes) * 2 * .pi
            paint(k % 2 == 0 ? a : b)
            let out = SIMD3<Float>(cos((p + q) / 2), 0.8, sin((p + q) / 2))
            flatTriangle([x, y + height, z], [x + cos(p) * radius, y, z + sin(p) * radius], [x + cos(q) * radius, y, z + sin(q) * radius], facing: out)
            flatTriangle([x, y + height * 0.96, z], [x + cos(p) * radius, y, z + sin(p) * radius], [x + cos(q) * radius, y, z + sin(q) * radius], facing: -out)
            box([radius * 0.42, 0.03, 0.008], at: xf(x + cos((p + q) / 2) * radius * 0.975, y - 0.01, z + sin((p + q) / 2) * radius * 0.975, yaw: .pi / 2 - (p + q) / 2))
        }
    }

    /// Slats sloping to the front, striped, over a stall.
    mutating func awning(w: Float, d: Float, y: Float, z: Float, a: IslandSwatch, b: IslandSwatch = .canvas) {
        for k in 0..<8 {
            paint(k % 2 == 0 ? a : b)
            box([w / 8, 0.012, d], at: xf(-w / 2 + (Float(k) + 0.5) * w / 8, y, z, pitch: 0.32), radius: 0.003)
        }
    }

    mutating func wheel(_ p: SIMD3<Float>, radius: Float, yaw: Float = 0, swatch: IslandSwatch = .woodDark) {
        with(xf(p, yaw: yaw)) { m in
            m.paint(swatch)
            m.torus(radius, radius * 0.14, at: xf(0, 0, 0, pitch: .pi / 2), segments: 14, sides: 4)
            for k in 0..<3 {
                let a = Float(k) * .pi / 3
                m.rod(from: [cos(a) * radius, sin(a) * radius, 0], to: [-cos(a) * radius, -sin(a) * radius, 0], radius: radius * 0.08, segments: 4)
            }
        }
    }

    mutating func pool(_ radius: Float, x: Float = 0, z: Float = 0, y: Float = 0.03, scale: SIMD3<Float> = .one) {
        paint(.shallows, 4)
        cylinder(radius, height: 0.012, at: xf(x, y, z, scale: scale), segments: 22)
    }

    /// A little toy horse for the carousel and the stables.
    mutating func horse(_ at: float4x4, body: IslandSwatch, mane: IslandSwatch, size: Float = 1, legs: Bool = true) {
        with(at * xf(0, 0, 0, scale: SIMD3(repeating: size))) { m in
            m.paint(body)
            if legs { for x: Float in [-0.022, 0.022] { for z: Float in [-0.045, 0.045] { m.cylinder(0.009, height: 0.08, at: xf(x, 0, z), segments: 5) } } }
            m.sphere(0.042, at: xf(0, 0.1, 0), scale: [0.8, 0.85, 1.6], segments: 10, rings: 6)
            m.rod(from: [0, 0.115, 0.045], to: [0, 0.185, 0.085], radius: 0.02, topRadius: 0.015, segments: 6)
            m.sphere(0.02, at: xf(0, 0.19, 0.105, pitch: 0.4), scale: [0.85, 0.85, 1.7], segments: 8, rings: 5)
            m.paint(mane)
            m.rod(from: [0, 0.13, 0.03], to: [0, 0.205, 0.072], radius: 0.011, segments: 5)
            m.rod(from: [0, 0.12, -0.062], to: [0, 0.055, -0.085], radius: 0.01, topRadius: 0.005, segments: 5)
            for x: Float in [-0.01, 0.01] { m.cylinder(0.005, 0, height: 0.018, at: xf(x, 0.2, 0.09), segments: 4) }
        }
    }
}

/// The buildings that belong to one place each. Every one has its own outline, so it's known at a glance.
extension HarborModels {
    static func feature(_ feature: HarborFeature, site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        func at(_ x: Float, _ z: Float) -> SIMD3<Float> { [x, site.groundY([x, z]) ?? 0, z] }
        /// Something that turns by itself, built around its own middle.
        func turning(_ name: String, _ position: SIMD3<Float>, _ build: (inout IslandMesh) -> Void) {
            var part = IslandMesh()
            build(&part)
            let entity = part.entity(name: name)
            entity.position = position
            markers.append(entity)
        }

        switch feature {
        // MARK: Orchard
        case .appleTrees:
            for (x, z) in [(-0.2, -0.14), (0.05, -0.18), (0.24, -0.02), (-0.1, 0.12), (0.14, 0.2)] as [(Float, Float)] {
                let p = at(x, z)
                m.roundTree(p, size: 0.62, rng: &rng)
                m.paint(.red)
                for k in 0..<7 {
                    let a = Float(k) * 0.9
                    m.sphere(0.016, at: xf(p + [cos(a) * 0.135, 0.225 + 0.035 * Float(k % 3), sin(a) * 0.135]), segments: 6, rings: 4)
                }
            }
            m.basket(at(-0.28, 0.16), rng: &rng)
            m.paint(.red)
            for k in 0..<4 { m.sphere(0.014, at: xf(at(-0.28 + Float(k % 2) * 0.02, 0.15 + Float(k / 2) * 0.02) + [0, 0.05, 0]), segments: 6, rings: 4) }
        case .ciderPress:
            m.slab(0.5, 0.36, height: 0.02, swatch: .stoneWarm)
            for x: Float in [-0.13, 0.05] { m.post(x, 0, 0.42, radius: 0.018) }
            m.paint(.wood)
            m.box([0.26, 0.05, 0.06], at: xf(-0.04, 0.4, 0), radius: 0.008)
            m.paint(.woodLight)
            m.cylinder(0.085, height: 0.14, at: xf(-0.04, 0.08, 0), segments: 14)
            m.paint(.iron)
            for y: Float in [0.1, 0.19] { m.torus(0.086, 0.006, at: xf(-0.04, y, 0), segments: 16, sides: 4) }
            m.cylinder(0.012, height: 0.28, at: xf(-0.04, 0.2, 0), segments: 6)
            m.rod(from: [-0.17, 0.47, 0], to: [0.09, 0.47, 0], radius: 0.008, segments: 5)
            m.paint(.red)
            for k in 0..<9 { m.sphere(0.018, at: xf(-0.04 + cos(Float(k) * 2.4) * 0.05, 0.225, sin(Float(k) * 2.4) * 0.05), segments: 6, rings: 4) }
            for k in 0..<3 { m.barrel(at(0.2, -0.13 + Float(k) * 0.12), rng: &rng) }
            m.crate(at(-0.22, 0.14), size: 0.09, yaw: 0.3, rng: &rng)
        case .beehives:
            for (k, p) in ([[-0.2, -0.06], [0, -0.12], [0.2, -0.04]] as [SIMD2<Float>]).enumerated() {
                let b = at(p.x, p.y)
                m.paint(.woodDark)
                m.box([0.13, 0.015, 0.13], at: xf(b + [0, 0.06, 0]), radius: 0.003)
                for x: Float in [-0.05, 0.05] { for z: Float in [-0.05, 0.05] { m.post(b.x + x, b.z + z, 0.06, radius: 0.007, y: b.y) } }
                for row in 0..<5 {
                    let r = 0.066 * (1 - pow(Float(row) / 5.4, 2.2))
                    m.paint(k == 1 ? .yellow : .thatch, row % 2 == 0 ? 3 : 2)
                    m.torus(r - 0.012, 0.017, at: xf(b + [0, 0.085 + Float(row) * 0.026, 0]), segments: 14, sides: 6)
                    m.cylinder(r - 0.01, height: 0.03, at: xf(b + [0, 0.068 + Float(row) * 0.026, 0]), segments: 12)
                }
                m.paint(.ink)
                m.sphere(0.014, at: xf(b + [0, 0.09, 0.064]), scale: [1, 1, 0.4], segments: 7, rings: 4)
            }
            for k in 0..<8 { m.flowers(at(-0.26 + Float(k % 4) * 0.17, 0.12 + Float(k / 4) * 0.1), rng: &rng) }
        case .fruitCart:
            m.paint(.woodLight)
            m.box([0.36, 0.05, 0.2], at: xf(0, 0.14, 0), radius: 0.008)
            for x: Float in [-0.11, 0.11] { m.wheel([x, 0.075, 0.115], radius: 0.07); m.wheel([x, 0.075, -0.115], radius: 0.07) }
            for (k, color) in [IslandSwatch.red, .orange, .leafLight].enumerated() {
                m.paint(color)
                for j in 0..<9 { m.sphere(0.021, at: xf(-0.12 + Float(k) * 0.12 + Float(j % 3 - 1) * 0.034, 0.18 + (j == 4 ? 0.02 : 0), Float(j / 3 - 1) * 0.045), segments: 7, rings: 4) }
            }
            for x: Float in [-0.17, 0.17] { m.post(x, -0.09, 0.34, y: 0.1); m.post(x, 0.09, 0.27, y: 0.1) }
            m.awning(w: 0.42, d: 0.27, y: 0.41, z: 0, a: .red)
            m.crate(at(0.27, 0.1), size: 0.08, yaw: 0.4, rng: &rng)

        // MARK: Farm
        case .barn:
            m.slab(0.46, 0.4, height: 0.03)
            house(&m, w: 0.42, d: 0.36, h: 0.24, y0: 0.03, rise: 0.17, wall: .red, shade: 3)
            roof(&m, &rng, w: 0.42, d: 0.36, baseY: 0.26, rise: 0.19, swatch: .slate, rows: 5, thick: 0.018)
            m.paint(.paper)
            m.box([0.2, 0.2, 0.012], at: xf(0, 0.13, 0.182), radius: 0.003)
            m.paint(.red, 2)
            for x: Float in [-0.047, 0.047] { m.box([0.082, 0.18, 0.012], at: xf(x, 0.13, 0.186)) }
            m.paint(.paper)
            for x: Float in [-0.047, 0.047] { for s: Float in [-1, 1] { m.box([0.012, 0.19, 0.006], at: xf(x, 0.13, 0.194, roll: s * 0.42)) } }
            m.box([0.075, 0.075, 0.012], at: xf(0, 0.32, 0.18), radius: 0.003)
            m.paint(.thatch)
            m.box([0.055, 0.055, 0.02], at: xf(0, 0.315, 0.182))
            m.cylinder(0.05, height: 0.36, at: xf(0.29, 0, -0.05), segments: 12)
            m.paint(.silver)
            m.cylinder(0.075, height: 0.42, at: xf(0.29, 0, -0.05), segments: 14)
            m.dome(0.078, at: xf(0.29, 0.42, -0.05), segments: 14)
            m.paint(.thatch)
            for k in 0..<3 { m.cylinder(0.045, height: 0.08, at: xf(at(-0.3 + Float(k % 2) * 0.1, 0.12 + Float(k) * 0.05) + [0, 0.045, 0], pitch: .pi / 2), segments: 10) }
        case .wheatField:
            for row in 0..<7 {
                let z = -0.24 + Float(row) * 0.08
                for k in 0..<13 {
                    let p = at(-0.3 + Float(k) * 0.05 + rng.jitter(0.01), z + rng.jitter(0.012))
                    let h = rng.range(0.1, 0.15)
                    m.paint(.thatch, rng.shade(1))
                    m.rod(from: p, to: p + [rng.jitter(0.015), h, rng.jitter(0.015)], radius: 0.005, segments: 3)
                    m.paint(.yellow, rng.shade(1))
                    m.sphere(0.011, at: xf(p + [0, h + 0.012, 0]), scale: [1, 2.4, 1], segments: 5, rings: 4)
                }
            }
            for x: Float in [-0.35, 0.35] { m.fence(from: at(x, -0.28), to: at(x, 0.28), rng: &rng) }
        case .scarecrow:
            m.paint(.earth, 2)
            m.cylinder(0.26, height: 0.03, at: xf(0, -0.012, 0), segments: 20)
            m.post(0, 0, 0.42, radius: 0.012)
            m.paint(.woodDark)
            m.rod(from: [-0.17, 0.27, 0], to: [0.17, 0.27, 0], radius: 0.01, segments: 5)
            m.paint(.seaBlue)
            m.lathe([[0, 0.12], [0.07, 0.12], [0.05, 0.29], [0, 0.3]], segments: 8)
            m.rod(from: [-0.13, 0.27, 0], to: [0.13, 0.27, 0], radius: 0.026, segments: 7)
            m.paint(.thatch)
            for x: Float in [-0.155, 0.155] { m.sphere(0.024, at: xf(x, 0.265, 0), scale: [1.3, 0.9, 0.9], segments: 6, rings: 4) }
            m.paint(.canvas, 2)
            m.sphere(0.052, at: xf(0, 0.355, 0), segments: 10, rings: 7)
            m.paint(.ink)
            for x: Float in [-0.018, 0.018] { m.sphere(0.007, at: xf(x, 0.365, 0.048), segments: 5, rings: 3) }
            m.paint(.orange)
            m.cylinder(0.009, 0, height: 0.028, at: xf(0, 0.352, 0.048, pitch: .pi / 2), segments: 5)
            m.paint(.wood)
            m.cylinder(0.09, height: 0.01, at: xf(0, 0.39, 0), segments: 14)
            m.cylinder(0.05, 0.035, height: 0.055, at: xf(0, 0.395, 0), segments: 10)
            m.paint(.orange)
            for (x, z, s) in [(-0.17, 0.12, 1.1), (0.15, 0.14, 0.85), (0.02, 0.2, 0.7), (0.18, -0.1, 1)] as [(Float, Float, Float)] {
                let p = at(x, z)
                for k in 0..<5 {
                    let a = Float(k) * 1.257
                    m.sphere(0.03 * s, at: xf(p + [cos(a) * 0.018 * s, 0.03 * s, sin(a) * 0.018 * s]), segments: 7, rings: 5)
                }
            }
            m.paint(.leaf)
            for (x, z) in [(-0.17, 0.12), (0.15, 0.14), (0.18, -0.1)] as [(Float, Float)] { m.cylinder(0.006, height: 0.03, at: xf(at(x, z) + [0, 0.055, 0]), segments: 4) }
        case .hayWagon:
            m.paint(.wood)
            m.box([0.44, 0.035, 0.22], at: xf(0, 0.12, 0), radius: 0.006)
            for x: Float in [-0.14, 0.14] { for z: Float in [-0.125, 0.125] { m.wheel([x, 0.075, z], radius: 0.072, swatch: .red) } }
            for k in 0..<3 {
                m.paint(.thatch, 3 + k % 2)
                m.sphere(0.12, at: xf(-0.11 + Float(k) * 0.11, 0.18, 0), scale: [1, k == 1 ? 1.05 : 0.75, 0.9], segments: 11, rings: 6)
            }
            m.paint(.woodDark)
            m.rod(from: [0.22, 0.11, 0], to: [0.38, 0.03, 0], radius: 0.01, segments: 5)
            m.rod(from: [-0.02, 0.24, 0.1], to: [-0.12, 0.42, 0.16], radius: 0.007, segments: 4)

        // MARK: Craft lane
        case .smithy:
            shed(&m, &rng, w: 0.4, d: 0.3, roof: .slateDark)
            m.paint(.stoneDark)
            m.box([0.13, 0.2, 0.13], at: xf(-0.1, 0.1, -0.06), radius: 0.01)
            m.glow()
            m.box([0.08, 0.05, 0.02], at: xf(-0.1, 0.12, 0.004))
            markers.append(chimney(&m, at: [-0.1, 0.2, -0.06], height: 0.27, swatch: .stoneDark))
            let a = at(0.1, 0.24)
            m.paint(.woodDark)
            m.cylinder(0.04, height: 0.07, at: xf(a), segments: 9)
            m.paint(.iron)
            m.box([0.05, 0.025, 0.035], at: xf(a + [0, 0.08, 0]), radius: 0.004)
            m.box([0.1, 0.022, 0.042], at: xf(a + [0, 0.104, 0]), radius: 0.005)
            m.cylinder(0.018, 0, height: 0.05, at: xf(a + [0.05, 0.104, 0], roll: -.pi / 2), segments: 6)
            m.barrel(at(-0.24, 0.17), rng: &rng)
        case .kiln:
            m.plinth(0.22, height: 0.03)
            m.lathe([[0, 0.03], [0.17, 0.03], [0.175, 0.13], [0.13, 0.27], [0.065, 0.38], [0.055, 0.47], [0.065, 0.48], [0, 0.48]], segments: 16, paints: { IslandPaint(.terracotta, $0 % 2 == 0 ? 2 : 3) })
            m.paint(.stoneDark)
            m.box([0.12, 0.13, 0.03], at: xf(0, 0.09, 0.165), radius: 0.01)
            m.glow()
            m.box([0.07, 0.085, 0.02], at: xf(0, 0.08, 0.178), radius: 0.006)
            markers.append(marker("smoke", [0, 0.5, 0]))
            m.paint(.wood)
            m.box([0.24, 0.015, 0.07], at: xf(at(0.27, 0.12) + [0, 0.09, 0], yaw: .pi / 2), radius: 0.003)
            for z: Float in [0.03, 0.21] { let p = at(0.27, z); m.post(p.x, p.z, 0.09, y: p.y) }
            for (k, color) in [IslandSwatch.seaBlue, .terracotta, .yellow].enumerated() {
                m.paint(color)
                m.lathe([[0, 0], [0.018, 0], [0.03, 0.025], [0.016, 0.05], [0.021, 0.06], [0, 0.06]], segments: 9, at: xf(at(0.27, 0.05 + Float(k) * 0.07) + [0, 0.098, 0]))
            }
        case .loom:
            shed(&m, &rng, w: 0.38, d: 0.28, roof: .seaBlue)
            for (k, color) in [IslandSwatch.red, .yellow, .seafoam, .pink].enumerated() {
                m.paint(color)
                m.box([0.065, 0.15, 0.008], at: xf(-0.26 + Float(k) * 0.085, 0.18, 0.24), radius: 0.002)
                m.sphere(0.024, at: xf(at(0.12 + Float(k % 2) * 0.05, 0.2 + Float(k / 2) * 0.05) + [0, 0.02, 0]), segments: 8, rings: 5)
            }
            m.paint(.rope)
            m.rod(from: [-0.31, 0.26, 0.24], to: [0.05, 0.26, 0.24], radius: 0.004, segments: 4)
            for x: Float in [-0.31, 0.05] { let p = at(x, 0.24); m.post(p.x, p.z, 0.28 - p.y, y: p.y) }
        case .toyShop:
            m.slab(0.4, 0.34, height: 0.03)
            house(&m, w: 0.36, d: 0.3, h: 0.24, y0: 0.03, rise: 0.16, wall: .yellow, shade: 4)
            roof(&m, &rng, w: 0.36, d: 0.3, baseY: 0.26, rise: 0.18, swatch: .red, rows: 4)
            door(&m, at: xf(-0.1, 0.03, 0.156), swatch: .seaBlue)
            window(&m, &rng, at: xf(0.07, 0.13, 0.155), w: 0.14, h: 0.1, trim: .red)
            m.awning(w: 0.36, d: 0.12, y: 0.24, z: 0.2, a: .seaBlue)
            m.horse(xf(at(0.2, 0.27) + [0, 0.02, 0], yaw: 1.2), body: .paper, mane: .red)
            m.paint(.seaBlue)
            for x: Float in [-1, 1] { m.rod(from: at(0.2 + x * 0.02, 0.22) + [0, 0.015, 0], to: at(0.2 + x * 0.02, 0.33) + [0, 0.015, 0], radius: 0.007, segments: 4) }
            for (k, color) in [IslandSwatch.red, .yellow, .leaf].enumerated() {
                m.paint(color)
                m.box([0.045, 0.045, 0.045], at: xf(at(-0.24 + (k == 2 ? 0.025 : Float(k) * 0.05), 0.24) + [0, k == 2 ? 0.068 : 0.022, 0]), radius: 0.004)
            }

        // MARK: Schoolyard
        case .schoolhouse:
            m.slab(0.46, 0.34, height: 0.03)
            house(&m, w: 0.42, d: 0.3, h: 0.23, y0: 0.03, rise: 0.14, wall: .paper, shade: 3)
            roof(&m, &rng, w: 0.42, d: 0.3, baseY: 0.25, rise: 0.16, swatch: .shirt4, rows: 4)
            m.paint(.paper)
            m.box([0.1, 0.16, 0.1], at: xf(0, 0.46, 0.06), radius: 0.005)
            m.paint(.ink)
            m.box([0.05, 0.07, 0.104], at: xf(0, 0.48, 0.06), radius: 0.004)
            m.paint(.brass)
            m.lathe([[0, 0], [0.024, 0], [0.016, 0.03], [0, 0.04]], segments: 8, at: xf(0, 0.455, 0.1))
            m.paint(.shirt4)
            m.cylinder(0.09, 0, height: 0.1, at: xf(0, 0.54, 0.06, yaw: .pi / 4), segments: 4)
            door(&m, at: xf(0, 0.03, 0.156), w: 0.09, h: 0.15, swatch: .red)
            for x: Float in [-0.14, 0.14] { window(&m, &rng, at: xf(x, 0.15, 0.155), w: 0.075, h: 0.09) }
            markers.append(marker("flag", [0.29, 0.5, 0.12]))
            m.post(0.29, 0.12, 0.5, radius: 0.007, swatch: .silver)
        case .swings:
            m.paint(.sand)
            m.cylinder(0.3, height: 0.02, at: xf(0, -0.008, 0), segments: 22)
            m.paint(.red)
            for x: Float in [-0.24, 0.24] { for z: Float in [-0.11, 0.11] { m.rod(from: [x * 1.08, 0, z], to: [x, 0.4, 0], radius: 0.012, segments: 6) } }
            m.rod(from: [-0.26, 0.4, 0], to: [0.26, 0.4, 0], radius: 0.013, segments: 6)
            for (k, x) in ([-0.13, 0, 0.13] as [Float]).enumerated() {
                let sway: Float = [0.09, 0, -0.07][k]
                m.paint(.rope)
                for s: Float in [-0.03, 0.03] { m.rod(from: [x + s, 0.4, 0], to: [x + s, 0.11 + abs(sway) * 0.2, sway], radius: 0.003, segments: 3) }
                m.paint(k == 1 ? .yellow : .seaBlue)
                m.box([0.075, 0.012, 0.04], at: xf(x, 0.11 + abs(sway) * 0.2, sway), radius: 0.004)
            }
        case .slide:
            m.paint(.sand)
            m.cylinder(0.3, height: 0.02, at: xf(0, -0.008, 0), segments: 22)
            for x: Float in [-0.21, -0.07] { for z: Float in [-0.07, 0.07] { m.post(x, z, 0.38, swatch: .wood) } }
            m.paint(.woodLight)
            m.box([0.18, 0.02, 0.18], at: xf(-0.14, 0.24, 0), radius: 0.004)
            m.paint(.seaBlue)
            m.cylinder(0.16, 0, height: 0.12, at: xf(-0.14, 0.38, 0, yaw: .pi / 4), segments: 4)
            m.paint(.yellow)
            m.box([0.37, 0.012, 0.1], at: xf(0.09, 0.135, 0, roll: -0.64), radius: 0.003)
            for z: Float in [-0.05, 0.05] { m.box([0.37, 0.035, 0.01], at: xf(0.09, 0.15, z, roll: -0.64), radius: 0.003) }
            m.paint(.red)
            for z: Float in [-0.035, 0.035] { m.rod(from: [-0.32, 0, z], to: [-0.23, 0.25, z], radius: 0.007, segments: 4) }
            for k in 0..<4 { let t = (Float(k) + 0.5) / 4; m.rod(from: [-0.32 + t * 0.09, t * 0.25, -0.035], to: [-0.32 + t * 0.09, t * 0.25, 0.035], radius: 0.006, segments: 4) }
        case .littleLibrary:
            m.slab(0.38, 0.32, height: 0.03)
            house(&m, w: 0.34, d: 0.28, h: 0.26, y0: 0.03, rise: 0.12, wall: .terracotta, shade: 3, gable: .paper)
            roof(&m, &rng, w: 0.34, d: 0.28, baseY: 0.28, rise: 0.14, swatch: .slate, rows: 4)
            for x: Float in [-0.11, 0.11] { m.post(x, 0.19, 0.27, radius: 0.016, swatch: .paper) }
            m.paint(.paper)
            m.box([0.3, 0.03, 0.1], at: xf(0, 0.285, 0.18), radius: 0.005)
            door(&m, at: xf(0, 0.03, 0.146), swatch: .shirt4)
            let b = at(-0.26, 0.2)
            m.post(b.x, b.z, 0.12, y: b.y)
            m.paint(.seaBlue)
            m.box([0.1, 0.09, 0.07], at: xf(b + [0, 0.16, 0]), radius: 0.005)
            for (k, color) in [IslandSwatch.red, .yellow, .leaf, .paper, .pink].enumerated() {
                m.paint(color)
                m.box([0.013, 0.06, 0.02], at: xf(b + [-0.033 + Float(k) * 0.016, 0.158, 0.032]))
            }
            m.bench(at(0.26, 0.22), yaw: -0.5)

        // MARK: Hot springs
        case .hotPool:
            m.pool(0.2, y: 0.02, scale: [1.25, 1, 0.95])
            for k in 0..<13 {
                let a = Float(k) / 13 * 2 * .pi
                m.rock(at(cos(a) * 0.27, sin(a) * 0.21) - [0, 0.02, 0], size: rng.range(0.05, 0.085), rng: &rng, swatch: k % 3 == 0 ? .stoneWarm : .stoneDark)
            }
            for x: Float in [-0.1, 0.09] { markers.append(marker("smoke", [x, 0.05, 0.02])) }
            m.paint(.wood)
            m.cylinder(0.03, 0.036, height: 0.04, at: xf(at(0.31, 0.16)), segments: 9)
            m.bush(at(-0.32, -0.12), size: 0.07, rng: &rng)
        case .bathhouse:
            m.slab(0.48, 0.36, height: 0.05, swatch: .stoneDark)
            m.paint(.paper)
            m.box([0.38, 0.18, 0.26], at: xf(0, 0.14, 0), radius: 0.005)
            m.paint(.woodDark)
            for k in 0..<6 { m.box([0.012, 0.18, 0.012], at: xf(-0.19 + Float(k) * 0.076, 0.14, 0.132)) }
            m.glow()
            for k in [0, 1, 3, 4] { m.box([0.05, 0.09, 0.006], at: xf(-0.152 + Float(k) * 0.076, 0.15, 0.132)) }
            m.paint(.seaBlue)
            for x: Float in [-0.019, 0.019] { m.box([0.034, 0.08, 0.006], at: xf(x, 0.19, 0.142), radius: 0.002) }
            m.with(xf(0, 0, 0, yaw: .pi / 2)) { m in roof(&m, &rng, w: 0.3, d: 0.4, baseY: 0.22, rise: 0.12, swatch: .slateDark, rows: 4, overhang: 0.08) }
            markers.append(chimney(&m, at: [0.12, 0.3, -0.04], height: 0.16, swatch: .stoneDark))
            m.lantern(at(-0.26, 0.2), height: 0.18)
        case .teaHouse:
            m.plinth(0.27, height: 0.05, swatch: .woodDark, segments: 6)
            for k in 0..<6 { let a = Float(k) * .pi / 3; m.post(cos(a) * 0.2, sin(a) * 0.2, 0.22, y: 0.05, swatch: .red) }
            m.paint(.paper)
            m.cylinder(0.15, height: 0.19, at: xf(0, 0.05, 0), segments: 6)
            m.glow()
            for k in 0..<6 { let a = Float(k) * .pi / 3 + .pi / 6; m.box([0.07, 0.09, 0.008], at: xf(cos(a) * 0.132, 0.15, sin(a) * 0.132, yaw: .pi / 2 - a)) }
            m.lathe([[0, 0.25], [0.34, 0.255], [0.33, 0.27], [0.17, 0.33], [0.05, 0.43], [0, 0.45]], segments: 6, smoothAngle: 0.1, paints: { _ in IslandPaint(.shirt4, 2) })
            m.paint(.brass)
            m.sphere(0.02, at: xf(0, 0.455, 0), segments: 7, rings: 5)
            for a: Float in [0.6, 2.5] { m.rod(from: [cos(a) * 0.3, 0.25, sin(a) * 0.3], to: [cos(a) * 0.3, 0.2, sin(a) * 0.3], radius: 0.002, segments: 3); m.paint(.red); m.sphere(0.022, at: xf(cos(a) * 0.3, 0.185, sin(a) * 0.3), segments: 8, rings: 5) }
        case .rockGarden:
            m.paint(.canvas, 4)
            m.box([0.58, 0.05, 0.42], at: xf(0, -0.003, 0), radius: 0.006)
            m.paint(.sandWet, 4)
            for k in 0..<4 { m.torus(0.075 + Float(k) * 0.026, 0.0035, at: xf(-0.1, 0.022, -0.02), segments: 22, sides: 3) }
            for k in 0..<4 { m.box([0.2, 0.005, 0.006], at: xf(0.17, 0.023, -0.13 + Float(k) * 0.05)) }
            m.paint(.woodDark)
            for z: Float in [-0.215, 0.215] { m.box([0.61, 0.07, 0.02], at: xf(0, 0.005, z), radius: 0.004) }
            for x: Float in [-0.3, 0.3] { m.box([0.02, 0.07, 0.44], at: xf(x, 0.005, 0), radius: 0.004) }
            m.rock([-0.1, 0.01, -0.02], size: 0.075, rng: &rng, swatch: .stoneDark, squash: 1.2)
            m.rock([-0.04, 0.01, 0.02], size: 0.04, rng: &rng, swatch: .stone)
            m.rock([0.19, 0.01, 0.1], size: 0.055, rng: &rng, swatch: .stoneDark)
            m.paint(.woodDark)
            m.rod(from: [0.18, 0.02, -0.13], to: [0.21, 0.13, -0.12], radius: 0.011, segments: 5)
            m.paint(.pink)
            for k in 0..<4 { m.sphere(0.05, at: xf(0.21 + cos(Float(k) * 1.6) * 0.045, 0.16 + Float(k % 2) * 0.02, -0.12 + sin(Float(k) * 1.6) * 0.045), scale: [1, 0.7, 1], segments: 8, rings: 5) }

        // MARK: Vineyard
        case .vineRows:
            for row in 0..<4 {
                let z = -0.22 + Float(row) * 0.145
                for k in 0..<5 {
                    let p = at(-0.3 + Float(k) * 0.15, z)
                    m.post(p.x, p.z, 0.16, radius: 0.008, y: p.y)
                    guard k < 4 else { continue }
                    m.paint(.leaf, rng.shade(1))
                    m.sphere(0.055, at: xf(p + [0.075, 0.125, 0]), scale: [1.45, 0.75, 0.7], segments: 8, rings: 5)
                    m.paint(.shirt5, 2)
                    for g in 0..<4 { m.sphere(0.013, at: xf(p + [0.04 + Float(g % 2) * 0.06, 0.088 - Float(g / 2) * 0.017, 0.032]), segments: 5, rings: 4) }
                }
            }
        case .grapePress:
            m.slab(0.46, 0.38, height: 0.02, swatch: .stoneWarm)
            m.paint(.wood)
            m.cylinder(0.17, 0.185, height: 0.13, at: xf(-0.04, 0.02, 0), segments: 18)
            m.paint(.iron)
            for y: Float in [0.05, 0.12] { m.torus(0.182, 0.006, at: xf(-0.04, y, 0), segments: 20, sides: 4) }
            m.paint(.shirt5, 2)
            m.cylinder(0.168, height: 0.012, at: xf(-0.04, 0.142, 0), segments: 18)
            for k in 0..<16 { let a = Float(k) * 2.4, r = 0.035 * Float(k).squareRoot(); m.sphere(0.021, at: xf(-0.04 + cos(a) * r, 0.157, sin(a) * r), segments: 6, rings: 4) }
            m.paint(.woodDark)
            m.rod(from: [-0.04, 0.14, 0.02], to: [0.04, 0.38, 0.05], radius: 0.008, segments: 5)
            m.barrel(at(0.23, 0.02), rng: &rng); m.barrel(at(0.23, 0.14), rng: &rng)
            m.basket(at(-0.25, 0.19), rng: &rng)
        case .barrelCellar:
            m.paint(.grass, 2)
            m.dome(0.32, at: xf(0, -0.03, -0.06), scale: [1.1, 0.95, 0.85], segments: 20, rings: 7)
            m.paint(.stone)
            m.box([0.3, 0.24, 0.08], at: xf(0, 0.1, 0.17), radius: 0.02)
            m.cylinder(0.15, height: 0.08, at: xf(0, 0.21, 0.13, pitch: .pi / 2), segments: 18)
            m.paint(.woodDark)
            m.box([0.16, 0.16, 0.02], at: xf(0, 0.08, 0.212), radius: 0.004)
            m.cylinder(0.08, height: 0.02, at: xf(0, 0.16, 0.202, pitch: .pi / 2), segments: 14)
            m.paint(.brass)
            m.torus(0.014, 0.004, at: xf(0.03, 0.1, 0.226, pitch: .pi / 2), segments: 8, sides: 4)
            for (x, y) in [(-0.29, 0.045), (-0.19, 0.045), (-0.24, 0.125)] as [(Float, Float)] {
                m.paint(.wood)
                m.cylinder(0.044, height: 0.12, at: xf(x, y, 0.17, pitch: .pi / 2), segments: 11)
                m.paint(.iron)
                m.torus(0.044, 0.004, at: xf(x, y, 0.26, pitch: .pi / 2), segments: 12, sides: 3)
            }
        case .pergola:
            m.slab(0.54, 0.38, height: 0.025, swatch: .stoneWarm)
            for x: Float in [-0.23, 0, 0.23] { for z: Float in [-0.15, 0.15] { m.post(x, z, 0.33, radius: 0.015, swatch: .paper) } }
            m.paint(.paper)
            for z: Float in [-0.15, 0.15] { m.box([0.54, 0.025, 0.02], at: xf(0, 0.335, z), radius: 0.003) }
            for k in 0..<9 { m.box([0.016, 0.02, 0.4], at: xf(-0.24 + Float(k) * 0.06, 0.355, 0), radius: 0.003) }
            for k in 0..<10 {
                m.paint(k % 2 == 0 ? .leaf : .leafLight, rng.shade(1))
                m.sphere(0.055, at: xf(-0.24 + Float(k) * 0.053, 0.375, rng.jitter(0.14)), scale: [1.1, 0.5, 1.1], segments: 8, rings: 5)
                m.paint(.shirt5, 2)
                m.sphere(0.018, at: xf(-0.22 + Float(k) * 0.05, 0.315, rng.jitter(0.12)), scale: [1, 1.5, 1], segments: 6, rings: 4)
            }
            m.paint(.wood)
            m.cylinder(0.08, height: 0.015, at: xf(0, 0.12, 0), segments: 14)
            m.cylinder(0.014, height: 0.1, at: xf(0, 0.025, 0), segments: 6)
            for x: Float in [-0.13, 0.13] { m.cylinder(0.03, height: 0.06, at: xf(x, 0.025, 0), segments: 9) }

        // MARK: Fairground
        case .carousel:
            m.plinth(0.31, height: 0.05, swatch: .red, segments: 24)
            m.paint(.yellow)
            m.torus(0.31, 0.01, at: xf(0, 0.05, 0), segments: 26, sides: 4)
            turning("spin", [0, 0.055, 0]) { m in
                m.paint(.canvas)
                m.cylinder(0.29, height: 0.012, segments: 24)
                m.paint(.yellow)
                m.cylinder(0.05, height: 0.32, segments: 12)
                for k in 0..<6 {
                    let a = Float(k) * .pi / 3
                    let p = SIMD3<Float>(cos(a) * 0.21, k % 2 == 0 ? 0.03 : 0.07, sin(a) * 0.21)
                    m.paint(.brass)
                    m.cylinder(0.006, height: 0.31, at: xf(p.x, 0.01, p.z), segments: 5)
                    m.horse(xf(p, yaw: -a), body: [.white, .thatch, .silver][k % 3], mane: [.red, .seaBlue, .pink][k % 3], size: 0.8)
                }
                m.stripedCone(0.34, height: 0.17, y: 0.32, a: .red, b: .canvas, stripes: 16)
                m.glow()
                for k in 0..<16 { let a = Float(k) * .pi / 8; m.sphere(0.01, at: xf(cos(a) * 0.342, 0.3, sin(a) * 0.342), segments: 5, rings: 3) }
                m.paint(.brass)
                m.sphere(0.022, at: xf(0, 0.5, 0), segments: 8, rings: 5)
            }
            markers.append(marker("flag", [0, 0.6, 0]))
            m.post(0, 0, 0.62, radius: 0.004, swatch: .brass)
        case .bandstand:
            m.plinth(0.28, height: 0.08, swatch: .stoneWarm, segments: 8)
            m.paint(.woodLight)
            m.cylinder(0.27, height: 0.012, at: xf(0, 0.08, 0), segments: 8)
            for k in 0..<8 { let a = Float(k) * .pi / 4; m.post(cos(a) * 0.24, sin(a) * 0.24, 0.24, radius: 0.01, y: 0.08, swatch: .paper) }
            m.paint(.paper)
            m.torus(0.235, 0.007, at: xf(0, 0.16, 0), segments: 8, sides: 4)
            m.lathe([[0, 0.315], [0.31, 0.32], [0.3, 0.335], [0.14, 0.42], [0.03, 0.49], [0, 0.5]], segments: 8, smoothAngle: 0.1, paints: { _ in IslandPaint(.seaBlue, 4) })
            m.paint(.brass)
            m.sphere(0.02, at: xf(0, 0.51, 0), segments: 7, rings: 5)
            m.lathe([[0, 0], [0.045, 0], [0.012, 0.045], [0.009, 0.11], [0, 0.11]], segments: 10, at: xf(-0.08, 0.17, 0.02, pitch: -1.1))
            m.paint(.red)
            m.cylinder(0.05, height: 0.055, at: xf(0.08, 0.1, 0.03), segments: 14)
            m.paint(.canvas)
            m.cylinder(0.048, height: 0.006, at: xf(0.08, 0.155, 0.03), segments: 14)
            m.paint(.stoneWarm)
            m.box([0.14, 0.05, 0.06], at: xf(0, 0.02, 0.29), radius: 0.005)
        case .iceCreamCart:
            m.paint(.pink, 4)
            m.box([0.3, 0.15, 0.18], at: xf(0, 0.14, 0), radius: 0.02, bands: 2)
            m.paint(.canvas)
            m.box([0.32, 0.018, 0.2], at: xf(0, 0.222, 0), radius: 0.006)
            for x: Float in [-0.09, 0.09] { m.wheel([x, 0.065, 0.1], radius: 0.06, swatch: .red); m.wheel([x, 0.065, -0.1], radius: 0.06, swatch: .red) }
            m.post(0.1, 0, 0.32, radius: 0.007, y: 0.22, swatch: .paper)
            m.stripedCone(0.2, height: 0.09, y: 0.5, x: 0.1, a: .seafoam, b: .canvas, stripes: 12)
            // The giant cone everyone can see.
            m.paint(.thatch)
            m.cylinder(0.006, 0.045, height: 0.14, at: xf(-0.09, 0.225, 0), segments: 11)
            for (k, color) in [IslandSwatch.pink, .canvas, .seafoam].enumerated() {
                m.paint(color)
                m.sphere(0.05 - Float(k) * 0.008, at: xf(-0.09, 0.385 + Float(k) * 0.055, 0), segments: 11, rings: 7)
            }
            m.paint(.red)
            m.sphere(0.014, at: xf(-0.09, 0.545, 0), segments: 6, rings: 4)
        case .puppetTheater:
            m.slab(0.36, 0.24, height: 0.02, swatch: .woodDark)
            for k in 0..<8 {
                m.paint(k % 2 == 0 ? .red : .canvas)
                m.box([0.04, 0.16, 0.16], at: xf(-0.14 + Float(k) * 0.04, 0.1, 0))
            }
            m.paint(.ink)
            m.box([0.3, 0.17, 0.02], at: xf(0, 0.265, -0.06))
            m.paint(.red)
            for x: Float in [-0.15, 0.15] { m.box([0.035, 0.34, 0.16], at: xf(x, 0.19, 0), radius: 0.006) }
            for x: Float in [-0.105, 0.105] { m.box([0.06, 0.16, 0.02], at: xf(x, 0.265, 0.06), radius: 0.009) }
            m.paint(.yellow)
            m.box([0.36, 0.06, 0.18], at: xf(0, 0.375, 0), radius: 0.008)
            m.sphere(0.03, at: xf(0, 0.42, 0), segments: 9, rings: 6)
            for (x, face, hat) in [(-0.04, IslandSwatch.skin1, IslandSwatch.seaBlue), (0.04, .leaf, .yellow)] as [(Float, IslandSwatch, IslandSwatch)] {
                m.paint(face)
                m.sphere(0.024, at: xf(x, 0.235, 0.03), segments: 8, rings: 5)
                m.paint(hat)
                m.cylinder(0.02, 0.028, height: 0.04, at: xf(x, 0.18, 0.03), segments: 7)
                m.cylinder(0.022, 0, height: 0.035, at: xf(x, 0.25, 0.03), segments: 7)
            }
            for x: Float in [-0.12, 0, 0.12] { m.paint(.wood); m.cylinder(0.03, height: 0.05, at: xf(at(x, 0.27)), segments: 8) }

        // MARK: Star hill
        case .telescope:
            m.plinth(0.2, height: 0.05)
            m.paint(.woodDark)
            for k in 0..<3 { let a = Float(k) * 2.094 + 0.5; m.rod(from: [cos(a) * 0.15, 0.05, sin(a) * 0.15], to: [0, 0.3, 0], radius: 0.013, segments: 5) }
            m.with(xf(0, 0.32, 0, yaw: 0.5, pitch: 0.95)) { m in
                m.paint(.seaBlue, 2)
                m.cylinder(0.05, 0.066, height: 0.34, at: xf(0, -0.1, 0), segments: 14)
                m.paint(.brass)
                for y: Float in [-0.09, 0.06, 0.23] { m.torus(0.056 + max(y, 0) * 0.05, 0.008, at: xf(0, y, 0), segments: 16, sides: 4) }
                m.cylinder(0.022, height: 0.07, at: xf(0, -0.17, 0), segments: 9)
                m.glow()
                m.cylinder(0.05, height: 0.006, at: xf(0, 0.238, 0), segments: 14)
            }
            m.bench(at(0.27, 0.14), yaw: -0.8)
        case .sundial:
            m.plinth(0.29, height: 0.035)
            m.paint(.stoneWarm, 4)
            m.cylinder(0.24, height: 0.018, at: xf(0, 0.035, 0), segments: 24)
            for k in 0..<12 {
                let a = Float(k) * .pi / 6
                m.paint(k % 3 == 0 ? .red : .seaBlue)
                m.box([0.05, 0.012, k % 3 == 0 ? 0.022 : 0.012], at: xf(cos(a) * 0.195, 0.057, sin(a) * 0.195, yaw: -a), radius: 0.002)
            }
            m.paint(.brass)
            m.prism([[-0.13, 0], [0.12, 0], [0.12, 0.26]], depth: 0.018, at: xf(0, 0.05, 0, yaw: .pi / 2))
            for k in 0..<4 { let a = Float(k) * .pi / 2 + 0.78; m.flowers(at(cos(a) * 0.33, sin(a) * 0.33), rng: &rng) }
        case .weatherStation:
            m.slab(0.3, 0.3, height: 0.03)
            for x: Float in [-0.08, 0.08] { for z: Float in [-0.06, 0.06] { m.post(x, z, 0.16, radius: 0.009, y: 0.03, swatch: .paper) } }
            for k in 0..<5 { m.paint(.paper, k % 2 == 0 ? 3 : 1); m.box([0.2, 0.02, 0.16], at: xf(0, 0.18 + Float(k) * 0.022, 0), radius: 0.003) }
            m.paint(.red)
            m.box([0.23, 0.02, 0.19], at: xf(0, 0.295, 0), radius: 0.006)
            m.post(0.18, -0.08, 0.55, radius: 0.009, swatch: .silver)
            turning("spin", [0.18, 0.55, -0.08]) { m in
                m.paint(.iron)
                for k in 0..<3 {
                    let a = Float(k) * 2.094
                    m.rod(from: .zero, to: [cos(a) * 0.09, 0, sin(a) * 0.09], radius: 0.004, segments: 4)
                    m.paint(.red)
                    m.sphere(0.024, at: xf(cos(a) * 0.09, 0, sin(a) * 0.09), segments: 8, rings: 5)
                    m.paint(.iron)
                }
            }
            m.post(-0.2, 0.06, 0.42, radius: 0.008, swatch: .silver)
            markers.append(marker("flag", [-0.2, 0.42, 0.06]))
            m.paint(.shallows)
            m.cylinder(0.022, height: 0.09, at: xf(at(0.2, 0.17)), segments: 9)
        case .stargazersTent:
            m.paint(.wood)
            m.cylinder(0.27, height: 0.03, at: xf(0, -0.01, 0), segments: 20)
            m.paint(.slateDark)
            m.cylinder(0.2, height: 0.13, at: xf(0, 0.015, 0), segments: 16)
            m.stripedCone(0.23, height: 0.24, y: 0.145, a: .slateDark, b: .slate, stripes: 12)
            m.glow()
            m.prism([[-0.06, 0], [0.06, 0], [0, 0.13]], depth: 0.02, at: xf(0, 0.02, 0.197))
            m.paint(.yellow)
            for k in 0..<9 { let a = Float(k) * 0.7, t: Float = [0.25, 0.5, 0.7][k % 3]; m.sphere(0.012, at: xf(cos(a) * 0.23 * (1 - t), 0.155 + t * 0.24, sin(a) * 0.23 * (1 - t)), segments: 5, rings: 4) }
            m.torus(0.03, 0.007, at: xf(0, 0.43, 0, pitch: .pi / 2), segments: 12, sides: 4)
            for (k, color) in [IslandSwatch.red, .seaBlue].enumerated() { m.paint(color); m.box([0.09, 0.022, 0.07], at: xf(at(-0.16 + Float(k) * 0.32, 0.25) + [0, 0.012, 0], yaw: 0.3), radius: 0.009) }

        // MARK: Old port
        case .sailLoft:
            m.slab(0.4, 0.34, height: 0.03)
            house(&m, w: 0.34, d: 0.28, h: 0.36, y0: 0.03, rise: 0.15, wall: .seafoam, shade: 3)
            roof(&m, &rng, w: 0.34, d: 0.28, baseY: 0.38, rise: 0.17, swatch: .slate, rows: 4)
            m.paint(.woodDark)
            m.box([0.14, 0.15, 0.01], at: xf(0, 0.11, 0.142), radius: 0.004)
            m.box([0.03, 0.03, 0.16], at: xf(0, 0.47, 0.2), radius: 0.004)
            m.paint(.canvas)
            m.prism([[-0.11, 0], [0.1, 0], [0.1, 0.27]], depth: 0.01, at: xf(0.01, 0.17, 0.235))
            m.paint(.red)
            m.box([0.18, 0.02, 0.012], at: xf(0.02, 0.21, 0.236))
            for x: Float in [-0.12, 0.13] { window(&m, &rng, at: xf(x, 0.3, 0.145), w: 0.05, h: 0.06) }
            m.paint(.canvas)
            for k in 0..<3 { m.cylinder(0.026, height: 0.22, at: xf(at(-0.26, 0.02 + Float(k) * 0.055) + [0, 0.026, 0], pitch: .pi / 2), segments: 9) }
        case .lobsterPots:
            for (x, y, z, yaw) in [(-0.17, 0, 0, 0.1), (0.01, 0, 0.02, -0.08), (-0.08, 0.1, 0.01, 0.05), (0.2, 0, -0.07, 0.7), (-0.05, 0, -0.17, 0)] as [(Float, Float, Float, Float)] {
                m.with(xf(at(x, z) + [0, y, 0], yaw: yaw)) { m in
                    m.paint(.woodLight)
                    m.box([0.16, 0.012, 0.1], at: xf(0, 0.008, 0))
                    for k in 0..<5 {
                        let px = -0.076 + Float(k) * 0.038
                        for s in 0..<6 {
                            let a = Float(s) / 6 * .pi, b = Float(s + 1) / 6 * .pi
                            m.rod(from: [px, 0.012 + sin(a) * 0.08, cos(a) * 0.048], to: [px, 0.012 + sin(b) * 0.08, cos(b) * 0.048], radius: 0.005, segments: 4)
                        }
                    }
                    m.paint(.rope)
                    for a: Float in [0.5, 1.05, 1.57, 2.1, 2.64] { m.rod(from: [-0.076, 0.012 + sin(a) * 0.08, cos(a) * 0.048], to: [0.076, 0.012 + sin(a) * 0.08, cos(a) * 0.048], radius: 0.003, segments: 3) }
                }
            }
            m.post(0.24, 0.14, 0.3, swatch: .driftwood)
            for (k, color) in [IslandSwatch.red, .yellow, .seaBlue, .orange].enumerated() {
                m.paint(color)
                m.sphere(0.028, at: xf(0.24 + (k % 2 == 0 ? -0.032 : 0.032), 0.25 - Float(k) * 0.045, 0.155), scale: [1, 1.4, 1], segments: 8, rings: 5)
            }
            let lob = at(0.05, 0.22) + [0, 0.018, 0]
            m.paint(.red)
            m.sphere(0.024, at: xf(lob), scale: [1, 0.7, 2], segments: 8, rings: 5)
            for s: Float in [-1, 1] { m.rod(from: lob + [s * 0.012, 0, 0.035], to: lob + [s * 0.045, 0.005, 0.07], radius: 0.007, segments: 4); m.sphere(0.016, at: xf(lob + [s * 0.045, 0.008, 0.083]), scale: [0.9, 0.6, 1.5], segments: 6, rings: 4) }
        case .lifeboatHouse:
            m.slab(0.4, 0.42, height: 0.03)
            house(&m, w: 0.36, d: 0.34, h: 0.22, y0: 0.03, rise: 0.16, wall: .paper, shade: 3)
            roof(&m, &rng, w: 0.36, d: 0.34, baseY: 0.24, rise: 0.18, swatch: .seaBlue, rows: 4)
            m.paint(.ink)
            m.box([0.24, 0.2, 0.02], at: xf(0, 0.13, 0.165), radius: 0.004)
            m.paint(.wood)
            for x: Float in [-0.06, 0.06] { m.box([0.018, 0.02, 0.36], at: xf(x, 0.03, 0.27, pitch: 0.08)) }
            hull(&m, length: 0.34, width: 0.15, depth: 0.08, body: .orange, trim: .seaBlue, at: xf(0, 0.08, 0.23, pitch: 0.06))
            m.lifeRing([0, 0.31, 0.19], facingYaw: 0)
            m.lifeRing([-0.15, 0.15, 0.19], facingYaw: 0)
        case .harborCrane:
            m.slab(0.3, 0.3, height: 0.05, swatch: .stoneDark)
            m.paint(.yellow)
            let c: [SIMD2<Float>] = [[-1, -1], [1, -1], [1, 1], [-1, 1]]
            for k in 0..<4 {
                let a = c[k] * 0.07, b = c[(k + 1) % 4] * 0.07
                m.rod(from: [a.x, 0.05, a.y], to: [a.x, 0.52, a.y], radius: 0.01, segments: 5)
                for y in 0..<4 { let h = 0.05 + Float(y) * 0.117; m.rod(from: [a.x, h, a.y], to: [b.x, h + 0.117, b.y], radius: 0.006, segments: 4) }
            }
            m.paint(.red)
            m.box([0.17, 0.12, 0.17], at: xf(0, 0.57, 0), radius: 0.012)
            m.glow()
            m.box([0.09, 0.06, 0.006], at: xf(0, 0.58, 0.087))
            m.paint(.yellow)
            for z: Float in [-0.03, 0.03] { m.rod(from: [0.05, 0.62, z], to: [0.42, 0.8, 0], radius: 0.01, segments: 5) }
            m.paint(.iron)
            m.rod(from: [-0.06, 0.74, 0], to: [0.42, 0.8, 0], radius: 0.004, segments: 4)
            m.rod(from: [-0.06, 0.63, 0], to: [-0.06, 0.74, 0], radius: 0.01, segments: 4)
            m.rod(from: [0.41, 0.8, 0], to: [0.41, 0.33, 0], radius: 0.004, segments: 4)
            m.crate([0.41, 0.22, 0], size: 0.11, yaw: 0.3, rng: &rng)

        // MARK: Rose gardens
        case .greenhouse:
            m.slab(0.5, 0.34, height: 0.05)
            m.paint(.shallows, 5)
            m.box([0.44, 0.15, 0.28], at: xf(0, 0.12, 0))
            m.with(xf(0, 0, 0, yaw: .pi / 2)) { m in m.prism([[-0.14, 0], [0.14, 0], [0, 0.13]], depth: 0.44, at: xf(0, 0.195, 0)) }
            m.paint(.white)
            for k in 0..<6 {
                let x = -0.22 + Float(k) * 0.088
                for z: Float in [-0.142, 0.142] {
                    m.box([0.01, 0.15, 0.01], at: xf(x, 0.12, z))
                    m.rod(from: [x, 0.195, z], to: [x, 0.33, 0], radius: 0.006, segments: 4)
                }
            }
            for z: Float in [-0.142, 0.142] { m.box([0.46, 0.012, 0.012], at: xf(0, 0.195, z)) }
            m.box([0.46, 0.014, 0.014], at: xf(0, 0.33, 0))
            for k in 0..<5 {
                m.paint(k % 2 == 0 ? .leaf : .leafLight)
                m.sphere(0.032, at: xf(-0.17 + Float(k) * 0.085, 0.11, 0.142), scale: [1, 1.5, 0.3], segments: 7, rings: 5)
                m.paint([IslandSwatch.red, .pink, .yellow][k % 3])
                m.sphere(0.012, at: xf(-0.17 + Float(k) * 0.085, 0.145, 0.15), segments: 5, rings: 4)
            }
            for x: Float in [-0.2, 0.2] { m.pottedPlant(at(x, 0.24), rng: &rng) }
        case .hedgeMaze:
            m.paint(.sand)
            m.box([0.68, 0.05, 0.6], at: xf(0, -0.013, 0), radius: 0.008)
            let walls: [(Float, Float, Float, Float)] = [
                (-0.32, -0.28, 0.32, -0.28), (-0.32, -0.28, -0.32, 0.28), (0.32, -0.28, 0.32, 0.28), (-0.32, 0.28, -0.07, 0.28), (0.07, 0.28, 0.32, 0.28),
                (-0.2, -0.16, 0.2, -0.16), (-0.2, -0.16, -0.2, 0.05), (0.2, -0.04, 0.2, 0.16), (-0.2, 0.16, 0.2, 0.16), (-0.08, 0.16, -0.08, 0.04), (0.06, -0.16, 0.06, -0.04),
            ]
            for (x0, z0, x1, z1) in walls {
                m.paint(.leaf, rng.shade(1))
                m.box([abs(x1 - x0) + 0.05, 0.11, abs(z1 - z0) + 0.05], at: xf((x0 + x1) / 2, 0.06, (z0 + z1) / 2), radius: 0.014, bands: 2)
            }
            for x: Float in [-0.32, 0.32] { for z: Float in [-0.28, 0.28] { m.paint(.leafLight); m.sphere(0.045, at: xf(x, 0.145, z), segments: 9, rings: 6) } }
            m.paint(.stone)
            m.cylinder(0.03, 0.022, height: 0.09, at: xf(0, 0, 0.01), segments: 9)
            m.paint(.brass)
            m.sphere(0.028, at: xf(0, 0.11, 0.01), segments: 10, rings: 7)
        case .roseArch:
            for z: Float in [-0.05, 0.05] {
                m.paint(.white)
                for s in 0..<8 {
                    let a = Float(s) / 8 * .pi, b = Float(s + 1) / 8 * .pi
                    m.rod(from: [cos(a) * 0.17, 0.24 + sin(a) * 0.16, z], to: [cos(b) * 0.17, 0.24 + sin(b) * 0.16, z], radius: 0.009, segments: 5)
                }
                for x: Float in [-0.17, 0.17] { m.post(x, z, 0.24, radius: 0.009, swatch: .white) }
            }
            for k in 0..<17 {
                let t = Float(k) / 16
                let p: SIMD3<Float> = t < 0.25 ? [-0.17, t * 0.96, 0] : t > 0.75 ? [0.17, (1 - t) * 0.96, 0] : [-cos((t - 0.25) * 2 * .pi) * 0.17, 0.24 + sin((t - 0.25) * 2 * .pi) * 0.16, 0]
                m.paint(.leaf, rng.shade(1))
                m.sphere(0.042, at: xf(p), scale: [1, 1, 1.5], segments: 7, rings: 5)
                m.paint(k % 3 == 0 ? .red : k % 3 == 1 ? .pink : .white)
                for s: Float in [-1, 1] { m.sphere(0.021, at: xf(p + [rng.jitter(0.025), rng.jitter(0.025), s * 0.058]), segments: 7, rings: 5) }
            }
            for k in 0..<4 { m.steppingStone(at(0, -0.24 + Float(k) * 0.16), rng: &rng) }
            for x: Float in [-0.28, 0.28] { m.bush(at(x, 0.08), size: 0.06, rng: &rng, flowers: true) }
        case .fountain:
            m.plinth(0.3, height: 0.03)
            m.paint(.stoneWarm)
            m.lathe([[0.22, 0.03], [0.27, 0.03], [0.28, 0.1], [0.24, 0.1], [0.23, 0.05]], segments: 24)
            m.pool(0.24, y: 0.062)
            m.paint(.stoneWarm)
            m.lathe([[0, 0.05], [0.05, 0.05], [0.03, 0.12], [0.03, 0.2], [0.13, 0.24], [0.13, 0.255], [0, 0.245]], segments: 18)
            m.lathe([[0, 0.24], [0.022, 0.24], [0.018, 0.34], [0.065, 0.365], [0.065, 0.378], [0, 0.37]], segments: 14)
            m.pool(0.12, y: 0.245)
            m.paint(.shallows, 5)
            for k in 0..<8 {
                let a = Float(k) * .pi / 4, c = SIMD3<Float>(cos(a), 0, sin(a))
                m.rod(from: c * 0.13 + [0, 0.25, 0], to: c * 0.18 + [0, 0.18, 0], radius: 0.006, segments: 4)
                m.rod(from: c * 0.18 + [0, 0.18, 0], to: c * 0.2 + [0, 0.07, 0], radius: 0.006, segments: 4)
                m.rod(from: [0, 0.45, 0], to: c * 0.05 + [0, 0.38, 0], radius: 0.005, segments: 4)
            }
            m.sphere(0.018, at: xf(0, 0.45, 0), segments: 7, rings: 5)

        // MARK: Stables
        case .stable:
            m.slab(0.56, 0.32, height: 0.03)
            m.paint(.wood)
            m.box([0.52, 0.21, 0.26], at: xf(0, 0.13, 0), radius: 0.005)
            m.with(xf(0, 0, 0, yaw: .pi / 2)) { m in
                m.paint(.wood, 2)
                m.prism([[-0.13, 0], [0.13, 0], [0, 0.11]], depth: 0.5, at: xf(0, 0.23, 0))
                roof(&m, &rng, w: 0.26, d: 0.5, baseY: 0.225, rise: 0.13, swatch: .terracotta, rows: 4)
            }
            for k in 0..<3 {
                let x = -0.165 + Float(k) * 0.165
                m.paint(.ink)
                m.box([0.1, 0.16, 0.01], at: xf(x, 0.12, 0.129))
                m.paint(.red)
                m.box([0.1, 0.075, 0.012], at: xf(x, 0.075, 0.133), radius: 0.003)
                guard k != 1 else { continue }
                m.horse(xf(x, 0.02, 0.09), body: k == 0 ? .wood : .white, mane: k == 0 ? .ink : .thatch, size: 0.85, legs: false)
            }
            m.paint(.thatch)
            m.box([0.11, 0.06, 0.07], at: xf(at(0.3, 0.19) + [0, 0.03, 0], yaw: 0.4), radius: 0.008)
        case .paddock:
            let corners = [at(-0.32, -0.25), at(0.32, -0.25), at(0.32, 0.25), at(-0.32, 0.25)]
            for k in 0..<4 { m.fence(from: corners[k], to: corners[(k + 1) % 4], rng: &rng, swatch: .paper) }
            m.horse(xf(at(-0.1, -0.03), yaw: 0.9), body: .wood, mane: .ink, size: 1.15)
            m.horse(xf(at(0.13, 0.07), yaw: -0.7), body: .thatch, mane: .canvas, size: 0.8)
            for _ in 0..<7 { m.tuft(at(rng.jitter(0.26), rng.jitter(0.2)), rng: &rng) }
        case .jumpRing:
            m.paint(.sand)
            m.cylinder(0.34, height: 0.024, at: xf(0, -0.009, 0), segments: 24)
            for (x, z, yaw, a) in [(-0.13, -0.08, 0.3, IslandSwatch.red), (0.13, 0.03, -0.5, .seaBlue), (-0.07, 0.16, 0.1, .yellow)] as [(Float, Float, Float, IslandSwatch)] {
                m.with(xf(x, 0.01, z, yaw: yaw)) { m in
                    for s: Float in [-0.1, 0.1] { m.post(s, 0, 0.15, radius: 0.012, swatch: .paper) }
                    for (row, y) in ([0.055, 0.11] as [Float]).enumerated() {
                        for k in 0..<5 { m.paint((k + row) % 2 == 0 ? a : .paper); m.rod(from: [-0.1 + Float(k) * 0.04, y, 0], to: [-0.06 + Float(k) * 0.04, y, 0], radius: 0.009, segments: 6) }
                    }
                }
            }
            m.post(0.27, -0.2, 0.4, radius: 0.007, swatch: .paper)
            markers.append(marker("flag", [0.27, 0.4, -0.2]))
        case .waterPump:
            m.plinth(0.23, height: 0.03)
            m.paint(.iron)
            m.cylinder(0.03, height: 0.2, at: xf(-0.09, 0.03, 0), segments: 10)
            m.sphere(0.036, at: xf(-0.09, 0.235, 0), segments: 9, rings: 6)
            m.rod(from: [-0.09, 0.17, 0], to: [-0.01, 0.15, 0], radius: 0.014, segments: 6)
            m.rod(from: [-0.09, 0.26, 0], to: [-0.2, 0.17, 0], radius: 0.008, segments: 5)
            m.paint(.wood)
            m.box([0.24, 0.08, 0.13], at: xf(0.09, 0.07, 0), radius: 0.008)
            m.paint(.shallows, 4)
            m.box([0.21, 0.01, 0.1], at: xf(0.09, 0.109, 0))
            m.paint(.silver)
            m.cylinder(0.026, 0.033, height: 0.05, at: xf(at(-0.13, 0.26)), segments: 10)
            m.horse(xf(at(0.27, 0.17), yaw: -2.3), body: .stoneDark, mane: .ink)

        // MARK: Arts quarter
        case .openStage:
            m.slab(0.56, 0.24, height: 0.08, swatch: .wood)
            m.paint(.red)
            for k in 0..<9 { m.cylinder(0.034, height: 0.3, at: xf(-0.24 + Float(k) * 0.06, 0.08, -0.08), segments: 8) }
            for x: Float in [-0.27, 0.27] { m.post(x, 0.02, 0.4, radius: 0.017, swatch: .brass) }
            m.paint(.red, 2)
            for k in 0..<6 { m.sphere(0.055, at: xf(-0.23 + Float(k) * 0.092, 0.4, 0.02), scale: [1, 0.8, 0.5], segments: 9, rings: 6) }
            m.paint(.brass)
            m.rod(from: [-0.29, 0.43, 0.02], to: [0.29, 0.43, 0.02], radius: 0.014, segments: 6)
            m.glow()
            for k in 0..<6 { m.sphere(0.015, at: xf(-0.2 + Float(k) * 0.08, 0.095, 0.105), segments: 6, rings: 4) }
            for row in 0..<2 { for k in 0..<3 {
                m.paint(.woodLight)
                let p = at(-0.17 + Float(k) * 0.17, 0.2 + Float(row) * 0.09)
                m.box([0.13, 0.025, 0.035], at: xf(p + [0, 0.035, 0]), radius: 0.004)
            } }
        case .paintersStudio:
            m.slab(0.36, 0.32, height: 0.03)
            house(&m, w: 0.32, d: 0.26, h: 0.24, y0: 0.03, rise: 0.17, wall: .canvas, shade: 3)
            roof(&m, &rng, w: 0.32, d: 0.26, baseY: 0.26, rise: 0.19, swatch: .shirt5, rows: 4)
            door(&m, at: xf(-0.08, 0.03, 0.136), swatch: .orange)
            window(&m, &rng, at: xf(0.07, 0.15, 0.135), w: 0.11, h: 0.13, trim: .woodDark)
            for (k, color) in [IslandSwatch.red, .yellow, .seaBlue, .leaf, .pink].enumerated() { m.paint(color); m.sphere(0.028, at: xf(0.163, 0.08 + Float(k % 3) * 0.07, -0.08 + Float(k) * 0.04), scale: [0.15, 1, 1], segments: 9, rings: 5) }
            let e = at(0.21, 0.23)
            m.paint(.woodDark)
            for (dx, dz) in [(-0.05, 0.02), (0.05, 0.02), (0, -0.07)] as [(Float, Float)] { m.rod(from: e + [dx, 0, dz], to: e + [0, 0.24, 0], radius: 0.006, segments: 4) }
            m.with(xf(e + [0, 0.15, 0.022], pitch: -0.12)) { m in
                m.paint(.white); m.box([0.13, 0.1, 0.008])
                m.paint(.seaBlue); m.box([0.115, 0.04, 0.004], at: xf(0, -0.02, 0.005))
                m.paint(.yellow); m.sphere(0.015, at: xf(0.025, 0.02, 0.005), scale: [1, 1, 0.2], segments: 8, rings: 4)
            }
        case .sculptureGarden:
            for (x, z) in [(-0.2, -0.08), (0.19, -0.1), (0, 0.16)] as [(Float, Float)] {
                m.paint(.stone)
                m.box([0.13, 0.09, 0.13], at: xf(at(x, z) + [0, 0.025, 0]), radius: 0.006)
            }
            m.paint(.red)
            m.torus(0.075, 0.018, at: xf(at(-0.2, -0.08) + [0, 0.16, 0], pitch: .pi / 2), segments: 20, sides: 7)
            m.paint(.seaBlue)
            for k in 0..<4 { m.box([0.085 - Float(k) * 0.014, 0.055, 0.085 - Float(k) * 0.014], at: xf(at(0.19, -0.1) + [0, 0.097 + Float(k) * 0.055, 0], yaw: Float(k) * 0.4), radius: 0.004) }
            m.paint(.yellow)
            m.lathe([[0, 0], [0.04, 0], [0.018, 0.06], [0.045, 0.12], [0.012, 0.19], [0, 0.2]], segments: 14, at: xf(at(0, 0.16) + [0, 0.07, 0]))
            m.bush(at(-0.05, -0.22), size: 0.07, rng: &rng, flowers: true)
            m.bench(at(0.26, 0.16), yaw: -0.7)
        case .lanternWalk:
            for k in 0..<6 { m.steppingStone(at(-0.3 + Float(k) * 0.12, sin(Float(k)) * 0.04), rng: &rng) }
            for z: Float in [-0.17, 0.17] { for x: Float in [-0.3, 0, 0.3] { let p = at(x, z); m.post(x, z, 0.36 - p.y, radius: 0.01, y: p.y) } }
            for z: Float in [-0.17, 0.17] { for s: Float in [-1, 1] {
                for k in 0..<4 {
                    let a = Float(k) / 4, b = Float(k + 1) / 4
                    func sag(_ t: Float) -> SIMD3<Float> { [s * 0.3 * t, 0.35 - sin(t * .pi) * 0.06, z] }
                    m.paint(.ink)
                    m.rod(from: sag(a), to: sag(b), radius: 0.003, segments: 3)
                    let p = sag((a + b) / 2)
                    if k % 2 == 0 { m.glow() } else { m.paint(k == 1 ? .red : .orange) }
                    m.sphere(0.028, at: xf(p - [0, 0.035, 0]), scale: [1, 1.2, 1], segments: 9, rings: 6)
                }
            } }
        }
        return finish(m, markers, name: "feature")
    }
}
