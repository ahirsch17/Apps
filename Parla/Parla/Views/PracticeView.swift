import Speech
import SwiftUI
import UIKit

/// Focused speaking session, scene + character first, syllabus nowhere in sight.
struct PracticeHomeView: View {
    @EnvironmentObject private var settings: SettingsStore
    @Environment(\.speakCovered) private var covered
    #if DEBUG
    /// Opens one lesson directly, for checking it on screen.
    @State private var heldTopicID: String? = ProcessInfo.processInfo.environment["PARLA_TOPIC"]
    #else
    @State private var heldTopicID: String?
    #endif
    /// Bumps after each finished review, so the next session always starts fresh.
    @State private var sessionRun = 0
    /// A decision for a passed chapter that was never answered, for example when the app closed during the review.
    @State private var missedDecision: StoryDecision?
    /// Called once a conversation's review is done.
    var onTalkDone: (() -> Void)?

    private var topic: PathTopic? {
        if let heldTopicID, let pinned = SpeakPath.topic(heldTopicID, language: settings.language) { return pinned }
        return settings.currentTopic ?? settings.reviewTopic
    }

    var body: some View {
        NavigationStack {
            Group {
                if let topic, let frames = introFrames(for: topic) {
                    StoryFramePlayer(frames: frames) {
                        if let chapter = StoryPath.chapter(containing: topic, language: settings.language) {
                            withAnimation { settings.markIntroSeen(chapter.id) }
                        }
                    }
                    .id("intro-" + topic.id)
                } else if let topic {
                    PracticeSessionView(
                        topic: topic,
                        onHoldReview: { heldTopicID = topic.id },
                        onFinishedReview: {
                            heldTopicID = nil
                            sessionRun += 1
                            onTalkDone?()
                        }
                    )
                    .id("\(topic.id)-\(settings.language.rawValue)-\(sessionRun)")
                } else {
                    pathComplete
                }
            }
            .onChange(of: settings.language) { _, _ in heldTopicID = nil }
            .environment(\.speakCovered, covered || missedDecision != nil)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .toolbar(.hidden, for: .navigationBar)
            .overlay {
                if let missedDecision {
                    DecisionOverlay(decision: missedDecision) {
                        withAnimation { self.missedDecision = nil }
                        findMissedDecision()
                    }
                    // A second waiting choice must start fresh, or it shows the last one's outcome and Continue does nothing.
                    .id(missedDecision.id)
                    .transition(.opacity)
                }
            }
            .onAppear { findMissedDecision() }
            .onChange(of: heldTopicID) { _, _ in findMissedDecision() }
        }
    }

    /// Never during a review: the session offers that chapter's decision itself.
    private func findMissedDecision() {
        guard heldTopicID == nil, missedDecision == nil else { return }
        missedDecision = StoryPath.chapters(for: settings.language).lazy.compactMap { chapter -> StoryDecision? in
            guard settings.passedScenes.contains(chapter.topic.id),
                  let decision = LifeCatalog.decision(after: chapter),
                  settings.life.decisions[decision.id] == nil
            else { return nil }
            return decision
        }.first
    }

    /// A short opening, shown once, before the first scene of a chapter the player hasn't started.
    private func introFrames(for topic: PathTopic) -> [StoryFrame]? {
        guard let chapter = StoryPath.chapter(containing: topic, language: settings.language),
              chapter.isFullStory,
              !settings.seenIntros.contains(chapter.id),
              !settings.passedScenes.contains(topic.id),
              heldTopicID == nil
        else { return nil }
        let frames = FrameScripts.intro(
            for: chapter,
            player: settings.playerLook,
            guideName: settings.character.name,
            language: settings.language
        )
        return frames.isEmpty ? nil : frames
    }

    private var pathComplete: some View {
        ZStack(alignment: .bottomLeading) {
            SceneBackdrop(sceneKey: "scene_sunset")
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 14) {
                StageChip(text: "Journey complete", tone: .success)
                Text("Off the map")
                    .font(Parla.display(32))
                    .foregroundStyle(.white)
                Text(settings.canUseAI
                     ? "Every chapter in \(settings.language.displayName) is done. Open Talk from the menu when you want \(settings.character.name) to talk freely."
                     : "Every chapter in \(settings.language.displayName) is done. Review old conversations, start a new language from the menu, or set up optional AI conversations in Settings.")
                    .font(Parla.ui(16))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineSpacing(3)
            }
            .padding(24)
            .photoCard()
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }
}

/// One session per topic: study → flashcards → scene → (early stages) lock-in → review.
/// Lock-in makes you say the scene lines once more so they don't vanish after one chat.
private struct PracticeSessionView: View {
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var phrasebook: PhrasebookStore
    @Environment(\.speakCovered) private var speakCovered
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let topic: PathTopic
    var onHoldReview: () -> Void
    var onFinishedReview: () -> Void

    init(topic: PathTopic, onHoldReview: @escaping () -> Void, onFinishedReview: @escaping () -> Void) {
        self.topic = topic
        self.onHoldReview = onHoldReview
        self.onFinishedReview = onFinishedReview
        // The dinner has nothing new to study. It starts at the table.
        _phase = State(initialValue: FamilyTopics.isDinner(topic) ? .bridge : .study)
    }

    private var isDinner: Bool { FamilyTopics.isDinner(topic) }

    @StateObject private var speech = SpeechRecognitionService()
    @StateObject private var tts = SpeechSynthesisService()
    @StateObject private var scenes = SceneDirector()

    private enum Phase: Equatable { case study, cards, bridge, scene, lockIn, review }

    /// Each flashcard is said right in two passes. The second pass is shuffled.
    private var passesPerCard: Int { 2 }
    /// Scripts far from English: hear the line before every first-pass card.
    private var hearBeforeSay: Bool {
        [.tagalog, .korean, .hindi, .mandarin, .russian].contains(lang)
    }
    /// After several failed corrective tries, you can count the card so a session never stalls forever.
    private static let missesBeforeCount = 3
    @State private var lockTries = 0
    @State private var retries: Set<Int> = []

    @State private var phase: Phase
    @State private var pass = 1
    @State private var queue: [Int] = []
    @State private var passesDone: [Int: Int] = [:]
    /// Misses per card in this pass. A missed card comes back later, so the count has to outlive one showing.
    @State private var cardMisses: [Int: Int] = [:]
    /// After a miss: hear the line, then say it right before the next card.
    @State private var correcting = false
    /// The study list shows one line at a time, so the screen is not a wall of text.
    @State private var studyIndex = 0
    @State private var studyBreakdown = false
    /// Any scene line that needed a second try. The first-try bonus is only for a clean scene.
    @State private var sceneSlipped = false
    @State private var slippedBeats: Set<String> = []
    @State private var blanks = 0
    @State private var showCloudSetup = false
    @State private var answerShown = false
    /// Type-to-answer when the mic is off, denied, or the learner prefers keyboard.
    @State private var showTypeField = false
    @State private var typedAnswer = ""
    /// The pause after a card or line is settled. The next one stays hidden and the mic stays shut until its turn.
    @State private var settling = false
    /// Post-scene lines to say once more (survive / early chapters).
    @State private var lockQueue: [(line: String, english: String, gloss: String)] = []
    @State private var lockDone = 0

    /// The scene's own lines, then a couple of lines from earlier chapters so older material keeps coming back.
    @State private var sceneBeats: [PathBeat] = []
    @State private var recallSources: [String: PathTopic] = [:]
    /// A chapter already passed: a repeat, which earns less.
    @State private var isReplay = false
    /// False when too few lines landed. The scene isn't passed or paid, and can be run again.
    @State private var scenePassed = true
    @State private var beatQueue: [Int] = []
    @State private var beatIndex = 0
    @State private var sceneTries = 0
    @State private var turns: [SpokenTurn] = []
    /// Listening practice: what they say stays hidden until you ask to see it.
    @State private var wordsShown = false
    /// How often you've asked them to say this one again.
    @State private var repeatsAsked = 0

