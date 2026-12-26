import RealityKit
import UIKit

/// Sky, light, sea and the little living extras (smoke, gulls, foam) around the harbor.
@MainActor
enum IslandEnvironment {
    /// The warm haze the diorama floats in; the sea fades into it at the edges.
    static let haze = SIMD3<Float>(0.953, 0.918, 0.846)
    static let hazeColor = UIColor(red: CGFloat(haze.x), green: CGFloat(haze.y), blue: CGFloat(haze.z), alpha: 1)

    // MARK: Light

    static func sun() -> DirectionalLight {
        let sun = DirectionalLight()
        sun.light.color = UIColor(red: 1.0, green: 0.88, blue: 0.72, alpha: 1)
        sun.light.intensity = 2600
        sun.shadow = DirectionalLightComponent.Shadow(maximumDistance: 13, depthBias: 2.0)
        sun.look(at: .zero, from: [-5, 4.4, 3.2], relativeTo: nil)
        return sun
    }

    /// Image-based fill from a soft warm sky painted in code, so shadows are lifted and never black.
    static func applySkyLighting(to view: ARView) {
        // iOS 17 can only bake environments from bundled assets; it keeps RealityKit's default fill and a stronger sun.
        guard #available(iOS 18.0, *) else { return }
        Task { @MainActor [weak view] in
            guard let image = skyImage(), let resource = try? await EnvironmentResource(equirectangular: image) else { return }
            view?.environment.lighting.resource = resource
            view?.environment.lighting.intensityExponent = 0.35
        }
    }

    /// Equirectangular sky: pale warm zenith, peach horizon, a bright patch where the sun is, sea-teal below.
    static func skyImage(width: Int = 128, height: Int = 64) -> CGImage? {
        var pixels = [UInt8](repeating: 255, count: width * height * 4)
        let zenith = SIMD3<Float>(0.80, 0.86, 0.92)
        let horizon = SIMD3<Float>(1.0, 0.88, 0.74)
        let ground = SIMD3<Float>(0.42, 0.58, 0.58)
        let sunDir = simd_normalize(SIMD3<Float>(-5, 4.4, 3.2))
        for y in 0..<height {
            let v = (Float(y) + 0.5) / Float(height)
            let elevation = (0.5 - v) * .pi
            for x in 0..<width {
                let u = (Float(x) + 0.5) / Float(width)
                let azimuth = (u - 0.5) * 2 * .pi
                let dir = SIMD3(cos(elevation) * sin(azimuth), sin(elevation), cos(elevation) * cos(azimuth))
                var c: SIMD3<Float>
                if elevation >= 0 {
                    c = simd_mix(horizon, zenith, SIMD3(repeating: pow(sin(elevation), 0.6)))
                } else {
                    c = simd_mix(horizon * 0.9, ground, SIMD3(repeating: min(1, pow(-sin(elevation), 0.5) * 1.3)))
                }
                let glow = pow(max(0, simd_dot(dir, sunDir)), 24)
                c += SIMD3(1.0, 0.85, 0.6) * glow
                c = simd_clamp(c, .zero, .one)
                let i = (y * width + x) * 4
                pixels[i] = UInt8(c.x * 255)
                pixels[i + 1] = UInt8(c.y * 255)
                pixels[i + 2] = UInt8(c.z * 255)
            }
        }
        return IslandImages.cgImage(width: width, height: height, rgba: pixels)
    }

    // MARK: Sea

    static let shallows = SIMD3<Float>(0.62, 0.86, 0.81)
    static let turquoise = SIMD3<Float>(0.40, 0.74, 0.76)
    static let teal = SIMD3<Float>(0.25, 0.57, 0.64)
    static let deep = SIMD3<Float>(0.24, 0.48, 0.56)
    static let seaRadius: Float = 24

