import SwiftUI

/// Splits a group at random. Optional, and the game never reads it.
struct TeamsView: View {
    @EnvironmentObject private var store: GameStore
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var newName = ""
    /// True once the current names have been shuffled, so leaving keeps the teams on screen.
    @State private var shuffled = false
    @FocusState private var typing: Bool

    var body: some View {
        let full = store.players.count >= Roster.maximum
        VStack(spacing: 14) {
            HStack {
                RoundIcon(symbol: "chevron.left", label: "Back") { leave() }
                Text("Random teams").font(Theme.type(24)).foregroundStyle(Theme.paper)
                    .lineLimit(1).minimumScaleFactor(0.5).frame(maxWidth: .infinity)
                Color.clear.frame(width: 44, height: 44)
            }

            HStack(spacing: 10) {
                TextField("Name", text: $newName, prompt: Text(full ? "Up to \(Roster.maximum) names" : "Add a name").foregroundStyle(Color(hex: 0x5D6B7C)))
                    .font(Theme.type(19))
                    .foregroundStyle(Theme.ink)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .focused($typing)
                    .submitLabel(.next)
                    .onSubmit(add)
                    .onChange(of: newName) { _, name in if name.count > Roster.longestName { newName = String(name.prefix(Roster.longestName)) } }
                    .padding(.horizontal, 14)
                    .frame(minHeight: 52)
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
                VStack(alignment: .leading, spacing: 12) {
                    if store.players.count < 2 {
                        Text("Add at least two names. They're only used to pick teams and aren't saved.")
                            .font(Theme.type(16)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
                    }
                    let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 12)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
                    layout {
                        ForEach(TeamColor.allCases, id: \.self) { list($0) }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)

            Button("Shuffle") {
                typing = false
                withAnimation(.spring) { Roster.shuffle(&store.players) }
                shuffled = true
            }
            .buttonStyle(LampButton.dark)
            .disabled(store.players.count < 2)
            Button(store.teamsReturn == .home ? "Done" : "Use these teams") { leave() }
                .buttonStyle(LampButton())
                .disabled(store.players.count + (newName.trimmingCharacters(in: .whitespaces).isEmpty ? 0 : 1) < 2)
        }
        .padding(20)
        .frame(maxWidth: 560)
        .onAppear { shuffled = store.players.count >= 2 }
    }

    private func list(_ team: TeamColor) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(team.name).font(Theme.type(22)).foregroundStyle(.white).padding(.leading, 4)
            ForEach(store.players.filter { $0.team == team }) { player in
                HStack(spacing: 0) {
                    Text(player.name).font(Theme.type(18)).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                    Button { withAnimation(.spring) { Roster.remove(player.id, from: &store.players) } } label: {
                        Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).frame(width: 44, height: 48)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Remove \(player.name)")
                }
                .foregroundStyle(Theme.ink)
                .padding(.leading, 12)
                .background(RoundedRectangle(cornerRadius: 4).fill(Theme.paper))
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 0 : 170, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 10).fill(team.color))
    }

    /// Leaving shuffles any new names, so the teams are random even if nobody tapped Shuffle.
    private func leave() {
        typing = false
        addPending()
        if store.players.count >= 2, !shuffled { Roster.shuffle(&store.players) }
        store.screen = store.teamsReturn
    }

    private func add() {
        guard addPending() else { typing = false; return }
        typing = store.players.count < Roster.maximum
    }

    @discardableResult
    private func addPending() -> Bool {
        var added = false
        withAnimation(.spring) { added = Roster.add(newName, to: &store.players) }
        if added { newName = ""; shuffled = false }
        return added
    }
}