    @State private var listening = false
    @State private var attempt = ""
    @State private var feedback: String?
    @State private var listenError: String?
    @State private var loop = 0
    @State private var started = false
    /// Last credited flashcard, kept on screen during the settle so “Got it” isn’t a floating orphan.
    @State private var cardSuccess: (english: String, line: String, gloss: String)?
    /// Situation card before dialogue — one quiet beat so you can register what's happening.
    @State private var beatMoment: String?

    @State private var stageSpeaker: ConversationStage.Speaker = .guide
    @State private var stageText = ""
    @State private var stageTranslation: String?

    /// A short beat where both characters react to an answer.
    private enum Reaction { case good, miss }
    @State private var reaction: Reaction?

    @State private var reward: SceneReward?
    @State private var showUnlock = false
    @State private var pendingDecision: StoryDecision?
    @State private var modelSummary: String?
    @State private var reviewing = false
    @State private var reviewError: String?

    // MARK: Data

    private var lang: Language { settings.language }

    private var chapter: StoryChapter {
        StoryPath.chapter(containing: topic, language: settings.language)
            ?? StoryChapter(
                id: topic.id,
                title: topic.title,
                storyBeat: topic.tense,
                personalStake: "",
                worldUnlockTitle: topic.tense,
                characterStage: settings.relationshipStage,
                sceneAsset: "scene_cafe",
                characterAsset: settings.character.assetName(for: settings.relationshipStage),
                topic: topic,
                keywordScenes: [],
                isFullStory: false
            )
    }

    /// The line to say, with first-person words in the player's own gender.
    private func target(_ index: Int) -> String {
        SpeechGrade.forSpeaker(topic.phrases[index].line, language: lang)
    }

    /// Hearing text without the blank marks, for TTS and for grading hints.
    private func spoken(_ text: String) -> String {
        text.replacingOccurrences(of: "…", with: "")
    }

    private var sceneBeat: PathBeat? {
        sceneBeats.indices.contains(beatIndex) ? sceneBeats[beatIndex] : nil
    }

    /// The line to say back to the guide, with its English under it.
    private var replyLine: String {
        guard let beat = sceneBeat else { return "" }
        return SpeechGrade.forSpeaker(beat.coach, language: lang)
    }

    /// English for the reply. Coaches can offer two answers ("X, or Y") or open with a yes or no, so each part is matched on its words.
    private var replyEnglishOptions: [String] {
        guard let beat = sceneBeat else { return [] }
        return topic.replyEnglish(for: beat, language: lang)
    }

    /// One English prompt on screen. Extra accepted answers stay off-screen until they miss.
    private var replyEnglish: String { replyEnglishOptions.first ?? "" }

    private var replyEnglishAlt: String? {
        let opts = replyEnglishOptions
        guard opts.count > 1 else { return nil }
        return opts.dropFirst().joined(separator: ", or ")
    }

    private var cardsTotal: Int { max(topic.phrases.count * passesPerCard, 1) }
    private var cardsDone: Int { passesDone.values.reduce(0, +) }

    private var progress: (done: Int, total: Int) {
        switch phase {
        case .study: return (studyIndex + 1, max(topic.phrases.count, 1))
        case .cards: return (cardsDone, cardsTotal)
        case .bridge: return isDinner ? (0, FamilyTopics.dinnerLength) : (cardsTotal, cardsTotal)
        case .scene: return (turns.count, max(sceneBeats.count, 1))
        case .lockIn: return (lockDone, max(lockQueue.count + lockDone, 1))
        case .review: return (max(sceneBeats.count, 1), max(sceneBeats.count, 1))
        }
    }

    private var stageWhisper: String {
        switch phase {
        case .study: return isReplay ? "Review" : "Study"
        case .cards:
            return "Practice \(pass)/\(passesPerCard)"
        case .bridge: return "Ready"
        case .scene:
            if beatMoment != nil { return "Look" }
            return listening ? "Your turn" : "Listen"
        case .lockIn: return "Repeat"
        case .review: return scenePassed ? "Done" : "Try again"
        }
    }

    // MARK: Stage

    /// Who has the floor: the learner while it's their turn, or the guide while a line plays.
    private var stageActive: ConversationStage.Speaker? {
        if listening { return .you }
        return tts.isSpeaking ? .guide : nil
    }

    private var stageAskSpeaker: String {
        if let beat = sceneBeat, !beat.askSpeaker.isEmpty { return beat.askSpeaker }
        return settings.character.name
    }

    private var stageGuideSpec: CharacterSpec {
        if let beat = sceneBeat, !beat.askCast.isEmpty {
            return Cast.person(beat.askCast)
        }
        return Cast.guide(for: lang, stage: chapter.characterStage)
    }

    /// English under her bubble / your cue — pulled back by stage, restored after a miss.
    private var showAskEnglish: Bool {
        if sceneTries >= 1 { return true }
        if isDinner { return wordsShown }
        switch topic.stage.sceneScaffold {
        case .full: return true
        case .hearFirst, .independent: return false
        }
    }

    private var showReplyEnglish: Bool {
        if sceneTries >= 1 { return true }
        if isDinner { return false }
        switch topic.stage.sceneScaffold {
        case .full, .hearFirst: return true
        case .independent: return false
        }
    }

    /// Nobody has subtitles in real life, so the dinner, replays and later stages are by ear first.
    private var listensFirst: Bool { isDinner || isReplay || topic.stage >= .community }

    private var hidesAsk: Bool {
        phase == .scene && listensFirst && !wordsShown && sceneTries == 0
    }

    /// Only the guide speaks over the scene. The learner's prompt and words live in the panel below.
    private var stageLine: ConversationStage.Line? {
        guard phase == .scene, beatMoment == nil, let beat = sceneBeat else { return nil }
        let asked = stageText.isEmpty ? SpeechGrade.forSpeaker(beat.ask, language: lang) : stageText
        return .init(
            speaker: .guide,
            label: stageAskSpeaker,
            text: asked,
            translation: showAskEnglish ? (stageTranslation ?? beat.askEnglish) : nil,
            onReveal: hidesAsk ? { withAnimation { wordsShown = true } } : nil,
            language: lang
        )
    }

    /// Sofía has happy / laugh / thinking / surprised / sad — use them so beats feel like moments, not one face.
    private var beatGuideExpression: Expression {
        guard let beat = sceneBeat else { return .happy }
        if FamilyTopics.isFamily(topic) { return beat.ask.contains("!") || beat.ask.contains("！") ? .laugh : .happy }
        if !beat.askCast.isEmpty { return .surprised }
        let ctx = beat.storyContext.lowercased()
        if ctx.contains("smile") || ctx.contains("figured") { return .laugh }
        if ctx.contains("fast") || ctx.contains("mile a minute") || beat.ask.contains("!") { return .laugh }
        if ctx.contains("board") || ctx.contains("special") || ctx.contains("pastry") { return .thinking }
        if ctx.contains("notepad") || ctx.contains("waiting") { return .happy }
        if beat.ask.contains("¿") { return .happy }
        return .happy
    }

    private var guideSide: ConversationStage.Side {
        let spec = stageGuideSpec
        switch reaction {
        case .good: return .init(spec: spec, pose: .wave, expression: .laugh)
        case .miss: return .init(spec: spec, pose: .shrug, expression: .thinking)
        case nil:
            return .init(spec: spec, pose: .stand, expression: beatGuideExpression)
        }
    }

    private var youSide: ConversationStage.Side {
        switch reaction {
        case .good: return .init(spec: settings.playerLook, pose: .cheer, expression: .laugh)
        case .miss: return .init(spec: settings.playerLook, pose: .think, expression: .nervous)
        case nil: break
        }
        return .init(spec: settings.playerLook, pose: .stand, expression: .happy)
    }

    /// Keep crop steady through a turn — resizing on listen made the prompt jump.
    private var stageCloseUp: Bool {
        phase == .scene
    }

    // MARK: Body

