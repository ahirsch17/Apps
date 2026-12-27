import SwiftUI

struct ResultView: View {
    @EnvironmentObject private var store: GameStore
    let game: GameState
    @State private var landed = false

    var body: some View {
        let winner = game.winner ?? .red
        VStack(spacing: 12) {
            // Scrolls only when large text makes it taller than the phone.
            ScrollView {
                VStack(spacing: 14) {
                    Text("\(winner.name) wins")
                        .font(.custom("AmericanTypewriter-CondensedBold", fixedSize: 56))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: 8).fill(winner.color))
                        .rotationEffect(.degrees(landed ? -3 : 6))
                        .scaleEffect(landed ? 1 : 1.8)
                        .padding(.top, 10)
                    Text(game.ending == .assassin ? "\(winner.opposite.name) opened the assassin." : "Every \(winner.name.lowercased()) word found.")
                        .font(Theme.type(18))
                        .foregroundStyle(Theme.paper)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)

                    BoardView(cards: game.cards.map { var card = $0; card.revealed = false; return card }, secret: true, shape: 1.12)
                        .allowsHitTesting(false)
                }
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)

            VStack(spacing: 12) {
                Button("Play again") { store.start() }.buttonStyle(LampButton())
                HStack(spacing: 10) {
                    Button("Change teams") { store.screen = .setup }.buttonStyle(LampButton.dark)
                    Button("Home") { store.screen = .home }.buttonStyle(LampButton.dark)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 20)
        .frame(maxWidth: 560)
        .onAppear { withAnimation(.spring(duration: 0.5, bounce: 0.4)) { landed = true } }
        .sensoryFeedback(.success, trigger: landed)
    }
}
