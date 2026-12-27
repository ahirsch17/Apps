import CoreGraphics
import Foundation
import simd

/// One tap that grades the photo, instead of a mild exposure fix.
/// On top of a look it only sets the light, so the LUT stays the color.
enum AutoTune {
    static func suggest(for image: CGImage, onTopOfLook: Bool = false) -> (LookRecipe, Effects) {
        var recipe = LookRecipe.neutral
        var effects = Effects()
        guard let pixels = GradePipeline.samplePixels(image, side: 96), !pixels.isEmpty else { return (recipe, effects) }

        let lumas = pixels.map(ColorMath.luma).sorted()
        func percentile(_ p: Float) -> Float { lumas[min(Int(p * Float(lumas.count - 1)), lumas.count - 1)] }
        let p2 = percentile(0.02), p25 = percentile(0.25), p50 = percentile(0.5), p75 = percentile(0.75), p98 = percentile(0.98)
        let spread = p98 - p2
        let night = p50 < 0.28 && p98 < 0.75
        let bright = p50 > 0.62
        let flat = spread < 0.55
        let clipped = p98 > 0.96
        let skinShare = Float(pixels.filter { ColorMath.skinWeight($0) > 0.55 }.count) / Float(pixels.count)
        let portrait = skinShare > 0.06

        let gamma = logf(0.46) / logf(min(max(p50, 0.05), 0.95))
        var brightness = -log2f(gamma) / 0.6 * 0.75
        if brightness > 0 { brightness *= 1 - ColorMath.smoothstep(0.55, 0.85, p75) }
        if night { brightness = min(brightness, 0.08) }
        recipe.brightness = rounded(min(max(brightness, -0.35), 0.4))

        let neutrals = pixels.filter {
            let hsv = ColorMath.rgbToHSV($0)
            return hsv.s < 0.18 && hsv.v > 0.2 && hsv.v < 0.95
        }
        if Float(neutrals.count) / Float(pixels.count) > 0.05 {
            let count = Float(neutrals.count)
            let warm = neutrals.reduce(Float(0)) { $0 + ($1.x - $1.z) } / count
            let green = neutrals.reduce(Float(0)) { $0 + ($1.y - ($1.x + $1.z) / 2) } / count
            recipe.warmth = rounded(min(max(-warm * 2.2, -0.22), 0.22))
            recipe.tint = rounded(min(max(green * 3, -0.15), 0.15))
        }

        effects.shadows = rounded(min(max((0.18 - p25) * 2.2, 0), night ? 0.2 : 0.4))
        effects.highlights = clipped ? 0.35 : (p98 > 0.9 ? 0.15 : 0)

        if onTopOfLook {
            recipe.contrast = rounded(flat ? 0.08 : 0.04)
            recipe.highlightRolloff = clipped ? 0.16 : 0.08
            recipe.blacks = rounded(night ? 0.08 : 0.04)
            effects.clarity = 0.12
            effects.vignette = 0.08
            return (recipe, effects)
        }

        recipe.contrast = rounded(night ? 0.24 : (flat ? 0.3 : (bright ? 0.12 : 0.18)))
        recipe.fade = rounded(night ? 0.04 : (portrait ? 0.1 : 0.07))
        recipe.highlightRolloff = rounded(clipped ? 0.36 : (bright ? 0.24 : 0.18))
        recipe.blacks = rounded(night ? 0.3 : (portrait ? 0.08 : 0.16))
        recipe.saturation = portrait ? 0.96 : 0.98
        recipe.vibrance = portrait ? 0.1 : 0.16
        if portrait { recipe.warmth = rounded(min(recipe.warmth + 0.06, 0.28)) }

        recipe.shadowHue = 198
        recipe.shadowAmount = rounded(portrait ? 0.14 : (night ? 0.28 : 0.2))
        recipe.highlightHue = 34
        recipe.highlightAmount = rounded(portrait ? 0.22 : 0.16)
        recipe.bands = [
            HueBand(center: 115, width: 55, hueShift: portrait ? -6 : -12, saturation: 0.72, lightness: 0.02),
            HueBand(center: 215, width: 55, hueShift: -14, saturation: night ? 0.9 : 1.08),
            HueBand(center: 28, width: 32, saturation: portrait ? 0.96 : 1.06, lightness: portrait ? 0.03 : 0),
        ]

        effects.clarity = portrait ? 0.14 : 0.24
        effects.vignette = rounded(night ? 0.22 : (portrait ? 0.12 : 0.16))
        effects.grain = night ? 0.12 : 0.08
        effects.glow = portrait ? 0.1 : 0
        return (recipe, effects)
    }

