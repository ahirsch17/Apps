import SwiftUI

struct GameView: View {
    @EnvironmentObject private var store: GameStore
    @State private var pick: Int?
    @State private var clue = ""
    @State private var number = 2
    @State private var confirmLeave = false
    @State private var showHelp = false
    @FocusState private var typing: Bool
    var body: some View {
        Group {
            if let game = store.game {
                if store.flash == nil, game.phase == .passToEncoder || game.phase == .passToTeam {
                    PassView(game: game, leave: { confirmLeave = true }, help: { showHelp = true }).id(game.phase).transition(.move(edge: .bottom))
                } else if store.flash == nil, game.phase == .over {
                    ResultView(game: game).transition(.opacity)
                } else {
                    table(game).frame(maxWidth: .infinity)
                        // The board needs the room; its words are sized by the cards anyway.
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                }
            }
        }
        .animation(.spring(duration: 0.45, bounce: 0.15), value: store.game?.phase)
        .animation(.spring(duration: 0.45, bounce: 0.15), value: store.flash)
        .task { await store.runClock() }
        .onChange(of: store.game?.phase) { _, _ in pick = nil; clue = ""; number = 2; typing = false }
        .sheet(isPresented: $showHelp) { HelpView() }
        .confirmationDialog("Leave the game? You can continue it later.", isPresented: $confirmLeave, titleVisibility: .visible) {
            Button("Leave") { store.leaveGame() }
        }
    }

    private func table(_ game: GameState) -> some View {
        let isEncoder = game.phase == .clue
        return VStack(spacing: 12) {
            HStack(spacing: 10) {
                RoundIcon(symbol: "xmark", label: "Leave game") { confirmLeave = true }
                RoundIcon(symbol: "info.circle", label: "How to play") { showHelp = true }
                ClueHistoryButton(game: game)
                Spacer(minLength: 0)
                if let deadline = game.deadline { TimerPill(deadline: deadline) }
                Spacer(minLength: 0)
                score(.green, game)
                score(.purple, game)
            }

            if !isEncoder, let clue = game.clue {
                HStack(spacing: 14) {
                    Text(clue.word).font(Theme.type(30)).lineLimit(1).minimumScaleFactor(0.5)
                    Text(clue.label)
                        .font(Theme.type(28))
                        .foregroundStyle(.white)
                        .frame(width: 48, height: 48)
                        .background(RoundedRectangle(cornerRadius: 6).fill(clue.team.color))
                }
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 6).fill(Theme.paper))
                .accessibilityElement(children: .combine)
                GeometryReader { space in
                    let count = CGFloat(GuessMarks.count(clue, right: game.guessesMade))
                    GuessMarks(clue: clue, right: game.rightGuesses(turningOver: store.flash != nil), size: min(28, space.size.width / (count * 1.22)))
                        .frame(width: space.size.width, height: space.size.height)
                }
                .frame(height: 28)
            } else if isEncoder, game.hasFoulBonus {
                BonusNotice(game: game)
            } else if isEncoder, !typing {
                Text("\(game.turn.name) handler: give a one-word clue and how many cards it fits")
                    .font(Theme.type(16)).foregroundStyle(Theme.dim).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Cards fill whatever height is left, so the buttons under the board stay on screen.
            GeometryReader { space in
                let width = (space.size.width + 20 - 16) / 5
                let height = max(1, (space.size.height - 20) / 5)
                BoardView(game: game, secret: isEncoder, pick: pick, flat: typing, shape: min(2.4, max(0.82, width / height))) { id in
                    if isEncoder {
                        if game.hasFoulBonus { store.claimBonus(id) }
                        return
                    }
                    guard store.flash == nil else { return }
                    pick = pick == id ? nil : id
                }
                .frame(width: space.size.width, height: space.size.height, alignment: .top)
                .overlay { if let flash = store.flash { FlashCard(card: flash, face: game.face(flash), turn: game.clue?.team ?? game.turn) } }
            }
            .layoutPriority(-1)

            if isEncoder { clueForm(game) } else { guessForm(game).opacity(store.flash == nil ? 1 : 0).disabled(store.flash != nil) }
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
            try? await Task.sleep(for: .seconds(1.3 * Pace.reveal))
            if !Task.isCancelled { store.flash = nil; pick = nil }
        }
    }

    private func score(_ team: TeamColor, _ game: GameState) -> some View {
        HStack(spacing: 5) {
            Text(team.name).font(Theme.type(15))
            Text("\(game.left(team))").font(Theme.type(22)).contentTransition(.numericText())
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .frame(minHeight: 40)
        .background(RoundedRectangle(cornerRadius: 6).fill(team.color))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(team.name) has \(game.left(team)) left")
    }

    private func clueForm(_ game: GameState) -> some View {
        let problem = GameLogic.problem(with: clue, board: game.cards)
        let most = max(1, min(9, game.left(game.turn)))
        return VStack(spacing: 12) {
            HStack(spacing: 10) {
                TextField("Clue", text: $clue, prompt: Text("One-word clue").foregroundStyle(Color(hex: 0x5D6B7C)))
                    .font(Theme.type(20))
                    .foregroundStyle(Theme.ink)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($typing)
                    .submitLabel(.done)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 54)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Theme.paper))

                NumberStepper(number: $number, most: most, expert: game.isExpert)
            }
            Button(clue.isEmpty ? "Send clue" : (problem ?? "Send clue")) { store.give(clue, min(number, most)) }
                .buttonStyle(LampButton())
                .disabled(problem != nil)
        }
        .animation(.snappy, value: typing)
    }

    private func guessForm(_ game: GameState) -> some View {
        let word = pick.flatMap { id in game.cards.first { $0.id == id }?.word.uppercased() }
        return HStack(spacing: 10) {
            if game.guessesMade > 0 {
                Button("End turn") { store.endTurn() }.buttonStyle(LampButton.dark).frame(width: 120)
            }
            Button(word.map { "Open \($0)" } ?? "Pick a card") {
                if let pick { store.open(card: pick) }
            }
            .buttonStyle(LampButton())
            .disabled(pick == nil)
        }
    }
}

