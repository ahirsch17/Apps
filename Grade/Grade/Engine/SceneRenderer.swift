import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation
import simd

/// The light and color change for one part of the photo.
struct LocalTone: Hashable {
    var exposure: Float = 0     // stops
    var contrast: Float = 0     // -1...1, around the part's own middle
    var pivot: Float = 0.45
    var highlights: Float = 0   // -1...1
    var shadows: Float = 0      // -1...1
    var warmth: Float = 0
    var tint: Float = 0
    var saturation: Float = 0   // -1...1
    var vibrance: Float = 0
    var shadowTint = RGB.zero
    var highlightTint = RGB.zero
    var clarity: Float = 0
    var texture: Float = 0

    func apply(_ input: RGB) -> RGB {
        var c = input
        if exposure != 0 || warmth != 0 || tint != 0 {
            var lin = RGB(ColorMath.srgbToLinear(c.x), ColorMath.srgbToLinear(c.y), ColorMath.srgbToLinear(c.z))
            let gain = exp2f(exposure)
            let balance = RGB(1 + 0.4 * warmth + 0.04 * tint, 1 + 0.05 * warmth - 0.08 * tint, 1 - 0.36 * warmth + 0.02 * tint)
            lin *= balance * gain / ColorMath.luma(balance)
            // Highlights roll off instead of clipping hard.
            func roll(_ v: Float) -> Float { v <= 0.8 ? v : 0.8 + 0.2 * (1 - expf(-(v - 0.8) / 0.2)) }
            if exposure > 0 {
                let l = ColorMath.luma(lin)
                if l > 0 { lin *= roll(l) / l }
            }
            lin = simd_clamp(lin, .zero, RGB(repeating: 1))
            c = RGB(ColorMath.linearToSrgb(lin.x), ColorMath.linearToSrgb(lin.y), ColorMath.linearToSrgb(lin.z))
        }
        let l = ColorMath.luma(c)
        var t = l
        if highlights != 0 {
            let w = ColorMath.smoothstep(0.45, 1, l)
            t += highlights * 0.14 * w * (highlights > 0 ? (1 - l) * 2.5 : 1)
        }
        if shadows != 0 {
            let w = 1 - ColorMath.smoothstep(0.05, 0.5, l)
            t += shadows * 0.14 * w * (shadows > 0 ? min(1, l * 6) : min(1, l * 3))
        }
        if contrast != 0 {
            let d = t - pivot
            t = pivot + d * (1 + contrast * 0.45)
            // Keep the ends from flattening.
            if t > 0.9 { t = 0.9 + (t - 0.9) / (1 + (t - 0.9) * 8) }
            if t < 0.04 { t = max(t, 0) * 0.5 + 0.04 * min(max(t / 0.04, 0), 1) * 0.5 }
        }
        t = min(max(t, 0), 1)
        if l > 0.002 {
            let scaled = c * (t / l)
            // Scaling lifts color too; a little mixing keeps highlights from going neon.
            c = ColorMath.mix(c + (t - l), scaled, 0.5)
        } else {
            c = c + (t - l)
        }
        let g = RGB(repeating: ColorMath.luma(c))
        let chroma = simd_reduce_max(c) - simd_reduce_min(c)
        let vib = vibrance * (1 - min(1, chroma * 1.8)) * (1 - 0.5 * ColorMath.skinWeight(ColorMath.clamp01(c)))
        c = g + (c - g) * max(0, 1 + saturation + vib)
        let lo = 1 - ColorMath.smoothstep(0.05, 0.55, g.x)
        let hi = ColorMath.smoothstep(0.4, 0.95, g.x) * (1 - ColorMath.smoothstep(0.9, 1, g.x))
        c += shadowTint * lo + highlightTint * hi
        return ColorMath.clamp01(c)
    }

    static func key(_ tone: LocalTone) -> LUT {
        var t = tone
        func q(_ v: Float) -> Float { (v * 100).rounded() / 100 }
        for k: WritableKeyPath<LocalTone, Float> in [\.exposure, \.contrast, \.pivot, \.highlights, \.shadows, \.warmth, \.tint, \.saturation, \.vibrance] {
            t[keyPath: k] = q(t[keyPath: k])
        }
        t.clarity = 0
        t.texture = 0
        return SceneLUTs.lut(t)
    }
}

private enum SceneLUTs {
    private static var store: [LocalTone: LUT] = [:]
    private static let lock = NSLock()
    static func lut(_ tone: LocalTone) -> LUT {
        lock.lock()
        if let hit = store[tone] { lock.unlock(); return hit }
        lock.unlock()
        let built = LUT.build(size: 21, tone.apply)
        lock.lock()
        if store.count > 120 { store.removeAll() }
        store[tone] = built
        lock.unlock()
        return built
    }
}

/// Every part of one photo and the edit it gets, worked out once at the map's resolution.
struct ScenePlan {
    var overall: LookRecipe
    var layers: [(part: ScenePart, mask: Grid, tone: LocalTone, amount: Float, soft: Bool)]
    var parts: [ScenePart: Grid]
    var subject: Grid
    var strength: Float

    var present: [ScenePart] { ScenePart.allCases.filter { parts[$0] != nil } }

    func render(_ image: CIImage) -> CIImage {
        let extent = image.extent
        let longest = max(extent.width, extent.height)
        let guide = image.clampedToExtent()
        // One sharpened copy, shared by every part that needs detail.
        func detail(_ radius: CGFloat, _ intensity: Float) -> CIImage {
            let f = CIFilter.unsharpMask()
            f.inputImage = guide
            f.radius = Float(longest * radius)
            f.intensity = intensity
            return f.outputImage?.cropped(to: extent) ?? image
        }
        let clar = detail(0.008, 0.35)
        let tex = detail(0.002, 0.45)
        let softened = guide.applyingGaussianBlur(sigma: Double(longest) * 0.004).cropped(to: extent)

        var out = GradePipeline.apply(LUTCache.shared.tune(overall), to: image)
        // Detail as a difference from the photo, added after the color work.
        for layer in layers where layer.amount > 0.001 {
            let mask = Self.mask(layer.mask, guide: image, soft: layer.soft)
            var changed = out
            if layer.tone.clarity != 0 || layer.tone.texture != 0 {
                changed = Self.addDetail(to: out, original: image, clarity: clar, texture: tex, soft: softened, tone: layer.tone)
            }
            changed = GradePipeline.apply(LocalTone.key(layer.tone), to: changed)
            if layer.amount < 0.999 { changed = GradePipeline.mix(out, changed, amount: layer.amount) }
            out = GradePipeline.blend(changed, over: out, mask: mask)
        }
        return GradePipeline.mix(image, out, amount: min(strength, 1))
    }

    /// Adds back the photo's own detail into an already edited image.
    private static func addDetail(to image: CIImage, original: CIImage, clarity: CIImage, texture: CIImage, soft: CIImage, tone: LocalTone) -> CIImage {
        func delta(_ sharp: CIImage, _ amount: Float, onto base: CIImage) -> CIImage {
            // base + (sharp - original) * amount
            let minus = CIFilter.subtractBlendMode()
            minus.inputImage = original
            minus.backgroundImage = sharp
            let minus2 = CIFilter.subtractBlendMode()
            minus2.inputImage = sharp
            minus2.backgroundImage = original
            guard let up = minus.outputImage, let down = minus2.outputImage else { return base }
            func scale(_ i: CIImage) -> CIImage {
                let m = CIFilter.colorMatrix()
                m.inputImage = i
                let a = CGFloat(amount)
                m.rVector = CIVector(x: a, y: 0, z: 0, w: 0)
                m.gVector = CIVector(x: 0, y: a, z: 0, w: 0)
                m.bVector = CIVector(x: 0, y: 0, z: a, w: 0)
                return m.outputImage ?? i
            }
            let add = CIFilter.linearDodgeBlendMode()
            add.backgroundImage = base
            add.inputImage = scale(up)
            let sub = CIFilter.subtractBlendMode()
            sub.backgroundImage = add.outputImage
            sub.inputImage = scale(down)
            return sub.outputImage?.cropped(to: base.extent) ?? base
        }
        var out = image
        if tone.clarity > 0 { out = delta(clarity, tone.clarity, onto: out) }
        if tone.clarity < 0 { out = delta(soft, -tone.clarity * 0.4, onto: out) }
        if tone.texture > 0 { out = delta(texture, tone.texture, onto: out) }
        return out
    }

    static func mask(_ grid: Grid, guide: CIImage, soft: Bool) -> CIImage {
        let small = grid.image()
        let extent = guide.extent
        let scaled = small.clampedToExtent().transformed(by: CGAffineTransform(
            scaleX: extent.width / CGFloat(grid.width), y: extent.height / CGFloat(grid.height)
        ).concatenating(CGAffineTransform(translationX: extent.minX, y: extent.minY))).cropped(to: extent)
        guard !soft else { return scaled }
        // Pull the edge of the mask onto the photo's own edges.
        let f = CIFilter.edgePreserveUpsample()
        f.inputImage = guide
        f.smallImage = small
        f.spatialSigma = 2
        f.lumaSigma = 0.12
        guard let up = f.outputImage else { return scaled }
        return up.cropped(to: extent)
    }
}

// MARK: - Planning the edit