    var body: some View {
        ZStack {
            SceneBackdrop(sceneKey: scenes.baseScene, overlayKey: scenes.activeOverlay, washed: false)
                .ignoresSafeArea()
            LinearGradient(colors: [Color.black.opacity(0.28), .clear], startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                topChrome
                if phase == .study {
                    studyPanel
                } else if phase == .review {
                    reviewPanel
                } else {
                    ConversationStage(
                        guide: guideSide,
                        you: youSide,
                        active: stageActive,
                        line: stageLine,
                        closeUp: stageCloseUp
                    )
                    .frame(minHeight: 120)
                    BottomPanel {
                        ViewThatFits(in: .vertical) {
                            contentPanel
                            ScrollView { contentPanel }
                                .scrollIndicators(.hidden)
                                .frame(maxHeight: 300)
                        }
                        // The mic has nothing to hear until the scene is started.
                        if phase != .bridge && beatMoment == nil { statusStrip }
                    }
                    .layoutPriority(1)
                }
            }

            if showUnlock {
                unlockOverlay
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }

            if let decision = pendingDecision {
                DecisionOverlay(decision: decision) {
                    withAnimation { pendingDecision = nil }
                    onFinishedReview()
                }
                .transition(.opacity)
            }
        }
        .task {
            isReplay = settings.passedScenes.contains(topic.id)
            scenes.configure(chapter: chapter)
            #if DEBUG
            debugPhase()
            #endif
        }
        .sheet(isPresented: $showCloudSetup) {
            CloudSpeechSetupSheet(
                language: settings.language,
                onReady: {
                    showCloudSetup = false
                    if isDinner { sitDown() } else { startCards() }
                },
                onCancel: { showCloudSetup = false }
            )
            .environmentObject(settings)
        }
        .onChange(of: speakCovered) { _, covered in
            if covered { halt() }
        }
        .onChange(of: speech.transcript) { _, text in
            guard listening, !settling, beatMoment == nil else { return }
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return }
            attempt = trimmed
            scenes.observe(transcript: trimmed)
            // Don't wait on a long silence once the line already grades as a hit.
            if earlyMatch(trimmed) {
                speech.commitNow()
            }
        }
        .onDisappear {
            halt()
            speech.onUtteranceComplete = nil
            speech.onListenFailed = nil
            settings.flushProgress()
        }
    }

    private var topChrome: some View {
        HStack(spacing: 12) {
            ProgressMeter(done: progress.done, total: progress.total, onArt: true)
                .accessibilityLabel("\(chapter.title), \(stageWhisper), \(progress.done) of \(progress.total)")
            if hasLessonMenu {
                Menu { lessonMenu } label: { RoundIcon(symbol: "ellipsis") }
                    .accessibilityLabel("More options")
                    .disabled(settling)
            }
            Color.clear.frame(width: 44, height: 44) // the home button sits here
        }
        .padding(.leading, Parla.gutter)
        .padding(.trailing, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var hasLessonMenu: Bool {
        switch phase {
        case .study: return true
        case .cards: return queue.first != nil && cardSuccess == nil
        case .scene: return beatMoment == nil
        case .lockIn: return lockQueue.first != nil
        case .bridge, .review: return false
        }
    }

    /// The less-used ways through a lesson, kept behind one button.
    @ViewBuilder private var lessonMenu: some View {
        switch phase {
        case .study:
            if studyIndex > 0 {
                Button("Previous line", systemImage: "chevron.left") { showStudy(studyIndex - 1) }
            }
            if !(isReplay || studyIndex >= topic.phrases.count - 1) {
                Button("Practice now", systemImage: "mic", action: beginPractice)
            }
            Button("Skip to scene", systemImage: "forward") { skipToScene() }
        case .cards:
            if let idx = queue.first {
                if correcting, !topic.phrases[idx].gloss.isEmpty, !studyBreakdown, !hearBeforeSay {
                    Button("Break it down", systemImage: "text.magnifyingglass") {
                        withAnimation(.easeOut(duration: 0.2)) { studyBreakdown = true }
                    }
                }
                Button("Skip to scene", systemImage: "forward") { skipToScene() }
            }
        case .scene:
            Button("Say it slower", systemImage: "tortoise") { sayAgain(slow: true) }
        case .lockIn:
            if let item = lockQueue.first {
                Button("Hear it", systemImage: "speaker.wave.2") { speakOnly(item.line) }
            }
        case .bridge, .review:
            EmptyView()
        }
    }

    // MARK: Study

    private var studyPanel: some View {
        let count = topic.phrases.count
        let last = studyIndex >= count - 1
        return VStack(spacing: 0) {
            studyGuide
            BottomPanel {
                studyCard(studyIndex)
                    .id(studyIndex)
                    .transition(.opacity)
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 24).onEnded { drag in
                            if drag.translation.width < -50 { showStudy(studyIndex + 1) }
                            if drag.translation.width > 50 { showStudy(studyIndex - 1) }
                        }
                    )

                if isReplay || last {
                    Button("Start practicing", action: beginPractice)
                        .buttonStyle(PrimaryButton())
                } else {
                    Button("Next line") { showStudy(studyIndex + 1) }
                        .buttonStyle(PrimaryButton())
                }
            }
            .layoutPriority(1)
        }
        .onAppear {
            tts.warm(topic.phrases.indices.map { spoken(target($0)) }, language: lang,
                     pace: settings.relationshipStage, listeningSpeed: topic.stage.listeningSpeed)
            studyIndex = min(studyIndex, max(count - 1, 0))
            Task {
                try? await Task.sleep(for: .milliseconds(500))
                if phase == .study, !tts.isSpeaking { speakOnly(target(studyIndex)) }
            }
        }
    }

    private func beginPractice() {
        if settings.language.needsCloudSpeech && !CloudSpeech.isReady {
            showCloudSetup = true
        } else {
            startCards()
        }
    }

    /// The guide stands in the scene and says each line, so studying is not just reading cards.
    private var studyGuide: some View {
        GeometryReader { geo in
            let h = max(geo.size.height * 1.7, 240)
            TalkingCharacter(spec: stageGuideSpec, expression: .happy, speaking: tts.isSpeaking)
                .frame(width: h * 0.46, height: h)
                .position(x: geo.size.width / 2, y: h / 2 + 8)
        }
        .frame(minHeight: 140)
        .clipped()
        .accessibilityHidden(true)
    }

    private func showStudy(_ index: Int) {
        guard topic.phrases.indices.contains(index), index != studyIndex else { return }
        studyBreakdown = false
        withAnimation(.easeOut(duration: 0.2)) { studyIndex = index }
        speakOnly(target(index))
    }

    /// Part-by-part meanings under a line — critical when nothing looks like English.
    @ViewBuilder
    private func glossStrip(_ gloss: String) -> some View {
        let parts = PathPhrase(id: "_", english: "", line: "", mustHear: [], gloss: gloss).glossParts
        if !parts.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(part.part)
                            .font(Parla.phrase(part.part, 16))
                            .foregroundStyle(Parla.accentDeep)
                        Text(part.meaning)
                            .font(Parla.body(part.meaning, 15))
                            .foregroundStyle(Parla.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.leading, 14)
            .overlay(alignment: .leading) { Capsule().fill(Parla.accent.opacity(0.35)).frame(width: 2) }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(parts.map { "\($0.part), \($0.meaning)" }.joined(separator: ". "))
        }
    }

    private func studyCard(_ index: Int) -> some View {
        let phrase = topic.phrases[index]
        let line = target(index)
        let hasBreakdown = !phrase.gloss.isEmpty || !phrase.tip.isEmpty
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                LineText(line, size: 34)
                    .foregroundStyle(Parla.ink)
                ReadingText(line: line, language: lang, onPhoto: false)
                Text(phrase.english)
                    .font(Parla.ui(17))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if hasBreakdown, studyBreakdown {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        if !phrase.gloss.isEmpty { glossStrip(phrase.gloss) }
                        if !phrase.tip.isEmpty {
                            Text(phrase.tip)
                                .font(Parla.body(phrase.tip, 15))
                                .foregroundStyle(Parla.ink.opacity(0.8))
                                .lineSpacing(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 180)
                .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 24) {
                Button { speakOnly(line) } label: {
                    Label("Hear it", systemImage: "speaker.wave.2")
                }
                .buttonStyle(ChipButton())
                .accessibilityLabel("Hear the line")
                if hasBreakdown {
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { studyBreakdown.toggle() }
                    } label: {
                        Label(studyBreakdown ? "Hide breakdown" : "Break it down", systemImage: studyBreakdown ? "chevron.up" : "text.alignleft")
                    }
                    .buttonStyle(ChipButton())
                }
            }
            .padding(.vertical, -10)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Panels

    private var contentPanel: some View {
        Group {
            switch phase {
            case .study: EmptyView()
            case .cards: cardPanel
            case .bridge: bridgePanel
            case .scene: scenePanel
            case .lockIn: lockInPanel
            case .review: EmptyView()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func panelCaption(_ text: String) -> some View {
        Text(text)
            .font(Parla.caption(14))
            .foregroundStyle(Parla.muted)
    }

    private func answerBlock(_ line: String, tint: Color = Parla.accentDeep, size: CGFloat = 26) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            LineText(line, size: size)
                .foregroundStyle(tint)
            ReadingText(line: line, language: lang, onPhoto: false)
        }
    }

    private var cardPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let success = cardSuccess {
                Label("Got it", systemImage: "checkmark.circle.fill")
                    .font(Parla.uiBold(15))
                    .foregroundStyle(Parla.success)
                answerBlock(success.line, tint: Parla.ink, size: 30)
                Text(success.english)
                    .font(Parla.ui(16))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else if let idx = queue.first {
                VStack(alignment: .leading, spacing: 8) {
                    panelCaption(correcting ? "Now say it" : "Say it in \(lang.displayName)")
                    Text(topic.phrases[idx].english)
                        .font(correcting ? Parla.ui(16) : Parla.display(30))
                        .foregroundStyle(correcting ? Parla.muted : Parla.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if answerShown || correcting {
                    answerBlock(target(idx), size: 28)
                    if !topic.phrases[idx].gloss.isEmpty {
                        if studyBreakdown || hearBeforeSay {
                            glossStrip(topic.phrases[idx].gloss)
                        }
                    }
                }
                if let feedback, !Self.goodFeedback.contains(feedback) {
                    Text(feedback)
                        .font(Parla.body(feedback, 15))
                        .foregroundStyle(Parla.turn)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack(spacing: 24) {
                    if correcting {
                        pill("Hear it again", system: "speaker.wave.2") { speakOnly(target(idx)) }
                        if (cardMisses[idx] ?? 0) >= Self.missesBeforeCount {
                            pill("Move on", system: "arrow.right") { countCard() }
                        }
                    } else if !answerShown {
                        pill("Hear it", system: "speaker.wave.2") { speakOnly(target(idx)) }
                        pill("Show answer", system: "eye") {
                            beginCorrection(index: idx, heard: "", revealedOnly: true)
                        }
                    }
                }
                .padding(.vertical, -8)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: cardSuccess?.line)
    }

    private var lockInPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let item = lockQueue.first {
                panelCaption("Repeat after me")
                answerBlock(item.line, tint: Parla.ink, size: 30)
                Text(item.english)
                    .font(Parla.ui(16))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if let feedback, !Self.goodFeedback.contains(feedback) {
                    Text(feedback)
                        .font(Parla.body(feedback, 15))
                        .foregroundStyle(Parla.turn)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var bridgePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isDinner { familyRow }
            Text(isDinner ? "Family dinner" : "Conversation time")
                .font(Parla.display(28))
                .foregroundStyle(Parla.ink)
            Text(bridgeBlurb)
                .font(Parla.ui(16))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button(isDinner ? "Sit down" : "Start conversation") { isDinner ? sitDown() : startScene() }
                .buttonStyle(PrimaryButton())
                .padding(.top, 4)
        }
    }

    /// Everyone who might talk to you tonight.
    private var familyRow: some View {
        HStack(spacing: -8) {
            ForEach(["pilar", "paco", "carmen", "mateo", "lucia", "dani"], id: \.self) { id in
                CharacterBust(spec: Cast.person(id), expression: .happy)
                    .frame(width: 54, height: 54)
                    .background(Color(red: 0.93, green: 0.84, blue: 0.70))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white, lineWidth: 2))
            }
        }
        .frame(height: 54)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// The dinner skips the flashcards, so it asks for the mic itself.
    private func sitDown() {
        if settings.language.needsCloudSpeech && !CloudSpeech.isReady {
            showCloudSetup = true
            return
        }
        guard !started else { startScene(); return }
        started = true
        Task {
            await speech.requestPermissions(for: settings.language)
            speech.prepare(for: settings.language)
            startScene()
        }
    }

    private var bridgeBlurb: String {
        if isDinner { return "\(FamilyTopics.dinnerLength) questions, by ear. Lost? Say so, and they’ll say it again." }
        switch topic.stage.sceneScaffold {
        case .full:
            return "Listen, then answer."
        case .hearFirst:
            return "Now without the translation. Listen and answer."
        case .independent:
            return "No English this time. Listen, then answer."
        }
    }

    private var scenePanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let moment = beatMoment {
                panelCaption("Now")
                Text(moment)
                    .font(Parla.display(24))
                    .foregroundStyle(Parla.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Continue") { beginBeatDialogue() }
                    .buttonStyle(PrimaryButton())
            } else {
                if let beat = sceneBeat, !beat.storyContext.isEmpty, beat.sceneOverlay.isEmpty, sceneTries == 0 {
                    Text(beat.storyContext)
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                        .lineLimit(2)
                }
                VStack(alignment: .leading, spacing: 8) {
                    panelCaption(scenePromptCaption)
                    Text(showReplyEnglish ? (replyEnglish.isEmpty ? "Answer" : replyEnglish) : sceneIndependentPrompt)
                        .font(Parla.display(28))
                        .foregroundStyle(Parla.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if let feedback {
                    feedbackLine(feedback)
                }

                if sceneTries >= 1, !replyLine.isEmpty, answerShown {
                    answerBlock(SpeechGrade.coachOptions(replyLine).first ?? replyLine)
                } else if sceneTries >= 1, !replyLine.isEmpty, let start = sceneHint {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Starts with: \(start)…")
                            .font(Parla.body(start, 15, strong: true))
                            .foregroundStyle(Parla.ink)
                        pill("Show answer", system: "eye") { answerShown = true }
                    }
                }

                // Held in place while she speaks, so the panel never jumps.
                pill("Hear again", system: "speaker.wave.2") { sayAgain(slow: false) }
                    .disabled(tts.isSpeaking || settling)
                    .opacity(tts.isSpeaking || settling ? 0.4 : 1)
                    .padding(.vertical, -8)
            }
        }
    }

    /// The opening of the reply, offered after a miss. Enough to find the line, not the whole of it.
    private var sceneHint: String? {
        let option = SpeechGrade.coachOptions(spoken(replyLine)).first ?? spoken(replyLine)
        let words = option.split(whereSeparator: \.isWhitespace).map(String.init)
        guard words.count >= 2 else { return nil }
        return words.prefix(words.count >= 5 ? 2 : 1).joined(separator: " ")
    }

    private var scenePromptCaption: String {
        if tts.isSpeaking && stageSpeaker == .guide {
            return showAskEnglish ? "Listen, then answer" : "Listen in \(lang.displayName)"
        }
        if showReplyEnglish {
            return "Say this in \(lang.displayName)"
        }
        return "Answer in \(lang.displayName)"
    }

    /// When English reply cues are off: situation-first, not a translation script.
    private var sceneIndependentPrompt: String {
        if let beat = sceneBeat, !beat.nudge.isEmpty { return beat.nudge }
        return isDinner ? "What do you say?" : "Answer."
    }

    private var reviewPanel: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(!scenePassed ? "Not yet." : isDinner ? "They loved you." : "Conversation complete")
                            .font(Parla.display(32))
                            .foregroundStyle(Parla.ink)
                        Text(!scenePassed
                             ? "\(turns.filter(\.ok).count) of \(turns.count) replies landed. Get half to move on."
                             : "\(turns.filter(\.ok).count) of \(turns.count) replies landed\(isDinner ? ", by ear" : "").")
                            .font(Parla.ui(16))
                            .foregroundStyle(Parla.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)

                    if scenePassed {
                        RoomScene(life: settings.life, look: settings.playerLook, showsTitle: false)
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }

                    if let reward {
                        RewardSummary(reward: reward)
                    } else if scenePassed {
                        Text("You've had this one before. Repeating it keeps your words sharp.")
                            .font(Parla.ui(15))
                            .foregroundStyle(Parla.muted)
                    }

                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 18) {
                            if reward != nil { HomeGoalNudge() }
                            detailsList
                        }
                        .padding(.top, 12)
                    } label: {
                        Text("What you said")
                            .font(Parla.caption(15))
                            .foregroundStyle(Parla.muted)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .tint(Parla.muted)
                }
                .padding(Parla.gutter)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 8) {
                if !scenePassed {
                    Button("Run the scene again") { startScene() }
                        .buttonStyle(PrimaryButton())
                }
                Button("Done") {
                    if scenePassed, let decision = LifeCatalog.decision(after: chapter), settings.life.decisions[decision.id] == nil {
                        withAnimation(.easeInOut(duration: 0.3)) { pendingDecision = decision }
                    } else {
                        onFinishedReview()
                    }
                }
                .buttonStyle(PrimaryButton(filled: scenePassed))
            }
            .padding(.horizontal, Parla.gutter)
            .padding(.vertical, 10)
        }
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32, style: .continuous)
                .fill(Parla.surface)
                .ignoresSafeArea(edges: .bottom)
        )
        .padding(.top, 20)
    }

    /// The turn-by-turn notes, kept out of the way until you want them.
    private var detailsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(turns) { turn in
                VStack(alignment: .leading, spacing: 4) {
                    Text(turn.ask)
                        .font(Parla.phrase(turn.ask, 17))
                        .foregroundStyle(Parla.ink)
                    Text(turn.heard.isEmpty ? "Heard nothing" : turn.heard)
                        .font(Parla.body(turn.heard, 15))
                        .foregroundStyle(Parla.muted)
                    Text(turn.ok ? "Landed" : "Line to say: \(turn.coach)")
                        .font(turn.ok ? Parla.caption(14) : Parla.body(turn.coach, 14))
                        .foregroundStyle(turn.ok ? Parla.success : Parla.turn)
                }
            }

            ForEach(DialogueReviewer.localNotes(topic: topic, turns: turns, language: lang)) { note in
                Text(note.why)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.muted)
            }

            if let modelSummary {
                Text(modelSummary)
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.ink)
            } else if settings.canUseAI && turns.contains(where: { !$0.ok }) {
                Button(reviewing ? "Thinking…" : "Get an AI tip") {
                    Task { await askModel() }
                }
                .buttonStyle(PrimaryButton(filled: false))
                .disabled(reviewing)
            }

            if let reviewError {
                Text(reviewError)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.danger)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var unlockOverlay: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 12) {
                TutorMark(
                    name: settings.character.name,
                    active: true,
                    size: 88,
                    assetName: chapter.characterAsset,
                    stage: chapter.characterStage
                )
                Text(reward.map { "+\(Money.label($0.total))" } ?? "Done")
                    .font(Parla.display(40))
                    .foregroundStyle(Parla.success)
                Text(isDinner ? "You held your own at dinner." : reward != nil ? "Something for your room." : "Nice work.")
                    .font(Parla.ui(16))
                    .foregroundStyle(Parla.muted)
            }
            .padding(32)
            .background(Parla.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
    }

    private var statusStrip: some View {
        VStack(alignment: .leading, spacing: 6) {
            if showTypeField || listenError != nil {
                HStack(spacing: 8) {
                    TextField("Type it in \(lang.displayName)", text: $typedAnswer)
                        .textInputAutocapitalization(.sentences)
                        .autocorrectionDisabled()
                        .font(Parla.ui(17))
                        .foregroundStyle(Parla.ink)
                        .submitLabel(.done)
                        .onSubmit { submitTypedAnswer() }
                        .disabled(phase == .review || phase == .bridge || settling)
                    Button { submitTypedAnswer() } label: {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(typedAnswer.isEmpty ? Parla.faint.opacity(0.45) : Parla.accent, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(typedAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || settling)
                    .accessibilityLabel("Check")
                }
                .padding(.leading, 22)
                .padding(.trailing, 6)
                .frame(minHeight: 56)
                .background(Parla.wash, in: Capsule())
                HStack(spacing: 10) {
                    if listenError != nil {
                        pill("Mic is off", system: "mic.slash") {
                            if speech.isAuthorized { retryListening() }
                            else if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                        }
                        .accessibilityHint(speech.isAuthorized ? "Tries the mic again" : "Opens Settings to turn it on")
                        Spacer(minLength: 0)
                        pill("Skip", system: "forward") { skipWithoutMic() }
                    } else {
                        pill("Use mic", system: "mic") {
                            showTypeField = false
                            typedAnswer = ""
                            listen()
                        }
                    }
                }
                .padding(.horizontal, 6)
                .padding(.bottom, -8)
            } else {
                if listening && !attempt.isEmpty {
                    Text("“\(attempt)”")
                        .font(Parla.body(attempt, 16))
                        .foregroundStyle(Parla.ink)
                        .lineLimit(2)
                        .truncationMode(.head)
                }
                HStack(spacing: 12) {
                    Button {
                        if listening, !attempt.isEmpty {
                            speech.commitUtterance()
                        } else if !listening && !tts.isSpeaking && phase != .review {
                            listen()
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: listening ? "waveform" : (tts.isSpeaking ? "speaker.wave.2" : "mic.fill"))
                                .font(.system(size: 17, weight: .medium))
                                .symbolEffect(.variableColor.iterative, isActive: listening && !reduceMotion)
                            Text(statusText)
                                .font(Parla.uiBold(17))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(tts.isSpeaking && !listening ? Parla.muted : .white)
                        .padding(.horizontal, 18)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(
                            listening ? Parla.turn : (tts.isSpeaking ? Parla.wash : Parla.accent),
                            in: Capsule()
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(phase == .review || phase == .bridge || settling || tts.isSpeaking || beatMoment != nil)

                    Button {
                        halt()
                        listening = false
                        showTypeField = true
                        typedAnswer = ""
                    } label: {
                        Image(systemName: "keyboard")
                            .font(.system(size: 17, weight: .regular))
                            .foregroundStyle(Parla.muted)
                            .frame(width: 56, height: 56)
                            .background(Parla.wash, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(settling)
                    .accessibilityLabel("Type instead")
                }
            }
        }
    }

    private func submitTypedAnswer() {
        let text = typedAnswer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        typedAnswer = ""
        showTypeField = false
        listenError = nil
        switch phase {
        case .cards: takeCard(text)
        case .scene: takeReply(text)
        case .lockIn: takeLock(text)
        default: break
        }
    }

    private var statusText: String {
        if listening { return attempt.isEmpty ? "Your turn, speak now" : "I'm done" }
        if tts.isSpeaking { return "\(phase == .scene ? stageAskSpeaker : settings.character.name) is speaking" }
        return "Tap to speak"
    }

    /// Lines that say you got it. They are green with a check. Corrections stay in the warm color.
    private static let goodFeedback: Set<String> = ["Got it.", "Yes. That's the line."]

    @ViewBuilder
    private func feedbackLine(_ text: String) -> some View {
        if Self.goodFeedback.contains(text) {
            Label(text, systemImage: "checkmark.circle.fill")
                .font(Parla.uiBold(16))
                .foregroundStyle(Parla.success)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Text(text)
                .font(Parla.body(text, 15))
                .foregroundStyle(Parla.turn)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func pill(_ title: String, system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: system)
        }
        .buttonStyle(ChipButton())
    }

    // MARK: Flow

    #if DEBUG
    /// Jumps to one lesson phase for screenshots.
    private func debugPhase() {
        guard let wanted = DebugLaunch.phase else { return }
        started = true
        switch wanted {
        case "cards":
            startCards()
        case "correction":
            startCards()
            if let age = topic.phrases.firstIndex(where: { $0.id.hasSuffix("-you-age") }) {
                queue.removeAll { $0 == age }
                queue.insert(age, at: 0)
                miss(age, heard: spoken(target(age)).split(separator: " ").prefix(2).joined(separator: " "))
            }
        case "scene":
            startScene()
            if beatMoment != nil { beginBeatDialogue() }
        case "result":
            sceneBeats = topic.beats
            turns = []
            for index in sceneBeats.indices {
                beatIndex = index
                let line = SpeechGrade.coachOptions(replyLine).first ?? replyLine
                recordTurn(line, ok: true, note: "")
            }
            phase = .lockIn
            finishScene()
        default: break
        }
    }
    #endif

    /// The mic is only needed once the flashcards start, so study never asks for it.
    private func startCards() {
        passesDone = [:]
        phase = .cards
        guard !started else { startPass(1); return }
        started = true
        // The first card waits for the permission answer, or it would report the mic as off mid-prompt.
        Task {
            await speech.requestPermissions(for: settings.language)
            speech.prepare(for: settings.language)
            startPass(1)
        }
    }

    /// Study already listed the lines — jump to the scene without drilling cards.
    private func skipToScene() {
        halt()
        if settings.language.needsCloudSpeech && !CloudSpeech.isReady {
            showCloudSetup = true
            return
        }
        correcting = false
        cardSuccess = nil
        feedback = nil
        queue = []
        phase = .bridge
        if !started {
            started = true
            Task {
                await speech.requestPermissions(for: settings.language)
                speech.prepare(for: settings.language)
            }
        }
    }

    /// Pass 1 goes in order. Pass 2 is reshuffled, and every card has to come up again.
    private func startPass(_ number: Int) {
        pass = number
        cardMisses = [:]
        retries = []
        let all = Array(topic.phrases.indices)
        queue = number == 1 ? all : all.shuffled()
        presentCard()
    }

    private func presentCard() {
        // A tap on the answer strip during the pause before this card would otherwise leave a stray listen running.
        halt()
        settling = false
        guard queue.first != nil else {
            if pass < passesPerCard {
                startPass(pass + 1)
            } else {
                halt()
                phase = .bridge
            }
            return
        }
        blanks = 0
        answerShown = false
        correcting = false
        studyBreakdown = false
        showTypeField = false
        typedAnswer = ""
        attempt = ""
        feedback = nil
        cardSuccess = nil
        stageText = ""
        // Unfamiliar scripts: hear the line first on pass 1 so you're not guessing from English alone.
        if pass == 1, hearBeforeSay, let index = queue.first {
            let line = target(index)
            stageSpeaker = .you
            stageText = line
            stageTranslation = topic.phrases[index].english
            say(line, readPause: 0.35) { listen() }
        } else {
            schedule(0.5) { listen() }
        }
    }

    /// The learner said the line. It leaves this pass, and the card's passes count goes up.
    /// A line that needed help on the last pass comes back once more from memory.
    private func credit(_ index: Int, countingAnyway: Bool = false) {
        let english = topic.phrases[index].english
        let line = target(index)
        let gloss = topic.phrases[index].gloss
        if correcting, pass == passesPerCard, !countingAnyway, retries.insert(index).inserted {
            queue.append(index)
            correcting = false
            passesDone[index, default: 0] -= 1
        }
        queue.removeFirst()
        answerShown = false
        correcting = false
        feedback = nil
        passesDone[index, default: 0] += 1
        settings.notePhraseRep(topic.phrases[index].id)
        react(.good)
        halt()
        settling = true
        withAnimation(.easeInOut(duration: 0.2)) {
            cardSuccess = (english, line, gloss)
        }
        schedule(0.85) {
            withAnimation(.easeInOut(duration: 0.15)) { cardSuccess = nil }
            presentCard()
        }
    }

    /// Wrong answer: show and play the line, and let them say it back.
    private func miss(_ index: Int, heard: String = "") {
        beginCorrection(index: index, heard: heard, revealedOnly: false)
    }

    private func beginCorrection(index: Int, heard: String, revealedOnly: Bool) {
        if !revealedOnly {
            react(.miss)
            cardMisses[index, default: 0] += 1
        }
        correcting = true
        answerShown = true
        let line = target(index)
        if revealedOnly {
            feedback = "Listen, then repeat it."
        } else if heard.isEmpty {
            feedback = "I couldn't hear that. Listen, then say it."
        } else {
            feedback = SpeechGrade.genderNote(heard: heard, line: line, language: lang)
                ?? "Not quite. I heard “\(heard)”. Listen, then say it."
        }
        stageSpeaker = .you
        stageText = line
        stageTranslation = topic.phrases[index].english
        say(line) { listen() }
    }

    /// Escape hatch after several failed corrective tries so a session never stalls forever.
    private func countCard() {
        guard !settling, let index = queue.first else { return }
        correcting = false
        credit(index, countingAnyway: true)
    }

    private func takeCard(_ text: String) {
        guard !settling, let index = queue.first else { return }
        if text.isEmpty {
            blanks += 1
            if blanks >= 3 {
                if correcting {
                    feedback = "Nothing caught. Hear it again, then try."
                    say(target(index)) { listen() }
                } else {
                    miss(index)
                }
            } else {
                feedback = "Nothing caught. Try again when the mic is on."
                schedule(0.4) { listen() }
            }
            return
        }
        if cardHit(text, index: index) {
            credit(index)
        } else if correcting {
            cardMisses[index, default: 0] += 1
            feedback = "Almost. I heard “\(text)”. Try once more."
            say(target(index)) { listen() }
        } else {
            miss(index, heard: text)
        }
    }

    private func cardHit(_ text: String, index: Int) -> Bool {
        let others = topic.phrases.indices.filter { $0 != index }
        let minLen = lang == .mandarin ? 2 : 4
        return SpeechGrade.credits(
            text,
            line: target(index),
            stems: topic.phrases[index].mustHear,
            decoys: others.flatMap { SpeechGrade.words(target($0), language: lang) }.filter { $0.count >= minLen },
            decoyStems: others.flatMap { topic.phrases[$0].mustHear },
            language: lang
        )
    }

    /// Without a working mic nothing can be heard, so a line can be skipped. It isn't credited.
    private func skipWithoutMic() {
        listenError = nil
        switch phase {
        case .cards:
            guard !queue.isEmpty else { return }
            correcting = false
            queue.removeFirst()
            presentCard()
        case .scene:
            recordTurn("", ok: false, note: "")
            halt()
            nextBeat()
        case .lockIn:
            advanceLock()
        default: break
        }
    }

    private func startScene() {
        phase = .scene
        turns = []
        reward = nil
        scenePassed = true
        sceneSlipped = false
        slippedBeats = []
        beatMoment = nil
        // Early stages stay one coherent scene. Random recall lines feel like bugs.
        let allowRecall = topic.stage >= .community && !isDinner
        let recall = allowRecall
            ? RecallPicker.beats(for: topic, language: lang)
                .filter { !$0.beat.coach.contains("…") && settings.passedScenes.contains($0.source.id) }
            : []
        let own = isDinner ? FamilyTopics.dinner(from: topic)
            : isReplay ? topic.beats.map { FamilyTopics.reworded($0, language: lang) }
            : topic.beats
        sceneBeats = own + recall.map(\.beat)
        recallSources = Dictionary(recall.map { ($0.beat.id, $0.source) }, uniquingKeysWith: { a, _ in a })
        beatQueue = Array(sceneBeats.indices)
        nextBeat()
    }

    private func nextBeat() {
        settling = false
        guard !beatQueue.isEmpty else {
            finishScene()
            return
        }
        beatIndex = beatQueue.removeFirst()
        sceneTries = 0
        wordsShown = false
        repeatsAsked = 0
        blanks = 0
        answerShown = false
        showTypeField = false
        typedAnswer = ""
        attempt = ""
        feedback = nil
        stageText = ""
        stageTranslation = nil
        guard let beat = sceneBeat else {
            finishScene()
            return
        }
        scenes.setBeatOverlay(beat.sceneOverlay.isEmpty ? nil : beat.sceneOverlay)
        // Picture beats: let the backdrop change, then talk — no paragraph to read.
        // Text beats: one short title card only when there's no overlay to carry the moment.
        if !beat.sceneOverlay.isEmpty {
            halt()
            beatMoment = nil
            stageText = ""
            schedule(1.15) { beginBeatDialogue() }
        } else {
            beginBeatDialogue()
        }
    }

    private func beginBeatDialogue() {
        guard let beat = sceneBeat else { return }
        withAnimation(.easeInOut(duration: 0.2)) { beatMoment = nil }
        stageSpeaker = .guide
        stageTranslation = beat.askEnglish
        let askLine = SpeechGrade.forSpeaker(beat.ask, language: lang)
        stageText = askLine
        say(askLine, readPause: 0.45) {
            listen()
        }
    }

    /// They say it once more, because you asked. It never counts against you.
    private func sayAgain(slow: Bool) {
        guard let beat = sceneBeat else { return }
        stageSpeaker = .guide
        stageTranslation = beat.askEnglish
        stageText = SpeechGrade.forSpeaker(beat.ask, language: lang)
        listenError = nil
        attempt = ""
        say(stageText, readPause: 0.3, slow: slow) { listen() }
    }

    /// True when the live transcript already contains a passing answer — commit without waiting on silence.
    private func earlyMatch(_ text: String) -> Bool {
        switch phase {
        case .cards:
            guard let index = queue.first else { return false }
            return cardHit(text, index: index)
        case .scene:
            guard let beat = sceneBeat else { return false }
            // A partial reply shouldn't be cut off while more of it is coming.
            if SpeechGrade.isUnfinished(text, line: replyLine, language: lang) { return false }
            return SpeechGrade.evaluateSceneReply(
                transcript: text,
                beat: beat,
                topic: recallSources[beat.id] ?? topic,
                language: lang
            ) == .onTrack
        case .lockIn:
            guard let item = lockQueue.first else { return false }
            return SpeechGrade.credits(text, line: item.line, language: lang)
        default:
            return false
        }
    }

    private func recordTurn(_ heard: String, ok: Bool, note: String) {
        guard let beat = sceneBeat else { return }
        turns.append(SpokenTurn(
            beatID: beat.id,
            ask: beat.ask,
            heard: heard,
            coach: replyLine,
            ok: ok,
            followedStory: true,
            tutorNote: note
        ))
    }

    private func takeReply(_ text: String) {
        guard !settling, let beat = sceneBeat else { return }
        if text.isEmpty {
            blanks += 1
            if blanks < 3 {
                feedback = "Nothing caught. Try again."
                schedule(0.35) { listen() }
                return
            }
            recordTurn("", ok: false, note: "")
            feedback = "We'll keep going. The \(lang.displayName) is in your review."
            halt()
            settling = true
            schedule(1.6) { nextBeat() }
            return
        }

        if SpeechGrade.evaluateSceneReply(transcript: text, beat: beat, topic: recallSources[beat.id] ?? topic, language: lang) == .onTrack {
            recordTurn(text, ok: true, note: "")
            react(.good)
            feedback = "Yes. That's the line."
            halt()
            settling = true
            schedule(0.9) { nextBeat() }
            return
        }

        // Asking to hear it again is what you'd do at a real table, so they just say it again, slower.
        if FamilyTopics.isFamily(topic), repeatsAsked < 2, FamilyTopics.asksForRepeat(text, language: lang) {
            repeatsAsked += 1
            react(.good)
            feedback = "Good save. Listen again."
            sayAgain(slow: true)
            return
        }

        sceneTries += 1
        sceneSlipped = true
        slippedBeats.insert(beat.id)
        react(.miss)
        if sceneTries < 2 {
            let offStory = SpeechGrade.isEcho(answer: text, question: beat.ask, language: lang)
            feedback = offStory
                ? "Answer the question, don't repeat it."
                : replyEnglish.isEmpty
                ? "Not quite. Try again in \(lang.displayName)."
                : "Not quite. Try again: say “\(replyEnglish)” in \(lang.displayName)."
            schedule(0.4) { listen() }
        } else {
            recordTurn(text, ok: false, note: "")
            feedback = "We'll move on. The \(lang.displayName) is in your review."
            halt()
            settling = true
            schedule(1.6) { nextBeat() }
        }
    }

    /// After the scene, early chapters re-say the lines once so they don't evaporate.
    private func startLockIn() {
        var seen = Set<String>()
        var items: [(line: String, english: String, gloss: String)] = []
        // Repeat what slipped. After a clean first lesson, a couple of its lines still get one more say.
        let missed = Set(turns.filter { !$0.ok }.map(\.beatID)).union(slippedBeats)
        let retry = sceneBeats.filter { missed.contains($0.id) }
        let beats = retry.isEmpty && !isDinner && topic.stage <= .survive ? Array(topic.beats.prefix(2)) : retry
        for beat in beats {
            // A reply can offer two answers ("X, or Y"). You say one of them.
            let option = SpeechGrade.coachOptions(beat.coach).first ?? beat.coach
            let line = SpeechGrade.forSpeaker(option, language: lang)
                .replacingOccurrences(of: "…", with: SpeakPath.playerName.isEmpty ? "…" : SpeakPath.playerName)
            let key = SpeechGrade.normalize(line, language: lang)
            guard !key.isEmpty, !seen.contains(key) else { continue }
            seen.insert(key)
            let meaning = beat.coachEnglish.isEmpty
                ? (PathBeat.coachEnglishByID[beat.id] ?? beat.askEnglish)
                : beat.coachEnglish
            let english = SpeechGrade.coachOptions(meaning).first ?? meaning
            let gloss = topic.phrases.first {
                SpeechGrade.normalize($0.line, language: lang) == key
                    || SpeechGrade.normalize(
                        SpeechGrade.forSpeaker($0.line, language: lang),
                        language: lang
                    ) == key
            }?.gloss ?? ""
            items.append((line, english.isEmpty ? "Say it again" : english, gloss))
        }
        lockQueue = Array(items.prefix(3))
        lockDone = 0
        guard !lockQueue.isEmpty else {
            finishScene()
            return
        }
        phase = .lockIn
        feedback = nil
        attempt = ""
        answerShown = true
        presentLock()
    }

    private func presentLock() {
        halt()
        settling = false
        guard let item = lockQueue.first else {
            finishScene()
            return
        }
        blanks = 0
        lockTries = 0
        feedback = nil
        attempt = ""
        stageSpeaker = .you
        stageText = item.line
        stageTranslation = item.english
        // Hear it, then say it — same pattern as distant-script cards.
        say(item.line, readPause: 0.3) { listen() }
    }

    private func takeLock(_ text: String) {
        guard !settling, let item = lockQueue.first else { return }
        if text.isEmpty {
            blanks += 1
            if blanks >= 3 { return advanceLock() }
            feedback = blanks >= 2 ? "Hear it, then try again." : "Nothing caught. Try again."
            if blanks >= 2 {
                say(item.line) { listen() }
            } else {
                schedule(0.4) { listen() }
            }
            return
        }
        if SpeechGrade.credits(text, line: item.line, language: lang) {
            react(.good)
            feedback = nil
            advanceLock()
        } else {
            lockTries += 1
            if lockTries >= 3 {
                feedback = nil
                advanceLock()
                return
            }
            feedback = "Almost. I heard “\(text)”. Try once more."
            say(item.line) { listen() }
        }
    }

    private func advanceLock() {
        halt()
        settling = true
        if !lockQueue.isEmpty {
            lockQueue.removeFirst()
            lockDone += 1
        }
        schedule(0.55) { presentLock() }
    }

    /// One pass is the whole scene. Missed replies are logged in the review, not repeated.
    /// At least half the lines have to land for the scene to pass and pay. Otherwise it can be run again.
    private func finishScene() {
        halt()
        // Survive: lock lines in before review. Later stages skip straight to pay.
        if topic.stage <= .dailyLife, phase == .scene {
            let landed = turns.filter(\.ok).count
            if !turns.isEmpty, landed * 2 >= turns.count {
                startLockIn()
                return
            }
        }
        phase = .review
        onHoldReview()
        let landed = turns.filter(\.ok).count
        guard !turns.isEmpty, landed * 2 >= turns.count else {
            scenePassed = false
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            return
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        let chapterIndex = SpeakPath.topics(for: lang).firstIndex { $0.id == topic.id } ?? 0
        reward = settings.collectReward(
            chapter: chapter,
            chapterIndex: chapterIndex,
            turns: turns,
            firstTry: !sceneSlipped && !turns.isEmpty && turns.allSatisfy(\.ok),
            recallBeatIDs: Set(recallSources.keys)
        )
        settings.completeTopic(topic)
        // These lines come back tomorrow, then further apart. The ones you missed come back today.
        let slipped = Set(turns.filter { !$0.ok }.flatMap { SpeechGrade.coachOptions($0.coach) })
        phrasebook.learn(topic, language: lang, missed: slipped)
        withAnimation(.easeInOut(duration: 0.35)) { showUnlock = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { showUnlock = false }
        }
    }

    /// Both characters react for a moment, with a tap of haptics, then settle back.
    private func react(_ next: Reaction) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) { reaction = next }
        UINotificationFeedbackGenerator().notificationOccurred(next == .good ? .success : .warning)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            withAnimation(.easeOut(duration: 0.3)) { if reaction == next { reaction = nil } }
        }
    }

    // MARK: Speech

    /// Cancels anything pending: speech, listening, and scheduled steps.
    private func halt() {
        loop += 1
        // Keep the audio session warm — releasing it here forces a main-thread reactivate on the next line.
        speech.stopListening(cancel: true, releaseSession: false)
        listening = false
        tts.stop(invokeFinish: false)
    }

    /// Runs `action` after a delay, unless something else has started since.
    private func schedule(_ delay: Double, _ action: @escaping () -> Void) {
        loop += 1
        let id = loop
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            guard id == loop else { return }
            action()
        }
    }

    /// Says a line out loud, then runs `next` once it's finished.
    /// `readPause` is extra time after speech so the learner can read the on-screen English.
    private func say(_ text: String, readPause: Double = 0.45, slow: Bool = false, then next: @escaping () -> Void) {
        loop += 1
        let id = loop
        speech.stopListening(cancel: true, releaseSession: false)
        listening = false
        let castID = sceneBeat?.askCast
        let profile: VoiceProfile = {
            if let castID, !castID.isEmpty {
                return VoiceProfile.cast(castID, playerGender: settings.playerAvatar.gender)
            }
            return .guide
        }()
        tts.speak(
            spoken(text),
            language: lang,
            slow: slow,
            pace: settings.relationshipStage,
            voice: profile,
            listeningSpeed: topic.stage.listeningSpeed
        ) {
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: UInt64(readPause * 1_000_000_000))
                guard id == loop else { return }
                next()
            }
        }
    }

    /// Plays a line without expecting an answer, such as "Hear it".
    private func speakOnly(_ text: String) {
        halt()
        stageSpeaker = .guide
        stageText = text
        stageTranslation = nil
        guard phase == .cards || phase == .lockIn else {
            tts.speak(spoken(text), language: lang, pace: settings.relationshipStage, listeningSpeed: topic.stage.listeningSpeed) {}
            return
        }
        // Hearing a card is a cue to try it, so the mic opens again afterward.
        say(text) { listen() }
    }

    private func hints() -> [String] {
        if phase == .scene {
            return ([replyLine] + topic.phrases.indices.map { target($0) }).map(spoken).filter { !$0.isEmpty }
        }
        return expectedLine.map(spoken).map { [$0] } ?? []
    }

    private var expectedLine: String? {
        switch phase {
        case .cards: return queue.first.map { spoken(target($0)) }
        case .scene: return replyLine.isEmpty ? nil : spoken(replyLine)
        case .lockIn: return lockQueue.first.map { spoken($0.line) }
        default: return nil
        }
    }

    private func retryListening() {
        listenError = nil
        // A line that's still playing listens on its own when it ends.
        guard !tts.isSpeaking else { return }
        Task {
            if !speech.isAuthorized {
                await speech.requestPermissions(for: settings.language)
                speech.prepare(for: settings.language)
            }
            listen()
        }
    }

    private func listen() {
        guard !listening else { return }
        #if DEBUG
        if DebugLaunch.phase != nil {
            listening = true
            listenError = nil
            return
        }
        #endif
        let id = loop
        guard speech.isAuthorized else {
            // Re-check, so turning the mic on in Settings and coming back works without leaving the lesson.
            Task { @MainActor in
                await speech.requestPermissions(for: settings.language)
                if speech.isAuthorized, id == loop {
                    listenError = nil
                    listen()
                } else if !speech.isAuthorized {
                    listenError = "The mic is off. Type instead, or turn it on in Settings."
                }
            }
            return
        }
        speech.transcript = ""
        attempt = ""
        speech.onUtteranceComplete = { text in
            Task { @MainActor in
                listening = false
                guard id == loop else { return }
                attempt = text
                scenes.observe(transcript: text)
                let heard = text.trimmingCharacters(in: .whitespacesAndNewlines)
                switch phase {
                case .cards: takeCard(heard)
                case .scene: takeReply(heard)
                case .lockIn: takeLock(heard)
                default: break
                }
            }
        }
        speech.onListenFailed = { message in
            Task { @MainActor in
                listening = false
                guard id == loop else { return }
                // The recognizer gave up on a long silence. That counts as a blank answer, so the card or line can move on.
                switch phase {
                case .cards: takeCard("")
                case .scene: takeReply("")
                case .lockIn: takeLock("")
                default: listenError = message
                }
            }
        }
        Task { @MainActor in
            do {
                // Practice never plays speech while it listens, so echo cancellation isn't needed.
                // Unprocessed input recognizes quick and quiet speech better.
                speech.expectedLine = expectedLine
                try await speech.startListening(
                    style: .drill,
                    hints: hints(),
                    taskHint: .dictation
                )
                guard id == loop else {
                    speech.stopListening(cancel: true, releaseSession: false)
                    return
                }
                listening = true
                listenError = nil
            } catch {
                guard id == loop else { return }
                listenError = error.localizedDescription
            }
        }
    }

    // MARK: Review

    private func askModel() async {
        reviewing = true
        reviewError = nil
        defer { reviewing = false }
        let tutor = settings.character.name
        let lines = turns.map { turn in
            "\(tutor): \(turn.ask)\nHeard: \(turn.heard.isEmpty ? "(silence)" : turn.heard)\nA good answer: \(turn.coach)\nMatched: \(turn.ok ? "yes" : "no")"
        }.joined(separator: "\n\n")
        let known = topic.phrases.map(\.line).joined(separator: "; ")
        let system = """
        You coach speaking, not writing. The learner is practicing \(settings.language.langLabel) out loud with \(tutor).
        You only see the speech-to-text transcript, not audio.
        Pronunciation notes only when the heard line differs from the good answer. Do not invent sounds.
        Do not explain a grammar table. Give the line they should say next time.
        Topic: \(topic.tense). \(topic.tensePlain)
        Phrases from this round: \(known)
        Return JSON: {"summary":"one spoken tip for next time","notes":[{"heard":"","issue":"tense|word|pronunciation","say":"the line to say","why":"under 12 words in \(NativeLanguage.current.explanationLanguage)"}]}
        Omit lines that were fine. Max 2 notes.
        """
        do {
            let raw = try await OpenAIService().chat(
                apiKey: settings.apiKey,
                model: settings.model,
                system: system,
                messages: [(role: "user", content: lines)],
                temperature: 0.2
            )
            if let parsed = DialogueReviewer.parseModelJSON(raw) {
                modelSummary = parsed.summary
                settings.rememberCoach(parsed.summary)
            } else {
                reviewError = "That tip didn't come through. Please try again."
            }
        } catch {
            reviewError = error.localizedDescription
        }
    }
}