/// How far a team is through its guesses: one mark for each word in the clue, then the extra one.
struct GuessMarks: View {
    let clue: Clue
    let right: Int
    let size: CGFloat

    static func count(_ clue: Clue, right: Int) -> Int {
        clue.isUnlimited ? min(10, max(right, 1)) : clue.number + 1
    }

    var body: some View {
        if clue.isUnlimited {
            HStack(spacing: size * 0.22) {
                ForEach(0..<Self.count(clue, right: right), id: \.self) { index in
                    RoundedRectangle(cornerRadius: size * 0.16)
                        .fill(index < right ? clue.team.color : .clear)
                        .strokeBorder(index < right ? .clear : Theme.paper.opacity(0.6),
                                      style: StrokeStyle(lineWidth: size * 0.07, dash: [size * 0.16, size * 0.12]))
                        .frame(width: size, height: size)
                        .overlay {
                            if index < right { Image(systemName: "checkmark").font(.system(size: size * 0.5, weight: .black)).foregroundStyle(.white) }
                        }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(right) right, no guess limit")
        } else {
            limited
        }
    }

    private var limited: some View {
        HStack(spacing: size * 0.22) {
            ForEach(0...clue.number, id: \.self) { index in
                let done = index < right
                let extra = index == clue.number
                RoundedRectangle(cornerRadius: size * 0.16)
                    .fill(done ? clue.team.color : .clear)
                    .strokeBorder(done ? .clear : Theme.paper.opacity(extra ? 0.6 : 1),
                                  style: StrokeStyle(lineWidth: size * 0.07, dash: extra && !done ? [size * 0.16, size * 0.12] : []))
                    .frame(width: size, height: size)
                    .overlay {
                        if done { Image(systemName: "checkmark").font(.system(size: size * 0.5, weight: .black)).foregroundStyle(.white) }
                        else if extra { Text("+1").font(Theme.fixed(size * 0.52)).foregroundStyle(Theme.paper) }
                    }
            }
        }
        .animation(.spring(duration: 0.4, bounce: 0.3), value: right)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(right) right, \(clue.number + 1 - right) guesses left")
    }
}

struct NumberStepper: View {
    @Binding var number: Int
    let most: Int
    var expert = false

    var body: some View {
        let shown = min(number, most)
        HStack(spacing: 0) {
            step("minus", "Fewer") { number = max(expert ? Clue.unlimited : 1, shown - 1) }
            Text(shown == Clue.unlimited ? "∞" : "\(shown)").font(Theme.fixed(28)).foregroundStyle(Theme.paper).frame(width: 30)
                .contentTransition(.numericText())
                .accessibilityLabel(shown == Clue.unlimited ? "Unlimited cards" : "\(shown) cards")
            step("plus", "More") { number = min(most, min(number, most) + 1) }
        }
        .background(RoundedRectangle(cornerRadius: 6).fill(Theme.desk))
        .animation(.snappy, value: number)
    }

    private func step(_ symbol: String, _ label: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 15, weight: .black)).foregroundStyle(Theme.lamp).frame(width: 44, height: 54)
        }
        .accessibilityLabel(label)
    }
}

