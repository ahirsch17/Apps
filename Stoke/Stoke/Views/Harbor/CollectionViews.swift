import SwiftUI

extension CollectibleSet {
    var inkIcon: InkIcon {
        switch self {
        case .boats: .boat
        case .figureheads: .figurehead
        case .lighthouses: .lighthouse
        case .creatures: .creature
        case .banners: .banner
        }
    }
}

/// Chests waiting to be opened, plus the collection count. Hidden when there's nothing to show yet.
struct ChestsCard: View {
    let pending: Int
    let collection: HarborCollection
    var onOpen: () -> Void
    var onCollection: () -> Void

    var body: some View {
        LedgerSection("The hold") {
            Text("\(collection.uniqueCount) of \(CollectibleCatalog.all.count) logged")
                .font(Logbook.figures(13, .medium))
                .foregroundStyle(Logbook.inkSoft)
        } content: {
            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    InkIconView(.chest, size: 54, color: Logbook.ropeDeep, weight: 1.5)
                    if pending > 0 {
                        Stamp(top: "Aboard", main: "\(pending)", color: Logbook.sea, size: 62, tilt: -12)
                            .offset(x: 30, y: -14)
                    }
                }
                .frame(width: 92, height: 70, alignment: .leading)
                VStack(alignment: .leading, spacing: 4) {
                    Text(pending > 0 ? (pending == 1 ? "A chest in the hold" : "\(pending) chests in the hold") : "Your collection")
                        .font(Logbook.heading(20))
                        .foregroundStyle(Logbook.ink)
                    Text("One every 30 zone minutes. Can't be bought.")
                        .font(Logbook.text(14))
                        .foregroundStyle(Logbook.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 18) {
                if pending > 0 {
                    Button(action: onOpen) {
                        Text("Open").frame(minWidth: 96, minHeight: 44)
                    }
                    .buttonStyle(LogbookButtonStyle(kind: .ink))
                }
                Button("See the collection", action: onCollection)
                    .buttonStyle(LogbookButtonStyle(kind: .text))
            }
            .padding(.top, 2)
        }
    }
}

/// This week's optional workout-type challenges. Each one finished adds a building to its own branch.
struct SideQuestsCard: View {
    let quests: [SideQuestProgress]

    var body: some View {
        LedgerSection("Side quests") {
            Text("optional · this week")
                .font(Logbook.note(14))
                .foregroundStyle(Logbook.inkSoft)
        } content: {
            VStack(spacing: 0) {
                ForEach(quests) { quest in
                    HStack(alignment: .center, spacing: 12) {
                        InkIconView(icon(quest.quest), size: 24, color: quest.done ? Logbook.seafoam : Logbook.ink, weight: 1.6)
                            .frame(width: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(quest.quest.detail)
                                .font(Logbook.text(15, .medium))
                                .foregroundStyle(Logbook.ink)
                                .strikethrough(quest.done, color: Logbook.ink.opacity(0.5))
                            Text(quest.done ? "\(quest.quest.branch.name) built" : "Builds the \(quest.quest.branch.name.lowercased())")
                                .font(Logbook.note(14))
                                .foregroundStyle(quest.done ? Logbook.seafoam : Logbook.inkSoft)
                        }
                        Spacer(minLength: 6)
                        if quest.done {
                            InkIconView(.check, size: 20, color: Logbook.seafoam, weight: 2.4)
                        } else {
                            TallyMarks(count: min(quest.progress, quest.quest.goal), goal: quest.quest.goal)
                        }
                    }
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { InkRule() }
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(quest.done ? "Done" : "\(min(quest.progress, quest.quest.goal)) of \(quest.quest.goal)")
                }
            }
        }
    }

    private func icon(_ quest: SideQuest) -> InkIcon {
        switch quest {
        case .intervals: .intervals
        case .longEasy: .longEasy
        case .strength: .strength
        }
    }
}

/// Every collectible set, with missing pieces greyed out.
struct CollectionView: View {
    let collection: HarborCollection
    var animals: [HarborAnimal] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("Collection")
                                .font(Logbook.display(36))
                                .foregroundStyle(Logbook.ink)
                            Spacer()
                            Text("\(collection.uniqueCount)/\(CollectibleCatalog.all.count)")
                                .font(Logbook.display(26, relativeTo: .title2))
                                .foregroundStyle(Logbook.inkSoft)
                        }
                        Text("Everything here came from working out.")
                            .font(Logbook.note(16))
                            .foregroundStyle(Logbook.inkSoft)
                    }
                    .padding(.top, 44)
                    animalSection
                    ForEach(CollectibleSet.allCases) { set in
                        let items = CollectibleCatalog.items(in: set)
                        LedgerSection(set.name) {
                            Text("\(collection.count(in: set)) of \(items.count)")
                                .font(Logbook.figures(13, .medium))
                                .foregroundStyle(Logbook.inkSoft)
                        } content: {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 98), spacing: 0)], spacing: 0) {
                                ForEach(items) { item in tile(item) }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(PaperBackground())

            Button { dismiss() } label: { Text("Done").frame(minHeight: 36) }
                .buttonStyle(LogbookButtonStyle(kind: .outline))
                .background(Logbook.paper, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                .padding(.top, 14)
                .padding(.trailing, 20)
        }
        .preferredColorScheme(.light)
    }

    /// Everyone who lives here, newest first, then how many are still out there.
    private var animalSection: some View {
        var seen = Set<String>()
        let known = animals.reversed().filter { seen.insert($0.name).inserted }
        return LedgerSection("Animals") {
            Text("\(known.count) of \(HarborAnimal.total)")
                .font(Logbook.figures(13, .medium))
                .foregroundStyle(Logbook.inkSoft)
        } content: {
            if known.isEmpty {
                Text("One moves in each day you get ten points or lift.")
                    .font(Logbook.note(16))
                    .foregroundStyle(Logbook.inkSoft)
                    .padding(.vertical, 12)
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 98), spacing: 0)], spacing: 12) {
                ForEach(known, id: \.name) { animal in
                    VStack(spacing: 2) {
                        AnimalPicture(animal: animal, size: 82)
                        Text(animal.name)
                            .font(Logbook.text(14, .medium))
                            .foregroundStyle(Logbook.ink)
                            .multilineTextAlignment(.center)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.top, 8)
        }
    }

    private func tile(_ item: Collectible) -> some View {
        let owned = collection.owns(item)
        return VStack(spacing: 6) {
            ZStack {
                if owned {
                    Circle().fill(item.rarity.color.opacity(0.16)).frame(width: 60, height: 60)
                } else {
                    Circle().fill(Logbook.ink.opacity(0.05)).frame(width: 60, height: 60)
                }
                InkIconView(item.set.inkIcon, size: 34, color: owned ? Logbook.ink : Logbook.inkFaint, weight: 1.5)
            }
            Text(owned ? item.name : "Not yet")
                .font(owned ? Logbook.text(14, .medium) : Logbook.note(14))
                .foregroundStyle(owned ? Logbook.ink : Logbook.inkSoft)
                .lineLimit(2)
                .multilineTextAlignment(.center)
            Text(item.rarity.name)
                .font(Logbook.text(13, .bold))
                .foregroundStyle(owned ? item.rarity.color : Logbook.inkSoft.opacity(0.7))
        }
        .frame(maxWidth: .infinity, minHeight: 112)
        .padding(.vertical, 8)

        .accessibilityElement(children: .combine)
        .accessibilityLabel(owned ? "\(item.name), \(item.rarity.name)" : "Missing \(item.rarity.name) piece")
    }
}
