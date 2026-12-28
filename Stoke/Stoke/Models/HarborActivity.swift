import Foundation

/// What a day (or a week) of heart rate and workouts was made of, as far as chests and side quests care.
/// Built only from heart-rate zones and recorded workouts. Steps never count here.
struct HarborActivity: Codable, Equatable {
    /// Minutes at easy effort or harder (zone 2 up to the sensor ceiling).
    var zoneMinutes: Double = 0
    /// Sessions with at least three hard bursts separated by recoveries.
    var intervalSessions: Int = 0
    /// Sessions with 45+ minutes at easy or tempo effort.
    var longEasySessions: Int = 0
    /// Recorded strength workouts of 10 minutes or more.
    var strengthSessions: Int = 0

    var isEmpty: Bool { self == HarborActivity() }

    /// Two readings of the same day: Health only ever gains samples, so the larger of each count is the truth.
    func merged(with other: HarborActivity) -> HarborActivity {
        HarborActivity(
            zoneMinutes: max(zoneMinutes, other.zoneMinutes),
            intervalSessions: max(intervalSessions, other.intervalSessions),
            longEasySessions: max(longEasySessions, other.longEasySessions),
            strengthSessions: max(strengthSessions, other.strengthSessions)
        )
    }

    /// This activity without `other`, for showing what one session added.
    func less(_ other: HarborActivity) -> HarborActivity {
        HarborActivity(
            zoneMinutes: max(zoneMinutes - other.zoneMinutes, 0),
            intervalSessions: max(intervalSessions - other.intervalSessions, 0),
            longEasySessions: max(longEasySessions - other.longEasySessions, 0),
            strengthSessions: max(strengthSessions - other.strengthSessions, 0)
        )
    }

    static func + (lhs: HarborActivity, rhs: HarborActivity) -> HarborActivity {
        HarborActivity(
            zoneMinutes: lhs.zoneMinutes + rhs.zoneMinutes,
            intervalSessions: lhs.intervalSessions + rhs.intervalSessions,
            longEasySessions: lhs.longEasySessions + rhs.longEasySessions,
            strengthSessions: lhs.strengthSessions + rhs.strengthSessions
        )
    }
}

extension HarborActivity {
    /// Anything missing reads as nothing, so a field added in a later version never makes the saved ledger unreadable.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        zoneMinutes = try c.decodeIfPresent(Double.self, forKey: .zoneMinutes) ?? 0
        intervalSessions = try c.decodeIfPresent(Int.self, forKey: .intervalSessions) ?? 0
        longEasySessions = try c.decodeIfPresent(Int.self, forKey: .longEasySessions) ?? 0
        strengthSessions = try c.decodeIfPresent(Int.self, forKey: .strengthSessions) ?? 0
    }

    /// A gap longer than this between samples ends a session.
    static let sessionGapMinutes = 5.0
    static let longEasyMinutes = 45.0
    static let burstsForIntervals = 3
    /// A burst needs this long at brisk effort or harder, and a recovery this long below tempo before the next one counts.
    static let burstMinutes = 0.75
    static let recoveryMinutes = 0.75

    static func detect(
        readings: [HeartRateReading],
        strength: [StrengthSession],
        zones: HeartRateZones,
        window: Range<Date>
    ) -> HarborActivity {
        let samples = HeartRateScoring.dedupe(readings)
            .filter { $0.start >= window.lowerBound && $0.start < window.upperBound }
        var activity = HarborActivity()

        var sessionStart = 0
        for index in samples.indices {
            let duration = HeartRateScoring.minutes(forSampleAt: index, in: samples, zones: zones)
            let bpm = samples[index].bpm
            if bpm >= zones.zone2.lowerBound, bpm <= zones.ceilingBpm { activity.zoneMinutes += duration }

            let isLast = index == samples.count - 1
            let gap = isLast ? .infinity : samples[index + 1].start.timeIntervalSince(samples[index].start) / 60
            if gap > sessionGapMinutes {
                let session = Array(samples[sessionStart...index])
                if easyMinutes(in: session, zones: zones) >= longEasyMinutes { activity.longEasySessions += 1 }
                if bursts(in: session, zones: zones) >= burstsForIntervals { activity.intervalSessions += 1 }
                sessionStart = index + 1
            }
        }

        activity.strengthSessions = StrengthCredit.merged(strength, within: window)
            .filter { $0.end.timeIntervalSince($0.start) / 60 >= StrengthCredit.minimumMinutes }
            .count
        return activity
    }

    private static func easyMinutes(in session: [HeartRateReading], zones: HeartRateZones) -> Double {
        session.indices.reduce(0) { total, index in
            let bpm = session[index].bpm
            guard bpm >= zones.zone2.lowerBound, bpm < zones.zone4.lowerBound else { return total }
            return total + HeartRateScoring.minutes(forSampleAt: index, in: session)
        }
    }

    private static func bursts(in session: [HeartRateReading], zones: HeartRateZones) -> Int {
        var count = 0
        var hardRun = 0.0
        var easyRun = 0.0
        var recovered = true
        for index in session.indices {
            let bpm = session[index].bpm
            let duration = HeartRateScoring.minutes(forSampleAt: index, in: session)
            if bpm >= zones.zone4.lowerBound, bpm <= zones.ceilingBpm {
                easyRun = 0
                hardRun += duration
                if recovered, hardRun >= burstMinutes {
                    count += 1
                    recovered = false
                }
            } else {
                hardRun = 0
                if bpm < zones.zone3.lowerBound {
                    easyRun += duration
                    if easyRun >= recoveryMinutes { recovered = true }
                }
            }
        }
        return count
    }
}

/// Small, fast, deterministic random numbers for chests. The same seed string always rolls the same values,
/// on every device and every launch, so a chest's contents never depend on when it was opened.
struct HarborRandom {
    private var state: UInt64

    init(seed: String) {
        // FNV-1a over the UTF-8 bytes: stable across launches, unlike Swift's per-process `Hasher`.
        var hash: UInt64 = 0xCBF2_9CE4_8422_2325
        for byte in seed.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        state = hash
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Uniform in 0..<1.
    mutating func unit() -> Double {
        Double(next() >> 11) / Double(1 << 53)
    }

    mutating func pick(below count: Int) -> Int {
        guard count > 0 else { return 0 }
        return Int(next() % UInt64(count))
    }
}