    /// Depth by distance from the shore, fading into the haze far out.
    static func seaColor(shoreDistance d: Float, radius r: Float) -> SIMD3<Float> {
        func smooth(_ a: Float, _ b: Float, _ x: Float) -> Float {
            let t = max(0, min(1, (x - a) / (b - a)))
            return t * t * (3 - 2 * t)
        }
        var c = simd_mix(shallows, turquoise, SIMD3(repeating: smooth(0.05, 0.75, d)))
        c = simd_mix(c, teal, SIMD3(repeating: smooth(0.6, 3.0, d)))
        c = simd_mix(c, deep, SIMD3(repeating: smooth(3.5, 7.5, d)))
        // Painted swell lines following the coast.
        for band: Float in [0.42, 0.95] {
            let line = max(0, 1 - abs(d - band) / 0.05)
            c = simd_mix(c, shallows + 0.06, SIMD3(repeating: line * (band < 0.5 ? 0.18 : 0.1)))
        }
        return simd_mix(c, haze, SIMD3(repeating: smooth(10, 21, r)))
    }

    /// The sea and the foam around the first island. `stage` is how much land has joined it.
    static func sea(stage: Int) -> Entity {
        // Each coast as a lookup by angle; working it out for every pixel would stall the frame new land appears on.
        let coasts = HarborLand.masses(stage: stage).map { mass in
            (mass.center, (0..<512).map { mass.sand.shore(Float($0) / 512 * 2 * .pi) })
        }
        let size = 512
        var pixels = [UInt8](repeating: 255, count: size * size * 4)
        for y in 0..<size {
            for x in 0..<size {
                let wx = ((Float(x) + 0.5) / Float(size) - 0.5) * 2 * seaRadius
                // Texture rows run top (far, -z) to bottom (near, +z).
                let wz = ((Float(y) + 0.5) / Float(size) - 0.5) * 2 * seaRadius
                let r = (wx * wx + wz * wz).squareRoot()
                var d = Float.infinity
                for (center, shore) in coasts {
                    let lx = wx - center.x, lz = wz - center.y
                    let k = Int((atan2(lz, lx) / (2 * .pi) + 1) * 512) & 511
                    d = min(d, (lx * lx + lz * lz).squareRoot() - shore[k])
                }
                let c = simd_clamp(seaColor(shoreDistance: max(0, d), radius: r), .zero, .one)
                let i = (y * size + x) * 4
                pixels[i] = UInt8(c.x * 255)
                pixels[i + 1] = UInt8(c.y * 255)
                pixels[i + 2] = UInt8(c.z * 255)
            }
        }
        var material = UnlitMaterial(color: UIColor(red: 0.25, green: 0.57, blue: 0.64, alpha: 1))
        if let image = IslandImages.cgImage(width: size, height: size, rgba: pixels),
           let texture = IslandImages.texture(image, mipmaps: true) {
            material.color = .init(tint: .white, texture: .init(texture))
        }
        // Our own quad, so the texture's rows line up with the coast the same way the palette UVs do.
        var descriptor = MeshDescriptor(name: "sea")
        let r = seaRadius
        descriptor.positions = MeshBuffers.Positions([[-r, 0, -r], [r, 0, -r], [r, 0, r], [-r, 0, r]])
        descriptor.normals = MeshBuffers.Normals(Array(repeating: SIMD3<Float>(0, 1, 0), count: 4))
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates([[0, 1], [1, 1], [1, 0], [0, 0]])
        // A wide apron in the haze colour of the texture's edge, so no angle or zoom shows where the sea stops.
        let far: Float = 120
        descriptor.positions = MeshBuffers.Positions(descriptor.positions.elements + [[-far, -0.02, -far], [far, -0.02, -far], [far, -0.02, far], [-far, -0.02, far]])
        descriptor.normals = MeshBuffers.Normals(Array(repeating: SIMD3<Float>(0, 1, 0), count: 8))
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates([[0, 1], [1, 1], [1, 0], [0, 0]] + Array(repeating: SIMD2<Float>(0.004, 0.996), count: 4))
        descriptor.primitives = .triangles([0, 2, 1, 0, 3, 2, 4, 6, 5, 4, 7, 6])
        let mesh = (try? MeshResource.generate(from: [descriptor])) ?? .generatePlane(width: r * 2, depth: r * 2)
        let water = ModelEntity(mesh: mesh, materials: [material])
        water.name = "sea"
        let root = Entity()
        root.addChild(water)
        root.addChild(foam(shore: { HarborLand.main.sand.shore($0) }, name: "foam"))
        return root
    }

