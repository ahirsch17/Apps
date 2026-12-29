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
            ReadyToDeal(title: "Pass this phone around", text: "Split four or more players into two teams. Each team picks a handler to give the clues.") { store.start() }
        }
        .foregroundStyle(Theme.paper)
        .padding(20)
        .frame(maxWidth: 560)
    }
}

/// The last stop before a board, with or without a TV.
struct ReadyToDeal: View {
    @EnvironmentObject private var store: GameStore
    @State private var confirmNew = false
    let title: String
    let text: String
    let deal: () -> Void

    var body: some View {
        GeometryReader { space in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(title).font(Theme.type(38)).fixedSize(horizontal: false, vertical: true)
                    Text(text).font(Theme.type(20)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                    TeamSplit()
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Time for each turn").font(Theme.type(18)).fixedSize(horizontal: false, vertical: true)
                        TimerPicker()
                    }
                    Toggle(isOn: $store.expert) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Expert rules").font(Theme.type(18))
                            Text("Adds 0 and unlimited clues, and fouls for unfair clues.")
                                .font(Theme.type(15)).foregroundStyle(Theme.dim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .tint(Theme.lamp)
                    .accessibilityIdentifier("expertRules")
                }
                .frame(maxWidth: .infinity, minHeight: space.size.height, alignment: .topLeading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        Button("Deal the board") { if store.canContinue { confirmNew = true } else { deal() } }
            .buttonStyle(LampButton())
            .confirmationDialog("Start a new game? The one in progress will be lost.", isPresented: $confirmNew, titleVisibility: .visible) {
                Button("Start new game", role: .destructive, action: deal)
            }
    }
}

/// Optional. Names here never enter the game.
struct TeamSplit: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if store.players.count >= 2 {
                let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 10))
                layout {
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
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 28) { actions }
                    VStack(spacing: 0) { actions }
                }
                .frame(maxWidth: .infinity)
                Text("Just for picking teams. The game doesn't use these names.")
                    .font(Theme.type(15)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
            } else {
                QuietButton("Split teams at random", action: openTeams).frame(maxWidth: .infinity)
            }
        }
    }

    @ViewBuilder private var actions: some View {
        QuietButton("Shuffle again") { withAnimation(.spring) { Roster.shuffle(&store.players) } }
        QuietButton("Change names", action: openTeams)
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
    @Environment(\.dynamicTypeSize) private var typeSize
    private let timers: [(String, Int?)] = [("No timer", nil), ("1 min", 60), ("2 min", 120), ("3 min", 180)]

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: typeSize.isAccessibilitySize ? 2 : 4), spacing: 8) {
            ForEach(timers, id: \.0) { title, seconds in
                let on = store.turnSeconds == seconds
                Button { store.turnSeconds = seconds } label: {
                    Text(title)
                        .font(Theme.type(15))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundStyle(on ? Theme.ink : Theme.paper)
                        .padding(.horizontal, 4)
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
