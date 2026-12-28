import RealityKit
import simd

/// The fortress in the middle of the island. Every level is a different building, not the last one with a new roof:
/// logs, then a palisade, then stone, then towers, then gold.
extension HarborModels {
    static func fortress(level: Int, site: Site) -> Entity {
        var rng = IslandRandom("fortress-\(level)")
        var m = IslandMesh()
        var markers: [Entity] = []
        switch level {
        case ...0: fortressRuin(&m, &rng)
        case 1: timberHall(&m, &rng, markers: &markers)
        case 2: timberFort(&m, &rng, markers: &markers)
        case 3: stoneHall(&m, &rng, markers: &markers)
        case 4: stoneKeep(&m, &rng, markers: &markers)
        default: castle(&m, &rng, level: level, markers: &markers)
        }
        let root = finish(m, markers, name: "fortress")
        if level >= 7 {
            let glow = PointLight()
            glow.light.color = IslandPaint.glowColor
            glow.light.intensity = level >= 8 ? 4500 : 2500
            glow.light.attenuationRadius = 2.4
            glow.position = [0, 1.0, 0.75]
            root.addChild(glow)
        }
        return root
    }

    // MARK: Pieces

    /// A flag big enough to read from across the island, on a pole standing at `p`.
    static func banner(_ m: inout IslandMesh, at p: SIMD3<Float>, pole: Float = 0.16, scale: Float = 1.7) -> Entity {
        m.paint(.woodDark)
        m.cylinder(0.008, height: pole, at: xf(p), segments: 5)
        m.paint(.brass, 4)
        m.sphere(0.014, at: xf(p + [0, pole, 0]), segments: 6, rings: 4)
        let flag = marker("flag", p + [0, pole - 0.01, 0])
        flag.scale = SIMD3(repeating: scale)
        return flag
    }

    /// The block the fortress stands on.
    private static func footing(_ m: inout IslandMesh, w: Float, d: Float, swatch: IslandSwatch) {
        m.paint(swatch, 1)
        m.box([w, 0.2, d], at: xf(0, -0.06, 0), radius: 0.02)
    }

    /// Chunky teeth along a straight wall top, centered on `p` and running along local x.
    static func teeth(_ m: inout IslandMesh, at frame: float4x4, length: Float, thick: Float, swatch: IslandSwatch, size: Float = 0.055) {
        let count = max(2, Int((length / (size * 1.9)).rounded()))
        m.with(frame) { m in
            for k in 0..<count {
                let x = -length / 2 + size / 2 + (length - size) * Float(k) / Float(count - 1)
                m.paint(swatch, 3 + k % 2)
                m.box([size, size, thick], at: xf(x, size / 2 - 0.004, 0), radius: 0.008)
            }
        }
    }

    /// Blocks picked out of a flat wall, so big faces read as masonry.
    private static func blocks(_ m: inout IslandMesh, _ rng: inout IslandRandom, at frame: float4x4, w: Float, h: Float, count: Int, swatch: IslandSwatch) {
        m.with(frame) { m in
            for _ in 0..<count {
                m.paint(swatch, rng.shade(2) - 1)
                m.box([rng.range(0.05, 0.085), 0.035, 0.012], at: xf(rng.jitter(w / 2 - 0.05), rng.range(0.05, h - 0.05), 0), radius: 0.004)
            }
        }
    }

    private static func slit(_ m: inout IslandMesh, at frame: float4x4, h: Float = 0.07, trim: IslandSwatch = .stoneDark) {
        m.with(frame) { m in
            m.paint(trim, 2)
            m.box([0.05, h + 0.025, 0.012], radius: 0.004)
            m.glow()
            m.box([0.026, h, 0.018])
        }
    }

