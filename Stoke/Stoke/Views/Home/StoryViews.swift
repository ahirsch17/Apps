import SwiftUI

/// Where the island's story stands, told by someone who lives there, and what's coming after the build going up now.
struct StoryCard: View {
    var harbor: HarborState

    var body: some View {
        let story = harbor.story
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                LogLabel(story.chapter, color: harbor.sharks > 0 || harbor.economy.closed > 0 ? Logbook.signal : Logbook.sea)
                Spacer(minLength: 8)
                if !harbor.isCampStage {
                    Text("\(harbor.villagers) \(harbor.villagers == 1 ? "villager" : "villagers")")
                        .font(Logbook.text(14, .medium))
                        .foregroundStyle(Logbook.inkSoft)
                }
            }
            Text(story.title)
                .font(Logbook.heading(22))
                .foregroundStyle(Logbook.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .top, spacing: 10) {
                FolkFace(name: story.speaker)
                VStack(alignment: .leading, spacing: 3) {
                    Text("“\(story.line)”")
                        .font(Logbook.text(15))
                        .foregroundStyle(Logbook.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(story.speaker)
                        .font(Logbook.text(13, .semibold))
                        .foregroundStyle(Logbook.inkSoft)
                }
            }
            .accessibilityElement(children: .combine)
            if let here = harbor.chapter {
                HStack(spacing: 3) {
                    ForEach(0..<HarborChapter.buildsEach, id: \.self) { k in
                        Capsule()
                            .fill(k < here.step ? Logbook.grass : k == here.step ? Logbook.rope : Logbook.paperDeep)
                            .overlay { Capsule().strokeBorder(Logbook.ink, lineWidth: 1.5) }
                            .frame(height: 12)
                    }
                }
                .accessibilityElement()
                .accessibilityLabel("\(here.step) of \(HarborChapter.buildsEach) built in \(here.chapter.inline)")
            }
            let next = harbor.upcoming()
            if !next.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Coming up")
                        .font(Logbook.text(14, .semibold))
                        .foregroundStyle(Logbook.inkSoft)
                    HStack(alignment: .top, spacing: 8) {
                        ForEach(next) { project in
                            VStack(spacing: 4) {
                                BuildPicture(picture: harbor.order.picture(of: project), size: 52)
                                    .opacity(0.85)
                                Text(project.name)
                                    .font(Logbook.text(13, .medium))
                                    .foregroundStyle(Logbook.ink)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.85)
                            }
                            .frame(maxWidth: .infinity)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .floatingPanel(fill: Color(hex: 0xDDF1F2))
    }
}

/// A villager's initial in a color of their own.
struct FolkFace: View {
    var name: String

    private var tint: Color {
        let colors = [Logbook.sea, Logbook.seafoam, Logbook.ropeDeep, Logbook.signal, Logbook.ink]
        return colors[name.unicodeScalars.reduce(0) { $0 + Int($1.value) } % colors.count]
    }

    var body: some View {
        Text(String(name.prefix(1)))
            .font(Logbook.fixedDisplay(19))
            .foregroundStyle(.white)
            .frame(width: 36, height: 36)
            .background(tint, in: Circle())
            .overlay { Circle().strokeBorder(Logbook.ink, lineWidth: 2) }
            .accessibilityHidden(true)
    }
}

/// Active days in a row, on the week's tally.
struct StreakLine: View {
    var streak: DayStreak

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                InkIconView(.campfire, size: 16, color: streak.days > 0 ? Logbook.paper : Logbook.inkSoft, weight: 2)
                Text("\(streak.days)")
                    .font(Logbook.figures(15, .bold))
                    .foregroundStyle(streak.days > 0 ? Logbook.paper : Logbook.inkSoft)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(streak.days > 0 ? (streak.doneToday ? Logbook.seafoam : Logbook.ropeDeep) : Logbook.paperDeep, in: Capsule())
            .overlay { Capsule().strokeBorder(Logbook.ink, lineWidth: 2) }
            Text(streak.line)
                .font(Logbook.text(14, .medium))
                .foregroundStyle(streak.needsToday ? Logbook.ropeDeep : Logbook.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
