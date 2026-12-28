import RealityKit
import UIKit
import simd

/// Builds one merged mesh out of many small primitives, so a detailed cottage is a single entity.
/// Every vertex carries a palette UV (see `IslandPaint`) instead of its own material, which keeps the
/// whole harbor on a couple of shared materials.
struct IslandMesh {
    private(set) var positions: [SIMD3<Float>] = []
    private(set) var normals: [SIMD3<Float>] = []
    private(set) var uvs: [SIMD2<Float>] = []
    private(set) var indices: [UInt32] = []
    private(set) var faceSlots: [UInt32] = []

    /// Applied to everything added; push with `with(_:_:)`.
    private(set) var transform = matrix_identity_float4x4 {
        didSet { normalMatrix = Self.normalMatrix(transform) }
    }
    private var normalMatrix = matrix_identity_float3x3
    var paint = IslandPaint(.white)

    var isEmpty: Bool { indices.isEmpty }
    var vertexCount: Int { positions.count }

    /// Below 1, round things get fewer sides and boxes get plain edges. For small pieces the island has a great many of.
    var detail: Float = 1
    private func eased(_ count: Int, least: Int) -> Int { detail >= 1 || count <= least ? count : max(least, Int((Float(count) * detail).rounded())) }

    /// Colors to use in place of others, so one model can come in several.
    var recolor: [IslandSwatch: IslandSwatch] = [:]

    mutating func paint(_ swatch: IslandSwatch, _ shade: Int = IslandPaint.baseShade) {
        paint = IslandPaint(recolor[swatch] ?? swatch, shade)
    }

    mutating func glow() { paint = .glow }

    mutating func foam() { paint = .foam }

    /// Runs `body` with `local` composed onto the current transform.
    mutating func with(_ local: float4x4, _ body: (inout IslandMesh) -> Void) {
        let saved = transform
        transform = transform * local
        body(&self)
        transform = saved
    }

    // MARK: Low level

    private static func normalMatrix(_ m: float4x4) -> float3x3 {
        let upper = float3x3(
            SIMD3(m.columns.0.x, m.columns.0.y, m.columns.0.z),
            SIMD3(m.columns.1.x, m.columns.1.y, m.columns.1.z),
            SIMD3(m.columns.2.x, m.columns.2.y, m.columns.2.z)
        )
        return upper.inverse.transpose
    }

    private mutating func vertex(_ p: SIMD3<Float>, _ n: SIMD3<Float>) -> UInt32 {
        let w = transform * SIMD4(p, 1)
        positions.append(SIMD3(w.x, w.y, w.z))
        let tn = normalMatrix * n
        let len = simd_length(tn)
        normals.append(len > 1e-6 ? tn / len : SIMD3(0, 1, 0))
        uvs.append(paint.uv)
        return UInt32(positions.count - 1)
    }

    /// Adds a triangle, ordering it so its front faces along its vertex normals.
    private mutating func triangle(_ a: UInt32, _ b: UInt32, _ c: UInt32) {
        let pa = positions[Int(a)], pb = positions[Int(b)], pc = positions[Int(c)]
        let face = simd_cross(pb - pa, pc - pa)
        guard simd_length_squared(face) > 1e-14 else { return }
        let n = normals[Int(a)] + normals[Int(b)] + normals[Int(c)]
        if simd_dot(face, n) >= 0 {
            indices.append(contentsOf: [a, b, c])
        } else {
            indices.append(contentsOf: [a, c, b])
        }
        faceSlots.append(paint.slot)
    }

    /// A flat triangle in local space.
    mutating func flatTriangle(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>, facing: SIMD3<Float>? = nil) {
        var n = simd_cross(b - a, c - a)
        guard simd_length_squared(n) > 1e-14 else { return }
        n = simd_normalize(n)
        if let facing, simd_dot(n, facing) < 0 { n = -n }
        triangle(vertex(a, n), vertex(b, n), vertex(c, n))
    }

    /// A flat quad in local space (a, b, c, d around the edge).
    mutating func flatQuad(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ c: SIMD3<Float>, _ d: SIMD3<Float>, facing: SIMD3<Float>? = nil) {
        var n = simd_cross(b - a, c - a) + simd_cross(c - a, d - a)
        guard simd_length_squared(n) > 1e-14 else { return }
        n = simd_normalize(n)
        if let facing, simd_dot(n, facing) < 0 { n = -n }
        let ia = vertex(a, n), ib = vertex(b, n), ic = vertex(c, n), id = vertex(d, n)
        triangle(ia, ib, ic)
        triangle(ia, ic, id)
    }

