import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Mottle")
                .font(.system(size: 42, weight: .semibold, design: .serif))
                .foregroundStyle(Theme.ink)
            Text("The picture starts full. Tap a pen to release its animals. They carry matching cubes back from the outside in. A pen that cannot reach its color stays put.")
                .font(.system(size: 18))
                .foregroundStyle(Theme.mute)
            Button(store.unlocked == 1 && store.levelNumber == 1 ? "Begin" : "Continue") {
                store.open(min(store.levelNumber, store.unlocked))
            }
            .buttonStyle(ClothButton())
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 10)], spacing: 10) {
                    ForEach(Levels.all, id: \.number) { level in
                        Button {
                            store.open(level.number)
                        } label: {
                            VStack(spacing: 4) {
                                Text("\(level.number)")
                                    .font(.system(size: 20, weight: .semibold, design: .serif))
                                Text(level.title)
                                    .font(.system(size: 12))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity, minHeight: 64)
                            .background(level.number <= store.unlocked ? Theme.card : Theme.slot)
                            .foregroundStyle(level.number <= store.unlocked ? Theme.ink : Theme.mute)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Theme.line.opacity(level.number <= store.unlocked ? 0.8 : 0.35), lineWidth: 1)
                            }
                        }
                        .disabled(level.number > store.unlocked)
                        .accessibilityLabel("Level \(level.number), \(level.title)")
                    }
                }
            }
            HStack(spacing: 16) {
                Link("Privacy", destination: Legal.privacyURL)
                Link("Terms", destination: Legal.termsURL)
                Link("Support", destination: Legal.supportURL)
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Theme.accent)
        }
        .padding(24)
    }
}

struct PlayView: View {
    @EnvironmentObject private var store: Store
    @State private var frames: [String: CGRect] = [:]

    var body: some View {
        let level = store.level
        let game = store.game
        ZStack {
            VStack(spacing: 10) {
                HStack {
                    Button("Levels") { store.screen = .home }
                        .foregroundStyle(Theme.accent)
                    Spacer()
                    VStack(spacing: 2) {
                        Text(level.title)
                            .font(.system(size: 22, weight: .semibold, design: .serif))
                            .foregroundStyle(Theme.ink)
                        Text(level.chapter)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.mute)
                    }
                    Spacer()
                    Button("Again") { store.restart() }
                        .foregroundStyle(Theme.accent)
                }
                PictureBoard(level: level, game: game)
                    .frame(maxHeight: 280)
                    .background(frameReader("picture"))
                Color.clear
                    .frame(height: 36)
                HStack(spacing: 8) {
                    ForEach(0..<Game.bobbinCount, id: \.self) { index in
                        let bobbin = index < game.bobbins.count ? game.bobbins[index] : nil
                        PenSlot(bobbin: bobbin)
                            .background(frameReader(bobbin.map { "pen-\($0.card.id)" } ?? "slot-\(index)"))
                    }
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(level.columns.indices, id: \.self) { column in
                            ColumnView(
                                cards: game.columns[column],
                                sealed: level.sealedColumn == column && !game.keyOpened,
                                enabled: game.canPlace(level, column: column)
                            ) {
                                store.place(column)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                status(level: level, game: game)
            }
            AnimalLayer(level: level, walkers: store.walkers, pens: game.bobbins, frames: frames)
                .allowsHitTesting(false)
        }
        .coordinateSpace(name: "yard")
        .onPreferenceChange(YardFrames.self) { frames = $0 }
        .padding(20)
    }

    @ViewBuilder
    private func status(level: Level, game: Game) -> some View {
        if store.herdMoving {
            Text("The animals are grabbing cubes. The count drops as each cube is taken.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.mute)
                .multilineTextAlignment(.center)
        } else if game.isWon(level) {
            Text("The picture is cleared.")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .accessibilityIdentifier("won")
            if level.number < Levels.all.count {
                Button("Next picture") { store.open(level.number + 1) }
                    .buttonStyle(ClothButton())
            }
        } else if game.isStuck(level) {
            Text("Every pen is waiting, and none of the animals can reach a cube.")
                .font(.system(size: 16))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("stuck")
        } else {
            Text("Tap a pen to release its animals. They can take a cube only when it shares a side with the cleared edge.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.mute)
                .multilineTextAlignment(.center)
        }
    }

    private func frameReader(_ key: String) -> some View {
        GeometryReader { proxy in
            Color.clear.preference(key: YardFrames.self, value: [key: proxy.frame(in: .named("yard"))])
        }
    }
}

struct PictureBoard: View {
    var level: Level
    var game: Game

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width / CGFloat(level.picture.width), geo.size.height / CGFloat(level.picture.height))
            VStack(spacing: 2) {
                ForEach(0..<level.picture.height, id: \.self) { row in
                    HStack(spacing: 2) {
                        ForEach(0..<level.picture.width, id: \.self) { column in
                            let index = row * level.picture.width + column
                            cell(index: index, side: side)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityLabel("Picture, \(level.title)")
    }

    @ViewBuilder
    private func cell(index: Int, side: CGFloat) -> some View {
        let color = level.picture.color(at: index)
        let cleared = game.cleared[index]
        let key = level.keyCell == index
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(color == "." || cleared ? Color.clear : Theme.paint(color))
            .overlay {
                if color != ".", !cleared {
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .stroke(Theme.ink.opacity(0.18), lineWidth: 1)
                }
            }
            .overlay {
                if key && !cleared {
                    Image(systemName: "key.fill")
                        .font(.system(size: max(7, side * 0.42)))
                        .foregroundStyle(Theme.card)
                }
            }
            .frame(width: side - 2, height: side - 2)
    }
}

struct PenSlot: View {
    var bobbin: Bobbin?

    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(bobbin == nil ? Theme.line : Theme.paint(bobbin!.card.color), lineWidth: 2)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Theme.card)
                    )
                if let bobbin {
                    PenHerd(color: bobbin.card.color, count: bobbin.card.count, compact: true)
                }
            }
            .frame(height: 42)
            Text(bobbin.map { "\($0.card.count)" } ?? " ")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.ink)
        }
        .frame(maxWidth: .infinity)
        .accessibilityLabel(bobbin.map { "\(Theme.name($0.card.color)) pen, \($0.card.count) left" } ?? "Empty pen")
    }
}

