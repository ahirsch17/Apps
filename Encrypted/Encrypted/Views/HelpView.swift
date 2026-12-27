import SwiftUI

/// The rules shown on real cards.
struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text("How to play").font(Theme.type(32)).foregroundStyle(Theme.paper).frame(maxWidth: .infinity)

                step("One player on each team sees the secret colors.", cards: [("MOON", .red), ("ROCKET", .red), ("BANK", .blue), ("KNIFE", .assassin)], secret: true)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 12) {
                        Text("SPACE").font(Theme.type(28))
                        Text("2").font(Theme.type(24)).foregroundStyle(.white).frame(width: 42, height: 42).background(Circle().fill(Theme.red))
                    }
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 4).fill(Theme.paper))
                    .rotationEffect(.degrees(-1.5))
                    line("They give one word, and how many cards it fits.")
                }

                step("Teammates open the cards they think match. You get one extra try.", cards: [("MOON", .neutral), ("ROCKET", .neutral), ("BANK", .neutral), ("KNIFE", .neutral)], secret: false)

                VStack(alignment: .leading, spacing: 10) {
                    outcome(.red, "Your color: keep going")
                    outcome(.neutral, "Nobody's: turn over")
                    outcome(.blue, "Theirs: turn over, and it counts for them")
                    outcome(.assassin, "Assassin: you lose")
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
            RoundedRectangle(cornerRadius: 5).fill(type.color)
                .overlay { if let symbol = type.symbol { Image(systemName: symbol).font(.system(size: 14, weight: .black)).foregroundStyle(type == .assassin ? Theme.lamp : .white) } }
                .overlay { if type == .assassin { RoundedRectangle(cornerRadius: 5).stroke(Theme.lamp, lineWidth: 2) } }
                .frame(width: 38, height: 46)
            line(text)
        }
    }
}
