import SwiftUI
import UIKit

// MARK: - The room

/// Wall colors for the paint choices.
private enum RoomColors {
    static func wall(_ id: String) -> Color {
        switch id {
        case "sage": return Color(red: 0.76, green: 0.84, blue: 0.72)
        case "terracotta": return Color(red: 0.89, green: 0.66, blue: 0.55)
        case "sea": return Color(red: 0.66, green: 0.82, blue: 0.85)
        case "butter": return Color(red: 0.96, green: 0.87, blue: 0.62)
        default: return Color(red: 0.94, green: 0.89, blue: 0.82)
        }
    }

    static func swatch(_ id: String) -> Color { wall(id) }

    static func floor(_ tier: HomeTier) -> Color {
        switch tier {
        case .rentedRoom: return Color(red: 0.72, green: 0.64, blue: 0.55)
        case .studio: return Color(red: 0.79, green: 0.61, blue: 0.42)
        case .flat: return Color(red: 0.82, green: 0.63, blue: 0.42)
        case .seasideHouse: return Color(red: 0.90, green: 0.79, blue: 0.62)
        }
    }
}

/// Draws the room with plain rectangles, so every upgrade you buy shows up in it.
private struct RoomPainter {
    let life: LifeState
    let k: CGFloat

    private func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
        CGRect(x: x * k, y: y * k, width: w * k, height: h * k)
    }

    private func box(_ ctx: inout GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, r: CGFloat = 0, _ c: Color) {
        ctx.fill(Path(roundedRect: rect(x, y, w, h), cornerRadius: r * k), with: .color(c))
    }

    private func oval(_ ctx: inout GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ c: Color) {
        ctx.fill(Path(ellipseIn: rect(x, y, w, h)), with: .color(c))
    }

    private func gradient(_ ctx: inout GraphicsContext, _ r: CGRect, _ colors: [Color], radius: CGFloat = 0) {
        ctx.fill(
            Path(roundedRect: r, cornerRadius: radius * k),
            with: .linearGradient(Gradient(colors: colors), startPoint: CGPoint(x: r.midX, y: r.minY), endPoint: CGPoint(x: r.midX, y: r.maxY))
        )
    }

    private let wood = Color(red: 0.55, green: 0.38, blue: 0.26)
    private let woodDark = Color(red: 0.40, green: 0.27, blue: 0.19)
    private let cream = Color(red: 0.98, green: 0.95, blue: 0.88)

    func draw(_ ctx: inout GraphicsContext) {
        let tier = life.homeTier
        let wall = RoomColors.wall(life.activePaint)

        // wall and shading
        box(&ctx, 0, 0, 420, 196, wall)
        gradient(&ctx, rect(0, 0, 420, 70), [Color.black.opacity(0.1), .clear])
        box(&ctx, 0, 188, 420, 10, Color.black.opacity(0.12))

        // floor
        let floor = RoomColors.floor(tier)
        gradient(&ctx, rect(0, 196, 420, 70), [floor, floor.opacity(0.82)])
        for i in 0..<9 {
            box(&ctx, 0, 196 + CGFloat(i) * 8.5, 420, 1, Color.black.opacity(0.07))
        }

        window(&ctx, tier)
        ceilingLight(&ctx, tier)

        // rug
        if life.owns("rug") {
            oval(&ctx, 92, 214, 250, 36, Color(red: 0.77, green: 0.36, blue: 0.32))
            oval(&ctx, 104, 218, 226, 28, Color(red: 0.93, green: 0.78, blue: 0.55))
            oval(&ctx, 124, 222, 186, 20, Color(red: 0.77, green: 0.36, blue: 0.32).opacity(0.85))
        }

        art(&ctx)
        radio(&ctx)
        bed(&ctx)
        kettle(&ctx)
        sofa(&ctx)
        plants(&ctx)
        shelf(&ctx)
        desk(&ctx)
    }

    private func window(_ ctx: inout GraphicsContext, _ tier: HomeTier) {
        let r = rect(178, 26, 82, 86)
        // frame
        box(&ctx, 174, 22, 90, 94, r: 4, wood)
        // sky
        let sky: [Color] = tier == .seasideHouse
            ? [Color(red: 0.55, green: 0.80, blue: 0.95), Color(red: 0.86, green: 0.94, blue: 0.98)]
            : [Color(red: 0.62, green: 0.82, blue: 0.93), Color(red: 0.93, green: 0.95, blue: 0.9)]
        gradient(&ctx, r, sky, radius: 2)
        switch tier {
        case .rentedRoom:
            // a brick wall across the way
            box(&ctx, 178, 70, 82, 42, Color(red: 0.72, green: 0.45, blue: 0.38))
            for row in 0..<4 {
                box(&ctx, 178, 70 + CGFloat(row) * 10.5, 82, 1, Color.white.opacity(0.25))
            }
        case .studio:
            oval(&ctx, 170, 74, 70, 60, Color(red: 0.62, green: 0.76, blue: 0.55))
            oval(&ctx, 218, 82, 70, 60, Color(red: 0.50, green: 0.68, blue: 0.50))
        case .flat:
            oval(&ctx, 166, 72, 80, 64, Color(red: 0.55, green: 0.72, blue: 0.55))
            oval(&ctx, 216, 80, 74, 60, Color(red: 0.45, green: 0.64, blue: 0.46))
            oval(&ctx, 232, 34, 18, 18, Color(red: 1.0, green: 0.92, blue: 0.6))
        case .seasideHouse:
            oval(&ctx, 232, 34, 20, 20, Color(red: 1.0, green: 0.93, blue: 0.62))
            gradient(&ctx, rect(178, 74, 82, 38), [Color(red: 0.35, green: 0.68, blue: 0.82), Color(red: 0.24, green: 0.52, blue: 0.72)])
            box(&ctx, 190, 84, 26, 1.5, Color.white.opacity(0.7))
            box(&ctx, 226, 92, 22, 1.5, Color.white.opacity(0.6))
        }
        // mullions and sill
        box(&ctx, 217, 26, 3.5, 86, wood)
        box(&ctx, 178, 66, 82, 3.5, wood)
        box(&ctx, 168, 112, 102, 6, r: 2, woodDark)
        if life.owns("garden") {
            box(&ctx, 176, 100, 86, 14, r: 2, Color(red: 0.62, green: 0.40, blue: 0.30))
            let blooms: [(CGFloat, Color)] = [
                (182, Color(red: 0.95, green: 0.55, blue: 0.55)), (194, Color(red: 0.98, green: 0.82, blue: 0.4)),
                (206, Color(red: 0.95, green: 0.55, blue: 0.55)), (222, Color(red: 0.98, green: 0.82, blue: 0.4)),
                (236, Color(red: 0.95, green: 0.55, blue: 0.55)), (250, Color(red: 0.98, green: 0.82, blue: 0.4))
            ]
            for (x, c) in blooms {
                oval(&ctx, x - 4, 90, 12, 12, Color(red: 0.36, green: 0.62, blue: 0.40))
                oval(&ctx, x - 1, 88, 7, 7, c)
            }
        }
    }

    private func ceilingLight(_ ctx: inout GraphicsContext, _ tier: HomeTier) {
        box(&ctx, 339, 0, 1.5, 16, Color.black.opacity(0.4))
        if !life.behindOnRent {
            oval(&ctx, 318, 6, 44, 44, Color(red: 1.0, green: 0.92, blue: 0.62).opacity(0.18))
        }
        if tier == .rentedRoom && !life.owns("bulb") {
            oval(&ctx, 333, 14, 13, 13, Color(red: 1.0, green: 0.95, blue: 0.7))
        } else {
            var shade = Path()
            shade.move(to: CGPoint(x: 330 * k, y: 28 * k))
            shade.addLine(to: CGPoint(x: 349 * k, y: 28 * k))
            shade.addLine(to: CGPoint(x: 345 * k, y: 14 * k))
            shade.addLine(to: CGPoint(x: 334 * k, y: 14 * k))
            shade.closeSubpath()
            ctx.fill(shade, with: .color(Color(red: 0.93, green: 0.70, blue: 0.40)))
            oval(&ctx, 335, 26, 9, 6, Color(red: 1.0, green: 0.95, blue: 0.7))
        }
    }

    private func art(_ ctx: inout GraphicsContext) {
        if life.owns("art") {
            box(&ctx, 22, 40, 56, 48, r: 2, wood)
            gradient(&ctx, rect(26, 44, 48, 40), [Color(red: 0.99, green: 0.86, blue: 0.62), Color(red: 0.95, green: 0.62, blue: 0.50)])
            oval(&ctx, 50, 52, 14, 14, Color(red: 1.0, green: 0.96, blue: 0.8))
            oval(&ctx, 22, 68, 56, 30, Color(red: 0.34, green: 0.55, blue: 0.56))
            box(&ctx, 22, 84, 56, 8, Color(red: 0.34, green: 0.55, blue: 0.56))
        } else {
            // a faded patch where a picture could go
            box(&ctx, 26, 48, 48, 38, r: 2, Color.black.opacity(0.05))
        }
    }

    private func radio(_ ctx: inout GraphicsContext) {
        guard life.owns("radio") else { return }
        box(&ctx, 108, 62, 54, 28, r: 5, Color(red: 0.78, green: 0.47, blue: 0.30))
        box(&ctx, 108, 62, 54, 4, r: 2, Color.white.opacity(0.15))
        oval(&ctx, 116, 70, 16, 16, Color(red: 0.32, green: 0.20, blue: 0.14))
        box(&ctx, 138, 70, 18, 3, Color(red: 0.98, green: 0.88, blue: 0.6))
        oval(&ctx, 142, 77, 6, 6, Color(red: 0.98, green: 0.88, blue: 0.6))
        // a note floating off it
        oval(&ctx, 168, 52, 5, 4, Color.black.opacity(0.35))
        box(&ctx, 172, 40, 1.5, 13, Color.black.opacity(0.35))
    }

    private func bed(_ ctx: inout GraphicsContext) {
        let proper = life.owns("bed")
        // legs
        box(&ctx, 14, 190, 5, 18, woodDark)
        box(&ctx, 112, 190, 5, 18, woodDark)
        // headboard
        box(&ctx, 10, proper ? 118 : 146, 10, proper ? 74 : 46, r: 4, wood)
        // mattress
        box(&ctx, 16, 166, 106, 26, r: 8, cream)
        if proper {
            box(&ctx, 22, 154, 34, 16, r: 8, Color.white)
            box(&ctx, 52, 170, 70, 24, r: 8, Color(red: 0.24, green: 0.58, blue: 0.62))
            box(&ctx, 52, 176, 70, 4, Color.white.opacity(0.35))
            box(&ctx, 52, 186, 70, 3, Color.black.opacity(0.1))
        } else {
            box(&ctx, 56, 172, 66, 20, r: 6, Color(red: 0.62, green: 0.64, blue: 0.66))
            box(&ctx, 22, 160, 24, 10, r: 5, Color(red: 0.88, green: 0.86, blue: 0.82))
        }
    }

    private func kettle(_ ctx: inout GraphicsContext) {
        guard life.owns("kettle") else { return }
        // little table
        box(&ctx, 124, 168, 44, 5, r: 2, wood)
        box(&ctx, 128, 173, 4, 34, woodDark)
        box(&ctx, 160, 173, 4, 34, woodDark)
        // kettle and cup
        oval(&ctx, 130, 148, 22, 22, Color(red: 0.88, green: 0.88, blue: 0.9))
        box(&ctx, 150, 154, 10, 3, Color(red: 0.88, green: 0.88, blue: 0.9))
        box(&ctx, 136, 143, 10, 6, r: 3, Color(red: 0.4, green: 0.4, blue: 0.45))
        box(&ctx, 154, 158, 10, 10, r: 2, Color.white)
        box(&ctx, 154, 158, 10, 3, Color(red: 0.92, green: 0.45, blue: 0.42))
        // steam
        for i in 0..<2 {
            box(&ctx, 134 + CGFloat(i) * 7, 130, 2, 12, r: 1, Color.white.opacity(0.5))
        }
    }

    private func sofa(_ ctx: inout GraphicsContext) {
        guard life.owns("sofa") else { return }
        let c = Color(red: 0.84, green: 0.45, blue: 0.38)
        box(&ctx, 268, 190, 6, 14, woodDark)
        box(&ctx, 324, 190, 6, 14, woodDark)
        box(&ctx, 262, 160, 74, 34, r: 12, c)
        box(&ctx, 268, 178, 62, 20, r: 8, c.opacity(0.78))
        box(&ctx, 254, 172, 18, 28, r: 8, c.opacity(0.92))
        box(&ctx, 326, 172, 18, 28, r: 8, c.opacity(0.92))
        box(&ctx, 280, 164, 22, 16, r: 6, Color(red: 0.96, green: 0.84, blue: 0.5))
    }

    private func plants(_ ctx: inout GraphicsContext) {
        guard life.owns("plant") else { return }
        let leaf = Color(red: 0.32, green: 0.60, blue: 0.40)
        let leaves: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(234, 150, 12, 38), (244, 158, 12, 30), (224, 164, 10, 26), (254, 168, 10, 22)]
        for (x, y, w, h) in leaves {
            oval(&ctx, x, y, w, h, leaf)
        }
        oval(&ctx, 238, 162, 7, 24, leaf.opacity(0.7))
        box(&ctx, 228, 186, 26, 22, r: 4, Color(red: 0.75, green: 0.42, blue: 0.30))
        box(&ctx, 226, 184, 30, 5, r: 2, Color(red: 0.82, green: 0.5, blue: 0.36))
    }

    private func shelf(_ ctx: inout GraphicsContext) {
        guard life.owns("shelf") else {
            box(&ctx, 300, 112, 70, 4, r: 2, wood)
            return
        }
        // frame and boards
        box(&ctx, 298, 28, 6, 124, wood)
        box(&ctx, 368, 28, 6, 124, wood)
        for y in [28, 66, 104, 146] as [CGFloat] {
            box(&ctx, 298, y, 76, 6, r: 2, woodDark)
        }
        let spines: [Color] = [
            Color(red: 0.84, green: 0.40, blue: 0.36), Color(red: 0.25, green: 0.52, blue: 0.58), Color(red: 0.95, green: 0.74, blue: 0.34),
            Color(red: 0.42, green: 0.55, blue: 0.82), Color(red: 0.50, green: 0.70, blue: 0.48), Color(red: 0.62, green: 0.42, blue: 0.72)
        ]
        let rows: [(CGFloat, [CGFloat])] = [(66, [8, 6, 9, 7, 8, 7, 9]), (104, [7, 9, 6, 8, 7, 9, 8]), (146, [9, 7, 8, 6, 9, 7, 8])]
        var seed = 0
        for (rowY, widths) in rows {
            var x: CGFloat = 306
            for w in widths {
                let h = CGFloat(22 + (seed * 7) % 12)
                box(&ctx, x, rowY - h, w, h, r: 1.5, spines[seed % spines.count])
                box(&ctx, x + 1.5, rowY - h + 4, w - 3, 1.5, Color.white.opacity(0.45))
                x += w + 1
                seed += 1
            }
        }
        // top shelf: a small globe
        oval(&ctx, 340, 40, 20, 20, Color(red: 0.34, green: 0.62, blue: 0.80))
        box(&ctx, 348, 58, 4, 8, woodDark)
        oval(&ctx, 345, 45, 8, 6, Color(red: 0.52, green: 0.72, blue: 0.46))
    }

    private func desk(_ ctx: inout GraphicsContext) {
        guard life.owns("desk") else {
            if life.owns("unpack") {
                // the empty box, flattened, and your things stacked on the floor
                box(&ctx, 352, 204, 44, 4, r: 1, Color(red: 0.76, green: 0.60, blue: 0.40))
                box(&ctx, 360, 192, 26, 6, r: 1.5, Color(red: 0.25, green: 0.52, blue: 0.58))
                box(&ctx, 362, 186, 22, 6, r: 1.5, Color(red: 0.84, green: 0.40, blue: 0.36))
                box(&ctx, 364, 180, 18, 6, r: 1.5, Color(red: 0.95, green: 0.74, blue: 0.34))
                box(&ctx, 386, 186, 6, 18, r: 3, Color(red: 0.36, green: 0.30, blue: 0.26))
            } else {
                // still taped shut
                box(&ctx, 350, 178, 40, 30, r: 3, Color(red: 0.76, green: 0.60, blue: 0.40))
                box(&ctx, 366, 178, 8, 30, Color(red: 0.88, green: 0.78, blue: 0.56))
            }
            return
        }
        box(&ctx, 340, 170, 76, 6, r: 2, wood)
        box(&ctx, 344, 176, 5, 32, woodDark)
        box(&ctx, 408, 176, 5, 32, woodDark)
        // laptop
        box(&ctx, 358, 156, 28, 15, r: 2, Color(red: 0.25, green: 0.27, blue: 0.32))
        box(&ctx, 361, 158, 22, 10, r: 1, Color(red: 0.55, green: 0.85, blue: 0.9))
        box(&ctx, 354, 169, 36, 2, r: 1, Color(red: 0.7, green: 0.7, blue: 0.74))
        // lamp
        box(&ctx, 402, 140, 2.5, 30, Color(red: 0.3, green: 0.3, blue: 0.34))
        var lampShade = Path()
        lampShade.move(to: CGPoint(x: 394 * k, y: 148 * k))
        lampShade.addLine(to: CGPoint(x: 412 * k, y: 148 * k))
        lampShade.addLine(to: CGPoint(x: 408 * k, y: 136 * k))
        lampShade.addLine(to: CGPoint(x: 398 * k, y: 136 * k))
        lampShade.closeSubpath()
        ctx.fill(lampShade, with: .color(Color(red: 0.96, green: 0.80, blue: 0.40)))
        oval(&ctx, 390, 146, 26, 14, Color(red: 1.0, green: 0.92, blue: 0.6).opacity(0.25))
        // a mug and a stack of papers
        box(&ctx, 392, 164, 8, 6, r: 1, Color.white)
    }
}

