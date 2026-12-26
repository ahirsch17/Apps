import SwiftUI

extension CollectibleRarity {
    var color: Color {
        switch self {
        case .common: Logbook.inkSoft
        case .rare: Logbook.sea
        case .epic: Color(hex: 0x6B4A8C)
        case .legendary: Color(hex: 0x9A6B12)
        }
    }
}

/// Opens earned chests one at a time: the chest wobbles, bursts open, and its pieces are dealt out.
/// Contents were fixed the moment the chest was earned; opening only shows them.
struct ChestOpenView: View {
    let chests: [HarborChest]
    /// Every chest earned so far, to tell a first copy from a duplicate.
    let allChests: [HarborChest]
    var onOpened: ([String]) -> Void
    var onDone: () -> Void

    @State private var index = 0
    @State private var stage: Stage
    @State private var wobble = false
    @State private var shownItems: Int

    private enum Stage { case closed, open }

    /// `startOpen` shows the first chest already revealed (previews and snapshots).
    init(chests: [HarborChest], allChests: [HarborChest], startOpen: Bool = false, onOpened: @escaping ([String]) -> Void, onDone: @escaping () -> Void) {
        self.chests = chests
        self.allChests = allChests
        self.onOpened = onOpened
        self.onDone = onDone
        _stage = State(initialValue: startOpen ? .open : .closed)
        _shownItems = State(initialValue: startOpen ? (chests.first?.contents.count ?? 0) : 0)
    }

    private var firstCopies: Set<String> { allChests.firstCopySlots() }

    var body: some View {
        ZStack {
            PaperBackground()
            RhumbLines(origin: UnitPoint(x: 0.5, y: 0.42), count: 24)
                .stroke(Logbook.ink.opacity(0.05), lineWidth: 0.7)
                .ignoresSafeArea()
            if let chest = chests[safe: index] {
                content(chest)
            }
        }
        .preferredColorScheme(.light)
    }

    @ViewBuilder
    private func content(_ chest: HarborChest) -> some View {
        let best = chest.contents.map(\.rarity).max() ?? .common
        VStack(spacing: 18) {
            HStack {
                Text(chests.count > 1 ? "Chest \(index + 1) of \(chests.count)" : " ")
                    .font(Logbook.figures(13, .medium))
                    .foregroundStyle(Logbook.inkSoft)
                Spacer()
                Button("Close", action: finish)
                    .buttonStyle(LogbookButtonStyle(kind: .text))
            }
            .padding(.horizontal, 22)

            VStack(spacing: 6) {
                LogLabel(chest.title, color: Logbook.ropeDeep)
                Text(stage == .open ? headline(chest) : chest.reason)
                    .font(Logbook.heading(28))
                    .foregroundStyle(Logbook.ink)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 22)

            Spacer(minLength: 0)

            ZStack {
                if stage == .open {
                    CompassRose()
                        .stroke(best.color.opacity(0.35), lineWidth: 1)
                        .frame(width: 300, height: 300)
                        .transition(.scale(scale: 0.3).combined(with: .opacity))
                    ForEach(0..<16, id: \.self) { ray in
                        Rectangle()
                            .fill(best.color.opacity(ray % 2 == 0 ? 0.55 : 0.3))
                            .frame(width: ray % 2 == 0 ? 1.6 : 1, height: ray % 2 == 0 ? 70 : 44)
                            .offset(y: ray % 2 == 0 ? -150 : -138)
                            .rotationEffect(.degrees(Double(ray) * 22.5))
                    }
                    .transition(.opacity)
                }
                ChestShape(open: stage == .open, kind: chest.kind)
                    .frame(width: 170, height: 140)
                    .rotationEffect(.degrees(stage == .closed && wobble ? 4 : stage == .closed ? -4 : 0))
                    .scaleEffect(stage == .open ? 0.8 : 1)
                    .offset(y: stage == .open ? 70 : 0)
            }
            .frame(height: 280)
            .contentShape(Rectangle())
            .onTapGesture { if stage == .closed { open(chest) } }
            .accessibilityElement()
            .accessibilityLabel(stage == .closed ? "\(chest.title). Tap to open." : "Opened \(chest.title)")
            .accessibilityAddTraits(.isButton)

            if stage == .open {
                VStack(spacing: 10) {
                    ForEach(Array(chest.contents.enumerated()), id: \.offset) { slot, item in
                        if slot < shownItems {
                            ItemCard(item: item, isNew: firstCopies.contains("\(chest.id)#\(slot)"))
                                .transition(.scale(scale: 0.6).combined(with: .opacity))
                        }
                    }
                }
                .padding(.horizontal, 22)
            }

            Spacer(minLength: 0)

            Group {
                if stage == .closed {
                    VStack(spacing: 10) {
                        Button { open(chest) } label: {
                            Text("Open chest").frame(maxWidth: .infinity, minHeight: 54)
                        }
                        .buttonStyle(LogbookButtonStyle(kind: .signal))
                        if chests.count - index > 2 {
                            Button(action: openAll) {
                                Text("Log all \(chests.count - index) without opening").frame(minHeight: 44)
                            }
                            .buttonStyle(LogbookButtonStyle(kind: .text))
                        }
                    }
                } else {
                    Button(action: next) {
                        Text(index + 1 < chests.count ? "Next chest" : "Back to the harbor")
                            .frame(maxWidth: .infinity, minHeight: 54)
                    }
                    .buttonStyle(LogbookButtonStyle(kind: index + 1 < chests.count ? .ink : .outline))
                    .opacity(shownItems >= chest.contents.count ? 1 : 0)
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 20)
        }
        .padding(.top, 12)
        .onAppear(perform: startWobble)
    }

    private func headline(_ chest: HarborChest) -> String {
        let fresh = chest.contents.indices.filter { firstCopies.contains("\(chest.id)#\($0)") }.count
        if fresh == 0 { return "Doubles. Planks for the yard." }
        return fresh == 1 ? "One new for the book" : "\(fresh) new for the book"
    }

    private func startWobble() {
        withAnimation(.easeInOut(duration: 0.18).repeatForever(autoreverses: true)) { wobble.toggle() }
    }

    private func open(_ chest: HarborChest) {
        let best = chest.contents.map(\.rarity).max() ?? .common
        UIImpactFeedbackGenerator(style: best >= .epic ? .heavy : .medium).impactOccurred()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.6)) { stage = .open }
        onOpened([chest.id])
        for slot in chest.contents.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45 + Double(slot) * 0.45) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { shownItems = slot + 1 }
                if chest.contents[slot].rarity >= .epic {
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                } else {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            }
        }
    }

    private func next() {
        guard index + 1 < chests.count else { return finish() }
        withAnimation(.easeInOut(duration: 0.25)) {
            index += 1
            stage = .closed
            shownItems = 0
        }
    }

    private func openAll() {
        onOpened(chests[index...].map(\.id))
        onDone()
    }

    private func finish() { onDone() }
}

