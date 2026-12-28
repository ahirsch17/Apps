import SwiftUI

/// Gets the board onto the TV, then deals.
struct TVSetupView: View {
    @EnvironmentObject private var store: GameStore
    @EnvironmentObject private var tv: TVLink

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                RoundIcon(symbol: "chevron.left", label: "Back") { store.screen = .home }
                Spacer()
            }
            if tv.showing {
                VStack(alignment: .leading, spacing: 18) {
                    Text("The TV is ready").font(Theme.type(38))
                    Text("Both codemasters sit together with this phone. Keep it away from everyone else.").font(Theme.type(20)).foregroundStyle(Theme.dim)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer()
                Text("Time for each turn").font(Theme.type(18)).frame(maxWidth: .infinity, alignment: .leading)
                TimerPicker()
                Button("Deal the board") { store.startOnTV() }.buttonStyle(LampButton())
            } else {
                ScrollView { ConnectSteps(title: "Put the board on your TV") }.scrollBounceBehavior(.basedOnSize)
            }
        }
        .foregroundStyle(Theme.paper)
        .padding(20)
        .frame(maxWidth: 560)
        .animation(.snappy, value: tv.showing)
    }
}

private struct ConnectSteps: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(title).font(Theme.type(38)).fixedSize(horizontal: false, vertical: true)
            step(1, "Swipe down from the top right corner of your phone.")
            step(2, "Tap Screen Mirroring and pick your TV.")
            step(3, "Come back here. The TV shows the board, and only this phone shows the colors.")
            Text("Works with Apple TV and TVs with AirPlay, or a cable from the phone to the TV.")
                .font(Theme.type(16)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text("\(number)").font(Theme.fixed(26)).foregroundStyle(Theme.ink)
                .frame(width: 42, height: 42).background(RoundedRectangle(cornerRadius: 6).fill(Theme.lamp))
            Text(text).font(Theme.type(20)).fixedSize(horizontal: false, vertical: true).padding(.top, 5)
        }
        .accessibilityElement(children: .combine)
    }
}

/// The key both codemasters share. Drawn only while the TV is showing the board.
struct TVKeyView: View {
    @EnvironmentObject private var store: GameStore
    @EnvironmentObject private var tv: TVLink
    @State private var pick: Int?
    @State private var clue = ""
    @State private var number = 2
    @State private var confirmLeave = false
    @FocusState private var typing: Bool
    private let clock = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    var body: some View {
        Group {
            if let game = store.game {
                if game.phase == .over, store.flash == nil {
                    result(game)
                } else if tv.keyIsSafe {
                    // No fade: the key must be gone the moment it isn't safe.
                    key(game).transition(.identity)
                } else {
                    covered.transition(.identity)
                }
            }
        }
        .onReceive(clock) { _ in store.tick() }
        .onChange(of: tv.keyIsSafe) { _, safe in store.tv(showing: safe); if !safe { typing = false } }
        .onAppear { store.tv(showing: tv.keyIsSafe) }
        .onDisappear { store.tv(showing: false) }
        .onChange(of: store.game?.clues.count) { _, _ in pick = nil }
        .onChange(of: store.game?.turn) { _, _ in pick = nil; clue = ""; number = 2; typing = false }
        .confirmationDialog("Leave the game? You can continue it later.", isPresented: $confirmLeave, titleVisibility: .visible) {
            Button("Leave") { store.screen = .home }
        }
        .task(id: store.flash) {
            guard let flash = store.flash else { return }
            try? await Task.sleep(for: .seconds(flash.type == .assassin ? 4 : 2.9))
            if !Task.isCancelled { store.closeFlash(resume: tv.keyIsSafe); pick = nil }
        }
    }

    private var covered: some View {
        VStack(spacing: 18) {
            HStack { RoundIcon(symbol: "xmark", label: "Leave game") { confirmLeave = true }; Spacer() }
            ScrollView { ConnectSteps(title: "The colors are hidden until the TV is back") }.scrollBounceBehavior(.basedOnSize)
        }
        .foregroundStyle(Theme.paper)
        .padding(20)
        .frame(maxWidth: 560)
    }

