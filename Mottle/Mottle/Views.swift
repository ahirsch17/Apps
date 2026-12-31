import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Mottle")
                .font(.system(size: 42, weight: .semibold, design: .serif))
                .foregroundStyle(Theme.paper)
            Text("The picture starts full. Tap a box and it takes matching cubes one at a time from the outside in. A box that cannot reach its color stays in its slot.")
                .font(.system(size: 18))
                .foregroundStyle(Theme.dim)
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
                            .background(level.number <= store.unlocked ? Theme.cloth : Theme.cloth.opacity(0.4))
                            .foregroundStyle(level.number <= store.unlocked ? Theme.paper : Theme.dim)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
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
            .foregroundStyle(Theme.lamp)
        }
        .padding(24)
    }
}

struct PlayView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        let level = store.level
        let game = store.game
        VStack(spacing: 14) {
            HStack {
                Button("Levels") { store.screen = .home }
                    .foregroundStyle(Theme.lamp)
                Spacer()
                VStack(spacing: 2) {
                    Text(level.title)
                        .font(.system(size: 22, weight: .semibold, design: .serif))
                        .foregroundStyle(Theme.paper)
                    Text(level.chapter)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.dim)
                }
                Spacer()
                Button("Again") { store.restart() }
                    .foregroundStyle(Theme.lamp)
            }
            PictureBoard(level: level, game: game)
                .frame(maxHeight: 320)
            HStack(spacing: 8) {
                ForEach(0..<Game.bobbinCount, id: \.self) { index in
                    BobbinView(bobbin: index < game.bobbins.count ? game.bobbins[index] : nil)
                }
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(level.columns.indices, id: \.self) { column in
                        ColumnView(
                            cards: game.columns[column],
                            sealed: level.sealedColumn == column && !game.keyOpened,
                            enabled: !store.grabbing && game.canPlace(level, column: column)
                        ) {
                            store.place(column)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            if store.grabbing {
                Text("The box is taking cubes one at a time.")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.dim)
                    .multilineTextAlignment(.center)
            } else if game.isWon(level) {
                Text("The picture is cleared.")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Theme.lamp)
                    .accessibilityIdentifier("won")
                if level.number < Levels.all.count {
                    Button("Next picture") { store.open(level.number + 1) }
                        .buttonStyle(ClothButton())
                }
            } else if game.isStuck(level) {
                Text("Every slot is holding a box that cannot take a cube.")
                    .font(.system(size: 16))
                    .foregroundStyle(Theme.paper)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("stuck")
            } else {
                Text("Tap a box. It takes matching cubes one at a time. A cube must share a side with the cleared edge.")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.dim)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(20)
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
                if key && !cleared {
                    Image(systemName: "key.fill")
                        .font(.system(size: max(7, side * 0.42)))
                        .foregroundStyle(Theme.paper)
                }
            }
            .frame(width: side - 2, height: side - 2)
    }
}

struct BobbinView: View {
    var bobbin: Bobbin?

    var body: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(bobbin.map { Theme.paint($0.card.color) } ?? Theme.cloth)
                .frame(height: 36)
            Text(bobbin.map { "\($0.card.count)" } ?? " ")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.paper)
        }
        .frame(maxWidth: .infinity)
        .accessibilityLabel(bobbin.map { "\(Theme.name($0.card.color)) box, \($0.card.count) left" } ?? "Empty slot")
    }
}

struct ColumnView: View {
    var cards: [Card]
    var sealed: Bool
    var enabled: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                if sealed {
                    Text("Locked")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.dim)
                        .frame(width: 72, height: 88)
                } else if let top = cards.first {
                    Text(Theme.name(top.color))
                        .font(.system(size: 13, weight: .semibold))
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
            .foregroundStyle(Theme.night)
            .frame(width: 76, height: 108)
            .background((cards.first.map { Theme.paint($0.color) } ?? Theme.cloth).opacity(sealed ? 0.35 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(enabled || sealed || cards.isEmpty ? 1 : 0.55)
        }
        .disabled(!enabled)
        .accessibilityLabel(label)
    }

    private var label: String {
        if sealed { return "Locked box" }
        guard let top = cards.first else { return "Empty column" }
        let tied = top.link == nil ? "" : ", tied to another box"
        return "\(Theme.name(top.color)) \(top.count)\(tied)"
    }
}
