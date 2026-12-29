import SwiftUI

/// Hands the phone over. Nothing secret is on screen until the right person opens it.
struct PassView: View {
    @EnvironmentObject private var store: GameStore
    let game: GameState
    var leave: () -> Void = {}
    var help: () -> Void = {}

    var body: some View {
        let toEncoder = game.phase == .passToEncoder
        let receiver = toEncoder ? "\(game.turn.name)'s handler" : "\(game.turn.name) team"
        VStack(spacing: 16) {
            HStack {
                Button(action: leave) {
                    Image(systemName: "xmark").font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                        .frame(width: 44, height: 44).background(Circle().fill(.black.opacity(0.2)))
                }
                .accessibilityLabel("Leave game")
                Button(action: help) {
                    Image(systemName: "info.circle").font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                        .frame(width: 44, height: 44).background(Circle().fill(.black.opacity(0.2)))
                }
                .accessibilityLabel("How to play")
                Spacer()
            }
            Spacer(minLength: 0)
            Image("\(game.turn.rawValue)\(toEncoder ? 4 : 0)")
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .accessibilityHidden(true)
            VStack(spacing: 6) {
                Text("Pass to").font(Theme.type(22)).foregroundStyle(.white)
                Text(receiver)
                    .font(Theme.type(44))
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(.white)
            }
            Text(toEncoder ? "Everyone else, look away" : "Your handler has given a clue")
                .font(Theme.type(17)).foregroundStyle(.white).multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if game.canFoul, let clue = game.clue {
                Text("\(clue.word) \(clue.label)").font(Theme.type(22)).foregroundStyle(.white)
                FoulButton(game: game, tint: .white)
            }
            Button(toEncoder ? "I'm \(receiver)" : "Ready") { store.openPhone() }
                .buttonStyle(LampButton.paper)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .background(game.turn.color.ignoresSafeArea())
    }
}
