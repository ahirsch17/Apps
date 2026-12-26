import Foundation
import simd

/// A dome of land with a ragged coastline, in its own local coordinates.
struct LandCap {
    /// A headland (positive gain) or a cove (negative) at a compass angle, in degrees.
    struct Lobe {
        let angle: Float
        let width: Float
        let gain: Float
    }

    var radius: Float
    var height: Float
    var y: Float
    var lobes: [Lobe] = []
    var seed: Float = 0
    var ripple: Float = 0.05

    /// The coast at an angle, as a multiple of `radius`.
    func coast(_ angle: Float) -> Float {
        let n = sin(3 * angle + seed) * 0.5 + sin(5 * angle + seed * 2.3) * 0.3 + sin(9 * angle + seed * 0.7) * 0.2
        var r = 1 + ripple * (n * 0.5 + 0.5)
        for lobe in lobes {
            var d = angle - lobe.angle * .pi / 180
            d = atan2(sin(d), cos(d))
            let t = d / (lobe.width * .pi / 180)
            r += lobe.gain * exp(-t * t / 2)
        }
        return r
    }

    func height(_ x: Float, _ z: Float) -> Float? {
        let r2 = x * x + z * z
        // No coast reaches past 1.6 radii, so most misses skip the trigonometry.
        guard r2 < radius * radius * 2.56 else { return nil }
        let rf = r2.squareRoot() / (radius * coast(atan2(z, x)))
        guard rf < 1 else { return nil }
        return y + height * (1 - rf * rf).squareRoot()
    }

    /// Where the dome meets the water, as a radius.
    func shore(_ angle: Float) -> Float {
        let k = -y / height
        return radius * coast(angle) * (1 - k * k).squareRoot()
    }
}

/// One piece of the island: a beach with a grass top.
struct LandMass {
    let center: SIMD2<Float>
    let sand: LandCap
    let grass: LandCap

    /// Ground height at a world position, or nil over water.
    func ground(_ x: Float, _ z: Float) -> Float? {
        let lx = x - center.x, lz = z - center.y
        let h = max(sand.height(lx, lz) ?? -1, grass.height(lx, lz) ?? -1)
        return h > 0 ? h : nil
    }
}

/// The land the harbor stands on. It starts as one ragged island and grows piece by piece: each new district
/// is joined to what's already there, so the coastline changes as the player keeps going.
enum HarborLand {
    /// The first island. Headlands and coves fall between the build slots, so every slot stays on dry grass.
    static let main: LandMass = {
        let lobes: [LandCap.Lobe] = [
            .init(angle: 132, width: 19, gain: 0.26),
            .init(angle: 86, width: 8, gain: -0.07),
            .init(angle: 48, width: 14, gain: -0.27),
            .init(angle: 12, width: 13, gain: 0.26),
            .init(angle: -43, width: 7, gain: -0.17),
            .init(angle: -64, width: 12, gain: 0.33),
            .init(angle: -97, width: 7, gain: -0.14),
            .init(angle: -166, width: 12, gain: 0.36),
        ]
        return LandMass(
            center: .zero,
            sand: LandCap(radius: 3.1, height: 0.4, y: -0.15, lobes: lobes, seed: 0.7, ripple: 0.06),
            grass: LandCap(radius: 2.7, height: 0.5, y: -0.1, lobes: lobes, seed: 2.1, ripple: 0.05)
        )
    }()

    struct District {
        let index: Int
        let name: String
        let mass: LandMass
        /// Room for homes and landmarks, nearest the village first.
        let spots: [SIMD2<Float>]
    }

    /// Water the boats need, off the pier. New land never closes it.
    static func isBoatLane(_ p: SIMD2<Float>, pad: Float = 0) -> Bool {
        p.x > -2.7 - pad && p.x < 4.1 + pad && p.y > 2.3 - pad
    }

