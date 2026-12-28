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
            let duration = minutes(forSampleAt: index, in: samples, zones: zones)
            totalPoints += points(forSampleAt: index, in: samples, zones: zones)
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

    /// Some bands only save a reading every ten minutes or so. When two in a row are both at effort, the time between
    /// them was too, so it all counts, at the lower of the two rates. One stray reading still can't claim it.
    static let longestBridgeMinutes = 15.0

    /// Like `minutes(forSampleAt:in:)`, plus the time up to the next reading when both are at effort.
    static func minutes(forSampleAt index: Int, in samples: [HeartRateReading], zones: HeartRateZones) -> Double {
        minutes(forSampleAt: index, in: samples) + bridgedMinutes(after: index, in: samples, zones: zones)
    }

    private static func bridgedMinutes(after index: Int, in samples: [HeartRateReading], zones: HeartRateZones) -> Double {
        guard index + 1 < samples.count else { return 0 }
        let gap = samples[index + 1].start.timeIntervalSince(samples[index].start) / 60
        guard gap > maxSampleMinutes, gap <= longestBridgeMinutes else { return 0 }
        let effort = zones.effortFloor...max(zones.ceilingBpm, zones.effortFloor)
        guard effort.contains(samples[index].bpm), effort.contains(samples[index + 1].bpm) else { return 0 }
        return gap - maxSampleMinutes
    }

    /// What sample `index` earned. Below the easy zone a lone reading speaks for one minute at most: away from a
    /// workout the Watch only looks every few minutes, and one flight of stairs shouldn't score like a five-minute walk.
    /// When the next reading is still up, the walk kept going, so the time between them counts.
    static func points(forSampleAt index: Int, in samples: [HeartRateReading], zones: HeartRateZones) -> Double {
        let bpm = samples[index].bpm, duration = minutes(forSampleAt: index, in: samples)
        let own = zones.pointsPerMinute(for: bpm) * countedMinutes(forSampleAt: index, in: samples, zones: zones, duration: duration)
        let bridged = bridgedMinutes(after: index, in: samples, zones: zones)
        guard bridged > 0 else { return own }
        return own + bridged * zones.pointsPerMinute(for: min(bpm, samples[index + 1].bpm))
    }

    private static func countedMinutes(forSampleAt index: Int, in samples: [HeartRateReading], zones: HeartRateZones, duration: Double) -> Double {
        let bpm = samples[index].bpm
        if bpm >= zones.zone2.lowerBound { return duration }
        let nextStillUp = index + 1 < samples.count && samples[index + 1].bpm >= zones.effortFloor
        return nextStillUp && bpm >= zones.effortFloor ? duration : min(duration, 1)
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
