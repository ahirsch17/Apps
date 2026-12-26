import simd

/// Small hand-made props and plants, added straight into a merged mesh. All jitter comes from the caller's
/// seeded `IslandRandom`, so a given id always grows the same bush.
extension IslandMesh {
    // MARK: Plants

    mutating func palm(_ base: SIMD3<Float>, height: Float, rng: inout IslandRandom) {
        let heading = rng.range(0, 2 * .pi)
        let lean = rng.range(0.08, 0.22) * height
        let dir = SIMD3<Float>(cos(heading), 0, sin(heading))
        func trunk(_ t: Float) -> SIMD3<Float> { base + dir * (lean * t * t) + SIMD3(0, height * t, 0) }
        let segments = 6
        for k in 0..<segments {
            let t0 = Float(k) / Float(segments), t1 = Float(k + 1) / Float(segments)
            paint(.driftwood, k % 2 == 0 ? 2 : 4)
            rod(from: trunk(t0), to: trunk(t1) + SIMD3(0, 0.004, 0), radius: 0.03 - t0 * 0.012, topRadius: 0.026 - t0 * 0.012, segments: 7)
        }
        let top = trunk(1)
        paint(.woodDark)
        for k in 0..<3 {
            let a = Float(k) * 2.1 + heading
            sphere(0.022, at: xf(top + SIMD3(cos(a) * 0.03, -0.03, sin(a) * 0.03)), segments: 7, rings: 5)
        }
        let fronds = 7
        for f in 0..<fronds {
            let a = Float(f) / Float(fronds) * 2 * .pi + rng.jitter(0.25)
            let shade = rng.shade(2)
            var p = top
            var pitch: Float = 0.55 + rng.jitter(0.15)
            let length = height * rng.range(0.2, 0.26)
            for s in 0..<4 {
                let segLen = length / 4
                let width = 0.075 - Float(s) * 0.014
                let forward = SIMD3<Float>(cos(a) * cos(pitch), sin(pitch), sin(a) * cos(pitch))
                let mid = p + forward * (segLen / 2)
                paint(.palmLeaf, shade + (s == 3 ? -1 : 0))
                box([segLen * 1.15, 0.01, width], at: xf(mid, yaw: -a, roll: pitch), radius: 0.004)
                p += forward * segLen
                pitch -= 0.45
            }
        }
    }

    mutating func pine(_ base: SIMD3<Float>, height: Float, rng: inout IslandRandom) {
        paint(.woodDark)
        cylinder(0.035, 0.025, height: height * 0.35, at: xf(base), segments: 6)
        let tiers = height > 0.7 ? 4 : 3
        let shade = rng.shade(1)
        for t in 0..<tiers {
            let f = Float(t) / Float(tiers)
            let radius = (0.24 - f * 0.13) * (height / 0.7)
            let y = height * (0.22 + f * 0.56)
            paint(.pine, shade - 1 + t % 2)
            cylinder(radius, 0, height: height * 0.42, at: xf(base + SIMD3(rng.jitter(0.01), y, rng.jitter(0.01)), yaw: rng.range(0, 1.5), pitch: rng.jitter(0.05)), segments: 7)
        }
    }

    mutating func roundTree(_ base: SIMD3<Float>, size: Float, rng: inout IslandRandom, swatch: IslandSwatch = .leaf) {
        paint(.wood, 2)
        cylinder(0.04 * size, 0.028 * size, height: 0.36 * size, at: xf(base), segments: 6)
        let autumn = rng.chance(0.08)
        let blobs = 3 + rng.pick(2)
        for k in 0..<blobs {
            let a = Float(k) * 2.4 + rng.range(0, 1)
            let r = (0.14 + rng.range(0, 0.05)) * size
            let off = SIMD3<Float>(cos(a) * 0.08 * size, 0.42 * size + rng.range(-0.02, 0.1) * size, sin(a) * 0.08 * size)
            paint(autumn && k == 0 ? .autumn : (k % 2 == 0 ? swatch : .leafLight), rng.shade(2))
            sphere(r, at: xf(base + off), scale: [1, 0.86, 1], segments: 10, rings: 6)
        }
    }

    /// Tall, narrow evergreen for the builder's tidy streets.
    mutating func cypress(_ base: SIMD3<Float>, height: Float, rng: inout IslandRandom) {
        paint(.woodDark)
        cylinder(0.025, height: 0.1, at: xf(base), segments: 5)
        paint(.pine, rng.shade(1) + 1)
        sphere(0.09, at: xf(base + SIMD3(0, height * 0.55, 0)), scale: [1, height * 5.2, 1], segments: 9, rings: 6)
    }