    /// A round tower: flared foot, corbelled top with teeth, and a pointed roof if it has one.
    static func tower(
        _ m: inout IslandMesh, _ rng: inout IslandRandom, x: Float, z: Float, radius r: Float, height h: Float,
        wall: IslandSwatch, roof: IslandSwatch?, trim: IslandSwatch, base: Float = -0.12
    ) {
        m.with(xf(x, 0, z)) { m in
            m.paint(wall, 3)
            m.lathe([[0, base], [r * 1.18, base], [r * 1.14, 0.06], [r, 0.12], [r * 0.95, h - 0.07], [r * 1.18, h - 0.02], [r * 1.18, h + 0.03], [0, h + 0.03]],
                    segments: 14, smoothAngle: 0.4)
            m.paint(trim, 3)
            m.cylinder(r * 1.22, height: 0.022, at: xf(0, h - 0.03, 0), segments: 14)
            for k in 0..<7 {
                let a = Float(k) / 7 * 2 * .pi
                m.paint(wall, rng.shade(2) - 1)
                m.box([0.05, 0.034, 0.014], at: xf(sin(a + 0.3) * r * 0.985, 0.16 + Float(k * 3 % 7) / 7 * (h - 0.32), cos(a + 0.3) * r * 0.985, yaw: a + 0.3), radius: 0.004)
            }
            let count = 8
            for k in 0..<count {
                let a = Float(k) / Float(count) * 2 * .pi
                m.paint(wall, 3 + k % 2)
                m.box([r * 0.48, 0.05, 0.035], at: xf(sin(a) * r * 1.08, h + 0.05, cos(a) * r * 1.08, yaw: a), radius: 0.007)
            }
            for a: Float in [0, 1.2, -1.2] {
                slit(&m, at: xf(sin(a) * r * 0.97, h * 0.62, cos(a) * r * 0.97, yaw: a))
            }
            if let roof {
                let top = h + 0.05, tall = r * 2.5
                m.paint(roof, 3)
                m.lathe([[0, top], [r * 1.16, top], [r * 1.1, top + 0.03], [r * 0.5, top + tall * 0.5], [0, top + tall]], segments: 14, smoothAngle: 0.5)
                m.paint(roof, 1)
                m.cylinder(r * 1.18, height: 0.016, at: xf(0, top - 0.004, 0), segments: 14)
                m.paint(.brass, 4)
                m.sphere(0.02, at: xf(0, top + tall, 0), segments: 8, rings: 5)
            }
        }
    }

    /// A big arched gate with a portcullis, facing +z.
    private static func gate(_ m: inout IslandMesh, z: Float, w: Float, h: Float, swatch: IslandSwatch, trim: IslandSwatch) {
        m.paint(trim, 3)
        m.box([w + 0.07, h + 0.05, 0.03], at: xf(0, (h + 0.05) / 2, z), radius: 0.012)
        m.paint(swatch, 2)
        m.box([w, h, 0.02], at: xf(0, h / 2, z + 0.012), radius: 0.006)
        m.paint(.iron, 3)
        for k in 0..<4 { m.box([0.01, h, 0.01], at: xf(-w * 0.375 + w * 0.25 * Float(k), h / 2, z + 0.025)) }
        for y: Float in [0.3, 0.65] { m.box([w, 0.01, 0.01], at: xf(0, h * y, z + 0.026)) }
        m.paint(.stoneWarm, 2)
        m.box([w + 0.1, 0.03, 0.09], at: xf(0, 0.0, z + 0.045), radius: 0.01)
    }

    /// Four walls around the keep, with teeth, leaving the front to the gatehouse.
    private static func curtain(_ m: inout IslandMesh, _ rng: inout IslandRandom, half: Float, h: Float, wall: IslandSwatch) {
        for side in 0..<4 {
            let a = Float(side) * .pi / 2
            m.with(xf(0, 0, 0, yaw: a)) { m in
                m.paint(wall, side == 0 ? 3 : 2)
                m.box([half * 2, h + 0.12, 0.08], at: xf(0, h / 2 - 0.06, half), radius: 0.01)
                teeth(&m, at: xf(0, h, half), length: half * 2 - 0.12, thick: 0.08, swatch: wall)
                if side != 0 { blocks(&m, &rng, at: xf(0, 0, half + 0.038), w: half * 2 - 0.2, h: h, count: 6, swatch: wall) }
            }
        }
    }

    // MARK: Levels