struct TimerPill: View {
    let deadline: Date
    /// A set size for the TV; on the phone it follows the reader's text size.
    var size: CGFloat?
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let left = max(0, Int(deadline.timeIntervalSince(context.date).rounded(.up)))
            Text(String(format: "%d:%02d", left / 60, left % 60))
                .font((size.map { Theme.fixed($0) } ?? Theme.type(24)).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(left <= 10 ? Theme.lamp : Theme.paper)
                .accessibilityLabel("\(left) seconds left")
        }
    }
}

struct BoardView: View {
    let game: GameState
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
            ForEach(game.cards) { card in
                Button { onTap(card.id) } label: { WordCard(card: card, face: game.face(card), secret: secret, picked: pick == card.id, flat: flat, shape: shape) }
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
        let kind = card.type == .neutral ? "civilian" : card.type.rawValue
        return "\(card.word), \(kind)" + (card.revealed ? ", opened" : "")
    }
}

struct WordCard: View {
    let card: GameCard
    /// The drawing it turns into once opened.
    var face: String?
    let secret: Bool
    let picked: Bool
    var flat = false
    /// Width over height of a card.
    var shape: CGFloat = 0.82

    var body: some View {
        let colored = secret || card.revealed
        RoundedRectangle(cornerRadius: 4)
            .fill(colored ? card.type.color : (picked ? Theme.lamp : Theme.paper))
            .aspectRatio(flat ? max(1.7, shape) : shape, contentMode: .fit)
            .overlay {
                if card.revealed, let face {
                    Color.clear.overlay { Image(face).resizable().scaledToFill().accessibilityHidden(true) }.clipped()
                }
            }
            .overlay {
                if !card.revealed || face == nil {
                    // The color word sits above the card word, so a short card cannot stack them on top of each other.
                    VStack(spacing: 0) {
                        if secret, !card.revealed, let label = card.type.label {
                            Text(label)
                                .font(.custom(Theme.semibold, fixedSize: flat || shape > 1.4 ? 9 : 12))
                                .foregroundStyle(card.type == .neutral ? Theme.ink : .white)
                                .lineLimit(1)
                                .minimumScaleFactor(0.5)
                                .padding(.top, flat ? 1 : 3)
                        }
                        CardWord(word: card.word)
                            .foregroundStyle(colored && card.type != .neutral ? .white : Theme.ink)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .overlay {
                if card.type == .mole, colored { RoundedRectangle(cornerRadius: 4).strokeBorder(.white, lineWidth: 2) }
            }
            .opacity(secret && card.revealed ? 0.45 : 1)
            .offset(y: picked ? -4 : 0)
            .animation(.spring(duration: 0.25, bounce: 0.3), value: picked)
    }
}

/// The opened card, large, for just over a second.
struct FlashCard: View {
    let card: GameCard
    let face: String
    let turn: TeamColor
    @State private var open = false

    var body: some View {
        Image(face)
            .resizable()
            .scaledToFill()
            .frame(width: 300, height: 260)
            .overlay(alignment: .bottom) {
                VStack(spacing: 0) {
                    Text(card.word.uppercased()).font(Theme.fixed(26)).lineLimit(1).minimumScaleFactor(0.4)
                    Text(verdict).font(Theme.fixed(34)).lineLimit(1).minimumScaleFactor(0.4)
                }
                .foregroundStyle(card.type == .neutral ? Theme.ink : .white)
                .padding(10)
                .frame(maxWidth: .infinity)
                .background(card.type.color)
            }
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .shadow(color: .black.opacity(0.6), radius: 24, y: 12)
            .rotation3DEffect(.degrees(open ? 0 : 90), axis: (0, 1, 0))
            .onAppear { withAnimation(.spring(duration: 0.45, bounce: 0.3)) { open = true } }
            .accessibilityElement(children: .combine)
    }

    private var verdict: String {
        switch card.type {
        case .mole: return "The mole"
        case .neutral: return "Just a civilian"
        default: return card.type == CardType(team: turn) ? "\(turn.name) found an agent" : "Works for \(turn.opposite.name)"
        }
    }
}
