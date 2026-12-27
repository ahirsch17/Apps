import SwiftUI

struct GameView: View {
    @EnvironmentObject private var store: GameStore
    @State private var pick: Int?
    @State private var clue = ""
    @State private var number = 2
    @State private var confirmLeave = false
    @FocusState private var typing: Bool
    private let clock = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        Group {
            if let game = store.game {
                if store.flash == nil, game.phase == .passToEncoder || game.phase == .passToTeam {
                    PassView(game: game).id(game.phase).transition(.move(edge: .bottom))
                } else if store.flash == nil, game.phase == .over {
                    ResultView(game: game).transition(.opacity)
                } else {
                    GeometryReader { space in
                        table(game, shape: cardShape(in: space.size)).frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .animation(.spring(duration: 0.45, bounce: 0.15), value: store.game?.phase)
        .animation(.spring(duration: 0.45, bounce: 0.15), value: store.flash)
        .onReceive(clock) { _ in store.tick() }
        .onChange(of: store.game?.phase) { _, _ in pick = nil; clue = ""; number = 2; typing = false }
        .confirmationDialog("Leave the game? You can continue it later.", isPresented: $confirmLeave, titleVisibility: .visible) {
            Button("Leave") { store.screen = .home }
        }
    }

    /// Cards get shorter on small phones, so the buttons under the board stay on screen.
    private func cardShape(in space: CGSize) -> CGFloat {
        let width = (min(space.width, 620) - 28) / 5
        let height = max(1, (space.height - 310) / 5)
        return min(1.7, max(0.82, width / height))
    }

    private func table(_ game: GameState, shape: CGFloat) -> some View {
        let isEncoder = game.phase == .clue
        return VStack(spacing: 14) {
            HStack(spacing: 10) {
                RoundIcon(symbol: "xmark", label: "Leave game") { confirmLeave = true }
                Spacer(minLength: 0)
                if let deadline = game.deadline { TimerPill(deadline: deadline) }
                Spacer(minLength: 0)
                score(.red, game)
                score(.blue, game)
            }

            if !isEncoder, let clue = game.clue {
                HStack(spacing: 14) {
                    Text(clue.word).font(Theme.type(30)).lineLimit(1).minimumScaleFactor(0.5)
                    Text("\(clue.number)")
                        .font(Theme.type(28))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(Circle().fill(clue.team.color))
                }
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 4).fill(Theme.paper))
                .rotationEffect(.degrees(-1))
                .accessibilityElement(children: .combine)
            }

            BoardView(cards: game.cards, secret: isEncoder, pick: pick, flat: typing, shape: shape) { id in
                guard !isEncoder, store.flash == nil else { return }
                pick = pick == id ? nil : id
            }
            .overlay { if let flash = store.flash { FlashCard(card: flash, turn: game.clue?.team ?? game.turn) } }

            Spacer(minLength: 0)
            if isEncoder { clueForm(game) } else if store.flash == nil { guessForm(game) }
        }
        .padding(16)
        .frame(maxWidth: 620)
        .sensoryFeedback(.selection, trigger: pick)
        .sensoryFeedback(trigger: store.flash) { _, card in
            guard let card else { return nil }
            return card.type == CardType(team: game.clue?.team ?? game.turn) ? .success : .error
        }
        .task(id: store.flash) {
            guard store.flash != nil else { return }
            try? await Task.sleep(for: .seconds(1.3))
            if !Task.isCancelled { store.flash = nil; pick = nil }
        }
    }

    private func score(_ team: TeamColor, _ game: GameState) -> some View {
        HStack(spacing: 5) {
            Image(systemName: CardType(team: team).symbol ?? "").font(.system(size: 11))
            Text("\(game.left(team))").font(Theme.type(22)).contentTransition(.numericText())
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .frame(height: 40)
        .background(RoundedRectangle(cornerRadius: 6).fill(team.color))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(team.name) has \(game.left(team)) left")
    }

    private func clueForm(_ game: GameState) -> some View {
        let problem = GameLogic.problem(with: clue, board: game.cards)
        let most = max(1, min(9, game.left(game.turn)))
        return VStack(spacing: 12) {
            HStack(spacing: 10) {
                TextField("Clue", text: $clue, prompt: Text("One-word clue").foregroundStyle(Color(hex: 0x6E6350)))
                    .font(Theme.type(20))
                    .foregroundStyle(Theme.ink)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($typing)
                    .submitLabel(.done)
                    .padding(.horizontal, 14)
                    .frame(height: 54)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Theme.paper))

                HStack(spacing: 0) {
                    step("minus", "Fewer") { number = max(1, number - 1) }
                    Text("\(min(number, most))").font(Theme.type(24)).foregroundStyle(Theme.paper).frame(width: 30)
                        .contentTransition(.numericText())
                    step("plus", "More") { number = min(most, number + 1) }
                }
                .background(RoundedRectangle(cornerRadius: 6).fill(Theme.desk))
            }
            Button(clue.isEmpty ? "Send clue" : (problem ?? "Send clue")) { store.give(clue, min(number, most)) }
                .buttonStyle(LampButton())
                .disabled(problem != nil)
        }
        .animation(.snappy, value: number)
        .animation(.snappy, value: typing)
    }