    private static func rounded(_ v: Float) -> Float { (v * 100).rounded() / 100 }
}

/// Something worth recoloring that Grade spotted in the photo, so people don't have to know what to tap.
struct FoundColor: Identifiable {
    let name: String
    let color: RGB
    let point: SIMD2<Float>
    let range: Float

    var id: String { name }
}

enum ColorFinder {
    private struct Bucket {
        let name: String
        let range: Float
        let minShare: Float
        var members: [(color: RGB, lab: RGB, point: SIMD2<Float>)] = []
    }

    static func find(in image: CGImage) -> [FoundColor] {
        let side = 64
        guard let pixels = GradePipeline.samplePixels(image, side: side) else { return [] }

        var buckets = [
            Bucket(name: "Skin", range: 0.35, minShare: 0.01),
            Bucket(name: "Sky", range: 0.5, minShare: 0.03),
            Bucket(name: "Water", range: 0.5, minShare: 0.03),
            Bucket(name: "Greenery", range: 0.5, minShare: 0.03),
            Bucket(name: "Golden light", range: 0.45, minShare: 0.03),
            Bucket(name: "Whites", range: 0.25, minShare: 0.02),
        ]

        for (index, c) in pixels.enumerated() {
            let point = SIMD2<Float>((Float(index % side) + 0.5) / Float(side), (Float(index / side) + 0.5) / Float(side))
            let lab = ColorMath.rgbToLab(c)
            let lch = ColorMath.labToLCh(lab)
            let skin = ColorMath.skinWeight(c)
            let entry = (color: c, lab: lab, point: point)

            // Lab hue angles: skin ~55, yellow-orange ~70, green ~130, teal ~220, sky blue ~260.
            if skin > 0.6 && lch.y > 10 && lch.y < 50 {
                buckets[0].members.append(entry)
            } else if (215...300).contains(lch.z) && lch.y > 8 && lch.x > 45 && point.y < 0.6 {
                buckets[1].members.append(entry)
            } else if (180...260).contains(lch.z) && lch.y > 10 && point.y >= 0.4 {
                buckets[2].members.append(entry)
            } else if (100...170).contains(lch.z) && lch.y > 10 {
                buckets[3].members.append(entry)
            } else if (50...95).contains(lch.z) && lch.y > 40 && lch.x > 50 {
                buckets[4].members.append(entry)
            } else if lch.y < 10 && lch.x > 82 {
                buckets[5].members.append(entry)
            }
        }

        let total = Float(pixels.count)
        return buckets.compactMap { bucket in
            guard Float(bucket.members.count) / total >= bucket.minShare else { return nil }
            let count = Float(bucket.members.count)
            let meanLab = bucket.members.reduce(RGB.zero) { $0 + $1.lab } / count
            // Use a real pixel near the average so the color shift can re-read it when the look changes.
            guard let nearest = bucket.members.min(by: {
                simd_distance_squared($0.lab, meanLab) < simd_distance_squared($1.lab, meanLab)
            }) else { return nil }
            return FoundColor(name: bucket.name, color: nearest.color, point: nearest.point, range: bucket.range)
        }
    }
}