    mutating func bush(_ base: SIMD3<Float>, size: Float, rng: inout IslandRandom, flowers: Bool = false) {
        let count = 2 + rng.pick(2)
        var tops: [SIMD3<Float>] = []
        for k in 0..<count {
            let a = Float(k) * 2.2 + rng.range(0, 1)
            let r = size * rng.range(0.75, 1.05)
            let c = base + SIMD3(cos(a) * size * 0.55, r * 0.55, sin(a) * size * 0.55)
            paint(k == 0 ? .leaf : .leafLight, rng.shade(2))
            sphere(r, at: xf(c), scale: [1, 0.8, 1], segments: 9, rings: 5)
            tops.append(c + SIMD3(0, r * 0.75, 0))
        }
        if flowers {
            let color = rng.pick([IslandSwatch.pink, .white, .yellow, .lavender])
            paint(color)
            for (k, t) in tops.enumerated() {
                for m in 0..<3 {
                    let a = Float(m * 2 + k) * 1.3
                    sphere(0.012, at: xf(t + SIMD3(cos(a) * size * 0.4, -0.01, sin(a) * size * 0.4)), segments: 5, rings: 3)
                }
            }
        }
    }

    mutating func flowers(_ base: SIMD3<Float>, rng: inout IslandRandom) {
        let color = rng.pick([IslandSwatch.pink, .yellow, .white, .lavender, .orange, .red])
        let count = 4 + rng.pick(4)
        for _ in 0..<count {
            let off = SIMD3<Float>(rng.jitter(0.07), 0, rng.jitter(0.07))
            let h = rng.range(0.03, 0.06)
            let p = base + off
            paint(.grassDark)
            cylinder(0.004, height: h, at: xf(p), segments: 4, caps: false)
            paint(rng.chance(0.8) ? color : .white, rng.shade(1))
            sphere(0.014, at: xf(p + SIMD3(0, h, 0)), scale: [1, 0.7, 1], segments: 6, rings: 3)
        }
        paint(.leafLight, 2)
        for _ in 0..<2 {
            sphere(0.022, at: xf(base + SIMD3(rng.jitter(0.05), 0, rng.jitter(0.05))), scale: [1.2, 0.5, 1.2], segments: 6, rings: 3)
        }
    }

    mutating func tuft(_ base: SIMD3<Float>, rng: inout IslandRandom, swatch: IslandSwatch = .grassDark) {
        paint(swatch, rng.shade(1))
        let blades = 4
        let yaw0 = rng.range(0, 3)
        for k in 0..<blades {
            let a = yaw0 + Float(k) * 2 * .pi / Float(blades)
            let h = rng.range(0.04, 0.07)
            box([0.008, h, 0.004], at: xf(base + SIMD3(cos(a) * 0.008, h / 2 - 0.004, sin(a) * 0.008), yaw: -a, roll: 0.35))
        }
    }

    /// A faceted boulder; every one is a different shape.
    mutating func rock(_ base: SIMD3<Float>, size: Float, rng: inout IslandRandom, swatch: IslandSwatch = .stoneDark, squash: Float = 0.7) {
        let rings = 4, segments = 7
        var jitter: [Float] = []
        for _ in 0..<((rings + 1) * segments) { jitter.append(rng.range(0.78, 1.15)) }
        var profile: [SIMD2<Float>] = []
        for k in 0...rings {
            let phi = Float(k) / Float(rings) * .pi
            profile.append(SIMD2(sin(phi), -cos(phi) * squash) * size)
        }
        paint(swatch, rng.shade(2))
        let stretch = SIMD3<Float>(rng.range(0.9, 1.3), 1, rng.range(0.8, 1.1))
        lathe(profile, segments: segments, at: xf(base + SIMD3(0, size * squash * 0.45, 0), yaw: rng.range(0, 6.3), scale: stretch), flat: true, startAngle: rng.range(0, 1), jitter: { i, j in jitter[i * segments + j] })
    }

    mutating func mushroom(_ base: SIMD3<Float>, rng: inout IslandRandom) {
        paint(.plaster)
        cylinder(0.008, 0.006, height: 0.03, at: xf(base), segments: 5)
        paint(.red, rng.shade(1))
        dome(0.02, at: xf(base + SIMD3(0, 0.026, 0)), scale: [1, 0.7, 1], segments: 7, rings: 2)
    }

    // MARK: Props

