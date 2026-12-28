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

    // MARK: Oversized things that say what a place is

    mutating func apple(_ p: SIMD3<Float>, radius r: Float) {
        paint(.red, 3)
        lathe([[0, -0.72 * r], [0.3 * r, -0.86 * r], [0.72 * r, -0.6 * r], [r, 0.05 * r], [0.9 * r, 0.55 * r], [0.5 * r, 0.82 * r], [0.2 * r, 0.74 * r], [0, 0.58 * r]], segments: 16, at: xf(p))
        paint(.woodDark)
        rod(from: p + [0, r * 0.55, 0], to: p + [r * 0.14, r * 1.25, 0], radius: r * 0.09, segments: 6)
        paint(.leafLight, 3)
        sphere(r * 0.36, at: xf(p + [r * 0.46, r * 1.1, 0], roll: 0.35), scale: [1.25, 0.24, 0.7], segments: 9, rings: 5)
    }

    mutating func grapes(_ top: SIMD3<Float>, grain r: Float) {
        for (row, count) in [6, 6, 5, 3, 1].enumerated() {
            let ring: Float = [1.75, 1.75, 1.35, 0.95, 0][row] * r
            for k in 0..<count {
                let a = Float(k) / Float(count) * 2 * .pi + Float(row) * 0.5
                paint(.shirt5, 2 + (k + row) % 2)
                sphere(r, at: xf(top + [cos(a) * ring, -Float(row) * r * 1.5 - r, sin(a) * ring]), segments: 9, rings: 6)
            }
        }
        paint(.leafLight, 3)
        for a: Float in [0.4, 2.4, 4.6] { sphere(r * 1.5, at: xf(top + [cos(a) * r * 1.4, r * 0.3, sin(a) * r * 1.4], yaw: -a), scale: [1.1, 0.25, 0.8], segments: 8, rings: 4) }
    }

    /// A ball of yarn, wound three ways.
    mutating func yarn(_ p: SIMD3<Float>, radius r: Float, swatch: IslandSwatch, needles: Bool = false) {
        paint(swatch, 3)
        sphere(r, at: xf(p), segments: 14, rings: 9)
        paint(swatch, 1)
        for (yaw, pitch) in [(0.3, 1.1), (1.4, 0.7), (2.4, 1.35), (0.9, 0.25)] as [(Float, Float)] { torus(r * 0.97, r * 0.07, at: xf(p, yaw: yaw, pitch: pitch), segments: 18, sides: 4) }
        guard needles else { return }
        for s: Float in [-1, 1] {
            paint(.woodLight, 5)
            rod(from: p + [-s * r * 0.7, -r * 0.4, 0], to: p + [s * r * 1.25, r * 1.75, r * 0.15], radius: r * 0.09, segments: 6)
            paint(.yellow, 4)
            sphere(r * 0.18, at: xf(p + [s * r * 1.25, r * 1.75, r * 0.15]), segments: 7, rings: 5)
        }
    }

    /// Sitting down, facing +z.
    mutating func teddy(_ at: float4x4) {
        with(at) { m in
            m.paint(.woodLight, 1)
            m.sphere(0.062, at: xf(0, 0.062, 0), scale: [1, 1.08, 0.9], segments: 12, rings: 8)
            m.sphere(0.052, at: xf(0, 0.162, 0.006), segments: 12, rings: 8)
            for s: Float in [-1, 1] {
                m.sphere(0.021, at: xf(s * 0.041, 0.203, 0), segments: 9, rings: 6)
                m.sphere(0.026, at: xf(s * 0.045, 0.026, 0.055), scale: [0.95, 0.95, 1.5], segments: 9, rings: 6)
                m.sphere(0.022, at: xf(s * 0.064, 0.085, 0.022, roll: s * 0.7), scale: [0.85, 1.7, 0.85], segments: 9, rings: 6)
            }
            m.paint(.canvas, 3)
            m.sphere(0.042, at: xf(0, 0.062, 0.026), scale: [1, 1.05, 0.8], segments: 11, rings: 7)
            m.sphere(0.024, at: xf(0, 0.15, 0.048), scale: [1.1, 0.85, 0.8], segments: 9, rings: 6)
            for s: Float in [-1, 1] { m.sphere(0.018, at: xf(s * 0.045, 0.026, 0.089), scale: [1, 1, 0.4], segments: 8, rings: 5) }
            m.paint(.ink)
            m.sphere(0.009, at: xf(0, 0.158, 0.067), segments: 6, rings: 4)
            for s: Float in [-1, 1] { m.sphere(0.0075, at: xf(s * 0.02, 0.176, 0.05), segments: 6, rings: 4) }
            m.paint(.red, 3)
            for s: Float in [-1, 1] { m.sphere(0.018, at: xf(s * 0.017, 0.114, 0.052), scale: [1.1, 0.75, 0.5], segments: 7, rings: 5) }
        }
    }

    /// A bath duck, facing +z.
    mutating func duck(_ at: float4x4) {
        with(at) { m in
            m.paint(.yellow, 4)
            m.sphere(0.042, at: xf(0, 0.02, 0), scale: [0.95, 0.8, 1.3], segments: 12, rings: 7)
            m.sphere(0.031, at: xf(0, 0.072, 0.028), segments: 11, rings: 7)
            m.rod(from: [0, 0.025, -0.04], to: [0, 0.056, -0.066], radius: 0.02, topRadius: 0.004, segments: 7)
            m.paint(.orange, 3)
            m.sphere(0.014, at: xf(0, 0.068, 0.062), scale: [1.1, 0.5, 1.2], segments: 7, rings: 5)
            m.paint(.ink)
            for s: Float in [-1, 1] { m.sphere(0.0055, at: xf(s * 0.017, 0.082, 0.052), segments: 5, rings: 4) }
        }
    }

    /// A flat star facing +z.
    mutating func star(_ at: float4x4, radius r: Float) {
        with(at) { m in
            func point(_ k: Int) -> SIMD3<Float> {
                let a = Float(k) * .pi / 5 + .pi / 2, d = k % 2 == 0 ? r : r * 0.45
                return [cos(a) * d, sin(a) * d, 0]
            }
            for k in 0..<10 {
                m.flatTriangle([0, 0, r * 0.22], point(k), point(k + 1), facing: [0, 0, 1])
                m.flatTriangle([0, 0, -r * 0.22], point(k), point(k + 1), facing: [0, 0, -1])
            }
        }
    }

    mutating func lobster(_ at: float4x4) {
        with(at) { m in
            m.paint(.red, 3)
            m.sphere(0.042, at: xf(0, 0.034, 0.02), scale: [0.95, 0.75, 1.5], segments: 11, rings: 7)
            for k in 0..<4 { m.sphere(0.034 - Float(k) * 0.004, at: xf(0, 0.03, -0.045 - Float(k) * 0.03), scale: [1, 0.7, 0.75], segments: 10, rings: 6) }
            for a: Float in [-0.6, 0, 0.6] { m.sphere(0.025, at: xf(sin(a) * 0.032, 0.02, -0.165 - cos(a) * 0.012, yaw: a), scale: [0.7, 0.3, 1.3], segments: 7, rings: 4) }
            for s: Float in [-1, 1] {
                m.rod(from: [s * 0.026, 0.034, 0.055], to: [s * 0.085, 0.036, 0.095], radius: 0.013, segments: 6)
                m.sphere(0.033, at: xf(s * 0.092, 0.038, 0.14, yaw: -s * 0.2), scale: [0.75, 0.55, 1.5], segments: 10, rings: 6)
                m.sphere(0.017, at: xf(s * 0.062, 0.038, 0.142, yaw: s * 0.3), scale: [0.6, 0.6, 1.6], segments: 8, rings: 5)
                for k in 0..<3 { m.rod(from: [s * 0.03, 0.03, 0.03 - Float(k) * 0.03], to: [s * 0.08, 0.002, 0.03 - Float(k) * 0.038], radius: 0.006, segments: 4) }
                m.rod(from: [s * 0.012, 0.05, 0.07], to: [s * 0.045, 0.11, 0.15], radius: 0.003, segments: 3)
            }
            m.paint(.ink)
            for s: Float in [-1, 1] { m.sphere(0.009, at: xf(s * 0.017, 0.062, 0.066), segments: 6, rings: 4) }
        }
    }

    /// A theater mask facing +z.
    mutating func mask(_ at: float4x4, swatch: IslandSwatch, happy: Bool) {
        with(at) { m in
            m.paint(swatch, 4)
            m.sphere(0.085, scale: [0.88, 1.08, 0.36], segments: 16, rings: 9)
            m.paint(.ink)
            for s: Float in [-1, 1] { m.sphere(0.017, at: xf(s * 0.03, 0.025, 0.026, roll: s * (happy ? -0.35 : 0.35)), scale: [1.15, 0.75, 0.6], segments: 8, rings: 5) }
            for k in 0..<6 {
                func lip(_ i: Int) -> SIMD3<Float> {
                    let x = -0.04 + Float(i) * 0.08 / 6, bend = x * x * 17
                    return [x, happy ? -0.05 + bend : -0.026 - bend, 0.0265]
                }
                m.rod(from: lip(k), to: lip(k + 1), radius: 0.0085, segments: 5)
            }
        }
    }

    /// A white stone figure holding a torch up, on whatever plinth it's given.
    mutating func statue(_ at: float4x4) {
        with(at) { m in
            m.paint(.white, 4)
            m.lathe([[0, 0], [0.055, 0], [0.05, 0.03], [0.034, 0.1], [0.03, 0.13], [0.04, 0.17], [0.036, 0.19], [0.012, 0.2], [0.012, 0.215], [0, 0.215]], segments: 14)
            m.paint(.white, 2)
            for k in 0..<7 { let a = Float(k) * 0.9; m.rod(from: [cos(a) * 0.053, 0.004, sin(a) * 0.053], to: [cos(a) * 0.033, 0.11, sin(a) * 0.033], radius: 0.005, segments: 4) }
            m.paint(.white, 4)
            m.sphere(0.024, at: xf(0, 0.236, 0), scale: [0.9, 1.1, 1], segments: 11, rings: 7)
            m.rod(from: [0.034, 0.18, 0], to: [0.075, 0.225, 0.01], radius: 0.012, segments: 7)
            m.rod(from: [0.075, 0.222, 0.01], to: [0.07, 0.295, 0.012], radius: 0.011, topRadius: 0.009, segments: 7)
            m.sphere(0.019, at: xf(0.07, 0.31, 0.012), scale: [1, 1.35, 1], segments: 8, rings: 6)
            m.rod(from: [-0.036, 0.18, 0], to: [-0.066, 0.12, 0.012], radius: 0.012, segments: 7)
            m.rod(from: [-0.066, 0.122, 0.012], to: [-0.025, 0.1, 0.038], radius: 0.01, segments: 7)
        }
    }
}

