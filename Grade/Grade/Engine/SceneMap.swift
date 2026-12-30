import CoreImage
import CoreML
import Foundation
import simd
import UIKit
import Vision

/// What a part of the photo is, as far as editing it goes.
enum SceneGroup: UInt8, Codable, CaseIterable {
    case unknown, person, animal, object, food, sky, water, greenery, flower, road, ground, rock, snow, building, indoor
}

/// A low-resolution grid over the photo, row by row from the top.
struct Grid {
    let width: Int
    let height: Int
    var values: [Float]

    init(width: Int, height: Int, fill: Float = 0) {
        self.width = width
        self.height = height
        values = [Float](repeating: fill, count: width * height)
    }

    init(width: Int, height: Int, values: [Float]) {
        self.width = width
        self.height = height
        self.values = values
    }

    var count: Int { values.count }

    subscript(x: Int, y: Int) -> Float {
        values[min(max(y, 0), height - 1) * width + min(max(x, 0), width - 1)]
    }

    func index(_ p: SIMD2<Float>) -> (x: Int, y: Int) {
        (min(max(Int(p.x * Float(width)), 0), width - 1), min(max(Int(p.y * Float(height)), 0), height - 1))
    }

    func value(at p: SIMD2<Float>) -> Float {
        let i = index(p)
        return self[i.x, i.y]
    }

    func point(_ i: Int) -> SIMD2<Float> {
        SIMD2((Float(i % width) + 0.5) / Float(width), (Float(i / width) + 0.5) / Float(height))
    }

    static func mapped(_ width: Int, _ height: Int, _ f: (Int, SIMD2<Float>) -> Float) -> Grid {
        var g = Grid(width: width, height: height)
        for y in 0..<height {
            for x in 0..<width {
                g.values[y * width + x] = f(y * width + x, SIMD2((Float(x) + 0.5) / Float(width), (Float(y) + 0.5) / Float(height)))
            }
        }
        return g
    }

    var share: Float { values.reduce(0, +) / Float(max(count, 1)) }

    var centroid: SIMD2<Float>? {
        var sum = SIMD2<Float>.zero, total: Float = 0
        for i in values.indices where values[i] > 0 {
            sum += point(i) * values[i]
            total += values[i]
        }
        return total > 0 ? sum / total : nil
    }

    /// The box holding the grid's filled part, normalized.
    var bounds: CGRect? {
        var lo = SIMD2<Float>(repeating: 1), hi = SIMD2<Float>.zero
        var any = false
        for i in values.indices where values[i] > 0.5 {
            let p = point(i)
            lo = simd_min(lo, p)
            hi = simd_max(hi, p)
            any = true
        }
        return any ? CGRect(x: CGFloat(lo.x), y: CGFloat(lo.y), width: CGFloat(hi.x - lo.x), height: CGFloat(hi.y - lo.y)) : nil
    }

    func map(_ f: (Float) -> Float) -> Grid { Grid(width: width, height: height, values: values.map(f)) }

    func zip(_ other: Grid, _ f: (Float, Float) -> Float) -> Grid {
        Grid(width: width, height: height, values: Swift.zip(values, other.values).map(f))
    }

    var inverted: Grid { map { 1 - $0 } }

    /// Two passes of a box blur, which is close to a Gaussian.
    func blurred(_ radius: Int) -> Grid {
        guard radius > 0 else { return self }
        var out = self
        for _ in 0..<2 { out = out.boxBlur(radius) }
        return out
    }

