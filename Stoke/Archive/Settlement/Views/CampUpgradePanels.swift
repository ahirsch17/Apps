import SwiftUI

/// Upgrades: many small ones available from day one, bigger ones gated by the Campfire's level.
struct UpgradesPanel: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let camp = programStore.settlement
        let options = camp.upgradeOptions

        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Upgrades")
                    .font(.footnote.weight(.bold))
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .foregroundStyle(StokeTheme.terracottaDeep)
                Spacer()
                Label("Camp level \(camp.campLevel)", systemImage: "shield.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(StokeTheme.terracottaDeep)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(StokeTheme.terracotta.opacity(0.14)))
            }

            if options.isEmpty {
                Text("Everything is fully upgraded. Nicely done.")
                    .font(.subheadline)
                    .foregroundStyle(StokeTheme.ink)
            } else {
                VStack(spacing: 12) {
                    ForEach(options) { option in
                        row(option, camp: camp)
                    }
                }
            }
        }
        .padding(20)
        .stokeSurface(cornerRadius: 24)
    }

    private func row(_ option: UpgradeOption, camp: SettlementStore) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(option.title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(StokeTheme.ink)
                    Text(option.fromLevel == 0 ? "Place it in camp" : "Level \(option.fromLevel) to \(option.toLevel)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(StokeTheme.inkMuted)
                    Text(option.payoff)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(StokeTheme.terracottaDeep)
                        .fixedSize(horizontal: false, vertical: true)
                    if let block = option.block {
                        Label(block.message, systemImage: "lock.fill")
                            .font(.caption)
                            .foregroundStyle(StokeTheme.inkMuted)
                    } else {
                        HStack(spacing: 10) {
                            if option.cost.wood > 0 { cost("tree.fill", option.cost.wood, have: camp.woodOnHand) }
                            if option.cost.stone > 0 { cost("mountain.2.fill", option.cost.stone, have: camp.stoneOnHand) }
                        }
                    }
                }

                Spacer(minLength: 0)

                if option.block == nil {
                    Button(option.fromLevel == 0 ? "Build" : "Upgrade") { buy(option) }
                        .buttonStyle(.borderedProminent)
                        .tint(StokeTheme.buttonFill)
                        .controlSize(.small)
                        .disabled(!option.affordable)
                }
            }

            // Before → after so you can see what changes.
            preview(option)
        }
        .padding(12)
        .background(Color.white.opacity(0.45), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .opacity(option.block == nil ? 1 : 0.7)
    }

    private func preview(_ option: UpgradeOption) -> some View {
        HStack(spacing: 10) {
            previewTile(label: option.fromLevel == 0 ? "Now" : "Lv \(option.fromLevel)", dimmed: true) {
                previewArt(option, level: max(option.fromLevel, 1), placed: option.fromLevel > 0)
            }
            Image(systemName: "arrow.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(StokeTheme.inkMuted)
            previewTile(label: option.fromLevel == 0 ? "Built" : "Lv \(option.toLevel)", dimmed: false) {
                previewArt(option, level: option.toLevel, placed: true)
            }
            Spacer(minLength: 0)
        }
    }

    private func previewTile<Content: View>(label: String, dimmed: Bool, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.85))
                content()
                    .opacity(dimmed ? 0.55 : 1)
            }
            .frame(width: 72, height: 64)
            Text(label)
                .font(.caption2.weight(.bold))
                .foregroundStyle(StokeTheme.inkMuted)
        }
    }

    @ViewBuilder
    private func previewArt(_ option: UpgradeOption, level: Int, placed: Bool) -> some View {
        if let kind = option.kind {
            if placed {
                BuildingArt(kind: kind, index: 0, level: level)
                    .scaleEffect(0.55 + 0.08 * CGFloat(level - 1))
                    .offset(y: 4)
            } else {
                Image(systemName: "plus")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(StokeTheme.inkMuted)
            }
        } else if option.extra == .palisade {
            if placed {
                PalisadeView(level: level, compact: true)
                    .frame(width: 60, height: 40)
                    .offset(y: 6)
            } else {
                Image(systemName: "plus")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(StokeTheme.inkMuted)
            }
        } else if placed {
            BannerView(level: level)
                .scaleEffect(0.85)
        } else {
            Image(systemName: "plus")
                .font(.title3.weight(.bold))
                .foregroundStyle(StokeTheme.inkMuted)
        }
    }

    private func cost(_ symbol: String, _ need: Int, have: Int) -> some View {
        Label("\(need)", systemImage: symbol)
            .font(.caption.weight(.bold))
            .monospacedDigit()
            .foregroundStyle(have >= need ? StokeTheme.sageDeep : StokeTheme.terracottaDeep)
    }

    private func buy(_ option: UpgradeOption) {
        var bought = false
        withAnimation(reduceMotion ? nil : .spring(response: 0.5, dampingFraction: 0.65)) {
            bought = programStore.settlement.upgrade(option.target)
        }
        if bought {
            programStore.settlement.claimGathererYield(days: programStore.currentPeriod.datesInPeriod())
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}

/// Buildings you haven't unlocked yet, greyed out, with what it takes to get them.
struct ComingUpPanel: View {
    @Environment(ProgramStore.self) private var programStore

    var body: some View {
        let camp = programStore.settlement
        let upcoming = camp.comingUp

        if !upcoming.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Text("Coming up")
                    .font(.footnote.weight(.bold))
                    .textCase(.uppercase)
                    .tracking(1.2)
                    .foregroundStyle(StokeTheme.inkMuted)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(upcoming.enumerated()), id: \.element.id) { offset, item in
                            tile(item, isNext: offset == 0)
                        }
                    }
                    .padding(.vertical, 2)
                }

            }
            .padding(20)
            .stokeSurface(cornerRadius: 24)
        }
    }

    private func tile(_ item: ComingUp, isNext: Bool) -> some View {
        VStack(spacing: 8) {
            ZStack(alignment: .topTrailing) {
                BuildingArt(kind: item.kind, index: 0)
                    .saturation(item.isUnlocked ? 1 : 0)
                    .opacity(item.isUnlocked ? 1 : 0.45)
                    .frame(width: 60, height: 56)
                if !item.isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(5)
                        .background(Circle().fill(StokeTheme.inkMuted))
                        .offset(x: 6, y: -6)
                }
            }
            Text(item.kind == .cottage ? "Cottages" : item.kind.title)
                .font(.caption.weight(.bold))
                .foregroundStyle(StokeTheme.ink)
            Text(item.isUnlocked ? (isNext ? "Next up" : "Unlocked") : "Camp level \(item.campLevelNeeded)")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(item.isUnlocked ? StokeTheme.sageDeep : StokeTheme.inkMuted)
        }
        .frame(width: 92)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.5), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// This week's three side challenges. Finishing one pays bonus wood and stone.