    private func key(_ game: GameState) -> some View {
        let turn = store.flash == nil ? game.turn : (game.clue?.team ?? game.turn)
        let clueTime = game.phase == .clue && store.flash == nil
        return VStack(spacing: 12) {
            HStack {
                RoundIcon(symbol: "xmark", label: "Leave game") { confirmLeave = true }
                Spacer()
                if let deadline = game.deadline { TimerPill(deadline: deadline) }
            }
            Text(clueTime ? "\(turn.name), give a clue out loud" : "Tap the word \(turn.name) calls out")
                .font(Theme.type(24))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(RoundedRectangle(cornerRadius: 6).fill(turn.color))

            PhoneOnly {
                Grid(horizontalSpacing: 4, verticalSpacing: 4) {
                    ForEach(0..<5, id: \.self) { row in
                        GridRow { ForEach(0..<5, id: \.self) { cell(game.cards[row * 5 + $0], game, canPick: !clueTime) } }
                    }
                }
            }
            .padding(.horizontal, -8)

            if clueTime { clueForm(game) } else { guessForm(game) }
        }
        .foregroundStyle(Theme.paper)
        .padding(16)
        .frame(maxWidth: 620)
        .sensoryFeedback(.selection, trigger: pick)
    }

    private func cell(_ card: GameCard, _ game: GameState, canPick: Bool) -> some View {
        let picked = pick == card.id
        return Button { if canPick, store.flash == nil { pick = picked ? nil : card.id } } label: {
            Color.clear
                .overlay {
                    if card.revealed { Image(game.face(card)).resizable().scaledToFill().opacity(0.45) } else { card.type.color }
                }
                .overlay {
                    if !card.revealed {
                        Text(card.word.uppercased())
                            .font(Theme.fixed(21))
                            .lineLimit(1)
                            .minimumScaleFactor(0.45)
                            .foregroundStyle(card.type == .neutral ? Theme.ink : .white)
                            .padding(.horizontal, 3)
                    }
                }
                .overlay(alignment: .top) {
                    if !card.revealed, let label = card.type.label {
                        Text(label).font(.custom(Theme.semibold, fixedSize: 14)).foregroundStyle(.white).padding(.top, 5)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay {
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(picked ? Theme.lamp : card.type == .assassin && !card.revealed ? .white : .clear, lineWidth: picked ? 5 : 2)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(card.revealed)
        .accessibilityLabel("\(card.word), \(card.type == .neutral ? "bystander" : card.type.rawValue)" + (card.revealed ? ", opened" : ""))
        .accessibilityAddTraits(picked ? .isSelected : [])
    }

    private func clueForm(_ game: GameState) -> some View {
        // Said out loud, so typing it is only for the TV to remember.
        let problem = clue.trimmingCharacters(in: .whitespaces).isEmpty ? nil : GameLogic.problem(with: clue, board: game.cards)
        let most = max(1, min(9, game.left(game.turn)))
        return VStack(spacing: 10) {
            HStack(spacing: 10) {
                TextField("Clue", text: $clue, prompt: Text("Show it on the TV").foregroundStyle(Color(hex: 0x5D6B7C)))
                    .font(Theme.type(19))
                    .foregroundStyle(Theme.ink)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($typing)
                    .submitLabel(.done)
                    .padding(.horizontal, 14)
                    .frame(height: 54)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Theme.paper))
                NumberStepper(number: $number, most: most)
            }
            Button(problem ?? "Start guessing") { store.give(clue, min(number, most)) }
                .buttonStyle(LampButton())
                .disabled(problem != nil)
        }
    }

    private func guessForm(_ game: GameState) -> some View {
        let word = pick.flatMap { id in game.cards.first { $0.id == id }?.word.uppercased() }
        return HStack(spacing: 10) {
            Button("End turn") { store.endTurn() }.buttonStyle(LampButton.dark).frame(width: 120).disabled(game.guessesMade == 0)
            Button(word.map { "Open \($0)" } ?? "Pick a card") { if let pick { store.open(card: pick) } }
                .buttonStyle(LampButton())
                .disabled(pick == nil)
        }
        .disabled(store.flash != nil)
    }

    private func result(_ game: GameState) -> some View {
        let winner = game.winner ?? .red
        return VStack(spacing: 14) {
            Spacer()
            Text("\(winner.name) wins").font(Theme.fixed(72)).lineLimit(1).minimumScaleFactor(0.6)
            Text("Hand the phone to the next two codemasters.").font(Theme.type(20)).multilineTextAlignment(.center)
            Spacer()
            Button("Deal again") { store.startOnTV() }.buttonStyle(LampButton.paper).disabled(!tv.showing)
            Button("Home") { store.screen = .home }.buttonStyle(LampButton(face: .black.opacity(0.25), text: .white))
        }
        .foregroundStyle(.white)
        .padding(24)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .background(winner.color.ignoresSafeArea())
    }
}