    // MARK: Primitives

    /// A box, optionally with rounded edges. `bands` is how many steps each rounded edge gets.
    mutating func box(_ size: SIMD3<Float>, at local: float4x4 = matrix_identity_float4x4, radius: Float = 0, bands: Int = 1) {
        let radius = detail < 1 ? 0 : radius
        with(local) { $0.box(size, radius: radius, bands: bands) }
    }

    private mutating func box(_ size: SIMD3<Float>, radius: Float, bands: Int) {
        let h = size / 2
        let r = max(0, min(radius, size.min() / 2 - 0.0005))
        let steps = r > 0.0005 ? max(1, bands) : 0
        func grid(_ half: Float) -> [Float] {
            guard steps > 0 else { return [-half, half] }
            var values: [Float] = []
            for k in 0...steps { values.append(-half + r * Float(k) / Float(steps)) }
            for k in 0...steps { values.append(half - r + r * Float(k) / Float(steps)) }
            return values
        }
        let inner = h - SIMD3(repeating: r)
        for axis in 0..<3 {
            let u = (axis + 1) % 3, v = (axis + 2) % 3
            let gu = grid(h[u]), gv = grid(h[v])
            for sign: Float in [-1, 1] {
                var ids: [[UInt32]] = []
                for a in gu {
                    var row: [UInt32] = []
                    for b in gv {
                        var p = SIMD3<Float>(repeating: 0)
                        p[axis] = sign * h[axis]
                        p[u] = a
                        p[v] = b
                        var n = SIMD3<Float>(repeating: 0)
                        var pos = p
                        if steps > 0 {
                            let clamped = simd_clamp(p, -inner, inner)
                            let d = p - clamped
                            let len = simd_length(d)
                            if len > 1e-6 {
                                n = d / len
                                pos = clamped + n * r
                            }
                        }
                        if simd_length_squared(n) < 0.5 { n[axis] = sign }
                        row.append(vertex(pos, n))
                    }
                    ids.append(row)
                }
                for i in 0..<(gu.count - 1) {
                    for j in 0..<(gv.count - 1) {
                        triangle(ids[i][j], ids[i + 1][j], ids[i + 1][j + 1])
                        triangle(ids[i][j], ids[i + 1][j + 1], ids[i][j + 1])
                    }
                }
            }
        }
    }

    /// A surface of revolution around +y. `profile` is (radius, height) from bottom to top.
    /// Neighbouring profile segments meeting at less than `smoothAngle` share a normal.
    /// With `flat`, every face is shaded on its own; `jitter(ring, segment)` then scales radii (rocks).
    mutating func lathe(
        _ profile: [SIMD2<Float>],
        segments: Int,
        at local: float4x4 = matrix_identity_float4x4,
        smoothAngle: Float = 0.7,
        flat: Bool = false,
        startAngle: Float = 0,
        jitter: ((Int, Int) -> Float)? = nil,
        paints: ((Int) -> IslandPaint)? = nil
    ) {
        let segments = flat ? segments : eased(segments, least: 5)
        with(local) {
            $0.lathe(profile, segments: segments, smoothAngle: smoothAngle, flat: flat, startAngle: startAngle, jitter: jitter, paints: paints)
        }
    }

