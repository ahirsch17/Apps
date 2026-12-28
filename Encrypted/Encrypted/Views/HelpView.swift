import SwiftUI

/// The rules shown on real cards.
struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("How to play").font(Theme.type(32)).foregroundStyle(Theme.paper).frame(maxWidth: .infinity)

                line("On a TV, both handlers share this phone and everyone else looks at the TV. Without one, you pass the phone.")

                step("One handler on each team sees the secret colors.", cards: [("ORBIT", .green), ("COMET", .green), ("TACO", .purple), ("SECRET", .mole)], secret: true)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        Text("SPACE").font(Theme.type(28))
                        Text("2").font(Theme.type(24)).foregroundStyle(.white).frame(width: 42, height: 42).background(RoundedRectangle(cornerRadius: 6).fill(Theme.green))
                    }
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Theme.paper))
                    line("They give one word, and how many cards it fits.")
                }

                step("Teammates open cards until they miss. They get one extra guess, good for a word they missed earlier.", cards: [("ORBIT", .neutral), ("COMET", .neutral), ("TACO", .neutral), ("SECRET", .neutral)], secret: false)

                VStack(alignment: .leading, spacing: 10) {
                    outcome(.green, "Your color: keep going")
                    outcome(.neutral, "Nobody's: turn over")
                    outcome(.purple, "Theirs: turn over, and it counts for them")
                    outcome(.mole, "The mole: you lose")
                }

                line("Find all your words first to win.")

                Button("Got it") { dismiss() }.buttonStyle(LampButton())
                Text("Inspired by Codenames by Vlaada Chvátil. Not affiliated with Czech Games Edition.")
                    .font(.footnote).foregroundStyle(Theme.dim)
            }
            .padding(24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.night.ignoresSafeArea())
        .presentationDragIndicator(.visible)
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
            line(text)
        }
    }
}