    private func boxBlur(_ r: Int) -> Grid {
        func pass(_ src: [Float], _ w: Int, _ h: Int, horizontal: Bool) -> [Float] {
            var dst = src
            let lines = horizontal ? h : w, length = horizontal ? w : h
            let step = horizontal ? 1 : w
            let scale = 1 / Float(2 * r + 1)
            for line in 0..<lines {
                let base = horizontal ? line * w : line
                func at(_ k: Int) -> Float { src[base + min(max(k, 0), length - 1) * step] }
                var sum: Float = 0
                for k in -r...r { sum += at(k) }
                for k in 0..<length {
                    dst[base + k * step] = sum * scale
                    sum += at(k + r + 1) - at(k - r)
                }
            }
            return dst
        }
        let h = pass(values, width, height, horizontal: true)
        return Grid(width: width, height: height, values: pass(h, width, height, horizontal: false))
    }

    func dilated(_ radius: Int) -> Grid {
        blurred(radius).map { min(1, $0 * 3) }
    }

    func image() -> CIImage {
        var bytes = [UInt8](repeating: 0, count: count)
        for i in 0..<count { bytes[i] = UInt8(min(max(values[i], 0), 1) * 255 + 0.5) }
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        let cg = CGImage(
            width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: width,
            space: CGColorSpace(name: CGColorSpace.linearGray)!, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
            provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        )!
        return CIImage(cgImage: cg)
    }
}

struct SceneFace: Codable, Hashable {
    var box: SIMD4<Float>   // x, y, width, height
    var eyes: [SIMD2<Float>]
}

/// Everything Grade worked out about one photo. Kept beside the photo so it's only worked out once.
struct SceneMap: Codable {
    static let version = 2
    var version = SceneMap.version
    var width: Int
    var height: Int
    var rgb: Data        // 3 bytes per cell
    var depth: Data      // 255 is nearest
    var groups: Data     // SceneGroup per cell
    var subjects: Data   // 0 none, otherwise which foreground subject
    var attention: Data  // 0...255 where the eye goes
    var faces: [SceneFace]
    var hasDepth: Bool
    var hasGroups: Bool

    var count: Int { width * height }

    func grid(_ data: Data) -> Grid { Grid(width: width, height: height, values: data.map { Float($0) / 255 }) }

    func grid(of wanted: Set<SceneGroup>) -> Grid {
        Grid(width: width, height: height, values: groups.map { wanted.contains(SceneGroup(rawValue: $0) ?? .unknown) ? 1 : 0 })
    }

    func share(of group: SceneGroup) -> Float {
        Float(groups.reduce(0) { $0 + ($1 == group.rawValue ? 1 : 0) }) / Float(max(count, 1))
    }
}

/// Loads and keeps scene maps.
final class SceneMapStore: @unchecked Sendable {
    static let shared = SceneMapStore()
    private var cache: [String: SceneRead] = [:]
    private var order: [String] = []
    private let lock = NSLock()

    static func url(for photo: String) -> URL {
        MediaImporter.importDirectory.appendingPathComponent(photo + ".scene")
    }

    func scene(for photo: String) -> SceneRead? {
        lock.lock()
        if let hit = cache[photo] { lock.unlock(); return hit }
        lock.unlock()
        guard let data = try? Data(contentsOf: Self.url(for: photo)),
              let map = try? PropertyListDecoder().decode(SceneMap.self, from: data),
              map.version == SceneMap.version else { return nil }
        let scene = SceneRead(map)
        keep(scene, for: photo)
        return scene
    }

    func save(_ scene: SceneRead, for photo: String) {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        if let data = try? encoder.encode(scene.map) { try? data.write(to: Self.url(for: photo), options: .atomic) }
        keep(scene, for: photo)
    }

    func keep(_ scene: SceneRead, for photo: String) {
        lock.lock()
        defer { lock.unlock() }
        if cache[photo] == nil { order.append(photo) }
        cache[photo] = scene
        if order.count > 4 { cache[order.removeFirst()] = nil }
    }

    func remove(_ photo: String) {
        try? FileManager.default.removeItem(at: Self.url(for: photo))
        lock.lock()
        defer { lock.unlock() }
        cache[photo] = nil
        order.removeAll { $0 == photo }
    }
}

// MARK: - Reading the photo

enum SceneReader {
    static let side = 224

