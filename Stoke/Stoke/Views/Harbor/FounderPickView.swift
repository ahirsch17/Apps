import SwiftUI

/// Choose who settles the island. Shown once: after onboarding for new players, and once for existing players,
/// whose planks and landmarks stay exactly as they were (only what gets built next, and how, changes).
struct FounderPickView: View {
    var isExistingPlayer: Bool
    /// Off only for still renders, which can't draw a scroll view.
    var scrolls = true
    var onPick: (HarborFounder) -> Void

    @State private var selected: HarborFounder?

    var body: some View {
        ZStack {
            PaperBackground(chart: true)
            if scrolls {
                ScrollView { content }
            } else {
                content
            }
        }
        .preferredColorScheme(.light)
        .interactiveDismissDisabled()
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            LogLabel(isExistingPlayer ? "Harbor register · new entry" : "Harbor register", color: Logbook.ropeDeep)
            Text(isExistingPlayer ? "Who settles your island?" : "Who washed ashore with you?")
                .font(Logbook.display(36))
                .foregroundStyle(Logbook.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(isExistingPlayer
                 ? "Your planks, builds and landmarks stay put. The founder decides what goes up next, and how it looks."
                 : "A wrecked boat, and a village everyone gave up on. Your first minutes of effort light a fire. Then every point mends something, until people move back in. Same pace for all three founders, each with their own kit.")
                .font(Logbook.text(15))
                .foregroundStyle(Logbook.inkSoft)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 0) {
                InkRule(color: Logbook.ink.opacity(0.55), double: true)
                ForEach(HarborFounder.allCases) { founder in
                    FounderEntry(founder: founder, selected: selected == founder, isExistingPlayer: isExistingPlayer) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) { selected = founder }
                        UISelectionFeedbackGenerator().selectionChanged()
                    }
                    InkRule()
                }
            }

            Button {
                guard let selected else { return }
                LogHaptics.success()
                onPick(selected)
            } label: {
                Text(selected.map { "Settle with \($0.name.replacingOccurrences(of: "The ", with: "the "))" } ?? "Pick a founder")
                    .frame(maxWidth: .infinity, minHeight: 54)
            }
            .buttonStyle(LogbookButtonStyle(kind: selected == nil ? .outline : .signal))
            .disabled(selected == nil)
            .opacity(selected == nil ? 0.6 : 1)
            .padding(.top, 6)

            Text("You pick once. Nothing to buy, ever.")
                .font(Logbook.note(13))
                .foregroundStyle(Logbook.inkSoft)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 28)
    }
}

private struct FounderEntry: View {
    let founder: HarborFounder
    let selected: Bool
    var isExistingPlayer = true
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 16) {
                InkIconView(icon, size: 46, color: selected ? Logbook.ink : Logbook.inkSoft, weight: 1.4)
                    .frame(width: 52, height: 52)
                    .background(Circle().fill(selected ? Logbook.paperDeep : Color.clear))

                VStack(alignment: .leading, spacing: 5) {
                    Text(founder.name)
                        .font(Logbook.heading(24))
                        .foregroundStyle(Logbook.ink)
                    Text(founder.pitch)
                        .font(Logbook.text(14))
                        .foregroundStyle(Logbook.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(founder.perk.uppercased())
                        .font(Logbook.text(11, .bold))
                        .tracking(1.2)
                        .foregroundStyle(Logbook.ropeDeep)
                        .padding(.top, 2)
                    Text(firstBuilds)
                        .font(Logbook.note(13))
                        .foregroundStyle(Logbook.inkSoft)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .topTrailing) {
                if selected {
                    Stamp(top: "Signed", main: "Yes", color: Logbook.signal, size: 70, tilt: 12)
                        .transition(.scale(scale: 1.8).combined(with: .opacity))
                        .padding(.top, 6)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var icon: InkIcon {
        switch founder {
        case .fisher: .fisher
        case .builder: .builder
        case .ranger: .ranger
        }
    }

    private var firstBuilds: String {
        if !isExistingPlayer {
            return "Washes up with \(ShipwreckCamp.startingKit(founder: founder)). First build: \(ShipwreckCamp.raftName(founder: founder).lowercased())."
        }
        return "First up: " + (1...2).map { HarborState.project(at: $0, founder: founder).name.lowercased() }.joined(separator: ", ")
    }
}
