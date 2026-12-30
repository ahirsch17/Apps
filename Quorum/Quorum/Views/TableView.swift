import SwiftUI

struct TableView: View {
    @EnvironmentObject private var store: Store
    @State private var help = false

    var body: some View {
        if let game = store.game {
            VStack(spacing: 14) {
                if game.step != .handoff && game.step != .reveal {
                    score(game)
                }
                if game.step != .handoff {
                    Text(game.note)
                        .font(Theme.body(17))
                        .foregroundStyle(Theme.gold)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                if game.step == .handoff {
                    Spacer(minLength: 12)
                    content(game)
                    Spacer(minLength: 12)
                } else {
                    ScrollView { content(game) }
                }
                if game.step == .over {
                    Button("New game") { store.clear(); store.screen = .setup }.buttonStyle(CouncilButton())
                }
                Button("Leave") { store.leave() }
                    .font(Theme.body(17))
                    .foregroundStyle(Theme.paper)
                    .frame(minHeight: 44)
            }
            .padding(20)
            .overlay(alignment: .topTrailing) {
                Button { help = true } label: {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.gold)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("How to play")
                .padding(.trailing, 8)
            }
            .sheet(isPresented: $help) { HelpView() }
        }
    }

    private func score(_ game: Game) -> some View {
        VStack(spacing: 8) {
            track("Open", game.open, 5, Theme.open)
            track("Closed", game.closed, 6, Theme.closed)
            Text("Failed votes \(game.misses) of 3")
                .font(Theme.body(14))
                .foregroundStyle(Theme.dim)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.panel.opacity(0.85)))
    }

    private func track(_ title: String, _ value: Int, _ total: Int, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(Theme.body(14))
                .foregroundStyle(Theme.paper)
                .frame(width: 58, alignment: .leading)
            HStack(spacing: 5) {
                ForEach(0..<total, id: \.self) { index in
                    Capsule()
                        .fill(index < value ? color : Theme.room)
                        .frame(height: 10)
                }
            }
            Text("\(value)/\(total)")
                .font(Theme.body(14))
                .foregroundStyle(Theme.paper)
                .frame(width: 36, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) \(value) of \(total)")
    }

    @ViewBuilder
    private func content(_ game: Game) -> some View {
        switch game.step {
        case .handoff:
            hold(game) { store.update { $0.takePhone() } }
        case .reveal:
            reveal(game)
        case .table:
            VStack(spacing: 12) {
                people(game)
                Button("President, take the phone") { store.update { $0.beginNomination() } }
                    .buttonStyle(CouncilButton())
            }
        case .nominate:
            choices(game, Rules.eligibleClerks(game)) { id in store.update { $0.nominate(id) } }
        case .vote:
            VStack(spacing: 12) {
                Text("Clerk: \(game.name(game.nominee ?? 0))").font(Theme.title(28)).foregroundStyle(Theme.paper)
                Button("Yes") { store.update { $0.cast(true) } }.buttonStyle(CouncilButton(fill: Theme.open, text: Theme.paper))
                Button("No") { store.update { $0.cast(false) } }.buttonStyle(CouncilButton(fill: Theme.closed, text: Theme.paper))
            }
        case .votes:
            VStack(alignment: .leading, spacing: 8) {
                ForEach(game.living) { player in
                    let yes = game.votes[player.id] == true
                    Text("\(player.name): \(yes ? "Yes" : "No")")
                        .font(Theme.body(20))
                        .foregroundStyle(yes ? Theme.gold : Theme.paper)
                }
                Button("Continue") { store.update { $0.settleVote() } }.buttonStyle(CouncilButton())
            }
        case .draw:
            cards(game.drawn, action: "Set aside") { index in store.update { $0.presidentSetsAside(index) } }
        case .clerk:
            cards(game.offered, action: "Enact") { index in store.update { $0.clerkEnacts(index) } }
            if game.vetoOpen {
                Button("Ask to set both aside") { store.update { $0.askVeto() } }
                    .buttonStyle(CouncilButton(fill: Theme.panel, text: Theme.paper))
            }
        case .vetoReply:
            VStack(spacing: 12) {
                Button("Set both aside") { store.update { $0.answerVeto(true) } }.buttonStyle(CouncilButton())
                Button("No, play one") { store.update { $0.answerVeto(false) } }.buttonStyle(CouncilButton(fill: Theme.panel, text: Theme.paper))
            }
        case .power:
            power(game)
        case .chooseNext:
            choices(game, game.living.map(\.id).filter { $0 != game.president }) { id in
                store.update { $0.chooseNext(id) }
            }
        case .over:
            VStack(alignment: .leading, spacing: 8) {
                Text(game.winner == .wardens ? "The Wardens win" : "The Shadows win")
                    .font(Theme.title(32)).foregroundStyle(Theme.paper)
                ForEach(game.players) { player in
                    Text("\(player.name): \(player.seat.title)")
                        .font(Theme.body(18)).foregroundStyle(Theme.paper)
                }
            }
        }
    }

