import SwiftUI

/// The rules shown on real cards.
struct HelpView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var showAbout = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("How to play").font(Theme.type(32)).foregroundStyle(Theme.paper).frame(maxWidth: .infinity)

                line("With four or more players, split into two teams, Green and Purple. Each team picks one handler to give clues.")

                line("On a TV, both handlers share this phone and everyone else watches the TV. Without a TV, pass the phone around.")

                step("Only the handlers see the secret colors.", cards: [("ORBIT", .green), ("COMET", .green), ("TACO", .purple), ("SECRET", .mole)], secret: true)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        Text("SPACE").font(Theme.type(28))
                        Text("2").font(Theme.fixed(28)).foregroundStyle(.white).frame(width: 42, height: 42).background(RoundedRectangle(cornerRadius: 6).fill(Theme.green))
                    }
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Theme.paper))
                    line("The handler gives a one-word clue and the number of cards it fits. The clue has to be about meaning, and can't be a form or part of any word still showing on the board.")
                }

                step("Teammates open cards one at a time. They get that many guesses plus one extra, which can be used on a clue from an earlier turn.", cards: [("ORBIT", .neutral), ("COMET", .neutral), ("TACO", .neutral), ("SECRET", .neutral)], secret: false)

                VStack(alignment: .leading, spacing: 10) {
                    outcome(.green, "Your agent: keep going")
                    outcome(.neutral, "A civilian: your turn ends")
                    outcome(.purple, "Their agent: your turn ends, and it counts for them")
                    outcome(.mole, "The mole: your team loses")
                }

                line("You can end your turn after at least one guess. Past clues are in the list at the top of the board.")
                line("The team that starts has nine agents and the other has eight. A team wins when all of its agents are open, even if the other team opened the last one. Tap a timer during setup to speed up turns.")
                line("Expert rules: a 0 clue warns teammates away from that idea, and an unlimited clue hides the count. Both allow as many guesses as the team wants. If a clue is unfair, the other handler can call a foul: the turn ends and they may open one of their own cards.")

                Button("Got it") { dismiss() }.buttonStyle(LampButton())
                QuietButton("About & Privacy") { showAbout = true }.frame(maxWidth: .infinity)
            }
            .padding(24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.night.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $showAbout) { AboutView() }
    }

    private func line(_ text: String) -> some View {
        Text(text).font(Theme.type(18)).foregroundStyle(Theme.paper).fixedSize(horizontal: false, vertical: true)
    }

    private func step(_ text: String, cards: [(String, CardType)], secret: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                ForEach(Array(cards.enumerated()), id: \.offset) { index, item in
                    WordCard(card: GameCard(id: index, word: item.0, type: item.1), secret: secret, picked: !secret && index < 2)
                }
            }
            .frame(maxWidth: 320)
            line(text)
        }
        .accessibilityElement(children: .combine)
    }

    private func outcome(_ type: CardType, _ text: String) -> some View {
        HStack(spacing: 14) {
            Image("\(type.rawValue)\(type == .neutral ? 4 : type == .green ? 7 : 0)").resizable().scaledToFill()
                .frame(width: 76, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .accessibilityHidden(true)
            line(text)
        }
    }
}
