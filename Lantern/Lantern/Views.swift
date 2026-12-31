import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var help = false
    @State private var about = false

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                ScrollView {
                    VStack(spacing: 16) {
                        intro
                        actions
                    }
                    .padding(.vertical, 8)
                }
            } else {
                VStack(spacing: 0) {
                    ScrollView {
                        intro
                            .padding(.top, 12)
                            .padding(.bottom, 16)
                    }
                    actions
                        .padding(.top, 12)
                }
            }
        }
        .padding(24)
        .sheet(isPresented: $help) { HelpView() }
        .sheet(isPresented: $about) { AboutView() }
    }

    private var intro: some View {
        VStack(spacing: 14) {
            Image("HomeMark")
                .resizable()
                .scaledToFit()
                .frame(width: typeSize.isAccessibilitySize ? 96 : 132, height: typeSize.isAccessibilitySize ? 96 : 132)
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .shadow(color: Theme.lamp.opacity(0.35), radius: 22, y: 8)
                .accessibilityHidden(true)
            Text(Legal.name)
                .font(Theme.title(40))
                .foregroundStyle(Theme.paper)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
            Text("One phone. Secret roles. The village tries to find the Hunters.")
                .font(Theme.body(18))
                .foregroundStyle(Theme.lamp)
                .multilineTextAlignment(.center)
            phaseRow
            Text("5 to 10 people. Keep your role hidden.")
                .font(Theme.note(16))
                .foregroundStyle(Theme.dim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if store.canContinue {
                Button("Continue") { store.cover(); store.screen = .game }.buttonStyle(LampButton(fill: Theme.paper))
            }
            Button("New game") { store.screen = .setup }.buttonStyle(LampButton())
            footer
        }
    }

    private var phaseRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            step("1", "Night", "Each person looks alone and takes their secret action.")
            step("2", "Morning", "The phone says who is out, or that everyone is still here.")
            step("3", "Vote", "Everyone talks, then votes. One person leaves.")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Theme.panel))
    }

    private func step(_ number: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(number)
                .font(Theme.strong(16))
                .foregroundStyle(Theme.ink)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Theme.lamp))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Theme.strong(17)).foregroundStyle(Theme.paper)
                Text(detail).font(Theme.note(15)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var footer: some View {
        let links = Group {
            Button("How to play") { help = true }
            Button("About & Privacy") { about = true }
        }
        .font(Theme.strong(17))
        .foregroundStyle(Theme.paper)
        .frame(minHeight: 44)
        if typeSize.isAccessibilitySize {
            VStack(spacing: 4) { links }
        } else {
            HStack(spacing: 24) { links }
        }
    }

}

struct SetupView: View {
    @EnvironmentObject private var store: Store
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Who is at the table?").font(Theme.title(32)).foregroundStyle(Theme.paper)
            Text("Name everyone, then pass the phone.").font(Theme.note(16)).foregroundStyle(Theme.dim)
            Stepper("\(store.count) players", value: $store.count, in: 5...10)
                .font(Theme.strong(20)).foregroundStyle(Theme.paper)
            ScrollView {
                VStack(spacing: 8) {
                    ForEach(0..<store.count, id: \.self) { index in
                        HStack(spacing: 10) {
                            Text("\(index + 1)")
                                .font(Theme.body(16))
                                .foregroundStyle(Theme.ink.opacity(0.55))
                                .frame(width: 28)
                            TextField("Player \(index + 1)", text: $store.names[index])
                                .font(Theme.body(17))
                                .foregroundStyle(Theme.ink)
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Theme.paper))
                    }
                }
            }
            Button("Light the lantern") { store.start() }.buttonStyle(LampButton())
            Button("Back") { store.screen = .home }.buttonStyle(LampButton(fill: Theme.panel, text: Theme.paper))
        }
        .padding(24)
    }
}

struct TableView: View {
    @EnvironmentObject private var store: Store
    @State private var help = false

