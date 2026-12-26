import SwiftUI

/// Mini Clash-style preview of the player's real settlement (same kinds Unity shows).
struct UnityBasePreview: View {
    var buildings: [BuildingKind] = [.campfire]
    var levels: [Int] = [1]
    var liveBits: [LiveBuildBit] = []

    private struct Plot: Identifiable {
        let id: String
        let kind: BuildingKind
        let cell: SIMD2<Float>
        let accent: Color
        let roof: Color
        let tall: Bool
        let level: Int
    }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let plots = makePlots()
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.48, green: 0.60, blue: 0.40),
                                Color(red: 0.36, green: 0.48, blue: 0.32),
                            ],
                            center: .center,
                            startRadius: 4,
                            endRadius: size.width * 0.55
                        )
                    )

                RoundedRectangle(cornerRadius: size.width * 0.12, style: .continuous)
                    .fill(Color(red: 0.58, green: 0.48, blue: 0.34))
                    .frame(width: size.width * 0.72, height: size.height * 0.58)
                    .rotationEffect(.degrees(-18))
                    .offset(y: size.height * 0.02)

                Capsule()
                    .fill(Color(red: 0.50, green: 0.40, blue: 0.28).opacity(0.85))
                    .frame(width: size.width * 0.55, height: 5)
                    .rotationEffect(.degrees(-18))
                Capsule()
                    .fill(Color(red: 0.50, green: 0.40, blue: 0.28).opacity(0.85))
                    .frame(width: 5, height: size.height * 0.42)
                    .rotationEffect(.degrees(-18))

                ForEach(plots.sorted(by: depthSort)) { plot in
                    building(plot, in: size)
                        .position(isoPoint(plot.cell, in: size))
                }

                // Soft next-plot cue when player can afford to build
                if buildings.count <= 8 {
                    nextPlotGhost(in: size)
                }

                ForEach(0..<min(7, max(3, plots.count + 2)), id: \.self) { i in
                    let a = Double(i) / 7.0 * .pi * 2 + 0.2
                    let r = size.width * 0.42
                    treeMark(size: size.width * 0.05)
                        .position(
                            x: size.width * 0.5 + CGFloat(cos(a)) * r,
                            y: size.height * 0.52 + CGFloat(sin(a)) * r * 0.72
                        )
                }

                ForEach(liveBits) { bit in
                    Circle()
                        .fill(bit.kind == .plank
                              ? Color(red: 0.55, green: 0.38, blue: 0.22)
                              : Color(red: 1.0, green: 0.7, blue: 0.25))
                        .frame(width: 6, height: 6)
                        .position(
                            x: size.width * CGFloat(bit.x),
                            y: size.height * CGFloat(bit.y)
                        )
                        .opacity(0.9)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func makePlots() -> [Plot] {
        let source = buildings.isEmpty ? [.campfire] : buildings
        return source.enumerated().compactMap { index, kind in
            guard let cell = Self.cell(for: kind) else { return nil }
            let accent = Self.accent(for: kind)
            return Plot(
                id: "\(kind.rawValue)-\(index)",
                kind: kind,
                cell: cell,
                accent: accent,
                roof: Self.roof(for: kind),
                tall: kind == .campfire || kind == .farm || kind == .cabin,
                level: index < levels.count ? levels[index] : 1
            )
        }
    }

    private func depthSort(_ a: Plot, _ b: Plot) -> Bool {
        (a.cell.x + a.cell.y) < (b.cell.x + b.cell.y)
    }

    private func isoPoint(_ cell: SIMD2<Float>, in size: CGSize) -> CGPoint {
        let scale = min(size.width, size.height) * 0.085
        let x = (cell.x - cell.y) * Float(scale)
        let y = (cell.x + cell.y) * Float(scale) * 0.55
        return CGPoint(
            x: size.width * 0.5 + CGFloat(x),
            y: size.height * 0.48 + CGFloat(y)
        )
    }

    private func building(_ plot: Plot, in size: CGSize) -> some View {
        let w = size.width * (plot.tall ? 0.13 : 0.115)
        let h = size.height * (plot.tall ? 0.14 : 0.11)
        return ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(plot.accent.opacity(0.85))
                .frame(width: w * 1.15, height: w * 0.28)
                .offset(y: 2)

            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(Color(red: 0.86, green: 0.80, blue: 0.70))
                .overlay(
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(plot.accent.opacity(0.28))
                )
                .frame(width: w, height: h * 0.7)

            RoofShape()
                .fill(plot.roof)
                .frame(width: w * 1.18, height: h * (plot.tall ? 0.55 : 0.42))
                .offset(y: -h * 0.42)

            Capsule()
                .fill(plot.accent)
                .frame(width: 3, height: h * 0.55)
                .offset(x: -w * 0.42, y: -h * 0.15)

            if plot.level > 1 {
                Text("\(plot.level)")
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(3)
                    .background(Circle().fill(plot.accent))
                    .offset(x: w * 0.42, y: -h * 0.55)
            }
        }
        .shadow(color: .black.opacity(0.18), radius: 2, y: 1)
    }

    @ViewBuilder
    private func nextPlotGhost(in size: CGSize) -> some View {
        // Only show a dashed plus when the camp is still early (HQ-only reads hungry)
        if buildings.count <= 2 {
            let cell = SIMD2<Float>(2, -1)
            ZStack {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .strokeBorder(Color(red: 0.90, green: 0.45, blue: 0.22).opacity(0.85), style: StrokeStyle(lineWidth: 1.5, dash: [3, 2]))
                    .frame(width: size.width * 0.1, height: size.width * 0.1)
                Image(systemName: "plus")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(Color(red: 0.90, green: 0.45, blue: 0.22))
            }
            .position(isoPoint(cell, in: size))
        }
    }

    private func treeMark(size: CGFloat) -> some View {
        VStack(spacing: 0) {
            Circle()
                .fill(Color(red: 0.28, green: 0.48, blue: 0.26))
                .frame(width: size * 1.6, height: size * 1.6)
            Capsule()
                .fill(Color(red: 0.35, green: 0.22, blue: 0.12))
                .frame(width: size * 0.35, height: size * 0.7)
                .offset(y: -2)
        }
    }

    private static func cell(for kind: BuildingKind) -> SIMD2<Float>? {
        switch kind {
        case .campfire: return .init(0, 0)
        case .workshop: return .init(-3, -2)
        case .kitchen: return .init(3, 2)
        case .garden: return .init(3, -3)
        case .well: return .init(0, 3)
        case .farm: return .init(-3, 2)
        case .shelter, .cabin: return .init(2, -1)
        case .lodge, .cottage: return .init(-2, -3)
        }
    }

    private static func accent(for kind: BuildingKind) -> Color {
        switch kind {
        case .campfire: return Color(red: 0.90, green: 0.38, blue: 0.18)
        case .workshop: return Color(red: 0.18, green: 0.48, blue: 0.92)
        case .kitchen: return Color(red: 0.92, green: 0.52, blue: 0.12)
        case .garden: return Color(red: 0.28, green: 0.72, blue: 0.22)
        case .well: return Color(red: 0.62, green: 0.30, blue: 0.14)
        case .farm: return Color(red: 0.58, green: 0.32, blue: 0.92)
        case .shelter, .cabin: return Color(red: 0.42, green: 0.46, blue: 0.52)
        case .lodge, .cottage: return Color(red: 0.30, green: 0.58, blue: 0.32)
        }
    }

    private static func roof(for kind: BuildingKind) -> Color {
        switch kind {
        case .campfire: return Color(red: 0.72, green: 0.22, blue: 0.12)
        case .workshop: return Color(red: 0.15, green: 0.32, blue: 0.62)
        case .kitchen: return Color(red: 0.78, green: 0.40, blue: 0.10)
        case .garden: return Color(red: 0.22, green: 0.48, blue: 0.18)
        case .well: return Color(red: 0.38, green: 0.22, blue: 0.12)
        case .farm: return Color(red: 0.38, green: 0.20, blue: 0.58)
        case .shelter, .cabin: return Color(red: 0.32, green: 0.34, blue: 0.38)
        case .lodge, .cottage: return Color(red: 0.28, green: 0.42, blue: 0.24)
        }
    }
}

private struct RoofShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY * 0.72))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY * 0.72))
        p.closeSubpath()
        return p
    }
}
