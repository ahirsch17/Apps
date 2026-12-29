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
            Text("Hidden roles. One phone. Find the Hunters.")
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
                Button("Continue") { store.screen = .game }.buttonStyle(LampButton(fill: Theme.paper))
            }
            Button("New game") { store.screen = .setup }.buttonStyle(LampButton())
            footer
        }
    }

    private var phaseRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            step("1", "Night", "Each person looks alone, then hides the screen.")
            step("2", "Morning", "The village hears who is gone.")
            step("3", "Vote", "The table sends one person home.")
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
                        Text(person.alive ? "Still here" : "Gone")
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
                Text(game.hunterPick == nil ? "Choose who does not see morning. Then hide the screen." : "The other Hunter chose \(game.name(game.hunterPick!)). You may change it, then hide the screen.")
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
                VStack(alignment: .leading, spacing: 14) {
                    Text("Five to ten people share one phone. Most are Villagers. One or two are Hunters. One is the Seer, and one is the Guardian.")
                    Text("At night the phone goes around. Hunters choose one person. The Guardian protects one person. The Seer learns whether one person is a Hunter. Villagers have nothing to do, and should take about as long as everyone else.")
                    Text("In the morning the village hears who is gone. Then everyone talks and votes. The person with the most votes goes home. A tie sends no one home.")
                    Text("The village wins when no Hunters remain. The Hunters win when they are at least as many as everyone else.")
                }
                .font(Theme.body(17))
                .lineSpacing(4)
                .foregroundStyle(Theme.paper)
                .padding(20)
            }
            .background(Theme.night)
            .navigationTitle("How to play")
            .toolbar { Button("Done") { dismiss() } }
        }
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