    private mutating func lathe(
        _ profile: [SIMD2<Float>],
        segments: Int,
        smoothAngle: Float,
        flat: Bool,
        startAngle: Float,
        jitter: ((Int, Int) -> Float)?,
        paints: ((Int) -> IslandPaint)?
    ) {
        guard profile.count >= 2, segments >= 3 else { return }
        let base = paint
        func angle(_ j: Int) -> Float { startAngle + Float(j) * 2 * .pi / Float(segments) }
        if flat {
            func point(_ i: Int, _ j: Int) -> SIMD3<Float> {
                let p = profile[i]
                let s = jitter?(i, j % segments) ?? 1
                let a = angle(j)
                return SIMD3(p.x * s * cos(a), p.y, p.x * s * sin(a))
            }
            // Flat lathes are closed, roughly convex shapes (rocks), so faces point away from the middle.
            let middle = SIMD3<Float>(0, profile.map(\.y).reduce(0, +) / Float(profile.count), 0)
            for i in 0..<(profile.count - 1) {
                if let paints { paint = paints(i) }
                for j in 0..<segments {
                    let a = point(i, j), b = point(i + 1, j), c = point(i + 1, j + 1), d = point(i, j + 1)
                    flatTriangle(a, b, c, facing: ((a + b + c) / 3 - middle).lengthSquaredOrUp)
                    flatTriangle(a, c, d, facing: ((a + c + d) / 3 - middle).lengthSquaredOrUp)
                }
            }
            paint = base
            return
        }
        // Normal of each profile segment, in (radial, y).
        var segNormals: [SIMD2<Float>?] = []
        for i in 0..<(profile.count - 1) {
            let d = profile[i + 1] - profile[i]
            let len = simd_length(d)
            segNormals.append(len > 1e-6 ? SIMD2(d.y, -d.x) / len : nil)
        }
        func blended(_ a: SIMD2<Float>?, _ b: SIMD2<Float>?) -> SIMD2<Float>? {
            guard let a, let b else { return nil }
            return acos(max(-1, min(1, simd_dot(a, b)))) < smoothAngle ? simd_normalize(a + b) : nil
        }
        for i in 0..<(profile.count - 1) {
            guard let n = segNormals[i] else { continue }
            if let paints { paint = paints(i) }
            let n0 = (i > 0 ? blended(segNormals[i - 1], n) : nil) ?? n
            let n1 = (i + 1 < segNormals.count ? blended(n, segNormals[i + 1]) : nil) ?? n
            var lower: [UInt32] = [], upper: [UInt32] = []
            for j in 0...segments {
                let a = angle(j)
                let c = cos(a), s = sin(a)
                let p0 = profile[i], p1 = profile[i + 1]
                lower.append(vertex(SIMD3(p0.x * c, p0.y, p0.x * s), SIMD3(n0.x * c, n0.y, n0.x * s)))
                upper.append(vertex(SIMD3(p1.x * c, p1.y, p1.x * s), SIMD3(n1.x * c, n1.y, n1.x * s)))
            }
            for j in 0..<segments {
                triangle(lower[j], upper[j], upper[j + 1])
                triangle(lower[j], upper[j + 1], lower[j + 1])
            }
        }
        paint = base
    }

    mutating func sphere(_ radius: Float, at local: float4x4 = matrix_identity_float4x4, scale: SIMD3<Float> = .one, segments: Int = 12, rings: Int = 7) {
        let rings = eased(rings, least: 3)
        var profile: [SIMD2<Float>] = []
        for k in 0...rings {
            let phi = Float(k) / Float(rings) * .pi
            profile.append(SIMD2(sin(phi), -cos(phi)) * radius)
        }
        lathe(profile, segments: segments, at: local * float4x4(diagonal: SIMD4(scale, 1)), smoothAngle: 1.2)
    }

    /// Upper half of a sphere, flat side down at y = 0.
    mutating func dome(_ radius: Float, at local: float4x4 = matrix_identity_float4x4, scale: SIMD3<Float> = .one, segments: Int = 12, rings: Int = 4) {
        var profile: [SIMD2<Float>] = [SIMD2(0, 0)]
        for k in 0...rings {
            let phi = Float(k) / Float(rings) * .pi / 2
            profile.append(SIMD2(cos(phi), sin(phi)) * radius)
        }
        lathe(profile, segments: segments, at: local * float4x4(diagonal: SIMD4(scale, 1)), smoothAngle: 1.2)
    }

    /// A capped cylinder (or frustum, or cone when `top` is 0) standing on y = 0.
    mutating func cylinder(_ bottom: Float, _ top: Float? = nil, height: Float, at local: float4x4 = matrix_identity_float4x4, segments: Int = 10, caps: Bool = true) {
        let top = top ?? bottom
        var profile: [SIMD2<Float>] = []
        if caps { profile.append(SIMD2(0, 0)) }
        profile.append(SIMD2(bottom, 0))
        profile.append(SIMD2(top, height))
        if caps && top > 0 { profile.append(SIMD2(0, height)) }
        lathe(profile, segments: segments, at: local)
    }