    private func holder(_ game: Game) -> String {
        switch game.handoff {
        case .role: return game.name(game.seatIndex)
        case .vote: return game.name(game.voter)
        case .draw, .power: return game.name(game.handoff == .power ? (game.lastPresident ?? game.president) : game.president)
        case .clerk: return game.name(game.lastClerk ?? game.president)
        case .veto: return game.name(game.lastPresident ?? game.president)
        }
    }

    private func hold(_ game: Game, action: @escaping () -> Void) -> some View {
        let name = holder(game)
        return VStack(spacing: 16) {
            Text(stepName(game))
                .font(Theme.body(15))
                .foregroundStyle(Theme.gold)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Theme.panel))
            Image("HomeMark")
                .resizable()
                .scaledToFit()
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .accessibilityHidden(true)
            Text("Pass the phone").font(Theme.title(32)).foregroundStyle(Theme.paper)
            Text(name)
                .font(Theme.title(36))
                .foregroundStyle(Theme.gold)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .lineLimit(2)
            Text(passHint(game, name: name))
                .font(Theme.note(16))
                .foregroundStyle(Theme.dim)
                .multilineTextAlignment(.center)
            Button("I'm \(name)", action: action).buttonStyle(CouncilButton())
        }
    }

    private func stepName(_ game: Game) -> String {
        switch game.handoff {
        case .role: return "Seat"
        case .vote: return "Vote"
        case .draw, .clerk, .veto, .power: return "Card"
        }
    }

    private func passHint(_ game: Game, name: String) -> String {
        switch game.handoff {
        case .role: return "\(name) looks at their seat alone."
        case .vote: return "\(name) votes yes or no. Nobody sees it."
        case .draw: return "The president looks at three cards and sets one aside."
        case .clerk: return "The clerk plays one of the two cards."
        case .veto: return "The president answers the clerk."
        case .power: return "The president uses the card's power."
        }
    }

    private func reveal(_ game: Game) -> some View {
        let me = game.players[game.seatIndex]
        let allies = game.allies(for: me.id)
        return VStack(spacing: 12) {
            Text(me.name).font(Theme.title(28)).foregroundStyle(Theme.paper)
            Image(me.seat.title)
                .resizable()
                .scaledToFill()
                .frame(width: 148, height: 148)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .accessibilityHidden(true)
            Text(me.seat.title)
                .font(Theme.title(36))
                .foregroundStyle(me.seat.side == .warden ? Theme.gold : Theme.paper)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(RoundedRectangle(cornerRadius: 18).fill(Theme.panel))
                .accessibilityLabel("\(me.name), \(me.seat.title)")
            Text(me.seat == .warden ? "Your team wins with five Open cards, or by removing the Mask." : "Your team wins with six Closed cards, or if the Mask is elected clerk after three Closed cards.")
                .font(Theme.body(16)).foregroundStyle(Theme.dim).multilineTextAlignment(.center)
            if !allies.isEmpty {
                Text("You know: \(allies.joined(separator: ", "))")
                    .font(Theme.body(18)).foregroundStyle(Theme.gold)
                    .accessibilityLabel("Allies \(allies.joined(separator: ", "))")
            } else if me.seat == .mask {
                Text("You do not know the other Shadows.").font(Theme.body(16)).foregroundStyle(Theme.dim)
            }
            Button("Hide and pass") { store.update { $0.hideRole() } }.buttonStyle(CouncilButton())
        }
    }

    private func people(_ game: Game) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(game.players) { player in
                HStack {
                    Text(player.name).font(Theme.body(18))
                    Spacer()
                    if !player.alive { Text("Removed").font(Theme.body(15)).foregroundStyle(Theme.dim) }
                    else if player.id == game.president { Text("President").font(Theme.body(15)).foregroundStyle(Theme.gold) }
                    else if player.id == game.lastClerk { Text("Last clerk").font(Theme.body(15)).foregroundStyle(Theme.dim) }
                }
                .foregroundStyle(Theme.paper)
            }
        }
    }

    private func choices(_ game: Game, _ ids: [Int], pick: @escaping (Int) -> Void) -> some View {
        VStack(spacing: 8) {
            ForEach(ids, id: \.self) { id in
                Button(game.name(id)) { pick(id) }.buttonStyle(CouncilButton(fill: Theme.paper))
            }
        }
    }

    private func cards(_ cards: [Card], action: String, pick: @escaping (Int) -> Void) -> some View {
        VStack(spacing: 10) {
            ForEach(cards.indices, id: \.self) { index in
                Button {
                    pick(index)
                } label: {
                    HStack {
                        Text(cards[index].title)
                            .font(Theme.title(28))
                        Spacer()
                        Text(action == "Enact" ? "Play" : action)
                            .font(Theme.strong(16))
                    }
                    .foregroundStyle(Theme.paper)
                    .padding(.horizontal, 18)
                    .frame(maxWidth: .infinity, minHeight: 72)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(cards[index] == .open ? Theme.open : Theme.closed)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Theme.gold.opacity(0.55), lineWidth: 2)
                    )
                }
                .accessibilityLabel(cards[index].title)
            }
        }
    }

    @ViewBuilder
    private func power(_ game: Game) -> some View {
        switch game.power {
        case .look:
            VStack(spacing: 8) {
                if let looked = game.looked {
                    Text(looked == .warden ? "Warden" : "Shadow").font(Theme.title(40)).foregroundStyle(Theme.gold)
                    Button("Hide and continue") { store.update { $0.finishLook() } }.buttonStyle(CouncilButton())
                } else {
                    Text("Look at one person's team. You may say anything afterward.").font(Theme.body(16)).foregroundStyle(Theme.dim)
                    ForEach(game.living.filter { $0.id != (game.lastPresident ?? game.president) && !$0.checked }) { player in
                        Button(player.name) { store.update { $0.finishPower(target: player.id) } }
                            .buttonStyle(CouncilButton(fill: Theme.paper))
                    }
                }
            }
        case .peek:
            VStack(spacing: 10) {
                Text("Next cards, in order").font(Theme.body(16)).foregroundStyle(Theme.dim)
                VStack(spacing: 10) {
                    ForEach(game.peek.indices, id: \.self) { index in
                        Text(game.peek[index].title)
                            .font(Theme.title(28))
                            .foregroundStyle(Theme.paper)
                            .frame(maxWidth: .infinity, minHeight: 72)
                            .background(RoundedRectangle(cornerRadius: 16).fill(game.peek[index] == .open ? Theme.open : Theme.closed))
                    }
                }
                Button("Done") { store.update { $0.finishPower(target: nil) } }.buttonStyle(CouncilButton())
            }
        case .choose:
            Button("Name the next president") { store.update { $0.finishPower(target: nil) } }.buttonStyle(CouncilButton())
        case .remove:
            choices(game, game.living.map(\.id).filter { $0 != (game.lastPresident ?? game.president) }) { id in
                store.update { $0.finishPower(target: id) }
            }
        case nil:
            EmptyView()
        }
    }
}