    private func step(_ symbol: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 15, weight: .black)).foregroundStyle(Theme.lamp).frame(width: 44, height: 54)
        }
        .accessibilityLabel(label)
    }

    private func guessForm(_ game: GameState) -> some View {
        let word = pick.flatMap { id in game.cards.first { $0.id == id }?.word.uppercased() }
        return HStack(spacing: 10) {
            if game.guessesMade > 0 {
                Button("Stop") { store.endTurn() }.buttonStyle(LampButton.dark).frame(width: 110)
            }
            Button(word.map { "Open \($0)" } ?? "Pick a card") {
                if let pick { store.open(card: pick) }
            }
            .buttonStyle(LampButton())
            .disabled(pick == nil)
        }
    }
}

struct TimerPill: View {
    let deadline: Date
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let left = max(0, Int(deadline.timeIntervalSince(context.date).rounded(.up)))
            Text(String(format: "%d:%02d", left / 60, left % 60))
                .font(Theme.type(24).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(left <= 10 ? Theme.lamp : Theme.paper)
                .accessibilityLabel("\(left) seconds left")
        }
    }
}

struct BoardView: View {
    let cards: [GameCard]
    /// True only for the encoder: colors show on unopened cards.
    let secret: Bool
    var pick: Int?
    /// Shorter cards, so the whole board stays in view above the keyboard.
    var flat = false
    /// Width over height of a card.
    var shape: CGFloat = 0.82
    var onTap: (Int) -> Void = { _ in }

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 5), spacing: 5) {
            ForEach(cards) { card in
                Button { onTap(card.id) } label: { WordCard(card: card, secret: secret, picked: pick == card.id, flat: flat, shape: shape) }
                    .buttonStyle(.plain)
                    .disabled(card.revealed)
                    .accessibilityLabel(label(card))
                    .accessibilityAddTraits(pick == card.id ? .isSelected : [])
            }
        }
        // Wider than the rest of the screen, so the longest words stay readable.
        .padding(.horizontal, -10)
    }

    private func label(_ card: GameCard) -> String {
        guard secret || card.revealed else { return card.word }
        let kind = card.type == .neutral ? "bystander" : card.type.rawValue
        return "\(card.word), \(kind)" + (card.revealed ? ", opened" : "")
    }
}

struct WordCard: View {
    let card: GameCard
    let secret: Bool
    let picked: Bool
    var flat = false
    /// Width over height of a card.
    var shape: CGFloat = 0.82

    var body: some View {
        let colored = secret || card.revealed
        let light = card.type != .neutral
        RoundedRectangle(cornerRadius: 5)
            .fill(colored ? card.type.color : (picked ? Theme.lamp : Theme.paper))
            .shadow(color: .black.opacity(picked ? 0.6 : 0.3), radius: picked ? 6 : 1, y: picked ? 6 : 2)
            .aspectRatio(flat ? 1.7 : shape, contentMode: .fit)
            .overlay {
                Text(card.word.uppercased())
                    .font(Theme.card(17))
                    .lineLimit(1)
                    .minimumScaleFactor(0.45)
                    .foregroundStyle(colored && light ? .white : Theme.ink)
                    .padding(.horizontal, 2)
            }
            .overlay(alignment: .top) {
                if colored, !flat, let symbol = card.type.symbol {
                    Image(systemName: symbol)
                        .font(.system(size: 11, weight: .black))
                        .foregroundStyle(card.type == .assassin ? Theme.lamp : .white.opacity(0.85))
                        .padding(.top, 9)
                }
            }
            .overlay {
                if card.type == .assassin, colored { RoundedRectangle(cornerRadius: 5).stroke(Theme.lamp, lineWidth: 2) }
            }
            .opacity(card.revealed ? 0.38 : 1)
            .offset(y: picked ? -5 : 0)
            .animation(.spring(duration: 0.25, bounce: 0.4), value: picked)
    }
}

/// The opened card, large, for just over a second.
struct FlashCard: View {
    let card: GameCard
    let turn: TeamColor
    @State private var open = false

    var body: some View {
        let light = card.type != .neutral
        VStack(spacing: 16) {
            Text(card.word.uppercased())
                .font(.custom("AmericanTypewriter-CondensedBold", fixedSize: 40))
                .lineLimit(1)
                .minimumScaleFactor(0.4)
            Stamp(text: verdict, color: light ? .white : Theme.ink, size: 28)
        }
        .foregroundStyle(light ? .white : Theme.ink)
        .padding(20)
        .frame(width: 250, height: 290)
        .background(RoundedRectangle(cornerRadius: 12).fill(card.type.color))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(card.type == .assassin ? Theme.lamp : .white.opacity(0.25), lineWidth: 3))
        .shadow(color: .black.opacity(0.7), radius: 24, y: 12)
        .rotation3DEffect(.degrees(open ? 0 : 90), axis: (0, 1, 0))
        .onAppear { withAnimation(.spring(duration: 0.45, bounce: 0.35)) { open = true } }
        .accessibilityElement(children: .combine)
    }

    private var verdict: String {
        switch card.type {
        case .assassin: return "ASSASSIN"
        case .neutral: return "NOBODY"
        default: return card.type == CardType(team: turn) ? "GOT IT" : "THEIRS"
        }
    }
}
