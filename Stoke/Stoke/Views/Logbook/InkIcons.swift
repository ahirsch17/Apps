import SwiftUI

/// Hand-drawn ink-line icons for the things that matter in the harbor. Drawn on a 24-unit grid.
enum InkIcon: String, CaseIterable {
    case chest, hammer, fish, shark, heart, fisher, builder, ranger
    case watch, band, intervals, longEasy, strength
    case boat, figurehead, lighthouse, creature, banner
    case plank, anchor, warning, check, lantern, villager
    case campfire, shelter, raft, lookout, nets, tower, wreck

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.midX - 12 * s
        let oy = rect.midY - 12 * s
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }
        func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGRect { CGRect(x: ox + (x - r) * s, y: oy + (y - r) * s, width: 2 * r * s, height: 2 * r * s) }
        func lines(_ points: [(CGFloat, CGFloat)], closed: Bool = false, into p: inout Path) {
            guard let first = points.first else { return }
            p.move(to: pt(first.0, first.1))
            for point in points.dropFirst() { p.addLine(to: pt(point.0, point.1)) }
            if closed { p.closeSubpath() }
        }

        var p = Path()
        switch self {
        case .chest:
            p.addRoundedRect(in: CGRect(origin: pt(3, 11), size: CGSize(width: 18 * s, height: 9.5 * s)), cornerSize: CGSize(width: 1.2 * s, height: 1.2 * s))
            p.move(to: pt(3, 11))
            p.addCurve(to: pt(21, 11), control1: pt(3, 4.2), control2: pt(21, 4.2))
            lines([(7.2, 6.4), (7.2, 20.5)], into: &p)
            lines([(16.8, 6.4), (16.8, 20.5)], into: &p)
            p.addRoundedRect(in: CGRect(origin: pt(10.4, 9.6), size: CGSize(width: 3.2 * s, height: 3.8 * s)), cornerSize: CGSize(width: 0.6 * s, height: 0.6 * s))
        case .hammer:
            lines([(4.5, 21), (13.5, 12)], into: &p)
            lines([(9.5, 8.5), (14.5, 3.5), (19.5, 8.5), (14.5, 13.5)], closed: true, into: &p)
            lines([(14.5, 3.5), (12.8, 1.8)], into: &p)
        case .fish:
            p.move(to: pt(2.5, 12))
            p.addCurve(to: pt(16, 12), control1: pt(6.5, 5.5), control2: pt(12.5, 5.5))
            p.addCurve(to: pt(2.5, 12), control1: pt(12.5, 18.5), control2: pt(6.5, 18.5))
            lines([(16, 12), (21.5, 7.5), (20, 12), (21.5, 16.5)], closed: true, into: &p)
            p.addEllipse(in: circle(6.6, 11, 0.7))
            p.move(to: pt(10, 8.4))
            p.addQuadCurve(to: pt(10, 15.6), control: pt(12, 12))
        case .shark:
            p.move(to: pt(2, 19))
            p.addQuadCurve(to: pt(7, 19), control: pt(4.5, 17.5))
            p.addCurve(to: pt(14, 4.5), control1: pt(9, 13), control2: pt(11, 7.5))
            p.addCurve(to: pt(16.5, 19), control1: pt(14.6, 11), control2: pt(15.2, 15.5))
            p.addQuadCurve(to: pt(22, 19), control: pt(19.2, 17.5))
            p.move(to: pt(4, 22))
            p.addQuadCurve(to: pt(20, 22), control: pt(12, 20.5))
        case .heart:
            p.move(to: pt(12, 20.5))
            p.addCurve(to: pt(3, 9.2), control1: pt(7, 16.8), control2: pt(3, 13.4))
            p.addCurve(to: pt(12, 7.2), control1: pt(3, 4.4), control2: pt(9.6, 3.4))
            p.addCurve(to: pt(21, 9.2), control1: pt(14.4, 3.4), control2: pt(21, 4.4))
            p.addCurve(to: pt(12, 20.5), control1: pt(21, 13.4), control2: pt(17, 16.8))
        case .fisher, .boat:
            lines([(2.5, 16), (21.5, 16), (18.5, 20.5), (5.5, 20.5)], closed: true, into: &p)
            lines([(12, 2.5), (12, 16)], into: &p)
            p.move(to: pt(12.8, 3.6))
            p.addQuadCurve(to: pt(19.5, 14), control: pt(18.8, 7))
            p.addLine(to: pt(12.8, 14))
            lines([(11.2, 6), (6, 14), (11.2, 14)], closed: true, into: &p)
        case .builder:
            lines([(2.5, 8.2), (12, 3), (21.5, 8.2)], closed: true, into: &p)
            lines([(3, 20.5), (21, 20.5)], into: &p)
            lines([(4, 18.2), (20, 18.2)], into: &p)
            for x in [6.0, 10.0, 14.0, 18.0] as [CGFloat] { lines([(x, 9.6), (x, 18.2)], into: &p) }
        case .ranger:
            lines([(12, 2), (6.5, 9.5), (17.5, 9.5)], closed: true, into: &p)
            lines([(12, 6), (4, 15), (20, 15)], closed: true, into: &p)
            lines([(12, 15), (12, 21)], into: &p)
            lines([(7.5, 21), (16.5, 21)], into: &p)
        case .watch:
            p.addRoundedRect(in: CGRect(origin: pt(6.5, 6), size: CGSize(width: 11 * s, height: 12 * s)), cornerSize: CGSize(width: 3 * s, height: 3 * s))
            lines([(8.5, 6), (9.2, 2), (14.8, 2), (15.5, 6)], into: &p)
            lines([(8.5, 18), (9.2, 22), (14.8, 22), (15.5, 18)], into: &p)
            lines([(8.8, 12.4), (10.4, 12.4), (11.4, 10), (12.8, 14.4), (13.8, 12.4), (15.2, 12.4)], into: &p)
        case .band:
            p.addEllipse(in: circle(12, 12, 1.6))
            for r in [4.6, 8.0] as [CGFloat] {
                p.addArc(center: pt(12, 12), radius: r * s, startAngle: .degrees(-40), endAngle: .degrees(40), clockwise: false)
                p.move(to: pt(12 - r * cos(.pi * 40 / 180), 12 - r * sin(.pi * 40 / 180)))
                p.addArc(center: pt(12, 12), radius: r * s, startAngle: .degrees(220), endAngle: .degrees(140), clockwise: true)
            }
        case .intervals:
            lines([(2, 13), (6.5, 13), (8.6, 6.5), (11.6, 18.5), (13.8, 9.5), (15.8, 13), (22, 13)], into: &p)
        case .longEasy:
            p.move(to: pt(4, 21))
            p.addCurve(to: pt(18, 4.5), control1: pt(22, 15.5), control2: pt(1.5, 9.5))
            lines([(18, 4.5), (18, 1.5), (21.5, 2.6), (18, 3.8)], into: &p)
        case .strength:
            p.move(to: pt(8, 10))
            p.addCurve(to: pt(16, 10), control1: pt(7.4, 3), control2: pt(16.6, 3))
            p.addEllipse(in: circle(12, 15, 6.2))
            lines([(9.5, 15), (14.5, 15)], into: &p)
        case .figurehead:
            p.move(to: pt(2.5, 13))
            p.addQuadCurve(to: pt(12, 12.5), control: pt(7, 7))
            p.addQuadCurve(to: pt(21.5, 13), control: pt(17, 7))
            p.move(to: pt(9, 18))
            p.addQuadCurve(to: pt(15, 18), control: pt(12, 15.5))
        case .campfire:
            p.move(to: pt(12, 3))
            p.addCurve(to: pt(12, 16.5), control1: pt(19, 9), control2: pt(17.5, 16.5))
            p.addCurve(to: pt(12, 3), control1: pt(6.5, 16.5), control2: pt(5, 9))
            p.move(to: pt(12, 9.5))
            p.addCurve(to: pt(12, 16.5), control1: pt(15, 12.5), control2: pt(14.5, 16.5))
            p.addCurve(to: pt(12, 9.5), control1: pt(9.5, 16.5), control2: pt(9, 12.5))
            lines([(4, 21.5), (20, 17.5)], into: &p)
            lines([(4, 17.5), (20, 21.5)], into: &p)
        case .shelter:
            lines([(2.5, 20.5), (9, 5), (21.5, 20.5)], into: &p)
            lines([(9, 5), (9, 20.5)], into: &p)
            lines([(7.5, 3.2), (10.5, 6.8)], into: &p)
            lines([(1.5, 20.5), (22.5, 20.5)], into: &p)
            lines([(12.5, 11), (14.5, 13.5), (16.5, 16)], into: &p)
        case .raft:
            for x in [4.0, 7.2, 10.4, 13.6, 16.8] as [CGFloat] {
                p.addRoundedRect(in: CGRect(origin: pt(x, 15.5), size: CGSize(width: 3 * s, height: 5.5 * s)), cornerSize: CGSize(width: 1.4 * s, height: 1.4 * s))
            }
            lines([(12, 15.5), (12, 2.5)], into: &p)
            lines([(12.8, 3.5), (19.5, 13), (12.8, 13)], closed: true, into: &p)
            lines([(2.5, 17.2), (21.5, 17.2)], into: &p)
        case .lookout:
            lines([(7, 21.5), (9.5, 9)], into: &p)
            lines([(17, 21.5), (14.5, 9)], into: &p)
            lines([(8.2, 15.5), (15.8, 15.5)], into: &p)
            lines([(6.5, 9), (17.5, 9), (17.5, 6), (6.5, 6)], closed: true, into: &p)
            lines([(15, 6), (15, 1.8), (19.5, 3), (15, 4.2)], into: &p)
        case .nets:
            p.move(to: pt(1.5, 11))
            p.addQuadCurve(to: pt(22.5, 11), control: pt(12, 17))
            for (x, y) in [(4.5, 12.4), (9, 13.6), (15, 13.6), (19.5, 12.4)] as [(CGFloat, CGFloat)] {
                p.addEllipse(in: circle(x, y, 1.5))
            }
            p.move(to: pt(2, 20))
            p.addQuadCurve(to: pt(12, 20), control: pt(7, 18))
            p.addQuadCurve(to: pt(22, 20), control: pt(17, 22))
        case .tower:
            lines([(7.5, 21.5), (8.5, 9), (15.5, 9), (16.5, 21.5)], closed: true, into: &p)
            lines([(7, 9), (7, 6.5), (17, 6.5), (17, 9)], into: &p)
            p.move(to: pt(12, 1.5))
            p.addCurve(to: pt(12, 6.5), control1: pt(15, 4), control2: pt(14.5, 6.5))
            p.addCurve(to: pt(12, 1.5), control1: pt(9.5, 6.5), control2: pt(9, 4))
            p.addRect(CGRect(origin: pt(11, 13), size: CGSize(width: 2 * s, height: 3 * s)))
        case .wreck:
            p.move(to: pt(2, 15))
            p.addQuadCurve(to: pt(15, 19), control: pt(6, 21))
            lines([(15, 19), (17, 13), (2, 15)], into: &p)
            lines([(17, 13), (19.5, 10.5)], into: &p)
            lines([(18.5, 15.5), (21, 13.5)], into: &p)
            lines([(8, 15.5), (11, 4)], into: &p)
            p.move(to: pt(1.5, 21.5))
            p.addQuadCurve(to: pt(22.5, 21.5), control: pt(12, 19.5))
        case .lighthouse:
            lines([(8.8, 21), (10, 8.5), (14, 8.5), (15.2, 21)], closed: true, into: &p)
            p.addRect(CGRect(origin: pt(9.6, 5.2), size: CGSize(width: 4.8 * s, height: 3.3 * s)))
            lines([(9, 5.2), (12, 2.2), (15, 5.2)], into: &p)
            lines([(9.6, 14.5), (14.4, 14.5)], into: &p)
            lines([(16.4, 6), (21.5, 4.4)], into: &p)
            lines([(16.4, 7.6), (21.5, 9.2)], into: &p)
            lines([(7.6, 6), (2.5, 4.4)], into: &p)
            lines([(7.6, 7.6), (2.5, 9.2)], into: &p)
        case .creature:
            p.move(to: pt(12, 21))
            p.addLine(to: pt(12, 13))
            p.addCurve(to: pt(3, 6.5), control1: pt(9.5, 9.5), control2: pt(5.5, 10.5))
            p.addCurve(to: pt(12, 10.5), control1: pt(6.5, 6.5), control2: pt(10.5, 8))
            p.addCurve(to: pt(21, 6.5), control1: pt(13.5, 8), control2: pt(17.5, 6.5))
            p.addCurve(to: pt(12, 13), control1: pt(18.5, 10.5), control2: pt(14.5, 9.5))
            p.move(to: pt(6, 21.5))
            p.addQuadCurve(to: pt(18, 21.5), control: pt(12, 19.5))
        case .banner:
            lines([(6, 2.5), (6, 21.5)], into: &p)
            lines([(6, 4), (19.5, 4), (16, 8), (19.5, 12), (6, 12)], into: &p)
        case .plank:
            p.addRoundedRect(in: CGRect(origin: pt(2.5, 8.5), size: CGSize(width: 19 * s, height: 7 * s)), cornerSize: CGSize(width: 1 * s, height: 1 * s))
            p.move(to: pt(5, 11)); p.addQuadCurve(to: pt(13, 11), control: pt(9, 10))
            p.move(to: pt(10, 13.5)); p.addQuadCurve(to: pt(19, 13.2), control: pt(14.5, 14.4))
        case .anchor:
            p.addEllipse(in: circle(12, 4.6, 1.8))
            lines([(12, 6.4), (12, 20.5)], into: &p)
            lines([(8, 9.4), (16, 9.4)], into: &p)
            p.move(to: pt(4, 14))
            p.addCurve(to: pt(12, 20.5), control1: pt(4.5, 18.2), control2: pt(8, 20.5))
            p.addCurve(to: pt(20, 14), control1: pt(16, 20.5), control2: pt(19.5, 18.2))
        case .warning:
            lines([(12, 3), (21.5, 20), (2.5, 20)], closed: true, into: &p)
            lines([(12, 9), (12, 14.2)], into: &p)
            p.addEllipse(in: circle(12, 17, 0.5))
        case .check:
            lines([(4.5, 12.5), (9.8, 17.5), (19.5, 6.5)], into: &p)
        case .lantern:
            p.move(to: pt(9.2, 5))
            p.addCurve(to: pt(14.8, 5), control1: pt(9.2, 1.4), control2: pt(14.8, 1.4))
            lines([(8, 5), (16, 5), (16, 7), (8, 7)], closed: true, into: &p)
            p.addRoundedRect(in: CGRect(origin: pt(9, 7), size: CGSize(width: 6 * s, height: 10 * s)), cornerSize: CGSize(width: 1 * s, height: 1 * s))
            lines([(7.6, 17), (16.4, 17), (16.4, 19.2), (7.6, 19.2)], closed: true, into: &p)
            p.move(to: pt(12, 9.4))
            p.addCurve(to: pt(12, 15), control1: pt(14.4, 12), control2: pt(13.6, 15))
            p.addCurve(to: pt(12, 9.4), control1: pt(10.4, 15), control2: pt(9.6, 12))
        case .villager:
            p.addEllipse(in: circle(12, 6.5, 3))
            p.move(to: pt(5.5, 21))
            p.addCurve(to: pt(18.5, 21), control1: pt(5.5, 11), control2: pt(18.5, 11))
        }
        return p
    }
}

