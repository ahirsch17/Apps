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
                .shadow(color: Theme.gold.opacity(0.28), radius: 22, y: 8)
                .accessibilityHidden(true)
            Text(Legal.name)
                .font(Theme.title(40))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.paper)
                .minimumScaleFactor(0.7)
            Text("Two secret teams. Vote yes or no.")
                .font(Theme.body(18))
                .foregroundStyle(Theme.gold)
                .multilineTextAlignment(.center)
            phaseRow
            Text("Wardens win with 5 Open cards. Shadows win with 6 Closed cards.")
                .font(Theme.note(16))
                .foregroundStyle(Theme.dim)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var actions: some View {
        VStack(spacing: 10) {
            if store.canContinue {
                Button("Continue") { store.resume() }.buttonStyle(CouncilButton(fill: Theme.paper))
            }
            Button("New game") { store.screen = .setup }.buttonStyle(CouncilButton())
            footer
        }
    }

    private var phaseRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            step("1", "Team", "Look at your team alone, then hide it.")
            step("2", "Vote", "Yes or no, in private, on the president and clerk.")
            step("3", "Card", "If the vote passes, those two play one card.")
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
                .background(Circle().fill(Theme.gold))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Theme.strong(17)).foregroundStyle(Theme.paper)
                Text(detail).font(Theme.note(15)).foregroundStyle(Theme.dim).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var footer: some View {
        let links = Group {
            QuietLink("How to play") { help = true }
            QuietLink("About & Privacy") { about = true }
        }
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
            Text("Who takes a seat?").font(Theme.title(32)).foregroundStyle(Theme.paper)
            Text("Name the council. Each seat stays secret.").font(Theme.note(16)).foregroundStyle(Theme.dim)
            Stepper("\(store.count) players", value: $store.count, in: 5...10)
                .font(Theme.strong(20))
                .foregroundStyle(Theme.paper)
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
            Button("Deal the seats") { store.start() }.buttonStyle(CouncilButton())
            Button("Back") { store.screen = .home }.buttonStyle(CouncilButton(fill: Theme.panel, text: Theme.paper))
        }
        .padding(24)
    }
}
