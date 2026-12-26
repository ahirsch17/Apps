import Foundation

/// What the live card shows, worked out from the hub's samples with the same scoring as the week.
struct LiveSessionSummary: Equatable {
    enum Band: Int, CaseIterable {
        case warm, easy, tempo, brisk, max

        var title: String {
            switch self {
            case .warm: return "Warm"
            case .easy: return "Easy"
            case .tempo: return "Tempo"
            case .brisk: return "Brisk"
            case .max: return "Max"
            }
        }
    }

    var bpm: Int?
    var band: Band?
    var pointsPerMinute: Double
    var sessionMinutes: Int
    var sessionSeconds: Int = 0
    var sessionPoints: Double

    static func band(for bpm: Double, zones: HeartRateZones) -> Band {
        if bpm < zones.zone2.lowerBound { return .warm }
        if bpm < zones.zone3.lowerBound { return .easy }
        if bpm < zones.zone4.lowerBound { return .tempo }
        if bpm <= zones.zone4.upperBound { return .brisk }
        return .max
    }

    static func make(
        bpm: Int?,
        sessionStart: Date?,
        readings: [HeartRateReading],
        zones: HeartRateZones,
        now: Date
    ) -> LiveSessionSummary {
        let seconds = sessionStart.map { max(Int(now.timeIntervalSince($0)), 0) } ?? 0
        let minutes = seconds / 60
        let points = sessionStart == nil ? 0 : HeartRateScoring.score(readings, zones: zones).points
        guard let bpm else {
            return LiveSessionSummary(bpm: nil, band: nil, pointsPerMinute: 0, sessionMinutes: minutes, sessionSeconds: seconds, sessionPoints: points)
        }
        return LiveSessionSummary(
            bpm: bpm,
            band: band(for: Double(bpm), zones: zones),
            pointsPerMinute: zones.pointsPerMinute(for: Double(bpm)),
            sessionMinutes: minutes,
            sessionSeconds: seconds,
            sessionPoints: points
        )
    }

    /// "+0.4" through the first ten points, when a tenth is what you can see moving; whole points after.
    /// Rounded down, so it never shows a point that hasn't been earned.
    static func pointsText(_ points: Double) -> String {
        guard points < 10 else { return "+\(Int(points))" }
        return "+" + String(format: "%.1f", (max(points, 0) * 10 + 1e-6).rounded(.down) / 10)
    }

    /// "4:07", or "1:04:07" past an hour.
    static func clockText(seconds: Int) -> String {
        let (h, m, s) = (seconds / 3600, seconds / 60 % 60, seconds % 60)
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }

    /// Getting up to speed: how close heart rate is to the easy zone, where a minute earns a full point.
    struct WarmUp: Equatable {
        /// 0...1, from resting to the edge of the easy zone.
        var fraction: Double
        var bpmToGo: Int
    }

    /// Nil once heart rate reaches the easy zone.
    static func warmUp(bpm: Double, zones: HeartRateZones) -> WarmUp? {
        let target = zones.zone2.lowerBound
        guard bpm < target else { return nil }
        let resting = min(zones.restingHeartRate ?? 65, target - 20)
        return WarmUp(
            fraction: min(max((bpm - resting) / (target - resting), 0.03), 0.99),
            bpmToGo: max(Int((target - bpm).rounded(.up)), 1)
        )
    }

    /// Seconds until the next whole point at the current rate, or nil when resting.
    static func secondsToNextPoint(fractionDone: Double, pointsPerMinute: Double) -> Int? {
        guard pointsPerMinute > 0.05 else { return nil }
        let remaining = max(1 - fractionDone, 0)
        return max(Int((remaining / pointsPerMinute * 60).rounded(.up)), 1)
    }
}
