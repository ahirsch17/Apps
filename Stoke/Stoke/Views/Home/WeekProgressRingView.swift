import SwiftUI

/// The week's points as a chart dial: a ticked bezel, an inked arc for points, a rope mark for where pace
/// says you'd be by now, and a seafoam bonus lap past the goal.
struct WeekProgressRingView: View {
    var actualFraction: Double
    var paceDisplayFraction: Double
    var weekPoints: Int
    var periodTarget: Int
    var lineWidth: CGFloat = 7
    var dark = false

    private var met: Bool { actualFraction >= 1 }
    private var firstLap: Double { min(max(actualFraction, 0), 1) }
    private var bonusLap: Double { min(max(actualFraction - 1, 0), 1) }

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle().fill(Logbook.paper)
                DialTicks()
                    .stroke(Logbook.ink.opacity(0.45), lineWidth: 0.8)
                    .padding(lineWidth + 4)
                Circle()
                    .stroke(Logbook.inkFaint, lineWidth: 1)
                    .padding(lineWidth / 2)
                Circle()
                    .trim(from: 0, to: firstLap)
                    .stroke(Logbook.ink, style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
                    .padding(lineWidth / 2)
                if bonusLap > 0 {
                    Circle()
                        .trim(from: 0, to: bonusLap)
                        .stroke(Logbook.seafoam, style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
                        .rotationEffect(.degrees(-90))
                        .padding(lineWidth / 2)
                }
                if paceDisplayFraction > 0, !met {
                    PaceMark()
                        .fill(Logbook.ropeDeep)
                        .frame(width: 10, height: 12)
                        .offset(y: -size / 2 + lineWidth + 10)
                        .rotationEffect(.degrees(360 * min(paceDisplayFraction, 1)))
                }
                VStack(spacing: 0) {
                    Text("\(weekPoints)")
                        .font(Logbook.display(size * 0.3))
                        .foregroundStyle(Logbook.ink)
                        .contentTransition(.numericText(value: Double(weekPoints)))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text(met ? "goal met" : "of \(periodTarget) pts")
                        .font(Logbook.text(14, .medium))
                        .foregroundStyle(met ? Logbook.seafoam : Logbook.inkSoft)
                }
                .padding(lineWidth * 3)
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
        }
        .animation(.easeOut(duration: 0.6), value: actualFraction)
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: weekPoints)
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(weekPoints) of \(periodTarget) points this week")
    }
}

private struct DialTicks: Shape {
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        var p = Path()
        for i in 0..<56 {
            let a = Double(i) / 56 * 2 * .pi
            let inner = i % 7 == 0 ? r - 8 : r - 4
            p.move(to: CGPoint(x: c.x + cos(a) * r, y: c.y + sin(a) * r))
            p.addLine(to: CGPoint(x: c.x + cos(a) * inner, y: c.y + sin(a) * inner))
        }
        return p
    }
}

/// A small pointer aimed at the dial's centre.
private struct PaceMark: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
