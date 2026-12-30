import SwiftUI

extension Font {
    /// The tall, tight type used for titles and times.
    /// Grows with the reader's text size, less so for the ones that are already huge.
    static func race(_ size: CGFloat) -> Font {
        let grown = UIFontMetrics(forTextStyle: size > 60 ? .largeTitle : .title3).scaledValue(for: size)
        return .system(size: min(grown, size * (size > 40 ? 1.25 : 1.5)), weight: .black).width(.condensed)
    }
}

extension Color {
    static let card = Color(white: 0.11)
    static let raised = Color(white: 0.2)
}

extension StationKind {
    /// "250 m", "20 reps", "1½ lengths".
    func amount(_ value: Double) -> String {
        switch unit {
        case .meters, .kilometers: return "\(Int(value.rounded())) m"
        case .reps: return "\(Int(value.rounded()))"
        case .lengths: return Self.fraction(value)
        }
    }

    func spokenAmount(_ value: Double) -> String {
        switch unit {
        case .lengths: return value == 1 ? "1 length" : "\(Self.fraction(value)) lengths"
        case .reps: return "\(Int(value.rounded())) reps"
        default: return "\(Int(value.rounded())) m"
        }
    }

    /// The whole job: "4 × 12.5 m", "1000 m", "100 reps".
    var work: String {
        switch unit {
        case .lengths: return "4 × 12.5 m"
        default: return spokenAmount(total)
        }
    }

    private static func fraction(_ value: Double) -> String {
        let quarters = Int((value * 4).rounded())
        let part = ["", "¼", "½", "¾"][quarters % 4]
        return quarters < 4 && !part.isEmpty ? part : "\(quarters / 4)\(part)"
    }
}

/// The name, with the pace dial from the app icon as its O.
struct Wordmark: View {
    let height: CGFloat

    var body: some View {
        HStack(spacing: height * 0.22) {
            PaceMark()
                .frame(width: height, height: height)
            Text("Paceplan")
                .font(.system(size: height * 0.62, weight: .heavy))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Paceplan")
    }
}

/// The open ring and two chevrons from the app icon.
private struct PaceMark: View {
    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let line = side * 0.11
            let radius = (side - line) / 2
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            var ring = Path()
            ring.addArc(center: center, radius: radius, startAngle: .degrees(118), endAngle: .degrees(62), clockwise: false)
            context.stroke(ring, with: .color(RaceStyle.first), style: StrokeStyle(lineWidth: line, lineCap: .round))
            let chevron = side * 0.16
            for shift in [-chevron * 0.55, chevron * 0.7] {
                var mark = Path()
                mark.move(to: CGPoint(x: center.x - chevron * 0.35 + shift, y: center.y - chevron))
                mark.addLine(to: CGPoint(x: center.x + chevron * 0.45 + shift, y: center.y))
                mark.addLine(to: CGPoint(x: center.x - chevron * 0.35 + shift, y: center.y + chevron))
                context.stroke(mark, with: .color(RaceStyle.first), style: StrokeStyle(lineWidth: line * 0.85, lineCap: .round, lineJoin: .round))
            }
        }
        .accessibilityHidden(true)
    }
}

struct BigButton: View {
    let title: String
    var symbol: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
                Text(title)
            }
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(RaceStyle.first, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .foregroundStyle(.black)
        }
        .buttonStyle(.plain)
    }
}

/// Text alone is a small target, so the space around it counts too.
struct TextButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.body.weight(.semibold))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
    }
}

