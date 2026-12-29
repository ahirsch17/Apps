import SwiftUI

/// Earlier clues, in case anyone asks to hear one again.
struct ClueHistoryButton: View {
    let game: GameState
    @State private var showing = false

    var body: some View {
        if !game.clues.isEmpty {
            RoundIcon(symbol: "list.bullet", label: "Clue history") { showing = true }
                .sheet(isPresented: $showing) {
                    ClueHistory(clues: game.clues)
                        .presentationDetents([.medium, .large])
                        .presentationDragIndicator(.visible)
                }
        }
    }
}

struct ClueHistory: View {
    let clues: [Clue]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Clues so far").font(Theme.type(26)).foregroundStyle(Theme.paper)
                ForEach(Array(clues.enumerated().reversed()), id: \.offset) { _, clue in
                    HStack(spacing: 12) {
                        Text(clue.team.name).font(Theme.fixed(16)).foregroundStyle(.white)
                            .frame(width: 64, height: 32)
                            .background(RoundedRectangle(cornerRadius: 5).fill(clue.team.color))
                        Text(clue.word.isEmpty ? "Said aloud" : clue.word).font(Theme.type(20))
                            .lineLimit(1).minimumScaleFactor(0.5)
                        Spacer()
                        Text(clue.label).font(Theme.type(22))
                    }
                    .foregroundStyle(Theme.paper)
                    .accessibilityElement(children: .combine)
                }
                Button("Done") { dismiss() }.buttonStyle(LampButton.dark).padding(.top, 8)
            }
            .padding(24)
        }
        .background(Theme.night.ignoresSafeArea())
    }
}

/// Expert rules: the other handler calls a foul on a clue.
struct FoulButton: View {
    @EnvironmentObject private var store: GameStore
    let game: GameState
    var tint: Color = Theme.paper
    @State private var confirm = false

    var body: some View {
        if game.canFoul {
            Button { confirm = true } label: {
                Text("Call a foul")
                    .font(Theme.type(16))
                    .foregroundStyle(tint)
                    .underline()
                    .frame(minHeight: 36)
                    .contentShape(Rectangle())
            }
            .confirmationDialog("Call a foul on this clue?", isPresented: $confirm, titleVisibility: .visible) {
                Button("End \(game.turn.name)'s turn", role: .destructive) { store.callFoul() }
            } message: {
                Text("No guesses are made, and \(game.turn.opposite.name)'s handler may open one of their own cards first.")
            }
        }
    }
}

/// Tells the handler they may take a bonus card after a foul.
struct BonusNotice: View {
    let game: GameState
    var body: some View {
        Text("Foul called: tap one \(game.turn.name) card to open it free")
            .font(Theme.type(16))
            .foregroundStyle(Theme.lamp)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }
}
