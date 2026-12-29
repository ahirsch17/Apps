import SwiftUI

/// Everything the room sees. It never draws the color of a card that hasn't been opened.
struct TVView: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        GeometryReader { space in
            let u = min(space.size.height / 100, space.size.width / 177)
            ZStack {
                Theme.night
                if store.screen == .game, let game = store.game, game.onTV {
                    if game.phase == .over, store.flash == nil {
                        TVResult(game: game, u: u).transition(.opacity)
                    } else {
                        TVBoard(game: game, flash: store.flash, u: u)
                        if let flash = store.flash {
                            TVReveal(card: flash, face: game.face(flash), team: game.clue?.team ?? game.turn, u: u)
                                .id(flash.id)
                                .transition(.opacity)
                        }
                    }
                } else {
                    TVLobby(u: u).transition(.opacity)
                }
            }
            .frame(width: space.size.width, height: space.size.height)
            .animation(.easeInOut(duration: 0.35), value: store.screen)
            .animation(.easeInOut(duration: 0.35), value: store.flash)
        }
        .ignoresSafeArea()
        .foregroundStyle(Theme.paper)
        .environment(\.colorScheme, .dark)
    }
}

private struct TVLobby: View {
    let u: CGFloat

    var body: some View {
        HStack(spacing: 14 * u) {
            Wordmark().frame(width: 74 * u, height: 74 * u)
            VStack(alignment: .leading, spacing: 7 * u) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Two handlers").font(Theme.fixed(10 * u)).foregroundStyle(Theme.lamp)
                    Text("Sit together with the phone.").font(.custom(Theme.semibold, fixedSize: 6.4 * u))
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text("Everyone else").font(Theme.fixed(10 * u)).foregroundStyle(Theme.lamp)
                    Text("Split into Green and Purple. Face the TV.").font(.custom(Theme.semibold, fixedSize: 6.4 * u))
                }
            }
        }
    }
}

struct TVBoard: View {
    let game: GameState
    let flash: GameCard?
    let u: CGFloat

    var body: some View {
        // While a card is turning over, the score and the turn wait for it.
        let turn = flash == nil ? game.turn : (game.clue?.team ?? game.turn)
        HStack(spacing: 3 * u) {
            score(.green, turn)
            VStack(spacing: 2.4 * u) {
                header(turn).frame(height: 13 * u)
                Grid(horizontalSpacing: u, verticalSpacing: u) {
                    ForEach(0..<5, id: \.self) { row in
                        GridRow { ForEach(0..<5, id: \.self) { cell(game.cards[row * 5 + $0]) } }
                    }
                }
            }
            score(.purple, turn)
        }
        .padding(3.4 * u)
    }

    private func cell(_ card: GameCard) -> some View {
        let open = card.revealed && flash?.id != card.id
        return Color.clear
            .overlay {
                if open { Image(game.face(card)).resizable().scaledToFill() } else { Theme.paper }
            }
            .overlay {
                if !open {
                    CardWord(word: card.word, inset: 1.6 * u).foregroundStyle(Theme.ink)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 0.9 * u))
    }

    private func header(_ turn: TeamColor) -> some View {
        HStack(spacing: 2.4 * u) {
            if (game.phase == .guess || flash != nil), let clue = game.clue {
                Text(clue.word.isEmpty ? "\(clue.team.name) is guessing" : clue.word)
                    .font(Theme.fixed(12.5 * u))
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                Text(clue.label)
                    .font(Theme.fixed(10 * u))
                    .foregroundStyle(.white)
                    .frame(width: 12 * u, height: 12 * u)
                    .background(RoundedRectangle(cornerRadius: 0.9 * u).fill(clue.team.color))
                GuessMarks(clue: clue, right: game.rightGuesses(turningOver: flash != nil), size: min(9.5, 58 / CGFloat(GuessMarks.count(clue, right: game.guessesMade))) * u)
                    .padding(.leading, 2 * u)
            } else {
                Text("\(turn.name) is thinking of a clue").font(Theme.fixed(10 * u)).lineLimit(1).minimumScaleFactor(0.5)
            }
            Spacer(minLength: 0)
            if let deadline = game.deadline, flash == nil { TimerPill(deadline: deadline, size: 9 * u) }
        }
    }