    mutating func barrel(_ base: SIMD3<Float>, size: Float = 1, rng: inout IslandRandom, tipped: Bool = false) {
        let h: Float = 0.11 * size, r: Float = 0.04 * size
        let local = tipped ? xf(base + SIMD3(0, r, 0), yaw: rng.range(0, 6.3), pitch: .pi / 2) * xf(0, -h / 2, 0) : xf(base, yaw: rng.range(0, 6.3))
        let shade = rng.shade(2)
        paint(.wood, shade)
        lathe([[0, 0], [r * 0.86, 0], [r * 0.98, h * 0.25], [r, h * 0.5], [r * 0.98, h * 0.75], [r * 0.86, h], [0, h * 0.99]], segments: 10, at: local)
        paint(.iron)
        with(local) { m in
            m.torus(r * 0.93, 0.004 * size, at: xf(0, h * 0.18, 0), segments: 12, sides: 4)
            m.torus(r * 0.93, 0.004 * size, at: xf(0, h * 0.82, 0), segments: 12, sides: 4)
        }
    }

    mutating func crate(_ base: SIMD3<Float>, size: Float = 0.1, yaw: Float = 0, rng: inout IslandRandom, fish: Bool = false) {
        let shade = rng.shade(2)
        let local = xf(base, yaw: yaw)
        with(local) { m in
            m.paint(.woodLight, shade)
            m.box([size, size * 0.9, size], at: xf(0, size * 0.45, 0), radius: 0.006)
            m.paint(.wood, shade)
            m.box([size + 0.006, size * 0.12, size + 0.006], at: xf(0, size * 0.82, 0), radius: 0.003)
            m.box([size + 0.006, size * 0.12, size + 0.006], at: xf(0, size * 0.12, 0), radius: 0.003)
            if fish {
                m.paint(.silver, rng.shade(1))
                for k in 0..<3 {
                    m.sphere(size * 0.16, at: xf(-size * 0.25 + Float(k) * size * 0.25, size * 0.88, rng.jitter(size * 0.15)), scale: [0.7, 0.5, 1.6], segments: 6, rings: 4)
                }
            }
        }
    }

    mutating func lantern(_ base: SIMD3<Float>, height: Float = 0.3) {
        paint(.woodDark)
        cylinder(0.012, 0.01, height: height, at: xf(base), segments: 6)
        box([0.07, 0.012, 0.012], at: xf(base + SIMD3(0.03, height - 0.01, 0)))
        let hang = base + SIMD3(0.06, height - 0.06, 0)
        paint(.iron)
        box([0.04, 0.008, 0.04], at: xf(hang + SIMD3(0, 0.04, 0)))
        cylinder(0.028, 0, height: 0.025, at: xf(hang + SIMD3(0, 0.044, 0)), segments: 4)
        glow()
        box([0.028, 0.036, 0.028], at: xf(hang + SIMD3(0, 0.02, 0)), radius: 0.004)
        paint(.iron)
        box([0.034, 0.006, 0.034], at: xf(hang))
    }

    mutating func fence(from a: SIMD3<Float>, to b: SIMD3<Float>, rng: inout IslandRandom, swatch: IslandSwatch = .woodLight) {
        let length = simd_distance(SIMD2(a.x, a.z), SIMD2(b.x, b.z))
        let posts = max(2, Int(length / 0.09) + 1)
        let shade = rng.shade(1)
        for k in 0..<posts {
            let t = Float(k) / Float(posts - 1)
            let p = a + (b - a) * t
            paint(swatch, shade + (k % 2))
            box([0.014, 0.07, 0.01], at: xf(p + SIMD3(0, 0.035, 0), yaw: rng.jitter(0.1), roll: rng.jitter(0.06)), radius: 0.003)
        }
        paint(swatch, shade - 1)
        rod(from: a + SIMD3(0, 0.045, 0), to: b + SIMD3(0, 0.045, 0), radius: 0.005, segments: 4)
        rod(from: a + SIMD3(0, 0.022, 0), to: b + SIMD3(0, 0.022, 0), radius: 0.005, segments: 4)
    }

    mutating func netPile(_ base: SIMD3<Float>, rng: inout IslandRandom) {
        paint(.rope, rng.shade(1))
        sphere(0.06, at: xf(base, yaw: rng.range(0, 6)), scale: [1.3, 0.38, 1], segments: 9, rings: 5)
        sphere(0.04, at: xf(base + SIMD3(0.03, 0.015, 0.01)), scale: [1, 0.5, 1.2], segments: 8, rings: 4)
        for k in 0..<3 {
            paint(k == 1 ? .white : .red)
            sphere(0.012, at: xf(base + SIMD3(-0.05 + Float(k) * 0.045, 0.02, 0.04 - Float(k) * 0.02)), segments: 6, rings: 4)
        }
    }