/// A row of choices where the picked one fills with color.
struct Choice<Value: Hashable>: View {
    let options: [(value: Value, label: String, color: Color)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 6) {
            ForEach(options, id: \.value) { option in
                let on = option.value == selection
                Button { selection = option.value } label: {
                    Text(option.label)
                        .font(.race(21))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .padding(.horizontal, 6)
                        .background(on ? option.color : .card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .foregroundStyle(on ? .black : .white)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}

/// Minus, a label, plus.
struct Nudge: View {
    let label: String
    var value: String
    var canLower = true
    var canRaise = true
    let change: (Int) -> Void

    var body: some View {
        HStack(spacing: 14) {
            Text(label).font(.body.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 4)
            button("minus", canLower) { change(-1) }
            Text(value)
                .font(.race(26)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(minWidth: 62)
                .contentTransition(.numericText())
            button("plus", canRaise) { change(1) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(value)
        .accessibilityAdjustableAction { direction in
            if direction == .increment, canRaise { change(1) }
            if direction == .decrement, canLower { change(-1) }
        }
    }

    private func button(_ symbol: String, _ enabled: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .bold))
                .frame(width: 46, height: 46)
                .background(Color.raised, in: Circle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.3)
    }
}

/// A time you drag. It stops at the fastest anyone has gone and marks what's usual for the goal.
struct TimeSlider: View {
    @Binding var seconds: Int
    let fastest: Int
    let slowest: Int
    var usual: Int?
    var step = 5

    var body: some View {
        VStack(spacing: 6) {
            Slider(
                value: Binding(
                    get: { Double(min(max(seconds, fastest), slowest)) },
                    set: { seconds = max(fastest, Int(($0 / Double(step)).rounded()) * step) }
                ),
                in: Double(fastest)...Double(slowest)
            )
            .accessibilityValue(ProgressFormatting.clock(seconds))
            if let usual, usual > fastest, usual < slowest {
                GeometryReader { geo in
                    let x = 14 + (geo.size.width - 28) * Double(usual - fastest) / Double(slowest - fastest)
                    VStack(spacing: 2) {
                        Capsule().fill(.white).frame(width: 3, height: 10)
                        Text("Usual \(ProgressFormatting.clock(usual))").fixedSize()
                    }
                    // Stays clear of the label in the corner.
                    .position(x: min(max(x, 40), geo.size.width - 40), y: 14)
                }
                .frame(height: 30)
            }
            Text("Fastest ever \(ProgressFormatting.clock(fastest))")
                .foregroundStyle(.white.opacity(0.65))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.footnote.weight(.semibold))
        .monospacedDigit()
        .sensoryFeedback(.selection, trigger: seconds)
    }
}

/// The race drawn to scale: each block is as wide as the time it takes, colored by who's working.
struct CourseStrip: View {
    let plan: RacePlan

    var body: some View {
        GeometryReader { geo in
            let gap: CGFloat = 2
            let legs = plan.legs
            let total = Double(legs.reduce(0) { $0 + $1.seconds })
            let usable = geo.size.width - gap * CGFloat(legs.count - 1)
            HStack(spacing: gap) {
                ForEach(legs) { leg in
                    Group {
                        if leg.isRun { RaceStyle.run } else { SplitBar(turns: leg.turns) }
                    }
                    .frame(width: usable * Double(leg.seconds) / total, height: leg.isRun ? 12 : 30)
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                }
            }
            .frame(height: geo.size.height)
        }
        .frame(height: 30)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(courseLabel)
    }

    private var courseLabel: String {
        plan.legs.map { leg in
            let name = leg.kind?.shortName ?? "Run"
            return "\(name) \(ProgressFormatting.clock(leg.seconds))"
        }.joined(separator: ", ")
    }
}

/// One station's work, divided into turns.
struct SplitBar: View {
    let turns: [Turn]
    var kind: StationKind?

    var body: some View {
        GeometryReader { geo in
            let total = turns.reduce(0) { $0 + $1.amount }
            // Solo sets are all one color, so they need a gap to read as sets.
            let solo = Set(turns.map(\.who)).count == 1
            HStack(spacing: 0) {
                ForEach(turns.indices, id: \.self) { i in
                    let width = geo.size.width * turns[i].amount / total
                    RaceStyle.color(for: turns[i].who)
                        .overlay {
                            if let kind, width > 34 {
                                Text(kind.amount(turns[i].amount))
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(.black)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                                    .padding(.horizontal, 2)
                            }
                        }
                        .padding(.leading, solo && i > 0 && kind != nil ? 2 : 0)
                        .frame(width: width)
                }
            }
        }
    }
}