extension SceneRead {
    func plan(_ edit: SceneEdit) -> ScenePlan {
        let whole = measure(empty(1))
        let subject = subject(for: edit)
        let focus = measure(subject)
        let center = subject.centroid ?? SIMD2(0.5, 0.5)
        let box = subject.bounds ?? CGRect(x: CGFloat(center.x) - 0.15, y: CGFloat(center.y) - 0.15, width: 0.3, height: 0.3)
        let size = max(Float(max(box.width, box.height)), 0.12)

        var subjectDepth: Float = 0, weight: Float = 0
        for i in 0..<subject.count { subjectDepth += depth.values[i] * subject.values[i]; weight += subject.values[i] }
        subjectDepth = weight > 0 ? subjectDepth / weight : 0.5

        let night = whole.luma < 0.2 && whole.high < 0.6
        let chroma = max(whole.color.x, whole.color.y, whole.color.z) - min(whole.color.x, whole.color.y, whole.color.z)
        // Colored studio light is part of the photo, so Auto leaves that cast alone.
        let creativeCast = chroma > 0.1 && whole.color.z > whole.color.x + 0.04
        let quietIndoor = share(.sky) < 0.04 && (share(.indoor) > 0.3 || share(.food) > 0.03) && whole.luma > 0.42
        let kind = edit.kind
        let mood = edit.mood
        let landscape = kind == .scenery
        let faceSize = map.faces.map { $0.box.z }.max() ?? 0
        // A helmet or a turned-away rider is a person, but the edit is about the subject and the bike, not a face.
        let portrait = kind == .person && faceSize > 0.035
        let animal = share(.animal) > 0.03 && share(.animal) > subject.share * 0.28
        // A dark garage or night interior: the rider is crushed, the floor is the bright part, and the light is one lamp.
        let nightInterior = night && kind == .person && !portrait && share(.sky) < 0.05 && share(.indoor) > 0.25
        let skyNow = region(.sky)
        let skyFlat: Bool = {
            guard skyNow.share > 0.08 else { return false }
            let s = measure(skyNow)
            return s.luma > 0.4 && (s.high - s.low) < 0.42
        }()
        // Flat, low-color outdoor frames are hazy. A clear blue sky is not haze, even when the frame has deep shade.
        let skyPale: Bool = {
            guard skyNow.share > 0.08 else { return false }
            let s = measure(skyNow)
            return s.luma > 0.38 && (s.color.z - s.color.x) < 0.10
        }()
        // A clear blue sky can be smooth and still not be haze.
        let clearBlueSky: Bool = {
            guard skyNow.share > 0.08 else { return false }
            let s = measure(skyNow)
            return s.luma < 0.78 && (s.color.z - s.color.x) > 0.22
        }()
        let hazy = !clearBlueSky && !night && !quietIndoor && chroma < 0.18 && whole.luma > 0.2 && whole.luma < 0.8
            && (skyFlat || (skyPale && (whole.high - whole.low) < 0.62)
                || (skyNow.share < 0.04 && (whole.high - whole.low) < 0.42))
        let coolCast = !creativeCast && whole.color.z > whole.color.x + 0.035 && chroma < 0.18
        // A dark gym or night street: the floor is meant to stay dark, and the person is already the light part.
        let darkRoom = share(.sky) < 0.04 && whole.luma < 0.26 && focus.luma > whole.luma + 0.03 && !night && kind == .person

        // Mood dials shared by every part.
        let warmBias: Float, coolBias: Float, depthBias: Float, punch: Float
        switch mood {
        case .natural: warmBias = creativeCast ? 0 : 0.1; coolBias = 0.04; depthBias = 1; punch = 1
        case .golden: warmBias = 0.35; coolBias = 0.02; depthBias = 1; punch = 0.9
        case .moody: warmBias = 0.06; coolBias = 0.14; depthBias = 1.5; punch = 1.25
        case .cinema: warmBias = 0.2; coolBias = 0.16; depthBias = 1.1; punch = 1.05
        }

        var parts: [ScenePart: Grid] = [:]
        var layers: [(part: ScenePart, mask: Grid, tone: LocalTone, amount: Float, soft: Bool)] = []
        let feather = max(1, max(width, height) / 110)
        func add(_ part: ScenePart, _ mask: Grid, _ tone: LocalTone, soft: Bool = false) {
            parts[part] = mask
            var tone = tone
            let amount = edit.amount(part)
            if amount > 1 { tone = tone.scaled(amount) }
            // The subject edge stays sharp. Blurring it lifts a ring of background around the person.
            let edge = soft || part == .subject ? mask : mask.blurred(feather)
            layers.append((part, edge, tone, min(amount, 1), soft))
        }
        /// A finishing touch that follows a part's strength without being its outline.
        func extra(_ part: ScenePart, _ mask: Grid, _ tone: LocalTone, soft: Bool = true) {
            let amount = edit.amount(part)
            layers.append((part, mask, amount > 1 ? tone.scaled(amount) : tone, min(amount, 1), soft))
        }

        // Keep the subject edge tight so the background grade meets the person without a lifted ring.
        let halo0 = subject.blurred(1)
        func clean(_ g: Grid) -> Grid { g.zip(halo0) { $0 * (1 - $1) } }

        var overall = LookRecipe.neutral
        let target: Float = mood == .moody ? 0.4 : 0.46
        if !night, !quietIndoor, !darkRoom {
            let gamma = logf(target) / logf(min(max(whole.luma, 0.15), 0.8))
            overall.brightness = Self.r(min(max(-log2f(gamma) / 0.6 * 0.25, -0.08), 0.15))
        }
        if creativeCast { overall.vibrance = min(overall.vibrance, 0.04) }
        overall.contrast = Self.r(0.12 * punch + (whole.high - whole.low < 0.55 ? 0.12 : 0.04))
        overall.blacks = mood == .moody ? 0.08 : (mood == .cinema ? -0.04 : 0.03)
        overall.shadowHue = mood == .cinema ? 178 : 200
        overall.highlightHue = mood == .golden ? 38 : (mood == .cinema ? 48 : 32)
        switch mood {
        case .natural:
            overall.vibrance = 0.16; overall.shadowAmount = 0.06; overall.highlightAmount = 0.07
        case .golden:
            overall.warmth = 0.45; overall.tint = 0.06; overall.fade = 0.05; overall.vibrance = 0.15
            overall.shadowHue = 195; overall.shadowAmount = 0.06; overall.highlightAmount = 0.26
            overall.bands = [HueBand(center: 110, width: 50, hueShift: -12, saturation: 0.85),
                             HueBand(center: 220, width: 50, hueShift: -8, saturation: 0.8)]
        case .moody:
            overall.saturation = 0.86; overall.shadowAmount = 0.18; overall.highlightAmount = 0.08
            overall.bands = [HueBand(center: 115, width: 55, hueShift: 10, saturation: 0.75, lightness: -0.05),
                             HueBand(center: 215, width: 55, hueShift: -8, saturation: 0.95)]
        case .cinema:
            overall.warmth = 0.06; overall.tint = -0.02; overall.fade = 0.08; overall.highlightRolloff = 0.22; overall.saturation = 0.92; overall.vibrance = 0.08
            overall.shadowAmount = 0.14; overall.highlightAmount = 0.16
            overall.bands = [HueBand(center: 112, width: 58, hueShift: -14, saturation: 0.82, lightness: -0.03),
                             HueBand(center: 210, width: 58, hueShift: -12, saturation: 1.02),
                             HueBand(center: 28, width: 34, saturation: 1.05)]
        }
        if portrait { overall.contrast = Self.r(overall.contrast * 0.8) }
        if hazy {
            overall.contrast = Self.r(min(overall.contrast + 0.1, 0.3))
            overall.blacks = Self.r(max(overall.blacks, 0.06))
        }
        if coolCast, !portrait, mood == .natural, !nightInterior {
            overall.warmth = Self.r(max(overall.warmth, 0.16))
        }
        if nightInterior {
            // Overall: a little more exposure, deeper blacks, and less color. The lamp and the rider carry the lift.
            overall.brightness = Self.r(0.04)
            overall.contrast = Self.r(max(overall.contrast, 0.24))
            overall.blacks = Self.r(0.06)
            overall.saturation = 0.92
            overall.vibrance = 0.04
            overall.warmth = Self.r(min(overall.warmth, -0.04))
            overall.highlightRolloff = 0.4
        }
        if !portrait, !landscape, share(.sky) > 0.12, whole.color.z > whole.color.x, mood == .natural,
           !clearBlueSky, focus.luma < 0.30 || coolCast {
            // A cool ride warms, but a clipped sky turns yellow if the whole frame is pushed hard.
            overall.warmth = Self.r(max(overall.warmth, 0.22))
            overall.bands = [HueBand(center: 105, width: 55, hueShift: -16, saturation: 1.02)]
        }
        if animal, !portrait, mood == .natural, whole.color.z > whole.color.x + 0.01 {
            overall.warmth = Self.r(max(overall.warmth, 0.28))
        }

        let sky = region(.sky)
        // A sunset keeps a warm horizon under a cooler, darker top of the sky.
        let sunset: Bool = {
            guard sky.share > 0.06, let box = sky.bounds else { return false }
            let split = Float(box.minY) + Float(box.height) * 0.55
            var top = RGB.zero, low = RGB.zero, tn: Float = 0, ln: Float = 0
            for i in 0..<sky.count where sky.values[i] > 0.5 {
                if luma.point(i).y < split { top += colors[i]; tn += 1 } else { low += colors[i]; ln += 1 }
            }
            guard tn > 8, ln > 8 else { return false }
            top /= tn; low /= ln
            // The RAW horizon is often only slightly warm; the edit is what brings the color out.
            let warmer = (low.x - low.z) - (top.x - top.z) > 0.04 && low.x > top.x + 0.012
            // City lights can warm the bottom of a blue evening sky. A sunset horizon is actually warm.
            // A RAW sunset horizon can still read blue. It only has to be warmer than the top of the sky.
            // A RAW horizon can still be blue. It only has to be warmer than the top of the sky.
            let horizonWarm = (low.x - low.z) > (top.x - top.z) + 0.03
            // A bright blue evening, like a city skyline, is already colorful. A sunset sky is darker, or the horizon is actually warm.
            let duskBlue = ColorMath.luma(top) > 0.55 && low.z > low.x + 0.12
            return warmer && horizonWarm && sky.share > 0.2 && !duskBlue
        }()
        let skyLuma = sky.share > 0.03 ? measure(sky).luma : 0
        // A bright pastel sky only needs a gentle sunset. A dark desert sky can take the full color.
        // A church under a pastel sky is the same case: the full sunset push turns the sky orange and rings the steeple.
        let pastelTower = sunset && skyLuma > 0.58 && compactBuilding().share > 0.02
        let brightSunset = sunset && (skyLuma > 0.66 || pastelTower)
        // A sunny square already has the light. Opening the whole frame washes the stone and the sky.
        let openDay = share(.sky) > 0.08 && !hazy && !sunset && whole.luma > 0.28 && mood == .natural
        if openDay {
            overall.brightness = Self.r(min(overall.brightness, 0.03))
            overall.contrast = Self.r(min(overall.contrast, 0.14))
            overall.blacks = Self.r(min(overall.blacks, 0.02))
            overall.vibrance = min(overall.vibrance, 0.08)
        }
        // A dusk ridge is a dark silhouette under a brighter sky. Opening it like a desert turns the mountain gray and rings the skyline.
        let landLuma = sky.share > 0.03 ? measure(sky.map { 1 - $0 }).luma : whole.luma
        let duskRidge = landscape && !sunset && sky.share > 0.22 && share(.greenery) < 0.25
            && share(.rock) > share(.ground) && landLuma < 0.18 && skyLuma > 0.32
        if duskRidge {
            overall.brightness = Self.r(min(overall.brightness, -0.02))
            overall.contrast = Self.r(min(max(overall.contrast, 0.16), 0.22))
            overall.blacks = Self.r(min(overall.blacks, 0.0))
            overall.warmth = Self.r(min(overall.warmth, 0.04))
            overall.vibrance = min(overall.vibrance, 0.08)
            overall.shadowAmount = min(overall.shadowAmount, 0.06)
        }
        // An indoor pair already has readable skin. Lifting the whole gym turns the floor and the wall gray.
        let indoorSport = portrait && !creativeCast && share(.sky) < 0.04
            && share(.indoor) + share(.building) > 0.28 && whole.luma > 0.22 && whole.luma < 0.5
        if indoorSport {
            overall.brightness = Self.r(min(overall.brightness, 0.0))
            overall.contrast = Self.r(min(max(overall.contrast, 0.14), 0.18))
            overall.blacks = Self.r(max(overall.blacks, 0.03))
            overall.vibrance = min(overall.vibrance, 0.08)
            overall.warmth = Self.r(min(max(overall.warmth, -0.02), 0.04))
            overall.highlightRolloff = max(overall.highlightRolloff, 0.16)
        }
        // A flat gray mountain needs structure, not a brighter wash.
        let grayPeak = landscape && share(.rock) > 0.4 && share(.sky) > 0.2 && chroma < 0.12 && !sunset && !duskRidge
        if grayPeak, mood == .natural {
            overall.contrast = Self.r(max(overall.contrast, 0.5))
            overall.blacks = Self.r(max(overall.blacks, 0.16))
            overall.warmth = Self.r(min(overall.warmth, 0.02))
            overall.shadowHue = 188
            overall.shadowAmount = max(overall.shadowAmount, 0.2)
            overall.highlightHue = 32
            overall.highlightAmount = max(overall.highlightAmount, 0.18)
        }
        // A bright overcast sky stays gray. Pushing the little blue in it turns the clouds cyan.
        let skyBlue = sky.share > 0.03 ? measure(sky).color.z - measure(sky).color.x : 0
        let skySpan = sky.share > 0.03 ? measure(sky).high - measure(sky).low : 0
        // A storm sky is bright too, but the clouds already have shape. Only a flat overcast sky needs the cyan held back.
        let overcast = !sunset && sky.share > 0.28 && skyLuma > 0.62 && skyBlue < 0.18 && chroma < 0.08 && skySpan < 0.34
        if overcast, mood == .natural {
            overall.contrast = Self.r(min(max(overall.contrast, 0.16), 0.22))
            overall.vibrance = min(overall.vibrance, 0.08)
            overall.warmth = Self.r(min(max(overall.warmth, 0.02), 0.08))
        }
        // Blue hour keeps the sky deep. The monument is the dark shape that still has to read.
        let blueHour = landscape && !sunset && !duskRidge && sky.share > 0.28 && skyLuma < 0.42 && skyBlue > 0.18 && focus.luma < 0.24
        if blueHour, mood == .natural {
            overall.brightness = Self.r(min(overall.brightness, 0.04))
            overall.contrast = Self.r(min(max(overall.contrast, 0.16), 0.22))
            overall.vibrance = min(max(overall.vibrance, 0.1), 0.16)
        }
        if darkRoom {
            // The floor stays dark. Lifting the whole frame turns the gym gray and spills light around the person.
            overall.brightness = 0
            overall.contrast = Self.r(min(max(overall.contrast, 0.12), 0.18))
            overall.blacks = Self.r(max(overall.blacks, 0.04))
            overall.vibrance = min(overall.vibrance, 0.08)
            overall.warmth = Self.r(min(overall.warmth, 0.04))
            overall.highlightRolloff = max(overall.highlightRolloff, 0.2)
        }
        if sunset, mood == .natural || mood == .golden {
            overall.warmth = Self.r(max(overall.warmth, brightSunset ? 0.04 : 0.08))
            overall.highlightHue = 28
            overall.highlightAmount = max(overall.highlightAmount, mood == .golden ? 0.28 : (brightSunset ? 0.1 : 0.18))
            overall.vibrance = max(overall.vibrance, brightSunset || share(.water) > 0.15 ? 0.12 : 0.22)
            overall.contrast = Self.r(overall.contrast + (brightSunset ? 0.03 : 0.06))
        }
        let water = region(.water)
        let green = region(.greenery)
        var path = region(.road)
        // A closed forest trail: the canopy is the surround, and the dirt path is often unlabeled.
        let forestTrail = green.share > 0.55 && share(.sky) < 0.1 && !quietIndoor
        if forestTrail, path.share < 0.03 {
            path = each { i, p in
                let c = colors[i]
                // Ferns are warm too. The path is the tan line, not the yellow-green leaves beside it.
                let tan = c.x > c.y + 0.035 && c.x > c.z + 0.1 && c.y < c.x + 0.02
                let mid = luma.values[i] > 0.4 && luma.values[i] < 0.86
                let nearTrail = abs(p.x - center.x) < 0.16
                let groundish = groups[i] == .greenery || groups[i] == .ground || groups[i] == .road
                return groundish && tan && mid && nearTrail ? 1 : 0
            }.blurred(1)
        }
        if forestTrail, mood == .natural {
            overall.contrast = Self.r(max(overall.contrast, 0.32))
            overall.blacks = Self.r(max(overall.blacks, 0.08))
            overall.warmth = Self.r(max(overall.warmth, hazy ? 0.12 : 0.06))
        }

        // Background: what's behind the subject steps back.
        let behind = each { i, _ in
            map.hasDepth ? 0.4 + 0.6 * (1 - ColorMath.smoothstep(subjectDepth - 0.3, subjectDepth - 0.02, depth.values[i])) : 1
        }.blurred(feather * 2)
        let background = clean(landscape ? behind.map { $0 * 0.6 } : behind).zip(sky) { $0 * (1 - $1) }
        let bgInfo = measure(background)
        var bg = LocalTone()
        // A dark surround stays put; a bright, busy one comes down.
        let leafyThing = kind == .thing && share(.greenery) > 0.35
        let fieldAnimal = animal && share(.greenery) > 0.28
        let bgDrop: Float = quietIndoor ? 0.08 : (landscape ? 0.28 : (fieldAnimal ? 0.12 : (leafyThing ? 0.55 : 0.42)))
        bg.exposure = -bgDrop * depthBias * ColorMath.smoothstep(0.18, 0.55, bgInfo.luma)
        if indoorSport {
            // The wall and the banners step back so both athletes stay the picture.
            bg.exposure = min(bg.exposure, -0.32)
            bg.saturation = min(bg.saturation, -0.08)
        }
        if duskRidge { bg.exposure = min(bg.exposure, 0) }
        bg.highlights = bgInfo.high > 0.65 ? -0.4 : -0.15
        bg.contrast = landscape ? 0.08 : 0.12
        bg.warmth = -coolBias
        bg.saturation = mood == .moody || mood == .cinema ? -0.1 : -0.05
        bg.pivot = bgInfo.luma
        add(.background, background, bg, soft: true)

        if sky.share > 0.03 {
            let s = measure(sky)
            let blue = s.color.z - s.color.x
            let evening = s.color.x - s.color.z > 0.05
            // A blank white sky has no detail to bring back, so it only gets a little color.
            let detail = ColorMath.smoothstep(0.04, 0.25, s.high - s.low)
            let blank = s.luma > 0.8 && detail < 0.3
            var t = LocalTone()
            // A clipped white sky has no cloud detail left, but it still has to come down from white.
            // A cool overcast sky on a ride is warmed and kept bright. A neutral blown sky still comes down.
            let coolSky = s.luma > 0.55 && s.color.z >= s.color.x - 0.02
            let rideSky = coolSky && !portrait && !landscape && !sunset && mood == .natural
            if rideSky {
                t.exposure = blank ? 0.02 : -0.06
                t.highlights = -0.12
            } else if blank {
                t.exposure = -0.95 * depthBias
                t.highlights = -0.75
            } else {
                t.exposure = -min(max((s.luma - 0.42) * 1.8, 0), 0.7) * (0.6 + 0.4 * detail) * depthBias
                t.highlights = -0.45
            }
            t.contrast = 0.3 * detail * punch
            t.pivot = s.luma
            switch mood {
            case .golden: t.warmth = 0.45; t.tint = 0.2
            case .cinema: t.warmth = 0.08; t.tint = -0.03
            default: t.warmth = evening ? 0.15 : -0.25 - coolBias
            }
            t.vibrance = 0.35
            t.saturation = mood == .cinema ? 0 : (blue > 0.05 || evening ? 0.12 : 0)
            if mood == .cinema { t.highlightTint = RGB(0.03, 0.02, -0.03) }
            else if blank && mood != .golden && !rideSky { t.highlightTint = RGB(-0.05, 0, 0.05) }
            if rideSky {
                // The after is a pale cream sky, not a yellow one. A clipped sky cannot grow clouds back.
                t.exposure = blank ? -0.12 : -0.06
                t.warmth = 0.06
                t.tint = 0.02
                t.clarity = 0.42
                t.contrast = 0.22
                t.vibrance = 0.04
                t.saturation = -0.04
                t.highlightTint = RGB(0.03, 0.015, -0.02)
            }
            // A hazy sky still has cloud shape. Clarity brings it back; a pale sky warms, a blue one clears.
            if (hazy || coolCast), !sunset, !rideSky, (!blank || coolCast) {
                t.clarity = 0.45
                t.contrast = max(t.contrast, 0.32)
                if (blue < 0.05 || coolCast), s.luma > 0.48, mood == .natural, blue < 0.1 {
                    t.warmth = 0.4
                    t.exposure = max(t.exposure, -0.22)
                } else if blue >= 0.04 {
                    t.saturation = max(t.saturation, 0.28)
                    t.vibrance = 0.4
                    t.warmth = min(t.warmth, -0.04)
                }
            }
            let bottom = Float(sky.bounds?.maxY ?? 0.5)
            if openDay {
                // A clear sky only needs a little depth. The haze grade turns it electric.
                t.warmth = max(t.warmth, -0.08)
                t.vibrance = min(t.vibrance, 0.1)
                t.saturation = min(t.saturation, 0.04)
                t.contrast = min(t.contrast, 0.1)
                t.highlights = max(t.highlights, -0.18)
                t.exposure = max(t.exposure, -0.08)
            }
            if grayPeak {
                t.exposure = min(t.exposure, -0.16)
                t.highlights = min(t.highlights, -0.22)
                t.contrast = max(t.contrast, 0.58)
                t.clarity = max(t.clarity, 0.62)
                t.warmth = min(t.warmth, -0.12)
                t.saturation = min(max(t.saturation, 0.1), 0.18)
                t.vibrance = min(max(t.vibrance, 0.14), 0.22)
                t.shadowTint = RGB(-0.05, 0.015, 0.08)
            }
            if overcast {
                // Cloud shape comes from contrast and clarity. Saturation paints a gray sky blue.
                t.exposure = min(max(t.exposure, -0.1), -0.02)
                t.highlights = min(t.highlights, -0.12)
                t.contrast = min(max(t.contrast, 0.18), 0.28)
                t.clarity = min(max(t.clarity, 0.28), 0.4)
                t.warmth = min(max(t.warmth, -0.02), 0.06)
                t.saturation = min(t.saturation, 0.03)
                t.vibrance = min(t.vibrance, 0.06)
            }
            if blueHour {
                t.exposure = min(t.exposure, -0.12)
                t.highlights = min(t.highlights, -0.08)
                t.saturation = min(max(t.saturation, 0.06), 0.14)
                t.vibrance = min(t.vibrance, 0.16)
                t.warmth = min(t.warmth, -0.04)
            }
            if duskRidge {
                // The night sky can deepen a little. It should not clear like daytime haze.
                t.exposure = min(t.exposure, -0.08)
                t.highlights = min(t.highlights, -0.12)
                t.contrast = min(max(t.contrast, 0.12), 0.22)
                t.clarity = min(t.clarity, 0.12)
                t.warmth = min(max(t.warmth, -0.06), 0.02)
                t.saturation = min(t.saturation, 0.06)
                t.vibrance = min(t.vibrance, 0.08)
            }
            // The steeple mask stops short of the stone, so the sky grade has to reach the edge or a bright fringe stays behind.
            let skyPaint = pastelTower ? sky.dilated(2).zip(luma) { mask, l in mask * ColorMath.smoothstep(0.5, 0.64, l) } : sky
            let graded = each { i, p in skyPaint.values[i] * (0.45 + 0.55 * (1 - ColorMath.smoothstep(0, max(bottom, 0.15), p.y))) }
            if sunset, brightSunset {
                t.exposure = min(t.exposure, -0.22)
                t.highlights = -0.28
                t.warmth = 0.12
                t.tint = 0.16
                t.saturation = 0.1
                t.vibrance = 0.18
                t.clarity = pastelTower ? 0 : 0.12
            } else if sunset {
                t.exposure = min(t.exposure, s.luma > 0.82 ? -0.85 : -0.18)
                t.highlights = -0.28
                t.saturation = 0.28
                t.vibrance = 0.4
                t.clarity = 0.2
                t.highlightTint = RGB(0.16, -0.02, 0.12)
                t.shadowTint = RGB(0.22, -0.04, 0.08)
                t.warmth = 0.22
                t.tint = 0.7
            }
            // A hazy blue sky clears and comes up. A gray mountain sky keeps its cloud shape instead of washing brighter.
            // An overcast sky is already bright; clearing it turns the clouds cyan.
            if (landscape || share(.rock) > 0.3), hazy, !sunset, !grayPeak, !duskRidge, !overcast, s.luma > 0.42, s.luma < 0.78 {
                t.exposure = max(t.exposure, blue > 0.06 ? 0.68 : 0.18)
                t.clarity = max(t.clarity, 0.5)
                t.highlights = -0.1
                if blue > 0.06 {
                    t.warmth = -0.12
                    t.saturation = max(t.saturation, 0.32)
                    t.vibrance = 0.42
                } else {
                    t.warmth = min(max(t.warmth, -0.04), 0.04)
                    t.saturation = max(t.saturation, 0.12)
                }
            }
            add(.sky, graded, t)
            if sunset {
                let horizon = each { i, p in skyPaint.values[i] * ColorMath.smoothstep(bottom - (brightSunset ? 0.2 : 0.38), bottom, p.y) }
                var h = LocalTone()
                h.exposure = brightSunset ? 0.02 : 0.1
                h.warmth = brightSunset ? 0.55 : 2.05
                h.tint = brightSunset ? 0.18 : 0.78
                h.highlights = -0.04
                h.vibrance = brightSunset ? 0.2 : 0.5
                h.saturation = brightSunset ? 0.12 : 0.4
                extra(.sky, horizon, h)
            }
        }

        if water.share > 0.03 {
            let s = measure(water)
            var t = LocalTone()
            t.exposure = -0.18 * depthBias * ColorMath.smoothstep(0.25, 0.6, s.luma)
            t.contrast = 0.15; t.pivot = s.luma
            t.highlights = -0.2
            // Cool water stays cool. A sunset warms the sky and the sand, not a blue sea.
            let coolWater = s.color.z > s.color.x + 0.03
            t.warmth = sunset ? (coolWater ? -0.04 : 0.28) : (mood == .golden ? 0 : (mood == .cinema ? -0.12 : -0.08))
            t.vibrance = coolWater ? 0.16 : 0.3
            t.saturation = mood == .cinema ? 0.1 : (coolWater ? 0.04 : 0.08)
            t.highlights = s.high > 0.78 ? -0.32 : -0.2
            add(.water, clean(water), t)
        }

        let flowers = region(.flower)
        if flowers.share > 0.015 {
            let s = measure(flowers)
            var t = LocalTone()
            // Flowers in the shade get opened up, the way a radial mask lifts them.
            t.exposure = s.luma < 0.5 ? min(0.85, (0.52 - s.luma) * 2.1) : 0.1
            t.shadows = s.low < 0.15 ? 0.32 : 0.1
            t.vibrance = 0.28
            t.clarity = 0.22
            t.contrast = 0.1
            add(.greenery, clean(flowers), t)
        }

        if green.share > 0.04 {
            let s = measure(green)
            var t = LocalTone()
            if animal, green.share > 0.28, share(.animal) > 0.1 {
                // An animal standing in a field needs the grass to stay readable, just quieter than the animal.
                t.exposure = 0.22 * depthBias
                t.warmth = 0.42
                t.saturation = -0.02
                t.texture = 0.18
            } else if forestTrail {
                // The forest falls away so the person and the path read, the way a background mask does.
                t.exposure = -1.28 * depthBias
                t.warmth = 0.12
                t.shadows = -0.08
                t.contrast = 0.18
                t.clarity = 0.22
                t.saturation = -0.04
            } else if kind == .thing, green.share > 0.35 {
                // A subject sitting in leaves needs the surround to fall away, the way a radial mask does it.
                t.exposure = -0.72 * depthBias
                t.warmth = mood == .cinema ? 0.04 : 0.2
                t.shadows = -0.06
            } else if kind == .person, !portrait, green.share > 0.08, green.share < 0.45 {
                // Trees behind a rider pick up warmth and texture. The after is warmer, not brighter.
                t.exposure = s.luma > 0.55 ? -0.28 : 0.08
                t.warmth = 1.28
                t.texture = 0.42
                t.clarity = 0.28
                t.saturation = -0.02
            } else if kind == .thing, s.luma > 0.18, !(animal && share(.animal) > 0.03) {
                t.exposure = -0.95 * depthBias
            } else if landscape, s.luma < 0.42, share(.sky) > 0.1 {
                // Dark trees under a bright sky go deeper so the lit ground and peaks can stand out.
                // Coastal plants are the near subject, so they stay readable.
                if share(.water) > 0.05, green.share > 0.18 {
                    t.exposure = 0.18 * depthBias
                    t.shadows = 0.26
                    t.warmth = 0.06
                } else if sunset {
                    // Sunset trees stay dark, but the leaves still have to show. Crushing them turns the church into a cutout.
                    t.exposure = -0.1 * depthBias
                    t.shadows = 0.28
                    t.warmth = 0.08
                } else {
                    t.exposure = (share(.sky) > 0.15 && measure(sky).luma > 0.75 ? -0.42 : -0.32) * depthBias
                    // Dark enough to sit behind the lit peak, open enough that the trees still have shape.
                    t.shadows = 0.06
                }
            } else {
                t.exposure = s.luma > 0.34 ? -0.32 * depthBias : (s.luma < 0.2 ? -0.12 : -0.06)
            }
            t.contrast = 0.12; t.pivot = s.luma
            if t.shadows == 0 { t.shadows = s.low < 0.12 ? 0.2 : 0 }
            if t.warmth == 0 { t.warmth = mood == .golden ? 0.1 : (mood == .cinema ? 0.08 : -0.05) }
            if t.saturation == 0 { t.saturation = mood == .natural ? -0.04 : -0.1 }
            t.vibrance = 0.12
            if t.texture == 0 { t.texture = landscape || animal ? 0.2 : 0 }
            // An olive shirt can be labeled greenery. It stays with the person.
            let cloth = green.zip(region(.person)) { $0 * $1 }.share > green.share * 0.4
            // Landscape trees stay in the greenery grade even when the soft scenery pool covers them.
            if kind == .thing, green.share > 0.35, map.hasDepth, !animal {
                let far = each { i, _ in
                    let behind = 1 - ColorMath.smoothstep(subjectDepth - 0.02, subjectDepth + 0.18, depth.values[i])
                    return green.values[i] * (1 - halo0.values[i]) * behind
                }
                let near = each { i, _ in
                    let front = ColorMath.smoothstep(subjectDepth - 0.02, subjectDepth + 0.18, depth.values[i])
                    return green.values[i] * (1 - halo0.values[i]) * front
                }
                var back = t
                back.exposure = min(t.exposure, -1.7 * depthBias)
                back.warmth = max(t.warmth, 0.28)
                add(.greenery, far, back)
                var close = LocalTone()
                close.exposure = -0.28 * depthBias
                close.warmth = t.warmth
                close.contrast = 0.08
                close.pivot = s.luma
                add(.greenery, near, close)
            } else if !cloth {
                let trees = landscape ? green.zip(region(.person, .animal)) { $0 * (1 - $1) } : clean(green)
                add(.greenery, forestTrail ? trees.zip(path) { $0 * (1 - $1) } : trees, t)
            }
        }

        if path.share > 0.03 && path.share < 0.5 {
            let s = measure(path)
            var t = LocalTone()
            if nightInterior, s.luma > focus.luma + 0.06 {
                // The floor is the bright part of a dark garage. It steps down and keeps its texture.
                t.exposure = -1.05
                t.contrast = 0.58; t.pivot = s.luma
                t.shadows = 0.06
                t.clarity = 0.42; t.texture = 0.55
                t.warmth = -0.1
                t.saturation = -0.08
            } else if openDay, kind == .person, path.share > 0.15 {
                // A sunny plaza is the ground the person is standing on, not a road to push away.
                t.exposure = -0.08
                t.warmth = 0.04
                t.contrast = 0.06; t.pivot = s.luma
                t.clarity = 0.06
            } else if forestTrail {
                // The dirt path stays the bright line through the darker forest.
                t.exposure = 0.18
                t.warmth = 0.28
                t.contrast = 0.16; t.pivot = s.luma
                t.clarity = 0.32; t.texture = 0.24
            } else if !landscape, s.luma > 0.26 {
                // A road under a rider or an animal steps back so the subject reads.
                t.exposure = -0.55 * depthBias
                t.warmth = 0.32
                t.contrast = 0.12; t.pivot = s.luma
                t.clarity = 0.12
            } else if duskRidge {
                // The headlights already light the road. Lifting it turns the night into day.
                t.exposure = 0
                t.highlights = s.high > 0.7 ? -0.16 : 0
                t.contrast = 0.08; t.pivot = s.luma
                t.warmth = 0.04
            } else {
                t.exposure = min(max((0.66 - s.luma) * 2.6, 0), 0.85)
                t.warmth = warmBias + 0.05
                t.contrast = 0.1; t.pivot = s.luma
                t.clarity = 0.2; t.texture = 0.2
            }
            add(.path, clean(path), t)
        }

        if nightInterior {
            // Ceiling and walls come out of the black so the room has shape, and stay cooler and quieter than the rider.
            let room = clean(region(.indoor, .building))
            if room.share > 0.08 {
                // The ceiling is already the lit plane. Open its dark panels, and lift the walls so the room has shape.
                let ceiling = room.zip(each { _, p in p.y < 0.28 ? 1 : 0 }) { $0 * $1 }
                let walls = room.zip(each { _, p in p.y < 0.28 ? 0 : 1 }) { $0 * $1 }
                if ceiling.share > 0.02 {
                    let r = measure(ceiling)
                    var t = LocalTone()
                    t.exposure = -0.52
                    t.highlights = -0.32
                    t.contrast = 0.12; t.pivot = r.luma
                    t.clarity = 0.28
                    t.warmth = -0.1
                    add(.background, ceiling, t, soft: true)
                    // Shadow lift barely moves crushed ceiling panels. The dark coffers need real stops.
                    let panels = ceiling.zip(luma) { mask, l in mask * (1 - ColorMath.smoothstep(0.06, 0.2, l)) }
                    if panels.share > 0.01 {
                        var open = LocalTone()
                        open.exposure = 1.85
                        open.clarity = 0.55
                        open.texture = 0.4
                        open.contrast = 0.18
                        open.pivot = 0.12
                        open.warmth = -0.08
                        extra(.background, panels, open, soft: false)
                    }
                }
                if walls.share > 0.02 {
                    let r = measure(walls)
                    var t = LocalTone()
                    t.exposure = 1.35
                    t.shadows = 0.3
                    t.highlights = -0.06
                    t.contrast = 0.2; t.pivot = r.luma
                    t.clarity = 0.42
                    t.warmth = -0.1
                    t.saturation = -0.08
                    add(.background, walls, t, soft: true)
                    let darkWall = walls.zip(luma) { mask, l in mask * (1 - ColorMath.smoothstep(0.03, 0.14, l)) }
                    if darkWall.share > 0.02 {
                        var open = LocalTone()
                        open.exposure = 0.85
                        open.clarity = 0.4
                        open.warmth = -0.08
                        extra(.background, darkWall, open, soft: false)
                    }
                }
            }
        }

        if share(.rock) > 0.04, landscape || animal || hazy || share(.rock) > 0.3 {
            let land = region(.rock)
            let s = measure(land)
            var t = LocalTone()
            t.contrast = (hazy ? 0.24 : 0.18) * punch; t.pivot = s.luma
            t.shadows = s.low < 0.15 ? 0.15 : 0
            // A hazy rock pile is cooled and cleared. Warming it turns gray stone brown.
            let rockyHaze = hazy && share(.rock) > 0.3 && !animal
            t.warmth = animal ? 0.22 : (rockyHaze ? -0.62 : (hazy ? -0.04 : warmBias * 0.8))
            t.saturation = rockyHaze ? -0.18 : (hazy ? -0.06 : 0)
            t.vibrance = rockyHaze ? 0.06 : 0.2
            t.contrast = share(.rock) > 0.3 ? max(t.contrast, rockyHaze ? 0.4 : 0.32) : t.contrast
            t.clarity = hazy || share(.rock) > 0.3 ? (rockyHaze ? 0.72 : 0.62) : 0.25
            t.texture = hazy || animal || share(.rock) > 0.3 ? 0.55 : 0.25
            if grayPeak {
                t.warmth = -0.14
                t.contrast = max(t.contrast, 0.52)
                t.shadows = -0.2
                t.shadowTint = RGB(-0.05, 0.02, 0.08)
                t.clarity = max(t.clarity, 0.68)
                t.texture = max(t.texture, 0.5)
            }
            if duskRidge {
                // Keep the ridge dark. Clarity on a night skyline draws a bright rim.
                t.exposure = 0
                t.shadows = 0.04
                t.contrast = 0.08
                t.clarity = 0
                t.texture = 0.06
                t.warmth = 0
                t.saturation = -0.04
            }
            extra(.background, clean(land).blurred(feather), t, soft: false)
        }
        // Frost stays bright and cool while the animal warms.
        if share(.snow) > 0.08 {
            let frost = region(.snow)
            let s = measure(frost)
            var t = LocalTone()
            t.exposure = s.luma < 0.84 ? min(2.0, Self.stops(max(s.luma, 0.2), 0.92)) : 0.08
            t.shadows = 0.34
            t.warmth = -0.26
            t.highlights = s.high > 0.9 ? -0.08 : 0.04
            t.clarity = 0.12
            t.texture = 0.16
            extra(.background, frost, t, soft: false)
        }
        // Dark ground under a bright sky is opened up so the desert stays readable.
        if landscape, share(.ground) + share(.rock) > 0.1, sky.share > 0.2 {
            let floor = region(.ground, .rock, .snow)
            let g = measure(floor)
            let skyLuma = measure(sky).luma
            if g.luma < 0.3, skyLuma > 0.32, !duskRidge {
                var t = LocalTone()
                t.exposure = min(1.7, Self.stops(max(g.luma, 0.06), sunset ? 0.26 : 0.26))
                t.shadows = 0.42
                t.warmth = sunset ? 1.55 : 0.12
                t.shadowTint = sunset ? RGB(0.1, 0.03, -0.05) : .zero
                t.highlightTint = sunset ? RGB(0.08, 0.02, -0.04) : .zero
                t.clarity = 0.28
                t.texture = 0.34
                extra(.background, floor, t, soft: false)
            }
        }

        // Foreground: near things in front of the subject go darker to frame it.
        let bottom = Float(box.maxY)
        let start = portrait || kind == .thing ? min(max(bottom - 0.08, 0.7), 0.88) : 0.72
        let front = each { i, p in
            let low = ColorMath.smoothstep(start, 1.05, p.y)
            let near = map.hasDepth ? ColorMath.smoothstep(subjectDepth - 0.05, subjectDepth + 0.25, depth.values[i]) : 1
            let keep: Float = (groups[i] == .flower || groups[i] == .road) ? 0 : 1
            return low * (0.4 + 0.6 * near) * (1 - halo0.values[i]) * keep
        }.blurred(feather * 3)
        if front.share > 0.015 {
            let f = measure(front)
            var t = LocalTone()
            let subjectInFront = front.zip(subject) { $0 * $1 }.share > front.share * 0.2
            let darkLand = landscape && sky.share > 0.2 && f.luma < 0.3
            if subjectInFront, f.luma < 0.28 && f.luma + 0.06 < whole.luma {
                // A dark foreground is usually the subject of the photo, so it opens up instead of sinking.
                t.exposure = min(0.4, (0.34 - f.luma) * 1.3)
                t.shadows = 0.22
            } else if darkLand || blueHour || (sunset && landscape) {
                // The desert was already opened above. Keep the foreground from crushing it again.
                // A sunset church and a blue-hour square lose the ground if the near edge goes black.
                t.exposure = sunset && landscape ? -0.06 : 0
                t.shadows = 0.16
                t.warmth = sunset ? 0.16 : 0
            } else {
                let leafy = kind == .thing && share(.greenery) > 0.35
                t.exposure = -0.75 * depthBias * (night || quietIndoor ? 0.25 : (leafy ? 0.35 : 1))
                t.shadows = -0.2
                t.saturation = -0.06
            }
            add(.foreground, front, t, soft: true)
        }

        // Light: a warm wash from where the light is, strongest just behind the subject.
        var toward = (edit.light - center) * SIMD2(aspect, 1)
        let distance = simd_length(toward)
        toward = distance > 0.01 ? toward / distance : SIMD2(0, -1)
        let halo = center + toward / SIMD2(aspect, 1) * min(distance * 0.7, size * 0.6 + 0.1)
        let radius: Float = 0.45
        let glowMask = each { i, p in
            let d = simd_length((p - halo) * SIMD2(aspect, 1)) / max(aspect, 1) / radius
            let pool = expf(-d * d * 2)
            let open = 1 - halo0.values[i] * 0.8
            // The sky keeps its own grade; a glow on top of it washes the sky back out.
            // A gray mountain can take a warm pool on the bright cloud the light comes from.
            let skyKeep: Float = groups[i] == .sky || (pastelTower && groups[i] != .building && luma.values[i] > 0.42) ? (grayPeak ? 0.7 : 0) : 1
            // Sunset glow on blue water turns the sea muddy.
            let waterKeep: Float = sunset && groups[i] == .water ? 0.2 : 1
            return pool * open * skyKeep * waterKeep
        }
        let glowInfo = measure(glowMask)
        var glow = LocalTone()
        let sideLit = distance > 0.14
        let direction: Float = portrait ? 0.55 : 1
        glow.exposure = (mood == .golden || sunset || sideLit ? 0.32 : 0.22) * (glowInfo.luma > 0.65 ? 0.5 : 1)
        glow.warmth = 0.26 + warmBias + (sunset || sideLit ? 0.18 : 0)
        if forestTrail {
            glow.exposure = max(glow.exposure, 0.74)
            glow.warmth = max(glow.warmth, 0.82)
        }
        if grayPeak {
            glow.exposure = max(glow.exposure, 0.48)
            glow.warmth = max(glow.warmth, 0.56)
        }
        if pastelTower {
            glow.exposure = min(glow.exposure, 0.1)
            glow.warmth = min(glow.warmth, 0.16)
            glow.clarity = 0
        }
        if openDay {
            glow.exposure = min(glow.exposure, 0.08)
            glow.warmth = min(glow.warmth, 0.16)
        }
        if duskRidge {
            glow.exposure = min(glow.exposure, 0.06)
            glow.warmth = min(glow.warmth, 0.08)
            glow.clarity = 0
        }
        if indoorSport {
            glow.exposure = min(glow.exposure, 0.06)
            glow.warmth = min(glow.warmth, 0.06)
        }
        if nightInterior {
            glow.exposure = 0.08
            glow.warmth = 0.02
        }
        glow.tint = mood == .golden || sunset ? 0.1 : 0
        // The bright side of the frame is softened so the light feels like it comes from one side.
        glow.clarity = sideLit || sunset ? -0.28 : 0
        add(.glow, glowMask, glow, soft: true)

        // The far side from the light falls into shade.
        let fall = each { i, p in
            let along = simd_dot((p - center) * SIMD2(aspect, 1), toward) / max(aspect, 1)
            return ColorMath.smoothstep(0.05, 0.8, -along) * (1 - halo0.values[i])
        }
        var shadeSide = LocalTone()
        shadeSide.exposure = -(sideLit ? (openDay || pastelTower ? 0.14 : (grayPeak || forestTrail ? 0.62 : 0.42)) : 0.22) * depthBias * direction
        extra(.glow, fall, shadeSide)

        // Bright patches away from the subject compete with the light, so they come down.
        let rival = each { i, _ in
            let bright = ColorMath.smoothstep(0.42, 0.7, luma.values[i])
            return bright * (1 - halo0.values[i]) * (groups[i] == .sky ? 0 : 1)
        }.blurred(feather * 2)
        if rival.share > 0.01 {
            var t = LocalTone()
            let holdBright = (animal && green.share > 0.28) || share(.snow) > 0.12 || nightInterior || forestTrail
            t.exposure = nightInterior ? 0 : -0.62 * direction * (quietIndoor ? 0.2 : (holdBright ? 0.28 : (openDay ? 0.28 : 1)))
            extra(.background, rival, t)
        }

        // Edges fall off so the eye stays on the subject.
        let edges = each { _, p in
            let d = simd_length((p - SIMD2(0.5, 0.5)) * SIMD2(max(aspect, 1), max(1 / max(aspect, 1), 1)))
            return ColorMath.smoothstep(0.42, 0.95, d)
        }
        var vignette = LocalTone()
        let framed = subject.share > 0.28 || quietIndoor
        vignette.exposure = -0.4 * direction * (framed ? 0.35 : 1)
        if forestTrail { vignette.exposure = -0.74 }
        if openDay { vignette.exposure = -0.12 }
        if pastelTower || blueHour { vignette.exposure = -0.16 }
        if nightInterior { vignette.exposure = -0.16 }
        if duskRidge { vignette.exposure = -0.18 }
        if indoorSport { vignette.exposure = -0.22 }
        extra(.background, edges, vignette)

        if nightInterior {
            // The guessed light can sit on the bright ceiling. The lamp is the brightest spot above the rider.
            var lampSpot = edit.light
            var best: Float = 0.45
            for i in 0..<luma.count where subject.values[i] < 0.2 && luma.point(i).y < 0.42 && luma.values[i] > best {
                best = luma.values[i]
                lampSpot = luma.point(i)
            }
            // A radial around the overhead lamp: more light in the pool, highlights held, shadows opened under it.
            let core = spotlight(lampSpot, radius: 0.08)
            let pool = spotlight(lampSpot, radius: 0.2).zip(core) { max(0, $0 - $1 * 0.75) }.zip(subject) { $0 * (1 - $1) }
            if pool.share > 0.01 {
                var t = LocalTone()
                t.exposure = 2.1
                t.shadows = 0.32
                t.clarity = -0.42
                t.warmth = 0.1
                t.saturation = -0.72
                extra(.glow, pool, t)
            }
            if core.share > 0.002 {
                var t = LocalTone()
                t.highlights = -0.18
                t.exposure = -0.12
                t.saturation = -0.7
                extra(.glow, core.zip(subject) { $0 * (1 - $1) }, t)
            }
        }

        // A face that's already lit decides the portrait lift. A dark shirt shouldn't brighten it.
        var faceInfo: (color: RGB, luma: Float, low: Float, high: Float, share: Float)? = nil
        if portrait {
            var faceMask = empty()
            for face in map.faces where subject.value(at: SIMD2(face.box.x + face.box.z / 2, face.box.y + face.box.w / 2)) > 0.3 {
                faceMask = faceMask.zip(ellipse(face.box, grow: 1.05)) { max($0, $1) }
            }
            if faceMask.share > 0 { faceInfo = measure(faceMask) }
        }

        // Subject.
        var s = LocalTone()
        if let face = faceInfo {
            if face.luma < 0.36 {
                // An underexposed face still needs to come up. Stops act in linear light, so a dark face needs a real lift.
                s.exposure = min(Self.stops(face.luma, 0.42), 1.6)
            } else {
                s.exposure = min(max((0.48 - face.luma) * 1.5, -0.06), 0.12)
                // Lit skin already has the light. More exposure turns the shine into a wash.
                if face.high > 0.7 { s.exposure = min(s.exposure, 0.02) }
                if face.luma > 0.5 { s.exposure = min(s.exposure, 0) }
            }
            s.highlights = face.high > 0.66 ? -min(0.48, 0.2 + (face.high - 0.66) * 1.3) : (face.luma > 0.46 ? -0.1 : 0)
        } else {
            let wanted: Float = portrait ? 0.5 : 0.45
            s.exposure = min(max((wanted - focus.luma) * 2.4, landscape ? 0.08 : -0.1), portrait ? 0.5 : 0.55)
            s.highlights = focus.high > 0.88 ? -0.2 : 0
            // Bright clothes or skin on a person in front shouldn't be pushed further.
            if kind == .person, focus.high > 0.78 {
                s.exposure = min(s.exposure, focus.luma > 0.4 ? 0 : 0.1)
                s.highlights = min(s.highlights, -0.3)
            }
        }
        s.contrast = (portrait ? 0.08 : 0.24) * punch
        s.pivot = focus.luma
        // Side light needs the shadow side to stay dark, so shadows aren't opened as far.
        s.shadows = sideLit ? 0.02 : (focus.low < 0.15 ? 0.3 : 0.1)
        s.warmth = creativeCast ? 0 : warmBias * (portrait ? 0.4 : 0.7)
        s.vibrance = portrait ? 0.05 : 0.15
        s.clarity = portrait ? 0.05 : 0.4
        s.texture = portrait ? 0.1 : 0.35
        if animal, !portrait {
            // Wildlife edits lift a dark animal, warm the fur, and bring the coat detail back.
            // A bison in open shade is not a black silhouette. The head and legs still have to read.
            if focus.luma < 0.16 {
                s.exposure = max(s.exposure, min(3.3, Self.stops(focus.luma, 0.46)))
            } else if focus.luma < 0.34 {
                s.exposure = max(s.exposure, min(1.2, Self.stops(max(focus.luma, 0.06), 0.34)))
            } else {
                s.exposure = max(s.exposure, 0)
            }
            s.warmth = max(s.warmth, 0.78)
            s.shadows = max(s.shadows, focus.luma < 0.34 ? 0.5 : (focus.low < 0.22 ? 0.46 : 0.16))
            // Black fur turns to mud if contrast and clarity pile onto it.
            if focus.luma < 0.34 || focus.low < 0.08 {
                s.contrast = min(s.contrast, 0.08)
                s.clarity = min(s.clarity, 0.22)
                s.texture = min(max(s.texture, 0.28), 0.34)
                s.exposure = max(s.exposure, focus.luma < 0.22 ? 0.42 : 0.18)
            } else {
                s.clarity = max(s.clarity, 0.42)
                s.texture = max(s.texture, 0.48)
            }
            s.vibrance = max(s.vibrance, 0.12)
        }
        if hazy, share(.rock) > 0.3, !animal {
            s.warmth = min(s.warmth, -0.06)
            s.clarity = max(s.clarity, 0.5)
            s.saturation = min(s.saturation, -0.04)
        }
        if kind == .person, !portrait, focus.luma < 0.42, !darkRoom, !openDay || focus.luma < 0.22 {
            // A helmeted rider stays readable and picks up the warm light of the edit.
            // A person already lit in a sunny square is not a dark rider, even when the face is too small to find.
            s.exposure = max(s.exposure, min(0.7, Self.stops(max(focus.luma, 0.12), 0.32)))
            s.warmth = max(s.warmth, forestTrail ? 0.22 : 0.85)
            s.clarity = max(s.clarity, 0.46)
            s.texture = max(s.texture, 0.4)
        }
        if forestTrail, kind == .person {
            s.exposure = max(s.exposure, min(0.85, Self.stops(max(focus.luma, 0.12), 0.42)))
            s.contrast = max(s.contrast, 0.22)
            s.clarity = max(s.clarity, 0.4)
        }
        if darkRoom, kind == .person {
            // Skin that is already lit stays the color it was shot. A strong warm lift turns it yellow and spills past the edge.
            s.exposure = min(max(s.exposure, focus.luma < 0.16 ? 0.28 : -0.02), focus.luma > 0.26 ? 0.02 : 0.1)
            s.warmth = min(s.warmth, 0.04)
            s.highlights = min(s.highlights, focus.high > 0.62 ? -0.28 : -0.08)
            s.contrast = min(max(s.contrast, 0.08), 0.14)
            s.shadows = min(s.shadows, 0.12)
            s.clarity = min(s.clarity, 0.16)
            s.texture = min(s.texture, 0.18)
            s.vibrance = min(s.vibrance, 0.04)
            s.saturation = min(s.saturation, 0)
        }
        if openDay, kind == .person {
            s.exposure = min(s.exposure, focus.luma > 0.34 ? 0.04 : 0.12)
            s.contrast = min(s.contrast, 0.1)
            s.warmth = min(s.warmth, 0.08)
            s.clarity = min(s.clarity, 0.12)
            s.texture = min(s.texture, 0.14)
            s.vibrance = min(s.vibrance, 0.06)
        }
        if indoorSport {
            // Faces that are already readable get a little separation, not a brighter wash.
            s.exposure = min(max(s.exposure, -0.02), focus.luma < 0.34 ? 0.16 : 0.04)
            s.contrast = min(max(s.contrast, 0.1), 0.16)
            s.warmth = min(s.warmth, 0.04)
            s.clarity = min(max(s.clarity, 0.08), 0.14)
            s.texture = min(max(s.texture, 0.1), 0.16)
            s.vibrance = min(s.vibrance, 0.06)
            s.highlights = min(s.highlights, focus.high > 0.62 ? -0.18 : -0.06)
        }
        if kind == .person, !portrait, focus.luma < 0.16, !darkRoom {
            // A crushed rider needs real stops. Pretending the subject is already a midtone leaves the jacket black.
            s.exposure = max(s.exposure, min(3.6, Self.stops(max(focus.luma, 0.03), nightInterior ? 0.19 : 0.24)))
            s.highlights = min(s.highlights, nightInterior ? -0.46 : -0.34)
            s.contrast = max(s.contrast, 0.46)
            s.shadows = max(s.shadows, 0.28)
            s.clarity = max(s.clarity, 0.52)
            s.texture = max(s.texture, 0.46)
            if nightInterior {
                s.warmth = min(s.warmth, 0.02)
                s.saturation = min(s.saturation, -0.14)
                s.vibrance = 0
            }
        }
        if pastelTower {
            // A strong lift and clarity on a dark steeple draws a bright rim against the sunset.
            s.exposure = min(max(s.exposure, 0.1), 0.22)
            s.shadows = max(s.shadows, 0.32)
            s.clarity = 0
            s.texture = 0
            s.contrast = min(s.contrast, 0.1)
            s.warmth = min(max(s.warmth, 0.06), 0.16)
        }
        if blueHour {
            s.exposure = max(s.exposure, min(1.15, Self.stops(max(focus.luma, 0.05), 0.3)))
            s.shadows = max(s.shadows, 0.3)
            s.clarity = min(max(s.clarity, 0.16), 0.24)
            s.warmth = min(max(s.warmth, 0.04), 0.14)
            s.contrast = min(max(s.contrast, 0.1), 0.16)
        }
        // A soft scenery mask bleeds the steeple lift into the sky. Keep that lift on the stone.
        let stone = compactBuilding().zip(luma) { mask, l in mask * (1 - ColorMath.smoothstep(0.5, 0.64, l)) }
        let subjectMask = pastelTower ? stone : subject
        add(.subject, subjectMask, s, soft: landscape && !pastelTower)

        // The lit side of the subject catches a little more light.
        let edge = subject
        let lit = each { i, p in
            let along = simd_dot((p - center) * SIMD2(aspect, 1), toward) / max(size * max(aspect, 1), 0.1)
            return edge.values[i] * ColorMath.smoothstep(-0.3, 0.6, along)
        }
        var rim = LocalTone()
        rim.exposure = sideLit ? 0.28 : 0.12
        if portrait {
            rim.exposure = sideLit ? 0.08 : 0.03
            if let face = faceInfo, face.high > 0.68 { rim.exposure = min(rim.exposure, 0.02) }
        }
        rim.warmth = sideLit ? 0.28 : 0.1
        rim.contrast = sideLit ? 0.14 : 0
        rim.clarity = sideLit && !portrait ? 0.28 : 0
        rim.texture = sideLit && !portrait ? 0.22 : 0
        if darkRoom {
            rim.exposure = min(rim.exposure, 0.04)
            rim.warmth = min(rim.warmth, 0.04)
            rim.clarity = 0
            rim.texture = 0
        }
        if openDay {
            rim.exposure = min(rim.exposure, 0.06)
            rim.warmth = min(rim.warmth, 0.08)
            rim.contrast = min(rim.contrast, 0.04)
            rim.clarity = 0
            rim.texture = 0
        }
        if indoorSport {
            rim.exposure = min(rim.exposure, 0.04)
            rim.warmth = min(rim.warmth, 0.04)
            rim.clarity = 0
            rim.texture = min(rim.texture, 0.08)
        }
        if pastelTower {
            // Side light on a steeple draws a bright rim against the sky. The lit stone can stay warm without that edge.
            rim.exposure = min(rim.exposure, 0.04)
            rim.warmth = min(rim.warmth, 0.08)
            rim.contrast = 0
            rim.clarity = 0
            rim.texture = 0
        }
        extra(.subject, pastelTower ? lit.zip(stone) { $0 * $1 } : lit, rim)

        let shadeFace = each { i, p in
            let along = simd_dot((p - center) * SIMD2(aspect, 1), toward) / max(size * max(aspect, 1), 0.1)
            return edge.values[i] * ColorMath.smoothstep(0.02, 0.4, -along)
        }
        var shadeFaceTone = LocalTone()
        // A dark animal has to stay readable. Crushing its shadow side hides the coat.
        let softShade = animal || (kind == .person && !portrait && focus.luma < 0.42) || sunset || (faceInfo?.luma ?? 1) < 0.36
        shadeFaceTone.exposure = (softShade || openDay ? -0.16 : -0.52) * direction
        shadeFaceTone.contrast = 0.08
        extra(.subject, pastelTower ? shadeFace.zip(stone) { $0 * $1 } : shadeFace, shadeFaceTone)

        let tower = compactBuilding()
        if landscape, sunset || mood == .golden, tower.share > 0.02, tower.share < 0.46,
           let box = tower.bounds, box.width < 0.5 {
            var lit = LocalTone()
            lit.exposure = pastelTower ? 0.2 : 0.22
            lit.warmth = pastelTower ? 0.18 : 0.55
            lit.highlights = pastelTower ? -0.04 : 0.1
            lit.shadows = pastelTower ? 0.34 : 0
            lit.clarity = pastelTower ? 0 : 0.18
            extra(.subject, pastelTower ? stone : tower, lit, soft: false)
        }

        if portrait {
            var faces = empty(), eyes = empty()
            for face in map.faces where subject.value(at: SIMD2(face.box.x + face.box.z / 2, face.box.y + face.box.w / 2)) > 0.3 {
                faces = faces.zip(ellipse(face.box, grow: 1.1)) { max($0, $1) }
                let r = max(face.box.z * 0.15, 1.5 / Float(width))
                for eye in face.eyes {
                    let boxEye = SIMD4(eye.x - r, eye.y - r * aspect, r * 2, r * 2 * aspect)
                    eyes = eyes.zip(ellipse(boxEye, grow: 1)) { max($0, $1) }
                }
            }
            if faces.share > 0 {
                let f = measure(faces)
                var t = LocalTone()
                // The subject lift already opened a dark face. A lit face only gives its highlights back.
                t.exposure = 0
                t.highlights = f.high > 0.64 ? -0.3 : 0
                extra(.subject, faces, t)
                if eyes.share > 0 {
                    var e = LocalTone()
                    e.exposure = f.luma < 0.4 ? 0.06 : 0
                    e.texture = f.luma < 0.45 ? 0.28 : 0.16
                    extra(.subject, eyes, e)
                }
            }
        }

        if !edit.accent.isEmpty {
            let m = painted(edit.accent)
            if m.share > 0 {
                let a = measure(m)
                var t = LocalTone()
                t.exposure = min(max((0.55 - a.luma) * 2, 0.12), 0.45)
                t.warmth = warmBias + 0.05
                t.contrast = 0.12; t.pivot = a.luma
                t.vibrance = 0.15
                t.clarity = 0.3; t.texture = 0.3
                add(.accent, m, t)
            }
        }
        if !edit.shade.isEmpty {
            let m = painted(edit.shade)
            if m.share > 0 {
                var t = LocalTone()
                t.exposure = -0.5
                t.saturation = -0.2
                t.contrast = -0.1
                add(.shade, m.blurred(feather * 2), t, soft: true)
            }
        }

        return ScenePlan(overall: overall, layers: layers, parts: parts, subject: subject, strength: edit.strength)
    }

