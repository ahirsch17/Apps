import SwiftUI

struct SetupView: View {
    @EnvironmentObject private var store: GameStore
    @State private var newName = ""
    @FocusState private var typing: Bool

    private let timers: [(String, Int?)] = [("No timer", nil), ("1 min", 60), ("2 min", 120), ("3 min", 180)]

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                RoundIcon(symbol: "chevron.left", label: "Back") { store.screen = .home }
                Spacer()
                Text("Who's playing?").font(Theme.type(24)).foregroundStyle(Theme.paper)
                Spacer()
                RoundIcon(symbol: "shuffle", label: "Shuffle teams") { withAnimation(.spring) { Roster.shuffle(&store.players) } }
                    .disabled(store.players.count < 2)
            }

            HStack(spacing: 10) {
                TextField("Name", text: $newName, prompt: Text("Add a name").foregroundStyle(Color(hex: 0x6E6350)))
                    .font(Theme.type(19))
                    .foregroundStyle(Theme.ink)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .focused($typing)
                    .submitLabel(.next)
                    .onSubmit(add)
                    .padding(.horizontal, 14)
                    .frame(height: 52)
                    .background(RoundedRectangle(cornerRadius: 6).fill(Theme.paper))
                Button(action: add) {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .black))
                        .foregroundStyle(Theme.ink)
                        .frame(width: 52, height: 52)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Theme.lamp))
                }
                .accessibilityLabel("Add player")
            }
            .disabled(store.players.count >= Roster.maximum)
            .opacity(store.players.count >= Roster.maximum ? 0.4 : 1)

            ScrollView {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(TeamColor.allCases, id: \.self) { folder($0) }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)

            if !typing {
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

                Button(Roster.isReady(store.players) ? "Start" : "Two on each team to start") { store.start() }
                    .buttonStyle(LampButton())
                    .disabled(!Roster.isReady(store.players))
            }
        }
        .padding(20)
        .frame(maxWidth: 560)
    }

    private func folder(_ team: TeamColor) -> some View {
        let members = store.players.filter { $0.team == team }
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Image(systemName: CardType(team: team).symbol ?? "").font(.system(size: 12))
                Text(team.name).font(Theme.type(18))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .frame(height: 38)
            .background(UnevenRoundedRectangle(topLeadingRadius: 10, topTrailingRadius: 10).fill(team.color))

            VStack(spacing: 8) {
                ForEach(members) { row($0) }
                if members.count < 2 {
                    ForEach(members.count..<2, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(.white.opacity(0.45), style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                            .frame(height: 50)
                            .accessibilityHidden(true)
                    }
                }
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 190, alignment: .top)
            .background(UnevenRoundedRectangle(bottomLeadingRadius: 10, bottomTrailingRadius: 10, topTrailingRadius: 10).fill(team.color))
        }
    }

    private func row(_ player: Player) -> some View {
        Menu {
            if !player.isEncoder {
                Button("Give the clues", systemImage: "key.fill") { withAnimation { Roster.makeEncoder(player.id, in: &store.players) } }
            }
            Button("Move to \(player.team.opposite.name)", systemImage: "arrow.left.arrow.right") { move(player) }
            Button("Remove", systemImage: "trash", role: .destructive) { remove(player) }
        } label: {
            HStack(spacing: 6) {
                Text(player.name).font(Theme.type(17)).lineLimit(1).minimumScaleFactor(0.6)
                Spacer(minLength: 2)
                if player.isEncoder { Image(systemName: "key.fill").font(.system(size: 14)).foregroundStyle(player.team.color) }
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 10)
            .frame(height: 50)
            .background(RoundedRectangle(cornerRadius: 4).fill(Theme.paper))
        }
        .accessibilityLabel(player.name + (player.isEncoder ? ", gives the clues" : ""))
    }

    private func add() {
        let name = String(newName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(14))
        guard !name.isEmpty, store.players.count < Roster.maximum else { typing = false; return }
        let red = store.players.filter { $0.team == .red }.count
        let team: TeamColor = red <= store.players.count - red ? .red : .blue
        withAnimation(.spring) {
            store.players.append(Player(name: name, team: team, isEncoder: false))
            Roster.fix(&store.players)
        }
        newName = ""
        typing = store.players.count < Roster.maximum
    }

    private func move(_ player: Player) {
        guard let index = store.players.firstIndex(where: { $0.id == player.id }) else { return }
        withAnimation(.spring) {
            store.players[index].team = player.team.opposite
            store.players[index].isEncoder = false
            Roster.fix(&store.players)
        }
    }

    private func remove(_ player: Player) {
        withAnimation(.spring) {
            store.players.removeAll { $0.id == player.id }
            Roster.fix(&store.players)
        }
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
