import RealityKit
import UIKit

/// Hand-made toy harbor pieces, built in code (no assets to ship or load). One unit is one meter; the
/// island is about five across. Each piece is merged into one mesh on the shared palette materials, with
/// a few named child entities the scene animates: "smoke" (chimney tops), "blades", "flag", "body".
/// Every wobble, colour and prop comes from a seed (the placement id), so the same history always
/// builds the same harbor.
@MainActor
enum HarborModels {
    typealias Palette = IslandSwatch

    /// Where a piece stands, so its yard props can follow the ground and stay out of the water.
    struct Site {
        var seed: String
        var position: SIMD3<Float> = .zero
        var yaw: Float = 0
        var ground: (SIMD2<Float>) -> Float? = { _ in nil }

        /// Ground height under a point given in the piece's own frame, relative to the piece, or nil over water.
        func groundY(_ local: SIMD2<Float>) -> Float? {
            let c = cos(yaw), s = sin(yaw)
            let world = SIMD2(position.x + local.x * c + local.y * s, position.z - local.x * s + local.y * c)
            guard let h = ground(world) else { return nil }
            return h - position.y
        }
    }

    static func marker(_ name: String, _ position: SIMD3<Float>) -> Entity {
        let entity = Entity()
        entity.name = name
        entity.position = position
        return entity
    }

    static func finish(_ mesh: IslandMesh, _ markers: [Entity] = [], name: String) -> Entity {
        let root = Entity()
        root.name = name
        // Flat ground pieces stay unlined. Buildings, walls and props get a drawn edge.
        let plain: Set<String> = ["road", "plot", "boards", "shark", "crate", "scaffold", "branch", "upgrade-frame"]
        if plain.contains(name) {
            root.addChild(mesh.entity(name: name + "-mesh"))
        } else {
            root.addChild(mesh.outlined(name: name + "-mesh"))
        }
        markers.forEach { root.addChild($0) }
        return root
    }

    // MARK: World

    static func islet(_ branch: HarborBranch, founder: HarborFounder?) -> Entity { IslandTerrain.islet(branch, founder: founder) }

    // MARK: Building blocks

    /// Walls standing on y0, with a triangular gable on top whose ridge runs along z (front faces +z).
    static func house(_ m: inout IslandMesh, w: Float, d: Float, h: Float, y0: Float, rise: Float, wall: IslandSwatch, shade: Int, gable: IslandSwatch? = nil) {
        m.paint(wall, shade)
        m.box([w, h, d], at: xf(0, y0 + h / 2, 0), radius: 0.004)
        // A darker course at the foot, posts at the corners, and a board under the eaves.
        m.paint(wall, max(shade - 2, 0))
        m.box([w + 0.012, 0.028, d + 0.012], at: xf(0, y0 + 0.014, 0), radius: 0.002)
        m.paint(.woodDark, 2)
        for x: Float in [-1, 1] { for z: Float in [-1, 1] {
            m.box([0.022, h, 0.022], at: xf(x * (w / 2 - 0.004), y0 + h / 2, z * (d / 2 - 0.004)), radius: 0.002)
        } }
        m.box([w + 0.02, 0.016, d + 0.02], at: xf(0, y0 + h - 0.004, 0), radius: 0.002)
        m.paint(gable ?? wall, shade)
        let polygon: [SIMD2<Float>] = [[-w / 2 + 0.004, 0], [w / 2 - 0.004, 0], [0, rise]]
        m.prism(polygon, depth: d - 0.008, at: xf(0, y0 + h - 0.002, 0))
    }

    /// Rows of overlapping slabs down each side of a ridge that runs along z. `thick` and `round` set the
    /// material: chunky soft thatch, thin crisp slate, or wooden shakes.
    static func roof(
        _ m: inout IslandMesh,
        _ rng: inout IslandRandom,
        w: Float, d: Float, baseY: Float, rise: Float,
        swatch: IslandSwatch, rows: Int, overhang: Float = 0.05, thick: Float = 0.02, round: Float = 0.006,
        ridge: IslandSwatch? = nil
    ) {
        let half = w / 2
        let alpha = atan2(rise, half)
        let length = (half * half + rise * rise).squareRoot() + overhang
        let ridgeTop = SIMD2<Float>(0, baseY + rise)
        let depth = d + overhang * 1.6
        for side: Float in [-1, 1] {
            let dir = SIMD2<Float>(side * cos(alpha), -sin(alpha))
            let normal = SIMD2<Float>(side * sin(alpha), cos(alpha))
            for k in 0..<rows {
                let along = length * (Float(k) + 0.5) / Float(rows)
                let center = ridgeTop + dir * along + normal * (thick / 2 + Float(k) * thick * 0.18)
                let slab = length / Float(rows) * 1.32
                m.paint(swatch, rng.shade(1) + (k == rows - 1 ? -1 : 0))
                m.box(
                    [slab, thick, depth + rng.jitter(0.012)],
                    at: xf(center.x, center.y, rng.jitter(0.006), roll: -side * (alpha + 0.09)),
                    radius: round, bands: round > 0.01 ? 2 : 1
                )
            }
        }
        m.paint(ridge ?? .woodDark, 1)
        let cap = min(thick * 1.3, 0.045)
        m.box([cap, cap * 0.8, depth + 0.01], at: xf(0, baseY + rise + thick * 0.75, 0), radius: 0.002)
    }

    /// A glowing window on a wall facing +z in `frame`.
    static func window(_ m: inout IslandMesh, _ rng: inout IslandRandom, at frame: float4x4, w: Float = 0.07, h: Float = 0.075, trim: IslandSwatch = .paper, shutters: IslandSwatch? = nil, flowers: Bool = false) {
        m.with(frame) { m in
            m.paint(trim)
            m.box([w + 0.022, h + 0.022, 0.01], at: xf(0, 0, 0), radius: 0.003)
            m.glow()
            m.box([w, h, 0.008], at: xf(0, 0, 0.004))
            m.paint(trim)
            m.box([0.008, h, 0.006], at: xf(0, 0, 0.009))
            m.box([w, 0.008, 0.006], at: xf(0, 0, 0.009))
            m.box([w + 0.032, 0.012, 0.026], at: xf(0, -h / 2 - 0.012, 0.01), radius: 0.003)
            if let shutters {
                m.paint(shutters, rng.shade(1))
                for x: Float in [-1, 1] {
                    m.box([w * 0.5, h + 0.012, 0.008], at: xf(x * (w * 0.75 + 0.014), 0, 0.006), radius: 0.002)
                }
            }
            if flowers {
                m.paint(.wood)
                m.box([w + 0.02, 0.022, 0.024], at: xf(0, -h / 2 - 0.03, 0.016), radius: 0.003)
                let color = rng.pick([IslandSwatch.pink, .red, .yellow, .white, .lavender])
                for k in 0..<4 {
                    m.paint(k % 2 == 0 ? .leaf : color, rng.shade(1))
                    m.sphere(0.012, at: xf(-w / 2 + Float(k) * w / 3, -h / 2 - 0.014, 0.018), segments: 6, rings: 3)
                }
            }
        }
    }

    static func door(_ m: inout IslandMesh, at frame: float4x4, w: Float = 0.085, h: Float = 0.14, swatch: IslandSwatch = .woodDark, step: IslandSwatch = .stone) {
        m.with(frame) { m in
            m.paint(swatch)
            m.box([w, h, 0.012], at: xf(0, h / 2, 0), radius: 0.004)
            m.paint(swatch, 1)
            m.box([w * 0.9, 0.008, 0.006], at: xf(0, h * 0.35, 0.007))
            m.box([w * 0.9, 0.008, 0.006], at: xf(0, h * 0.75, 0.007))
            m.paint(.brass)
            m.sphere(0.006, at: xf(w * 0.3, h * 0.5, 0.01), segments: 5, rings: 3)
            m.paint(step, 2)
            m.box([w + 0.04, 0.02, 0.05], at: xf(0, 0.006, 0.026), radius: 0.006)
        }
    }

    static func chimney(_ m: inout IslandMesh, at p: SIMD3<Float>, height: Float, swatch: IslandSwatch = .stone) -> Entity {
        m.paint(swatch, 2)
        m.box([0.065, height, 0.065], at: xf(p + SIMD3(0, height / 2, 0)), radius: 0.008)
        m.paint(swatch, 1)
        m.box([0.08, 0.02, 0.08], at: xf(p + SIMD3(0, height, 0)), radius: 0.005)
        m.paint(.ink, 3)
        m.box([0.04, 0.006, 0.04], at: xf(p + SIMD3(0, height + 0.01, 0)))
        return marker("smoke", p + SIMD3(0, height + 0.03, 0))
    }

    // MARK: Yards

    enum YardStyle { case fisher, builder, ranger, market, work }

    static func yardStyle(_ founder: HarborFounder?) -> YardStyle {
        switch founder {
        case .builder: .builder
        case .ranger: .ranger
        default: .fisher
        }
    }

    /// A few seeded props around a building's footprint, kept off the path to its door (+z).
    static func yard(_ m: inout IslandMesh, _ rng: inout IslandRandom, site: Site, style: YardStyle, count: Int, radius: ClosedRange<Float> = 0.27...0.34) {
        let start = rng.range(0, 2 * .pi)
        var placed = 0
        for k in 0..<(count + 3) where placed < count {
            let a = start + Float(k) * 2.3
            let facing = atan2(sin(a), cos(a))
            if abs(facing - .pi / 2) < 0.55 { continue }
            let r = rng.range(radius.lowerBound, radius.upperBound)
            let p = SIMD2(cos(a) * r, sin(a) * r)
            guard let y = site.groundY(p), y > -0.06, y < 0.08 else { continue }
            let base = SIMD3(p.x, y, p.y)
            placed += 1
            let roll = rng.pick(8)
            switch style {
            case .fisher:
                switch roll {
                case 0, 1: m.barrel(base, rng: &rng); if rng.chance(0.5) { m.barrel(base + SIMD3(0.06, 0, 0.03), size: 0.85, rng: &rng) }
                case 2: m.netPile(base, rng: &rng)
                case 3: m.basket(base, rng: &rng)
                case 4: m.crate(base, size: 0.08, yaw: rng.range(0, 1.5), rng: &rng, fish: true)
                case 5: m.lantern(base, height: 0.26)
                case 6: m.fence(from: base, to: base + SIMD3(-sin(a) * 0.2, 0, cos(a) * 0.2), rng: &rng, swatch: .driftwood)
                default: m.flowers(base, rng: &rng)
                }
            case .builder:
                switch roll {
                case 0, 1: m.pottedPlant(base, rng: &rng); m.pottedPlant(base + SIMD3(0.05, 0, 0.02), rng: &rng)
                case 2, 3: m.flowers(base, rng: &rng)
                case 4: m.bush(base, size: 0.055, rng: &rng, flowers: true)
                case 5: m.lantern(base, height: 0.28)
                case 6: m.crate(base, size: 0.08, yaw: rng.range(0, 1.5), rng: &rng)
                default:
                    m.paint(.stoneWarm, rng.shade(2))
                    m.box([0.16, 0.05, 0.06], at: xf(base + SIMD3(0, 0.02, 0), yaw: -a + .pi / 2), radius: 0.015)
                }
            case .ranger:
                switch roll {
                case 0, 1: m.firewood(base, yaw: rng.range(0, 3), rng: &rng)
                case 2:
                    m.paint(.wood, 2)
                    m.cylinder(0.04, 0.036, height: 0.05, at: xf(base), segments: 8)
                    m.paint(.woodLight, 4)
                    m.cylinder(0.034, height: 0.052, at: xf(base), segments: 8)
                case 3: m.mushroom(base, rng: &rng); m.mushroom(base + SIMD3(0.02, 0, 0.02), rng: &rng)
                case 4: m.bush(base, size: 0.06, rng: &rng)
                case 5: m.lantern(base, height: 0.26)
                case 6: m.barrel(base, rng: &rng)
                default: m.tuft(base, rng: &rng); m.flowers(base + SIMD3(0.04, 0, 0), rng: &rng)
                }
            case .market:
                switch roll {
                case 0, 1, 2: m.crate(base, size: 0.08, yaw: rng.range(0, 1.5), rng: &rng, fish: rng.chance(0.5))
                case 3, 4: m.barrel(base, rng: &rng)
                case 5: m.basket(base, rng: &rng)
                default: m.flowers(base, rng: &rng)
                }
            case .work:
                switch roll {
                case 0, 1: m.crate(base, size: 0.08, yaw: rng.range(0, 1.5), rng: &rng)
                case 2, 3: m.barrel(base, rng: &rng, tipped: rng.chance(0.3))
                case 4: m.firewood(base, yaw: rng.range(0, 3), rng: &rng)
                default: m.tuft(base, rng: &rng)
                }
            }
        }
    }