struct InkIconShape: Shape {
    let icon: InkIcon
    func path(in rect: CGRect) -> Path { icon.path(in: rect) }
}

/// An ink-line icon at a given size. Line weight scales with size so small icons stay crisp.
struct InkIconView: View {
    let icon: InkIcon
    var size: CGFloat = 24
    var color: Color = Logbook.ink
    var weight: CGFloat = 1.6

    init(_ icon: InkIcon, size: CGFloat = 24, color: Color = Logbook.ink, weight: CGFloat = 1.6) {
        self.icon = icon
        self.size = size
        self.color = color
        self.weight = weight
    }

    var body: some View {
        InkIconShape(icon: icon)
            .stroke(color, style: StrokeStyle(lineWidth: max(1, weight * size / 24), lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

// MARK: - Chart motifs

/// A 16-point compass rose in fine linework.
struct CompassRose: Shape {
    func path(in rect: CGRect) -> Path {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        var p = Path()
        p.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
        p.addEllipse(in: CGRect(x: c.x - r * 0.9, y: c.y - r * 0.9, width: 1.8 * r, height: 1.8 * r))
        for i in 0..<64 {
            let a = Double(i) / 64 * 2 * .pi
            let inner = i % 4 == 0 ? 0.82 : 0.86
            p.move(to: CGPoint(x: c.x + cos(a) * r * 0.9, y: c.y + sin(a) * r * 0.9))
            p.addLine(to: CGPoint(x: c.x + cos(a) * r * inner, y: c.y + sin(a) * r * inner))
        }
        for i in 0..<16 {
            let a = Double(i) / 16 * 2 * .pi - .pi / 2
            let len = i % 4 == 0 ? 0.8 : (i % 2 == 0 ? 0.55 : 0.36)
            let side = a + .pi / 2
            let w = r * (i % 4 == 0 ? 0.08 : 0.05)
            p.move(to: CGPoint(x: c.x + cos(side) * w, y: c.y + sin(side) * w))
            p.addLine(to: CGPoint(x: c.x + cos(a) * r * len, y: c.y + sin(a) * r * len))
            p.addLine(to: CGPoint(x: c.x - cos(side) * w, y: c.y - sin(side) * w))
        }
        return p
    }
}

/// Wavy depth contours, like soundings on a chart.
struct DepthContours: Shape {
    var lines = 7

    func path(in rect: CGRect) -> Path {
        var p = Path()
        for i in 0..<lines {
            let y0 = rect.minY + rect.height * CGFloat(i) / CGFloat(lines)
            let amp = 8 + CGFloat(i % 3) * 5
            let phase = CGFloat(i) * 0.9
            p.move(to: CGPoint(x: rect.minX, y: y0))
            var x = rect.minX
            while x <= rect.maxX {
                x += 6
                let y = y0 + sin(x / rect.width * 2 * .pi * 1.4 + phase) * amp + sin(x / 41 + phase) * 3
                p.addLine(to: CGPoint(x: x, y: y))
            }
        }
        return p
    }
}

/// Rhumb lines fanning from a point, as on a portolan chart.
struct RhumbLines: Shape {
    var origin = UnitPoint(x: 0.85, y: 0.1)
    var count = 16

    func path(in rect: CGRect) -> Path {
        let o = CGPoint(x: rect.minX + rect.width * origin.x, y: rect.minY + rect.height * origin.y)
        let reach = hypot(rect.width, rect.height) * 1.2
        var p = Path()
        for i in 0..<count {
            let a = Double(i) / Double(count) * 2 * .pi
            p.move(to: o)
            p.addLine(to: CGPoint(x: o.x + cos(a) * reach, y: o.y + sin(a) * reach))
        }
        return p
    }
}