    /// A cylinder lying between two points.
    mutating func rod(from a: SIMD3<Float>, to b: SIMD3<Float>, radius: Float, segments: Int = 6) {
        let d = b - a
        let len = simd_length(d)
        guard len > 1e-5 else { return }
        let rot = simd_quatf(from: SIMD3(0, 1, 0), to: d / len)
        cylinder(radius, height: len, at: float4x4(translation: a) * float4x4(rot), segments: segments)
    }

    mutating func torus(_ major: Float, _ minor: Float, at local: float4x4 = matrix_identity_float4x4, segments: Int = 16, sides: Int = 6) {
        let segments = eased(segments, least: 6), sides = eased(sides, least: 3)
        with(local) { mesh in
            var ids: [[UInt32]] = []
            for i in 0...segments {
                let a = Float(i) / Float(segments) * 2 * .pi
                var row: [UInt32] = []
                for j in 0...sides {
                    let b = Float(j) / Float(sides) * 2 * .pi
                    let n = SIMD3(cos(b) * cos(a), sin(b), cos(b) * sin(a))
                    let p = SIMD3(cos(a) * major, 0, sin(a) * major) + n * minor
                    row.append(mesh.vertex(p, n))
                }
                ids.append(row)
            }
            for i in 0..<segments {
                for j in 0..<sides {
                    mesh.triangle(ids[i][j], ids[i + 1][j], ids[i + 1][j + 1])
                    mesh.triangle(ids[i][j], ids[i + 1][j + 1], ids[i][j + 1])
                }
            }
        }
    }

    /// A convex polygon in the XY plane extruded along z (centered), flat shaded. Good for gable walls and fins.
    mutating func prism(_ polygon: [SIMD2<Float>], depth: Float, at local: float4x4 = matrix_identity_float4x4) {
        with(local) { mesh in
            let z = depth / 2
            let center = polygon.reduce(SIMD2<Float>(0, 0), +) / Float(polygon.count)
            for k in 0..<polygon.count {
                let a = polygon[k], b = polygon[(k + 1) % polygon.count]
                let mid = (a + b) / 2 - center
                mesh.flatQuad(SIMD3(a, -z), SIMD3(b, -z), SIMD3(b, z), SIMD3(a, z), facing: SIMD3(mid, 0))
            }
            for k in 1..<(polygon.count - 1) {
                mesh.flatTriangle(SIMD3(polygon[0], z), SIMD3(polygon[k], z), SIMD3(polygon[k + 1], z), facing: [0, 0, 1])
                mesh.flatTriangle(SIMD3(polygon[0], -z), SIMD3(polygon[k], -z), SIMD3(polygon[k + 1], -z), facing: [0, 0, -1])
            }
        }
    }

    /// A solid between two convex outlines in the XZ plane (bottom at y0, top at y1). Hulls, plinths.
    mutating func loft(_ bottom: [SIMD2<Float>], y0: Float, _ top: [SIMD2<Float>], y1: Float, at local: float4x4 = matrix_identity_float4x4, capTop: Bool = true, capBottom: Bool = true) {
        with(local) { mesh in
            let center = top.reduce(SIMD2<Float>(0, 0), +) / Float(top.count)
            for k in 0..<top.count {
                let k1 = (k + 1) % top.count
                let mid = (top[k] + top[k1]) / 2 - center
                mesh.flatQuad(
                    SIMD3(bottom[k].x, y0, bottom[k].y), SIMD3(bottom[k1].x, y0, bottom[k1].y),
                    SIMD3(top[k1].x, y1, top[k1].y), SIMD3(top[k].x, y1, top[k].y),
                    facing: SIMD3(mid.x, 0, mid.y)
                )
            }
            if capTop {
                for k in 1..<(top.count - 1) {
                    mesh.flatTriangle(SIMD3(top[0].x, y1, top[0].y), SIMD3(top[k].x, y1, top[k].y), SIMD3(top[k + 1].x, y1, top[k + 1].y), facing: [0, 1, 0])
                }
            }
            if capBottom {
                for k in 1..<(bottom.count - 1) {
                    mesh.flatTriangle(SIMD3(bottom[0].x, y0, bottom[0].y), SIMD3(bottom[k].x, y0, bottom[k].y), SIMD3(bottom[k + 1].x, y0, bottom[k + 1].y), facing: [0, -1, 0])
                }
            }
        }
    }