    /// A soft white ring hugging a coastline, plus a fainter one further out; the scene makes them breathe.
    static func foam(shore: @escaping (Float) -> Float, name: String, columns: Int = 96) -> Entity {
        let root = Entity()
        root.name = name
        for (k, band) in [(Float(-0.035), Float(0.06)), (Float(0.16), Float(0.2))].enumerated() {
            var m = IslandMesh()
            m.foam()
            m.surface(rows: 2, columns: columns, wrap: true, point: { i, j in
                let a = Float(j) / Float(columns) * 2 * .pi
                let r = shore(a) + (i == 0 ? band.0 : band.1)
                return SIMD3(cos(a) * r, 0.006 + Float(k) * 0.002, sin(a) * r)
            })
            let ring = m.entity(name: k == 0 ? "foam-inner" : "foam-outer")
            root.addChild(ring)
        }
        return root
    }

    /// Unlit shallows around a small island, matching the colour painted into the sea near the main shore.
    static func shallowsDisc(shore: @escaping (Float) -> Float, reach: Float, columns: Int = 40) -> ModelEntity {
        var m = IslandMesh()
        m.surface(rows: 2, columns: columns, wrap: true, point: { i, j in
            let a = Float(j) / Float(columns) * 2 * .pi
            let r = i == 0 ? 0.01 : shore(a) + reach
            return SIMD3(cos(a) * r, 0.003, sin(a) * r)
        })
        let entity = m.entity(name: "shallows")
        var material = UnlitMaterial(color: UIColor(red: CGFloat(shallows.x), green: CGFloat(shallows.y), blue: CGFloat(shallows.z), alpha: 1))
        material.blending = .transparent(opacity: .init(floatLiteral: 0.75))
        entity.model?.materials = [material, material, material]
        return entity
    }

    // MARK: Smoke

    /// Low-poly so a puff reads as a soft blob, not a polished ball.
    private static let puffMesh: MeshResource = {
        var m = IslandMesh()
        m.foam()
        m.sphere(0.03, segments: 8, rings: 5)
        return m.entity(name: "puff").model?.mesh ?? MeshResource.generateSphere(radius: 0.03)
    }()
    /// Fading is done by swapping between a few fixed opacities (iOS 17 has no per-entity opacity).
    private static let fadeSteps = 10
    private static func fadeLadder(_ color: UIColor, maxOpacity: Float) -> [UnlitMaterial] {
        (0...fadeSteps).map { k in
            var material = UnlitMaterial(color: color)
            material.blending = .transparent(opacity: .init(floatLiteral: maxOpacity * Float(k) / Float(fadeSteps)))
            return material
        }
    }
    private static let puffMaterials = fadeLadder(UIColor(red: 0.95, green: 0.94, blue: 0.92, alpha: 1), maxOpacity: 0.42)

    /// Shows `entity` at `level` (0...1) of its ladder's full opacity, hiding it entirely at zero.
    private static func fade(_ entity: ModelEntity, _ level: Float, ladder: [UnlitMaterial]) {
        let k = Int((min(max(level, 0), 1) * Float(fadeSteps)).rounded())
        entity.isEnabled = k > 0
        guard k > 0 else { return }
        let material = ladder[k]
        if entity.model?.materials.count == 3 {
            entity.model?.materials = [material, material, material]
        } else {
            entity.model?.materials = [material]
        }
    }

    static let puffsPerChimney = 5

    static func puffs() -> [ModelEntity] {
        (0..<puffsPerChimney).map { _ in
            let puff = ModelEntity(mesh: puffMesh, materials: Array(repeating: puffMaterials[0], count: 3))
            puff.scale = .zero
            puff.isEnabled = false
            return puff
        }
    }

