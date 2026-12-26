import SwiftUI

/// The camp on Home, as one bar under the embers. Tap it to open the full camp.
struct CampBarView: View {
    @Environment(ProgramStore.self) private var programStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let onOpen: () -> Void

    var body: some View {
        let camp = programStore.settlement

        Button(action: onOpen) {
            HStack(spacing: 14) {
                thumbnail(camp: camp)

                VStack(alignment: .leading, spacing: 5) {
                    Text("Your camp")
                        .font(.system(.headline, design: .serif))
                        .foregroundStyle(StokeTheme.ink)
                    Text(statusLine(camp: camp))
                        .font(.subheadline)
                        .foregroundStyle((camp.canBuildNext || camp.readyUpgrade != nil) ? StokeTheme.terracottaDeep : StokeTheme.inkMuted)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    HStack(spacing: 12) {
                        resource(symbol: "tree.fill", value: camp.woodOnHand, hint: "Easy minutes")
                        resource(symbol: "mountain.2.fill", value: camp.stoneOnHand, hint: "Hard + lifts")
                    }
                    .padding(.top, 2)
                }

                Spacer(minLength: 0)

                Image(systemName: (camp.canBuildNext || camp.readyUpgrade != nil) ? "hammer.fill" : "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle((camp.canBuildNext || camp.readyUpgrade != nil) ? .white : StokeTheme.inkMuted)
                    .frame(width: 34, height: 34)
                    .background(
                        Circle().fill((camp.canBuildNext || camp.readyUpgrade != nil) ? StokeTheme.terracotta : StokeTheme.paceTrack.opacity(0.7))
                    )
            }
            .padding(14)
            .stokeSurface(cornerRadius: 24)
            .overlay(alignment: .topTrailing) {
                if let gain = camp.lastGain {
                    GainChip(gain: gain)
                        .offset(x: -10, y: -12)
                        .transition(reduceMotion ? .opacity : .scale(scale: 0.8).combined(with: .opacity))
                        .task(id: gain.id) {
                            try? await Task.sleep(for: .seconds(3))
                            guard !Task.isCancelled else { return }
                            withAnimation { programStore.settlement.clearLastGain() }
                        }
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens your camp")
    }

    private func thumbnail(camp: SettlementStore) -> some View {
        let kind = camp.built.last ?? .campfire
        return ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.74, green: 0.87, blue: 0.91), Color(red: 0.84, green: 0.90, blue: 0.74)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            BuildingArt(kind: kind, index: camp.built.count)
                .scaleEffect(0.85)
                .offset(y: 4)
        }
        .frame(width: 66, height: 66)
        .accessibilityHidden(true)
    }

    private func resource(symbol: String, value: Int, hint: String) -> some View {
        Label {
            Text("\(value)")
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
        } icon: {
            Image(systemName: symbol)
                .font(.caption)
                .foregroundStyle(StokeTheme.terracottaDeep)
        }
        .foregroundStyle(StokeTheme.ink)
        .accessibilityLabel("\(value) \(hint)")
    }

    private func statusLine(camp: SettlementStore) -> String {
        if camp.plotsFull {
            if let upgrade = camp.readyUpgrade { return "Upgrade ready: \(upgrade.title) to level \(upgrade.toLevel)" }
            return "Camp is full for now. More land is coming."
        }
        if camp.permits > 0, camp.nextBuildIsLocked {
            return "Raise your Campfire to level \(CampUpgrades.campLevelNeeded(toPlace: camp.nextKind)) to build the \(camp.nextKind.title)."
        }
        if camp.permits > 0, camp.canAffordNext { return "Build ready: \(camp.nextKind.title)" }
        if camp.permits > 0 {
            return "\(camp.nextKind.title) needs \(shortfallText(camp.shortfall))"
        }
        if let upgrade = camp.readyUpgrade {
            return "Upgrade ready: \(upgrade.title) to level \(upgrade.toLevel)"
        }
        return "Next: \(camp.nextKind.title). Hit your goal to unlock it."
    }

    private func shortfallText(_ shortfall: Cost) -> String {
        var parts: [String] = []
        if shortfall.wood > 0 { parts.append("\(shortfall.wood) more wood") }
        if shortfall.stone > 0 { parts.append("\(shortfall.stone) more stone") }
        return parts.joined(separator: " and ")
    }
}

struct GainChip: View {
    let gain: SettlementStore.Gain

    var body: some View {
        HStack(spacing: 6) {
            if gain.wood > 0 {
                Label("+\(gain.wood)", systemImage: "tree.fill")
            }
            if gain.stone > 0 {
                Label("+\(gain.stone)", systemImage: "mountain.2.fill")
            }
        }
        .font(.caption.weight(.bold))
        .foregroundStyle(StokeTheme.terracottaDeep)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white, in: Capsule())
        .shadow(color: StokeTheme.emberBottom.opacity(0.25), radius: 8, y: 3)
        .accessibilityLabel("Gathered \(gain.wood) wood and \(gain.stone) stone")
    }
}