    /// A flat quad facing +y, optionally double sided (sails, flags, nets).
    mutating func panel(_ width: Float, _ depth: Float, at local: float4x4 = matrix_identity_float4x4, doubleSided: Bool = false) {
        with(local) { mesh in
            let x = width / 2, z = depth / 2
            mesh.flatQuad([-x, 0, -z], [x, 0, -z], [x, 0, z], [-x, 0, z], facing: [0, 1, 0])
            if doubleSided {
                mesh.flatQuad([-x, 0, -z], [x, 0, -z], [x, 0, z], [-x, 0, z], facing: [0, -1, 0])
            }
        }
    }

    /// A flat ring facing +y. `wobble(angle)` scales both radii, for coastlines.
    mutating func ring(inner: Float, outer: Float, segments: Int = 48, at local: float4x4 = matrix_identity_float4x4, wobble: ((Float) -> Float)? = nil) {
        with(local) { mesh in
            var lastIn: UInt32 = 0, lastOut: UInt32 = 0
            for j in 0...segments {
                let a = Float(j) / Float(segments) * 2 * .pi
                let w = wobble?(a) ?? 1
                let dir = SIMD3(cos(a), 0, sin(a)) * w
                let i = mesh.vertex(dir * inner, [0, 1, 0])
                let o = mesh.vertex(dir * outer, [0, 1, 0])
                if j > 0 {
                    mesh.triangle(lastIn, lastOut, o)
                    mesh.triangle(lastIn, o, i)
                }
                lastIn = i
                lastOut = o
            }
        }
    }

    /// A smooth surface from a grid of points (rows × columns, columns wrapping when `wrap`).
    /// Each quad gets `paintFor(row, column)`, so terrain can be patchy without blending swatches.
    mutating func surface(rows: Int, columns: Int, wrap: Bool, point: (Int, Int) -> SIMD3<Float>, up: SIMD3<Float> = [0, 1, 0], paintFor: ((Int, Int) -> IslandPaint)? = nil) {
        func p(_ i: Int, _ j: Int) -> SIMD3<Float> {
            let jj = wrap ? ((j % columns) + columns) % columns : max(0, min(columns - 1, j))
            return point(max(0, min(rows - 1, i)), jj)
        }
        func n(_ i: Int, _ j: Int) -> SIMD3<Float> {
            var du = p(i + 1, j) - p(i - 1, j)
            var dv = p(i, j + 1) - p(i, j - 1)
            if simd_length_squared(du) < 1e-10 { du = p(i + 1, j) - p(i, j) }
            if simd_length_squared(dv) < 1e-10 { dv = p(i, j + 1) - p(i + 1, j) }
            var c = simd_cross(du, dv)
            if simd_length_squared(c) < 1e-12 { return up }
            c = simd_normalize(c)
            return simd_dot(c, up) < 0 ? -c : c
        }
        let base = paint
        let lastColumn = wrap ? columns : columns - 1
        for i in 0..<(rows - 1) {
            for j in 0..<lastColumn {
                if let paintFor { paint = paintFor(i, j) }
                let a = vertex(p(i, j), n(i, j)), b = vertex(p(i + 1, j), n(i + 1, j))
                let c = vertex(p(i + 1, j + 1), n(i + 1, j + 1)), d = vertex(p(i, j + 1), n(i, j + 1))
                triangle(a, b, c)
                triangle(a, c, d)
            }
        }
        paint = base
    }

    // MARK: Output

    /// One entity with the shared palette materials, or an empty entity when nothing was added.
    @MainActor func entity(name: String = "mesh") -> ModelEntity {
        entity(name: name, uvs: uvs, slots: faceSlots, materials: IslandPaint.materials)
    }

    /// The same piece with a dark line around it. Corners share a normal so the line stays joined.
    @MainActor func outlined(name: String, width: Float? = nil) -> Entity {
        let root = Entity()
        root.name = name
        var span: Float = 0.4
        if let first = positions.first {
            var lo = first, hi = first
            for p in positions { lo = simd_min(lo, p); hi = simd_max(hi, p) }
            let size = hi - lo
            span = max(size.x, max(size.y, size.z))
        }
        // Thin enough that a close look still shows the building, and smaller on small props.
        let line = width ?? min(0.0055, max(0.0024, span * 0.008))
        if let hull = hull(name: name + "-ink", width: line) { root.addChild(hull) }
        root.addChild(entity(name: name))
        return root
    }