    /// Wisps of smoke: each puff starts small and faint at the chimney, swells and thins as it rises
    /// and drifts with the breeze, and is gone before it's large.
    static func animatePuffs(_ puffs: [ModelEntity], time: Float, seed: Float) {
        for (k, puff) in puffs.enumerated() {
            let p = (time * 0.11 + Float(k) / Float(puffs.count) + seed).truncatingRemainder(dividingBy: 1)
            let size = 0.35 + p * 1.9
            let fadeIn = min(1, p * 6)
            let fadeOut = (1 - p) * (1 - p)
            puff.position = SIMD3(p * 0.16 + 0.015 * sin(time * 0.6 + Float(k) * 1.7), p * 0.3, -p * 0.05)
            puff.scale = SIMD3(size, size * 0.85, size)
            fade(puff, fadeIn * fadeOut, ladder: puffMaterials)
        }
    }

    // MARK: Embers

    private static let emberMesh = MeshResource.generateBox(size: 0.008)
    private static let emberMaterials = fadeLadder(UIColor(red: 1.0, green: 0.62, blue: 0.25, alpha: 1), maxOpacity: 1)

    static func embers() -> [ModelEntity] {
        (0..<6).map { _ in
            let ember = ModelEntity(mesh: emberMesh, materials: [emberMaterials[0]])
            ember.isEnabled = false
            return ember
        }
    }

    /// Sparks that rise, wander and wink out.
    static func animateEmbers(_ embers: [ModelEntity], time: Float, seed: Float) {
        for (k, ember) in embers.enumerated() {
            let speed: Float = 0.35 + Float(k % 3) * 0.08
            let p = (time * speed + Float(k) / Float(embers.count) + seed).truncatingRemainder(dividingBy: 1)
            let swirl = Float(k) * 1.3 + seed
            ember.position = SIMD3(0.03 * sin(time * 2 + swirl) * p, p * 0.24, 0.03 * cos(time * 1.7 + swirl) * p)
            ember.scale = SIMD3(repeating: 1 - p * 0.6)
            fade(ember, (1 - p) * min(1, p * 8), ladder: emberMaterials)
        }
    }

    // MARK: Gulls

    static func gull(seed: Int) -> Entity {
        var rng = IslandRandom("gull-\(seed)")
        var body = IslandMesh()
        body.paint(.gull)
        body.sphere(0.03, scale: [0.75, 0.7, 1.6], segments: 8, rings: 5)
        body.sphere(0.02, at: xf(0, 0.016, 0.045), segments: 7, rings: 4)
        body.paint(.yellow, 2)
        body.cylinder(0.006, 0, height: 0.022, at: xf(0, 0.014, 0.062, pitch: .pi / 2), segments: 4)
        body.paint(.gullTip, 3)
        body.box([0.03, 0.006, 0.03], at: xf(0, 0.004, -0.055, pitch: 0.1), radius: 0.002)
        let root = Entity()
        root.name = "gull"
        root.addChild(body.entity(name: "gull-body"))
        for side: Float in [-1, 1] {
            var wing = IslandMesh()
            wing.paint(.gull, rng.shade(1))
            wing.box([0.07, 0.006, 0.04], at: xf(side * 0.035, 0, 0, roll: side * 0.25), radius: 0.003)
            wing.paint(.gull, 2)
            wing.box([0.065, 0.005, 0.032], at: xf(side * 0.098, 0.006, -0.004, yaw: side * 0.15, roll: -side * 0.2), radius: 0.003)
            wing.paint(.gullTip, 2)
            wing.box([0.025, 0.005, 0.026], at: xf(side * 0.135, 0.0, -0.008, yaw: side * 0.2, roll: -side * 0.2), radius: 0.003)
            let pivot = Entity()
            pivot.name = side < 0 ? "wing-l" : "wing-r"
            pivot.position = [side * 0.015, 0.008, 0]
            pivot.addChild(wing.entity(name: "wing"))
            root.addChild(pivot)
        }
        return root
    }

    struct GullPath {
        let center: SIMD2<Float>
        let radius: Float
        let height: Float
        /// Radians per second (signed); slow, lazy loops.
        let speed: Float
        let phase: Float
    }

