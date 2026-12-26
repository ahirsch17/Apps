import Foundation

/// One heart-rate sample as Apple Health reports it.
struct HeartRateReading: Equatable {
    let bpm: Double
    let start: Date
    let end: Date
}

/// The points math, in one pure place so the iPhone, the Watch and the tests score samples identically.
enum HeartRateScoring {
    /// A sample counts for at most this long, so one stray reading can't claim an hour of effort.
    static let maxSampleMinutes = 5.0
    /// Apple Watch + Garmin/Whoop can both land in Health for the same second. Collapse near-duplicates
    /// so live multi-device sync never stretches the same minute twice.
    static let duplicateWindow: TimeInterval = 2.0

    static func score(
        _ readings: [HeartRateReading],
        zones: HeartRateZones
    ) -> (points: Double, sampleCount: Int, zoneMinutes: [String: Double]) {
        let samples = dedupe(readings)

        var totalPoints: Double = 0
        var z2: Double = 0
        var z3: Double = 0
        var z4: Double = 0
        var z5: Double = 0

        for index in samples.indices {
            let sample = samples[index]
            let duration = minutes(forSampleAt: index, in: samples)
            totalPoints += zones.pointsPerMinute(for: sample.bpm) * duration
            if zones.zone2.contains(sample.bpm) { z2 += duration }
            else if zones.zone3.contains(sample.bpm) { z3 += duration }
            else if zones.zone4.contains(sample.bpm) { z4 += duration }
            else if sample.bpm > zones.zone4.upperBound, sample.bpm <= zones.ceilingBpm { z5 += duration }
        }

        return (totalPoints, samples.count, ["zone2": z2, "zone3": z3, "zone4": z4, "zone5": z5])
    }

    /// Keeps one reading per ~2s window. Keeps the earliest start (so duration isn't shortened),
    /// the later end, and the higher bpm. Live multi-device sync then matches a single-watch clock.
    static func dedupe(_ readings: [HeartRateReading]) -> [HeartRateReading] {
        let inOrder = zip(readings, readings.dropFirst()).allSatisfy { $0.start <= $1.start }
        let sorted = inOrder ? readings : readings.sorted { $0.start < $1.start }
        var result: [HeartRateReading] = []
        result.reserveCapacity(sorted.count)
        for sample in sorted {
            if let last = result.last, sample.start.timeIntervalSince(last.start) < duplicateWindow {
                result[result.count - 1] = HeartRateReading(
                    bpm: max(last.bpm, sample.bpm),
                    start: last.start,
                    end: max(last.end, sample.end)
                )
            } else {
                result.append(sample)
            }
        }
        return result
    }

    /// How long sample `index` counts for: until the next sample, capped. `samples` must be sorted by start.
    static func minutes(forSampleAt index: Int, in samples: [HeartRateReading]) -> Double {
        let sample = samples[index]
        let nextStart = index + 1 < samples.count ? samples[index + 1].start : sample.end
        return min(nextStart.timeIntervalSince(sample.start) / 60.0, maxSampleMinutes)
    }

    static func median(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        let sorted = values.sorted()
        let mid = sorted.count / 2
        if sorted.count.isMultiple(of: 2) {
            return (sorted[mid - 1] + sorted[mid]) / 2
        }
        return sorted[mid]
    }
}