/// The player's place: the real home photo for this tier, with them standing in it.
/// Furniture buys show as chips so upgrades still feel present against the photo.
struct RoomScene: View {
    let life: LifeState
    let look: CharacterSpec
    /// Off where the screen already names the place above the picture.
    var showsTitle = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Where you stand in the room, from -1 (left wall) to 1 (right wall).
    @State private var spot: CGFloat = 0
    @State private var facingLeft = false
    @State private var walking = false

    private var ownedFurniture: [HomeUpgrade] {
        HomeCatalog.upgrades.filter { life.owns($0.id) && $0.id != "unpack" && $0.id != "walls" && $0.id != "bulb" }
    }

    var body: some View {
        GeometryReader { geo in
            let k = geo.size.width / 420
            ZStack(alignment: .bottom) {
                // Full-bleed place photo — same art as the ladder, so moving up actually changes the room.
                Image(life.homeTier.asset)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .id(life.homeTier)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 1.04)),
                        removal: .opacity
                    ))

                // Soft paint wash once walls are done
                if life.owns("walls") {
                    RoomColors.wall(life.activePaint)
                        .opacity(0.18)
                        .blendMode(.softLight)
                        .allowsHitTesting(false)
                }

                // Floor fade so the character reads against any photo
                LinearGradient(
                    colors: [.clear, .black.opacity(0.15), .black.opacity(0.55)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .allowsHitTesting(false)

                // Tier badge — makes the upgrade unmistakable
                VStack {
                    HStack {
                        if showsTitle {
                        Text(life.homeTier.title)
                            .font(.system(size: 13 * k, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10 * k)
                            .padding(.vertical, 6 * k)
                            .background {
                                Capsule().fill(.ultraThinMaterial)
                                Capsule().fill(Color.black.opacity(0.28))
                            }
                            .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
                        }
                        Spacer()
                        if !ownedFurniture.isEmpty {
                            HStack(spacing: 4 * k) {
                                ForEach(ownedFurniture.prefix(5)) { item in
                                    Image(systemName: item.symbol)
                                        .font(.system(size: 11 * k, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 24 * k, height: 24 * k)
                                        .background(Color.black.opacity(0.35), in: Circle())
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 12 * k)
                    .padding(.top, 10 * k)
                    Spacer()
                }

                TimelineView(.animation(minimumInterval: 1 / 30, paused: !walking)) { timeline in
                    let step = walking ? abs(sin(timeline.date.timeIntervalSinceReferenceDate * 2 * .pi * 1.6)) : 0
                    CharacterView(
                        spec: look,
                        pose: .stand,
                        expression: life.behindOnRent ? .sad : .happy,
                        flipped: facingLeft,
                        alive: !walking
                    )
                    .frame(width: 88 * k, height: 190 * k)
                    .offset(y: -step * 4 * k)
                }
                .shadow(color: .black.opacity(0.35), radius: 8 * k, y: 4 * k)
                .padding(.bottom, 6 * k)
                .offset(x: spot * geo.size.width * 0.28)

                if life.behindOnRent {
                    Color(red: 0.05, green: 0.06, blue: 0.12).opacity(0.45)
                        .allowsHitTesting(false)
                    VStack(spacing: 2 * k) {
                        Text("RENT")
                            .font(.system(size: 13 * k, weight: .heavy, design: .rounded))
                        Text("overdue")
                            .font(.system(size: 9 * k, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(Color(red: 0.75, green: 0.2, blue: 0.18))
                    .frame(width: 58 * k, height: 44 * k)
                    .background(Color(red: 1.0, green: 0.97, blue: 0.86), in: RoundedRectangle(cornerRadius: 2 * k))
                    .rotationEffect(.degrees(-6))
                    .shadow(color: .black.opacity(0.3), radius: 2 * k, y: 1 * k)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 14 * k)
                    .padding(.top, 44 * k)
                }
            }
        }
        .aspectRatio(420.0 / 262.0, contentMode: .fit)
        .task { await wander() }
        .animation(.spring(response: 0.55, dampingFraction: 0.82), value: life.homeTier)
        .animation(.easeOut(duration: 0.25), value: life.upgrades)
        .accessibilityLabel("\(life.homeTier.title). Your place.")
    }

    /// Every few seconds you stroll to another spot, so home looks lived in.
    private func wander() async {
        guard !reduceMotion else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(Double.random(in: 3.5...7)))
            guard !Task.isCancelled else { return }
            var next = CGFloat.random(in: -1...1)
            if abs(next - spot) < 0.4 { next = spot > 0 ? next - 0.8 : next + 0.8 }
            next = min(max(next, -1), 1)
            let seconds = Double(abs(next - spot)) * 1.6 + 0.4
            facingLeft = next < spot
            walking = true
            withAnimation(.easeInOut(duration: seconds)) { spot = next }
            try? await Task.sleep(for: .seconds(seconds))
            walking = false
        }
    }
}

// MARK: - Home screen

struct HomeView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var toast: String?
    @State private var pop = false

    private var life: LifeState { settings.life }
    private var perks: HomePerks { life.perks }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                perksCard
                libraryCard
                paintCard
                upgradesCard
            }
            .padding(20)
            .padding(.bottom, 28)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle("Furniture and extras")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .overlay(alignment: .bottom) {
            if let toast {
                Text(toast)
                    .font(Parla.uiBold(14))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Parla.success, in: Capsule())
                    .padding(.bottom, 18)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private func say(_ text: String) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { toast = text }
        Task {
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            await MainActor.run { withAnimation { if toast == text { toast = nil } } }
        }
    }

    // MARK: Pieces

    private var activePerkLines: [String] {
        var out: [String] = []
        if perks.hasLibrary { out.append("Library open. Daily reading pays \(perks.readingXP) XP.") }
        if perks.studyBonus > 0 { out.append("+\(Money.label(perks.studyBonus)) on every first clear.") }
        if perks.extraRapport > 0 { out.append("Guides have \(perks.maxRapport) hearts of patience.") }
        if perks.streakGrace > 0 { out.append("One missed day won’t break your streak.") }
        if perks.warmupBoostPercent > 0 { out.append("Warm-ups pay \(perks.warmupBoostPercent)% more XP.") }
        if perks.visitorBonusPerContact > 0 { out.append("Friends drop by: +\(Money.label(perks.visitorBonusPerContact)) per connection.") }
        return out
    }

    @ViewBuilder
    private var perksCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("What your home does for you")
                .font(Parla.uiBold(16))
                .foregroundStyle(Parla.ink)
            if activePerkLines.isEmpty {
                Text("Nothing yet. A bare room gives you nothing back. Every piece you add earns its place.")
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(activePerkLines, id: \.self) { line in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Parla.success)
                            .font(.system(size: 14))
                            .padding(.top, 2)
                        Text(line)
                            .font(Parla.ui(14))
                            .foregroundStyle(Parla.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Parla.line, lineWidth: 1))
    }

    @ViewBuilder
    private var libraryCard: some View {
        if perks.hasLibrary {
            NavigationLink {
                LibraryView()
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Parla.accent)
                        .frame(width: 48, height: 48)
                        .background(Parla.accentSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your library")
                            .font(Parla.uiBold(16))
                            .foregroundStyle(Parla.ink)
                        Text(libraryLine)
                            .font(Parla.ui(13))
                            .foregroundStyle(Parla.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    if settings.canReadToday {
                        Text("+\(perks.readingXP) XP")
                            .font(Parla.uiBold(12))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Parla.turn, in: Capsule())
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Parla.muted)
                }
                .padding(14)
                .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Parla.line, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var libraryLine: String {
        let n = settings.libraryTopics.count
        let books = n == 1 ? "1 book" : "\(n) books"
        return settings.canReadToday ? "\(books) on the shelf. Read today for bonus XP." : "\(books) on the shelf. Today’s reading is done."
    }

    private var paintCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Wall paint")
                .font(Parla.uiBold(16))
                .foregroundStyle(Parla.ink)
            Text("Repaint for \(Money.label(15)) a color. Once you own a color it is yours to switch back to.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(HomeCatalog.paints) { paint in
                        paintChip(paint)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Parla.line, lineWidth: 1))
    }

    private func paintChip(_ paint: HomePaint) -> some View {
        let owned = life.ownsPaint(paint.id)
        let selected = life.activePaint == paint.id
        let affordable = life.money >= paint.cost
        return Button {
            guard owned || affordable else { return }
            if settings.choosePaint(paint) == .bought {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                withAnimation(.spring(response: 0.3)) { pop.toggle() }
                if !owned { say("Repainted: \(paint.title).") }
            }
        } label: {
            VStack(spacing: 6) {
                Circle()
                    .fill(RoomColors.swatch(paint.id))
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(selected ? Parla.accent : Parla.line, lineWidth: selected ? 3 : 1))
                Text(paint.title)
                    .font(Parla.caption(12))
                    .foregroundStyle(Parla.ink)
                Text(owned ? (selected ? "On the walls" : "Yours") : "\(Money.label(paint.cost))")
                    .font(Parla.caption(11))
                    .foregroundStyle(owned || affordable ? Parla.muted : Parla.turn)
            }
            .opacity(owned || affordable ? 1 : 0.55)
        }
        .buttonStyle(.plain)
    }

    private var upgradesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Furnish and upgrade")
                .font(Parla.uiBold(16))
                .foregroundStyle(Parla.ink)
            ForEach(HomeCatalog.upgrades) { item in
                upgradeRow(item)
                if item.id != HomeCatalog.upgrades.last?.id {
                    Divider().overlay(Parla.line)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Parla.line, lineWidth: 1))
    }

    private func upgradeRow(_ item: HomeUpgrade) -> some View {
        let owned = life.owns(item.id)
        let locked = item.minTier > life.homeTier
        let affordable = life.money >= item.cost
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: item.symbol)
                .font(.system(size: 18))
                .foregroundStyle(owned ? Parla.success : Parla.accent)
                .frame(width: 42, height: 42)
                .background(owned ? Parla.successSoft : Parla.accentSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(Parla.uiBold(15))
                    .foregroundStyle(Parla.ink)
                Text(Money.fill(item.benefit))
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if owned {
                Label("Yours", systemImage: "checkmark")
                    .font(Parla.uiBold(12))
                    .foregroundStyle(Parla.success)
            } else if locked {
                Text("Needs\n\(item.minTier.title.lowercased())")
                    .font(Parla.caption(11))
                    .foregroundStyle(Parla.muted)
                    .multilineTextAlignment(.trailing)
            } else {
                Button {
                    buy(item)
                } label: {
                    Text(item.cost == 0 ? "Free" : Money.label(item.cost))
                        .font(Parla.uiBold(14))
                        .foregroundStyle(affordable ? .white : Parla.muted)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(affordable ? Parla.accent : Parla.line, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(!affordable)
            }
        }
    }

    private func buy(_ item: HomeUpgrade) {
        switch settings.buyUpgrade(item) {
        case .bought:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { pop.toggle() }
            say("\(item.title) is in. \(Money.fill(item.benefit))")
        case .tooPoor:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            say(life.behindOnRent ? "Pay the rent first. Go to work to catch up." : "Not enough yet. Go to work to earn more.")
        case .locked, .alreadyOwned:
            break
        }
    }

}

