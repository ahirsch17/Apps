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
        let minutes = sessionStart.map { max(Int(now.timeIntervalSince($0) / 60), 0) } ?? 0
        let points = sessionStart == nil ? 0 : HeartRateScoring.score(readings, zones: zones).points
        guard let bpm else {
            return LiveSessionSummary(bpm: nil, band: nil, pointsPerMinute: 0, sessionMinutes: minutes, sessionPoints: points)
        }
        return LiveSessionSummary(
            bpm: bpm,
            band: band(for: Double(bpm), zones: zones),
            pointsPerMinute: zones.pointsPerMinute(for: Double(bpm)),
            sessionMinutes: minutes,
            sessionPoints: points
        )
    }

    /// Seconds until the next whole point at the current rate, or nil when resting.
    static func secondsToNextPoint(fractionDone: Double, pointsPerMinute: Double) -> Int? {
        guard pointsPerMinute > 0.05 else { return nil }
        let remaining = max(1 - fractionDone, 0)
        return max(Int((remaining / pointsPerMinute * 60).rounded(.up)), 1)
    }
}