    static let districts: [District] = {
        var plots: [(center: SIMD2<Float>, radius: Float)] = [
            ([0.7, -4.0], 1.9), ([3.75, 0.7], 1.55), ([-3.9, -0.75], 1.6), ([3.6, -3.9], 1.7), ([-4.2, -3.6], 1.7),
        ]
        // After those, land spreads outward from whatever is there, always touching it.
        while plots.count < 36 {
            var best: SIMD2<Float>?
            for plot in plots {
                for k in 0..<12 {
                    let a = Float(k) / 12 * 2 * .pi + Float(plots.count) * 0.37
                    let c = plot.center + SIMD2(cos(a), sin(a)) * 2.8
                    guard simd_length(c) > 4.2, simd_length(c) < best.map({ simd_length($0) }) ?? .infinity,
                          !isBoatLane(c, pad: 1.8), !plots.contains(where: { simd_distance($0.center, c) < 2.55 }) else { continue }
                    best = c
                }
            }
            guard let best else { break }
            plots.append((best, 1.75))
        }

        let names = ["North field", "East meadow", "West point", "Far orchard", "Windy ridge"]
        var taken = HarborLayout.landSlots + HarborLayout.landmarkSlots
        taken += [HarborLayout.lookoutSpot, HarborLayout.signalTowerSpot]
        var result: [District] = []
        for (index, plot) in plots.enumerated() {
            let seed = Float(index) * 1.37 + 0.5
            let lobes = (0..<3).map { k in
                LandCap.Lobe(angle: seed * 90 + Float(k) * 125, width: 24, gain: k == 1 ? -0.08 : 0.1)
            }
            let mass = LandMass(
                center: plot.center,
                sand: LandCap(radius: plot.radius, height: 0.4, y: -0.15, lobes: lobes, seed: seed, ripple: 0.1),
                grass: LandCap(radius: plot.radius * 0.86, height: 0.44, y: -0.1, lobes: lobes, seed: seed + 1, ripple: 0.07)
            )
            var spots: [SIMD2<Float>] = []
            let step: Float = 0.72
            for row in -4...4 {
                for column in -4...4 {
                    let local = SIMD2((Float(column) + (row % 2 == 0 ? 0 : 0.5)) * step, Float(row) * step * 0.866)
                    let turn = seed
                    let p = plot.center + SIMD2(local.x * cos(turn) - local.y * sin(turn), local.x * sin(turn) + local.y * cos(turn))
                    let l = p - plot.center
                    guard let h = mass.grass.height(l.x, l.y), h > 0.13, !isBoatLane(p),
                          !taken.contains(where: { simd_distance($0, p) < 0.62 }),
                          !HarborLayout.isletCenters.values.contains(where: { simd_distance($0, p) < HarborLayout.isletRadius + 0.3 })
                    else { continue }
                    spots.append(p)
                    taken.append(p)
                }
            }
            spots.sort { simd_length($0) < simd_length($1) }
            result.append(District(index: index, name: index < names.count ? names[index] : "Far shore \(index - names.count + 1)", mass: mass, spots: spots))
        }
        return result
    }()

    /// Every spot on new land with the district it needs, in the order they fill.
    static let spots: [(spot: SIMD2<Float>, district: Int)] = districts.flatMap { d in d.spots.map { ($0, d.index) } }

    static func masses(stage: Int) -> [LandMass] {
        [main] + districts.prefix(max(stage, 0)).map(\.mass)
    }

    /// How far out a shark must swim at each of 72 angles to stay clear of land.
    static func sharkLane(stage: Int) -> [Float] {
        let bins = 72
        var reach = [Float](repeating: 4.6, count: bins)
        for mass in masses(stage: stage) {
            for k in 0..<60 {
                let a = Float(k) / 60 * 2 * .pi
                let p = mass.center + SIMD2(cos(a), sin(a)) * mass.sand.shore(a)
                let bin = Int((atan2(p.y, p.x) / (2 * .pi) + 1) * Float(bins)) % bins
                reach[bin] = max(reach[bin], simd_length(p))
            }
        }
        let wide = (0..<bins).map { k in (-4...4).map { reach[(k + $0 + bins) % bins] }.max() ?? 5 }
        return (0..<bins).map { k in (-3...3).reduce(Float(0)) { $0 + wide[(k + $1 + bins) % bins] } / 7 + 0.6 }
    }
}