    private static func fortressRuin(_ m: inout IslandMesh, _ rng: inout IslandRandom) {
        // Broken footings, so the middle of the island already says something big stood here.
        for side in 0..<4 {
            m.with(xf(0, 0, 0, yaw: Float(side) * .pi / 2)) { m in
                for k in 0..<5 where !(side == 0 && k == 2) {
                    let h = rng.range(0.05, 0.17)
                    m.paint(.stoneDark, rng.shade(2))
                    m.box([0.13, h + 0.1, 0.1], at: xf(-0.3 + Float(k) * 0.15, h / 2 - 0.05, 0.34, yaw: rng.jitter(0.12)), radius: 0.02)
                }
            }
        }
        m.paint(.woodDark, 1)
        m.rod(from: [-0.22, -0.02, -0.2], to: [-0.18, 0.42, -0.16], radius: 0.022, segments: 6)
        m.rod(from: [0.24, 0.02, 0.1], to: [-0.12, 0.1, -0.12], radius: 0.022, segments: 6)
        m.rod(from: [0.1, 0.0, -0.22], to: [0.28, 0.24, -0.2], radius: 0.02, segments: 6)
        for k in 0..<6 {
            let a = Float(k) * 1.1
            m.rock([cos(a) * 0.17, -0.02, sin(a) * 0.17], size: rng.range(0.05, 0.1), rng: &rng)
        }
    }

    /// Stacked logs with their ends crossing at the corners.
    static func logWalls(_ m: inout IslandMesh, w: Float, d: Float, y0: Float, rows: Int, r: Float) {
        for k in 0..<rows {
            let y = y0 + r + Float(k) * r * 1.8
            m.paint(.wood, 2 + k % 3)
            for s: Float in [-1, 1] {
                m.rod(from: [-w / 2 - 0.04, y, s * d / 2], to: [w / 2 + 0.04, y, s * d / 2], radius: r, segments: 7)
                m.rod(from: [s * w / 2, y + r * 0.5, -d / 2 - 0.04], to: [s * w / 2, y + r * 0.5, d / 2 + 0.04], radius: r, segments: 7)
            }
        }
        m.paint(.woodDark, 2)
        m.box([w - r, Float(rows) * r * 1.8, d - r], at: xf(0, y0 + Float(rows) * r * 0.9, 0))
    }

    private static func timberHall(_ m: inout IslandMesh, _ rng: inout IslandRandom, markers: inout [Entity]) {
        footing(&m, w: 0.74, d: 0.66, swatch: .stoneDark)
        logWalls(&m, w: 0.6, d: 0.52, y0: 0.04, rows: 6, r: 0.026)
        let top: Float = 0.32
        m.paint(.woodLight, 2)
        m.prism([[-0.3, 0], [0.3, 0], [0, 0.32]], depth: 0.5, at: xf(0, top - 0.01, 0))
        roof(&m, &rng, w: 0.62, d: 0.54, baseY: top, rise: 0.33, swatch: .thatch, rows: 5, overhang: 0.09, thick: 0.04, round: 0.014, ridge: .thatchDark)
        door(&m, at: xf(0, 0.04, 0.29), w: 0.13, h: 0.2, swatch: .woodDark)
        for x: Float in [-0.19, 0.19] { window(&m, &rng, at: xf(x, 0.2, 0.29), w: 0.075, h: 0.075, trim: .woodLight) }
        // Crossed beams over the gable, like a longhouse.
        m.paint(.woodDark, 2)
        for s: Float in [-1, 1] { m.rod(from: [s * 0.1, top + 0.24, 0.32], to: [-s * 0.08, top + 0.46, 0.32], radius: 0.014, segments: 5) }
        markers.append(chimney(&m, at: [0.17, top + 0.06, -0.12], height: 0.3))
        markers.append(banner(&m, at: [-0.4, 0, 0.38], pole: 0.55))
        m.lantern([0.36, 0.0, 0.4], height: 0.26)
    }