private struct ItemCard: View {
    let item: Collectible
    let isNew: Bool

    var body: some View {
        HStack(spacing: 14) {
            InkIconView(item.set.inkIcon, size: 34, color: item.rarity.color, weight: 1.6)
                .frame(width: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(Logbook.heading(20))
                    .foregroundStyle(Logbook.ink)
                Text("\(item.rarity.name.uppercased()) · \(item.set.name)")
                    .font(Logbook.text(11, .semibold))
                    .tracking(0.8)
                    .foregroundStyle(item.rarity.color)
            }
            Spacer()
            if isNew {
                Stamp(top: "Logged", main: "New", color: Logbook.seafoam, size: 58, tilt: -8)
            } else {
                VStack(alignment: .trailing, spacing: 0) {
                    Text("+\(item.rarity.duplicatePlanks)")
                        .font(Logbook.display(24, relativeTo: .title2))
                        .foregroundStyle(Logbook.ropeDeep)
                    Text("planks").font(Logbook.text(11)).foregroundStyle(Logbook.inkSoft)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .paperSlip(seed: item.id)
        .accessibilityElement(children: .combine)
    }
}

/// A wooden chest with brass bands, drawn so it can open without any image assets.
struct ChestShape: View {
    var open: Bool
    var kind: HarborChest.Kind

    private var wood: Color { kind == .weeklyGoal ? Color(hex: 0x9A5236) : Color(hex: 0xB9844E) }
    private var woodInside: Color { kind == .weeklyGoal ? Color(hex: 0x4E271B) : Color(hex: 0x6B4527) }
    private var band: Color { kind == .weeklyGoal ? Color(hex: 0xD9AE45) : Color(hex: 0x8C6A3F) }
    private let line: CGFloat = 2

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack(alignment: .bottom) {
                // An inked drawing: flat colour, ink outlines, plank seams.
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(wood)
                    .overlay {
                        VStack(spacing: 0) {
                            ForEach(0..<3, id: \.self) { _ in
                                Spacer()
                                Rectangle().fill(Logbook.ink.opacity(0.35)).frame(height: 1)
                            }
                            Spacer()
                        }
                    }
                    .overlay { HStack { strap(width: 12); Spacer(); strap(width: 12) }.padding(.horizontal, w * 0.14) }
                    .overlay(alignment: .top) {
                        RoundedRectangle(cornerRadius: 3).fill(band)
                            .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Logbook.ink, lineWidth: line))
                            .overlay(Circle().fill(Logbook.ink).frame(width: 5, height: 5).offset(y: 3))
                            .frame(width: 22, height: 26).offset(y: 6)
                    }
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Logbook.ink, lineWidth: line))
                    .frame(width: w, height: h * 0.58)

                UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 4, bottomTrailingRadius: 4, topTrailingRadius: 30, style: .continuous)
                    // Open shows the lid's darker underside, swung back on its hinge.
                    .fill(open ? woodInside : wood)
                    .overlay { HStack { strap(width: 12); Spacer(); strap(width: 12) }.padding(.horizontal, w * 0.14) }
                    .overlay(
                        UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 4, bottomTrailingRadius: 4, topTrailingRadius: 30, style: .continuous)
                            .strokeBorder(Logbook.ink, lineWidth: line)
                    )
                    .frame(width: w * 1.02, height: h * 0.42)
                    .rotation3DEffect(.degrees(open ? -58 : 0), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.6)
                    .rotationEffect(.degrees(open ? -6 : 0), anchor: .bottom)
                    .offset(y: -h * 0.58)
            }
            .frame(width: w, height: h, alignment: .bottom)
            .background(alignment: .bottom) {
                Ellipse().fill(Logbook.ink.opacity(0.14)).frame(width: w * 1.1, height: 14).offset(y: 7)
            }
        }
    }

    private func strap(width: CGFloat) -> some View {
        Rectangle().fill(band)
            .overlay(Rectangle().strokeBorder(Logbook.ink.opacity(0.8), lineWidth: 1))
            .frame(width: width)
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
