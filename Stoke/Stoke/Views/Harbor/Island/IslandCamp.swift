import RealityKit
import UIKit

/// The shipwreck camp (hull, wreckage, fire, lean-to, fishing rocks, raft) and the harbor's shark defenses.
/// Same toy-diorama rules as the rest: merged meshes on the palette, seeded wobble, named children for
/// the scene to animate ("flame", "firelight", "embers", "smoke", "flag").
extension HarborModels {
    // MARK: Wreck

    /// The broken hull they washed up in: keeled over in the sand, ribs showing where the stern tore away.
    static func wreckHull(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let lie = xf(0, 0.02, 0, pitch: -0.08, roll: 0.55)
        hull(&m, length: 0.72, width: 0.34, depth: 0.2, body: .driftwood, trim: .woodDark, at: lie * xf(0, 0, 0.12))
        m.with(lie) { m in
            // The torn stern: bare ribs and a snapped keel.
            m.paint(.woodDark, 2)
            for k in 0..<4 {
                let z = -0.26 - Float(k) * 0.075
                let w = 0.15 - Float(k) * 0.012
                let top = 0.09 - Float(k) * 0.025 + rng.jitter(0.012)
                m.rod(from: [-w, -0.04, z], to: [-w * 0.7, top, z], radius: 0.009, segments: 4)
                if k < 3 { m.rod(from: [w, -0.04, z], to: [w * 0.75, top * 0.8, z], radius: 0.009, segments: 4) }
                m.rod(from: [-w, -0.05, z], to: [w, -0.05, z], radius: 0.008, segments: 4)
            }
            m.paint(.woodDark, 1)
            m.box([0.03, 0.03, 0.42], at: xf(0, -0.08, -0.36, pitch: 0.06), radius: 0.006)
            // A couple of planks still hanging on.
            m.paint(.driftwood, 1)
            m.box([0.012, 0.05, 0.2], at: xf(-0.13, 0.0, -0.32, yaw: 0.1, roll: 0.3), radius: 0.003)
            m.box([0.012, 0.04, 0.14], at: xf(0.12, -0.01, -0.3, yaw: -0.15, roll: -0.25), radius: 0.003)
            // Snapped mast and a rag of sail.
            m.paint(.woodDark)
            m.cylinder(0.014, 0.012, height: 0.22, at: xf(0, 0.0, 0.05), segments: 6)
            m.paint(.canvas, 1)
            m.prism([[0, 0], [0.12, -0.02], [0.02, -0.13]], depth: 0.004, at: xf(0.01, 0.2, 0.05, yaw: 0.4))
        }
        // Sand drifted against the hull, weed and a few shells.
        m.paint(.sand, 3)
        m.dome(0.2, at: xf(-0.06, -0.03, 0.05), scale: [1.5, 0.35, 2.4], segments: 10, rings: 3)
        for _ in 0..<4 {
            m.paint(.grassDark, rng.shade(2))
            let p = SIMD3<Float>(rng.range(-0.25, 0.25), 0.005, rng.range(-0.35, 0.35))
            m.sphere(0.018, at: xf(p), scale: [2.2, 0.35, 0.8], segments: 6, rings: 3)
        }
        m.paint(.pink, 4)
        m.dome(0.012, at: xf(0.22, 0.0, 0.2), segments: 6, rings: 2)
        m.paint(.white)
        m.dome(0.01, at: xf(0.18, 0.0, 0.28), segments: 6, rings: 2)
        return finish(m, name: "wreckHull")
    }