    private static func timberFort(_ m: inout IslandMesh, _ rng: inout IslandRandom, markers: inout [Entity]) {
        footing(&m, w: 0.62, d: 0.56, swatch: .stoneDark)
        logWalls(&m, w: 0.46, d: 0.4, y0: 0.04, rows: 8, r: 0.026)
        // The upper floor hangs over the one below.
        let floor: Float = 0.42
        m.paint(.woodDark, 2)
        m.box([0.62, 0.035, 0.56], at: xf(0, floor, 0), radius: 0.008)
        m.paint(.woodLight, 3)
        m.box([0.54, 0.24, 0.48], at: xf(0, floor + 0.13, 0), radius: 0.008)
        m.paint(.woodDark, 2)
        for x: Float in [-0.265, -0.09, 0.09, 0.265] { m.box([0.026, 0.24, 0.5], at: xf(x, floor + 0.13, 0)) }
        for x: Float in [-0.177, 0.177] { window(&m, &rng, at: xf(x, floor + 0.14, 0.245), w: 0.07, h: 0.08, trim: .woodDark) }
        let top = floor + 0.25
        m.paint(.woodLight, 2)
        m.prism([[-0.27, 0], [0.27, 0], [0, 0.3]], depth: 0.46, at: xf(0, top - 0.01, 0))
        roof(&m, &rng, w: 0.56, d: 0.5, baseY: top, rise: 0.31, swatch: .terracotta, rows: 6, overhang: 0.07, thick: 0.025, ridge: .woodDark)
        door(&m, at: xf(0, 0.04, 0.235), w: 0.12, h: 0.2, swatch: .red)
        // Sharpened logs all the way round, open at the front.
        let half: Float = 0.46
        for side in 0..<4 {
            m.with(xf(0, 0, 0, yaw: Float(side) * .pi / 2)) { m in
                for k in 0..<13 {
                    let x = -half + Float(k) * half / 6
                    if side == 0, abs(x) < 0.15 { continue }
                    let h = 0.24 + rng.jitter(0.018)
                    m.paint(.wood, rng.shade(2))
                    m.cylinder(0.036, height: h + 0.1, at: xf(x, -0.1, half), segments: 7)
                    m.paint(.woodLight, 4)
                    m.cylinder(0.036, 0, height: 0.07, at: xf(x, h, half), segments: 7)
                }
                m.paint(.woodDark, 2)
                for s: Float in [-1, 1] where side == 0 { m.box([0.3, 0.025, 0.02], at: xf(s * 0.31, 0.15, half - 0.04)) }
                if side != 0 { m.box([half * 2, 0.025, 0.02], at: xf(0, 0.15, half - 0.04)) }
            }
        }
        for s: Float in [-1, 1] {
            m.paint(.woodDark, 3)
            m.box([0.06, 0.52, 0.06], at: xf(s * 0.16, 0.16, half), radius: 0.008)
            markers.append(banner(&m, at: [s * 0.16, 0.42, half], pole: 0.14, scale: 1.3))
        }
        m.box([0.42, 0.05, 0.06], at: xf(0, 0.38, half), radius: 0.008)
        markers.append(banner(&m, at: [0, top + 0.31, 0.2], pole: 0.18))
        markers.append(chimney(&m, at: [0.15, top + 0.08, -0.14], height: 0.26))
    }

    private static func stoneHall(_ m: inout IslandMesh, _ rng: inout IslandRandom, markers: inout [Entity]) {
        footing(&m, w: 0.96, d: 0.84, swatch: .stoneDark)
        let w: Float = 0.72, d: Float = 0.6, h: Float = 0.6
        m.paint(.stone, 3)
        m.box([w, h, d], at: xf(0, h / 2 + 0.03, 0), radius: 0.012)
        blocks(&m, &rng, at: xf(0, 0.03, d / 2), w: w - 0.1, h: h, count: 12, swatch: .stone)
        for s: Float in [-1, 1] { blocks(&m, &rng, at: xf(s * w / 2, 0.03, 0, yaw: .pi / 2), w: d - 0.1, h: h, count: 9, swatch: .stone) }
        // Buttresses give it weight.
        for x: Float in [-1, 1] { for z: Float in [-1, 0, 1] {
            m.paint(.stoneDark, 3)
            m.box([0.08, 0.38, 0.09], at: xf(x * (w / 2 + 0.03), 0.16, z * 0.24), radius: 0.01)
            m.box([0.05, 0.1, 0.07], at: xf(x * (w / 2 + 0.015), 0.38, z * 0.24), radius: 0.01)
        } }
        let top = h + 0.03
        m.paint(.stoneWarm, 3)
        m.prism([[-w / 2, 0], [w / 2, 0], [0, 0.4]], depth: d - 0.01, at: xf(0, top - 0.01, 0))
        roof(&m, &rng, w: w + 0.02, d: d, baseY: top, rise: 0.41, swatch: .slate, rows: 7, overhang: 0.06, thick: 0.024, ridge: .stoneDark)
        gate(&m, z: d / 2 + 0.01, w: 0.17, h: 0.24, swatch: .woodDark, trim: .stoneWarm)
        for x: Float in [-0.24, 0.24] {
            slit(&m, at: xf(x, 0.3, d / 2 + 0.008), h: 0.15, trim: .stoneWarm)
            m.paint(.red, 3)
            m.box([0.07, 0.17, 0.008], at: xf(x * 0.56, 0.42, d / 2 + 0.012))
        }
        // A round window over the gate.
        m.paint(.stoneWarm, 4)
        m.cylinder(0.075, height: 0.014, at: xf(0, top + 0.13, d / 2 - 0.004, pitch: .pi / 2), segments: 16)
        m.glow()
        m.cylinder(0.052, height: 0.02, at: xf(0, top + 0.13, d / 2 - 0.004, pitch: .pi / 2), segments: 14)
        markers.append(chimney(&m, at: [0.22, top + 0.1, -0.16], height: 0.32))
        markers.append(chimney(&m, at: [-0.22, top + 0.1, -0.16], height: 0.32))
        markers.append(banner(&m, at: [0, top + 0.41, d / 2 - 0.05], pole: 0.22, scale: 2))
        for s: Float in [-1, 1] { m.lantern([s * 0.36, 0.02, 0.44], height: 0.28) }
    }

