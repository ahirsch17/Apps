import RealityKit
import simd

/// The animals that move in. Small, round and easy to tell apart from across the island. Each faces +z.
extension HarborModels {
    /// How big each one stands next to a villager. Small ones are still a little larger than life, to be seen from
    /// across the island, but a squirrel never looks anyone in the eye.
    private static func islandScale(_ species: HarborAnimal.Species) -> Float {
        switch species {
        case .rabbit, .duckling, .squirrel, .owl, .frog: 0.5
        case .cat, .hedgehog: 0.55
        case .heron, .otter: 0.6
        case .fox, .flamingo, .swan: 0.65
        case .turtle, .penguin, .badger, .peacock: 0.7
        case .dog: 0.77
        case .sheep, .pig, .seal: 0.85
        case .donkey: 1
        case .deer: 1.1
        case .cow: 1.15
        case .bear: 1.4
        }
    }

    /// `onIsland` sizes it to live among people. Without it every kind comes out about as big, for its picture.
    static func animal(_ animal: HarborAnimal, onIsland: Bool = false) -> Entity {
        var m = IslandMesh()
        let coats: [(IslandSwatch, IslandSwatch)] = switch animal.species {
        case .rabbit: [(.white, .pink), (.wood, .paper), (.ink, .silver)]
        case .fox: [(.orange, .white), (.white, .silver), (.stoneDark, .white)]
        case .sheep: [(.white, .ink), (.ink, .stoneDark), (.yellow, .wood)]
        case .cat: [(.orange, .white), (.ink, .yellow), (.white, .pink)]
        case .deer: [(.woodLight, .paper), (.white, .silver), (.terracotta, .paper)]
        case .duckling: [(.yellow, .orange), (.white, .orange), (.wood, .shirt4)]
        case .hedgehog: [(.woodDark, .canvas), (.driftwood, .white), (.ink, .driftwood)]
        case .dog: [(.thatch, .canvas), (.ink, .wood), (.white, .ink)]
        case .pig: [(.pink, .pink), (.ink, .pink), (.terracotta, .pink)]
        case .heron: [(.slate, .orange), (.white, .yellow), (.seaBlue, .orange)]
        case .squirrel: [(.terracotta, .canvas), (.stoneDark, .white), (.ink, .driftwood)]
        case .turtle: [(.shirt4, .lime), (.wood, .thatch), (.seaBlue, .seafoam)]
        case .cow: [(.wood, .canvas), (.white, .ink), (.ink, .white)]
        case .flamingo: [(.pink, .ink), (.red, .ink), (.white, .orange)]
        case .otter: [(.wood, .canvas), (.driftwood, .white), (.woodDark, .thatch)]
        case .owl: [(.thatch, .canvas), (.white, .silver), (.slateDark, .silver)]
        case .donkey: [(.stoneDark, .paper), (.wood, .canvas), (.white, .silver)]
        case .frog: [(.lime, .yellow), (.yellow, .orange), (.seaBlue, .yellow)]
        case .penguin: [(.ink, .orange), (.seaBlue, .orange), (.stoneDark, .orange)]
        case .badger: [(.stoneDark, .white), (.thatch, .ink), (.driftwood, .white)]
        case .swan: [(.white, .orange), (.ink, .red), (.stoneDark, .orange)]
        case .bear: [(.wood, .thatch), (.white, .silver), (.ink, .thatch)]
        case .peacock: [(.seaBlue, .shirt4), (.white, .silver), (.shirt4, .seafoam)]
        case .seal: [(.stoneDark, .silver), (.white, .silver), (.ink, .stoneDark)]
        }
        let (coat, second) = coats[animal.coat]

        func eyes(_ x: Float, _ y: Float, _ z: Float, _ r: Float = 0.006) {
            m.paint(coat == .ink ? .white : .ink)
            for s: Float in [-1, 1] { m.sphere(r, at: xf(s * x, y, z), segments: 6, rings: 4) }
        }
        func ball(_ r: Float, _ x: Float, _ y: Float, _ z: Float, _ scale: SIMD3<Float> = .one, _ paint: IslandSwatch? = nil, pitch: Float = 0) {
            if let paint { m.paint(paint) }
            m.sphere(r, at: xf(x, y, z, pitch: pitch, scale: scale), segments: 12, rings: 8)
        }
        /// Four legs, a rounded body, a neck and a head.
        func walker(legs: Float, body: Float, long: Float, neck: SIMD2<Float>, head: Float, snout: Float, legPaint: IslandSwatch? = nil) {
            m.paint(legPaint ?? coat, 2)
            for x: Float in [-1, 1] { for z: Float in [-1, 1] { m.cylinder(body * 0.22, height: legs + body * 0.5, at: xf(x * body * 0.45, 0, z * body * long * 0.6), segments: 6) } }
            ball(body, 0, legs + body * 0.8, 0, [0.82, 0.85, long], coat)
            let base = SIMD3<Float>(0, legs + body, body * long * 0.7), top = base + [0, neck.y, neck.x]
            m.rod(from: base, to: top, radius: head * 0.8, segments: 8)
            ball(head, top.x, top.y, top.z)
            ball(head * 0.6, top.x, top.y - head * 0.2, top.z + head * 0.75, [1, 0.85, snout], second)
            m.paint(.ink); m.sphere(head * 0.2, at: xf(top + [0, -head * 0.1, head * (0.75 + 0.6 * snout)]), segments: 6, rings: 4)
            eyes(head * 0.55, top.y + head * 0.3, top.z + head * 0.75, head * 0.16)
        }
        func ears(_ x: Float, _ y: Float, _ z: Float, height: Float, width: Float, spread: Float = 0.2, _ paint: IslandSwatch? = nil) {
            m.paint(paint ?? coat)
            for s: Float in [-1, 1] { m.sphere(height / 2, at: xf(s * x, y + height / 2, z, roll: -s * spread, scale: [width, 1, 0.5]), segments: 8, rings: 6) }
        }
        func pointed(_ x: Float, _ y: Float, _ z: Float, _ h: Float) {
            m.paint(coat)
            for s: Float in [-1, 1] { m.cylinder(h * 0.45, 0, height: h, at: xf(s * x, y, z, roll: -s * 0.15), segments: 5) }
        }

        switch animal.species {
        case .rabbit:
            ball(0.045, 0, 0.042, -0.01, [0.9, 0.92, 1.2], coat); ball(0.031, 0, 0.09, 0.035)
            ears(0.014, 0.108, 0.03, height: 0.062, width: 0.36); ears(0.014, 0.113, 0.036, height: 0.045, width: 0.22, second)
            ball(0.018, 0, 0.045, -0.062, .one, .white); ball(0.012, -0.02, 0.012, 0.035, [1, 0.8, 1.6], coat); ball(0.012, 0.02, 0.012, 0.035, [1, 0.8, 1.6])
            ball(0.005, 0, 0.09, 0.066, .one, .pink); eyes(0.017, 0.099, 0.058)
        case .fox:
            walker(legs: 0.035, body: 0.038, long: 1.6, neck: [0.018, 0.024], head: 0.03, snout: 1.4, legPaint: .ink)
            pointed(0.018, 0.12, 0.058, 0.034)
            ball(0.03, 0, 0.085, -0.088, [0.8, 0.8, 1.9], coat, pitch: 0.45); ball(0.018, 0, 0.111, -0.132, [0.85, 0.85, 1.3], .white, pitch: 0.45)
        case .sheep:
            m.paint(.ink); for x: Float in [-0.024, 0.024] { for z: Float in [-0.032, 0.032] { m.cylinder(0.008, height: 0.05, at: xf(x, 0, z), segments: 5) } }
            ball(0.05, 0, 0.085, 0, [0.95, 0.85, 1.25], coat)
            for k in 0..<14 { let a = Float(k) * 2.4, y = Float(k) / 13; ball(0.023, cos(a) * 0.042 * (1.1 - y * 0.6), 0.065 + y * 0.06, sin(a) * 0.056 * (1.1 - y * 0.6)) }
            ball(0.026, 0, 0.108, 0.07, [0.85, 1, 1.1], second); ball(0.02, 0, 0.133, 0.062, [1.1, 0.7, 1], coat)
            m.paint(second); for s: Float in [-1, 1] { m.sphere(0.013, at: xf(s * 0.028, 0.112, 0.064, scale: [1.3, 0.5, 0.7]), segments: 6, rings: 4) }
            m.paint(second == .ink || second == .stoneDark ? .white : .ink); for s: Float in [-1, 1] { m.sphere(0.005, at: xf(s * 0.012, 0.115, 0.094), segments: 5, rings: 4) }
        case .cat:
            ball(0.04, 0, 0.045, -0.015, [0.85, 1.1, 1], coat); ball(0.032, 0, 0.105, 0.012, [1.08, 0.95, 0.95]); pointed(0.019, 0.122, 0.008, 0.034)
            ball(0.016, 0, 0.097, 0.037, [1.1, 0.7, 0.7], second == .yellow ? .slateDark : .white); ball(0.004, 0, 0.102, 0.049, .one, .pink)
            m.paint(coat); for x: Float in [-0.015, 0.015] { m.cylinder(0.01, height: 0.055, at: xf(x, 0, 0.022), segments: 6) }
            m.rod(from: [0, 0.015, -0.045], to: [0.05, 0.02, -0.05], radius: 0.009, segments: 6); m.rod(from: [0.05, 0.02, -0.05], to: [0.066, 0.055, -0.035], radius: 0.009, segments: 6)
            if coat == .ink { m.paint(.yellow) } else { m.paint(.ink) }
            for x: Float in [-0.013, 0.013] { m.sphere(0.006, at: xf(x, 0.111, 0.04), segments: 6, rings: 4) }
        case .deer:
            walker(legs: 0.075, body: 0.04, long: 1.5, neck: [0.025, 0.055], head: 0.024, snout: 1.5)
            ears(0.024, 0.19, 0.05, height: 0.034, width: 0.45, spread: 1)
            for k in 0..<6 { ball(0.006, k % 2 == 0 ? 0.03 : -0.03, 0.12 + Float(k % 3) * 0.006, -0.03 + Float(k) * 0.011, .one, second) }
            if animal.coat > 0 { m.paint(.woodDark); for s: Float in [-1, 1] { m.rod(from: [s * 0.01, 0.19, 0.052], to: [s * 0.034, 0.25, 0.045], radius: 0.005, segments: 4); m.rod(from: [s * 0.022, 0.22, 0.048], to: [s * 0.018, 0.255, 0.068], radius: 0.004, segments: 4) } }
            ball(0.013, 0, 0.12, -0.062, .one, .white)
        case .duckling:
            ball(0.035, 0, 0.042, 0, [0.9, 0.85, 1.25], coat); ball(0.025, 0, 0.088, 0.027, .one, second == .shirt4 ? .shirt4 : coat)
            ball(0.013, 0, 0.083, 0.054, [1.2, 0.45, 1.2], .orange); m.paint(coat, 2); for s: Float in [-1, 1] { m.sphere(0.02, at: xf(s * 0.028, 0.046, -0.004, scale: [0.4, 0.8, 1.3]), segments: 7, rings: 5) }
            m.paint(coat); m.cylinder(0.014, 0, height: 0.03, at: xf(0, 0.05, -0.038, pitch: -0.9), segments: 6)
            m.paint(.orange); for x: Float in [-0.013, 0.013] { m.cylinder(0.004, height: 0.016, at: xf(x, 0, 0), segments: 4); m.box([0.016, 0.004, 0.022], at: xf(x, 0.002, 0.007)) }
            eyes(0.014, 0.094, 0.047, 0.005)
        case .hedgehog:
            ball(0.042, 0, 0.038, -0.008, [0.95, 0.88, 1.15], coat); ball(0.028, 0, 0.03, 0.036, [0.9, 0.85, 1.15], second)
            m.paint(coat, 4)
            for k in 0..<46 { let y = 0.1 + 0.88 * Float(k) / 46, a = Float(k) * 2.4, r = (1 - y * y).squareRoot(); let d = SIMD3<Float>(cos(a) * r, y, sin(a) * r * 1.1 - 0.15); m.rod(from: SIMD3(0, 0.036, -0.008) + d * 0.035, to: SIMD3(0, 0.036, -0.008) + d * 0.058, radius: 0.005, topRadius: 0.001, segments: 4) }
            ball(0.007, 0, 0.03, 0.07, .one, .ink); m.paint(.ink); for x: Float in [-0.013, 0.013] { m.sphere(0.005, at: xf(x, 0.042, 0.058), segments: 5, rings: 4) }
        case .dog:
            walker(legs: 0.045, body: 0.038, long: 1.5, neck: [0.016, 0.032], head: 0.032, snout: 1.2)
            m.paint(second == .canvas ? .wood : second); for s: Float in [-1, 1] { m.sphere(0.019, at: xf(s * 0.032, 0.115, 0.052, roll: s * 0.25, scale: [0.45, 1.25, 0.8]), segments: 8, rings: 6) }
            m.paint(coat); m.rod(from: [0, 0.09, -0.05], to: [0, 0.135, -0.082], radius: 0.009, topRadius: 0.005, segments: 5)
            m.paint(.red); m.torus(0.027, 0.006, at: xf(0, 0.1, 0.045, pitch: 0.4), segments: 12, sides: 4)
            if animal.coat == 2 { ball(0.017, 0.022, 0.095, -0.01, [0.6, 1, 1], .ink); ball(0.014, -0.024, 0.085, 0.02, [0.5, 1, 1]) }
        case .pig:
            walker(legs: 0.025, body: 0.048, long: 1.35, neck: [0.018, 0.008], head: 0.036, snout: 0.8)
            ball(0.016, 0, 0.078, 0.1, [1, 0.85, 0.5], second); m.paint(.ink); for x: Float in [-0.006, 0.006] { m.sphere(0.003, at: xf(x, 0.078, 0.109), segments: 4, rings: 3) }
            pointed(0.021, 0.105, 0.06, 0.024); m.paint(coat); m.torus(0.01, 0.004, at: xf(0, 0.08, -0.068, yaw: 0.4, pitch: .pi / 2), segments: 9, sides: 4)
        case .heron, .flamingo:
            let pink = animal.species == .flamingo
            m.paint(pink ? coat : .yellow, 2); for x: Float in [-0.011, 0.011] { m.cylinder(0.004, height: 0.12, at: xf(x, 0, 0), segments: 4) }
            ball(0.038, 0, 0.145, 0, [0.8, 0.8, 1.45], coat); m.paint(coat)
            for (a, b) in [([0, 0.155, 0.04], [0, 0.2, 0.065]), ([0, 0.2, 0.065], [0, 0.245, 0.04]), ([0, 0.245, 0.04], [0, 0.275, 0.055])] as [(SIMD3<Float>, SIMD3<Float>)] { m.rod(from: a, to: b, radius: 0.01, segments: 6) }
            ball(0.018, 0, 0.282, 0.062, [0.9, 0.9, 1.15])
            m.paint(second); if pink { m.rod(from: [0, 0.28, 0.078], to: [0, 0.258, 0.1], radius: 0.007, topRadius: 0.004, segments: 5) } else { m.cylinder(0.006, 0, height: 0.055, at: xf(0, 0.28, 0.076, pitch: .pi / 2), segments: 5); m.paint(.ink); m.rod(from: [0, 0.295, 0.055], to: [0, 0.285, 0.012], radius: 0.004, topRadius: 0.001, segments: 4) }
            m.paint(coat, 1); for s: Float in [-1, 1] { m.sphere(0.03, at: xf(s * 0.026, 0.15, -0.012, scale: [0.35, 0.65, 1.4]), segments: 8, rings: 5) }
            eyes(0.012, 0.287, 0.072, 0.004)
        case .squirrel:
            ball(0.032, 0, 0.04, 0, [0.85, 1.15, 0.95], coat); ball(0.02, 0, 0.04, 0.015, [0.8, 1.2, 0.8], second); ball(0.025, 0, 0.09, 0.012, [0.95, 0.95, 1.1], coat); pointed(0.013, 0.105, 0.008, 0.022)
            ball(0.024, 0, 0.035, -0.045, [0.8, 1.2, 1]); ball(0.028, 0, 0.078, -0.056, [0.8, 1.2, 1]); ball(0.025, 0, 0.115, -0.045, [0.8, 1, 1])
            ball(0.011, 0, 0.058, 0.036, [1, 1.2, 1], .thatchDark); ball(0.005, 0, 0.09, 0.04, .one, .ink); eyes(0.014, 0.097, 0.031, 0.005)
        case .turtle:
            m.paint(second); for x: Float in [-1, 1] { for z: Float in [-1, 1] { m.sphere(0.017, at: xf(x * 0.04, 0.013, z * 0.034, scale: [1.2, 0.7, 1]), segments: 7, rings: 5) } }
            ball(0.02, 0, 0.035, 0.07, [0.9, 0.9, 1.1]); m.paint(coat); m.dome(0.055, at: xf(0, 0.014, 0), scale: [0.95, 0.85, 1.1], segments: 14, rings: 6)
            m.paint(second, 2); m.torus(0.053, 0.006, at: xf(0, 0.016, 0, scale: [0.97, 1, 1.12]), segments: 18, sides: 4)
            for k in 0..<6 { let a = Float(k) * .pi / 3; ball(0.012, cos(a) * 0.032, 0.049, sin(a) * 0.037, [1, 0.4, 1]) }; ball(0.014, 0, 0.061, 0, [1, 0.35, 1])
            m.paint(.ink); for x: Float in [-0.01, 0.01] { m.sphere(0.004, at: xf(x, 0.041, 0.086), segments: 5, rings: 4) }
        case .cow:
            walker(legs: 0.055, body: 0.056, long: 1.45, neck: [0.024, 0.018], head: 0.036, snout: 1)
            ball(0.027, 0.034, 0.112, -0.03, [0.5, 1, 1.1], second); ball(0.024, -0.036, 0.108, 0.018, [0.45, 1, 1]); ball(0.02, 0.01, 0.142, 0.01, [1, 0.35, 1.2])
            ears(0.038, 0.128, 0.075, height: 0.03, width: 0.5, spread: 1.4); m.paint(.canvas); for s: Float in [-1, 1] { m.cylinder(0.007, 0, height: 0.03, at: xf(s * 0.02, 0.155, 0.08, roll: -s * 0.4), segments: 5) }
            ball(0.02, 0, 0.115, 0.118, [1.1, 0.8, 0.7], .pink)
        case .otter:
            ball(0.032, 0, 0.055, 0, [0.9, 1.7, 0.9], coat); ball(0.022, 0, 0.055, 0.014, [0.85, 1.8, 0.7], second); ball(0.03, 0, 0.122, 0.008, [1.05, 0.9, 1], coat); ball(0.016, 0, 0.114, 0.033, [1.2, 0.7, 0.7], second)
            m.paint(coat); m.rod(from: [0, 0.015, -0.02], to: [0.02, 0.01, -0.1], radius: 0.017, topRadius: 0.006, segments: 7); for x: Float in [-0.02, 0.02] { m.sphere(0.009, at: xf(x * 1.2, 0.143, 0.002), segments: 6, rings: 4); m.sphere(0.013, at: xf(x, 0.01, 0.024, scale: [1, 0.6, 1.5]), segments: 6, rings: 4); m.rod(from: [x * 1.3, 0.085, 0.012], to: [x * 0.4, 0.068, 0.04], radius: 0.008, segments: 5) }
            ball(0.012, 0, 0.068, 0.045, [1.3, 0.8, 0.8], .orange); ball(0.005, 0, 0.12, 0.044, .one, .ink); eyes(0.014, 0.13, 0.034, 0.005)
        case .owl:
            m.paint(.driftwood); m.cylinder(0.032, 0.027, height: 0.07, segments: 9)
            ball(0.037, 0, 0.112, 0, [0.95, 1.2, 0.9], coat); ball(0.028, 0, 0.102, 0.013, [0.85, 1.1, 0.8], second)
            for s: Float in [-1, 1] { ball(0.017, s * 0.014, 0.138, 0.026, [1, 1, 0.45], .canvas); ball(0.007, s * 0.014, 0.138, 0.034, .one, .ink); ball(0.024, s * 0.034, 0.108, -0.003, [0.4, 1.3, 1], coat) }
            pointed(0.021, 0.147, 0.008, 0.022); m.paint(.orange); m.cylinder(0.006, 0, height: 0.014, at: xf(0, 0.127, 0.034, pitch: 2), segments: 4)
        case .donkey:
            walker(legs: 0.065, body: 0.045, long: 1.5, neck: [0.03, 0.045], head: 0.028, snout: 1.7)
            ears(0.015, 0.175, 0.066, height: 0.055, width: 0.35, spread: 0.3); m.paint(.woodDark); m.rod(from: [0, 0.13, 0.035], to: [0, 0.185, 0.062], radius: 0.01, segments: 5); m.rod(from: [0, 0.11, -0.065], to: [0, 0.05, -0.078], radius: 0.005, topRadius: 0.009, segments: 5)
            m.paint(.red); m.box([0.078, 0.01, 0.045], at: xf(0, 0.142, -0.005), radius: 0.004)
        case .frog:
            ball(0.04, 0, 0.032, 0, [1.05, 0.75, 1.1], coat); ball(0.03, 0, 0.022, 0.014, [1, 0.65, 1.05], second)
            m.paint(coat); for s: Float in [-1, 1] { m.sphere(0.021, at: xf(s * 0.042, 0.018, -0.018, scale: [0.8, 0.85, 1.5]), segments: 8, rings: 5); m.sphere(0.01, at: xf(s * 0.03, 0.007, 0.038, scale: [1.3, 0.5, 1.5]), segments: 6, rings: 4); m.sphere(0.014, at: xf(s * 0.02, 0.062, 0.018), segments: 8, rings: 5) }
            for s: Float in [-1, 1] { ball(0.009, s * 0.02, 0.065, 0.027, .one, .white); ball(0.005, s * 0.02, 0.066, 0.034, .one, .ink) }
        case .penguin:
            ball(0.04, 0, 0.06, 0, [0.88, 1.35, 0.85], coat); ball(0.032, 0, 0.052, 0.012, [0.85, 1.3, 0.82], .white); ball(0.029, 0, 0.122, 0.004, .one, coat); ball(0.018, 0, 0.116, 0.017, [1.1, 0.95, 0.75], .white)
            m.paint(second); m.cylinder(0.008, 0, height: 0.022, at: xf(0, 0.116, 0.028, pitch: .pi / 2), segments: 5); for x: Float in [-0.016, 0.016] { m.sphere(0.013, at: xf(x, 0.006, 0.02, scale: [1, 0.45, 1.5]), segments: 6, rings: 4) }
            m.paint(coat); for s: Float in [-1, 1] { m.sphere(0.026, at: xf(s * 0.04, 0.066, 0, roll: s * 0.3, scale: [0.28, 1.2, 0.65]), segments: 7, rings: 5) }
            m.paint(.ink); for x: Float in [-0.01, 0.01] { m.sphere(0.004, at: xf(x, 0.126, 0.03), segments: 5, rings: 4) }
        case .badger:
            walker(legs: 0.02, body: 0.042, long: 1.55, neck: [0.022, 0.006], head: 0.028, snout: 1.4, legPaint: .ink)
            m.paint(second); m.box([0.012, 0.012, 0.06], at: xf(0, 0.096, 0.075, pitch: 0.3), radius: 0.005); m.paint(.ink); for s: Float in [-1, 1] { m.box([0.009, 0.012, 0.045], at: xf(s * 0.016, 0.09, 0.077, pitch: 0.3), radius: 0.004); m.sphere(0.009, at: xf(s * 0.023, 0.094, 0.05), segments: 6, rings: 4) }
            ball(0.015, 0, 0.055, -0.075, [0.8, 0.7, 1.4], coat)
        case .swan:
            ball(0.045, 0, 0.042, -0.01, [0.9, 0.8, 1.45], coat); m.paint(coat)
            for (a, b) in [([0, 0.05, 0.04], [0, 0.11, 0.066]), ([0, 0.11, 0.066], [0, 0.16, 0.048]), ([0, 0.16, 0.048], [0, 0.18, 0.066])] as [(SIMD3<Float>, SIMD3<Float>)] { m.rod(from: a, to: b, radius: 0.012, segments: 7) }
            ball(0.018, 0, 0.182, 0.072, [0.9, 0.9, 1.2]); m.paint(second); m.cylinder(0.008, 0.002, height: 0.03, at: xf(0, 0.178, 0.088, pitch: .pi / 2), segments: 5)
            m.paint(coat, 4); for s: Float in [-1, 1] { m.sphere(0.036, at: xf(s * 0.032, 0.062, -0.025, pitch: 0.35, scale: [0.35, 0.8, 1.45]), segments: 9, rings: 6) }; eyes(0.012, 0.188, 0.084, 0.004)
        case .bear:
            ball(0.05, 0, 0.056, 0, [0.95, 1.08, 0.9], coat); ball(0.032, 0, 0.05, 0.022, [0.95, 1.05, 0.75], second); ball(0.038, 0, 0.128, 0.006, [1.06, 0.95, 0.95], coat); for s: Float in [-1, 1] { ball(0.014, s * 0.029, 0.158, 0, .one, coat); ball(0.018, s * 0.034, 0.016, 0.036, [1, 0.95, 1.2]); ball(0.015, s * 0.048, 0.075, 0.022, [0.9, 1.6, 0.9]) }
            ball(0.018, 0, 0.12, 0.036, [1.15, 0.85, 0.85], second); ball(0.006, 0, 0.126, 0.051, .one, .ink); eyes(0.015, 0.138, 0.037, 0.0055)
        case .peacock:
            for k in 0..<11 {
                let a = (Float(k) / 10 - 0.5) * 2.5
                m.with(xf(0, 0.05, -0.025, pitch: -0.18, roll: -a)) { f in f.paint(second, k % 2 == 0 ? 3 : 2); f.sphere(0.07, at: xf(0, 0.075, 0), scale: [0.24, 1.05, 0.07], segments: 9, rings: 7); f.paint(.yellow); f.sphere(0.013, at: xf(0, 0.122, 0.004), scale: [1, 1.1, 0.35], segments: 8, rings: 5); f.paint(.seaBlue, 1); f.sphere(0.007, at: xf(0, 0.122, 0.008), scale: [1, 1, 0.4], segments: 6, rings: 4) }
            }
            m.paint(.thatchDark); for x: Float in [-0.01, 0.01] { m.cylinder(0.004, height: 0.03, at: xf(x, 0, 0), segments: 4) }
            ball(0.03, 0, 0.05, 0, [0.85, 0.85, 1.3], coat); m.paint(coat); m.rod(from: [0, 0.06, 0.025], to: [0, 0.115, 0.038], radius: 0.012, topRadius: 0.009, segments: 7); ball(0.015, 0, 0.123, 0.04); m.paint(.brass); m.cylinder(0.005, 0, height: 0.017, at: xf(0, 0.121, 0.053, pitch: .pi / 2), segments: 4)
            for k in -1...1 { m.rod(from: [0, 0.135, 0.037], to: [Float(k) * 0.01, 0.158, 0.034], radius: 0.002, segments: 3) }; eyes(0.01, 0.127, 0.049, 0.0035)
        case .seal:
            m.paint(coat); m.rod(from: [0, 0.035, 0.03], to: [0, 0.018, -0.085], radius: 0.036, topRadius: 0.012, segments: 11); ball(0.038, 0, 0.055, 0.03, [0.92, 1.2, 0.95]); ball(0.031, 0, 0.103, 0.046); ball(0.016, 0, 0.096, 0.073, [1.25, 0.75, 0.8], second); ball(0.005, 0, 0.102, 0.086, .one, .ink)
            m.paint(coat, 2); for s: Float in [-1, 1] { m.sphere(0.022, at: xf(s * 0.045, 0.012, 0.035, yaw: s * 0.5, scale: [1.3, 0.3, 0.75]), segments: 7, rings: 5); m.sphere(0.018, at: xf(s * 0.016, 0.014, -0.1, yaw: -s * 0.4, scale: [0.6, 0.3, 1.4]), segments: 7, rings: 5) }; eyes(0.015, 0.112, 0.071, 0.006)
        }
        if let outfit = animal.outfit {
            // Where the hat sits: the middle of the head and its size.
            let (y, z, r): (Float, Float, Float) = switch animal.species {
            case .rabbit: (0.09, 0.033, 0.031)
            case .fox: (0.097, 0.061, 0.03)
            case .sheep: (0.122, 0.064, 0.027)
            case .cat: (0.105, 0.012, 0.032)
            case .deer: (0.17, 0.067, 0.025)
            case .duckling: (0.088, 0.027, 0.025)
            case .hedgehog: (0.062, 0.002, 0.034)
            case .dog: (0.115, 0.056, 0.032)
            case .pig: (0.081, 0.063, 0.036)
            case .heron, .flamingo: (0.282, 0.06, 0.021)
            case .squirrel: (0.09, 0.012, 0.025)
            case .turtle: (0.035, 0.07, 0.022)
            case .cow: (0.129, 0.081, 0.036)
            case .otter: (0.122, 0.006, 0.03)
            case .owl: (0.127, 0.004, 0.031)
            case .donkey: (0.155, 0.077, 0.028)
            case .frog: (0.05, 0.012, 0.03)
            case .penguin: (0.122, 0.004, 0.029)
            case .badger: (0.088, 0.052, 0.028)
            case .swan: (0.182, 0.07, 0.021)
            case .bear: (0.128, 0.006, 0.038)
            case .peacock: (0.123, 0.038, 0.018)
            case .seal: (0.103, 0.044, 0.031)
            }
            wear(outfit, &m, at: xf(0, y + r * 0.62, z - r * 0.1, pitch: -0.16, scale: SIMD3(repeating: r)))
        }
        let root = finish(m, name: "animal")
        root.children.first?.scale = SIMD3(repeating: onIsland ? islandScale(animal.species) : 1.55)
        return root
    }

