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
            VStack(alignment: .leading, spacing: 18) {
                if let current, !settings.chapterLocked(current) {
                    currentHero(current)
                    Button("Warm up") { warmupTopic = current.topic }
                        .buttonStyle(PrimaryButton())
                        .accessibilityHint("A quiet warm-up with no talking")
                    Button("Too easy? Test out") {
                        testOutFrom = SpeakPath.topics(for: settings.language).firstIndex { $0.id == current.topic.id } ?? 0
                    }
                    .font(Parla.caption(15))
                    .foregroundStyle(Parla.muted)
                    .buttonStyle(QuietButton())
                    .accessibilityHint("Prove you know these lines to skip ahead")
                    comingUp(after: current)
                } else if chapters.allSatisfy({ settings.passedScenes.contains($0.topic.id) }) {
                    journeyComplete
                }

                DisclosureGroup(isExpanded: $showFarRoad) {
                    farRoadList
                        .padding(.top, 8)
                } label: {
                    Text(showFarRoad ? "Hide the whole story" : "See the whole story")
                        .font(Parla.caption(15))
                        .foregroundStyle(Parla.muted)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .tint(Parla.muted)
            }
            .padding(.horizontal, Parla.gutter)
            .padding(.vertical, 12)
            .padding(.bottom, 24)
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

    private func pay(for chapter: StoryChapter) -> Int {
        let index = SpeakPath.topics(for: settings.language).firstIndex { $0.id == chapter.topic.id } ?? 0
        return RewardCalculator.basePay(chapterIndex: index)
    }

    /// The next few places, with what each one pays, so there's always something ahead.
    @ViewBuilder
    private func comingUp(after chapter: StoryChapter) -> some View {
        let upcoming = Array(chapters.drop { $0.id != chapter.id }.dropFirst().prefix(3))
        if !upcoming.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Next places")
                    .font(Parla.display(22))
                    .foregroundStyle(Parla.ink)
                ForEach(Array(upcoming.enumerated()), id: \.element.id) { index, next in
                    placeRow(next, step: index + 1)
                }
            }
        }
    }

    private func placeRow(_ chapter: StoryChapter, step: Int) -> some View {
        HStack(spacing: 12) {
            Text("\(step)")
                .font(Parla.uiBold(14))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Parla.accent, in: Circle())
            Image(Locations.resolve(chapter.sceneAsset))
                .resizable()
                .scaledToFill()
                .frame(width: 64, height: 64)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(chapter.title)
                    .font(Parla.caption(16))
                    .foregroundStyle(Parla.ink)
                    .lineLimit(1)
                Text("\(Money.label(pay(for: chapter)))+")
                    .font(Parla.ui(13))
                    .foregroundStyle(Parla.muted)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens after the conversations before it")
    }

    private func currentHero(_ chapter: StoryChapter) -> some View {
        let progress = settings.phraseProgress(for: chapter.topic)
        let cleans = settings.cleanAnswerProgress(for: chapter.topic)

        return VStack(alignment: .leading, spacing: 18) {
            SceneBackdrop(sceneKey: chapter.sceneAsset, washed: false)
                .frame(height: compact ? 150 : 168)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .bottomLeading) {
                    TutorMark(
                        name: settings.character.name,
                        size: 48,
                        assetName: chapter.characterAsset,
                        stage: chapter.characterStage
                    )
                    .padding(12)
                    .accessibilityHidden(true)
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            HStack(alignment: .firstTextBaseline) {
                Text(chapter.title)
                    .font(Parla.display(26))
                    .foregroundStyle(Parla.ink)
                Spacer(minLength: 8)
                Text("\(Money.label(pay(for: chapter)))+")
                    .font(Parla.uiBold(15))
                    .foregroundStyle(Parla.success)
            }
            ProgressMeter(
                done: cleans.done,
                total: cleans.total,
                label: settings.phrasesReady(chapter.topic)
                    ? "Ready to talk with \(settings.character.name)"
                    : "\(progress.done) of \(progress.total) lines"
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
                                        .foregroundStyle(Parla.ink)
                                        .opacity(locked ? 0.72 : 1)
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
