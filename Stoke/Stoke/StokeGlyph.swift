import SwiftUI

/// Hand-drawn economy / camp marks — not SF trees or workout stick figures.
enum StokeGlyphKind {
    case wood
    case stone
    case flame
    case hammer
    case permit
    case home
    case build
    case train
    case crew
    case quest
    case loot
    case rank
    case close
}

struct StokeGlyph: View {
    let kind: StokeGlyphKind
    var size: CGFloat = 16
    var color: Color = .white

    var body: some View {
        Canvas { ctx, canvasSize in
            let s = min(canvasSize.width, canvasSize.height)
            var path = Path()
            switch kind {
            case .wood:
                // Three log ends + stacked billets
                for i in 0..<3 {
                    let y = s * (0.22 + CGFloat(i) * 0.26)
                    let w = s * (0.78 - CGFloat(i) * 0.08)
                    let r = CGRect(x: (s - w) / 2, y: y, width: w, height: s * 0.18)
                    path.addRoundedRect(in: r, cornerSize: CGSize(width: s * 0.08, height: s * 0.08))
                }
                ctx.fill(path, with: .color(color.opacity(0.95)))
                // End grain circles
                for i in 0..<3 {
                    let y = s * (0.24 + CGFloat(i) * 0.26)
                    let c = CGRect(x: s * 0.14, y: y, width: s * 0.14, height: s * 0.14)
                    ctx.stroke(Path(ellipseIn: c), with: .color(color.opacity(0.55)), lineWidth: s * 0.04)
                }

            case .stone:
                path.addEllipse(in: CGRect(x: s * 0.08, y: s * 0.38, width: s * 0.42, height: s * 0.38))
                path.addEllipse(in: CGRect(x: s * 0.38, y: s * 0.28, width: s * 0.48, height: s * 0.42))
                path.addEllipse(in: CGRect(x: s * 0.28, y: s * 0.52, width: s * 0.36, height: s * 0.3))
                ctx.fill(path, with: .color(color.opacity(0.95)))
                var facet = Path()
                facet.move(to: CGPoint(x: s * 0.45, y: s * 0.36))
                facet.addLine(to: CGPoint(x: s * 0.62, y: s * 0.48))
                ctx.stroke(facet, with: .color(Color.white.opacity(0.35)), lineWidth: s * 0.04)

            case .flame:
                path.move(to: CGPoint(x: s * 0.5, y: s * 0.08))
                path.addCurve(
                    to: CGPoint(x: s * 0.82, y: s * 0.72),
                    control1: CGPoint(x: s * 0.78, y: s * 0.28),
                    control2: CGPoint(x: s * 0.92, y: s * 0.5)
                )
                path.addCurve(
                    to: CGPoint(x: s * 0.18, y: s * 0.72),
                    control1: CGPoint(x: s * 0.7, y: s * 0.95),
                    control2: CGPoint(x: s * 0.3, y: s * 0.95)
                )
                path.addCurve(
                    to: CGPoint(x: s * 0.5, y: s * 0.08),
                    control1: CGPoint(x: s * 0.08, y: s * 0.5),
                    control2: CGPoint(x: s * 0.22, y: s * 0.28)
                )
                ctx.fill(path, with: .color(color))
                var core = Path()
                core.addEllipse(in: CGRect(x: s * 0.38, y: s * 0.48, width: s * 0.24, height: s * 0.3))
                ctx.fill(core, with: .color(Color.white.opacity(0.45)))

            case .hammer, .build:
                // Handle
                var handle = Path()
                handle.addRoundedRect(
                    in: CGRect(x: s * 0.42, y: s * 0.28, width: s * 0.16, height: s * 0.58),
                    cornerSize: CGSize(width: s * 0.06, height: s * 0.06)
                )
                ctx.fill(handle, with: .color(color.opacity(0.9)))
                // Head
                var head = Path()
                head.addRoundedRect(
                    in: CGRect(x: s * 0.18, y: s * 0.16, width: s * 0.64, height: s * 0.28),
                    cornerSize: CGSize(width: s * 0.08, height: s * 0.08)
                )
                ctx.fill(head, with: .color(color))

            case .permit:
                var scroll = Path()
                scroll.addRoundedRect(
                    in: CGRect(x: s * 0.22, y: s * 0.12, width: s * 0.56, height: s * 0.72),
                    cornerSize: CGSize(width: s * 0.06, height: s * 0.06)
                )
                ctx.fill(scroll, with: .color(color.opacity(0.95)))
                for i in 0..<3 {
                    var line = Path()
                    let y = s * (0.32 + CGFloat(i) * 0.16)
                    line.move(to: CGPoint(x: s * 0.32, y: y))
                    line.addLine(to: CGPoint(x: s * 0.68, y: y))
                    ctx.stroke(line, with: .color(Color.black.opacity(0.25)), lineWidth: s * 0.045)
                }

            case .home:
                var roof = Path()
                roof.move(to: CGPoint(x: s * 0.5, y: s * 0.12))
                roof.addLine(to: CGPoint(x: s * 0.88, y: s * 0.48))
                roof.addLine(to: CGPoint(x: s * 0.12, y: s * 0.48))
                roof.closeSubpath()
                ctx.fill(roof, with: .color(color))
                var wall = Path()
                wall.addRect(CGRect(x: s * 0.26, y: s * 0.48, width: s * 0.48, height: s * 0.36))
                ctx.fill(wall, with: .color(color.opacity(0.9)))
                var door = Path()
                door.addRect(CGRect(x: s * 0.42, y: s * 0.58, width: s * 0.16, height: s * 0.26))
                ctx.fill(door, with: .color(Color.black.opacity(0.28)))

            case .train:
                // Weight plate + upright bar (rack), reads as gym training
                var upright = Path()
                upright.addRoundedRect(
                    in: CGRect(x: s * 0.18, y: s * 0.18, width: s * 0.1, height: s * 0.64),
                    cornerSize: CGSize(width: 2, height: 2)
                )
                upright.addRoundedRect(
                    in: CGRect(x: s * 0.72, y: s * 0.18, width: s * 0.1, height: s * 0.64),
                    cornerSize: CGSize(width: 2, height: 2)
                )
                ctx.fill(upright, with: .color(color.opacity(0.9)))
                var bar = Path()
                bar.addRoundedRect(
                    in: CGRect(x: s * 0.2, y: s * 0.42, width: s * 0.6, height: s * 0.1),
                    cornerSize: CGSize(width: 2, height: 2)
                )
                ctx.fill(bar, with: .color(color))
                for x in [0.28, 0.58] as [CGFloat] {
                    var plate = Path()
                    plate.addEllipse(in: CGRect(x: s * x, y: s * 0.28, width: s * 0.16, height: s * 0.38))
                    ctx.fill(plate, with: .color(color.opacity(0.95)))
                    ctx.stroke(plate, with: .color(Color.black.opacity(0.2)), lineWidth: s * 0.03)
                }

            case .crew:
                // Three helmeted heads in a row — barracks crew, not random blobs
                for i in 0..<3 {
                    let cx = s * (0.22 + CGFloat(i) * 0.28)
                    var helmet = Path()
                    helmet.addEllipse(in: CGRect(x: cx - s * 0.12, y: s * 0.22, width: s * 0.24, height: s * 0.22))
                    ctx.fill(helmet, with: .color(color))
                    var brim = Path()
                    brim.addRoundedRect(
                        in: CGRect(x: cx - s * 0.14, y: s * 0.38, width: s * 0.28, height: s * 0.06),
                        cornerSize: CGSize(width: 2, height: 2)
                    )
                    ctx.fill(brim, with: .color(color.opacity(0.85)))
                    var face = Path()
                    face.addEllipse(in: CGRect(x: cx - s * 0.07, y: s * 0.34, width: s * 0.14, height: s * 0.12))
                    ctx.fill(face, with: .color(Color.white.opacity(0.35)))
                    var torso = Path()
                    torso.addRoundedRect(
                        in: CGRect(x: cx - s * 0.1, y: s * 0.48, width: s * 0.2, height: s * 0.32),
                        cornerSize: CGSize(width: s * 0.04, height: s * 0.04)
                    )
                    ctx.fill(torso, with: .color(color.opacity(0.8)))
                }

            case .quest:
                // Checklist tablet — not a flag
                var board = Path()
                board.addRoundedRect(
                    in: CGRect(x: s * 0.2, y: s * 0.12, width: s * 0.6, height: s * 0.76),
                    cornerSize: CGSize(width: s * 0.08, height: s * 0.08)
                )
                ctx.fill(board, with: .color(color))
                for i in 0..<3 {
                    let y = s * (0.28 + CGFloat(i) * 0.2)
                    var box = Path()
                    box.addRoundedRect(
                        in: CGRect(x: s * 0.3, y: y, width: s * 0.12, height: s * 0.12),
                        cornerSize: CGSize(width: 1.5, height: 1.5)
                    )
                    ctx.stroke(box, with: .color(Color.white.opacity(0.9)), lineWidth: s * 0.04)
                    var line = Path()
                    line.move(to: CGPoint(x: s * 0.48, y: y + s * 0.06))
                    line.addLine(to: CGPoint(x: s * 0.7, y: y + s * 0.06))
                    ctx.stroke(line, with: .color(Color.white.opacity(0.75)), lineWidth: s * 0.045)
                    if i < 2 {
                        var check = Path()
                        check.move(to: CGPoint(x: s * 0.32, y: y + s * 0.06))
                        check.addLine(to: CGPoint(x: s * 0.35, y: y + s * 0.1))
                        check.addLine(to: CGPoint(x: s * 0.4, y: y + s * 0.03))
                        ctx.stroke(check, with: .color(Color.white), style: StrokeStyle(lineWidth: s * 0.045, lineCap: .round, lineJoin: .round))
                    }
                }

            case .rank:
                // Trophy cup — distinct from quest checklist
                var cup = Path()
                cup.move(to: CGPoint(x: s * 0.28, y: s * 0.22))
                cup.addLine(to: CGPoint(x: s * 0.72, y: s * 0.22))
                cup.addCurve(
                    to: CGPoint(x: s * 0.58, y: s * 0.58),
                    control1: CGPoint(x: s * 0.78, y: s * 0.38),
                    control2: CGPoint(x: s * 0.7, y: s * 0.52)
                )
                cup.addLine(to: CGPoint(x: s * 0.42, y: s * 0.58))
                cup.addCurve(
                    to: CGPoint(x: s * 0.28, y: s * 0.22),
                    control1: CGPoint(x: s * 0.3, y: s * 0.52),
                    control2: CGPoint(x: s * 0.22, y: s * 0.38)
                )
                ctx.fill(cup, with: .color(color))
                var stem = Path()
                stem.addRoundedRect(
                    in: CGRect(x: s * 0.44, y: s * 0.56, width: s * 0.12, height: s * 0.14),
                    cornerSize: CGSize(width: 2, height: 2)
                )
                ctx.fill(stem, with: .color(color.opacity(0.9)))
                var base = Path()
                base.addRoundedRect(
                    in: CGRect(x: s * 0.3, y: s * 0.7, width: s * 0.4, height: s * 0.12),
                    cornerSize: CGSize(width: 3, height: 3)
                )
                ctx.fill(base, with: .color(color))
                // Handles
                var leftH = Path()
                leftH.addArc(
                    center: CGPoint(x: s * 0.26, y: s * 0.34),
                    radius: s * 0.1,
                    startAngle: .degrees(60),
                    endAngle: .degrees(300),
                    clockwise: true
                )
                ctx.stroke(leftH, with: .color(color), style: StrokeStyle(lineWidth: s * 0.07, lineCap: .round))
                var rightH = Path()
                rightH.addArc(
                    center: CGPoint(x: s * 0.74, y: s * 0.34),
                    radius: s * 0.1,
                    startAngle: .degrees(240),
                    endAngle: .degrees(120),
                    clockwise: true
                )
                ctx.stroke(rightH, with: .color(color), style: StrokeStyle(lineWidth: s * 0.07, lineCap: .round))

            case .loot:
                var crate = Path()
                crate.addRoundedRect(
                    in: CGRect(x: s * 0.18, y: s * 0.28, width: s * 0.64, height: s * 0.52),
                    cornerSize: CGSize(width: s * 0.06, height: s * 0.06)
                )
                ctx.fill(crate, with: .color(color))
                var band = Path()
                band.addRect(CGRect(x: s * 0.18, y: s * 0.48, width: s * 0.64, height: s * 0.1))
                ctx.fill(band, with: .color(Color.black.opacity(0.22)))
                var star = Path()
                star.addEllipse(in: CGRect(x: s * 0.4, y: s * 0.12, width: s * 0.2, height: s * 0.2))
                ctx.fill(star, with: .color(color.opacity(0.85)))

            case .close:
                var x = Path()
                x.move(to: CGPoint(x: s * 0.25, y: s * 0.25))
                x.addLine(to: CGPoint(x: s * 0.75, y: s * 0.75))
                x.move(to: CGPoint(x: s * 0.75, y: s * 0.25))
                x.addLine(to: CGPoint(x: s * 0.25, y: s * 0.75))
                ctx.stroke(x, with: .color(color), style: StrokeStyle(lineWidth: s * 0.12, lineCap: .round))
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