    private static func stoneKeep(_ m: inout IslandMesh, _ rng: inout IslandRandom, markers: inout [Entity]) {
        footing(&m, w: 0.98, d: 0.98, swatch: .stoneDark)
        curtain(&m, &rng, half: 0.41, h: 0.3, wall: .stone)
        // The keep: one big square tower with a flat, toothed top.
        let w: Float = 0.5, h: Float = 1.02
        m.paint(.stoneWarm, 3)
        m.box([w, h, w], at: xf(0, h / 2, -0.06), radius: 0.012)
        m.paint(.stoneDark, 3)
        m.box([w + 0.07, 0.06, w + 0.07], at: xf(0, h, -0.06), radius: 0.012)
        for side in 0..<4 {
            m.with(xf(0, 0, -0.06, yaw: Float(side) * .pi / 2)) { m in
                teeth(&m, at: xf(0, h + 0.03, w / 2 + 0.005), length: w + 0.06, thick: 0.06, swatch: .stoneWarm, size: 0.075)
                blocks(&m, &rng, at: xf(0, 0.3, w / 2), w: w - 0.1, h: h - 0.36, count: 9, swatch: .stoneWarm)
                for x: Float in [-0.12, 0.12] { slit(&m, at: xf(x, 0.66, w / 2 + 0.004), h: 0.1) }
            }
        }
        m.paint(.red, 3)
        m.box([0.13, 0.3, 0.01], at: xf(0, 0.68, w / 2 - 0.05))
        m.paint(.yellow, 3)
        m.cylinder(0.035, height: 0.012, at: xf(0, 0.72, w / 2 - 0.048, pitch: .pi / 2), segments: 12)
        // Two gate towers at the front, flat-topped for now.
        for s: Float in [-1, 1] {
            tower(&m, &rng, x: s * 0.4, z: 0.4, radius: 0.12, height: 0.52, wall: .stone, roof: nil, trim: .stoneDark)
            markers.append(banner(&m, at: [s * 0.4, 0.55, 0.4], pole: 0.2, scale: 1.5))
        }
        gate(&m, z: 0.455, w: 0.2, h: 0.24, swatch: .woodDark, trim: .stoneWarm)
        markers.append(banner(&m, at: [0, h + 0.03, -0.06], pole: 0.36, scale: 2.4))
    }