// MARK: - Library

private func spineColor(_ id: String) -> Color {
    var h: UInt64 = 5381
    for b in id.utf8 { h = (h &* 33) &+ UInt64(b) }
    let palette: [Color] = [
        Color(red: 0.84, green: 0.40, blue: 0.36), Color(red: 0.25, green: 0.52, blue: 0.58), Color(red: 0.90, green: 0.68, blue: 0.28),
        Color(red: 0.42, green: 0.55, blue: 0.82), Color(red: 0.45, green: 0.66, blue: 0.46), Color(red: 0.62, green: 0.42, blue: 0.72)
    ]
    return palette[Int(h % UInt64(palette.count))]
}

/// Every topic you have started becomes a book. Reading it out loud keeps the old words warm.
struct LibraryView: View {
    @EnvironmentObject private var settings: SettingsStore

    private var books: [PathTopic] { settings.libraryTopics }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                if books.isEmpty {
                    Text("The shelf is empty. Say your first lines and they will be bound into books here.")
                        .font(Parla.ui(15))
                        .foregroundStyle(Parla.muted)
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
                        ForEach(books) { topic in
                            NavigationLink {
                                BookView(topic: topic)
                            } label: {
                                cover(topic)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(20)
            .padding(.bottom, 28)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle("Library")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Read a few lines out loud to keep your words warm.")
                .font(Parla.ui(15))
                .foregroundStyle(Parla.ink)
            if settings.canReadToday {
                Label("Today’s reading pays +\(settings.life.perks.readingXP) XP", systemImage: "sparkles")
                    .font(Parla.uiBold(13))
                    .foregroundStyle(Parla.turn)
            } else {
                Label("Today’s reading is done. Come back tomorrow.", systemImage: "checkmark.circle.fill")
                    .font(Parla.uiBold(13))
                    .foregroundStyle(Parla.success)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Parla.line, lineWidth: 1))
    }

    private func cover(_ topic: PathTopic) -> some View {
        let known = topic.phrases.filter { settings.reps(for: $0.id) >= SpeakPath.repsToPass }.count
        let color = spineColor(topic.id)
        return VStack(alignment: .leading, spacing: 8) {
            Text(topic.emoji)
                .font(.system(size: 30))
            Text(topic.title)
                .font(Parla.uiBold(15))
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text("\(known) of \(topic.phrases.count) locked")
                .font(Parla.caption(12))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .leading)
        .background(
            LinearGradient(colors: [color, color.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .overlay(alignment: .leading) {
            Rectangle().fill(Color.black.opacity(0.18)).frame(width: 6)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 14, bottomLeadingRadius: 14))
        }
    }
}

struct BookView: View {
    @EnvironmentObject private var settings: SettingsStore
    @StateObject private var tts = SpeechSynthesisService()
    let topic: PathTopic
    @State private var toast: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(topic.situation)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(topic.phrases) { phrase in
                    line(phrase)
                }
            }
            .padding(20)
            .padding(.bottom, 28)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
        .overlay(alignment: .bottom) {
            if let toast {
                Text(toast)
                    .font(Parla.uiBold(14))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Parla.success, in: Capsule())
                    .padding(.bottom, 18)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onDisappear { tts.stop(invokeFinish: false) }
    }

    private func line(_ phrase: PathPhrase) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(SpeechGrade.forSpeaker(phrase.line, language: settings.language))
                    .font(Parla.display(20))
                    .foregroundStyle(Parla.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(phrase.english)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
                RepTicks(filled: settings.reps(for: phrase.id))
            }
            Spacer(minLength: 8)
            VStack(spacing: 8) {
                speakButton(symbol: "speaker.wave.2.fill", slow: false, phrase: phrase)
                speakButton(symbol: "tortoise.fill", slow: true, phrase: phrase)
            }
        }
        .padding(14)
        .background(Parla.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Parla.line, lineWidth: 1))
    }

    private func speakButton(symbol: String, slow: Bool, phrase: PathPhrase) -> some View {
        Button {
            let text = phrase.line.replacingOccurrences(of: "…", with: "")
            tts.speak(text, language: settings.language, slow: slow) {}
            if let paid = settings.claimDailyReading() {
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                withAnimation { toast = "Daily reading: +\(paid) XP" }
                Task {
                    try? await Task.sleep(nanoseconds: 2_400_000_000)
                    await MainActor.run { withAnimation { toast = nil } }
                }
            }
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Parla.accent)
                .frame(width: 38, height: 38)
                .background(Parla.accentSoft, in: Circle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Small pieces used elsewhere

/// A pill showing money and streak. Tapping it opens the home.
struct MenuChip: View {
    @EnvironmentObject private var settings: SettingsStore

    var body: some View {
        HStack(spacing: 8) {
            if settings.streak > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill").foregroundStyle(Color(red: 1.0, green: 0.62, blue: 0.3))
                    Text("\(settings.streak)")
                }
            }
            Text(settings.moneyLabel)
                .foregroundStyle(settings.life.behindOnRent ? Color(red: 1.0, green: 0.55, blue: 0.5) : .white)
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 14, weight: .semibold))
        }
        .font(Parla.uiBold(13))
        .foregroundStyle(.white)
        .padding(.horizontal, 13)
        .padding(.vertical, 9)
        .background {
            ZStack {
                Capsule().fill(.ultraThinMaterial)
                Capsule().fill(Color.black.opacity(0.32))
            }
        }
        .shadow(color: .black.opacity(0.2), radius: 3, y: 1)
    }
}

/// After a clear: how close the next piece for your room is.
struct HomeGoalNudge: View {
    @EnvironmentObject private var settings: SettingsStore

    var body: some View {
        if let goal = settings.life.nextGoal() {
            GoalBar(goal: goal, money: settings.life.money, onDark: true)
                .padding(12)
                .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
}