struct ChallengesPanel: View {
    @Environment(ProgramStore.self) private var programStore

    var body: some View {
        let statuses = programStore.challengeStatuses

        if !statuses.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text("This week's challenges")
                        .font(.footnote.weight(.bold))
                        .textCase(.uppercase)
                        .tracking(1.2)
                        .foregroundStyle(StokeTheme.terracottaDeep)
                    Spacer()
                    Text("\(statuses.filter(\.isDone).count) of \(statuses.count)")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
                VStack(spacing: 10) {
                    ForEach(statuses) { status in
                        ChallengeRow(status: status)
                    }
                }
            }
            .padding(16)
            .stokeSurface(cornerRadius: 24)
        }
    }
}

struct ChallengeRow: View {
    let status: SettlementStore.ChallengeStatus

    var body: some View {
        let fraction = Double(status.current) / Double(max(status.goal, 1))
        HStack(spacing: 12) {
            Image(systemName: status.isDone ? "checkmark" : status.challenge.symbol)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(status.isDone ? .white : StokeTheme.terracottaDeep)
                .frame(width: 38, height: 38)
                .background(Circle().fill(status.isDone ? StokeTheme.sageDeep : StokeTheme.terracotta.opacity(0.14)))

            VStack(alignment: .leading, spacing: 5) {
                Text(status.challenge.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(StokeTheme.ink)
                Text(status.challenge.detail)
                    .font(.caption)
                    .foregroundStyle(StokeTheme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                if !status.isDone, status.goal > 1 {
                    ProgressView(value: fraction)
                        .tint(StokeTheme.terracotta)
                }
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 2) {
                Label("\(status.challenge.reward.wood)", systemImage: "tree.fill")
                Label("\(status.challenge.reward.stone)", systemImage: "mountain.2.fill")
            }
            .font(.caption.weight(.bold))
            .foregroundStyle(status.isDone ? StokeTheme.inkMuted : StokeTheme.terracottaDeep)
        }
        .padding(10)
        .background(Color.white.opacity(0.45), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .opacity(status.isDone ? 0.75 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(status.challenge.title). \(status.isDone ? "Done" : "\(status.current) of \(status.goal)"). \(status.challenge.detail)")
    }
}

/// One line on Home: how many of this week's challenges are done. Tap to see them in the camp.
struct ChallengesStrip: View {
    @Environment(ProgramStore.self) private var programStore
    let onOpen: () -> Void

    var body: some View {
        let statuses = programStore.challengeStatuses
        if !statuses.isEmpty {
            Button(action: onOpen) {
                HStack(spacing: 12) {
                    Text("Weekly challenges")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(StokeTheme.ink)
                    Spacer()
                    HStack(spacing: 6) {
                        ForEach(statuses) { status in
                            Image(systemName: status.isDone ? "checkmark.circle.fill" : status.challenge.symbol)
                                .font(.system(size: 16))
                                .foregroundStyle(status.isDone ? StokeTheme.sageDeep : StokeTheme.inkMuted)
                        }
                    }
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(StokeTheme.inkMuted)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .stokeSurface(cornerRadius: 20)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Weekly challenges, \(statuses.filter(\.isDone).count) of \(statuses.count) done")
            .accessibilityHint("Opens your camp")
        }
    }
}

/// Camp → Outpost → Village ladder, with the next stage always in sight.
struct CampStagePanel: View {
    @Environment(ProgramStore.self) private var programStore

    var body: some View {
        let camp = programStore.settlement
        let stage = camp.stage
        VStack(alignment: .leading, spacing: 14) {
            Text("Settlement")
                .font(.footnote.weight(.bold))
                .textCase(.uppercase)
                .tracking(1.2)
                .foregroundStyle(StokeTheme.terracottaDeep)

            HStack(spacing: 8) {
                ForEach(CampStage.allCases, id: \.self) { step in
                    let reached = stage >= step
                    VStack(spacing: 6) {
                        Circle()
                            .fill(reached ? StokeTheme.terracotta : StokeTheme.paceTrack.opacity(0.7))
                            .frame(width: 12, height: 12)
                            .overlay {
                                if step == stage {
                                    Circle().stroke(StokeTheme.emberTop, lineWidth: 2).frame(width: 18, height: 18)
                                }
                            }
                        Text(step.title)
                            .font(.caption.weight(step == stage ? .bold : .semibold))
                            .foregroundStyle(reached ? StokeTheme.ink : StokeTheme.inkMuted)
                    }
                    .frame(maxWidth: .infinity)
                    if step != CampStage.allCases.last {
                        Rectangle()
                            .fill(stage > step ? StokeTheme.terracotta.opacity(0.7) : StokeTheme.paceTrack.opacity(0.6))
                            .frame(height: 2)
                            .offset(y: -10)
                    }
                }
            }

            // Stage meaning + next unlock rules live in CampStage; the ladder above is enough in-app.
        }
        .padding(20)
        .stokeSurface(cornerRadius: 24)
    }
}

/// Mystery chests and crates — discoveries, not a shop shelf.
struct SurpriseRewardsPanel: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let drops = programStore.settlement.surprises.suffix(6).reversed()
        if !programStore.settlement.surprises.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Discoveries")
                        .font(.footnote.weight(.bold))
                        .textCase(.uppercase)
                        .tracking(1.2)
                        .foregroundStyle(StokeTheme.terracottaDeep)
                    Spacer()
                    let unopened = programStore.settlement.unopenedSurprises.count
                    if unopened > 0 {
                        Text("\(unopened) to open")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(StokeTheme.terracottaDeep)
                    }
                }

                VStack(spacing: 10) {
                    ForEach(Array(drops)) { drop in
                        surpriseRow(drop)
                    }
                }
            }
            .padding(20)
            .stokeSurface(cornerRadius: 24)
        }
    }

    private func surpriseRow(_ drop: SurpriseDrop) -> some View {
        HStack(spacing: 12) {
            Image(systemName: drop.opened ? "checkmark.seal.fill" : drop.kind.symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(drop.opened ? StokeTheme.sageDeep : .white)
                .frame(width: 40, height: 40)
                .background(
                    Circle().fill(drop.opened ? StokeTheme.sage.opacity(0.2) : StokeTheme.terracotta)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(drop.opened ? drop.kind.title : drop.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(StokeTheme.ink)
                Text(drop.opened ? drop.kind.detail : "Tap to open. You won't know what's inside.")
                    .font(.caption)
                    .foregroundStyle(StokeTheme.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            if !drop.opened {
                Button("Open") { open(drop) }
                    .buttonStyle(.borderedProminent)
                    .tint(StokeTheme.buttonFill)
                    .controlSize(.small)
            } else {
                VStack(alignment: .trailing, spacing: 2) {
                    Label("\(drop.kind.payout.wood)", systemImage: "tree.fill")
                    Label("\(drop.kind.payout.stone)", systemImage: "mountain.2.fill")
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(StokeTheme.inkMuted)
            }
        }
        .padding(10)
        .background(Color.white.opacity(0.45), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func open(_ drop: SurpriseDrop) {
        var opened = false
        withAnimation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.7)) {
            opened = programStore.settlement.openSurprise(drop.id) != nil
        }
        if opened {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