    var body: some View {
        if let game = store.game {
            VStack(spacing: 14) {
                Text(phase(game))
                    .font(Theme.body(15))
                    .foregroundStyle(Theme.lamp)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Theme.panel))
                if game.step != .handoff && game.seen == nil {
                    Text(game.note).font(Theme.body(17)).foregroundStyle(Theme.paper).multilineTextAlignment(.center)
                }
                if game.step == .handoff {
                    Spacer(minLength: 12)
                    content(game)
                    Spacer(minLength: 12)
                } else {
                    ScrollView { content(game) }
                }
                if game.step == .over {
                    Button("New game") { store.clear(); store.screen = .setup }.buttonStyle(LampButton())
                }
                Button("Leave") { store.leave() }.font(Theme.body(17)).foregroundStyle(Theme.paper).frame(minHeight: 44)
            }
            .padding(20)
            .overlay(alignment: .topTrailing) {
                Button { help = true } label: {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.lamp)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("How to play")
                .padding(.trailing, 8)
            }
            .sheet(isPresented: $help) { HelpView() }
        }
    }

    @ViewBuilder private func content(_ game: Game) -> some View {
        switch game.step {
        case .handoff:
            VStack(spacing: 16) {
                Image("HomeMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 88, height: 88)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .accessibilityHidden(true)
                Text("Pass the phone").font(Theme.title(32)).foregroundStyle(Theme.paper)
                Text(game.name(game.turn))
                    .font(Theme.title(36))
                    .foregroundStyle(Theme.lamp)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.6)
                    .lineLimit(2)
                Text(game.voting ? "\(game.name(game.turn)) votes in private. Nobody else looks." : "\(game.name(game.turn)) looks alone, then hides the screen.")
                    .font(Theme.note(16))
                    .foregroundStyle(Theme.dim)
                    .multilineTextAlignment(.center)
                Button("I'm \(game.name(game.turn))") { store.update { $0.takePhone() } }.buttonStyle(LampButton())
            }
        case .night:
            night(game)
        case .dawn:
            VStack(alignment: .leading, spacing: 8) {
                Text("Talk together, then vote.").font(Theme.body(16)).foregroundStyle(Theme.dim)
                ForEach(game.people) { person in
                    HStack {
                        Text(person.name).font(Theme.body(18))
                        Spacer()
                        Text(person.alive ? "Still here" : "Out")
                            .font(Theme.body(15))
                            .foregroundStyle(person.alive ? Theme.lamp : Theme.dim)
                    }
                    .foregroundStyle(person.alive ? Theme.paper : Theme.dim)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Theme.panel))
                }
                Button("Talk, then vote") { store.update { $0.beginDay() } }.buttonStyle(LampButton())
            }
        case .vote:
            VStack(spacing: 8) {
                Text("Who should go home?").font(Theme.title(28)).foregroundStyle(Theme.paper)
                Text("Your vote stays hidden until everyone has voted.").font(Theme.body(16)).foregroundStyle(Theme.dim).multilineTextAlignment(.center)
                ForEach(game.living.filter { $0.id != game.turn }) { person in
                    Button(person.name) { store.update { $0.cast(person.id) } }.buttonStyle(LampButton(fill: Theme.paper))
                }
            }
        case .votes:
            VStack(alignment: .leading, spacing: 8) {
                ForEach(game.living) { person in
                    Text("\(person.name) chose \(game.name(game.votes[person.id] ?? person.id))")
                        .font(Theme.body(18)).foregroundStyle(Theme.paper)
                }
                Button("Count the votes") { store.update { $0.settleVote() } }.buttonStyle(LampButton())
            }
        case .day:
            EmptyView()
        case .over:
            VStack(alignment: .leading, spacing: 8) {
                Text(game.winner == .village ? "The village wins" : "The Hunters win")
                    .font(Theme.title(32)).foregroundStyle(Theme.paper)
                ForEach(game.people) { person in
                    Text("\(person.name): \(person.role.title)").font(Theme.body(18)).foregroundStyle(Theme.paper)
                }
            }
        }
    }

    private func phase(_ game: Game) -> String {
        switch game.step {
        case .handoff: return game.voting ? "Vote" : "Night"
        case .night: return "Night"
        case .dawn: return "Morning"
        case .vote, .votes, .day: return "Vote"
        case .over: return "The table"
        }
    }

    @ViewBuilder private func night(_ game: Game) -> some View {
        let me = game.people[game.turn]
        VStack(spacing: 10) {
            Text(me.name).font(Theme.body(16)).foregroundStyle(Theme.dim)
            Image(me.role.title)
                .resizable()
                .scaledToFill()
                .frame(width: 148, height: 148)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .accessibilityHidden(true)
            Text(me.role.title)
                .font(Theme.title(36))
                .foregroundStyle(me.role == .hunter ? Theme.lamp : Theme.paper)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(RoundedRectangle(cornerRadius: 18).fill(Theme.panel))
                .accessibilityLabel("\(me.name), \(me.role.title)")
            let partners = game.partners(me.id)
            if !partners.isEmpty {
                Text("With you: \(partners.joined(separator: ", "))").font(Theme.body(16)).foregroundStyle(Theme.lamp)
            }
            switch me.role {
            case .villager:
                Text("Nothing to do. Take the same time as everyone else, then hide the screen.").font(Theme.body(16)).foregroundStyle(Theme.dim).multilineTextAlignment(.center)
                Button("Hide and pass") { store.update { $0.finishNightTurn(target: nil) } }.buttonStyle(LampButton())
            case .hunter:
                Text(game.hunterPick == nil ? "Pick one person to put out of the game. Then hide the screen." : "The other Hunter picked \(game.name(game.hunterPick!)). You may change it, then hide the screen.")
                    .font(Theme.body(16)).foregroundStyle(Theme.dim).multilineTextAlignment(.center)
                ForEach(game.living.filter { $0.role != .hunter }) { person in
                    Button(person.name) { store.update { $0.finishNightTurn(target: person.id) } }.buttonStyle(LampButton(fill: Theme.paper))
                }
            case .guardian:
                Text("Protect one person, then hide the screen. You cannot protect the same person two nights in a row.")
                    .font(Theme.body(16)).foregroundStyle(Theme.dim).multilineTextAlignment(.center)
                ForEach(game.living.filter { $0.id != game.lastGuard }) { person in
                    Button(person.name) { store.update { $0.finishNightTurn(target: person.id) } }.buttonStyle(LampButton(fill: Theme.paper))
                }
            case .seer:
                if let seen = game.seen {
                    Text(seen).font(Theme.title(28)).foregroundStyle(Theme.lamp).multilineTextAlignment(.center)
                    Text("Remember this. Do not say it out loud.").font(Theme.body(16)).foregroundStyle(Theme.dim).multilineTextAlignment(.center)
                    Button("Hide and pass") { store.update { $0.leaveSeen() } }.buttonStyle(LampButton())
                } else {
                    Text("Look at one person. Then hide the screen.").font(Theme.body(16)).foregroundStyle(Theme.dim).multilineTextAlignment(.center)
                    ForEach(game.living.filter { $0.id != me.id }) { person in
                        Button(person.name) { store.update { $0.finishNightTurn(target: person.id) } }.buttonStyle(LampButton(fill: Theme.paper))
                    }
                }
            }
        }
    }
}

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    line("Morvane is for 5 to 10 people sharing one phone. Each person gets a secret role. Most people are on the village team. A smaller group are Hunters, and they are trying to stay hidden.")
                    line("Five or six players have one Hunter. Seven or more have two. The two Hunters see each other's names. Everyone else sees only their own role.")
                    role("Villager", "Villager", "You are on the village team. At night you have nothing to do. Hold the phone for about as long as everyone else, then hide the screen, so nobody can tell your role from how fast you pass it.")
                    role("Hunter", "Hunter", "You are not on the village team. At night you pick one person to put out of the game. If there are two Hunters, you both agree by seeing the first pick and changing it if you want.")
                    role("Seer", "Seer", "You are on the village team. At night you pick one person. The phone tells you whether that person is a Hunter. Keep that to yourself unless you decide to say it.")
                    role("Guardian", "Guardian", "You are on the village team. At night you pick one person to protect. If the Hunters picked that same person, nobody goes out. You cannot protect the same person two nights in a row.")
                    heading("What happens in a round")
                    line("1. Night. The phone goes to each person still in the game. Only that person looks. They tap their name, do their night action, hide the screen, and pass the phone on.")
                    line("2. Morning. The phone says who is out, or that everyone is still here. Then the table talks. This is when people accuse, defend, and guess.")
                    line("3. Vote. The phone goes around again. Each person votes for who should leave. The votes stay hidden until everyone has voted.")
                    line("4. The person with the most votes leaves. If two people tie, nobody leaves. Then night starts again.")
                    heading("How the game ends")
                    line("The village wins when every Hunter is out of the game.")
                    line("The Hunters win when the Hunters still playing are as many as, or more than, everyone else still playing.")
                    line("At the end, every role is shown.")
                }
                .padding(20)
            }
            .background(Theme.night)
            .navigationTitle("How to play")
            .toolbar { Button("Done") { dismiss() } }
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(Theme.strong(20)).foregroundStyle(Theme.lamp)
    }

    private func line(_ text: String) -> some View {
        Text(text).font(Theme.body(17)).lineSpacing(4).foregroundStyle(Theme.paper).fixedSize(horizontal: false, vertical: true)
    }

    private func role(_ image: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(image)
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Theme.strong(18)).foregroundStyle(Theme.paper)
                line(detail)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var page: LegalPage?
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(Legal.name) does not collect, store on a server, share, or sell personal information. It has no accounts, ads, analytics, or tracking.")
                    Text("Names you type stay on this phone for the current game.")
                    Button("Terms of Use") { page = .terms }.foregroundStyle(Theme.lamp)
                    Button("Privacy Policy") { page = .privacy }.foregroundStyle(Theme.lamp)
                    Link("Support", destination: Legal.supportURL)
                    Link("Apple standard license", destination: Legal.eulaURL)
                    Text("Questions: contact@hirschengineering.dev")
                    Text("Hirsch Engineering, LLC")
                }
                .font(Theme.body(17)).foregroundStyle(Theme.paper).padding(20)
            }
            .background(Theme.night)
            .navigationTitle("About & Privacy")
            .toolbar { Button("Done") { dismiss() } }
            .sheet(item: $page) { LegalSheet(page: $0) }
        }
    }
}
