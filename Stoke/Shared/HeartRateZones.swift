import Foundation

/// Training intensity from Apple Watch / Health heart rate, with optional **heart-rate reserve**
/// (Karvonen-style) when resting HR is known. Zone edges are smoothed so a few BPM differences
/// don't create hard cliffs. Plateau rates are 1 / 2 / 3 / 3 pt/min (easy, tempo, brisk, very hard), fading to 0 at the ceiling.
struct HeartRateZones: Equatable {
    enum IntensityModel: Equatable {
        case heartRateReserve
        case maxHeartRatePercentEstimate
    }

    let estimatedMaxHR: Double
    let restingHeartRate: Double?
    let model: IntensityModel

    let zone2: ClosedRange<Double>
    let zone3: ClosedRange<Double>
    let zone4: ClosedRange<Double>
    /// Where a walk starts to count: heart rate clearly up from rest, before the easy zone.
    /// With a resting heart rate that's 20% of reserve. Without one, about 52% of estimated max.
    var moderateFrom: Double? = nil

    /// Clearly exercising, even if it's only a walk.
    var effortBpm: Double { moderateFrom ?? zone2.lowerBound - 8 }

    /// The heart rate a reading needs before its minutes can count as effort.
    var effortFloor: Double { moderateFrom ?? zone2.lowerBound }

    /// Display alias for settings / copy.
    var maxHR: Double { estimatedMaxHR }

    /// Above this the reading is treated as a sensor glitch, not effort, and earns nothing.
    var ceilingBpm: Double { highEffortUpperBpm }
    private var highEffortUpperBpm: Double { estimatedMaxHR * 1.10 }

    /// Age- and sex-based max HR **estimate** (Tanaka-style), used as MHR in Karvonen or as zone reference.
    private static func estimatedMaxHeartRate(age: Int, gender: UserGender) -> Double {
        switch gender {
        case .woman:
            return 206 - (0.88 * Double(age))
        case .man:
            return 208 - (0.7 * Double(age))
        }
    }

    /// Computes zone **bpm boundaries**. Uses Karvonen (HRR 60–70 / 70–80 / 80–90 / 90–110%) when
    /// resting HR is present and reserve is large enough; otherwise uses the same percentages of **estimated** max HR.
    static func compute(age: Int, gender: UserGender, restingHeartRate: Double? = nil) -> HeartRateZones {
        let maxHR = estimatedMaxHeartRate(age: age, gender: gender)

        if let rest = restingHeartRate,
           rest >= HeartRateZonePolicy.minimumRestingHR,
           rest <= HeartRateZonePolicy.maximumRestingHR,
           rest < maxHR - HeartRateZonePolicy.minimumHeartRateReserve
        {
            let reserve = maxHR - rest
            func bpm(forHRRFraction fraction: Double) -> Double {
                rest + fraction * reserve
            }
            return HeartRateZones(
                estimatedMaxHR: maxHR,
                restingHeartRate: rest,
                model: .heartRateReserve,
                zone2: bpm(forHRRFraction: 0.60)...bpm(forHRRFraction: 0.70),
                zone3: bpm(forHRRFraction: 0.70)...bpm(forHRRFraction: 0.80),
                zone4: bpm(forHRRFraction: 0.80)...bpm(forHRRFraction: 0.90),
                moderateFrom: bpm(forHRRFraction: 0.20)
            )
        }

        var estimated = HeartRateZones(
            estimatedMaxHR: maxHR,
            restingHeartRate: nil,
            model: .maxHeartRatePercentEstimate,
            zone2: (maxHR * 0.60)...(maxHR * 0.70),
            zone3: (maxHR * 0.70)...(maxHR * 0.80),
            zone4: (maxHR * 0.80)...(maxHR * 0.90)
        )
        estimated.moderateFrom = maxHR * 0.52
        return estimated
    }

