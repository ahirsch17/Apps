import Foundation
import simd

/// A square of land with rounded corners.
struct LandSlab: Equatable {
    var center: SIMD2<Float> = .zero
    /// Half its width and half its depth.
    var half: SIMD2<Float>

    /// How round the corners are. It stops growing with the island, or a corner plot would hang over the beach.
    var corner: Float { min(min(half.x, half.y) * 0.28, 1.3) }

    /// 0 in the middle, 1 on the edge, more outside.
    func reach(_ p: SIMD2<Float>) -> Float {
        let q = simd_abs(p - center)
        let square = max(q.x / half.x, q.y / half.y)
        guard square > 0 else { return 0 }
        let r = corner, pin = half - r, hit = q / square
        guard hit.x > pin.x, hit.y > pin.y else { return square }
        // Out along the same line to the corner's arc.
        let a = simd_length_squared(q), b = simd_dot(q, pin), c = simd_length_squared(pin) - r * r
        return a / (b + max(b * b - a * c, 0).squareRoot())
    }

    /// Distance from the middle to the edge at an angle.
    func edge(_ angle: Float) -> Float {
        1 / LandSlab(half: half).reach([cos(angle), sin(angle)])
    }

    /// Roughly how far `p` is outside the edge. Negative inside.
    func distance(_ p: SIMD2<Float>) -> Float {
        let r = reach(p)
        return r > 0.0001 ? simd_length(p - center) * (1 - 1 / r) : -min(half.x, half.y)
    }

    func grown(_ amount: Float) -> LandSlab { LandSlab(center: center, half: half + amount) }
}

/// The land the base stands on: one flat island with a beach around it, deeper at the front where the pier is.
/// It grows outward on every side at once, a step at a time, and never changes shape.
enum HarborLand {
    /// The most the island can grow.
    static let stages = 15
    static let step: Float = 0.65
    static let grassHeight: Float = 0.2
    static let sandHeight: Float = 0.09

    /// Half the width of the grass.
    static func half(stage: Int) -> Float { 3.35 + shift(stage: stage) }
    /// How far the front shore has moved out since the first island. The pier, the camp and the boats move with it.
    static func shift(stage: Int) -> Float { step * Float(min(max(stage, 0), stages)) }

    static func grass(stage: Int) -> LandSlab { LandSlab(half: SIMD2(repeating: half(stage: stage))) }
    static func sand(stage: Int) -> LandSlab {
        let g = half(stage: stage)
        return LandSlab(center: [0, 0.4], half: [g + 0.35, g + 0.75])
    }
    /// Where the front beach meets the water.
    static func frontShore(stage: Int) -> Float { half(stage: stage) + 1.15 }

    private static func beach(_ slab: LandSlab, _ p: SIMD2<Float>) -> Float? {
        let d = slab.distance(p)
        guard d < 0 else { return nil }
        let t = min(-d / 0.3, 1)
        return max(sandHeight * t * (2 - t), 0.002)
    }

    /// Ground height, or nil over water.
    static func ground(_ x: Float, _ z: Float, stage: Int) -> Float? {
        let p = SIMD2(x, z)
        return grass(stage: stage).reach(p) < 1 ? grassHeight : beach(sand(stage: stage), p)
    }

    // MARK: Side-quest islands

    static let isletHalf: Float = 0.72
    /// Water between the main shore and a side island. A bridge crosses it.
    static let isletGap: Float = 0.5

    /// Each stands at the end of an avenue, across a short bridge.
    static func isletCenter(_ branch: HarborBranch, stage: Int) -> SIMD2<Float> {
        let out = half(stage: stage) + 0.35 + isletGap + isletHalf
        return switch branch {
        case .shipyard: [-out, 0]
        case .trainingGround: [out, 0]
        case .market: [0, -out]
        }
    }

    static func isletGround(_ x: Float, _ z: Float, center: SIMD2<Float>) -> Float? {
        let p = SIMD2(x, z)
        if LandSlab(center: center, half: [isletHalf - 0.12, isletHalf - 0.12]).reach(p) < 1 { return grassHeight }
        return beach(LandSlab(center: center, half: [isletHalf, isletHalf]), p)
    }

    // MARK: Words and water

    /// Said when the island grows to this size.
    static func growthLine(stage: Int) -> String {
        let ordinals = ["third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth"]
        guard stage > 1 else { return "The island grew: room for gardens outside the wall." }
        let ring = ordinals[min((stage - 2) / 2, ordinals.count - 1)]
        return stage % 2 == 0 ? "The island grew: a \(ring) ring of plots." : "The island grew: a wall around the \(ring) ring."
    }

    /// How far out a shark must swim at each of 72 angles to stay clear of land.
    static func sharkLane(stage: Int) -> [Float] {
        let bins = 72
        var reach = [Float](repeating: 4.6, count: bins)
        func clear(_ p: SIMD2<Float>) {
            let bin = Int((atan2(p.y, p.x) / (2 * .pi) + 1) * Float(bins)) % bins
            reach[bin] = max(reach[bin], simd_length(p))
        }
        let sand = sand(stage: stage)
        for k in 0..<180 {
            let a = Float(k) / 180 * 2 * .pi
            clear(sand.center + SIMD2(cos(a), sin(a)) * sand.edge(a))
        }
        for branch in HarborBranch.allCases {
            let c = isletCenter(branch, stage: stage)
            for x: Float in [-1, 0, 1] { for z: Float in [-1, 0, 1] { clear(c + SIMD2(x, z) * isletHalf) } }
        }
        clear([0, frontShore(stage: stage) + 1.5])
        let wide = (0..<bins).map { k in (-4...4).map { reach[(k + $0 + bins) % bins] }.max() ?? 5 }
        return (0..<bins).map { k in (-3...3).reduce(Float(0)) { $0 + wide[(k + $1 + bins) % bins] } / 7 + 0.6 }
    }
}