    /// One photo at a time, so the models are only in memory when needed.
    private static let lock = NSLock()

    static func read(_ photo: CGImage) -> SceneMap? {
        lock.lock()
        defer { lock.unlock() }
        let scale = Float(side) / Float(max(photo.width, photo.height))
        let w = max(8, Int((Float(photo.width) * scale).rounded()))
        let h = max(8, Int((Float(photo.height) * scale).rounded()))
        guard let rgba = rasterize(photo, w, h) else { return nil }

        let small = downsized(photo, 1024) ?? photo
        let handler = VNImageRequestHandler(cgImage: small, options: [:])

        let depth = estimateDepth(small, w, h)
        let labels = parseScene(small, w, h)
        var groups = labels ?? fallbackGroups(rgba, w, h)
        // "Sky" that fills the bottom of the frame is water seen from above.
        let bottom = groups.suffix(w * max(1, h / 10))
        if bottom.filter({ $0 == SceneGroup.sky.rawValue }).count > bottom.count / 2 {
            groups = groups.map { $0 == SceneGroup.sky.rawValue ? SceneGroup.water.rawValue : $0 }
        }
        // Frost is often labeled water, and a dark desert floor is often labeled snow.
        // A beach or lake keeps its water. Frost fills the frame and there is no sky.
        let skyShare = Float(groups.filter { $0 == SceneGroup.sky.rawValue }.count) / Float(max(groups.count, 1))
        let waterShare = Float(groups.filter { $0 == SceneGroup.water.rawValue }.count) / Float(max(groups.count, 1))
        let frostScene = skyShare < 0.06 && waterShare > 0.35
        for i in groups.indices {
            let c = RGB(Float(rgba[i * 4]), Float(rgba[i * 4 + 1]), Float(rgba[i * 4 + 2])) / 255
            let l = ColorMath.luma(c)
            let chroma = max(c.x, c.y, c.z) - min(c.x, c.y, c.z)
            // Frost is pale and cool, and often darker than sunlit snow.
            if frostScene, groups[i] == SceneGroup.water.rawValue, l > 0.38, chroma < 0.2, c.z + 0.03 >= c.x {
                groups[i] = SceneGroup.snow.rawValue
            } else if groups[i] == SceneGroup.snow.rawValue, l < 0.34 {
                groups[i] = SceneGroup.ground.rawValue
            }
        }

        var subjects = [UInt8](repeating: 0, count: w * h)
        var attention = [UInt8](repeating: 0, count: w * h)
        var faces: [SceneFace] = []

        let foreground = VNGenerateForegroundInstanceMaskRequest()
        prepare(foreground)
        if (try? handler.perform([foreground])) != nil, let result = foreground.results?.first {
            let buffer = result.instanceMask
            subjects = resampleInstances(buffer, w, h)
        }

        let people = VNGeneratePersonSegmentationRequest()
        people.qualityLevel = .accurate
        people.outputPixelFormat = kCVPixelFormatType_OneComponent8
        prepare(people)
        if (try? handler.perform([people])) != nil, let buffer = people.results?.first?.pixelBuffer {
            let mask = resample(buffer, w, h)
            for i in mask.indices where mask[i] > 128 { groups[i] = SceneGroup.person.rawValue }
        }

        let saliency = VNGenerateAttentionBasedSaliencyImageRequest()
        prepare(saliency)
        if (try? handler.perform([saliency])) != nil, let buffer = saliency.results?.first?.pixelBuffer {
            attention = normalizedBytes(readFloats(buffer, w, h))
        }

        let faceRequest = VNDetectFaceLandmarksRequest()
        prepare(faceRequest)
        if (try? handler.perform([faceRequest])) != nil {
            for face in faceRequest.results ?? [] {
                let b = face.boundingBox
                func spot(_ region: VNFaceLandmarkRegion2D?) -> SIMD2<Float>? {
                    guard let points = region?.normalizedPoints, !points.isEmpty else { return nil }
                    let c = points.reduce(CGPoint.zero) { CGPoint(x: $0.x + $1.x, y: $0.y + $1.y) }
                    let x = b.minX + c.x / CGFloat(points.count) * b.width
                    let y = b.minY + c.y / CGFloat(points.count) * b.height
                    return SIMD2(Float(x), Float(1 - y))
                }
                let eyes = [spot(face.landmarks?.leftEye), spot(face.landmarks?.rightEye)].compactMap { $0 }
                faces.append(SceneFace(box: SIMD4(Float(b.minX), Float(1 - b.maxY), Float(b.width), Float(b.height)), eyes: eyes))
            }
        }

        var rgb = Data(count: w * h * 3)
        for i in 0..<(w * h) {
            rgb[i * 3] = rgba[i * 4]; rgb[i * 3 + 1] = rgba[i * 4 + 1]; rgb[i * 3 + 2] = rgba[i * 4 + 2]
        }
        return SceneMap(
            width: w, height: h, rgb: rgb,
            depth: Data(depth ?? (0..<(w * h)).map { UInt8(40 + 160 * ($0 / w) / h) }),
            groups: Data(groups), subjects: Data(subjects), attention: Data(attention), faces: faces,
            hasDepth: depth != nil, hasGroups: labels != nil
        )
    }

