import SwiftUI
import UIKit

// MARK: - Reward and decisions

/// What you said, turned into something for your room, in a few short lines.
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
                .background(Parla.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.horizontal, 18)
                .padding(.vertical, 70)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(.center)
        }
    }

    private var choices: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(decision.title)
                .font(Parla.display(26))
                .foregroundStyle(Parla.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(decision.setup)
                .font(Parla.ui(16))
                .foregroundStyle(Parla.muted)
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
                            .foregroundStyle(Parla.ink)
                        Text(option.detail)
                            .font(Parla.ui(14))
                            .foregroundStyle(Parla.muted)
                            .fixedSize(horizontal: false, vertical: true)
                        if settings.life.outgrows(option) {
                            Text("You already have a place this good, so the move is free.")
                                .font(Parla.uiBold(13))
                                .foregroundStyle(Parla.accent)
                        } else if !affordable {
                            Text("Needs \(Money.label(-option.money)). You have \(SettingsStore.euros(settings.life.money)).")
                                .font(Parla.uiBold(13))
                                .foregroundStyle(Parla.accent)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Parla.canvas, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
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
                .foregroundStyle(Parla.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(option.outcome)
                .font(Parla.ui(16))
                .foregroundStyle(Parla.muted)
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
                if let tier = option.homeTier, charged { effect("Home: \(tier.title)") }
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
            .foregroundStyle(Parla.accent)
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
                    .font(Parla.caption(13))
                    .foregroundStyle(onDark ? .white.opacity(0.75) : Parla.muted)
            }
            ProgressView(value: Double(have), total: Double(max(goal.cost, 1)))
                .tint(onDark ? Parla.accentSoftOnDark : Parla.accent)
        }
    }
}
