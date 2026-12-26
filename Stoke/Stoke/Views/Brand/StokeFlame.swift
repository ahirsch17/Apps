import SwiftUI

/// The Stoke flame: one tall flame with a heartbeat line through it. Used on the app icon and the intro.
struct BrandFlameShape: Shape {
    /// 0 = a calm, upright flame; 1 = leaning and flickering (used to animate it).
    var flicker: Double = 0

    var animatableData: Double {
        get { flicker }
        set { flicker = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.minY + y * h) }
        let lean = flicker * 0.05
        var path = Path()
        path.move(to: p(0.50, 1.0))
        path.addCurve(to: p(0.06, 0.62), control1: p(0.24, 1.0), control2: p(0.06, 0.84))
        path.addCurve(to: p(0.22, 0.34), control1: p(0.06, 0.48), control2: p(0.14, 0.42))
        // Left tongue.
        path.addCurve(to: p(0.25, 0.12), control1: p(0.27, 0.28), control2: p(0.29, 0.20))
        path.addCurve(to: p(0.46, 0.38), control1: p(0.36, 0.18), control2: p(0.45, 0.28))
        // Main tongue: the tall one, leaning a little when it flickers.
        path.addCurve(to: p(0.62 + lean, 0.0), control1: p(0.46, 0.22), control2: p(0.54 + lean, 0.08))
        path.addCurve(to: p(0.76, 0.40), control1: p(0.71 + lean, 0.13), control2: p(0.77, 0.26))
        // Right shoulder and a small lick.
        path.addCurve(to: p(0.86, 0.32 - lean), control1: p(0.78, 0.38), control2: p(0.83, 0.34))
        path.addCurve(to: p(0.94, 0.64), control1: p(0.90, 0.42), control2: p(0.94, 0.52))
        path.addCurve(to: p(0.50, 1.0), control1: p(0.94, 0.86), control2: p(0.76, 1.0))
        path.closeSubpath()
        return path
    }
}

/// A heartbeat trace: flat, a small bump, a tall spike, a dip, flat. Drawn left to right across the rect.
struct PulseLineShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.minY + y * h) }
        var path = Path()
        path.move(to: p(0.00, 0.60))
        path.addLine(to: p(0.28, 0.60))
        path.addLine(to: p(0.36, 0.48))
        path.addLine(to: p(0.43, 0.66))
        path.addLine(to: p(0.53, 0.04))
        path.addLine(to: p(0.63, 1.00))
        path.addLine(to: p(0.71, 0.60))
        path.addLine(to: p(1.00, 0.60))
        return path
    }
}

enum StokeBrand {
    static let ember = Color(red: 1.00, green: 0.58, blue: 0.22)
    static let flameTop = Color(red: 1.00, green: 0.86, blue: 0.40)
    static let flameBottom = Color(red: 0.93, green: 0.36, blue: 0.14)
    static let core = Color(red: 1.00, green: 0.95, blue: 0.80)
}

/// The flame itself, with an inner glow. Sized by its frame; the heartbeat line is optional.
struct StokeFlame: View {
    var showsPulse = true
    var flicker: Double = 0

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                BrandFlameShape(flicker: flicker)
                    .fill(LinearGradient(colors: [StokeBrand.flameTop, StokeBrand.ember, StokeBrand.flameBottom], startPoint: .top, endPoint: .bottom))
                BrandFlameShape(flicker: flicker)
                    .fill(LinearGradient(colors: [StokeBrand.core, StokeBrand.flameTop], startPoint: .top, endPoint: .bottom))
                    .frame(width: size.width * 0.50, height: size.height * 0.52)
                    .offset(y: size.height * 0.17)
                if showsPulse {
                    PulseLineShape()
                        .stroke(Color(red: 0.24, green: 0.09, blue: 0.06),
                                style: StrokeStyle(lineWidth: size.width * 0.062, lineCap: .round, lineJoin: .round))
                        .frame(width: size.width * 0.98, height: size.height * 0.40)
                        .offset(y: size.height * 0.16)
                        .mask(BrandFlameShape(flicker: flicker).frame(width: size.width, height: size.height))
                }
            }
            .frame(width: size.width, height: size.height)
        }
    }
}

/// The app icon artwork: full-bleed (iOS rounds the corners itself).
struct StokeIconArt: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.30, green: 0.14, blue: 0.10), Color(red: 0.16, green: 0.08, blue: 0.07)],
                startPoint: .top, endPoint: .bottom
            )
            RadialGradient(
                colors: [Color(red: 0.95, green: 0.42, blue: 0.16).opacity(0.55), .clear],
                center: .init(x: 0.5, y: 0.62), startRadius: 0, endRadius: 520
            )
            StokeFlame(showsPulse: true)
                .frame(width: 660, height: 800)
                .offset(y: 14)
        }
        .frame(width: 1024, height: 1024)
    }
}