    /// Levels 5 to 8: four towers around a great one. Each level is taller, and the roofs go red, blue, then gold.
    private static func castle(_ m: inout IslandMesh, _ rng: inout IslandRandom, level: Int, markers: inout [Entity]) {
        let grown = Float(min(level, 8) - 5)
        let wall: IslandSwatch = level >= 8 ? .white : level == 7 ? .plaster : level == 6 ? .stoneWarm : .stone
        let tops: IslandSwatch = level >= 7 ? .yellow : level == 6 ? .seaBlue : .red
        let trim: IslandSwatch = level >= 7 ? .brass : .stoneDark
        let half: Float = 0.42
        footing(&m, w: 1.02, d: 1.02, swatch: level >= 7 ? .stoneWarm : .stoneDark)
        curtain(&m, &rng, half: half, h: 0.32 + grown * 0.02, wall: wall)

        // The hall inside the walls.
        let bodyH: Float = 0.62 + grown * 0.07, w: Float = 0.5
        m.paint(wall, 3)
        m.box([w, bodyH, w], at: xf(0, bodyH / 2, -0.04), radius: 0.012)
        m.paint(trim, 3)
        m.box([w + 0.05, 0.04, w + 0.05], at: xf(0, bodyH, -0.04), radius: 0.01)
        for side in 0..<4 {
            m.with(xf(0, 0, -0.04, yaw: Float(side) * .pi / 2)) { m in
                teeth(&m, at: xf(0, bodyH + 0.02, w / 2), length: w + 0.04, thick: 0.05, swatch: wall, size: 0.065)
                for x: Float in [-0.14, 0, 0.14] { slit(&m, at: xf(x, bodyH - 0.14, w / 2 + 0.004), h: 0.1, trim: trim) }
            }
        }

        // The great tower.
        let great: Float = 1.02 + grown * 0.17, r: Float = 0.165 + grown * 0.008
        tower(&m, &rng, x: 0, z: -0.06, radius: r, height: great, wall: wall, roof: tops, trim: trim)
        // Banners down its front.
        m.paint(level >= 7 ? .red : tops, 3)
        m.box([0.1, 0.24, 0.01], at: xf(0, great - 0.3, r - 0.06 + 0.004))

        // Corner towers, front pair lower so the great tower always stands clear.
        for x: Float in [-1, 1] { for z: Float in [-1, 1] {
            let h = (z > 0 ? 0.56 : 0.7) + grown * 0.06
            tower(&m, &rng, x: x * half, z: z * half, radius: 0.115, height: h, wall: wall, roof: tops, trim: trim)
            if level >= 6 || z > 0 { markers.append(banner(&m, at: [x * half, h + 0.05 + 0.115 * 2.5, z * half], pole: 0.12, scale: 1.3)) }
        } }

        // From level 6, four slim turrets grow out of the hall's own corners.
        if level >= 6 {
            for x: Float in [-1, 1] { for z: Float in [-1, 1] {
                tower(&m, &rng, x: x * w / 2, z: z * w / 2 - 0.04, radius: 0.06, height: bodyH + 0.16 + grown * 0.03, wall: wall, roof: tops, trim: trim, base: bodyH - 0.2)
            } }
        }

        // The gatehouse.
        m.paint(wall, 4)
        m.box([0.34, 0.42, 0.14], at: xf(0, 0.17, half + 0.02), radius: 0.012)
        teeth(&m, at: xf(0, 0.38, half + 0.06), length: 0.34, thick: 0.05, swatch: wall)
        gate(&m, z: half + 0.095, w: 0.19, h: 0.25, swatch: level >= 7 ? .red : .woodDark, trim: trim)
        if level >= 7 {
            m.paint(.brass, 5)
            for x: Float in [-0.13, 0.13] { m.sphere(0.03, at: xf(x, 0.44, half + 0.06), segments: 10, rings: 6) }
        }

        let tip = great + 0.05 + r * 2.5
        if level >= 8 {
            // A crown around the spire, and a light on top that never goes out.
            let y = great + 0.2
            m.paint(.brass, 5)
            m.torus(r * 1.02, 0.02, at: xf(0, y, -0.06), segments: 24, sides: 6)
            for k in 0..<8 {
                let a = Float(k) / 8 * 2 * .pi
                m.paint(.brass, 5)
                m.cylinder(0.024, 0, height: 0.13, at: xf(sin(a) * r * 1.02, y, cos(a) * r * 1.02 - 0.06), segments: 6)
                m.paint(k % 2 == 0 ? .red : .seaBlue, 4)
                m.sphere(0.018, at: xf(sin(a) * r * 1.14, y, cos(a) * r * 1.14 - 0.06), segments: 6, rings: 4)
            }
            m.glow()
            m.sphere(0.06, at: xf(0, tip + 0.05, -0.06), segments: 12, rings: 8)
        } else {
            markers.append(banner(&m, at: [0, tip, -0.06], pole: 0.2, scale: 2.2))
        }
        markers.append(chimney(&m, at: [0.14, bodyH + 0.02, -0.2], height: 0.14, swatch: wall))
    }
}