struct ColumnView: View {
    var cards: [Card]
    var sealed: Bool
    var enabled: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                if sealed {
                    Text("Locked")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.mute)
                        .frame(width: 72, height: 88)
                } else if let top = cards.first {
                    PenHerd(color: top.color, count: top.count, compact: false, figure: Theme.night)
                    Text(Theme.name(top.color))
                        .font(.system(size: 12, weight: .semibold))
                    Text("\(top.count)")
                        .font(.system(size: 22, weight: .semibold, design: .serif))
                    if top.link != nil {
                        Text("Tied")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    Text("\(cards.count) left")
                        .font(.system(size: 11))
                        .opacity(0.8)
                } else {
                    Text("Done")
                        .font(.system(size: 13))
                        .frame(width: 72, height: 88)
                }
            }
            .foregroundStyle(Theme.ink)
            .frame(width: 78, height: 118)
            .background((cards.first.map { Theme.paint($0.color) } ?? Theme.card).opacity(sealed ? 0.45 : 1))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.ink.opacity(0.22), lineWidth: 1.5)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(enabled || sealed || cards.isEmpty ? 1 : 0.55)
        }
        .disabled(!enabled)
        .accessibilityLabel(label)
    }

    private var label: String {
        if sealed { return "Locked pen" }
        guard let top = cards.first else { return "Empty column" }
        let tied = top.link == nil ? "" : ", tied to another pen"
        return "\(Theme.name(top.color)) pen, \(top.count)\(tied)"
    }
}

struct AnimalLayer: View {
    var level: Level
    var walkers: [Walker]
    var pens: [Bobbin]
    var frames: [String: CGRect]

    var body: some View {
        TimelineView(.animation) { timeline in
            let now = timeline.date
            ZStack {
                ForEach(walkers) { walker in
                    if let point = position(for: walker, at: now) {
                        let dest = destination(for: walker, at: now)
                        AnimalFigure(
                            color: Theme.paint(walker.color),
                            carrying: walker.carrying(at: now) ? Theme.paint(walker.color) : nil,
                            facing: CGSize(width: dest.x - point.x, height: dest.y - point.y),
                            bob: CGFloat(sin(now.timeIntervalSinceReferenceDate * 14 + Double(walker.cell))) * 1.2
                        )
                        .position(point)
                    }
                }
            }
        }
    }

    private func position(for walker: Walker, at now: Date) -> CGPoint? {
        guard let pen = penPoint(walker.penID), let cube = cubePoint(walker.cell) else { return nil }
        let t = walker.progress(at: now)
        return CGPoint(
            x: pen.x + (cube.x - pen.x) * t,
            y: pen.y + (cube.y - pen.y) * t
        )
    }

    private func destination(for walker: Walker, at now: Date) -> CGPoint {
        let goingOut = now.timeIntervalSince(walker.departed) < Walker.outbound + Walker.hold
        if goingOut {
            return cubePoint(walker.cell) ?? .zero
        }
        return penPoint(walker.penID) ?? .zero
    }

    private func penPoint(_ penID: Int) -> CGPoint? {
        guard let frame = frames["pen-\(penID)"] else { return nil }
        return CGPoint(x: frame.midX, y: frame.minY)
    }

    private func cubePoint(_ cell: Int) -> CGPoint? {
        guard let board = frames["picture"], level.picture.width > 0, level.picture.height > 0 else { return nil }
        let side = min(board.width / CGFloat(level.picture.width), board.height / CGFloat(level.picture.height))
        let gridWidth = side * CGFloat(level.picture.width)
        let gridHeight = side * CGFloat(level.picture.height)
        let originX = board.minX + (board.width - gridWidth) / 2
        let originY = board.minY + (board.height - gridHeight) / 2
        let row = cell / level.picture.width
        let column = cell % level.picture.width
        return CGPoint(
            x: originX + (CGFloat(column) + 0.5) * side,
            y: originY + (CGFloat(row) + 0.5) * side
        )
    }
}
