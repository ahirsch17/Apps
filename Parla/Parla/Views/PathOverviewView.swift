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

                if let current, !settings.chapterLocked(current) {
                    currentHero(current)
                    HStack(spacing: 12) {
                        shortcut("Warm up", "No talking yet", symbol: "bolt.fill", tint: Parla.turn) { warmupTopic = current.topic }
                        shortcut("Test out", "Too easy? Skip ahead", symbol: "forward.fill", tint: Parla.accent) {
                            testOutFrom = SpeakPath.topics(for: settings.language).firstIndex { $0.id == current.topic.id } ?? 0
                        }
                    }
                    comingUp(after: current)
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
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .tint(Parla.muted)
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
                .font(Parla.display(30))
                .foregroundStyle(Parla.ink)
            HStack(spacing: 14) {
                Label(settings.relationshipLabel, systemImage: "heart.fill")
                    .foregroundStyle(Parla.accent)
                Label(settings.streakLabel, systemImage: settings.practicedToday ? "flame.fill" : "flame")
                    .foregroundStyle(settings.practicedToday ? Parla.turn : Parla.muted)
            }
            .font(Parla.caption(13))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
    }

    /// Two ways in besides starting: a silent warm-up, or proving you already know it.
    private func shortcut(_ title: String, _ detail: String, symbol: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(tint, in: Circle())
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(Parla.uiBold(17)).foregroundStyle(Parla.ink)
                    Text(detail).font(Parla.ui(14)).foregroundStyle(Parla.muted)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Parla.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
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
        let upcoming = chapters.drop { $0.id != chapter.id }.dropFirst().prefix(8)
        if !upcoming.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Coming up")
                    .font(Parla.display(20))
                    .foregroundStyle(Parla.ink)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(upcoming)) { next in placeCard(next) }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.horizontal, -20)
            }
        }
    }

    private func placeCard(_ chapter: StoryChapter) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(chapter.title)
                .font(Parla.uiBold(16))
                .lineLimit(2)
            Text("\(Money.label(pay(for: chapter)))+")
                .font(Parla.uiBold(14))
                .opacity(0.85)
        }
        .foregroundStyle(.white)
        .padding(12)
        .frame(width: 150, height: 190, alignment: .bottomLeading)
        .background {
            ZStack {
                Image(Locations.resolve(chapter.sceneAsset))
                    .resizable()
                    .scaledToFill()
                    .frame(width: 150, height: 190)
                LinearGradient(colors: [.clear, .black.opacity(0.78)], startPoint: .center, endPoint: .bottom)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens after the conversations before it")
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
                    Text("Earns \(Money.label(pay(for: chapter)))+")
                        .font(Parla.caption(13))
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

                ProgressMeter(
                    done: cleans.done,
                    total: cleans.total,
                    label: settings.phrasesReady(chapter.topic)
                        ? "Ready to talk with \(settings.character.name)"
                        : "\(progress.done) of \(progress.total) lines"
                )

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
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .scaleEffect(celebratingID == chapter.id ? 1.02 : 1)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: celebratingID)
    }

    private var farRoadList: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(CurriculumStage.allCases) { stage in
                let group = chapters.filter { $0.topic.stage == stage }
                if !group.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(stage.title)
                            .font(Parla.caption(13))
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
                                        .font(Parla.caption(13))
                                        .foregroundStyle(Parla.faint)
                                }
                                Spacer()
                                Text(passed ? "Lived" : (here ? "Here" : "Later"))
                                    .font(Parla.caption(13))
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
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            VStack(alignment: .leading, spacing: 8) {
                Text("This arc is complete")
                    .font(Parla.display(26))
                    .foregroundStyle(.white)
                Text("Keep speaking with \(settings.character.name) in Talk, from the menu. Fluency keeps growing past any map.")
                    .font(Parla.ui(15))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(18)
            .photoCard(cornerRadius: 14)
            .padding(16)
        }
    }
}
