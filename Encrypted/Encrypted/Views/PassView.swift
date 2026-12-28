import SwiftUI

/// Hands the phone over. Nothing secret is on screen until the right person opens it.
struct PassView: View {
    @EnvironmentObject private var store: GameStore
    let game: GameState

    var body: some View {
        let toEncoder = game.phase == .passToEncoder
        let receiver = toEncoder ? "\(game.turn.name)'s handler" : "\(game.turn.name) team"
        VStack(spacing: 22) {
            Spacer()
            Image("\(game.turn.rawValue)\(toEncoder ? 4 : 0)")
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
            VStack(spacing: 6) {
                Text("Pass to").font(Theme.type(22)).foregroundStyle(.white)
                Text(receiver)
                    .font(Theme.type(44))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(.white)
            }
            if toEncoder {
                Text("Everyone else, look away").font(Theme.type(17)).foregroundStyle(.white)
            }
            Spacer()
            Button(toEncoder ? "I'm \(receiver)" : "Ready") { store.openPhone() }
                .buttonStyle(LampButton.paper)
        }
        .padding(28)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .background(game.turn.color.ignoresSafeArea())
    }
}