    private static func r(_ v: Float) -> Float { (v * 100).rounded() / 100 }

    /// Stops needed to move an sRGB luma to a target. Dark fur needs more than a midtone lift.
    private static func stops(_ from: Float, _ to: Float) -> Float {
        let a = max(ColorMath.srgbToLinear(min(max(from, 0.03), 0.92)), 0.004)
        let b = max(ColorMath.srgbToLinear(to), 0.004)
        return max(0, log2f(b / a))
    }

    /// One line naming what Grade found.
    func summary(_ kind: SubjectKind) -> String {
        var found = [kind == .person ? "people" : kind == .thing ? "the subject" : "the scene"]
        if kind == .person && map.faces.count == 1 { found = ["one person"] }
        for (group, name) in [(SceneGroup.sky, "sky"), (.water, "water"), (.greenery, "greenery"), (.road, "path")] where share(group) > 0.04 {
            found.append(name)
        }
        let foundLine = "Found " + found.joined(separator: ", ")
        if let guide = guidance(kind) { return foundLine + ". " + guide }
        return foundLine
    }

    /// When the scene is hard to read, say what the person can point out.
    func guidance(_ kind: SubjectKind) -> String? {
        let top = measure(each { _, p in p.y < 0.22 ? 1 : 0 })
        let span = max(top.color.x, top.color.y, top.color.z) - min(top.color.x, top.color.y, top.color.z)
        if share(.sky) > 0.08 {
            let sky = measure(region(.sky))
            let detail = ColorMath.smoothstep(0.04, 0.25, sky.high - sky.low)
            if sky.luma > 0.9, detail < 0.35 {
                return "The sky is washed out, so Grade can only bring it down from white. Clouds that are gone can't be put back."
            }
        }
        if share(.sky) < 0.04, share(.indoor) < 0.25, top.luma > 0.72, span < 0.12 {
            return "The sky is hard to read. Tap Subject if the focus looks wrong."
        }
        if kind != .scenery, autoSubject(kind).share < 0.02 {
            return "Tap the subject if Grade picked the wrong thing."
        }
        return nil
    }
}

extension LocalTone {
    func scaled(_ k: Float) -> LocalTone {
        var t = self
        t.exposure *= k; t.contrast *= k; t.highlights *= k; t.shadows *= k; t.warmth *= k; t.tint *= k
        t.saturation = max(-1, t.saturation * k); t.vibrance *= k
        t.shadowTint *= k; t.highlightTint *= k; t.clarity *= k; t.texture *= k
        return t
    }
}

final class ScenePlanCache: @unchecked Sendable {
    static let shared = ScenePlanCache()
    private var store: [(SceneEdit, ScenePlan)] = []
    private let lock = NSLock()

    func plan(_ edit: SceneEdit) -> ScenePlan? {
        // Strength is only mixed in at render time, so dragging it reuses the plan.
        var key = edit
        key.strength = 1
        lock.lock()
        var hit = store.first(where: { $0.0 == key })?.1
        lock.unlock()
        if hit == nil {
            guard let read = SceneMapStore.shared.scene(for: key.photo) else { return nil }
            let plan = read.plan(key)
            lock.lock()
            store.insert((key, plan), at: 0)
            if store.count > 6 { store.removeLast() }
            lock.unlock()
            hit = plan
        }
        hit?.strength = edit.strength
        return hit
    }
}