    @MainActor private func hull(name: String, width: Float) -> ModelEntity? {
        guard !isEmpty else { return nil }
        func key(_ p: SIMD3<Float>) -> SIMD3<Int> {
            SIMD3(Int((p.x * 500).rounded()), Int((p.y * 500).rounded()), Int((p.z * 500).rounded()))
        }
        var joined: [SIMD3<Int>: SIMD3<Float>] = [:]
        for i in positions.indices { joined[key(positions[i]), default: .zero] += normals[i] }
        var grown = positions
        for i in grown.indices {
            var n = joined[key(positions[i])] ?? normals[i]
            let length = simd_length(n)
            n = length > 1e-4 ? n / length : normals[i]
            grown[i] = positions[i] + n * width
        }
        // Turn each face around. With the usual back-face culling, only the far side of this bigger shell
        // stays visible, and the building covers it except for a dark rim.
        var flipped = indices
        var t = 0
        while t + 2 < flipped.count {
            flipped.swapAt(t + 1, t + 2)
            t += 3
        }
        var descriptor = MeshDescriptor(name: name)
        descriptor.positions = MeshBuffers.Positions(grown)
        descriptor.normals = MeshBuffers.Normals(normals.map { -$0 })
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates(Array(repeating: .zero, count: grown.count))
        descriptor.primitives = .triangles(flipped)
        guard let mesh = try? MeshResource.generate(from: [descriptor]) else { return nil }
        let ink = UnlitMaterial(color: UIColor(red: 0.11, green: 0.16, blue: 0.20, alpha: 1))
        let entity = ModelEntity(mesh: mesh, materials: [ink])
        entity.name = name
        return entity
    }

    /// One entity with a material of its own, textured by position instead of from the palette.
    @MainActor func entity(name: String, material: any Material, uv: (SIMD3<Float>) -> SIMD2<Float>) -> ModelEntity {
        entity(name: name, uvs: positions.map(uv), slots: Array(repeating: 0, count: faceSlots.count), materials: [material])
    }

    @MainActor private func entity(name: String, uvs: [SIMD2<Float>], slots: [UInt32], materials: [any Material]) -> ModelEntity {
        guard !isEmpty else { return ModelEntity() }
        var descriptor = MeshDescriptor(name: name)
        descriptor.positions = MeshBuffers.Positions(positions)
        descriptor.normals = MeshBuffers.Normals(normals)
        descriptor.textureCoordinates = MeshBuffers.TextureCoordinates(uvs)
        descriptor.primitives = .triangles(indices)
        descriptor.materials = .perFace(slots)
        guard let mesh = try? MeshResource.generate(from: [descriptor]) else { return ModelEntity() }
        let entity = ModelEntity(mesh: mesh, materials: materials)
        entity.name = name
        return entity
    }
}

private extension SIMD3 where Scalar == Float {
    var lengthSquaredOrUp: SIMD3<Float> { simd_length_squared(self) < 1e-10 ? SIMD3(0, 1, 0) : self }
}

// MARK: Transforms

extension float4x4 {
    init(translation t: SIMD3<Float>) {
        self = matrix_identity_float4x4
        columns.3 = SIMD4(t, 1)
    }
}

/// Position, then yaw (y), pitch (x), roll (z), then scale.
func xf(_ position: SIMD3<Float>, yaw: Float = 0, pitch: Float = 0, roll: Float = 0, scale: SIMD3<Float> = .one) -> float4x4 {
    let q = simd_quatf(angle: yaw, axis: [0, 1, 0]) * simd_quatf(angle: pitch, axis: [1, 0, 0]) * simd_quatf(angle: roll, axis: [0, 0, 1])
    return float4x4(translation: position) * float4x4(q) * float4x4(diagonal: SIMD4(scale, 1))
}

func xf(_ x: Float, _ y: Float, _ z: Float, yaw: Float = 0, pitch: Float = 0, roll: Float = 0, scale: SIMD3<Float> = .one) -> float4x4 {
    xf(SIMD3(x, y, z), yaw: yaw, pitch: pitch, roll: roll, scale: scale)
}