    func pointsPerMinute(for bpm: Double) -> Double {
        if bpm > highEffortUpperBpm { return 0 }

        let bw = blendHalfWidthBpm()
        let z2L = zone2.lowerBound
        let z3L = zone3.lowerBound
        let z4L = zone4.lowerBound
        let z4U = zone4.upperBound
        let hiCap = highEffortUpperBpm

        // Harder minutes never pay less than easier ones: 1, 2, then 3 per minute from brisk upward.
        // Three is the top rate on purpose: it rewards intervals and hard bursts without making
        // "go as hard as you can" the best way to earn points. Readings above the ceiling are sensor
        // glitches and earn nothing.
        let r0: Double = 0
        let rEasy: Double = 1
        let rTempo: Double = 2
        let rBrisk: Double = 3
        let rHard: Double = 3
        // A walk that has raised heart rate earns a point a minute, the same as an easy minute.
        // Ten minutes then brings the day's animal and nearly finishes the first repair.
        // Tempo and brisk still pay more, so going harder keeps earning more.
        let rWarm: Double = 1

        let warmUpper = z2L - bw
        let warmLower = warmUpper - HeartRateZonePolicy.warmupBandWidthBpm

        if let moderateFrom, moderateFrom + bw < warmUpper, bpm < warmUpper {
            return max(0, smoothTransition(bpm, edge: moderateFrom, halfWidth: bw, low: r0, high: rWarm))
        }

        if bpm < warmLower {
            return r0
        }
        if bpm < warmUpper {
            let edge = (warmLower + warmUpper) / 2
            let halfWidth = (warmUpper - warmLower) / 2
            return smoothTransition(bpm, edge: edge, halfWidth: halfWidth, low: r0, high: rWarm)
        }
        if bpm < z2L + bw {
            return smoothTransition(bpm, edge: z2L, halfWidth: bw, low: rWarm, high: rEasy)
        }
        if bpm < z3L - bw {
            return rEasy
        }
        if bpm < z3L + bw {
            return smoothTransition(bpm, edge: z3L, halfWidth: bw, low: rEasy, high: rTempo)
        }
        if bpm < z4L - bw {
            return rTempo
        }
        if bpm < z4L + bw {
            return smoothTransition(bpm, edge: z4L, halfWidth: bw, low: rTempo, high: rBrisk)
        }
        if bpm < z4U - bw {
            return rBrisk
        }
        if bpm < z4U + bw {
            return smoothTransition(bpm, edge: z4U, halfWidth: bw, low: rBrisk, high: rHard)
        }
        // Fade out completely by the ceiling (no cliff): full rate until two blend-widths below it.
        if bpm < hiCap - 2 * bw {
            return rHard
        }
        return max(0, smoothTransition(bpm, edge: hiCap - bw, halfWidth: bw, low: rHard, high: r0))
    }

    /// Human-readable note for settings (zones are still estimates; not medical-grade).
    var intensityModelExplanation: String {
        switch model {
        case .heartRateReserve:
            if let rhr = restingHeartRate {
                return "Based on your resting heart rate, \(Int(rhr)), and your age."
            }
            return ""
        case .maxHeartRatePercentEstimate:
            return "Based on your age for now. They get closer once Apple Health has your resting heart rate."
        }
    }

    var zoneDescriptions: [(name: String, range: String, points: String)] {
        let bw = blendHalfWidthBpm()
        let warmUpper = zone2.lowerBound - bw
        let warmLower = warmUpper - HeartRateZonePolicy.warmupBandWidthBpm
        let warmRange = "\(Int((moderateFrom ?? warmLower).rounded(.down)))-\(Int(zone2.lowerBound))"
        let highLo = Int(zone4.upperBound)
        let highHi = Int(highEffortUpperBpm.rounded(.down))
        let veryHardRange: String
        if highHi > highLo {
            veryHardRange = "\(highLo)-\(highHi)"
        } else {
            veryHardRange = "\(highLo)+"
        }

        return [
            // Same names as the live screen.
            ("Warm", warmRange, "1 a minute"),
            ("Easy", "\(Int(zone2.lowerBound))-\(Int(zone2.upperBound))", "1 a minute"),
            ("Tempo", "\(Int(zone3.lowerBound))-\(Int(zone3.upperBound))", "2 a minute"),
            ("Brisk", "\(Int(zone4.lowerBound))-\(Int(zone4.upperBound))", "3 a minute"),
            ("Max", veryHardRange, "3 a minute"),
        ]
    }

    // MARK: - Private

    private func blendHalfWidthBpm() -> Double {
        let widths = [zone2, zone3, zone4].map { $0.upperBound - $0.lowerBound }
        guard let narrowest = widths.min(), narrowest > 0 else { return 2 }
        return min(HeartRateZonePolicy.preferredBlendHalfWidthBpm, narrowest / 3)
    }

    /// Linear ramp: `low` at `edge - halfWidth`, `high` at `edge + halfWidth`.
    private func smoothTransition(_ bpm: Double, edge: Double, halfWidth: Double, low: Double, high: Double) -> Double {
        let q = (bpm - (edge - halfWidth)) / (2 * halfWidth)
        let t = min(max(q, 0), 1)
        return low + (high - low) * t
    }
}

private enum HeartRateZonePolicy {
    /// Karvonen resting HR must look plausible (HealthKit can be empty or noisy).
    static let minimumRestingHR: Double = 38
    static let minimumHeartRateReserve: Double = 28
    static let maximumRestingHR: Double = 110
    /// ~7 bpm smoothing; shrinks if someone’s zone widths are very narrow.
    static let preferredBlendHalfWidthBpm: Double = 3.5
    /// Narrow sub-zone just below zone 2 to avoid “all or nothing” for easy movement.
    static let warmupBandWidthBpm: Double = 4.0
}
