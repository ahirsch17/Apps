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
            PaperBackground()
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
            Text(isExistingPlayer ? "Who settles your island?" : "Who washed ashore with you?")
                .font(Logbook.display(36))
                .foregroundStyle(Logbook.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(isExistingPlayer
                 ? "Everything you built stays. This decides what goes up next and how it looks."
                 : "They help you rebuild. All three move at the same pace.")
                .font(Logbook.text(17))
                .foregroundStyle(Logbook.inkSoft)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 0) {
                ForEach(HarborFounder.allCases) { founder in
                    FounderEntry(founder: founder, selected: selected == founder) {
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
                Text(selected.map { "Start with \($0.name.replacingOccurrences(of: "The ", with: "the "))" } ?? "Choose one")
                    .frame(maxWidth: .infinity, minHeight: 54)
            }
            .buttonStyle(LogbookButtonStyle(kind: selected == nil ? .outline : .signal))
            .disabled(selected == nil)
            .opacity(selected == nil ? 0.6 : 1)
            .padding(.top, 6)

            Text("You choose once.")
                .font(Logbook.note(14))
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
                        .font(Logbook.text(16))
                        .foregroundStyle(Logbook.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(selected ? Logbook.seafoam : Logbook.inkFaint)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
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
}