    static func gullPath(_ index: Int) -> GullPath {
        var rng = IslandRandom("gull-path-\(index)")
        let a = rng.range(0, 2 * .pi)
        let offset = rng.range(0, 1.6)
        return GullPath(
            center: [cos(a) * offset, sin(a) * offset + 0.4],
            radius: rng.range(1.6, 3.4),
            height: rng.range(1.5, 2.4),
            speed: (rng.chance(0.5) ? 1 : -1) * rng.range(0.1, 0.16),
            phase: rng.range(0, 2 * .pi)
        )
    }

    static func animateGull(_ gull: Entity, path: GullPath, time: Float, index: Int) {
        let a = path.phase + time * path.speed
        let bob = 0.08 * sin(time * 0.5 + Float(index))
        gull.position = [path.center.x + cos(a) * path.radius, path.height + bob, path.center.y + sin(a) * path.radius]
        let vx = -sin(a) * path.speed, vz = cos(a) * path.speed
        let heading = atan2(vx, vz)
        let bank: Float = path.speed > 0 ? -0.28 : 0.28
        gull.orientation = simd_quatf(angle: heading, axis: [0, 1, 0]) * simd_quatf(angle: bank, axis: [0, 0, 1])
        // Mostly gliding, with a few slow flaps now and then.
        let cycle = (time * 0.12 + Float(index) * 0.37).truncatingRemainder(dividingBy: 1)
        let flapping = cycle < 0.22
        let flap: Float = flapping ? 0.45 * sin(time * 5.5) : 0.08 * sin(time * 0.9 + Float(index))
        gull.findEntity(named: "wing-l")?.orientation = simd_quatf(angle: -flap, axis: [0, 0, 1])
        gull.findEntity(named: "wing-r")?.orientation = simd_quatf(angle: flap, axis: [0, 0, 1])
    }
}

/// Soft blur fading in at the top and bottom edges, for a gentle tilt-shift miniature look.
final class TiltShiftOverlay: UIView {
    private let top = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialLight))
    private let bottom = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialLight))
    private let topMask = CAGradientLayer()
    private let bottomMask = CAGradientLayer()
    private let topFraction: CGFloat
    private let bottomFraction: CGFloat

    init(top: CGFloat, bottom: CGFloat) {
        topFraction = top
        bottomFraction = bottom
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        for (view, mask, flipped) in [(self.top, topMask, false), (self.bottom, bottomMask, true)] {
            mask.colors = [UIColor.black.cgColor, UIColor.black.withAlphaComponent(0.6).cgColor, UIColor.clear.cgColor]
            mask.locations = [0, 0.35, 1]
            mask.startPoint = CGPoint(x: 0.5, y: flipped ? 1 : 0)
            mask.endPoint = CGPoint(x: 0.5, y: flipped ? 0 : 1)
            view.layer.mask = mask
            view.alpha = 0.6
            addSubview(view)
        }
        // Warm haze over the blur, so the edges melt into the paper colour instead of greying out.
        for (layer, flipped) in [(topHaze, false), (bottomHaze, true)] {
            let haze = IslandEnvironment.hazeColor
            layer.colors = [haze.withAlphaComponent(0.85).cgColor, haze.withAlphaComponent(0.35).cgColor, haze.withAlphaComponent(0).cgColor]
            layer.locations = [0, 0.4, 1]
            layer.startPoint = CGPoint(x: 0.5, y: flipped ? 1 : 0)
            layer.endPoint = CGPoint(x: 0.5, y: flipped ? 0 : 1)
            self.layer.addSublayer(layer)
        }
    }

    private let topHaze = CAGradientLayer()
    private let bottomHaze = CAGradientLayer()

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let topHeight = bounds.height * topFraction
        let bottomHeight = bounds.height * bottomFraction
        top.frame = CGRect(x: 0, y: 0, width: bounds.width, height: topHeight)
        bottom.frame = CGRect(x: 0, y: bounds.height - bottomHeight, width: bounds.width, height: bottomHeight)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        topMask.frame = top.bounds
        bottomMask.frame = bottom.bounds
        topHaze.frame = top.frame
        bottomHaze.frame = bottom.frame
        CATransaction.commit()
        top.isHidden = topHeight < 1
        bottom.isHidden = bottomHeight < 1
    }
}