/// The buildings that belong to one place each. Each has one oversized thing that says what it is, big enough to
/// read at the size it has on the island. Check changes with the pictures shrunk to 50 pixels and no names.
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
            m.slab(0.46, 0.36, height: 0.02, swatch: .stoneWarm)
            for x: Float in [-0.15, 0.07] { m.post(x, 0, 0.4, radius: 0.02) }
            m.paint(.wood)
            m.box([0.3, 0.055, 0.07], at: xf(-0.04, 0.4, 0), radius: 0.008)
            m.paint(.woodLight)
            m.cylinder(0.1, height: 0.15, at: xf(-0.04, 0.05, 0), segments: 14)
            m.paint(.iron)
            for y: Float in [0.08, 0.17] { m.torus(0.101, 0.007, at: xf(-0.04, y, 0), segments: 16, sides: 4) }
            m.cylinder(0.014, height: 0.2, at: xf(-0.04, 0.2, 0), segments: 6)
            m.paint(.red)
            for k in 0..<9 { m.sphere(0.024, at: xf(-0.04 + cos(Float(k) * 2.4) * 0.06, 0.21, sin(Float(k) * 2.4) * 0.06), segments: 6, rings: 4) }
            m.apple([-0.04, 0.52, 0], radius: 0.105)
            for k in 0..<2 { m.barrel(at(0.19, -0.08 + Float(k) * 0.15), size: 1.35, rng: &rng) }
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
            // Square bales, tied and stacked, with a fork left in the top one.
            for (x, y, yaw) in [(-0.11, 0.195, 0.05), (0.11, 0.195, -0.04), (0, 0.305, 0.12)] as [(Float, Float, Float)] {
                m.with(xf(x, y, 0, yaw: yaw)) { m in
                    m.paint(.thatch, 4)
                    m.box([0.205, 0.11, 0.2], radius: 0.012)
                    m.paint(.thatch, 2)
                    for k in 0..<4 { m.box([0.19, 0.004, 0.204], at: xf(0, -0.036 + Float(k) * 0.024, 0)) }
                    m.paint(.red, 2)
                    for s: Float in [-0.05, 0.05] { m.box([0.009, 0.114, 0.206], at: xf(s, 0, 0)) }
                }
            }
            m.paint(.woodDark)
            m.rod(from: [0.22, 0.11, 0], to: [0.38, 0.03, 0], radius: 0.01, segments: 5)
            m.with(xf(0.03, 0.34, 0.02, roll: 0.35)) { m in
                m.paint(.wood)
                m.rod(from: [0, 0.05, 0], to: [0, 0.32, 0], radius: 0.01, segments: 5)
                m.paint(.iron)
                m.rod(from: [-0.035, 0.05, 0], to: [0.035, 0.05, 0], radius: 0.007, segments: 4)
                for x: Float in [-0.035, 0, 0.035] { m.rod(from: [x, 0.05, 0], to: [x, -0.02, 0], radius: 0.006, segments: 4) }
            }

        // MARK: Craft lane
        case .smithy:
            m.slab(0.48, 0.46, height: 0.02, swatch: .stoneDark)
            m.with(xf(0, 0.01, -0.11)) { m in shed(&m, &rng, w: 0.38, d: 0.2, roof: .slateDark) }
            m.paint(.stoneDark)
            m.box([0.14, 0.2, 0.12], at: xf(-0.1, 0.11, -0.12), radius: 0.01)
            m.glow()
            m.box([0.1, 0.09, 0.02], at: xf(-0.1, 0.12, -0.055))
            markers.append(chimney(&m, at: [-0.1, 0.2, -0.15], height: 0.32, swatch: .stoneDark))
            // The anvil, as big as the forge, with a blade still glowing on it.
            m.with(xf(0.03, 0.02, 0.12)) { m in
                m.paint(.wood)
                m.cylinder(0.095, 0.088, height: 0.075, segments: 12)
                m.paint(.slateDark, 1)
                m.box([0.15, 0.035, 0.1], at: xf(0, 0.092, 0), radius: 0.008)
                m.box([0.08, 0.05, 0.065], at: xf(0, 0.13, 0), radius: 0.008)
                m.paint(.slateDark, 4)
                m.box([0.2, 0.055, 0.1], at: xf(-0.01, 0.18, 0), radius: 0.01)
                m.cylinder(0.045, 0.004, height: 0.13, at: xf(0.085, 0.186, 0, roll: -.pi / 2), segments: 10)
                m.glow()
                m.box([0.24, 0.012, 0.028], at: xf(-0.05, 0.214, 0.022, yaw: 0.25), radius: 0.003)
                m.paint(.woodLight, 2)
                m.rod(from: [0.03, 0.225, -0.02], to: [0.13, 0.42, -0.05], radius: 0.013, segments: 7)
                m.paint(.silver, 1)
                m.box([0.15, 0.075, 0.075], at: xf(0.02, 0.25, -0.018, roll: -0.46), radius: 0.01)
            }
        case .kiln:
            m.slab(0.5, 0.44, height: 0.02, swatch: .stoneWarm)
            m.with(xf(-0.06, 0, -0.04)) { m in
                m.lathe([[0, 0.02], [0.17, 0.02], [0.175, 0.13], [0.13, 0.27], [0.065, 0.38], [0.055, 0.47], [0.065, 0.48], [0, 0.48]], segments: 16, paints: { IslandPaint(.terracotta, $0 % 2 == 0 ? 2 : 3) })
                m.paint(.stoneDark)
                m.box([0.13, 0.15, 0.03], at: xf(0, 0.09, 0.165), radius: 0.01)
                m.glow()
                m.box([0.085, 0.105, 0.02], at: xf(0, 0.08, 0.178), radius: 0.006)
            }
            markers.append(marker("smoke", [-0.06, 0.5, -0.04]))
            for (x, z, size, color) in [(0.17, 0.1, 2.5, IslandSwatch.seaBlue), (0.18, -0.09, 2.0, .yellow), (0.04, 0.18, 1.6, .paper)] as [(Float, Float, Float, IslandSwatch)] {
                m.lathe([[0, 0], [0.018, 0], [0.032, 0.026], [0.014, 0.054], [0.023, 0.066], [0.012, 0.062], [0, 0.05]], segments: 14, at: xf(x, 0.02, z, scale: SIMD3(repeating: size)), paints: { IslandPaint($0 == 2 ? .red : color, 3) })
            }
        case .loom:
            // One standing loom, taller than a house, with the cloth half done.
            m.slab(0.52, 0.4, height: 0.02, swatch: .wood)
            for x: Float in [-0.2, 0.2] {
                m.paint(.woodDark, 1)
                m.box([0.04, 0.5, 0.045], at: xf(x, 0.26, -0.05), radius: 0.006)
                m.box([0.045, 0.03, 0.22], at: xf(x, 0.035, -0.02), radius: 0.006)
            }
            m.paint(.woodDark, 2)
            m.cylinder(0.026, height: 0.5, at: xf(-0.25, 0.48, -0.05, roll: -.pi / 2), segments: 9)
            m.cylinder(0.024, height: 0.44, at: xf(-0.22, 0.1, -0.05, roll: -.pi / 2), segments: 9)
            m.paint(.canvas, 4)
            for k in 0..<13 { m.box([0.006, 0.18, 0.006], at: xf(-0.162 + Float(k) * 0.027, 0.4, -0.05)) }
            for (k, color) in [IslandSwatch.red, .yellow, .seaBlue, .canvas, .pink, .seafoam, .red].enumerated() {
                m.paint(color, 3)
                m.box([0.34, 0.032, 0.016], at: xf(0, 0.125 + Float(k) * 0.032, -0.05), radius: 0.003)
            }
            m.paint(.woodLight, 4)
            m.box([0.46, 0.028, 0.03], at: xf(0, 0.36, -0.03), radius: 0.005)
            m.yarn([-0.12, 0.09, 0.12], radius: 0.075, swatch: .red, needles: true)
            m.yarn([0.04, 0.07, 0.15], radius: 0.052, swatch: .seaBlue)
            m.yarn([0.15, 0.075, 0.12], radius: 0.058, swatch: .yellow)
        case .toyShop:
            m.slab(0.48, 0.46, height: 0.03)
            m.with(xf(-0.04, 0, -0.07)) { m in
                house(&m, w: 0.34, d: 0.26, h: 0.24, y0: 0.03, rise: 0.16, wall: .yellow, shade: 4)
                roof(&m, &rng, w: 0.34, d: 0.26, baseY: 0.26, rise: 0.18, swatch: .red, rows: 4)
                door(&m, at: xf(-0.08, 0.03, 0.136), swatch: .seaBlue)
                window(&m, &rng, at: xf(0.07, 0.13, 0.135), w: 0.11, h: 0.1, trim: .red)
                m.awning(w: 0.34, d: 0.1, y: 0.24, z: 0.17, a: .seaBlue)
            }
            m.teddy(xf(0.15, 0.03, 0.12, yaw: 0.35, scale: SIMD3(repeating: 1.25)))
            for (x, y, z, yaw, color) in [(-0.17, 0.03, 0.16, 0.2, IslandSwatch.red), (-0.08, 0.03, 0.17, -0.15, .seaBlue), (-0.125, 0.105, 0.165, 0.5, .yellow)] as [(Float, Float, Float, Float, IslandSwatch)] {
                m.with(xf(x, y + 0.037, z, yaw: yaw)) { m in
                    m.paint(color, 3)
                    m.box([0.075, 0.075, 0.075], radius: 0.008)
                    m.paint(.paper)
                    m.box([0.045, 0.045, 0.003], at: xf(0, 0, 0.038), radius: 0.001)
                    m.box([0.003, 0.045, 0.045], at: xf(0.038, 0, 0), radius: 0.001)
                }
            }

        // MARK: Schoolyard
        case .schoolhouse:
            m.slab(0.5, 0.46, height: 0.03)
            m.with(xf(0, 0, -0.07)) { m in
                house(&m, w: 0.4, d: 0.26, h: 0.23, y0: 0.03, rise: 0.14, wall: .paper, shade: 3)
                roof(&m, &rng, w: 0.4, d: 0.26, baseY: 0.25, rise: 0.16, swatch: .shirt4, rows: 4)
                // An open belfry, so the bell shows.
                m.paint(.paper)
                m.box([0.15, 0.06, 0.13], at: xf(0, 0.42, 0.03), radius: 0.005)
                for x: Float in [-0.06, 0.06] { for z: Float in [-0.05, 0.05] { m.box([0.018, 0.14, 0.018], at: xf(x, 0.51, 0.03 + z)) } }
                m.paint(.brass, 4)
                m.lathe([[0, 0], [0.047, 0], [0.032, 0.03], [0.026, 0.07], [0, 0.085]], segments: 12, at: xf(0, 0.465, 0.03))
                m.paint(.shirt4)
                m.cylinder(0.125, 0, height: 0.12, at: xf(0, 0.58, 0.03, yaw: .pi / 4), segments: 4)
                door(&m, at: xf(-0.11, 0.03, 0.136), w: 0.09, h: 0.15, swatch: .red)
                window(&m, &rng, at: xf(0.03, 0.15, 0.135), w: 0.075, h: 0.09)
            }
            // A blackboard with the day's letters, and a pencil as tall as the wall.
            m.with(xf(0.05, 0.03, 0.16, yaw: 0.1)) { m in
                m.paint(.woodDark)
                for x: Float in [-0.09, 0.09] { m.rod(from: [x, 0, 0.02], to: [x * 0.8, 0.2, -0.02], radius: 0.008, segments: 5) }
                m.with(xf(0, 0.12, 0.012, pitch: -0.18)) { m in
                    m.paint(.woodLight, 3)
                    m.box([0.24, 0.15, 0.012], radius: 0.004)
                    m.paint(.pine, 0)
                    m.box([0.212, 0.122, 0.006], at: xf(0, 0, 0.006))
                    m.paint(.white, 5)
                    let strokes: [(Float, Float, Float, Float)] = [
                        (-0.09, -0.035, -0.066, 0.035), (-0.042, -0.035, -0.066, 0.035), (-0.08, -0.01, -0.052, -0.01),
                        (-0.018, -0.035, -0.018, 0.035), (-0.018, 0.035, 0.016, 0.02), (0.016, 0.02, -0.018, 0), (-0.018, 0, 0.02, -0.018), (0.02, -0.018, -0.018, -0.035),
                        (0.085, 0.028, 0.06, 0.035), (0.06, 0.035, 0.045, 0), (0.045, 0, 0.06, -0.035), (0.06, -0.035, 0.085, -0.028),
                    ]
                    for (x0, y0, x1, y1) in strokes { m.rod(from: [x0, y0, 0.011], to: [x1, y1, 0.011], radius: 0.0055, segments: 4) }
                }
            }
            m.with(xf(0.215, 0.03, 0.08, roll: -0.06)) { m in
                m.paint(.pink, 3)
                m.cylinder(0.034, height: 0.035, segments: 6)
                m.paint(.silver)
                m.cylinder(0.036, height: 0.025, at: xf(0, 0.035, 0), segments: 6)
                m.paint(.yellow, 3)
                m.cylinder(0.034, height: 0.26, at: xf(0, 0.06, 0), segments: 6)
                m.paint(.skin1, 4)
                m.cylinder(0.034, 0.012, height: 0.05, at: xf(0, 0.32, 0), segments: 6)
                m.paint(.ink)
                m.cylinder(0.012, 0, height: 0.02, at: xf(0, 0.37, 0), segments: 6)
            }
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
            // Three great books make the walls, and one lies open for a roof.
            m.slab(0.46, 0.42, height: 0.025)
            for (k, color) in [IslandSwatch.red, .seaBlue, .shirt4].enumerated() {
                m.with(xf(0, 0.025 + Float(k) * 0.105, -0.02, yaw: [0, 0.07, -0.05][k])) { m in
                    let w: Float = 0.4 - Float(k) * 0.02, d: Float = 0.3 - Float(k) * 0.01
                    m.paint(color, 3)
                    for y: Float in [0.008, 0.096] { m.box([w, 0.016, d], at: xf(0, y, 0), radius: 0.004) }
                    m.box([w, 0.1, 0.02], at: xf(0, 0.052, d / 2 - 0.006), radius: 0.008)
                    m.paint(.canvas, 4)
                    m.box([w - 0.03, 0.076, d - 0.03], at: xf(0, 0.052, -0.004))
                    m.paint(.brass, 4)
                    for x: Float in [-0.15, -0.13, 0.13, 0.15] { m.box([0.008, 0.09, 0.004], at: xf(x, 0.052, d / 2 + 0.005)) }
                }
            }
            door(&m, at: xf(0, 0.025, 0.146), w: 0.1, h: 0.17, swatch: .woodDark)
            m.with(xf(0, 0.375, -0.02, pitch: 0.42)) { m in
                for s: Float in [-1, 1] {
                    m.with(xf(s * 0.118, 0.028, 0, roll: s * 0.2)) { m in
                        m.paint(.terracotta, 2)
                        m.box([0.25, 0.014, 0.33], at: xf(0, -0.018, 0), radius: 0.004)
                        m.paint(.white, 5)
                        m.box([0.23, 0.03, 0.3], at: xf(0, 0.004, 0), radius: 0.006)
                        m.paint(.stoneDark)
                        for k in 0..<5 { m.box([k == 4 ? 0.1 : 0.17, 0.004, 0.012], at: xf(k == 4 ? -0.035 : 0, 0.02, -0.1 + Float(k) * 0.05)) }
                    }
                }
                m.paint(.red, 3)
                m.box([0.026, 0.004, 0.2], at: xf(0.004, 0.034, 0.11), radius: 0.001)
            }

        // MARK: Hot springs
        case .hotPool:
            m.pool(0.2, y: 0.02, scale: [1.25, 1, 0.95])
            for k in 0..<13 {
                let a = Float(k) / 13 * 2 * .pi
                m.rock(at(cos(a) * 0.27, sin(a) * 0.21) - [0, 0.02, 0], size: rng.range(0.05, 0.085), rng: &rng, swatch: k % 3 == 0 ? .stoneWarm : .stoneDark)
            }
            // Two people in up to their necks, towels on their heads.
            for (x, z, skin, hair, yaw) in [(-0.09, 0.03, IslandSwatch.skin1, IslandSwatch.woodDark, 0.3), (0.09, 0.0, .skin3, .ink, -0.4)] as [(Float, Float, IslandSwatch, IslandSwatch, Float)] {
                m.with(xf(x, 0.03, z, yaw: yaw, scale: SIMD3(repeating: 1.5))) { m in
                    m.paint(skin)
                    m.sphere(0.042, at: xf(0, 0, 0), scale: [1.15, 0.55, 0.8], segments: 11, rings: 6)
                    m.sphere(0.034, at: xf(0, 0.047, 0), segments: 12, rings: 8)
                    m.paint(hair)
                    m.sphere(0.035, at: xf(0, 0.056, -0.007), scale: [1.02, 0.9, 1], segments: 11, rings: 7)
                    m.paint(.white, 5)
                    m.box([0.046, 0.016, 0.034], at: xf(0, 0.092, 0), radius: 0.005)
                    m.paint(.ink)
                    for s: Float in [-1, 1] { m.sphere(0.0045, at: xf(s * 0.012, 0.048, 0.033), segments: 5, rings: 3) }
                }
            }
            // The bath sign: three curls of steam over a red bowl.
            m.post(0, -0.23, 0.34, radius: 0.014)
            m.with(xf(0, 0.38, -0.215)) { m in
                m.paint(.woodDark)
                m.box([0.28, 0.24, 0.02], at: xf(0, 0, -0.006), radius: 0.012)
                m.paint(.canvas, 5)
                m.box([0.25, 0.21, 0.02], radius: 0.01)
                m.paint(.red, 3)
                for k in 0..<3 {
                    let x = Float(k - 1) * 0.055
                    for j in 0..<5 {
                        let y0 = -0.035 + Float(j) * 0.022, y1 = y0 + 0.022
                        m.rod(from: [x + 0.01 * sin(y0 * 55), y0, 0.012], to: [x + 0.01 * sin(y1 * 55), y1, 0.012], radius: 0.0095, segments: 5)
                    }
                }
                for j in 0..<8 {
                    let a = Float.pi + Float(j) / 8 * .pi, b = Float.pi + Float(j + 1) / 8 * .pi
                    m.rod(from: [cos(a) * 0.092, -0.015 + sin(a) * 0.066, 0.012], to: [cos(b) * 0.092, -0.015 + sin(b) * 0.066, 0.012], radius: 0.0095, segments: 5)
                }
            }
            for x: Float in [-0.17, 0.0, 0.17] { markers.append(marker("smoke", [x, 0.05, 0.05])) }
        case .bathhouse:
            m.slab(0.52, 0.5, height: 0.04, swatch: .stoneDark)
            m.with(xf(0, -0.01, -0.13)) { m in
                m.paint(.paper)
                m.box([0.4, 0.18, 0.17], at: xf(0, 0.14, 0), radius: 0.005)
                m.paint(.woodDark)
                for k in 0..<6 { m.box([0.012, 0.18, 0.012], at: xf(-0.19 + Float(k) * 0.076, 0.14, 0.087)) }
                m.glow()
                for k in 0..<5 { m.box([0.05, 0.09, 0.006], at: xf(-0.152 + Float(k) * 0.076, 0.15, 0.087)) }
                m.with(xf(0, 0, 0, yaw: .pi / 2)) { m in roof(&m, &rng, w: 0.21, d: 0.42, baseY: 0.22, rise: 0.11, swatch: .slateDark, rows: 4, overhang: 0.05) }
            }
            // The tub everyone comes for, and its duck.
            m.with(xf(0, 0.04, 0.085)) { m in
                m.paint(.woodLight, 2)
                m.lathe([[0, 0], [0.145, 0], [0.165, 0.13], [0.145, 0.13], [0.14, 0.1], [0, 0.1]], segments: 22)
                m.paint(.woodDark)
                for k in 0..<22 where k % 2 == 0 { let a = Float(k) / 22 * 2 * .pi; m.rod(from: [cos(a) * 0.146, 0.002, sin(a) * 0.146], to: [cos(a) * 0.166, 0.128, sin(a) * 0.166], radius: 0.003, segments: 3) }
                m.paint(.brass)
                for (y, r) in [(0.03, 0.151), (0.1, 0.162)] as [(Float, Float)] { m.torus(r, 0.007, at: xf(0, y, 0), segments: 24, sides: 4) }
                m.pool(0.146, y: 0.108)
                m.paint(.white, 5)
                for (x, z, r) in [(-0.1, 0.03, 0.036), (-0.07, 0.075, 0.03), (-0.115, -0.02, 0.026), (0.09, -0.07, 0.034), (0.05, -0.1, 0.028), (-0.05, 0.02, 0.022)] as [(Float, Float, Float)] { m.sphere(r, at: xf(x, 0.122, z), segments: 9, rings: 6) }
                m.duck(xf(0.035, 0.125, 0.03, yaw: 0.5, scale: SIMD3(repeating: 1.35)))
            }
            for x: Float in [-0.09, 0.1] { markers.append(marker("smoke", [x, 0.2, 0.06])) }
        case .teaHouse:
            // The house is the teapot.
            m.plinth(0.27, height: 0.04, swatch: .wood, segments: 20)
            m.lathe(
                [[0, 0.04], [0.13, 0.04], [0.14, 0.055], [0.195, 0.12], [0.205, 0.19], [0.18, 0.26], [0.125, 0.315], [0.115, 0.325], [0, 0.325]],
                segments: 24, paints: { IslandPaint($0 == 4 ? .canvas : .seafoam, 3) }
            )
            m.paint(.canvas, 4)
            m.torus(0.12, 0.012, at: xf(0, 0.325, 0), segments: 22, sides: 6)
            m.paint(.seafoam, 2)
            m.dome(0.112, at: xf(0, 0.328, 0), scale: [1, 0.55, 1], segments: 20, rings: 5)
            m.paint(.red, 3)
            m.sphere(0.03, at: xf(0, 0.412, 0), segments: 10, rings: 7)
            m.paint(.seafoam, 3)
            m.rod(from: [0.16, 0.12, 0], to: [0.27, 0.2, 0], radius: 0.05, topRadius: 0.032, segments: 12)
            m.rod(from: [0.262, 0.19, 0], to: [0.33, 0.315, 0], radius: 0.034, topRadius: 0.024, segments: 12)
            m.paint(.ink)
            m.cylinder(0.018, height: 0.004, at: xf(0.332, 0.317, 0, roll: -0.5), segments: 10)
            m.paint(.woodDark, 2)
            for k in 0..<8 {
                let a = Float.pi * 0.5 + Float(k) / 8 * .pi, b = Float.pi * 0.5 + Float(k + 1) / 8 * .pi
                m.rod(from: [-0.17 + cos(a) * 0.12, 0.19 + sin(a) * 0.1, 0], to: [-0.17 + cos(b) * 0.12, 0.19 + sin(b) * 0.1, 0], radius: 0.017, segments: 7)
            }
            door(&m, at: xf(0, 0.045, 0.185), w: 0.095, h: 0.14, swatch: .woodDark)
            for s: Float in [-1, 1] { window(&m, &rng, at: xf(s * 0.118, 0.18, 0.166, yaw: s * 0.62), w: 0.05, h: 0.06, trim: .canvas) }
            markers.append(marker("smoke", [0.34, 0.34, 0]))
            m.paint(.canvas, 4)
            m.lathe([[0, 0], [0.025, 0], [0.05, 0.04], [0.054, 0.065], [0.046, 0.065], [0.04, 0.05], [0, 0.05]], segments: 14, at: xf(0.16, 0.04, 0.19))
            m.paint(.terracotta)
            m.cylinder(0.043, height: 0.004, at: xf(0.16, 0.092, 0.19), segments: 12)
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
                    for x: Float in [0.045, 0.105] { for (y, r) in [(0.095, 0.027), (0.066, 0.021), (0.043, 0.013)] as [(Float, Float)] { m.sphere(r, at: xf(p + [x, y, 0.04]), segments: 7, rings: 5) } }
                }
            }
        case .grapePress:
            m.slab(0.48, 0.42, height: 0.02, swatch: .stoneWarm)
            m.with(xf(0, 0, 0.03)) { m in
                m.paint(.wood)
                m.cylinder(0.16, 0.175, height: 0.13, at: xf(-0.04, 0.02, 0), segments: 18)
                m.paint(.iron)
                for y: Float in [0.05, 0.12] { m.torus(0.172, 0.006, at: xf(-0.04, y, 0), segments: 20, sides: 4) }
                m.paint(.shirt5, 2)
                m.cylinder(0.158, height: 0.012, at: xf(-0.04, 0.142, 0), segments: 18)
                for k in 0..<16 { let a = Float(k) * 2.4, r = 0.034 * Float(k).squareRoot(); m.sphere(0.022, at: xf(-0.04 + cos(a) * r, 0.157, sin(a) * r), segments: 6, rings: 4) }
            }
            // A bunch of grapes the size of the vat, hung over it.
            m.post(-0.2, -0.15, 0.56, radius: 0.017)
            m.paint(.woodDark)
            m.rod(from: [-0.23, 0.55, -0.15], to: [0.02, 0.55, -0.06], radius: 0.015, segments: 6)
            m.rod(from: [-0.2, 0.42, -0.15], to: [-0.1, 0.55, -0.105], radius: 0.01, segments: 5)
            m.grapes([-0.02, 0.5, -0.07], grain: 0.036)
            m.barrel(at(0.19, -0.1), size: 1.4, rng: &rng)
            m.barrel(at(0.2, 0.07), size: 1.2, rng: &rng)
        case .barrelCellar:
            m.paint(.grass, 2)
            m.dome(0.3, at: xf(0, -0.03, -0.09), scale: [1.05, 1.05, 0.8], segments: 20, rings: 7)
            // One great cask is the front of the cellar.
            m.with(xf(0, 0.185, -0.06, pitch: .pi / 2)) { m in
                m.lathe([[0, 0], [0.165, 0], [0.19, 0.12], [0.19, 0.17], [0.17, 0.27], [0.15, 0.27], [0.148, 0.255], [0, 0.255]], segments: 24, paints: { IslandPaint($0 >= 5 ? .woodLight : .wood, $0 >= 5 ? 4 : 3) })
                m.paint(.iron)
                for (y, r) in [(0.2, 0.186), (0.255, 0.174), (0.1, 0.187)] as [(Float, Float)] { m.torus(r, 0.009, at: xf(0, y, 0), segments: 26, sides: 4) }
                m.paint(.woodDark, 2)
                for k in 0..<5 { let x = -0.1 + Float(k) * 0.05, h = 2 * (0.0215 - x * x).squareRoot(); m.box([0.005, 0.004, h], at: xf(x, 0.256, 0)) }
                m.box([0.29, 0.012, 0.035], at: xf(0, 0.26, -0.035), radius: 0.004)
            }
            m.paint(.woodDark)
            for x: Float in [-0.11, 0.11] { m.box([0.05, 0.06, 0.2], at: xf(x, 0.02, 0.1), radius: 0.006) }
            m.paint(.brass, 4)
            m.rod(from: [0, 0.1, 0.19], to: [0, 0.1, 0.27], radius: 0.016, segments: 8)
            m.rod(from: [0, 0.105, 0.262], to: [0, 0.065, 0.268], radius: 0.013, segments: 8)
            m.rod(from: [0, 0.1, 0.235], to: [0, 0.145, 0.235], radius: 0.007, segments: 6)
            m.box([0.06, 0.014, 0.014], at: xf(0, 0.148, 0.235), radius: 0.004)
            m.paint(.shirt5, 3)
            m.cylinder(0.026, 0.03, height: 0.045, at: xf(0, 0.005, 0.27), segments: 10)
            m.barrel(at(0.24, 0.16), size: 1.2, rng: &rng)
            m.barrel(at(-0.24, 0.16), size: 1.2, rng: &rng)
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
            m.slab(0.4, 0.34, height: 0.03)
            for x: Float in [-0.09, 0.09] { for z: Float in [-0.07, 0.07] { m.post(x, z, 0.14, radius: 0.012, y: 0.03, swatch: .paper) } }
            for k in 0..<6 { m.paint(.paper, k % 2 == 0 ? 4 : 0); m.box([0.24, 0.024, 0.19], at: xf(0, 0.17 + Float(k) * 0.024, 0), radius: 0.003) }
            m.paint(.red)
            m.box([0.28, 0.025, 0.23], at: xf(0, 0.315, 0), radius: 0.006)
            m.post(-0.13, -0.11, 0.62, radius: 0.011, swatch: .silver)
            turning("spin", [-0.13, 0.62, -0.11]) { m in
                for k in 0..<3 {
                    let a = Float(k) * 2.094
                    m.paint(.iron)
                    m.rod(from: .zero, to: [cos(a) * 0.1, 0, sin(a) * 0.1], radius: 0.007, segments: 4)
                    m.paint(.red)
                    m.sphere(0.038, at: xf(cos(a) * 0.11, 0, sin(a) * 0.11), segments: 9, rings: 6)
                }
            }
            // A windsock, out in a good breeze.
            m.post(0.13, 0.09, 0.56, radius: 0.011, swatch: .silver)
            for k in 0..<5 {
                m.paint(k % 2 == 0 ? .orange : .white, 3)
                let r = 0.058 - Float(k) * 0.006
                m.cylinder(r, r - 0.006, height: 0.056, at: xf(0.135 + Float(k) * 0.054, 0.52 - Float(k * k) * 0.0035, 0.09, roll: -.pi / 2 - Float(k) * 0.05), segments: 12)
            }
        case .stargazersTent:
            m.paint(.wood)
            m.cylinder(0.27, height: 0.03, at: xf(0, -0.01, 0), segments: 20)
            m.paint(.shirt5, 1)
            m.cylinder(0.2, height: 0.13, at: xf(0, 0.015, 0), segments: 16)
            m.stripedCone(0.235, height: 0.26, y: 0.145, a: .slateDark, b: .shirt5, stripes: 10)
            m.glow()
            m.prism([[-0.07, 0], [0.07, 0], [0, 0.14]], depth: 0.02, at: xf(0, 0.02, 0.197))
            m.paint(.yellow, 5)
            for k in 0..<5 {
                let a = Float(k) * 1.257 + 0.32, t: Float = k % 2 == 0 ? 0.36 : 0.5
                m.star(xf(cos(a) * 0.235 * (1 - t) * 1.05, 0.15 + t * 0.26, sin(a) * 0.235 * (1 - t) * 1.05, yaw: .pi / 2 - a, pitch: -0.72), radius: 0.05)
            }
            // The moon on its pole.
            m.post(0, 0, 0.44, radius: 0.01, swatch: .brass)
            m.glow()
            for k in 0..<14 {
                let a = Float.pi * 0.28 + Float(k) / 14 * .pi * 1.44, b = Float.pi * 0.28 + Float(k + 1) / 14 * .pi * 1.44
                let ra = 0.034 * sin(Float(k) / 14 * .pi) + 0.004, rb = 0.034 * sin(Float(k + 1) / 14 * .pi) + 0.004
                m.rod(from: [cos(a) * 0.095, 0.55 + sin(a) * 0.095, 0], to: [cos(b) * 0.095, 0.55 + sin(b) * 0.095, 0], radius: ra, topRadius: rb, segments: 8)
            }
            m.paint(.yellow, 5)
            m.star(xf(0.05, 0.56, 0), radius: 0.045)

        // MARK: Old port
        case .sailLoft:
            m.slab(0.46, 0.46, height: 0.03)
            m.with(xf(-0.03, 0, -0.1)) { m in
                house(&m, w: 0.34, d: 0.22, h: 0.22, y0: 0.03, rise: 0.13, wall: .seafoam, shade: 3)
                roof(&m, &rng, w: 0.34, d: 0.22, baseY: 0.24, rise: 0.15, swatch: .slate, rows: 4)
                door(&m, at: xf(-0.11, 0.03, 0.116), swatch: .woodDark)
            }
            // The sail being sewn, hoisted higher than the roof.
            m.post(0.17, 0.08, 0.8, radius: 0.016, swatch: .wood)
            m.paint(.wood)
            m.rod(from: [0.19, 0.17, 0.08], to: [-0.23, 0.17, 0.1], radius: 0.013, segments: 6)
            for k in 0..<7 {
                let y0 = Float(k) / 7, y1 = Float(k + 1) / 7
                m.paint(k % 2 == 0 ? .red : .canvas, 4)
                let left0 = 0.155 - 0.37 * (1 - y0), left1 = 0.155 - 0.37 * (1 - y1)
                m.prism([[left0, 0.19 + y0 * 0.57], [0.155, 0.19 + y0 * 0.57], [0.155, 0.19 + y1 * 0.57], [left1, 0.19 + y1 * 0.57]], depth: 0.012, at: xf(0, 0, 0.088 + 0.018 * sin(y0 * .pi)))
            }
            // Thread and needle.
            m.with(xf(-0.02, 0.03, 0.17)) { m in
                m.paint(.woodLight, 4)
                for y: Float in [0, 0.095] { m.cylinder(0.05, height: 0.016, at: xf(0, y, 0), segments: 14) }
                m.paint(.seaBlue, 3)
                m.cylinder(0.038, height: 0.08, at: xf(0, 0.016, 0), segments: 14)
                m.paint(.seaBlue, 1)
                for k in 0..<4 { m.torus(0.038, 0.004, at: xf(0, 0.028 + Float(k) * 0.018, 0), segments: 14, sides: 4) }
                m.paint(.silver, 4)
                m.rod(from: [0.07, 0, 0.02], to: [0.1, 0.2, -0.01], radius: 0.004, topRadius: 0.01, segments: 6)
            }
        case .lobsterPots:
            for (x, y, z, yaw) in [(-0.15, 0, -0.09, 0.1), (0.05, 0, -0.1, -0.08), (-0.05, 0.1, -0.1, 0.05)] as [(Float, Float, Float, Float)] {
                m.with(xf(at(x, z) + [0, y, 0], yaw: yaw)) { m in
                    m.paint(.woodLight)
                    m.box([0.18, 0.012, 0.11], at: xf(0, 0.008, 0))
                    for k in 0..<5 {
                        let px = -0.084 + Float(k) * 0.042
                        for s in 0..<6 {
                            let a = Float(s) / 6 * .pi, b = Float(s + 1) / 6 * .pi
                            m.rod(from: [px, 0.012 + sin(a) * 0.09, cos(a) * 0.052], to: [px, 0.012 + sin(b) * 0.09, cos(b) * 0.052], radius: 0.007, segments: 4)
                        }
                    }
                    m.paint(.rope)
                    for a: Float in [0.5, 1.05, 1.57, 2.1, 2.64] { m.rod(from: [-0.084, 0.012 + sin(a) * 0.09, cos(a) * 0.052], to: [0.084, 0.012 + sin(a) * 0.09, cos(a) * 0.052], radius: 0.004, segments: 3) }
                }
            }
            m.post(0.21, -0.1, 0.36, swatch: .driftwood)
            for (k, color) in [IslandSwatch.red, .yellow, .seaBlue, .orange].enumerated() {
                m.paint(color)
                m.sphere(0.036, at: xf(0.21 + (k % 2 == 0 ? -0.035 : 0.035), 0.31 - Float(k) * 0.055, -0.08), scale: [1, 1.4, 1], segments: 8, rings: 5)
            }
            m.lobster(xf(at(0, 0.12) + [0, 0.012, 0], yaw: 0.9, scale: SIMD3(repeating: 1.25)))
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
            m.slab(0.54, 0.36, height: 0.03)
            m.with(xf(0, 0, -0.03)) { m in
                m.paint(.wood)
                m.box([0.5, 0.23, 0.24], at: xf(0, 0.14, 0), radius: 0.005)
                m.with(xf(0, 0, 0, yaw: .pi / 2)) { m in
                    m.paint(.wood, 2)
                    m.prism([[-0.12, 0], [0.12, 0], [0, 0.11]], depth: 0.48, at: xf(0, 0.25, 0))
                    roof(&m, &rng, w: 0.24, d: 0.48, baseY: 0.245, rise: 0.13, swatch: .terracotta, rows: 4)
                }
                for k in 0..<3 {
                    let x = -0.16 + Float(k) * 0.16
                    m.paint(.ink)
                    m.box([0.12, 0.19, 0.01], at: xf(x, 0.135, 0.119))
                    m.paint(.red)
                    m.box([0.12, 0.075, 0.014], at: xf(x, 0.07, 0.123), radius: 0.003)
                    m.paint(.paper)
                    for s: Float in [-1, 1] { m.box([0.12, 0.01, 0.004], at: xf(x, 0.07, 0.132, roll: s * 0.5)) }
                    m.horse(xf(x, -0.035, 0.06), body: [.wood, .white, .thatch][k], mane: [.ink, .thatch, .canvas][k], size: 1.3, legs: false)
                }
            }
            // A lucky horseshoe over the roof.
            m.with(xf(0, 0.5, -0.02)) { m in
                m.paint(.brass, 4)
                for k in 0..<12 {
                    let a = Float.pi * 0.72 + Float(k) / 12 * .pi * 1.56, b = Float.pi * 0.72 + Float(k + 1) / 12 * .pi * 1.56
                    m.rod(from: [cos(a) * 0.085, sin(a) * 0.1, 0], to: [cos(b) * 0.085, sin(b) * 0.1, 0], radius: 0.023, segments: 8)
                }
                m.paint(.ink)
                for k in 0..<6 { let a = Float.pi * 0.85 + Float(k) / 5 * .pi * 1.3; m.sphere(0.008, at: xf(cos(a) * 0.085, sin(a) * 0.1, 0.021), segments: 5, rings: 3) }
            }
            m.paint(.wood, 1)
            m.box([0.03, 0.06, 0.03], at: xf(0, 0.385, -0.02))
        case .paddock:
            let corners = [at(-0.27, -0.21), at(0.27, -0.21), at(0.27, 0.21), at(-0.27, 0.21)]
            for k in 0..<4 { m.fence(from: corners[k], to: corners[(k + 1) % 4], rng: &rng, swatch: .paper) }
            m.horse(xf(at(-0.08, -0.04), yaw: 0.9), body: .wood, mane: .ink, size: 1.95)
            m.horse(xf(at(0.13, 0.08), yaw: -0.7), body: .white, mane: .thatch, size: 1.3)
            for _ in 0..<7 { m.tuft(at(rng.jitter(0.22), rng.jitter(0.17)), rng: &rng) }
        case .jumpRing:
            m.paint(.sand)
            m.cylinder(0.32, height: 0.024, at: xf(0, -0.009, 0), segments: 24)
            for (x, z, yaw, a) in [(-0.02, 0.02, 0.35, IslandSwatch.red), (0.04, -0.2, 0.35, .seaBlue)] as [(Float, Float, Float, IslandSwatch)] {
                m.with(xf(x, 0.01, z, yaw: yaw)) { m in
                    for s: Float in [-0.15, 0.15] { m.post(s, 0, 0.19, radius: 0.018, swatch: .paper); m.paint(a); m.sphere(0.022, at: xf(s, 0.195, 0), segments: 7, rings: 5) }
                    for (row, y) in ([0.06, 0.12] as [Float]).enumerated() {
                        for k in 0..<6 { m.paint((k + row) % 2 == 0 ? a : .paper); m.rod(from: [-0.15 + Float(k) * 0.05, y, 0], to: [-0.1 + Float(k) * 0.05, y, 0], radius: 0.014, segments: 6) }
                    }
                }
            }
            // Caught in the air, over the top bar: front legs tucked, back legs stretched out behind.
            m.with(xf(-0.02, 0.17, 0.03, yaw: 0.35, pitch: -0.3)) { m in
                m.horse(matrix_identity_float4x4, body: .wood, mane: .ink, size: 1.9, legs: false)
                m.paint(.wood)
                for x: Float in [-0.04, 0.04] {
                    m.rod(from: [x, 0.16, 0.09], to: [x, 0.115, 0.175], radius: 0.019, topRadius: 0.015, segments: 6)
                    m.rod(from: [x, 0.115, 0.175], to: [x, 0.05, 0.125], radius: 0.015, topRadius: 0.012, segments: 6)
                    m.rod(from: [x, 0.16, -0.09], to: [x, 0.07, -0.17], radius: 0.021, topRadius: 0.015, segments: 6)
                    m.rod(from: [x, 0.07, -0.17], to: [x, 0.01, -0.27], radius: 0.015, topRadius: 0.012, segments: 6)
                }
                m.paint(.red, 2)
                m.sphere(0.055, at: xf(0, 0.235, -0.01), scale: [1.05, 0.6, 1], segments: 10, rings: 6)
            }
            markers.append(marker("flag", [0.25, 0.42, -0.1]))
            m.post(0.25, -0.1, 0.42, radius: 0.008, swatch: .paper)
        case .waterPump:
            m.plinth(0.24, height: 0.03)
            // A red pump as tall as a cottage.
            m.paint(.red, 3)
            m.cylinder(0.065, 0.055, height: 0.03, at: xf(-0.09, 0.03, 0), segments: 12)
            m.cylinder(0.044, height: 0.3, at: xf(-0.09, 0.05, 0), segments: 12)
            m.cylinder(0.055, height: 0.05, at: xf(-0.09, 0.33, 0), segments: 12)
            m.dome(0.055, at: xf(-0.09, 0.38, 0), segments: 12)
            m.rod(from: [-0.09, 0.27, 0], to: [0.06, 0.29, 0], radius: 0.024, segments: 9)
            m.rod(from: [0.055, 0.295, 0], to: [0.08, 0.22, 0], radius: 0.024, topRadius: 0.028, segments: 9)
            m.paint(.iron)
            m.rod(from: [-0.09, 0.4, 0], to: [-0.09, 0.47, 0], radius: 0.01, segments: 6)
            m.rod(from: [-0.04, 0.48, 0], to: [-0.27, 0.4, 0], radius: 0.013, segments: 6)
            m.rod(from: [-0.265, 0.402, 0], to: [-0.285, 0.26, 0], radius: 0.013, segments: 6)
            m.paint(.shallows, 5)
            m.cylinder(0.018, height: 0.12, at: xf(0.081, 0.11, 0), segments: 8)
            m.with(xf(0.085, 0.03, 0)) { m in
                m.paint(.woodLight, 2)
                m.lathe([[0, 0], [0.075, 0], [0.098, 0.11], [0.084, 0.11], [0.08, 0.085], [0, 0.085]], segments: 16)
                m.paint(.iron)
                m.torus(0.094, 0.006, at: xf(0, 0.09, 0), segments: 18, sides: 4)
                m.torus(0.081, 0.006, at: xf(0, 0.025, 0), segments: 18, sides: 4)
                m.pool(0.084, y: 0.09)
            }

        // MARK: Arts quarter
        case .openStage:
            m.slab(0.52, 0.28, height: 0.08, swatch: .wood)
            m.paint(.red)
            for k in 0..<8 { m.cylinder(0.034, height: 0.3, at: xf(-0.21 + Float(k) * 0.06, 0.08, -0.09), segments: 8) }
            for x: Float in [-0.21, 0.21] { for k in 0..<2 { m.cylinder(0.036, height: 0.3, at: xf(x + (x < 0 ? 1 : -1) * Float(k) * 0.045, 0.08, -0.02 - Float(k) * 0.02), segments: 8) } }
            for x: Float in [-0.25, 0.25] { m.post(x, 0.03, 0.42, radius: 0.017, swatch: .brass) }
            m.paint(.red, 2)
            for k in 0..<5 { m.sphere(0.06, at: xf(-0.2 + Float(k) * 0.1, 0.39, 0.03), scale: [1, 0.8, 0.5], segments: 9, rings: 6) }
            m.paint(.brass)
            m.rod(from: [-0.27, 0.42, 0.03], to: [0.27, 0.42, 0.03], radius: 0.015, segments: 6)
            // One mask laughing, one crying.
            m.mask(xf(-0.085, 0.5, 0.05, roll: 0.16), swatch: .yellow, happy: true)
            m.mask(xf(0.085, 0.49, 0.04, roll: -0.16), swatch: .white, happy: false)
            m.glow()
            for k in 0..<6 { m.sphere(0.015, at: xf(-0.2 + Float(k) * 0.08, 0.095, 0.125), segments: 6, rings: 4) }
            for k in 0..<3 {
                m.paint(.woodLight)
                m.box([0.14, 0.03, 0.045], at: xf(at(-0.17 + Float(k) * 0.17, 0.21) + [0, 0.04, 0]), radius: 0.004)
            }
        case .paintersStudio:
            m.slab(0.46, 0.44, height: 0.03)
            m.with(xf(-0.04, 0, -0.09)) { m in
                house(&m, w: 0.32, d: 0.22, h: 0.24, y0: 0.03, rise: 0.15, wall: .canvas, shade: 3)
                roof(&m, &rng, w: 0.32, d: 0.22, baseY: 0.26, rise: 0.17, swatch: .shirt5, rows: 4)
                door(&m, at: xf(-0.09, 0.03, 0.116), swatch: .orange)
            }
            // The palette leans on the house with its brush through it.
            m.with(xf(0.07, 0.21, 0.13, yaw: 0.15, pitch: -0.2)) { m in
                m.paint(.woodLight, 4)
                m.cylinder(0.17, height: 0.022, at: xf(0, 0, 0, pitch: .pi / 2, scale: [1, 1, 0.98]), segments: 26)
                m.paint(.woodDark, 0)
                m.cylinder(0.034, height: 0.026, at: xf(0.07, -0.085, 0, pitch: .pi / 2), segments: 14)
                for (k, color) in [IslandSwatch.red, .orange, .yellow, .leaf, .seaBlue, .shirt5].enumerated() {
                    let a = Float(k) * 0.62 + 0.35
                    m.paint(color, 3)
                    m.sphere(0.037, at: xf(cos(a) * 0.115, sin(a) * 0.112, 0.024), scale: [1, 1, 0.55], segments: 11, rings: 6)
                }
            }
            m.with(xf(-0.13, 0.03, 0.18, roll: 0.24)) { m in
                m.paint(.seaBlue, 2)
                m.cylinder(0.011, 0.018, height: 0.3, segments: 8)
                m.paint(.silver, 4)
                m.cylinder(0.021, 0.026, height: 0.055, at: xf(0, 0.3, 0), segments: 10)
                m.paint(.red, 3)
                m.lathe([[0, 0], [0.026, 0], [0.034, 0.035], [0.02, 0.075], [0, 0.105]], segments: 10, at: xf(0, 0.352, 0))
            }
        case .sculptureGarden:
            m.paint(.stone, 3)
            m.box([0.24, 0.05, 0.24], at: xf(0, 0.01, -0.02), radius: 0.006)
            m.box([0.18, 0.1, 0.18], at: xf(0, 0.075, -0.02), radius: 0.006)
            m.paint(.brass)
            m.box([0.1, 0.035, 0.006], at: xf(0, 0.075, 0.072), radius: 0.002)
            m.statue(xf(0, 0.125, -0.02, yaw: 0.2, scale: SIMD3(repeating: 1.25)))
            for (x, z) in [(-0.23, 0.08), (0.22, 0.09)] as [(Float, Float)] {
                m.paint(.stone)
                m.box([0.12, 0.09, 0.12], at: xf(at(x, z) + [0, 0.025, 0]), radius: 0.006)
            }
            m.paint(.red)
            m.torus(0.07, 0.02, at: xf(at(-0.23, 0.08) + [0, 0.155, 0], pitch: .pi / 2), segments: 20, sides: 7)
            // A stone head on the other plinth.
            m.with(xf(at(0.22, 0.09) + [0, 0.07, 0], yaw: 0.2)) { m in
                m.paint(.white, 4)
                m.lathe([[0, 0], [0.045, 0], [0.05, 0.025], [0.02, 0.045], [0.02, 0.065], [0, 0.07]], segments: 12)
                m.sphere(0.037, at: xf(0, 0.1, 0), scale: [0.9, 1.15, 1], segments: 12, rings: 8)
                m.sphere(0.009, at: xf(0, 0.098, 0.036), segments: 6, rings: 4)
            }
            for x: Float in [-0.17, 0.17] { m.bush(at(x, -0.18), size: 0.07, rng: &rng, flowers: true) }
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