    mutating func basket(_ base: SIMD3<Float>, rng: inout IslandRandom) {
        paint(.thatch, rng.shade(1))
        cylinder(0.035, 0.045, height: 0.05, at: xf(base), segments: 9)
        paint(.fish)
        for k in 0..<3 {
            sphere(0.012, at: xf(base + SIMD3(Float(k - 1) * 0.02, 0.052, rng.jitter(0.01))), scale: [0.8, 0.6, 1.6], segments: 6, rings: 3)
        }
    }

    mutating func firewood(_ base: SIMD3<Float>, yaw: Float, rng: inout IslandRandom) {
        with(xf(base, yaw: yaw)) { m in
            for row in 0..<3 {
                for k in 0..<(3 - row) {
                    let p = SIMD3<Float>(-0.03 + Float(k) * 0.03 + Float(row) * 0.015, 0.014 + Float(row) * 0.025, 0)
                    m.paint(.wood, rng.shade(2))
                    m.cylinder(0.014, height: 0.12, at: xf(p + SIMD3(0, 0, -0.06), pitch: .pi / 2), segments: 6)
                }
            }
        }
    }

    mutating func pottedPlant(_ base: SIMD3<Float>, rng: inout IslandRandom) {
        paint(.terracotta, rng.shade(1))
        cylinder(0.022, 0.028, height: 0.04, at: xf(base), segments: 7)
        paint(.leaf, rng.shade(2))
        sphere(0.03, at: xf(base + SIMD3(0, 0.06, 0)), scale: [1, 0.9, 1], segments: 7, rings: 4)
        if rng.chance(0.6) {
            paint(rng.pick([IslandSwatch.pink, .red, .yellow, .white]))
            sphere(0.01, at: xf(base + SIMD3(0.012, 0.085, 0.01)), segments: 5, rings: 3)
            sphere(0.01, at: xf(base + SIMD3(-0.014, 0.08, -0.004)), segments: 5, rings: 3)
        }
    }

    mutating func lifeRing(_ center: SIMD3<Float>, facingYaw: Float) {
        with(xf(center, yaw: facingYaw, pitch: .pi / 2)) { m in
            m.paint(.white)
            m.torus(0.035, 0.011, segments: 14, sides: 5)
            m.paint(.red)
            for k in 0..<4 {
                let a = Float(k) * .pi / 2 + .pi / 4
                m.box([0.016, 0.026, 0.026], at: xf(cos(a) * 0.035, 0, sin(a) * 0.035, yaw: -a))
            }
        }
    }

    mutating func bollard(_ base: SIMD3<Float>) {
        paint(.ink, 4)
        cylinder(0.02, 0.018, height: 0.05, at: xf(base), segments: 8)
        dome(0.024, at: xf(base + SIMD3(0, 0.05, 0)), segments: 8, rings: 2)
    }

    mutating func steppingStone(_ base: SIMD3<Float>, rng: inout IslandRandom, swatch: IslandSwatch = .stone) {
        paint(swatch, rng.shade(2))
        lathe([[0, 0], [0.05, 0], [0.045, 0.015], [0, 0.02]], segments: 7, at: xf(base + SIMD3(0, -0.008, 0), yaw: rng.range(0, 6), scale: [rng.range(0.8, 1.3), 1, rng.range(0.7, 1.1)]))
    }

    mutating func bench(_ base: SIMD3<Float>, yaw: Float) {
        with(xf(base, yaw: yaw)) { m in
            m.paint(.wood)
            m.box([0.16, 0.012, 0.05], at: xf(0, 0.045, 0), radius: 0.004)
            m.box([0.16, 0.04, 0.01], at: xf(0, 0.075, -0.022), radius: 0.003)
            m.paint(.iron)
            for x: Float in [-0.065, 0.065] { m.box([0.01, 0.045, 0.045], at: xf(x, 0.022, 0)) }
        }
    }

    /// A cylinder lying between two points, optionally tapering.
    mutating func rod(from a: SIMD3<Float>, to b: SIMD3<Float>, radius: Float, topRadius: Float, segments: Int = 6) {
        let d = b - a
        let len = simd_length(d)
        guard len > 1e-5 else { return }
        let rot = simd_quatf(from: SIMD3(0, 1, 0), to: d / len)
        cylinder(radius, topRadius, height: len, at: float4x4(translation: a) * float4x4(rot), segments: segments)
    }
}