    /// Drawn for a head one unit across the middle, sitting on the crown of it.
    private static func wear(_ outfit: HarborAnimal.Outfit, _ mesh: inout IslandMesh, at place: float4x4) {
        mesh.with(place) { m in
            switch outfit {
            case .strawHat:
                m.paint(.thatch); m.cylinder(1.5, 1.4, height: 0.12, segments: 16); m.dome(0.86, at: xf(0, 0.1, 0), scale: [1, 0.85, 1], segments: 12, rings: 4)
                m.paint(.red); m.cylinder(0.9, 0.86, height: 0.24, at: xf(0, 0.1, 0), segments: 14)
            case .flowerCrown:
                m.paint(.pine); m.torus(0.88, 0.13, at: xf(0, 0.16, 0), segments: 14, sides: 5)
                for k in 0..<9 {
                    let a = Float(k) * 2 * .pi / 9 + .pi / 2, paints: [IslandSwatch] = [.pink, .yellow, .white]
                    m.paint(paints[k % 3], 4); m.sphere(0.3, at: xf(cos(a) * 0.92, 0.24, sin(a) * 0.92, scale: [1, 0.8, 1]), segments: 7, rings: 5)
                    m.paint(k % 3 == 1 ? .orange : .yellow); m.sphere(0.12, at: xf(cos(a) * 1.08, 0.36, sin(a) * 1.08), segments: 5, rings: 4)
                }
            case .woolHat:
                m.paint(.seaBlue); m.dome(0.98, at: xf(0, 0.12, 0), scale: [1, 1.15, 1], segments: 14, rings: 5)
                m.paint(.white); m.torus(0.92, 0.2, at: xf(0, 0.14, 0), segments: 16, sides: 6); m.sphere(0.34, at: xf(0, 1.32, 0), segments: 9, rings: 6)
            case .sailorCap:
                m.paint(.white, 4); m.cylinder(0.82, 1.12, height: 0.42, at: xf(0, 0.16, 0), segments: 16); m.dome(1.12, at: xf(0, 0.56, 0), scale: [1, 0.24, 1], segments: 16, rings: 3)
                m.paint(.ink); m.cylinder(0.88, height: 0.24, at: xf(0, 0.04, 0), segments: 16); m.sphere(0.5, at: xf(0, 0.06, 0.78, pitch: 0.25, scale: [1.2, 0.14, 0.8]), segments: 10, rings: 4)
                m.paint(.brass); m.sphere(0.15, at: xf(0, 0.2, 0.9), segments: 7, rings: 5)
            case .goldCrown:
                m.paint(.yellow, 1); m.cylinder(0.76, 0.84, height: 0.42, segments: 14)
                for k in 0..<7 {
                    let a = Float(k) * 2 * .pi / 7 + .pi / 2
                    m.paint(.yellow, 1); m.cylinder(0.26, 0, height: 0.55, at: xf(cos(a) * 0.7, 0.38, sin(a) * 0.7), segments: 5)
                    m.paint(k % 2 == 0 ? .red : .seaBlue); m.sphere(0.13, at: xf(cos(a) * 0.82, 0.24, sin(a) * 0.82), segments: 6, rings: 4)
                }
            case .bow:
                m.paint(.red); for s: Float in [-1, 1] { m.sphere(0.62, at: xf(s * 0.66, 0.4, 0.1, roll: s * 0.45, scale: [1, 0.72, 0.42]), segments: 10, rings: 6) }
                m.paint(.red, 1); m.sphere(0.27, at: xf(0, 0.32, 0.14), segments: 8, rings: 6)
            }
        }
    }
}
