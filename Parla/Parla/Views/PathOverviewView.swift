import SwiftUI

/// Step-back map, near-term only by default. Full path is opt-in so fluency doesn’t feel like 5%.
struct PathOverviewView: View {
    @EnvironmentObject private var settings: SettingsStore
    var compact: Bool = false

    @State private var celebratingID: String?
    @State private var showFarRoad = false
    @State private var warmupTopic: PathTopic?
    @State private var testOutFrom: Int?

    private var chapters: [StoryChapter] { StoryPath.chapters(for: settings.language) }
    private var current: StoryChapter? { settings.currentChapter }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                nearTermHeader

                TownMapView(
                    language: settings.language,
                    currentTopicID: current?.topic.id,
                    passedKinds: Set(settings.passedScenes.compactMap { id -> String? in
                        guard let dash = id.firstIndex(of: "-") else { return nil }
                        return String(id[id.index(after: dash)...])
                    }),
                    onDark: false
                )
                .padding(14)
                .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Parla.line, lineWidth: 1)
                )

                if let current, !settings.chapterLocked(current) {
                    if let pin = TownGeography.pin(for: settings.language, topicID: current.topic.id) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(pin.title)
                                .font(Parla.uiBold(16))
                                .foregroundStyle(Parla.ink)
                            Text(pin.history)
                                .font(Parla.ui(14))
                                .foregroundStyle(Parla.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Parla.accentSoft.opacity(0.55), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    currentHero(current)
                    warmupCard(current.topic)
                    comingUp(after: current)
                    testOutRow(current)
                } else if chapters.allSatisfy({ settings.passedScenes.contains($0.topic.id) }) {
                    journeyComplete
                }

                // Far road is optional, looking at the whole mountain is often discouraging.
                DisclosureGroup(isExpanded: $showFarRoad) {
                    farRoadList
                        .padding(.top, 8)
                } label: {
                    Text(showFarRoad ? "Hide the whole story" : "See the whole story")
                        .font(Parla.uiBold(14))
                        .foregroundStyle(Parla.muted)
                }
                .tint(Parla.muted)

                Text("Fluency takes months of speaking. Today only has to deepen this place with \(settings.character.name).")
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.faint)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .padding(.bottom, 28)
        }
        .background(Parla.bg.ignoresSafeArea())
        .navigationTitle("Journey")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $warmupTopic) { topic in
            WarmupView(topic: topic)
                .environmentObject(settings)
        }
        .fullScreenCover(isPresented: Binding(get: { testOutFrom != nil }, set: { if !$0 { testOutFrom = nil } })) {
            PlacementView(testOutFrom: testOutFrom, onDone: { testOutFrom = nil })
                .environmentObject(settings)
        }
        .onChange(of: settings.passedScenes) { old, new in
            guard new.count > old.count else { return }
            let unlocked = new.subtracting(old)
            if let topicID = unlocked.first,
               let just = chapters.first(where: { $0.topic.id == topicID }) {
                withAnimation(.easeInOut(duration: 0.45)) {
                    celebratingID = just.id
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    withAnimation { celebratingID = nil }
                }
            }
        }
    }

    /// What the journey is, in one look: your story, one place at a time.
    private var nearTermHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your story in \(settings.language.displayName)")
                .font(Parla.display(24))
                .foregroundStyle(Parla.ink)
            Text("Each chapter is a new place and a new shift. Finish one and the next opens, with better pay for your home.")
                .font(Parla.ui(14))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 14) {
                Label(settings.relationshipLabel, systemImage: "heart.fill")
                    .foregroundStyle(Parla.accent)
                Label(settings.streakLabel, systemImage: settings.practicedToday ? "flame.fill" : "flame")
                    .foregroundStyle(settings.practicedToday ? Parla.turn : Parla.muted)
            }
            .font(Parla.caption(12))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
    }

    /// Too easy? Say the hardest lines of this stage and skip to the next one.
    private func testOutRow(_ chapter: StoryChapter) -> some View {
        let topics = SpeakPath.topics(for: settings.language)
        let index = topics.firstIndex { $0.id == chapter.topic.id } ?? 0
        let stage = topics.indices.contains(index) ? topics[index].stage : nil
        let stageLeft = topics[index...].prefix { $0.stage == stage }.count
        return Button {
            testOutFrom = index
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "forward.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Parla.accent)
                    .frame(width: 32, height: 32)
                    .background(Parla.accentSoft, in: Circle())
                VStack(alignment: .leading, spacing: 1) {
                    Text("Too easy? Test out")
                        .font(Parla.uiBold(15))
                        .foregroundStyle(Parla.ink)
                    Text("Say a few lines and skip the next \(stageLeft) \(stageLeft == 1 ? "place" : "places"). Skipped places don’t pay.")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Parla.faint)
            }
            .padding(14)
            .background(Parla.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func pay(for chapter: StoryChapter) -> Int {
        let index = SpeakPath.topics(for: settings.language).firstIndex { $0.id == chapter.topic.id } ?? 0
        return RewardCalculator.basePay(chapterIndex: index)
    }

    /// The next few places, with what each one pays, so there's always something ahead.
    @ViewBuilder
    private func comingUp(after chapter: StoryChapter) -> some View {
        let upcoming = chapters.drop { $0.id != chapter.id }.dropFirst().prefix(3)
        if !upcoming.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text("Coming up")
                    .font(Parla.caption(12))
                    .foregroundStyle(Parla.muted)
                    .padding(.bottom, 8)
                ForEach(Array(upcoming)) { next in
                    HStack(spacing: 12) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 13))
                            .foregroundStyle(Parla.faint)
                            .frame(width: 32, height: 32)
                            .background(Parla.canvas, in: Circle())
                        VStack(alignment: .leading, spacing: 1) {
                            Text(next.title)
                                .font(Parla.uiBold(15))
                                .foregroundStyle(Parla.ink)
                            Text(next.worldUnlockTitle)
                                .font(Parla.ui(13))
                                .foregroundStyle(Parla.muted)
                        }
                        Spacer()
                        Text("\(Money.label(pay(for: next)))+")
                            .font(Parla.uiBold(14))
                            .foregroundStyle(Parla.accent)
                    }
                    .padding(.vertical, 8)
                }
            }
            .padding(16)
            .background(Parla.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Parla.line, lineWidth: 1))
        }
    }

    private func currentHero(_ chapter: StoryChapter) -> some View {
        let progress = settings.phraseProgress(for: chapter.topic)
        let cleans = settings.cleanAnswerProgress(for: chapter.topic)

        return Group {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .bottom) {
                    TutorMark(
                        name: settings.character.name,
                        active: true,
                        size: 64,
                        assetName: chapter.characterAsset,
                        stage: chapter.characterStage
                    )
                    Spacer()
                    Text("You are here")
                        .font(Parla.caption(12))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Parla.accent, in: Capsule())
                }

                Text(chapter.title)
                    .font(Parla.display(28))
                    .foregroundStyle(.white)

                Text(chapter.storyBeat)
                    .font(Parla.ui(15))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)

                if !chapter.personalStake.isEmpty {
                    Text(chapter.personalStake)
                        .font(Parla.ui(14))
                        .foregroundStyle(.white.opacity(0.7))
                        .italic()
                }

                ProgressMeter(
                    done: cleans.done,
                    total: cleans.total,
                    label: settings.phrasesReady(chapter.topic)
                        ? "Ready to talk with \(settings.character.name)"
                        : "\(progress.done) of \(progress.total) lines in this place"
                )

                Text("\(settings.chapterBeatLabel(for: chapter)) · pays \(Money.label(pay(for: chapter)))+")
                    .font(Parla.uiBold(14))
                    .foregroundStyle(Parla.canvas)
            }
            .padding(20)
            .padding(.top, 70)
            .frame(maxWidth: .infinity, minHeight: compact ? 220 : 280, alignment: .bottomLeading)
            .background {
                ZStack {
                    SceneBackdrop(sceneKey: chapter.sceneAsset)
                    LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .top, endPoint: .center)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .scaleEffect(celebratingID == chapter.id ? 1.02 : 1)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: celebratingID)
    }

    /// Silent rounds before the speaking drill. XP and stars only.
    private func warmupCard(_ topic: PathTopic) -> some View {
        Button {
            warmupTopic = topic
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(Parla.accent)
                    .frame(width: 36, height: 36)
                    .background(Parla.accentSoft)
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text("Warm up first")
                        .font(Parla.uiBold(16))
                        .foregroundStyle(Parla.ink)
                    Text("Quick silent rounds. Earn XP before you speak.")
                        .font(Parla.ui(13))
                        .foregroundStyle(Parla.muted)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Parla.faint)
            }
            .padding(16)
            .background(Parla.surface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Parla.line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var farRoadList: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("The long road is months of speaking, not a checklist to finish this week.")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)

            ForEach(CurriculumStage.allCases) { stage in
                let group = chapters.filter { $0.topic.stage == stage }
                if !group.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(stage.title)
                            .font(Parla.caption(12))
                            .foregroundStyle(Parla.accent)
                            .padding(.top, 2)

                        ForEach(group) { chapter in
                            let locked = settings.chapterLocked(chapter)
                            let passed = settings.passedScenes.contains(chapter.topic.id)
                            let here = chapter.id == current?.id
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(passed ? Parla.success : (here ? Parla.accent : Parla.track))
                                    .frame(width: 8, height: 8)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(chapter.title)
                                        .font(Parla.ui(15))
                                        .foregroundStyle(locked ? Parla.faint : Parla.ink)
                                    Text(chapter.topic.unit.title)
                                        .font(Parla.caption(11))
                                        .foregroundStyle(Parla.faint)
                                }
                                Spacer()
                                Text(passed ? "Lived" : (here ? "Here" : "Later"))
                                    .font(Parla.caption(12))
                                    .foregroundStyle(Parla.muted)
                            }
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(Parla.canvas)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var journeyComplete: some View {
        ZStack(alignment: .bottomLeading) {
            SceneBackdrop(sceneKey: "scene_sunset")
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            VStack(alignment: .leading, spacing: 8) {
                Text("This arc is complete")
                    .font(Parla.display(26))
                    .foregroundStyle(.white)
                Text("Keep speaking with \(settings.character.name) in Talk, from the menu. Fluency keeps growing past any map.")
                    .font(Parla.ui(15))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(18)
            .photoCard(cornerRadius: 18)
            .padding(16)
        }
    }
}
