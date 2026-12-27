import SwiftUI

/// Hands the phone over. Nothing secret is on screen until the right person opens it.
struct PassView: View {
    @EnvironmentObject private var store: GameStore
    let game: GameState

    var body: some View {
        let toEncoder = game.phase == .passToEncoder
        let encoder = game.encoder(game.turn)?.name ?? "\(game.turn.name) encoder"
        VStack(spacing: 22) {
            Spacer()
            Image(systemName: toEncoder ? "key.fill" : "person.2.fill")
                .font(.system(size: 72, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 160, height: 160)
                .background(Circle().fill(.black.opacity(0.2)))
            VStack(spacing: 6) {
                Text("Pass to").font(Theme.type(22)).foregroundStyle(.white)
                Text(toEncoder ? encoder : names)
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
            Button(toEncoder ? "I'm \(encoder)" : "Ready") { store.openPhone() }
                .buttonStyle(LampButton.paper)
        }
        .padding(28)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .background(game.turn.color.ignoresSafeArea())
    }

    private var names: String {
        let names = game.guessers(game.turn).map(\.name)
        return names.isEmpty ? "\(game.turn.name) team" : names.formatted(.list(type: .and))
    }
}