    private func score(_ team: TeamColor, _ turn: TeamColor) -> some View {
        let left = game.left(team) + (flash?.type == CardType(team: team) ? 1 : 0)
        let on = team == turn
        return VStack(spacing: 0) {
            Spacer()
            Text("\(left)").font(Theme.fixed(26 * u)).contentTransition(.numericText())
            Text(team.name).font(Theme.fixed(7 * u))
            Text(left == 1 ? "agent left" : "agents left").font(.custom(Theme.semibold, fixedSize: 4 * u))
            Spacer()
        }
        .foregroundStyle(.white)
        .frame(width: 18 * u)
        .background(RoundedRectangle(cornerRadius: 0.9 * u).fill(team.color))
        .opacity(on ? 1 : 0.4)
        .animation(.easeInOut(duration: 0.4), value: on)
    }
}

/// The word everyone shouted, big, then who was hiding behind it.
private struct TVReveal: View {
    let card: GameCard
    let face: String
    let team: TeamColor
    let u: CGFloat
    @State private var landed = false
    @State private var turned = false

    var body: some View {
        let mole = card.type == .mole
        ZStack {
            Color.black.opacity(mole && turned ? 1 : 0.72)
            if mole, turned {
                Image(face).resizable().scaledToFit().frame(height: 100 * u)
                    .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.2),
                                                 .init(color: .black, location: 0.8), .init(color: .clear, location: 1)],
                                         startPoint: .leading, endPoint: .trailing))
                    .transition(.opacity)
                Text("The mole").font(Theme.fixed(20 * u)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    .padding(6 * u)
            } else {
                VStack(spacing: 4 * u) {
                    ZStack {
                        Theme.paper
                        Text(card.word.uppercased()).font(Theme.fixed(20 * u)).lineLimit(1).minimumScaleFactor(0.4)
                            .foregroundStyle(Theme.ink).padding(4 * u).opacity(turned ? 0 : 1)
                        if turned {
                            Image(face).resizable().scaledToFill().rotation3DEffect(.degrees(180), axis: (0, 1, 0))
                        }
                    }
                    .frame(width: 90 * u, height: 64 * u)
                    .clipShape(RoundedRectangle(cornerRadius: 2 * u))
                    .rotation3DEffect(.degrees(turned ? 180 : 0), axis: (0, 1, 0), perspective: 0.4)
                    Text(verdict).font(Theme.fixed(11 * u)).foregroundStyle(.white).opacity(turned ? 1 : 0)
                }
                .scaleEffect(landed ? 1 : 0.3)
            }
        }
        .task {
            withAnimation(.spring(duration: 0.4, bounce: 0.25)) { landed = true }
            Sounds.play(.suspense)
            try? await Task.sleep(for: .seconds(0.95))
            guard !Task.isCancelled else { return }
            Sounds.play(mole ? .mole : card.type == CardType(team: team) ? .found : .miss)
            withAnimation(mole ? .easeIn(duration: 0.12) : .spring(duration: 0.5, bounce: 0.2)) { turned = true }
        }
    }

    private var verdict: String {
        switch card.type {
        case .neutral: return "Just a civilian"
        case .mole: return "The mole"
        default: return card.type == CardType(team: team) ? "\(team.name) found an agent" : "That one works for \(team.opposite.name)"
        }
    }
}

private struct TVResult: View {
    let game: GameState
    let u: CGFloat
    @State private var shown = 0

    var body: some View {
        let winner = game.winner ?? .green
        let agents = game.cards.filter { $0.type == CardType(team: winner) }
        ZStack {
            winner.color
            VStack(spacing: 4 * u) {
                VStack(spacing: 0) {
                    Text("\(winner.name) wins").font(Theme.fixed(24 * u))
                    Text(game.ending == .mole ? "\(winner.opposite.name) trusted the mole." : "Every agent found.")
                        .font(.custom(Theme.semibold, fixedSize: 7 * u))
                }
                .foregroundStyle(.white)
                HStack(spacing: u) {
                    ForEach(Array(agents.enumerated()), id: \.element.id) { index, card in
                        Color.clear
                            .overlay { Image(game.face(card)).resizable().scaledToFill() }
                            .clipShape(RoundedRectangle(cornerRadius: 0.9 * u))
                            .offset(y: index < shown ? 0 : 60 * u)
                    }
                }
                .frame(height: 42 * u)
            }
            .padding(4 * u)
        }
        .task {
            Sounds.play(.win)
            for index in agents.indices {
                withAnimation(.spring(duration: 0.45, bounce: 0.35)) { shown = index + 1 }
                try? await Task.sleep(for: .seconds(0.12))
            }
        }
    }
}