    /// Some Vision requests only run on the CPU away from a real iPhone.
    private static func prepare(_ request: VNRequest) {
        #if targetEnvironment(simulator)
        if let stages = try? request.supportedComputeStageDevices {
            for (stage, devices) in stages {
                if let cpu = devices.first(where: { if case .cpu = $0 { return true } else { return false } }) {
                    request.setComputeDevice(cpu, for: stage)
                }
            }
        }
        #endif
    }

    static func downsized(_ image: CGImage, _ longest: CGFloat) -> CGImage? {
        guard CGFloat(max(image.width, image.height)) > longest else { return image }
        return GradePipeline.cgImage(GradePipeline.downscale(CIImage(cgImage: image), maxDimension: longest))
    }

    static func rasterize(_ image: CGImage, _ w: Int, _ h: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        let ok: Bool = bytes.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                      space: GradePipeline.sRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            ctx.interpolationQuality = .medium
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        return ok ? bytes : nil
    }

    // MARK: Models

    private static func load(_ name: String) -> MLModel? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "mlmodelc") else { return nil }
        let config = MLModelConfiguration()
        #if targetEnvironment(simulator)
        config.computeUnits = .cpuOnly
        #else
        config.computeUnits = .cpuAndNeuralEngine
        #endif
        return try? MLModel(contentsOf: url, configuration: config)
    }

    private static func run(_ model: MLModel, _ image: CIImage, output: String) -> MLFeatureValue? {
        guard let constraint = model.modelDescription.inputDescriptionsByName["image"]?.imageConstraint,
              let cg = GradePipeline.cgImage(image),
              let input = try? MLFeatureValue(cgImage: cg, constraint: constraint,
                                              options: [.cropAndScale: VNImageCropAndScaleOption.scaleFill.rawValue]),
              let provider = try? MLDictionaryFeatureProvider(dictionary: ["image": input]),
              let result = try? model.prediction(from: provider) else { return nil }
        return result.featureValue(for: output)
    }

    private static func estimateDepth(_ photo: CGImage, _ w: Int, _ h: Int) -> [UInt8]? {
        guard let model = load("DepthAnything") else { return nil }
        // The model sees a landscape frame, so an upright photo goes in on its side.
        let upright = photo.height > photo.width
        var image = CIImage(cgImage: photo)
        if upright { image = GradePipeline.normalized(image.oriented(.right)) }
        guard let buffer = run(model, image, output: "depth")?.imageBufferValue else { return nil }
        if upright {
            let turned = readFloats(buffer, h, w)
            var values = [Float](repeating: 0, count: w * h)
            // turned is h wide and w tall; turning it back left.
            for y in 0..<h {
                for x in 0..<w { values[y * w + x] = turned[x * h + (h - 1 - y)] }
            }
            return normalizedBytes(values)
        }
        return normalizedBytes(readFloats(buffer, w, h))
    }

    private static func parseScene(_ photo: CGImage, _ w: Int, _ h: Int) -> [UInt8]? {
        guard let model = load("SceneParser"),
              let array = run(model, CIImage(cgImage: photo), output: "semanticPredictions")?.multiArrayValue,
              array.shape.count == 2 else { return nil }
        let sh = array.shape[0].intValue, sw = array.shape[1].intValue
        let rowStride = array.strides[0].intValue, colStride = array.strides[1].intValue
        let table = groupTable(model)
        let pointer = array.dataPointer.bindMemory(to: Int32.self, capacity: array.count)
        var out = [UInt8](repeating: 0, count: w * h)
        for y in 0..<h {
            let sy = min(sh - 1, Int((Float(y) + 0.5) / Float(h) * Float(sh)))
            for x in 0..<w {
                let sx = min(sw - 1, Int((Float(x) + 0.5) / Float(w) * Float(sw)))
                let label = Int(pointer[sy * rowStride + sx * colStride])
                out[y * w + x] = (label >= 0 && label < table.count ? table[label] : .unknown).rawValue
            }
        }
        return out
    }

    private static func groupTable(_ model: MLModel) -> [SceneGroup] {
        var labels: [String] = []
        if let meta = model.modelDescription.metadata[.creatorDefinedKey] as? [String: String],
           let json = meta["com.apple.coreml.model.preview.params"]?.data(using: .utf8),
           let parsed = try? JSONDecoder().decode([String: [String]].self, from: json) {
            labels = parsed["labels"] ?? []
        }
        return labels.map(group(for:))
    }

    static func group(for label: String) -> SceneGroup {
        switch label {
        case "--": return .unknown
        case "person": return .person
        case "bird", "cat", "dog", "horse", "sheep", "cow", "elephant", "bear", "zebra", "giraffe": return .animal
        case "sky (other)": return .sky
        case "sea", "river", "water (other)": return .water
        case "tree", "grass", "playingfield": return .greenery
        case "flower": return .flower
        case "potted plant": return .greenery
        case "road", "pavement", "gravel", "railroad", "stairs", "platform": return .road
        case "sand", "dirt", "snow": return label == "snow" ? .snow : .ground
        case "mountain", "rock": return .rock
        case "building (other)", "house", "roof", "bridge", "fence", "wall (brick)", "wall (stone)", "door", "window (other)", "tent": return .building
        case "banner", "blanket", "cardboard", "counter", "curtain", "floor (wood)", "light", "mirror", "net", "pillow", "shelf",
             "towel", "wall (tile)", "wall (wood)", "window (blind)", "ceiling", "cabinet", "table", "floor (other)", "paper",
             "wall (other)", "rug", "chair", "couch", "bed", "dining table", "toilet", "tv", "microwave", "oven", "sink", "refrigerator":
            return .indoor
        case "banana", "apple", "sandwich", "orange", "broccoli", "carrot", "hot dog", "pizza", "donut", "cake", "fruit", "food (other)": return .food
        default: return .object
        }
    }

    /// Only if the scene model can't run: guess from color and position.
    private static func fallbackGroups(_ rgba: [UInt8], _ w: Int, _ h: Int) -> [UInt8] {
        (0..<(w * h)).map { i in
            let c = RGB(Float(rgba[i * 4]), Float(rgba[i * 4 + 1]), Float(rgba[i * 4 + 2])) / 255
            let lch = ColorMath.labToLCh(ColorMath.rgbToLab(c))
            let y = Float(i / w) / Float(h)
            let group: SceneGroup
            if y < 0.4 && lch.x > 60 && ((lch.z > 200 && lch.z < 300) || lch.y < 8) { group = .sky }
            else if (100...170).contains(lch.z) && lch.y > 10 { group = .greenery }
            else if (180...270).contains(lch.z) && lch.y > 10 && y > 0.4 { group = .water }
            else { group = .unknown }
            return group.rawValue
        }
    }

    /// Instance masks are index maps. Vision sometimes hands them back as float or half, which a byte-only read treats as empty.
    private static func resampleInstances(_ buffer: CVPixelBuffer, _ w: Int, _ h: Int) -> [UInt8] {
        let bytes = resample(buffer, w, h)
        if bytes.contains(where: { $0 > 0 }) { return bytes }
        let floats = readFloats(buffer, w, h)
        if floats.contains(where: { $0 > 0.5 }) {
            return floats.map { UInt8(min(max($0.rounded(), 0), 255)) }
        }
        return bytes
    }

    private static func resample(_ buffer: CVPixelBuffer, _ w: Int, _ h: Int) -> [UInt8] {
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard CVPixelBufferGetPixelFormatType(buffer) == kCVPixelFormatType_OneComponent8,
              let base = CVPixelBufferGetBaseAddress(buffer)?.assumingMemoryBound(to: UInt8.self) else {
            return [UInt8](repeating: 0, count: w * h)
        }
        let sw = CVPixelBufferGetWidth(buffer), sh = CVPixelBufferGetHeight(buffer), row = CVPixelBufferGetBytesPerRow(buffer)
        var out = [UInt8](repeating: 0, count: w * h)
        for y in 0..<h {
            let sy = min(sh - 1, Int((Float(y) + 0.5) / Float(h) * Float(sh)))
            for x in 0..<w {
                let sx = min(sw - 1, Int((Float(x) + 0.5) / Float(w) * Float(sw)))
                out[y * w + x] = base[sy * row + sx]
            }
        }
        return out
    }

    private static func readFloats(_ buffer: CVPixelBuffer, _ w: Int, _ h: Int) -> [Float] {
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        var out = [Float](repeating: 0, count: w * h)
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return out }
        let sw = CVPixelBufferGetWidth(buffer), sh = CVPixelBufferGetHeight(buffer), row = CVPixelBufferGetBytesPerRow(buffer)
        let format = CVPixelBufferGetPixelFormatType(buffer)
        for y in 0..<h {
            let line = base + min(sh - 1, Int((Float(y) + 0.5) / Float(h) * Float(sh))) * row
            for x in 0..<w {
                let sx = min(sw - 1, Int((Float(x) + 0.5) / Float(w) * Float(sw)))
                switch format {
                case kCVPixelFormatType_OneComponent32Float: out[y * w + x] = line.assumingMemoryBound(to: Float.self)[sx]
                case kCVPixelFormatType_OneComponent16Half: out[y * w + x] = half(line.assumingMemoryBound(to: UInt16.self)[sx])
                default: out[y * w + x] = Float(line.assumingMemoryBound(to: UInt8.self)[sx]) / 255
                }
            }
        }
        return out
    }

    private static func half(_ bits: UInt16) -> Float {
        let sign: Float = bits & 0x8000 == 0 ? 1 : -1
        let exponent = Int((bits >> 10) & 0x1F), mantissa = Float(bits & 0x3FF)
        if exponent == 0 { return sign * mantissa / 1024 * powf(2, -14) }
        if exponent == 31 { return 0 }
        return sign * (1 + mantissa / 1024) * powf(2, Float(exponent - 15))
    }

    private static func normalizedBytes(_ values: [Float]) -> [UInt8] {
        let sorted = values.sorted()
        let lo = sorted[sorted.count * 2 / 100], hi = sorted[sorted.count * 98 / 100]
        let span = max(hi - lo, 1e-5)
        return values.map { UInt8(min(max(($0 - lo) / span, 0), 1) * 255) }
    }
}