    // MARK: Projects

    static func project(_ kind: HarborProject.Kind, founder: HarborFounder? = nil, site: Site, roof: IslandSwatch? = nil) -> Entity {
        switch kind {
        case .pier: return pier(planks: 12, of: 12, seed: site.seed)
        case .netRack: return netRack(site, founder: founder)
        case .hut:
            switch founder {
            case .builder: return stoneHouse(site, roof: roof)
            case .ranger: return treehouse(site, roof: roof)
            default: return cottage(site, roof: roof)
            }
        case .rowboat, .fishingBoat, .sailboat: return boat(kind, seed: site.seed)
        case .dryingRack: return dryingRack(site, founder: founder)
        case .market: return market(site, awning: .red)
        case .boardwalk:
            switch founder {
            case .builder: return pavedRoad(site)
            case .ranger: return boardwalk(site, logs: true)
            default: return boardwalk(site, logs: false)
            }
        case .quarry: return quarry(site)
        case .lumberCamp: return lumberCamp(site)
        case .homeUpgrade: return home(level: 2, founder: founder, site: site)
        // Drawn by name, see `feature(_:site:)`.
        case .feature: return Entity()
        }
    }

    /// Fisher's cottage: painted planks, a fat thatch roof, a smoking chimney.
    static func cottage(_ site: Site, roof color: IslandSwatch? = nil) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        let wall = rng.pick([IslandSwatch.woodLight, .paper, .seafoam, .woodLight, .driftwood, .seaBlue])
        let shade = rng.shade(1) + (wall == .seaBlue ? 2 : 0)
        let w: Float = 0.36, d: Float = 0.3, h: Float = 0.22, y0: Float = 0.05
        m.paint(.stoneDark, 3)
        m.box([w + 0.05, y0 + 0.04, d + 0.05], at: xf(0, (y0 - 0.04) / 2, 0), radius: 0.02, bands: 2)
        house(&m, w: w, d: d, h: h, y0: y0, rise: 0.17, wall: wall, shade: shade)
        // Board seams and corner posts.
        m.paint(wall, shade - 2)
        for k in 0..<5 {
            let x = -w / 2 + 0.06 + Float(k) * (w - 0.12) / 4
            m.box([0.006, h - 0.02, 0.004], at: xf(x, y0 + h / 2, d / 2 + 0.002))
        }
        m.paint(.woodDark, rng.shade(1))
        for x: Float in [-1, 1] { for z: Float in [-1, 1] {
            m.box([0.028, h + 0.01, 0.028], at: xf(x * w / 2, y0 + h / 2, z * d / 2), radius: 0.006)
        } }
        roof(&m, &rng, w: w, d: d, baseY: y0 + h - 0.01, rise: 0.19, swatch: color ?? .thatch, rows: 3, overhang: 0.06, thick: 0.05, round: 0.022, ridge: color ?? .thatchDark)
        door(&m, at: xf(-0.06, y0, d / 2 + 0.006))
        window(&m, &rng, at: xf(0.09, y0 + 0.12, d / 2 + 0.005), shutters: rng.chance(0.5) ? .red : nil, flowers: rng.chance(0.6))
        window(&m, &rng, at: xf(w / 2 + 0.005, y0 + 0.12, 0, yaw: .pi / 2))
        window(&m, &rng, at: xf(-w / 2 - 0.005, y0 + 0.12, 0, yaw: -.pi / 2))
        // Little round window in the gable.
        m.paint(.paper)
        m.cylinder(0.026, height: 0.008, at: xf(0, y0 + h + 0.07, d / 2 - 0.002, pitch: .pi / 2), segments: 10)
        m.glow()
        m.cylinder(0.018, height: 0.01, at: xf(0, y0 + h + 0.07, d / 2, pitch: .pi / 2), segments: 10)
        m.lantern(SIMD3(-0.14, y0, d / 2 + 0.03), height: 0.17)
        if rng.chance(0.75) {
            markers.append(chimney(&m, at: SIMD3(0.1, y0 + h + 0.04, -0.07), height: 0.17, swatch: .stone))
        }
        if rng.chance(0.5) {
            // A net hung up to dry on the side wall.
            m.paint(.rope, 4)
            m.box([0.006, 0.12, 0.16], at: xf(-w / 2 - 0.006, y0 + 0.1, 0.02), radius: 0.003)
        }
        yard(&m, &rng, site: site, style: .fisher, count: 3)
        return finish(m, markers, name: "cottage")
    }

    /// Builder's stone house: dressed stone with quoins, slate (sometimes clay) roof, flower boxes.
    static func stoneHouse(_ site: Site, roof color: IslandSwatch? = nil) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        let wall = rng.pick([IslandSwatch.stoneWarm, .plaster, .stoneWarm, .stone])
        let w: Float = 0.38, d: Float = 0.32, h: Float = 0.3, y0: Float = 0.03
        m.paint(.stoneDark, 2)
        m.box([w + 0.04, y0 + 0.04, d + 0.04], at: xf(0, (y0 - 0.04) / 2, 0), radius: 0.01)
        house(&m, w: w, d: d, h: h, y0: y0, rise: 0.16, wall: wall, shade: rng.shade(1))
        // Quoins up every corner.
        for x: Float in [-1, 1] { for z: Float in [-1, 1] {
            for k in 0..<5 {
                let big = k % 2 == 0
                m.paint(.stone, rng.shade(2) - 1)
                m.box([big ? 0.05 : 0.034, 0.05, big ? 0.034 : 0.05], at: xf(x * (w / 2 - 0.008), y0 + 0.03 + Float(k) * 0.058, z * (d / 2 - 0.008)), radius: 0.006)
            }
        } }
        let clay = rng.chance(0.3)
        roof(&m, &rng, w: w, d: d, baseY: y0 + h - 0.01, rise: 0.2, swatch: color ?? (clay ? .terracotta : .slate), rows: 5, overhang: 0.04, thick: 0.018, round: 0.005, ridge: color ?? (clay ? .terracotta : .slateDark))
        let shutters = rng.pick([IslandSwatch.seaBlue, .seafoam, .ink, .red])
        door(&m, at: xf(0, y0, d / 2 + 0.006), w: 0.09, h: 0.15, swatch: rng.pick([IslandSwatch.seaBlue, .woodDark, .red]))
        m.paint(.stone, 2)
        m.box([0.12, 0.02, 0.02], at: xf(0, y0 + 0.16, d / 2 + 0.008), radius: 0.004)
        for x: Float in [-0.12, 0.12] {
            window(&m, &rng, at: xf(x, y0 + 0.11, d / 2 + 0.005), w: 0.06, h: 0.07, shutters: shutters, flowers: true)
            window(&m, &rng, at: xf(x * 0.9, y0 + 0.235, d / 2 + 0.005), w: 0.055, h: 0.06, shutters: shutters)
        }
        window(&m, &rng, at: xf(w / 2 + 0.005, y0 + 0.17, 0, yaw: .pi / 2), w: 0.06, h: 0.07)
        window(&m, &rng, at: xf(-w / 2 - 0.005, y0 + 0.17, 0, yaw: -.pi / 2), w: 0.06, h: 0.07)
        window(&m, &rng, at: xf(0, y0 + h + 0.06, d / 2 - 0.003), w: 0.04, h: 0.045)
        markers.append(chimney(&m, at: SIMD3(-0.11, y0 + h + 0.05, -0.1), height: 0.2, swatch: .stone))
        yard(&m, &rng, site: site, style: .builder, count: 3)
        return finish(m, markers, name: "stoneHouse")
    }

    /// Ranger's treehouse: a log cabin on a platform round an old tree, with a ladder and a lantern.
    static func treehouse(_ site: Site, roof color: IslandSwatch? = nil) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        let deck: Float = 0.36
        m.paint(.woodDark, 3)
        m.lathe([[0, 0], [0.085, 0], [0.065, 0.08], [0.055, deck], [0.05, 0.75], [0, 0.76]], segments: 9)
        for k in 0..<4 {
            let a = Float(k) * 1.6 + rng.range(0, 0.5)
            m.rod(from: [cos(a) * 0.06, 0.05, sin(a) * 0.06], to: [cos(a) * 0.15, -0.01, sin(a) * 0.15], radius: 0.022, topRadius: 0.012, segments: 5)
        }
        m.paint(.wood, 3)
        m.cylinder(0.27, height: 0.03, at: xf(0, deck, 0), segments: 14)
        m.paint(.woodDark, 2)
        for k in 0..<10 {
            let a = Float(k) / 10 * 2 * .pi
            m.box([0.014, 0.08, 0.014], at: xf(cos(a) * 0.25, deck + 0.07, sin(a) * 0.25))
            if k % 2 == 0 {
                m.rod(from: [cos(a) * 0.08, deck - 0.12, sin(a) * 0.08], to: [cos(a) * 0.22, deck, sin(a) * 0.22], radius: 0.01, segments: 4)
            }
        }
        m.torus(0.25, 0.008, at: xf(0, deck + 0.11, 0), segments: 20, sides: 4)
        // Log cabin.
        let cw: Float = 0.26, cd: Float = 0.2, ch: Float = 0.16, cy = deck + 0.03
        for k in 0..<4 {
            let y = cy + 0.02 + Float(k) * 0.038
            m.paint(.wood, rng.shade(2))
            for z: Float in [-1, 1] { m.cylinder(0.02, height: cw + 0.04, at: xf(-cw / 2 - 0.02, y, z * cd / 2, roll: -.pi / 2), segments: 6) }
            m.paint(.wood, rng.shade(2))
            for x: Float in [-1, 1] { m.cylinder(0.02, height: cd + 0.04, at: xf(x * cw / 2, y + 0.019, -cd / 2 - 0.02, pitch: .pi / 2), segments: 6) }
        }
        m.paint(.woodLight, 2)
        m.box([cw - 0.01, ch, cd - 0.01], at: xf(0, cy + ch / 2, 0))
        house(&m, w: cw, d: cd, h: 0, y0: cy + ch, rise: 0.11, wall: .wood, shade: 2)
        roof(&m, &rng, w: cw, d: cd, baseY: cy + ch - 0.005, rise: 0.12, swatch: color ?? .woodDark, rows: 4, overhang: 0.05, thick: 0.02, round: 0.006, ridge: color ?? .wood)
        door(&m, at: xf(-0.05, cy, cd / 2 + 0.022), w: 0.07, h: 0.12, step: .wood)
        window(&m, &rng, at: xf(0.07, cy + 0.09, cd / 2 + 0.022), w: 0.055, h: 0.055, trim: .woodLight, shutters: .seafoam)
        window(&m, &rng, at: xf(cw / 2 + 0.022, cy + 0.09, 0, yaw: .pi / 2), w: 0.05, h: 0.05, trim: .woodLight)
        // Canopy above and behind.
        for k in 0..<5 {
            let a = Float(k) * 1.3 + rng.range(0, 0.4)
            m.paint(k % 2 == 0 ? .leaf : .forest, rng.shade(2))
            m.sphere(rng.range(0.15, 0.2), at: xf(cos(a) * 0.14, 0.86 + rng.range(0, 0.1), sin(a) * 0.12 - 0.08), scale: [1, 0.82, 1], segments: 10, rings: 6)
        }
        // Ladder down to the ground.
        m.paint(.woodLight, 2)
        let lx: Float = 0.2, lz: Float = 0.2
        for side: Float in [-0.035, 0.035] {
            m.rod(from: [lx + side, 0, lz + 0.06], to: [lx + side, deck + 0.02, lz - 0.02], radius: 0.008, segments: 4)
        }
        for k in 0..<5 {
            let t = (Float(k) + 0.5) / 5
            m.box([0.07, 0.008, 0.008], at: xf(lx, t * deck, lz + 0.06 - t * 0.08))
        }
        m.lantern(SIMD3(-0.18, deck + 0.03, 0.14), height: 0.16)
        if rng.chance(0.6) {
            markers.append(chimney(&m, at: SIMD3(0.07, cy + ch + 0.02, -0.06), height: 0.12, swatch: .stoneDark))
        }
        yard(&m, &rng, site: site, style: .ranger, count: 3, radius: 0.24...0.32)
        return finish(m, markers, name: "treehouse")
    }

    static func pavedRoad(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        for i in 0..<8 {
            for j in 0..<4 {
                let x = -0.32 + Float(i) * 0.09 + (j % 2 == 0 ? 0 : 0.045)
                guard x < 0.34 else { continue }
                let z = -0.12 + Float(j) * 0.08
                let y = (site.groundY([x, z]) ?? 0) + 0.008
                m.paint(rng.chance(0.3) ? .stoneDark : .stone, rng.shade(2))
                m.box([0.08, 0.03, 0.07], at: xf(x + rng.jitter(0.005), y, z + rng.jitter(0.005), yaw: rng.jitter(0.12)), radius: 0.012, bands: 2)
            }
        }
        for z: Float in [-0.17, 0.17] {
            for i in 0..<5 {
                let x = -0.3 + Float(i) * 0.15
                let y = (site.groundY([x, z]) ?? 0) + 0.01
                m.paint(.stoneWarm, rng.shade(1))
                m.box([0.14, 0.035, 0.03], at: xf(x, y, z, yaw: rng.jitter(0.05)), radius: 0.01)
            }
        }
        m.lantern(SIMD3(0.36, site.groundY([0.36, 0.2]) ?? 0, 0.2), height: 0.3)
        return finish(m, name: "road")
    }

    static func quarry(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        m.rock([-0.1, -0.02, -0.08], size: 0.2, rng: &rng, swatch: .stoneDark, squash: 0.9)
        m.rock([-0.24, -0.02, 0.04], size: 0.12, rng: &rng, swatch: .stone)
        m.rock([0.02, -0.02, -0.2], size: 0.1, rng: &rng)
        // Cut blocks stacked neatly.
        for k in 0..<6 {
            let row = k / 3, col = k % 3
            guard row == 0 || col < 2 else { continue }
            m.paint(.stone, rng.shade(2) + 1)
            m.box([0.1, 0.07, 0.08], at: xf(0.08 + Float(col) * 0.105 + Float(row) * 0.05, 0.035 + Float(row) * 0.072, 0.12, yaw: rng.jitter(0.08)), radius: 0.008)
        }
        // A pickaxe as tall as the rock face.
        m.with(xf(-0.1, 0, 0.15, yaw: 0.15, pitch: -0.12, roll: -0.42)) { m in
            m.paint(.woodLight, 2)
            m.rod(from: [0, 0, 0], to: [0, 0.44, 0], radius: 0.017, topRadius: 0.02, segments: 8)
            m.paint(.iron)
            m.box([0.05, 0.055, 0.05], at: xf(0, 0.42, 0), radius: 0.008)
            m.paint(.silver, 2)
            for s: Float in [-1, 1] {
                m.rod(from: [0, 0.425, 0], to: [s * 0.11, 0.405, 0], radius: 0.024, topRadius: 0.02, segments: 7)
                m.rod(from: [s * 0.105, 0.407, 0], to: [s * 0.21, 0.335, 0], radius: 0.02, topRadius: 0.004, segments: 7)
            }
        }
        // Cart.
        m.paint(.wood)
        m.box([0.16, 0.05, 0.1], at: xf(0.18, 0.06, -0.12, yaw: 0.3), radius: 0.008)
        m.paint(.stone, 2)
        m.box([0.05, 0.03, 0.05], at: xf(0.18, 0.095, -0.12, yaw: 0.6), radius: 0.008)
        m.paint(.woodDark)
        for s: Float in [-1, 1] {
            m.cylinder(0.03, height: 0.012, at: xf(0.18 + s * 0.05 * cos(0.3), 0.03, -0.12 + s * 0.05 * sin(-0.3) + 0.055, pitch: .pi / 2), segments: 10)
        }
        yard(&m, &rng, site: site, style: .work, count: 1)
        return finish(m, name: "quarry")
    }

    static func lumberCamp(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        for row in 0..<3 {
            for i in 0..<(3 - row) {
                let p = SIMD3<Float>(-0.12 + Float(i) * 0.075 + Float(row) * 0.037, 0.036 + Float(row) * 0.064, -0.2)
                let len: Float = 0.38 + rng.jitter(0.03)
                m.paint(.wood, rng.shade(2))
                m.cylinder(0.035, height: len, at: xf(p, pitch: .pi / 2), segments: 8, caps: false)
                m.paint(.woodLight, 5)
                m.cylinder(0.034, height: 0.004, at: xf(p + SIMD3(0, 0, len), pitch: .pi / 2), segments: 8)
                m.cylinder(0.034, height: 0.004, at: xf(p + SIMD3(0, 0, -0.004), pitch: .pi / 2), segments: 8)
            }
        }
        // A great axe, left in the stump.
        m.with(xf(-0.13, 0, 0.13)) { m in
            m.paint(.wood, 2)
            m.cylinder(0.125, 0.11, height: 0.1, segments: 13)
            m.paint(.woodLight, 5)
            m.cylinder(0.104, height: 0.104, segments: 13)
            m.paint(.wood, 3)
            for r: Float in [0.035, 0.07] { m.torus(r, 0.003, at: xf(0, 0.104, 0), segments: 14, sides: 3) }
            m.with(xf(-0.02, 0.1, 0, yaw: 0.2, roll: -0.75)) { m in
                m.paint(.woodLight, 2)
                m.rod(from: [0.03, 0.07, 0], to: [0.03, 0.46, 0], radius: 0.015, topRadius: 0.019, segments: 8)
                m.paint(.red, 2)
                m.box([0.08, 0.075, 0.04], at: xf(0.03, 0.075, 0), radius: 0.006)
                m.paint(.silver, 3)
                m.prism([[-0.01, 0.045], [-0.01, 0.108], [-0.105, 0.145], [-0.12, 0.075], [-0.105, 0.005]], depth: 0.024)
            }
        }
        // Campfire.
        let fire = SIMD3<Float>(0.12, site.groundY([0.12, 0.18]) ?? 0, 0.18)
        for k in 0..<7 {
            let a = Float(k) / 7 * 2 * .pi
            m.rock(fire + SIMD3(cos(a) * 0.06, -0.01, sin(a) * 0.06), size: 0.022, rng: &rng)
        }
        m.paint(.woodDark)
        m.rod(from: fire + SIMD3(-0.04, 0, 0), to: fire + SIMD3(0.01, 0.04, 0), radius: 0.008, segments: 4)
        m.rod(from: fire + SIMD3(0.04, 0, 0.01), to: fire + SIMD3(0, 0.04, 0), radius: 0.008, segments: 4)
        m.glow()
        m.sphere(0.022, at: xf(fire + SIMD3(0, 0.02, 0)), scale: [1, 1.3, 1], segments: 6, rings: 4)
        markers.append(marker("smoke", fire + SIMD3(0, 0.06, 0)))
        return finish(m, markers, name: "lumberCamp")
    }

    // MARK: Side-quest branches

    static func branchBuild(_ branch: HarborBranch, tier: Int, site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        switch branch {
        case .shipyard:
            switch tier {
            case 0:
                m.paint(.woodDark)
                m.box([0.26, 0.025, 0.6], at: xf(0, 0.02, 0, pitch: -0.08), radius: 0.006)
                m.paint(.wood, 2)
                for x: Float in [-0.07, 0.07] { m.box([0.02, 0.02, 0.6], at: xf(x, 0.04, 0, pitch: -0.08)) }
                boatFrame(&m, ribs: 6, length: 0.48, at: xf(0, 0.08, 0, pitch: -0.08))
            case 1:
                shed(&m, &rng, w: 0.36, d: 0.3, roof: .terracotta)
            case 2:
                m.paint(.woodDark)
                m.box([0.04, 0.6, 0.04], at: xf(0, 0.3, 0), radius: 0.008)
                m.rod(from: [0, 0.58, 0], to: [0.3, 0.5, 0.05], radius: 0.012, segments: 5)
                m.rod(from: [0, 0.2, 0], to: [0.15, 0.54, 0.025], radius: 0.008, segments: 4)
                m.paint(.rope)
                m.rod(from: [0.28, 0.5, 0.05], to: [0.28, 0.28, 0.05], radius: 0.003, segments: 3)
                m.crate([0.28, 0.2, 0.05], size: 0.08, rng: &rng)
                m.paint(.stoneDark)
                m.box([0.16, 0.04, 0.16], at: xf(0, 0.02, 0), radius: 0.01)
            default:
                for k in 0..<4 {
                    m.paint(.woodLight, rng.shade(2))
                    m.box([0.4, 0.025, 0.06], at: xf(0, 0.015 + Float(k) * 0.027, -0.1 + Float(k % 2) * 0.03, yaw: rng.jitter(0.05)), radius: 0.004)
                }
                m.lantern([0.2, 0, 0.12], height: 0.3)
                m.barrel([-0.18, 0, 0.12], rng: &rng)
            }
            yard(&m, &rng, site: site, style: .work, count: 1, radius: 0.24...0.3)
        case .trainingGround:
            switch tier {
            case 0:
                m.paint(.sand, 4)
                m.cylinder(0.27, height: 0.015, at: xf(0, -0.002, 0), segments: 20)
                for k in 0..<4 {
                    let a = Float(k) * .pi / 2 + .pi / 4
                    m.paint(.woodDark)
                    m.cylinder(0.015, height: 0.2, at: xf(cos(a) * 0.24, 0, sin(a) * 0.24), segments: 6)
                    let b = a + .pi / 2
                    m.paint(.red, 3)
                    for y: Float in [0.1, 0.16] {
                        m.rod(from: [cos(a) * 0.24, y, sin(a) * 0.24], to: [cos(b) * 0.24, y, sin(b) * 0.24], radius: 0.005, segments: 4)
                    }
                }
            case 1:
                m.paint(.woodLight)
                m.cylinder(0.022, 0.016, height: 0.55, at: xf(0, 0, 0), segments: 7)
                m.paint(.rope)
                for k in 0..<6 { m.torus(0.022, 0.005, at: xf(0, 0.08 + Float(k) * 0.08, 0), segments: 8, sides: 3) }
                m.paint(.red)
                m.prism([[0, 0], [0.1, 0.03], [0, 0.06]], depth: 0.004, at: xf(0.015, 0.48, 0))
            case 2:
                m.paint(.woodDark)
                m.box([0.03, 0.34, 0.03], at: xf(-0.12, 0.17, 0))
                m.box([0.03, 0.34, 0.03], at: xf(0.12, 0.17, 0))
                m.box([0.3, 0.03, 0.03], at: xf(0, 0.34, 0))
                m.paint(.rope)
                m.rod(from: [0, 0.33, 0], to: [0, 0.26, 0], radius: 0.003, segments: 3)
                m.paint(.red, 2)
                m.lathe([[0, 0.12], [0.04, 0.13], [0.045, 0.2], [0.04, 0.26], [0, 0.265]], segments: 9)
            default:
                m.paint(.iron)
                for k in 0..<3 {
                    let p = SIMD3<Float>(-0.12 + Float(k) * 0.12, 0, 0.05)
                    m.sphere(0.035 + Float(k) * 0.006, at: xf(p + SIMD3(0, 0.035, 0)), segments: 8, rings: 5)
                    m.torus(0.022, 0.006, at: xf(p + SIMD3(0, 0.075, 0), pitch: .pi / 2), segments: 8, sides: 3)
                }
                m.paint(.wood)
                for k in 0..<2 { m.cylinder(0.025, height: 0.3, at: xf(-0.15, 0.025, -0.1 - Float(k) * 0.06, roll: -.pi / 2), segments: 7) }
            }
        case .market:
            let awning = [IslandSwatch.red, .seaBlue, .seafoam, .yellow][tier % 4]
            return market(site, awning: awning)
        }
        return finish(m, name: "branch")
    }

    static func boatFrame(_ m: inout IslandMesh, ribs: Int, length: Float, at frame: float4x4) {
        m.with(frame) { m in
            m.paint(.woodDark)
            m.box([0.025, 0.025, length], at: xf(0, 0, 0), radius: 0.006)
            m.paint(.woodLight)
            for k in 0..<ribs {
                let z = -length / 2 + 0.04 + Float(k) * (length - 0.08) / Float(max(ribs - 1, 1))
                let width = 0.2 * (1 - pow(abs(z) / (length * 0.6), 2))
                for s: Float in [-1, 1] {
                    m.rod(from: [0, 0, z], to: [s * width / 2, 0.06, z], radius: 0.006, segments: 4)
                    m.rod(from: [s * width / 2, 0.06, z], to: [s * width / 2 * 1.1, 0.13, z], radius: 0.006, segments: 4)
                }
            }
        }
    }

    static func shed(_ m: inout IslandMesh, _ rng: inout IslandRandom, w: Float, d: Float, roof roofSwatch: IslandSwatch) {
        m.paint(.woodDark)
        for x: Float in [-1, 1] { for z: Float in [-1, 1] {
            m.box([0.03, 0.22, 0.03], at: xf(x * w / 2, 0.11, z * d / 2), radius: 0.006)
        } }
        m.paint(.wood, rng.shade(1))
        m.box([w, 0.2, 0.015], at: xf(0, 0.11, -d / 2))
        m.box([0.015, 0.2, d], at: xf(-w / 2, 0.11, 0))
        m.paint(.woodLight)
        m.box([w + 0.03, 0.03, d + 0.03], at: xf(0, 0.015, 0), radius: 0.006)
        house(&m, w: w, d: d, h: 0, y0: 0.22, rise: 0.12, wall: .wood, shade: 2)
        roof(&m, &rng, w: w, d: d, baseY: 0.215, rise: 0.13, swatch: roofSwatch, rows: 4, overhang: 0.05, thick: 0.02, round: 0.006)
        m.crate([0.08, 0.03, -0.05], size: 0.08, rng: &rng)
        m.paint(.woodLight, 2)
        m.box([0.2, 0.04, 0.08], at: xf(-0.06, 0.07, 0.02), radius: 0.006)
    }

    /// The pier grows plank by plank out over the water (+z).
    static func pier(planks: Int, of total: Int, seed: String = "pier") -> Entity {
        var rng = IslandRandom(seed)
        var m = IslandMesh()
        let length = HarborLayout.pierLength
        let step = length / Float(max(total, 1))
        let laid = min(planks, total)
        for i in 0..<total {
            // Draw the jitter for every plank so a growing pier never reshuffles the ones already laid.
            let yaw = rng.jitter(0.035), y = rng.jitter(0.004), shade = rng.shade(2), dx = rng.jitter(0.015)
            guard i < laid else { continue }
            let z = Float(i) * step + step / 2
            m.paint(rng.chance(0.15) ? .driftwood : .wood, shade)
            m.box([0.4, 0.03, step * 0.84], at: xf(dx, y, z, yaw: yaw), radius: 0.006)
        }
        let reach = Float(laid) * step
        if reach > 0 {
            m.paint(.woodDark, 2)
            for x: Float in [-0.12, 0.12] { m.box([0.035, 0.035, reach], at: xf(x, -0.035, reach / 2)) }
        }
        let posts = Int(reach / 0.5) + (laid > 0 ? 1 : 0)
        for i in 0..<posts {
            let z = min(Float(i) * 0.5, max(reach - 0.03, 0))
            for side: Float in [-0.19, 0.19] {
                m.paint(.woodDark, rng.shade(1))
                m.cylinder(0.026, 0.024, height: 0.5, at: xf(side, -0.42, z), segments: 7)
                m.paint(.rope)
                m.torus(0.027, 0.006, at: xf(side, 0.0, z), segments: 8, sides: 3)
            }
        }
        if laid >= total {
            m.bollard([0.16, 0.015, reach - 0.08])
            m.bollard([-0.16, 0.015, reach - 0.08])
            m.lantern([-0.17, 0.015, reach - 0.3], height: 0.32)
            m.lifeRing([0.205, 0.02, 0.5], facingYaw: .pi / 2)
            m.netPile([0.1, 0.015, 0.3], rng: &rng)
            m.crate([-0.1, 0.015, 0.75], size: 0.08, rng: &rng, fish: true)
        }
        return finish(m, name: "pier")
    }

    static func netRack(_ site: Site, founder: HarborFounder?) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        m.paint(.woodDark)
        for x: Float in [-0.21, 0.21] {
            m.cylinder(0.018, 0.015, height: 0.34, at: xf(x, 0, 0), segments: 6)
        }
        m.paint(.wood)
        m.cylinder(0.012, height: 0.48, at: xf(-0.24, 0.31, 0, roll: -.pi / 2), segments: 6)
        // A sagging net of knotted strands, with floats along the bottom.
        m.paint(.canvas, 3 + rng.shade(1))
        let columns = 8, rows = 5
        func netPoint(_ i: Int, _ j: Int) -> SIMD3<Float> {
            let u = Float(i) / Float(columns - 1), v = Float(j) / Float(rows - 1)
            let sag = 0.03 * sin(u * .pi) * v
            return [-0.19 + u * 0.38, 0.3 - v * 0.2 - sag, 0.004 + 0.01 * sin(u * 6)]
        }
        for i in 0..<columns {
            for j in 0..<(rows - 1) { m.rod(from: netPoint(i, j), to: netPoint(i, j + 1), radius: 0.005, segments: 3) }
        }
        for j in 1..<rows {
            for i in 0..<(columns - 1) { m.rod(from: netPoint(i, j), to: netPoint(i + 1, j), radius: 0.005, segments: 3) }
        }
        for i in stride(from: 1, to: columns, by: 2) {
            m.paint(i % 4 == 1 ? .red : .white)
            m.sphere(0.026, at: xf(netPoint(i, rows - 1) - SIMD3(0, 0.012, 0)), segments: 6, rings: 4)
        }
        // Two big ones still tangled in it.
        for (x, y, roll, swatch) in [(-0.07, 0.215, 1.2, IslandSwatch.seaBlue), (0.09, 0.16, -1.35, .silver)] as [(Float, Float, Float, IslandSwatch)] {
            m.with(xf(x, y, 0.03, roll: roll)) { m in fish(&m, at: .zero, swatch: swatch, shade: 4, size: 3.4) }
        }
        m.basket([-0.14, 0, 0.12], rng: &rng)
        yard(&m, &rng, site: site, style: yardStyle(founder), count: 1, radius: 0.28...0.32)
        return finish(m, name: "netRack")
    }

    static func fish(_ m: inout IslandMesh, at p: SIMD3<Float>, swatch: IslandSwatch, shade: Int, size: Float = 1) {
        m.paint(swatch, shade)
        m.sphere(0.022 * size, at: xf(p), scale: [0.45, 1.3, 0.25], segments: 7, rings: 4)
        m.prism([[-0.014 * size, 0], [0.014 * size, 0], [0, 0.016 * size]], depth: 0.005 * size, at: xf(p - SIMD3(0, 0.04 * size, 0), roll: .pi))
    }

    static func dryingRack(_ site: Site, founder: HarborFounder?) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        m.paint(.woodDark)
        for x: Float in [-0.21, 0.21] {
            m.rod(from: [x, 0, -0.07], to: [x, 0.3, 0], radius: 0.012, segments: 5)
            m.rod(from: [x, 0, 0.07], to: [x, 0.3, 0], radius: 0.012, segments: 5)
        }
        m.paint(.wood)
        m.cylinder(0.013, height: 0.5, at: xf(-0.25, 0.3, 0, roll: -.pi / 2), segments: 6)
        for i in 0..<4 {
            let x = -0.15 + Float(i) * 0.1
            m.paint(.rope)
            m.rod(from: [x, 0.3, 0], to: [x, 0.25, 0], radius: 0.004, segments: 3)
            // Hung by the tail, side on, and fat enough to know for a fish from across the bay.
            m.with(xf(x, 0.15, 0.004, yaw: 0.3)) { m in
                m.paint(i % 2 == 0 ? .fish : .seaBlue, 3)
                m.sphere(0.04, scale: [0.95, 1.75, 0.55], segments: 12, rings: 8)
                m.prism([[-0.042, 0.055], [0.042, 0.055], [0, -0.012]], depth: 0.012, at: xf(0, 0.07, 0))
                m.paint(.canvas, 4)
                m.sphere(0.033, at: xf(0.011, -0.006, 0), scale: [0.8, 1.6, 0.72], segments: 10, rings: 7)
                for s: Float in [-1, 1] {
                    m.paint(.white, 5)
                    m.sphere(0.012, at: xf(-0.006, -0.04, s * 0.017), scale: [1, 1, 0.6], segments: 7, rings: 5)
                    m.paint(.ink)
                    m.sphere(0.0065, at: xf(-0.006, -0.041, s * 0.023), segments: 5, rings: 4)
                }
            }
        }
        // The smoky fire that cures them.
        for k in 0..<6 { let a = Float(k) / 6 * 2 * .pi; m.rock([cos(a) * 0.06, -0.008, sin(a) * 0.05], size: 0.026, rng: &rng) }
        m.glow()
        m.sphere(0.03, at: xf(0, 0.018, 0), scale: [1.1, 0.9, 1], segments: 7, rings: 5)
        m.basket([0.12, 0, 0.13], rng: &rng)
        yard(&m, &rng, site: site, style: yardStyle(founder), count: 1, radius: 0.28...0.32)
        return finish(m, name: "dryingRack")
    }

    static func market(_ site: Site, awning: IslandSwatch) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        m.paint(.wood, rng.shade(1))
        m.box([0.42, 0.13, 0.22], at: xf(0, 0.065, 0), radius: 0.01)
        m.paint(.woodLight, 4)
        m.box([0.44, 0.02, 0.24], at: xf(0, 0.14, 0), radius: 0.005)
        m.paint(.woodDark)
        for x: Float in [-0.2, 0.2] { for z: Float in [-0.1, 0.1] {
            m.box([0.022, 0.38, 0.022], at: xf(x, 0.19, z), radius: 0.005)
        } }
        // Striped awning with a scalloped valance.
        for i in 0..<6 {
            m.paint(i % 2 == 0 ? awning : .canvas, rng.shade(1))
            m.box([0.08, 0.014, 0.32], at: xf(-0.2 + Float(i) * 0.08, 0.39, 0.02, pitch: 0.22), radius: 0.004)
            m.dome(0.04, at: xf(-0.2 + Float(i) * 0.08, 0.355, 0.18, pitch: .pi), scale: [1, 0.55, 0.3], segments: 8, rings: 2)
        }
        // Wares: fish, oranges, greens.
        let wares: [IslandSwatch] = [.silver, .red, .leafLight, .fish]
        for k in 0..<3 {
            let p = SIMD3<Float>(-0.13 + Float(k) * 0.13, 0.15, 0.04)
            m.paint(.woodLight, 2)
            m.box([0.11, 0.035, 0.1], at: xf(p + SIMD3(0, 0.017, 0)), radius: 0.004)
            let ware = wares[(k + rng.pick(4)) % wares.count]
            m.paint(ware, rng.shade(1))
            for n in 0..<4 {
                m.sphere(0.019, at: xf(p + SIMD3(Float(n % 2) * 0.04 - 0.02, 0.042, Float(n / 2) * 0.04 - 0.02)), scale: ware == .silver || ware == .fish ? [0.7, 0.6, 1.5] : .one, segments: 6, rings: 4)
            }
        }
        // The catch, over the door of the stall.
        for x: Float in [-0.06, 0.06] { m.paint(.woodDark); m.rod(from: [x, 0.38, 0.03], to: [x, 0.5, 0.03], radius: 0.009, segments: 5) }
        m.with(xf(0, 0.53, 0.03)) { m in
            m.paint(.seaBlue, 4)
            m.sphere(0.085, scale: [1.75, 0.82, 0.5], segments: 16, rings: 9)
            m.prism([[-0.235, 0.085], [-0.235, -0.085], [-0.12, 0]], depth: 0.03)
            m.prism([[-0.05, 0.05], [0.05, 0.055], [-0.03, 0.115]], depth: 0.022)
            m.paint(.canvas, 4)
            m.sphere(0.07, at: xf(0.02, -0.02, 0), scale: [1.65, 0.66, 0.62], segments: 14, rings: 8)
            for s: Float in [-1, 1] {
                m.paint(.white, 5)
                m.sphere(0.02, at: xf(0.09, 0.02, s * 0.034), scale: [1, 1, 0.6], segments: 9, rings: 6)
                m.paint(.ink)
                m.sphere(0.01, at: xf(0.094, 0.02, s * 0.045), segments: 6, rings: 4)
            }
        }
        yard(&m, &rng, site: site, style: .market, count: 2)
        return finish(m, name: "market")
    }

    static func boardwalk(_ site: Site, logs: Bool) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        for i in 0..<7 {
            let x = -0.3 + Float(i) * 0.1
            let y = (site.groundY([x, 0]) ?? 0) + 0.04
            m.paint(rng.chance(0.2) ? .driftwood : .wood, rng.shade(2))
            m.box([0.088, 0.026, 0.34 + rng.jitter(0.02)], at: xf(x, y, rng.jitter(0.01), yaw: rng.jitter(0.04)), radius: 0.005)
        }
        for z: Float in [-0.16, 0.16] {
            let y = (site.groundY([0, z]) ?? 0) + 0.018
            if logs {
                m.paint(.wood, 2)
                m.cylinder(0.022, height: 0.7, at: xf(-0.35, y, z, roll: -.pi / 2), segments: 7)
            } else {
                m.paint(.woodDark)
                m.box([0.68, 0.025, 0.03], at: xf(0, y, z))
            }
        }
        if !logs {
            m.paint(.woodDark)
            for x: Float in [-0.32, 0.0, 0.32] {
                m.cylinder(0.012, height: 0.16, at: xf(x, (site.groundY([x, -0.18]) ?? 0), -0.18), segments: 5)
            }
            m.paint(.rope)
            m.rod(from: [-0.32, (site.groundY([-0.32, -0.18]) ?? 0) + 0.14, -0.18], to: [0.32, (site.groundY([0.32, -0.18]) ?? 0) + 0.14, -0.18], radius: 0.004, segments: 3)
        }
        return finish(m, name: "boardwalk")
    }

    // MARK: Boats

    /// A tapered hull with a sunken deck and a rim, bow toward +z.
    static func hull(_ m: inout IslandMesh, length: Float, width: Float, depth: Float, body: IslandSwatch, trim: IslandSwatch, at frame: float4x4 = matrix_identity_float4x4) {
        let l = length / 2, w = width / 2
        let outline: [SIMD2<Float>] = [
            [-w * 0.78, -l], [w * 0.78, -l], [w, -l * 0.45], [w * 0.97, l * 0.15], [w * 0.72, l * 0.6], [w * 0.3, l * 0.9], [0, l],
            [-w * 0.3, l * 0.9], [-w * 0.72, l * 0.6], [-w * 0.97, l * 0.15], [-w, -l * 0.45],
        ]
        let bottom = outline.map { SIMD2($0.x * 0.5, $0.y * 0.82) }
        let inner = outline.map { SIMD2($0.x * 0.84, $0.y * 0.9 - 0.004) }
        let y0 = -depth * 0.55, y1 = depth * 0.45, deckY = depth * 0.1
        func at(_ y: Float) -> [SIMD2<Float>] {
            let t = (y - y0) / (y1 - y0)
            return zip(bottom, outline).map { $0 + ($1 - $0) * t }
        }
        m.with(frame) { m in
            m.paint(body)
            m.loft(bottom, y0: y0, outline, y1: y1, capTop: false)
            m.paint(trim)
            let s0 = depth * 0.12, s1 = depth * 0.3
            m.loft(at(s0).map { $0 * 1.015 }, y0: s0, at(s1).map { $0 * 1.015 }, y1: s1, capTop: false, capBottom: false)
            m.paint(.woodLight, 2)
            for k in 1..<(inner.count - 1) {
                m.flatTriangle(SIMD3(inner[0].x, deckY, inner[0].y), SIMD3(inner[k].x, deckY, inner[k].y), SIMD3(inner[k + 1].x, deckY, inner[k + 1].y), facing: [0, 1, 0])
            }
            m.paint(body, 2)
            let center = SIMD2<Float>(0, 0)
            for k in 0..<inner.count {
                let a = inner[k], b = inner[(k + 1) % inner.count]
                let mid = (a + b) / 2 - center
                m.flatQuad(SIMD3(a.x, deckY, a.y), SIMD3(b.x, deckY, b.y), SIMD3(b.x, y1, b.y), SIMD3(a.x, y1, a.y), facing: SIMD3(-mid.x, 0, -mid.y))
            }
            m.paint(.woodDark, 3)
            for k in 0..<outline.count {
                let a = outline[k], b = outline[(k + 1) % outline.count]
                let ia = inner[k], ib = inner[(k + 1) % inner.count]
                m.flatQuad(SIMD3(a.x, y1, a.y), SIMD3(b.x, y1, b.y), SIMD3(ib.x, y1, ib.y), SIMD3(ia.x, y1, ia.y), facing: [0, 1, 0])
            }
        }
    }

    static func boat(_ kind: HarborProject.Kind, seed: String = "boat") -> Entity {
        var rng = IslandRandom(seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        let body = rng.pick([IslandSwatch.seaBlue, .paper, .red, .seafoam, .woodLight, .ink])
        let trim: IslandSwatch = body == .paper || body == .woodLight ? rng.pick([.red, .seaBlue, .ink]) : .paper
        switch kind {
        case .fishingBoat:
            hull(&m, length: 0.62, width: 0.24, depth: 0.11, body: body, trim: trim)
            m.paint(.plaster)
            m.box([0.15, 0.12, 0.13], at: xf(0, 0.1, -0.12), radius: 0.012)
            window(&m, &rng, at: xf(0, 0.12, -0.054), w: 0.09, h: 0.04, trim: .plaster)
            window(&m, &rng, at: xf(0.077, 0.12, -0.12, yaw: .pi / 2), w: 0.06, h: 0.035, trim: .plaster)
            window(&m, &rng, at: xf(-0.077, 0.12, -0.12, yaw: -.pi / 2), w: 0.06, h: 0.035, trim: .plaster)
            m.paint(trim == .paper ? .red : trim)
            m.box([0.17, 0.018, 0.15], at: xf(0, 0.168, -0.12), radius: 0.006)
            m.paint(.woodDark)
            m.cylinder(0.01, 0.008, height: 0.36, at: xf(0, 0.03, 0.12), segments: 6)
            m.rod(from: [0, 0.3, 0.12], to: [0.0, 0.14, 0.27], radius: 0.006, segments: 4)
            m.netPile([0.02, 0.04, 0.1], rng: &rng)
            m.paint(.red)
            m.sphere(0.014, at: xf(0, 0.39, 0.12), segments: 6, rings: 4)
            m.paint(.white)
            m.sphere(0.018, at: xf(0.11, 0.04, 0.02), scale: [0.6, 1, 1], segments: 6, rings: 4)
            markers.append(marker("flag", [0, 0.36, 0.12]))
        case .sailboat:
            hull(&m, length: 0.6, width: 0.22, depth: 0.1, body: body, trim: trim)
            m.paint(.woodDark)
            m.cylinder(0.009, 0.007, height: 0.6, at: xf(0, 0.02, 0.05), segments: 6)
            m.cylinder(0.006, height: 0.26, at: xf(0, 0.11, 0.05, pitch: -.pi / 2), segments: 5)
            m.paint(.canvas, rng.shade(1))
            m.prism([[0, 0], [0, 0.5], [-0.24, 0]], depth: 0.005, at: xf(0, 0.12, 0.04, yaw: .pi / 2))
            m.paint(.canvas, rng.shade(1) - 1)
            m.prism([[0, 0], [0, 0.42], [0.2, 0]], depth: 0.005, at: xf(0, 0.12, 0.07, yaw: .pi / 2))
            m.paint(.woodLight, 2)
            m.box([0.16, 0.012, 0.04], at: xf(0, 0.05, -0.18))
            markers.append(marker("flag", [0, 0.62, 0.05]))
        default:
            hull(&m, length: 0.42, width: 0.19, depth: 0.09, body: body, trim: trim)
            m.paint(.woodLight, 2)
            for z: Float in [-0.08, 0.06] { m.box([0.16, 0.012, 0.04], at: xf(0, 0.035, z)) }
            m.paint(.woodLight, 4)
            for s: Float in [-1, 1] {
                m.rod(from: [s * 0.04, 0.05, -0.16], to: [s * 0.07, 0.05, 0.16], radius: 0.005, segments: 4)
                m.box([0.03, 0.006, 0.07], at: xf(s * 0.07, 0.05, 0.16, yaw: s * 0.1))
            }
            m.paint(.rope)
            m.torus(0.025, 0.006, at: xf(0, 0.025, 0.16), segments: 10, sides: 3)
        }
        return finish(m, markers, name: "boat")
    }

    // MARK: Building now

    /// A frame and a stack of planks that rises with progress. `fraction` is 0...1.
    static func scaffold(_ kind: HarborProject.Kind, fraction: Double, totalPlanks: Int, site: Site) -> Entity {
        if kind == .pier {
            let laid = Int((Double(totalPlanks) * fraction).rounded(.down))
            return pier(planks: laid, of: totalPlanks, seed: site.seed)
        }
        if kind == .homeUpgrade { return upgradeFrame(fraction: fraction, site: site) }
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        if kind == .rowboat || kind == .fishingBoat || kind == .sailboat {
            // A hull taking shape in a cradle on the beach.
            m.paint(.woodDark)
            for z: Float in [-0.15, 0.15] { m.box([0.24, 0.05, 0.03], at: xf(0, 0.025, z), radius: 0.006) }
            boatFrame(&m, ribs: max(1, Int(fraction * 7)), length: 0.5, at: xf(0, 0.06, 0))
            m.crate([0.24, 0, 0.14], size: 0.08, rng: &rng)
            for i in 0..<3 {
                m.paint(.woodLight, rng.shade(2))
                m.box([0.3, 0.02, 0.045], at: xf(-0.26, 0.012 + Float(i) * 0.022, 0.05, yaw: 1.5 + rng.jitter(0.1)), radius: 0.004)
            }
            return finish(m, name: "scaffold")
        }
        let height: Float = 0.42
        m.paint(.woodLight, 2)
        for x: Float in [-0.2, 0.2] { for z: Float in [-0.16, 0.16] {
            m.box([0.022, height, 0.022], at: xf(x, height / 2, z), radius: 0.004)
        } }
        m.paint(.woodLight, 1)
        for z: Float in [-0.16, 0.16] {
            m.box([0.44, 0.02, 0.02], at: xf(0, height, z))
            m.rod(from: [-0.2, 0.02, z], to: [0.2, height - 0.02, z], radius: 0.007, segments: 4)
        }
        let layers = Int((fraction * 10).rounded(.down))
        for i in 0..<layers {
            let along = i % 2 == 0
            m.paint(i % 3 == 0 ? .woodLight : .wood, rng.shade(2))
            m.box(
                along ? [0.38, 0.03, 0.06] : [0.06, 0.03, 0.3],
                at: xf(along ? 0 : -0.14 + Float(i % 4) * 0.09, 0.02 + Float(i) * 0.035, along ? -0.1 + Float(i % 3) * 0.1 : 0, yaw: rng.jitter(0.04)),
                radius: 0.005
            )
        }
        // Ladder, a pile waiting to go up, a sawhorse.
        m.paint(.wood, 2)
        for s: Float in [-0.03, 0.03] { m.rod(from: [0.25 + s, 0, 0.2], to: [0.22 + s, height, 0.15], radius: 0.006, segments: 4) }
        for k in 0..<5 { m.box([0.06, 0.008, 0.008], at: xf(0.25 - Float(k) * 0.006, 0.06 + Float(k) * 0.08, 0.2 - Float(k) * 0.01)) }
        for i in 0..<3 {
            m.paint(.wood, rng.shade(2))
            m.box([0.3, 0.025, 0.05], at: xf(0.32, 0.015 + Float(i) * 0.026, -0.22, yaw: 0.3 + rng.jitter(0.08)), radius: 0.004)
        }
        m.barrel([-0.3, 0, 0.2], rng: &rng)
        return finish(m, name: "scaffold")
    }

    static func crate(seed: String) -> Entity {
        var rng = IslandRandom(seed)
        var m = IslandMesh()
        m.crate(.zero, size: 0.14, yaw: rng.jitter(0.25), rng: &rng, fish: true)
        return finish(m, name: "crate")
    }

    // MARK: Landmarks

    static func landmark(_ kind: HarborLandmark.Kind, site: Site, founder: HarborFounder? = nil) -> Entity {
        if kind == .raft { return raft(site, founder: founder) }
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        switch kind {
        case .lighthouse: lighthouse(&m, &rng, markers: &markers)
        case .watchtower: watchtower(&m, &rng, markers: &markers)
        case .boatyard: boatyard(&m, &rng)
        case .marketHall: marketHall(&m, &rng)
        case .smokehouse: smokehouse(&m, &rng, markers: &markers)
        case .harborWall: harborWall(&m, &rng)
        case .windmill: windmill(&m, &rng, markers: &markers)
        case .bellTower: bellTower(&m, &rng)
        case .townSquare: townSquare(&m, &rng)
        case .bridge: bridge(&m, &rng)
        case .raft, .wonder: break
        }
        let root = finish(m, markers, name: "landmark")
        if kind == .lighthouse {
            let glow = PointLight()
            glow.light.color = IslandPaint.glowColor
            glow.light.intensity = 3000
            glow.light.attenuationRadius = 2.2
            glow.position = [0, 1.22, 0]
            root.addChild(glow)
        }
        return root
    }

    static func lighthouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, markers: inout [Entity]) {
        for k in 0..<4 {
            let a = Float(k) * 1.7 + 0.3
            m.rock([cos(a) * 0.22, -0.04, sin(a) * 0.22], size: rng.range(0.09, 0.14), rng: &rng)
        }
        m.paint(.stone, 2)
        m.lathe([[0, 0], [0.26, 0], [0.25, 0.08], [0.2, 0.1], [0, 0.1]], segments: 14)
        // Tapered tower in red and white bands.
        let base: Float = 0.1, top: Float = 1.02
        var profile: [SIMD2<Float>] = [[0, base]]
        let bands = 6
        for k in 0...bands {
            let t = Float(k) / Float(bands)
            profile.append([0.17 - t * 0.055, base + t * (top - base)])
        }
        profile.append([0, top])
        m.lathe(profile, segments: 14, paints: { i in
            i == 0 || i > bands ? IslandPaint(.plaster) : IslandPaint(i % 2 == 1 ? .plaster : .red, 3)
        })
        door(&m, at: xf(0, base, 0.168), w: 0.07, h: 0.12, swatch: .red, step: .stone)
        for y: Float in [0.42, 0.7] {
            m.glow()
            m.box([0.035, 0.05, 0.02], at: xf(0, y, 0.165 - (y - base) / (top - base) * 0.055))
        }
        // Gallery, lantern room and cap.
        m.paint(.ink, 4)
        m.cylinder(0.17, height: 0.03, at: xf(0, top, 0), segments: 14)
        for k in 0..<12 {
            let a = Float(k) / 12 * 2 * .pi
            m.box([0.008, 0.07, 0.008], at: xf(cos(a) * 0.16, top + 0.065, sin(a) * 0.16))
        }
        m.torus(0.16, 0.007, at: xf(0, top + 0.1, 0), segments: 18, sides: 4)
        m.glow()
        m.cylinder(0.085, height: 0.16, at: xf(0, top + 0.03, 0), segments: 10)
        m.paint(.ink, 3)
        for k in 0..<6 {
            let a = Float(k) / 6 * 2 * .pi
            m.box([0.01, 0.16, 0.01], at: xf(cos(a) * 0.088, top + 0.11, sin(a) * 0.088))
        }
        m.paint(.red, 3)
        m.cylinder(0.11, 0, height: 0.12, at: xf(0, top + 0.19, 0), segments: 12)
        m.paint(.brass)
        m.sphere(0.018, at: xf(0, top + 0.32, 0), segments: 6, rings: 4)
        markers.append(marker("flag", [0, top + 0.32, 0]))
    }

    static func watchtower(_ m: inout IslandMesh, _ rng: inout IslandRandom, markers: inout [Entity]) {
        let h: Float = 0.68
        m.paint(.woodDark, 3)
        let corners: [SIMD2<Float>] = [[-1, -1], [1, -1], [1, 1], [-1, 1]]
        for c in corners {
            m.rod(from: [c.x * 0.17, 0, c.y * 0.17], to: [c.x * 0.12, h, c.y * 0.12], radius: 0.018, segments: 6)
        }
        m.paint(.wood, 2)
        for k in 0..<4 {
            let a = corners[k], b = corners[(k + 1) % 4]
            m.rod(from: [a.x * 0.165, 0.06, a.y * 0.165], to: [b.x * 0.135, 0.5, b.y * 0.135], radius: 0.008, segments: 4)
            m.rod(from: [b.x * 0.165, 0.06, b.y * 0.165], to: [a.x * 0.135, 0.5, a.y * 0.135], radius: 0.008, segments: 4)
        }
        m.paint(.wood, 3)
        m.box([0.4, 0.035, 0.4], at: xf(0, h, 0), radius: 0.008)
        m.paint(.woodLight, 2)
        for k in 0..<4 {
            let a = Float(k) * .pi / 2
            m.box([0.38, 0.07, 0.015], at: xf(sin(a) * 0.19, h + 0.06, cos(a) * 0.19, yaw: a), radius: 0.004)
        }
        m.paint(.woodDark)
        for c in corners { m.box([0.025, 0.2, 0.025], at: xf(c.x * 0.17, h + 0.1, c.y * 0.17)) }
        m.paint(.thatch, rng.shade(1))
        m.cylinder(0.33, 0, height: 0.24, at: xf(0, h + 0.19, 0, yaw: .pi / 4), segments: 4)
        m.paint(.thatchDark)
        m.cylinder(0.335, 0.3, height: 0.03, at: xf(0, h + 0.18, 0, yaw: .pi / 4), segments: 4)
        m.lantern([0.12, h + 0.02, 0.1], height: 0.12)
        m.paint(.woodLight, 3)
        for s: Float in [-0.035, 0.035] { m.rod(from: [s, 0, 0.3], to: [s, h, 0.2], radius: 0.007, segments: 4) }
        for k in 0..<7 {
            let t = (Float(k) + 0.5) / 7
            m.box([0.07, 0.008, 0.008], at: xf(0, t * h, 0.3 - t * 0.1))
        }
        markers.append(marker("flag", [0, h + 0.43, 0]))
        m.paint(.woodDark)
        m.cylinder(0.006, height: 0.08, at: xf(0, h + 0.36, 0), segments: 4)
    }

    static func boatyard(_ m: inout IslandMesh, _ rng: inout IslandRandom) {
        m.paint(.wood, 3)
        m.box([0.72, 0.03, 0.4], at: xf(0, 0.015, 0), radius: 0.006)
        let w: Float = 0.6, d: Float = 0.34
        m.paint(.woodDark)
        for x: Float in [-1, 0, 1] { for z: Float in [-1, 1] {
            m.box([0.03, 0.3, 0.03], at: xf(x * w / 2, 0.15, z * d / 2), radius: 0.006)
        } }
        m.paint(.wood, 2)
        m.box([w, 0.28, 0.015], at: xf(0, 0.15, -d / 2))
        m.with(xf(0, 0, 0, yaw: .pi / 2)) { m in
            house(&m, w: d, d: w, h: 0, y0: 0.3, rise: 0.14, wall: .wood, shade: 2)
            roof(&m, &rng, w: d, d: w, baseY: 0.295, rise: 0.15, swatch: .terracotta, rows: 4, overhang: 0.05, thick: 0.02, round: 0.006)
        }
        // A boat on its cradle inside.
        m.paint(.woodDark)
        for x: Float in [-0.12, 0.12] { m.box([0.03, 0.06, 0.2], at: xf(x, 0.06, 0), radius: 0.006) }
        hull(&m, length: 0.42, width: 0.17, depth: 0.09, body: .seaBlue, trim: .paper, at: xf(0, 0.12, 0, yaw: .pi / 2))
        for k in 0..<3 {
            m.paint(.woodLight, rng.shade(2))
            m.box([0.36, 0.022, 0.05], at: xf(0.08, 0.04 + Float(k) * 0.024, 0.28, yaw: rng.jitter(0.05)), radius: 0.004)
        }
        m.barrel([-0.3, 0.03, 0.26], rng: &rng)
        m.lantern([0.32, 0.03, 0.22], height: 0.28)
    }

    static func marketHall(_ m: inout IslandMesh, _ rng: inout IslandRandom) {
        m.paint(.stone, 2)
        m.box([0.66, 0.05, 0.46], at: xf(0, 0.025, 0), radius: 0.01)
        let w: Float = 0.56, d: Float = 0.38, h: Float = 0.3
        let wallShade = rng.shade(1)
        m.with(xf(0, 0, 0, yaw: .pi / 2)) { m in
            house(&m, w: d, d: w, h: h, y0: 0.05, rise: 0.17, wall: .plaster, shade: wallShade)
            roof(&m, &rng, w: d, d: w, baseY: 0.34, rise: 0.19, swatch: .terracotta, rows: 5, overhang: 0.04, thick: 0.02, round: 0.006)
        }
        // Arcade along the front.
        for k in 0..<4 {
            let x = -0.21 + Float(k) * 0.14
            m.paint(.wood, 1)
            m.box([0.08, 0.15, 0.01], at: xf(x, 0.13, d / 2 + 0.002), radius: 0.004)
            m.dome(0.04, at: xf(x, 0.205, d / 2 + 0.002, pitch: .pi / 2), scale: [1, 0.25, 1], segments: 10, rings: 2)
            m.glow()
            m.box([0.04, 0.045, 0.01], at: xf(x, 0.1, d / 2 + 0.006))
        }
        // Cupola and bunting.
        m.paint(.plaster)
        m.box([0.08, 0.08, 0.08], at: xf(0, 0.6, 0), radius: 0.008)
        m.paint(.seaBlue, 3)
        m.cylinder(0.065, 0, height: 0.08, at: xf(0, 0.64, 0, yaw: .pi / 4), segments: 4)
        let colors: [IslandSwatch] = [.red, .yellow, .seaBlue, .seafoam, .paper]
        for k in 0..<9 {
            let x = -0.3 + Float(k) * 0.075
            let sag = 0.03 * sin(Float(k) / 8 * .pi)
            m.paint(colors[k % colors.count])
            m.prism([[-0.02, 0], [0.02, 0], [0, -0.04]], depth: 0.003, at: xf(x, 0.36 - sag, d / 2 + 0.07))
        }
        m.lantern([0.32, 0.05, 0.24], height: 0.3)
        m.barrel([-0.32, 0.05, 0.22], rng: &rng)
        m.crate([-0.25, 0.05, 0.28], size: 0.07, rng: &rng, fish: true)
    }

    static func smokehouse(_ m: inout IslandMesh, _ rng: inout IslandRandom, markers: inout [Entity]) {
        let w: Float = 0.42, d: Float = 0.32, h: Float = 0.24
        m.paint(.stoneDark, 2)
        m.box([w + 0.04, 0.04, d + 0.04], at: xf(0, 0.0, 0), radius: 0.01)
        house(&m, w: w, d: d, h: h, y0: 0.02, rise: 0.15, wall: .woodDark, shade: rng.shade(1) + 1)
        m.paint(.woodDark, 2)
        for k in 0..<6 { m.box([0.006, h - 0.02, 0.004], at: xf(-w / 2 + 0.05 + Float(k) * 0.064, 0.02 + h / 2, d / 2 + 0.002)) }
        roof(&m, &rng, w: w, d: d, baseY: 0.25, rise: 0.17, swatch: .slate, rows: 4, overhang: 0.04, thick: 0.02, round: 0.005, ridge: .slateDark)
        door(&m, at: xf(0, 0.02, d / 2 + 0.006), w: 0.1, h: 0.15)
        window(&m, &rng, at: xf(w / 2 + 0.005, 0.15, 0, yaw: .pi / 2), w: 0.06, h: 0.05, trim: .woodLight)
        // A big stone chimney puffing away.
        m.paint(.stone, 2)
        m.box([0.12, 0.5, 0.12], at: xf(w / 2 - 0.02, 0.25, -0.09), radius: 0.012)
        markers.append(chimney(&m, at: SIMD3(w / 2 - 0.02, 0.5, -0.09), height: 0.06, swatch: .stone))
        // Racks of fish beside it.
        m.paint(.woodDark)
        for z: Float in [0.08, 0.26] { m.rod(from: [-w / 2 - 0.12, 0, z], to: [-w / 2 - 0.12, 0.22, z], radius: 0.008, segments: 4) }
        m.rod(from: [-w / 2 - 0.12, 0.21, 0.08], to: [-w / 2 - 0.12, 0.21, 0.26], radius: 0.006, segments: 4)
        for k in 0..<3 {
            fish(&m, at: [-w / 2 - 0.12, 0.17, 0.11 + Float(k) * 0.06], swatch: .fish, shade: rng.shade(2) - 1)
        }
        m.barrel([0.1, 0.02, d / 2 + 0.09], rng: &rng)
        m.firewood([-0.1, 0.02, d / 2 + 0.08], yaw: 0.2, rng: &rng)
    }

    static func harborWall(_ m: inout IslandMesh, _ rng: inout IslandRandom) {
        for i in 0..<7 {
            let t = Float(i) / 6 - 0.5
            let x = t * 1.0
            let z = -0.12 * cos(t * .pi) + 0.06
            let yaw = -sin(t * .pi) * 0.4
            m.paint(rng.chance(0.4) ? .stoneDark : .stone, rng.shade(2))
            m.box([0.16, 0.14, 0.17], at: xf(x, 0.07, z, yaw: yaw + rng.jitter(0.04)), radius: 0.025, bands: 2)
            m.paint(.stoneWarm, rng.shade(2))
            m.box([0.165, 0.035, 0.19], at: xf(x, 0.155, z, yaw: yaw + rng.jitter(0.04)), radius: 0.01)
            if i == 1 || i == 5 { m.bollard([x, 0.17, z + 0.04]) }
        }
        m.paint(.stone, 2)
        m.box([0.08, 0.26, 0.08], at: xf(0.56, 0.13, 0.06), radius: 0.012)
        m.lantern([0.56, 0.26, 0.06], height: 0.2)
        m.netPile([-0.2, 0.17, 0.0], rng: &rng)
    }

    static func windmill(_ m: inout IslandMesh, _ rng: inout IslandRandom, markers: inout [Entity]) {
        m.paint(.stone, 2)
        m.lathe([[0, 0], [0.22, 0], [0.22, 0.06], [0.2, 0.07], [0, 0.07]], segments: 12)
        m.paint(.plaster, rng.shade(1))
        m.lathe([[0, 0.06], [0.18, 0.06], [0.14, 0.62], [0, 0.62]], segments: 12)
        m.paint(.thatch, rng.shade(1))
        m.lathe([[0, 0.6], [0.17, 0.6], [0.16, 0.66], [0.1, 0.76], [0, 0.8]], segments: 12, smoothAngle: 1.0)
        door(&m, at: xf(0, 0.07, 0.172, pitch: -0.07), w: 0.07, h: 0.12, swatch: .seaBlue)
        window(&m, &rng, at: xf(0, 0.36, 0.158, pitch: -0.07), w: 0.05, h: 0.06, trim: .woodLight)
        window(&m, &rng, at: xf(0.15, 0.3, 0.0, yaw: .pi / 2, pitch: -0.07), w: 0.05, h: 0.06, trim: .woodLight)
        m.paint(.woodDark)
        m.box([0.06, 0.06, 0.08], at: xf(0, 0.6, 0.16), radius: 0.01)
        // The sails turn on their own entity.
        var blades = IslandMesh()
        for i in 0..<4 {
            let a = Float(i) * .pi / 2
            blades.with(xf(0, 0, 0, roll: a)) { b in
                b.paint(.woodDark)
                b.box([0.016, 0.36, 0.012], at: xf(0, 0.18, 0))
                b.paint(.canvas, 3 + (i % 2))
                b.box([0.07, 0.26, 0.005], at: xf(0.044, 0.22, -0.004))
                b.paint(.woodLight, 2)
                for k in 0..<4 { b.box([0.08, 0.006, 0.008], at: xf(0.04, 0.12 + Float(k) * 0.07, 0.002)) }
            }
        }
        blades.paint(.woodDark)
        blades.sphere(0.03, segments: 8, rings: 5)
        let sails = blades.entity(name: "blades-mesh")
        let pivot = marker("blades", [0, 0.6, 0.21])
        pivot.addChild(sails)
        markers.append(pivot)
    }

    static func bellTower(_ m: inout IslandMesh, _ rng: inout IslandRandom) {
        m.paint(.stoneDark, 2)
        m.box([0.3, 0.06, 0.3], at: xf(0, 0.03, 0), radius: 0.01)
        m.paint(.stoneWarm, rng.shade(1))
        m.box([0.24, 0.62, 0.24], at: xf(0, 0.37, 0), radius: 0.01)
        for x: Float in [-1, 1] { for z: Float in [-1, 1] {
            for k in 0..<6 {
                m.paint(.stone, rng.shade(2) - 1)
                let big = k % 2 == 0
                m.box([big ? 0.05 : 0.035, 0.05, big ? 0.035 : 0.05], at: xf(x * 0.117, 0.1 + Float(k) * 0.1, z * 0.117), radius: 0.006)
            }
        } }
        door(&m, at: xf(0, 0.06, 0.122), w: 0.08, h: 0.14, swatch: .woodDark)
        window(&m, &rng, at: xf(0, 0.36, 0.122), w: 0.04, h: 0.07, trim: .stone)
        // Clock face.
        m.paint(.paper)
        m.cylinder(0.055, height: 0.01, at: xf(0, 0.55, 0.12, pitch: .pi / 2), segments: 14)
        m.paint(.ink)
        m.box([0.006, 0.04, 0.004], at: xf(0, 0.565, 0.132))
        m.box([0.03, 0.006, 0.004], at: xf(0.012, 0.55, 0.132))
        // Open belfry with the bell.
        m.paint(.stoneWarm, 2)
        for x: Float in [-1, 1] { for z: Float in [-1, 1] {
            m.box([0.05, 0.16, 0.05], at: xf(x * 0.1, 0.76, z * 0.1), radius: 0.008)
        } }
        m.box([0.28, 0.04, 0.28], at: xf(0, 0.86, 0), radius: 0.008)
        m.paint(.brass)
        m.lathe([[0, 0.7], [0.06, 0.7], [0.045, 0.73], [0.035, 0.79], [0.02, 0.81], [0, 0.815]], segments: 12, smoothAngle: 1.0)
        m.paint(.slate, 3)
        m.cylinder(0.22, 0, height: 0.26, at: xf(0, 0.88, 0, yaw: .pi / 4), segments: 4)
        m.paint(.brass)
        m.sphere(0.015, at: xf(0, 1.15, 0), segments: 6, rings: 4)
    }

    static func townSquare(_ m: inout IslandMesh, _ rng: inout IslandRandom) {
        m.paint(.stoneWarm, 2)
        m.cylinder(0.46, height: 0.03, at: xf(0, -0.01, 0), segments: 24)
        for ring in 1...3 {
            let r = Float(ring) * 0.12
            let count = ring * 7
            for k in 0..<count {
                let a = Float(k) / Float(count) * 2 * .pi + Float(ring)
                m.paint(.stone, rng.shade(2))
                m.box([0.06, 0.012, 0.045], at: xf(cos(a) * r, 0.02, sin(a) * r, yaw: -a), radius: 0.006)
            }
        }
        // Fountain.
        m.paint(.stone, 3)
        m.lathe([[0, 0.02], [0.2, 0.02], [0.2, 0.09], [0.17, 0.09], [0.17, 0.05], [0, 0.05]], segments: 18)
        m.paint(.shallows, 3)
        m.cylinder(0.172, height: 0.03, at: xf(0, 0.05, 0), segments: 18)
        m.paint(.stone, 4)
        m.lathe([[0.03, 0.05], [0.03, 0.22], [0.09, 0.25], [0.09, 0.27], [0, 0.27]], segments: 12)
        m.paint(.shallows, 4)
        m.dome(0.05, at: xf(0, 0.27, 0), scale: [1, 1.4, 1], segments: 10, rings: 3)
        m.bench([0, 0.02, 0.34], yaw: 0)
        m.bench([0, 0.02, -0.34], yaw: .pi)
        m.lantern([0.33, 0.02, 0.22], height: 0.3)
        m.lantern([-0.33, 0.02, -0.22], height: 0.3)
        for a: Float in [0.8, 2.4, 3.9, 5.5] {
            m.pottedPlant([cos(a) * 0.38, 0.02, sin(a) * 0.38], rng: &rng)
        }
    }

    static func bridge(_ m: inout IslandMesh, _ rng: inout IslandRandom) {
        m.paint(.shallows, 3)
        m.box([0.22, 0.01, 0.9], at: xf(0, 0.0, 0), radius: 0.004)
        for i in 0..<9 {
            let t = Float(i) / 8 - 0.5
            let y = 0.2 - t * t * 0.55
            m.paint(.stone, rng.shade(2))
            m.box([0.1, 0.05, 0.26], at: xf(t * 0.84, y, 0, roll: -t * 1.1), radius: 0.01)
            m.paint(.stoneWarm, rng.shade(2))
            for z: Float in [-0.12, 0.12] {
                m.box([0.1, 0.05, 0.03], at: xf(t * 0.84, y + 0.045, z, roll: -t * 1.1), radius: 0.008)
            }
        }
        m.paint(.stoneDark, 2)
        for x: Float in [-0.42, 0.42] { m.box([0.1, 0.16, 0.28], at: xf(x, 0.06, 0), radius: 0.02) }
        m.lantern([-0.44, 0.14, 0.14], height: 0.2)
        m.lantern([0.44, 0.14, -0.14], height: 0.2)
    }

    // MARK: Life

    /// Hips and shoulders, where legs and arms swing from.
    static let hip: Float = 0.068, shoulder: Float = 0.136

    /// Someone who lives here: a body with two legs and two arms that move on their own ("leg-l", "arm-r" and so on).
    static func villager(_ index: Int, child: Bool = false) -> Entity {
        var rng = IslandRandom("villager-\(index)")
        let shirts: [IslandSwatch] = [.shirt1, .shirt2, .shirt3, .shirt4, .shirt5, .seafoam, .paper, .yellow, .lavender]
        let skins: [IslandSwatch] = [.skin1, .skin2, .skin3]
        let hairs: [IslandSwatch] = [.ink, .woodDark, .terracotta, .thatch, .silver]
        let shirt = shirts[index % shirts.count]
        let skin = skins[(index / 2 + rng.pick(2)) % skins.count]
        let hair = hairs[child ? index % 4 : (index * 3 + 1) % hairs.count]
        let trousers: IslandSwatch = [.ink, .woodDark, .seaBlue, .slateDark][index / 3 % 4]
        let skirt = index % 3 == 1

        var m = IslandMesh()
        m.paint(shirt, 3)
        m.lathe([[0, 0.062], [0.032, 0.062], [0.035, 0.1], [0.03, 0.14], [0, 0.15]], segments: 9, smoothAngle: 1.0)
        if skirt {
            m.paint(shirt, 1)
            m.lathe([[0, 0.03], [0.046, 0.03], [0.034, 0.09], [0, 0.092]], segments: 9, smoothAngle: 1.0)
        } else {
            m.paint(trousers, 3)
            m.lathe([[0, 0.055], [0.032, 0.055], [0.0335, 0.078], [0, 0.079]], segments: 9, smoothAngle: 1.0)
        }
        if index % 4 == 2, !child {
            // An apron.
            m.paint(.white, 3)
            m.box([0.042, 0.07, 0.008], at: xf(0, 0.088, 0.034), radius: 0.003)
        }
        m.paint(skin)
        m.sphere(0.032, at: xf(0, 0.18, 0), segments: 9, rings: 6)
        m.sphere(0.006, at: xf(0, 0.176, 0.032), segments: 5, rings: 3)
        m.paint(.ink, 2)
        for x: Float in [-0.012, 0.012] { m.sphere(0.0048, at: xf(x, 0.185, 0.028), segments: 4, rings: 3) }
        m.paint(hair, 2)
        m.dome(0.034, at: xf(0, 0.183, -0.004), scale: [1, 1, 1.05], segments: 9, rings: 3)
        if skirt {
            // Long hair, or a bun.
            if index % 2 == 0 { m.sphere(0.017, at: xf(0, 0.215, -0.018), segments: 7, rings: 4) } else { m.box([0.05, 0.05, 0.016], at: xf(0, 0.168, -0.028), radius: 0.007) }
        } else if index % 5 == 3, !child {
            m.sphere(0.02, at: xf(0, 0.161, 0.019), scale: [1.1, 1, 0.7], segments: 7, rings: 4)
        }
        if !child {
            switch index % 6 {
            case 0:
                m.paint(.thatch, 4)
                m.cylinder(0.052, height: 0.006, at: xf(0, 0.2, 0), segments: 10)
                m.dome(0.028, at: xf(0, 0.203, 0), segments: 8, rings: 2)
            case 2:
                m.paint(rng.pick([IslandSwatch.red, .seaBlue, .yellow]), 3)
                m.dome(0.035, at: xf(0, 0.191, 0), scale: [1, 0.95, 1], segments: 9, rings: 3)
                m.sphere(0.009, at: xf(0, 0.226, 0), segments: 5, rings: 3)
            case 4:
                m.paint(.ink, 3)
                m.dome(0.035, at: xf(0, 0.192, -0.002), segments: 9, rings: 3)
                m.box([0.04, 0.005, 0.03], at: xf(0, 0.194, 0.032))
            default: break
            }
        }
        let body = m.entity(name: "body")
        for side: Float in [-1, 1] {
            let end = side < 0 ? "l" : "r"
            var l = IslandMesh()
            l.paint(skirt ? skin : trousers, 3)
            l.rod(from: [0, 0.004, 0], to: [0, -0.056, 0], radius: 0.013, topRadius: 0.011, segments: 6)
            l.paint(.woodDark, 1)
            l.box([0.021, 0.014, 0.034], at: xf(0, -0.061, 0.006), radius: 0.005)
            let leg = l.entity(name: "leg-\(end)")
            leg.position = [side * 0.017, hip, 0]
            body.addChild(leg)

            var r = IslandMesh()
            r.paint(shirt, 2)
            r.rod(from: .zero, to: [side * 0.006, -0.03, 0], radius: 0.0115, segments: 6)
            r.paint(skin)
            r.rod(from: [side * 0.006, -0.028, 0], to: [side * 0.008, -0.055, 0], radius: 0.008, segments: 5)
            r.sphere(0.0105, at: xf(side * 0.008, -0.059, 0), segments: 6, rings: 4)
            let arm = r.entity(name: "arm-\(end)")
            arm.position = [side * 0.037, shoulder, 0]
            body.addChild(arm)
        }
        let root = Entity()
        body.scale = SIMD3(repeating: child ? 0.85 : 1.25)
        root.addChild(body)
        return root
    }

    /// Something held in the right hand. It hangs from the arm, so it moves with it.
    private static func held(_ m: IslandMesh) -> Entity {
        let tool = m.entity(name: "tool")
        tool.position = [0.008, -0.059, 0]
        return tool
    }

    static func hammer() -> Entity {
        var m = IslandMesh()
        m.paint(.woodDark, 2)
        m.rod(from: [0, 0, -0.02], to: [0, 0, 0.07], radius: 0.006, segments: 5)
        m.paint(.ink, 3)
        m.box([0.024, 0.05, 0.026], at: xf(0, 0, 0.072), radius: 0.003)
        return held(m)
    }

    static func hoe() -> Entity {
        var m = IslandMesh()
        m.paint(.woodLight, 2)
        // Long, and nearly in line with the arm, so the blade reaches the ground.
        m.rod(from: [0, 0.05, -0.012], to: [0, -0.1, 0.022], radius: 0.005, segments: 5)
        m.paint(.iron, 3)
        m.box([0.036, 0.008, 0.034], at: xf(0, -0.1, 0.03), radius: 0.002)
        return held(m)
    }

    static func broom() -> Entity {
        var m = IslandMesh()
        m.paint(.woodLight, 2)
        m.rod(from: [0, 0.05, 0.02], to: [0, -0.06, -0.008], radius: 0.005, segments: 5)
        m.paint(.thatch, 3)
        m.rod(from: [0, -0.05, -0.006], to: [0, -0.1, -0.02], radius: 0.01, topRadius: 0.024, segments: 7)
        return held(m)
    }

    static func spyglass() -> Entity {
        var m = IslandMesh()
        m.paint(.brass, 4)
        // Along the raised arm, so it comes up to the eye with the hand.
        m.rod(from: [-0.03, 0.011, 0.032], to: [-0.03, -0.07, 0.032], radius: 0.008, topRadius: 0.012, segments: 7)
        return held(m)
    }

    /// What someone carries in front of them.
    static func cargo(_ goods: HarborGoods) -> Entity {
        var rng = IslandRandom("cargo")
        var m = IslandMesh()
        func basket(_ swatch: IslandSwatch, _ size: Float = 0.018) {
            m.paint(.thatchDark, 3)
            m.lathe([[0, 0], [0.036, 0], [0.05, 0.045], [0.042, 0.045], [0, 0.03]], segments: 10, at: xf(0, 0.075, 0.08))
            m.paint(swatch, 3)
            for k in 0..<7 {
                let a = Float(k) * 1.05, r: Float = k == 6 ? 0 : 0.026
                m.sphere(size, at: xf(cos(a) * r, 0.122 + (k == 6 ? 0.014 : 0), 0.08 + sin(a) * r), segments: 7, rings: 4)
            }
        }
        switch goods {
        case .fish: m.crate([0, 0.07, 0.075], size: 0.085, rng: &rng, fish: true)
        case .planks:
            for i in 0..<3 {
                m.paint(.wood, rng.shade(2))
                m.box([0.24, 0.014, 0.034], at: xf(rng.jitter(0.012), 0.09 + Float(i) * 0.015, 0.06), radius: 0.003)
            }
        case .apples: basket(.red)
        case .grapes: basket(.shirt5, 0.017)
        case .lobsters: basket(.terracotta, 0.02)
        case .bread: basket(.thatch, 0.021)
        case .flowers: basket(.pink, 0.02)
        case .honey, .jars:
            for x: Float in [-0.024, 0.024] {
                m.paint(goods == .honey ? .yellow : .terracotta, 3)
                m.lathe([[0, 0], [0.02, 0], [0.025, 0.025], [0.016, 0.05], [0, 0.05]], segments: 9, at: xf(x, 0.08, 0.07), smoothAngle: 1)
                m.paint(goods == .honey ? .woodLight : .canvas, 3)
                m.cylinder(0.018, height: 0.01, at: xf(x, 0.13, 0.07), segments: 8)
            }
        case .milk:
            m.paint(.silver, 4)
            m.lathe([[0, 0], [0.03, 0], [0.032, 0.05], [0.018, 0.07], [0.022, 0.085], [0, 0.085]], segments: 10, at: xf(0, 0.072, 0.075), smoothAngle: 0.6)
        case .wheat:
            m.paint(.yellow, 3)
            m.rod(from: [-0.07, 0.1, 0.07], to: [0, 0.1, 0.07], radius: 0.032, topRadius: 0.016, segments: 8)
            m.rod(from: [0, 0.1, 0.07], to: [0.08, 0.1, 0.07], radius: 0.016, topRadius: 0.042, segments: 8)
        case .hay:
            m.paint(.yellow, 2)
            m.box([0.11, 0.07, 0.07], at: xf(0, 0.11, 0.075), radius: 0.008)
            m.paint(.woodDark, 2)
            for x: Float in [-0.028, 0.028] { m.box([0.007, 0.074, 0.074], at: xf(x, 0.11, 0.075), radius: 0.008) }
        case .cloth:
            for (k, swatch) in [IslandSwatch.red, .white, .seaBlue].enumerated() {
                m.paint(swatch, 3)
                m.rod(from: [-0.06, 0.09 + Float(k % 2) * 0.03, 0.055 + Float(k) * 0.017], to: [0.06, 0.09 + Float(k % 2) * 0.03, 0.055 + Float(k) * 0.017], radius: 0.018, segments: 8)
            }
        case .barrel: m.barrel([0, 0.07, 0.085], size: 0.8, rng: &rng)
        case .stone:
            m.paint(.stone, 3)
            m.box([0.085, 0.06, 0.06], at: xf(0, 0.105, 0.072), radius: 0.01)
        }
        // Drawn larger than life so what's being carried reads from across the island.
        let load = m.entity(name: "cargo")
        load.scale = SIMD3(repeating: 1.45)
        load.position = [0, -0.04, -0.02]
        return load
    }

    /// The stores on the square: a pallet, then crates, barrels and sacks until they're piled high.
    /// Drawn big enough to read from across the square.
    static func stockpile(level: Int) -> Entity {
        let pile = stockpileModel(level: level)
        pile.scale = SIMD3(repeating: 1.45)
        return pile
    }

    /// The stores on the square: a pallet, then crates, barrels and sacks until they're piled high.
    private static func stockpileModel(level: Int) -> Entity {
        var rng = IslandRandom("stockpile")
        var m = IslandMesh()
        m.paint(.woodLight, 2)
        m.box([0.36, 0.025, 0.34], at: xf(0, 0.0125, 0), radius: 0.005)
        m.paint(.woodDark, 2)
        for x: Float in [-0.17, 0.17] { for z: Float in [-0.16, 0.16] { m.box([0.024, 0.13, 0.024], at: xf(x, 0.06, z), radius: 0.004) } }
        let y: Float = 0.025
        if level >= 1 { m.crate([-0.09, y, 0.08], size: 0.13, rng: &rng, fish: true) }
        if level >= 2 { m.barrel([0.08, y, 0.09], size: 1.35, rng: &rng) }
        if level >= 3 {
            m.crate([-0.09, y, -0.08], size: 0.13, rng: &rng, fish: false)
            m.crate([0.07, y, -0.08], size: 0.13, rng: &rng, fish: true)
        }
        if level >= 4 {
            m.crate([-0.09, y + 0.13, -0.07], size: 0.12, rng: &rng, fish: true)
            m.paint(.canvas, 3)
            m.sphere(0.055, at: xf(0.08, y + 0.17, -0.08), scale: [1, 0.9, 0.9], segments: 9, rings: 6)
        }
        if level >= 5 {
            m.crate([-0.08, y + 0.13, 0.07], size: 0.11, rng: &rng, fish: true)
            m.barrel([-0.08, y + 0.24, -0.06], size: 1.1, rng: &rng)
        }
        return finish(m, name: "stockpile")
    }

    static func sharkFin() -> Entity {
        var m = IslandMesh()
        // Big enough to spot from across the bay: a back breaking the water, a tall fin and a tail.
        m.paint(.shark)
        m.sphere(0.2, at: xf(0, -0.03, 0), scale: [0.55, 0.4, 2.1], segments: 14, rings: 8)
        m.prism([[-0.18, 0], [0.16, 0], [-0.02, 0.26], [-0.12, 0.42]], depth: 0.05, at: xf(0, 0.02, 0, yaw: -.pi / 2))
        m.prism([[-0.06, 0], [0.05, 0], [-0.08, 0.16]], depth: 0.03, at: xf(0, 0, -0.4, yaw: -.pi / 2))
        m.foam()
        m.ring(inner: 0.12, outer: 0.17, segments: 18, at: xf(0, 0.012, -0.02, scale: [1, 1, 2.8]))
        m.ring(inner: 0.0, outer: 0.07, segments: 10, at: xf(0, 0.012, -0.62, scale: [1.1, 1, 2.4]))
        return finish(m, name: "shark")
    }
}
