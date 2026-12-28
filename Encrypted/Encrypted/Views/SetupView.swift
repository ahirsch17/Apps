import SwiftUI

/// One phone, passed around. Nobody types a name.
struct PhoneSetupView: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                RoundIcon(symbol: "chevron.left", label: "Back") { store.screen = .home }
                Spacer()
            }
            ReadyToDeal(title: "Pass this phone around", text: "Split into two teams. Each team picks a handler to give the clues.") { store.start() }
        }
        .foregroundStyle(Theme.paper)
        .padding(20)
        .frame(maxWidth: 560)
    }
}

/// The last stop before a board, with or without a TV.
struct ReadyToDeal: View {
    let title: String
    let text: String
    let deal: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(title).font(Theme.type(38))
                Text(text).font(Theme.type(20)).foregroundStyle(Theme.dim)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        TeamSplit()
        Text("Time for each turn").font(Theme.type(18)).frame(maxWidth: .infinity, alignment: .leading)
        TimerPicker()
        Button("Deal the board", action: deal).buttonStyle(LampButton())
    }
}

/// Optional. Names here never enter the game.
struct TeamSplit: View {
    @EnvironmentObject private var store: GameStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if store.players.count >= 2 {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(TeamColor.allCases, id: \.self) { team in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(team.name).font(Theme.type(16)).foregroundStyle(.white)
                            Text(names(team)).font(Theme.type(16)).foregroundStyle(.white).fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 8).fill(team.color))
                    }
                }
                .accessibilityElement(children: .combine)
            }
            if store.players.count >= 2 {
                HStack(spacing: 28) {
                    Button("Shuffle again") { withAnimation(.spring) { Roster.shuffle(&store.players) } }
                    Button("Change names") { openTeams() }
                }
                .font(Theme.type(17))
                .foregroundStyle(Theme.paper)
                .frame(maxWidth: .infinity, minHeight: 44)
                Text("Just for picking teams. The game doesn't use these names.")
                    .font(Theme.type(15)).foregroundStyle(Theme.dim)
            } else {
                Button("Split teams at random", action: openTeams)
                    .font(Theme.type(17))
                    .foregroundStyle(Theme.paper)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
        }
    }

    private func openTeams() {
        store.teamsReturn = store.screen
        store.screen = .teams
    }

    private func names(_ team: TeamColor) -> String {
        store.players.filter { $0.team == team }.map(\.name).formatted(.list(type: .and))
    }
}

struct RoundIcon: View {
    let symbol: String
    let label: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.paper)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Theme.desk))
        }
        .accessibilityLabel(label)
    }
}

struct TimerPicker: View {
    @EnvironmentObject private var store: GameStore
    private let timers: [(String, Int?)] = [("No timer", nil), ("1 min", 60), ("2 min", 120), ("3 min", 180)]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(timers, id: \.0) { title, seconds in
                let on = store.turnSeconds == seconds
                Button { store.turnSeconds = seconds } label: {
                    Text(title)
                        .font(Theme.type(15))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(on ? Theme.ink : Theme.paper)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(RoundedRectangle(cornerRadius: 6).fill(on ? Theme.paper : Theme.desk))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .sensoryFeedback(.selection, trigger: store.turnSeconds)
    }
}