    /// Before salvage: crates, a barrel and hull planks strewn along the tideline. After: sorted into a neat pile.
    static func wreckage(_ site: Site, salvaged: Bool, founder: HarborFounder?) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        if salvaged {
            for layer in 0..<4 {
                let along = layer % 2 == 0
                for k in 0..<3 {
                    m.paint(.driftwood, rng.shade(2))
                    let offset = Float(k - 1) * 0.07
                    m.box(along ? [0.36, 0.028, 0.06] : [0.06, 0.028, 0.3],
                          at: xf(along ? 0 : offset, 0.014 + Float(layer) * 0.03, along ? offset : 0, yaw: rng.jitter(0.05)), radius: 0.005)
                }
            }
            m.crate([0.27, 0, 0.05], size: 0.11, yaw: 0.2, rng: &rng)
            m.crate([0.27, 0.1, 0.06], size: 0.08, yaw: -0.15, rng: &rng)
            m.barrel([-0.26, 0, 0.08], rng: &rng)
            m.paint(.rope, 1)
            m.torus(0.04, 0.01, at: xf(-0.22, 0.01, -0.12), segments: 12, sides: 4)
            m.torus(0.03, 0.01, at: xf(-0.22, 0.03, -0.12), segments: 12, sides: 4)
        } else {
            m.crate([0.05, -0.02, 0.0], size: 0.12, yaw: 0.5, rng: &rng)
            m.with(xf(-0.2, 0.03, 0.12, yaw: 1.1, roll: 0.5)) { m in m.crate(.zero, size: 0.09, rng: &rng) }
            m.barrel([0.24, 0, -0.1], rng: &rng, tipped: true)
            for _ in 0..<6 {
                m.paint(.driftwood, rng.shade(2))
                let p = SIMD3<Float>(rng.range(-0.35, 0.35), 0.01, rng.range(-0.22, 0.25))
                m.box([rng.range(0.16, 0.28), 0.018, 0.05], at: xf(p, yaw: rng.range(0, 3.1), roll: rng.jitter(0.12)), radius: 0.004)
            }
            m.paint(.rope, 2)
            m.torus(0.035, 0.009, at: xf(0.12, 0.01, 0.2, pitch: 0.2), segments: 12, sides: 4)
        }
        // The founder's kit sits on top.
        switch founder {
        case .fisher:
            m.netPile([salvaged ? 0.0 : -0.05, salvaged ? 0.13 : 0.02, salvaged ? 0.0 : -0.15], rng: &rng)
        case .builder:
            m.paint(.iron)
            m.box([0.1, 0.04, 0.05], at: xf(salvaged ? 0 : -0.1, salvaged ? 0.135 : 0.02, salvaged ? 0 : -0.16, yaw: 0.3), radius: 0.006)
            m.paint(.red)
            m.box([0.1, 0.012, 0.05], at: xf(salvaged ? 0 : -0.1, salvaged ? 0.16 : 0.045, salvaged ? 0 : -0.16, yaw: 0.3), radius: 0.004)
        case .ranger:
            m.paint(.woodLight)
            m.rod(from: [-0.05, salvaged ? 0.13 : 0.02, -0.12], to: [0.09, salvaged ? 0.13 : 0.02, -0.18], radius: 0.007, segments: 4)
            m.paint(.iron)
            m.box([0.03, 0.04, 0.008], at: xf(0.09, salvaged ? 0.14 : 0.03, -0.18, yaw: -0.4), radius: 0.002)
        case nil:
            break
        }
        return finish(m, name: salvaged ? "salvage" : "wreckage")
    }

    // MARK: Camp

    /// A ring of stones and a teepee of driftwood. Once lit: a flickering flame, rising embers, a warm light and smoke.
    static func campfire(_ site: Site, lit: Bool) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        for k in 0..<8 {
            let a = Float(k) / 8 * 2 * .pi + rng.jitter(0.12)
            m.rock([cos(a) * 0.085, -0.01, sin(a) * 0.085], size: rng.range(0.024, 0.032), rng: &rng, swatch: .stone)
        }
        m.paint(.earth, 1)
        m.dome(0.07, at: xf(0, -0.01, 0), scale: [1, 0.15, 1], segments: 10, rings: 2)
        for k in 0..<5 {
            let a = Float(k) / 5 * 2 * .pi + 0.3
            m.paint(.driftwood, rng.shade(2) - (lit ? 2 : 0))
            m.rod(from: [cos(a) * 0.065, 0.0, sin(a) * 0.065], to: [cos(a) * 0.01, 0.1, sin(a) * 0.01], radius: 0.008, segments: 4)
        }
        if lit {
            m.paint(.ink, 1)
            m.dome(0.04, at: xf(0, 0.0, 0), scale: [1, 0.25, 1], segments: 8, rings: 2)
        }
        // A log to sit on and spare wood.
        m.paint(.wood, 1)
        m.cylinder(0.026, height: 0.2, at: xf(-0.06, 0.026, 0.19, yaw: 0.3, roll: .pi / 2), segments: 7)
        m.firewood([0.2, 0, -0.06], yaw: 1.2, rng: &rng)
        var markers: [Entity] = []
        if lit {
            markers.append(flame(scale: 1))
            markers.append(marker("embers", [0, 0.06, 0]))
            markers.append(marker("smoke", [0, 0.2, 0]))
            let light = PointLight()
            light.name = "firelight"
            light.light.color = UIColor(red: 1.0, green: 0.62, blue: 0.3, alpha: 1)
            light.light.intensity = 900
            light.light.attenuationRadius = 0.9
            light.position = [0, 0.12, 0]
            markers.append(light)
        }
        return finish(m, markers, name: "campfire")
    }

    /// Two tongues of unlit flame, an orange outer and a yellow core, under a named entity the scene flickers.
    static func flame(scale: Float) -> Entity {
        let root = Entity()
        root.name = "flame"
        var outer = IslandMesh()
        outer.glow()
        outer.cylinder(0.04 * scale, 0, height: 0.12 * scale, at: xf(0, 0.01, 0), segments: 7)
        outer.cylinder(0.025 * scale, 0, height: 0.09 * scale, at: xf(0.022 * scale, 0.005, 0.01, roll: -0.25), segments: 6)
        outer.cylinder(0.022 * scale, 0, height: 0.08 * scale, at: xf(-0.02 * scale, 0.005, -0.01, roll: 0.3), segments: 6)
        let outerEntity = outer.entity(name: "flame-outer")
        let orange = UnlitMaterial(color: UIColor(red: 1.0, green: 0.52, blue: 0.2, alpha: 1))
        outerEntity.model?.materials = [orange, orange, orange]
        var inner = IslandMesh()
        inner.glow()
        inner.cylinder(0.022 * scale, 0, height: 0.075 * scale, at: xf(0, 0.012, 0.004), segments: 6)
        let innerEntity = inner.entity(name: "flame-inner")
        let yellow = UnlitMaterial(color: UIColor(red: 1.0, green: 0.88, blue: 0.45, alpha: 1))
        innerEntity.model?.materials = [yellow, yellow, yellow]
        innerEntity.position = [0, 0, 0.012]
        root.addChild(outerEntity)
        root.addChild(innerEntity)
        return root
    }

    /// A slanted shelter on forked posts. The founder decides the roof: sailcloth, planks or palm fronds.
    static func leanTo(_ site: Site, founder: HarborFounder?) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let w: Float = 0.36, back: Float = -0.12, front: Float = 0.14
        m.paint(.driftwood, 1)
        for x in [-w / 2, w / 2] {
            m.rod(from: [x, 0, front], to: [x + rng.jitter(0.01), 0.24, front], radius: 0.011, segments: 5)
            m.rod(from: [x, 0.2, front], to: [x + 0.025, 0.26, front], radius: 0.006, segments: 3)
            m.rod(from: [x, 0.2, front], to: [x - 0.025, 0.26, front], radius: 0.006, segments: 3)
        }
        m.paint(.driftwood, 2)
        m.rod(from: [-w / 2 - 0.04, 0.235, front], to: [w / 2 + 0.04, 0.235, front], radius: 0.01, segments: 5)
        let slope = atan2(0.235, front - back)
        let length = ((front - back) * (front - back) + 0.235 * 0.235).squareRoot()
        let roofFrame = xf(0, 0.118, (front + back) / 2, pitch: -(.pi / 2 - slope))
        switch founder {
        case .fisher:
            m.paint(.canvas, rng.shade(1))
            m.box([w + 0.06, 0.006, length], at: roofFrame * xf(0, 0, 0, pitch: .pi / 2), radius: 0.002)
            m.paint(.red, 2)
            m.box([w + 0.065, 0.007, 0.025], at: roofFrame * xf(0, 0, 0, pitch: .pi / 2) * xf(0, 0.001, -length / 2 + 0.03))
        case .builder:
            for k in 0..<6 {
                m.paint(.woodLight, rng.shade(2))
                let t = (Float(k) + 0.5) / 6
                m.box([w + 0.04, 0.012, length / 6 + 0.006], at: roofFrame * xf(0, 0, 0, pitch: .pi / 2) * xf(rng.jitter(0.01), 0, -length / 2 + t * length, yaw: rng.jitter(0.03)), radius: 0.003)
            }
        case .ranger, nil:
            for k in 0..<7 {
                m.paint(.palmLeaf, rng.shade(2))
                let x = -w / 2 + Float(k) / 6 * w
                m.sphere(0.05, at: roofFrame * xf(0, 0, 0, pitch: .pi / 2) * xf(x, 0, rng.jitter(0.02)), scale: [0.55, 0.12, length * 9.5], segments: 6, rings: 3)
            }
        }
        // Bedding, a crate for a table, a lantern on a stick.
        m.paint(.thatch, 1)
        m.box([0.2, 0.02, 0.12], at: xf(-0.04, 0.01, 0.0), radius: 0.008)
        m.paint(.seaBlue, 2)
        m.box([0.14, 0.012, 0.1], at: xf(-0.06, 0.026, 0.01, yaw: 0.1), radius: 0.006)
        m.crate([0.16, 0, 0.02], size: 0.08, yaw: 0.3, rng: &rng)
        m.lantern([0.24, 0, 0.17], height: 0.2)
        return finish(m, name: "leanTo")
    }

    /// A few rocks at the waterline with the founder's way of catching fish, and the day's catch in a basket.
    static func fishingSpot(_ site: Site, founder: HarborFounder?) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        m.rock([0, -0.03, 0], size: 0.13, rng: &rng, swatch: .stoneDark)
        m.rock([0.15, -0.04, 0.08], size: 0.08, rng: &rng, swatch: .stone)
        m.rock([-0.13, -0.05, 0.1], size: 0.07, rng: &rng, swatch: .stoneDark)
        m.paint(.grassDark, 1)
        m.sphere(0.03, at: xf(0.08, 0.0, -0.08), scale: [2, 0.3, 1], segments: 6, rings: 3)
        switch founder {
        case .fisher:
            m.paint(.rope, 1)
            m.sphere(0.07, at: xf(-0.02, 0.07, 0.02), scale: [1.3, 0.25, 1], segments: 9, rings: 4)
            for k in 0..<3 {
                m.paint(k == 1 ? .white : .red)
                m.sphere(0.012, at: xf(-0.08 + Float(k) * 0.06, 0.075, 0.08), segments: 6, rings: 4)
            }
        case .builder:
            for k in 0..<9 {
                let a = Float(k) / 8 * .pi + 0.2
                m.rock([0.05 + cos(a) * 0.22, -0.02, 0.12 + sin(a) * 0.16], size: 0.025, rng: &rng, swatch: .stone)
            }
        case .ranger:
            m.paint(.woodLight)
            m.rod(from: [0.07, 0.0, -0.02], to: [0.2, 0.32, 0.06], radius: 0.006, segments: 4)
            m.paint(.iron)
            m.cylinder(0.009, 0, height: 0.04, at: xf(0.2, 0.32, 0.06, roll: -0.38), segments: 4)
        case nil:
            break
        }
        // A rod wedged in the rocks with its line out over the water.
        m.paint(.woodDark)
        m.rod(from: [0.0, 0.08, 0.0], to: [0.05, 0.36, 0.22], radius: 0.005, segments: 4)
        m.paint(.paper)
        m.rod(from: [0.05, 0.36, 0.22], to: [0.06, 0.0, 0.42], radius: 0.0015, segments: 3)
        m.paint(.red)
        m.sphere(0.012, at: xf(0.06, 0.005, 0.42), segments: 6, rings: 4)
        m.basket([-0.12, 0.03, -0.1], rng: &rng)
        return finish(m, name: "fishingSpot")
    }

    // MARK: Raft

    /// Logs laid out and lashed as points come in: logs first, then cross beams, then the mast.
    static func raftFrame(_ site: Site, fraction: Double) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let logs = max(1, min(7, Int((fraction * 7).rounded(.up))))
        for k in 0..<logs {
            m.paint(.driftwood, rng.shade(2))
            let x = -0.12 + Float(k) * 0.04
            m.cylinder(0.02, height: 0.46 + rng.jitter(0.03), at: xf(x, 0.02, -0.23, pitch: .pi / 2), segments: 7)
        }
        if fraction > 0.5 {
            m.paint(.woodDark)
            for z: Float in [-0.14, 0.12] { m.box([0.3, 0.016, 0.03], at: xf(0, 0.045, z), radius: 0.004) }
            m.paint(.rope)
            for z: Float in [-0.14, 0.12] { m.torus(0.02, 0.004, at: xf(-0.1, 0.045, z, roll: .pi / 2), segments: 8, sides: 3) }
        }
        if fraction > 0.8 {
            m.paint(.woodDark)
            m.cylinder(0.009, height: 0.34, at: xf(0, 0.04, 0.0), segments: 6)
        }
        // Tools and offcuts beside it.
        m.paint(.driftwood, 3)
        m.box([0.26, 0.018, 0.04], at: xf(0.24, 0.01, 0.1, yaw: 1.3), radius: 0.004)
        m.box([0.2, 0.018, 0.04], at: xf(0.27, 0.03, 0.06, yaw: 1.5), radius: 0.004)
        m.paint(.rope, 1)
        m.torus(0.03, 0.008, at: xf(0.22, 0.01, -0.16), segments: 10, sides: 4)
        return finish(m, name: "raftFrame")
    }

    /// The finished raft, pulled up at the waterline after its first trip, with the catch aboard.
    static func raft(_ site: Site, founder: HarborFounder?) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        var markers: [Entity] = []
        let hullRoot = Entity()
        hullRoot.name = "raft-boat"
        switch founder {
        case .ranger:
            hull(&m, length: 0.5, width: 0.15, depth: 0.08, body: .woodDark, trim: .wood)
            m.paint(.woodLight)
            m.box([0.03, 0.006, 0.12], at: xf(0.12, 0.05, 0.2, yaw: 0.3), radius: 0.003)
        case .builder:
            hull(&m, length: 0.5, width: 0.22, depth: 0.09, body: .woodLight, trim: .red)
            m.paint(.woodLight, 2)
            for z: Float in [-0.08, 0.07] { m.box([0.17, 0.012, 0.04], at: xf(0, 0.04, z)) }
        case .fisher, nil:
            for k in 0..<7 {
                m.paint(.driftwood, rng.shade(2))
                m.cylinder(0.02, height: 0.48 + rng.jitter(0.02), at: xf(-0.12 + Float(k) * 0.04, 0.0, -0.24, pitch: .pi / 2), segments: 7)
            }
            m.paint(.woodDark)
            for z: Float in [-0.15, 0.13] { m.box([0.3, 0.016, 0.03], at: xf(0, 0.026, z), radius: 0.004) }
            m.paint(.rope)
            for z: Float in [-0.15, 0.13] {
                for x: Float in [-0.12, 0.12] { m.torus(0.02, 0.004, at: xf(x, 0.026, z, roll: .pi / 2), segments: 8, sides: 3) }
            }
        }
        // Mast and a patched sail.
        m.paint(.woodDark)
        m.cylinder(0.009, 0.007, height: 0.4, at: xf(0, 0.03, 0.02), segments: 6)
        m.paint(founder == .fisher ? .canvas : .paper, 1)
        m.prism([[0, 0], [0, 0.3], [0.17, 0.02]], depth: 0.005, at: xf(0.004, 0.08, 0.02, yaw: .pi / 2))
        m.paint(.red, 3)
        m.box([0.006, 0.05, 0.05], at: xf(0.008, 0.2, 0.06), radius: 0.002)
        // The first catch.
        m.basket([0.06, 0.04, -0.12], rng: &rng)
        fish(&m, at: [-0.06, 0.05, -0.15], swatch: .silver, shade: 3)
        markers.append(marker("flag", [0, 0.43, 0.02]))
        hullRoot.addChild(m.entity(name: "raft-mesh"))
        markers.forEach { hullRoot.addChild($0) }
        let root = Entity()
        root.name = "raft"
        root.addChild(hullRoot)
        return root
    }

    // MARK: Defenses

    static func defense(_ kind: HarborDefenses.Kind, site: Site) -> Entity {
        switch kind {
        case .lookout: lookoutPost(site)
        case .nets: sharkNets(site)
        case .signalTower: signalTower(site)
        case .harpoonTower: harpoonTower(site)
        case .catapult: catapult(site)
        case .cannonTower: cannonTower(site)
        case .stormBell: stormBell(site)
        case .seaDragon: seaDragon(site)
        }
    }

    /// A tall pole platform with a ladder, a bell and a pennant.
    static func lookoutPost(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let h: Float = 0.52
        m.paint(.woodDark, 2)
        for c: SIMD2<Float> in [[-1, -1], [1, -1], [1, 1], [-1, 1]] {
            m.rod(from: [c.x * 0.09, 0, c.y * 0.09], to: [c.x * 0.06, h, c.y * 0.06], radius: 0.011, segments: 5)
        }
        m.paint(.wood, 2)
        m.rod(from: [-0.085, 0.08, 0.085], to: [0.065, 0.36, 0.065], radius: 0.006, segments: 4)
        m.rod(from: [0.085, 0.08, 0.085], to: [-0.065, 0.36, 0.065], radius: 0.006, segments: 4)
        m.paint(.woodLight, 1)
        m.box([0.2, 0.024, 0.2], at: xf(0, h, 0), radius: 0.005)
        m.paint(.woodLight, 2)
        for k in 0..<4 {
            let a = Float(k) * .pi / 2
            m.box([0.2, 0.045, 0.01], at: xf(sin(a) * 0.1, h + 0.04, cos(a) * 0.1, yaw: a), radius: 0.003)
        }
        m.paint(.woodDark)
        m.cylinder(0.008, height: 0.3, at: xf(0.08, h, -0.08), segments: 5)
        m.paint(.brass)
        m.lathe([[0, 0], [0.022, 0], [0.018, 0.02], [0.01, 0.034], [0, 0.036]], segments: 8, at: xf(-0.05, h + 0.09, -0.05))
        m.paint(.woodDark)
        m.box([0.06, 0.008, 0.008], at: xf(-0.05, h + 0.13, -0.05))
        m.paint(.woodLight, 3)
        for s: Float in [-0.025, 0.025] { m.rod(from: [s, 0, 0.2], to: [s, h, 0.1], radius: 0.005, segments: 4) }
        for k in 0..<6 {
            let t = (Float(k) + 0.5) / 6
            m.box([0.05, 0.006, 0.006], at: xf(0, t * h, 0.2 - t * 0.1))
        }
        m.rock([0.14, -0.02, 0.08], size: 0.05, rng: &rng)
        return finish(m, [marker("flag", [0.08, h + 0.3, -0.08])], name: "lookout")
    }

    /// A line of red and white floats across the bay, strung on rope, with a marker buoy at each end.
    static func sharkNets(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        // Tangent to the shore here, so the line runs across the approach.
        let around = atan2(site.position.z, site.position.x)
        let dir = SIMD2<Float>(-sin(around), cos(around))
        let floats = 15
        func point(_ k: Int) -> SIMD3<Float> {
            let t = Float(k) / Float(floats - 1) * 2 - 1
            let bow = (1 - t * t) * 0.18
            let p = dir * (t * 0.85) + SIMD2(cos(around), sin(around)) * bow
            return [p.x, 0.012, p.y]
        }
        m.paint(.rope, 2)
        for k in 0..<(floats - 1) { m.rod(from: point(k), to: point(k + 1), radius: 0.004, segments: 3) }
        for k in 0..<floats {
            m.paint(k % 2 == 0 ? .red : .white, rng.shade(1))
            m.sphere(0.022, at: xf(point(k)), scale: [1, 0.7, 1], segments: 7, rings: 4)
        }
        m.foam()
        for k in stride(from: 0, to: floats, by: 2) {
            m.ring(inner: 0.024, outer: 0.04, segments: 12, at: xf(point(k) - SIMD3(0, 0.008, 0)))
        }
        var markers: [Entity] = []
        for end in [0, floats - 1] {
            let p = point(end)
            m.paint(.red, 2)
            m.lathe([[0, -0.02], [0.05, -0.02], [0.045, 0.03], [0.02, 0.06], [0, 0.06]], segments: 10, at: xf(p))
            m.paint(.white)
            m.cylinder(0.006, height: 0.12, at: xf(p + SIMD3(0, 0.06, 0)), segments: 5)
            markers.append(marker("flag", p + SIMD3(0, 0.18, 0)))
        }
        return finish(m, markers, name: "nets")
    }

    /// A stone tower with an iron fire basket that burns at the top.
    static func signalTower(_ site: Site) -> Entity {
        var rng = IslandRandom(site.seed)
        var m = IslandMesh()
        let h: Float = 0.62
        let courses = 9
        for k in 0..<courses {
            let y0 = Float(k) / Float(courses) * h
            let r = 0.13 - Float(k) * 0.006
            m.paint(.stone, rng.shade(2))
            m.cylinder(r, r - 0.004, height: h / Float(courses) - 0.004, at: xf(0, y0, 0, yaw: rng.range(0, 1)), segments: 9)
        }
        m.paint(.stoneDark, 2)
        m.cylinder(0.14, height: 0.04, at: xf(0, h, 0), segments: 10)
        for k in 0..<8 {
            let a = Float(k) / 8 * 2 * .pi
            m.box([0.04, 0.04, 0.03], at: xf(cos(a) * 0.12, h + 0.06, sin(a) * 0.12, yaw: -a), radius: 0.004)
        }
        door(&m, at: xf(0, 0, 0.128), w: 0.06, h: 0.1, swatch: .woodDark, step: .stone)
        window(&m, &rng, at: xf(0, 0.38, 0.112), w: 0.03, h: 0.05, trim: .stone)
        m.paint(.iron)
        m.cylinder(0.006, height: 0.08, at: xf(0, h + 0.04, 0), segments: 5)
        m.lathe([[0, 0], [0.03, 0], [0.055, 0.05], [0.05, 0.055], [0, 0.02]], segments: 8, at: xf(0, h + 0.11, 0))
        m.paint(.ink, 1)
        m.dome(0.04, at: xf(0, h + 0.15, 0), scale: [1, 0.3, 1], segments: 8, rings: 2)
        let fire = flame(scale: 0.85)
        fire.position = [0, h + 0.15, 0]
        let light = PointLight()
        light.name = "firelight"
        light.light.color = UIColor(red: 1.0, green: 0.62, blue: 0.3, alpha: 1)
        light.light.intensity = 1100
        light.light.attenuationRadius = 1.1
        light.position = [0, h + 0.24, 0]
        m.rock([0.16, -0.02, -0.06], size: 0.06, rng: &rng)
        return finish(m, [fire, light, marker("embers", [0, h + 0.18, 0]), marker("smoke", [0, h + 0.3, 0])], name: "signalTower")
    }
}
