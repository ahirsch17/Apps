import SwiftUI

/// The week's log, one inked circle per day; the sea-blue wash grows with that day's points.
/// Quiet days are just an empty circle (rest isn't a black mark).
struct EmberWeekView: View {
    let dates: [Date]
    let pointsByDay: [Date: Double]
    /// Optional: when set, a day that covers most of the week goal hits max flame sooner.
    var periodTarget: Int = 0
    /// Home sits on lake water — use light labels instead of ink-on-cream.
    var onWater: Bool = false

    private let calendar = Calendar.current
    private let emberSize: CGFloat = 36

    private var todayStart: Date { calendar.startOfDay(for: Date()) }

    private var litCount: Int {
        dates.filter { (pointsByDay[calendar.startOfDay(for: $0)] ?? 0) >= 0.5 }.count
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 0) {
                ForEach(Array(dates.enumerated()), id: \.offset) { _, date in
                    Text(label(for: date))
                        .font(Logbook.text(11, .semibold))
                        .tracking(0.5)
                        .foregroundStyle(dayLabelColor(for: date))
                        .frame(maxWidth: .infinity)
                }
            }

            HStack(spacing: 0) {
                ForEach(Array(dates.enumerated()), id: \.offset) { _, date in
                    ember(for: date)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        "Week days. \(litCount) with fire so far."
    }

    private func ember(for date: Date) -> some View {
        let dayStart = calendar.startOfDay(for: date)
        let points = pointsByDay[dayStart] ?? 0
        let arrived = dayStart <= todayStart
        let isToday = calendar.isDateInToday(date)
        let flame = EmberFlameScale.flameSize(points: points, periodTarget: periodTarget)

        return ZStack {
            if arrived {
                // A logged day: an inked circle, washed with sea blue in proportion to the day's points.
                Circle()
                    .strokeBorder(Logbook.ink.opacity(0.7), lineWidth: isToday ? 2 : 1)
                    .frame(width: emberSize, height: emberSize)
                if let flame {
                    Circle()
                        .fill(Logbook.sea.opacity(0.85))
                        .frame(width: flame + 4, height: flame + 4)
                        .overlay { Image(uiImage: PaperGrain.tile).resizable(resizingMode: .tile).clipShape(Circle()) }
                        .accessibilityHidden(true)
                } else if isToday {
                    // Today with no points yet: a soft pulse so you know this circle is live.
                    TodayPulseDot(size: 8)
                }
                if isToday {
                    Circle()
                        .strokeBorder(Logbook.ink.opacity(0.35), lineWidth: 0.8)
                        .frame(width: emberSize + 6, height: emberSize + 6)
                }
            } else {
                Circle()
                    .strokeBorder(Logbook.inkFaint, style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
                    .frame(width: emberSize, height: emberSize)
            }
        }
        .frame(width: emberSize, height: emberSize)
        .accessibilityLabel(accessibilityLabel(for: date, arrived: arrived, points: points))
    }

    private func dayLabelColor(for date: Date) -> Color {
        calendar.isDateInToday(date) ? Logbook.ink : Logbook.inkSoft
    }

    private func accessibilityLabel(for date: Date, arrived: Bool, points: Double) -> String {
        let day = label(for: date)
        if !arrived { return "\(day), upcoming" }
        if points >= 0.5 { return "\(day), \(Int(points.rounded())) points" }
        return "\(day), no reading yet"
    }

    private func label(for date: Date) -> String {
        let weekday = calendar.component(.weekday, from: date)
        return ["S", "M", "T", "W", "T", "F", "S"][weekday - 1]
    }
}

/// Maps a day's points to a flame size. A day near a full week goal hits the max.
enum EmberFlameScale {
    /// Points that fill the circle. Falls back here when no weekly target is passed.
    static let defaultFullBlazePoints = 50.0
    static let minFlame: CGFloat = 11
    static let maxFlame: CGFloat = 26

    static func fullBlazePoints(periodTarget: Int) -> Double {
        guard periodTarget > 0 else { return defaultFullBlazePoints }
        // A day that covers most of the week goal = max fire. Floor so small goals still have range.
        return max(Double(periodTarget) * 0.75, 30)
    }

    /// Nil when there's nothing to show (no meaningful points that day).
    static func flameSize(points: Double, periodTarget: Int = 0) -> CGFloat? {
        guard points >= 0.5 else { return nil }
        let full = fullBlazePoints(periodTarget: periodTarget)
        let t = min(max(points / full, 0), 1)
        // sqrt so a modest workout still shows a clear little flame.
        let eased = sqrt(t)
        return minFlame + (maxFlame - minFlame) * eased
    }
}

/// Tiny breathing ember in today's empty orange circle.
private struct TodayPulseDot: View {
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 15.0, paused: reduceMotion)) { context in
            let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
            let pulse = 0.5 + 0.5 * sin(t * 2.4)
            Circle()
                .fill(Logbook.sea.opacity(0.35 + 0.35 * pulse))
                .frame(width: size + 2 * pulse, height: size + 2 * pulse)
        }
    }
}
