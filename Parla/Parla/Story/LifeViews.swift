import SwiftUI
import UIKit

// MARK: - Opening story

/// The opening after Welcome: the story you chose, clicked through before you build your look.
struct BackstoryView: View {
    @EnvironmentObject private var settings: SettingsStore

    var body: some View {
        let story = settings.life.backstory ?? .freshStart
        StoryFramePlayer(
            frames: FrameScripts.backstory(story, language: settings.language, player: settings.playerLook),
            onBack: { settings.hasSeenWelcome = false },
            onFinish: { settings.hasSeenBackstory = true }
        )
    }
}

/// A language you haven't started is a new town. Before placement it asks how this story starts, then plays that opening.
struct TownArrivalView: View {
    @EnvironmentObject private var settings: SettingsStore
    @State private var story: Backstory = .freshStart
    @State private var playing = false

    private var lang: Language { settings.language }

    var body: some View {
        if playing {
            StoryFramePlayer(
                frames: FrameScripts.backstory(story, language: lang, player: settings.playerLook),
                onBack: { playing = false },
                onFinish: { settings.chooseBackstory(story) }
            )
        } else {
            picker
        }
    }

    private var picker: some View {
        ZStack {
            SceneBackdrop(sceneKey: "scene_plaza")
                .ignoresSafeArea()
            LinearGradient(colors: [.black.opacity(0.65), .black.opacity(0.35), .black.opacity(0.7)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("A new town")
                        .font(Parla.caption(13))
                        .foregroundStyle(.white.opacity(0.75))
                    Text("\(lang.displayName) starts somewhere new")
                        .font(Parla.display(28))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("New people, a new place, and your own reason for being there. How does this one start?")
                        .font(Parla.ui(15))
                        .foregroundStyle(.white.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                    ForEach(Backstory.onboardingChoices) { option in card(option) }
                    Button("Begin") { withAnimation { playing = true } }
                        .buttonStyle(PrimaryButton(tint: Parla.accent))
                        .padding(.top, 4)
                    if let back = settings.returnLanguage {
                        Button("Back to \(back.displayName)") { settings.language = back }
                            .font(Parla.uiBold(15))
                            .foregroundStyle(.white.opacity(0.85))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 30)
            }
        }
    }

    private func card(_ option: Backstory) -> some View {
        let on = option == story
        return Button {
            withAnimation(.easeOut(duration: 0.15)) { story = option }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Image(systemName: option.symbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(Parla.accent.opacity(0.85), in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(option.title)
                            .font(Parla.uiBold(16))
                            .foregroundStyle(.white)
                        Text(option.teaser)
                            .font(Parla.ui(13))
                            .foregroundStyle(.white.opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                if on {
                    Text(option.summary(for: lang))
                        .font(Parla.ui(14))
                        .foregroundStyle(.white.opacity(0.9))
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .photoCard(cornerRadius: 18)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(on ? Color.white : Color.white.opacity(0.2), lineWidth: on ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: - Reward and decisions

/// The pay slip: what you said turned into money, in a few short lines.
struct RewardSummary: View {
    let reward: SceneReward

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(reward.lines.enumerated()), id: \.offset) { _, row in
                HStack {
                    Text(row.label)
                        .font(Parla.ui(14))
                        .foregroundStyle(.white.opacity(0.85))
                    Spacer()
                    Text("+\(Money.label(row.amount))")
                        .font(Parla.uiBold(14))
                        .foregroundStyle(Color(red: 0.7, green: 0.9, blue: 0.75))
                }
            }
            Divider().overlay(.white.opacity(0.25))
            HStack {
                Text("You earned")
                    .font(Parla.uiBold(15))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(Money.label(reward.total))")
                    .font(Parla.uiBold(17))
                    .foregroundStyle(.white)
            }
            if let gift = reward.gift {
                Label("Gift for your room: \(gift.title)", systemImage: "gift.fill")
                    .font(Parla.uiBold(14))
                    .foregroundStyle(Parla.accentSoftOnDark)
                    .padding(.top, 4)
            }
            if let contact = reward.newContact {
                Label("New friend: \(contact.name)", systemImage: "person.fill.badge.plus")
                    .font(Parla.uiBold(14))
                    .foregroundStyle(Parla.accentSoftOnDark)
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

extension Parla {
    static let accentSoftOnDark = Color(red: 0.62, green: 0.88, blue: 0.9)
}

/// A story fork after a chapter. Both paths are fine, but they lead to different lives.
struct DecisionOverlay: View {
    @EnvironmentObject private var settings: SettingsStore
    let decision: StoryDecision
    var onDone: () -> Void
    @State private var chosen: DecisionOption?
    /// Whether the chosen option moved money. A move into a home you already have costs nothing.
    @State private var charged = true

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if let chosen {
                        outcome(chosen)
                    } else {
                        choices
                    }
                }
                .padding(20)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .padding(.horizontal, 18)
                .padding(.vertical, 40)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var choices: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your call")
                .font(Parla.caption(13))
                .foregroundStyle(.white.opacity(0.7))
            Text(decision.title)
                .font(Parla.display(26))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text(decision.setup)
                .font(Parla.ui(16))
                .foregroundStyle(.white.opacity(0.82))
                .fixedSize(horizontal: false, vertical: true)

            ForEach(decision.options) { option in
                let affordable = settings.life.canAfford(option)
                Button {
                    let free = settings.life.outgrows(option)
                    guard settings.applyDecision(decision, option: option) else { return }
                    charged = !free
                    withAnimation(.easeInOut(duration: 0.3)) { chosen = option }
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(option.title)
                            .font(Parla.uiBold(17))
                            .foregroundStyle(.white)
                        Text(option.detail)
                            .font(Parla.ui(14))
                            .foregroundStyle(.white.opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                        if settings.life.outgrows(option) {
                            Text("You already have a place this good, so the move is free.")
                                .font(Parla.uiBold(13))
                                .foregroundStyle(Parla.accentSoftOnDark)
                        } else if !affordable {
                            Text("Needs \(Money.label(-option.money)). You have \(SettingsStore.euros(settings.life.money)).")
                                .font(Parla.uiBold(13))
                                .foregroundStyle(Parla.accentSoftOnDark)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .opacity(affordable ? 1 : 0.55)
                }
                .buttonStyle(.plain)
                .disabled(!affordable)
            }
        }
    }

    private func outcome(_ option: DecisionOption) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(option.title)
                .font(Parla.display(24))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text(option.outcome)
                .font(Parla.ui(16))
                .foregroundStyle(.white.opacity(0.85))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            VStack(alignment: .leading, spacing: 4) {
                if option.money != 0 && charged {
                    effect(option.money > 0 ? "+\(Money.label(option.money))" : "-\(Money.label(abs(option.money)))")
                }
                if let job = option.job { effect("Job: \(job), +\(Money.label(option.jobPay)) per chapter") }
                ForEach(option.grants, id: \.self) { id in
                    if let contact = Contact.all[id] { effect("New connection: \(contact.name), \(contact.role.lowercased())") }
                }
                if let tier = option.homeTier, charged { effect("Home: \(tier.title), rent \(Money.label(tier.rent)) a week") }
                if let district = option.district { effect("Neighborhood: \(district)") }
            }

            Button("Continue", action: onDone)
                .buttonStyle(PrimaryButton())
                .padding(.top, 4)
        }
    }

    private func effect(_ text: String) -> some View {
        Text(text)
            .font(Parla.uiBold(14))
            .foregroundStyle(Parla.accentSoftOnDark)
    }
}

// MARK: - Profile card

/// One goal with a progress bar: the icon, the name, and how far away it is.
struct GoalBar: View {
    let goal: HomeUpgrade
    let money: Int
    var onDark: Bool = false

    var body: some View {
        let have = max(0, min(money, goal.cost))
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: goal.symbol)
                    .foregroundStyle(onDark ? Parla.accentSoftOnDark : Parla.accent)
                Text(money >= goal.cost ? "\(goal.title): ready to buy" : "Next: \(goal.title)")
                    .font(Parla.uiBold(14))
                    .foregroundStyle(onDark ? .white : Parla.ink)
                Spacer()
                Text("\(Money.label(have)) / \(Money.label(goal.cost))")
                    .font(Parla.caption(12))
                    .foregroundStyle(onDark ? .white.opacity(0.75) : Parla.muted)
            }
            ProgressView(value: Double(have), total: Double(max(goal.cost, 1)))
                .tint(onDark ? Parla.accentSoftOnDark : Parla.accent)
        }
    }
}
