import SwiftUI

/// Splits a group at random. Optional, and the game never reads it.
struct TeamsView: View {
    @EnvironmentObject private var store: GameStore
    @State private var newName = ""
    @FocusState private var typing: Bool

    var body: some View {
        let full = store.players.count >= Roster.maximum
        VStack(spacing: 16) {
            HStack {
                RoundIcon(symbol: "chevron.left", label: "Back") { leave() }
                Spacer()
                Text("Random teams").font(Theme.type(24)).foregroundStyle(Theme.paper)
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }

            HStack(spacing: 10) {
                TextField("Name", text: $newName, prompt: Text("Add a name").foregroundStyle(Color(hex: 0x5D6B7C)))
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
                        .foregroundStyle(Theme.paper)
                        .frame(width: 52, height: 52)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Theme.desk))
                }
                .accessibilityLabel("Add name")
            }
            .disabled(full)
            .opacity(full ? 0.4 : 1)

            ScrollView {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(TeamColor.allCases, id: \.self) { list($0) }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)

            Button("Shuffle") { typing = false; withAnimation(.spring) { Roster.shuffle(&store.players) } }
                .buttonStyle(LampButton.dark)
                .disabled(store.players.count < 2)
            Button(store.teamsReturn == .home ? "Done" : "Use these teams") { leave() }
                .buttonStyle(LampButton())
                .disabled(store.players.count < 2)
        }
        .padding(20)
        .frame(maxWidth: 560)
    }

    private func list(_ team: TeamColor) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(team.name).font(Theme.type(22)).foregroundStyle(.white).padding(.leading, 4)
            ForEach(store.players.filter { $0.team == team }) { player in
                HStack(spacing: 0) {
                    Text(player.name).font(Theme.type(18)).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                    Button { withAnimation(.spring) { store.players.removeAll { $0.id == player.id } } } label: {
                        Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).frame(width: 44, height: 48)
                    }
                    .accessibilityLabel("Remove \(player.name)")
                }
                .foregroundStyle(Theme.ink)
                .padding(.leading, 12)
                .background(RoundedRectangle(cornerRadius: 4).fill(Theme.paper))
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: 170, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 10).fill(team.color))
    }

    /// Leaving shuffles, so the teams are random even if nobody tapped Shuffle.
    private func leave() {
        typing = false
        if store.players.count >= 2 { Roster.shuffle(&store.players) }
        store.screen = store.teamsReturn
    }

    private func add() {
        let name = String(newName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(14))
        guard !name.isEmpty else { typing = false; return }
        withAnimation(.spring) { Roster.add(name, to: &store.players) }
        newName = ""
        typing = store.players.count < Roster.maximum
    }
}
