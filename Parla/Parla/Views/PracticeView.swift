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
            .photoCard(cornerRadius: 14)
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

    /// Each flashcard has to be said right in two passes. The second pass is shuffled.
    /// Survive chapters get a third pass so patterns (time, price, repair) stick before the scene.
    private var passesPerCard: Int { topic.stage <= .survive ? 3 : 2 }
    /// Scripts far from English: hear the line before every first-pass card.
    private var hearBeforeSay: Bool {
        [.tagalog, .korean, .hindi, .mandarin, .russian].contains(lang)
    }
    /// After several failed corrective tries, you can count the card so a session never stalls forever.
    private static let missesBeforeCount = 4

    @State private var phase: Phase
    @State private var pass = 1
    @State private var queue: [Int] = []
    @State private var passesDone: [Int: Int] = [:]
    /// Misses per card in this pass. A missed card comes back later, so the count has to outlive one showing.
    @State private var cardMisses: [Int: Int] = [:]
    /// After a miss: hear the line, then say it right before the next card. That say does not credit a pass.
    @State private var correcting = false
    /// The study list shows one line at a time, so the screen is not a wall of text.
    @State private var studyIndex = 0
    @State private var studyForward = true
    @State private var studyBreakdown = false
    /// Any scene line that needed a second try. The first-try bonus is only for a clean scene.
    @State private var sceneSlipped = false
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
    /// After the mic has been open a beat, offer "I'm done" — keeps the strip to one primary control at first.
    @State private var showCommitChip = false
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
        case .study: return (0, cardsTotal)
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
            if correcting { return "Say it right" }
            return "Cards · \(pass) of \(passesPerCard)"
        case .bridge: return "Scene"
        case .scene:
            if beatMoment != nil { return "Look" }
            return listening ? "Your turn" : "Listen"
        case .lockIn: return "Lock it in"
        case .review: return scenePassed ? "Done" : "Try again"
        }
    }

    // MARK: Stage

    /// Who is talking right now. The learner is talking while they are listening.
    private var stageActive: ConversationStage.Speaker? {
        if listening { return .you }
        return tts.isSpeaking ? stageSpeaker : nil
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

    private var stageLine: ConversationStage.Line? {
        if beatMoment != nil { return nil }
        // The question stays up until you start answering it.
        let waitingToAnswer = phase == .scene && attempt.isEmpty && stageSpeaker == .guide && !stageText.isEmpty
        if listening && !waitingToAnswer {
            return .init(speaker: .you, label: "You", text: attempt.isEmpty ? "…" : attempt)
        }
        guard !stageText.isEmpty else { return nil }
        if stageSpeaker == .you {
            return .init(
                speaker: .you,
                label: "Say it",
                text: stageText,
                translation: showReplyEnglish ? stageTranslation : nil,
                language: lang
            )
        }
        return .init(
            speaker: .guide,
            label: stageAskSpeaker,
            text: stageText,
            translation: showAskEnglish ? stageTranslation : nil,
            onReveal: hidesAsk ? { withAnimation { wordsShown = true } } : nil,
            language: lang
        )
    }

    /// Sofía has happy / laugh / thinking / surprised / sad — use them so beats feel like moments, not one face.
    private var beatGuideExpression: Expression {
        guard let beat = sceneBeat else { return .happy }
        if FamilyTopics.isFamily(topic) { return listening ? .happy : (beat.ask.contains("!") || beat.ask.contains("！") ? .laugh : .happy) }
        if !beat.askCast.isEmpty { return .surprised }
        let ctx = beat.storyContext.lowercased()
        if ctx.contains("smile") || ctx.contains("figured") { return .laugh }
        if ctx.contains("fast") || ctx.contains("mile a minute") || beat.ask.contains("!") { return .laugh }
        if ctx.contains("board") || ctx.contains("special") || ctx.contains("pastry") { return .thinking }
        if ctx.contains("notepad") || ctx.contains("waiting") { return .happy }
        if listening { return .thinking }
        if beat.ask.contains("¿") { return .happy }
        return .happy
    }

    private var guideSide: ConversationStage.Side {
        let spec = stageGuideSpec
        switch reaction {
        case .good: return .init(spec: spec, pose: .wave, expression: .laugh)
        case .miss: return .init(spec: spec, pose: .shrug, expression: .thinking)
        case nil:
            let speaking = stageActive == .guide
            return .init(
                spec: spec,
                pose: speaking ? .talk : .stand,
                expression: speaking ? beatGuideExpression : (phase == .review ? .happy : beatGuideExpression)
            )
        }
    }

    private var youSide: ConversationStage.Side {
        switch reaction {
        case .good: return .init(spec: settings.playerLook, pose: .cheer, expression: .laugh)
        case .miss: return .init(spec: settings.playerLook, pose: .think, expression: .nervous)
        case nil: break
        }
        let thinking = phase == .cards || phase == .scene || phase == .lockIn
        return .init(
            spec: settings.playerLook,
            pose: stageActive == .you ? .talk : .stand,
            expression: stageActive == .you ? .happy : (thinking ? .thinking : .neutral)
        )
    }

    private var topExpression: Expression {
        if stageActive == .guide { return beatGuideExpression }
        return phase == .review ? .happy : .neutral
    }

    /// Keep crop steady through a turn — resizing on listen made the prompt jump.
    private var stageCloseUp: Bool {
        phase == .scene
    }

    // MARK: Body

    var body: some View {
        ZStack {
            SceneBackdrop(sceneKey: scenes.baseScene, overlayKey: scenes.activeOverlay)
                .ignoresSafeArea()
            // Bright places (a sunny kitchen, a beach) washed out the white header.
            LinearGradient(colors: [.black.opacity(0.45), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 190)
                .frame(maxHeight: .infinity, alignment: .top)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                topChrome
                if phase == .study {
                    studyPanel
                } else if phase == .review {
                    reviewPanel
                } else {
                    Spacer(minLength: 0)
                    ConversationStage(
                        guide: guideSide,
                        you: youSide,
                        active: stageActive,
                        line: stageLine,
                        closeUp: stageCloseUp
                    )
                        .padding(.top, 2)
                    contentPanel
                    // The mic has nothing to hear until the scene is started.
                    if phase != .bridge && beatMoment == nil {
                        statusStrip
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                    }
                    Color.clear.frame(height: 18)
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
                speech.commitUtterance()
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
        HStack(alignment: .center, spacing: 12) {
            // Prefer a live bust of whoever is on stage (Mateo vs Sofía), not a static logo.
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: chapter.characterStage.gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                CharacterBust(spec: stageGuideSpec, expression: topExpression)
            }
            .frame(width: 56, height: 56)
            .clipShape(Circle())
            .overlay(
                Circle().stroke(listening ? Parla.accent : Color.white.opacity(0.85), lineWidth: listening ? 3 : 2)
            )
            .accessibilityLabel(stageAskSpeaker)

            VStack(alignment: .leading, spacing: 2) {
                Text(phase == .scene ? stageAskSpeaker : chapter.title)
                    .font(Parla.uiBold(16))
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .foregroundStyle(.white)
                Text(stageWhisper)
                    .font(Parla.caption(14))
                    .foregroundStyle(.white)
                ProgressMeter(done: progress.done, total: progress.total)
                    .frame(width: 96)
                    .padding(.top, 4)
            }
            .shadow(color: .black.opacity(0.45), radius: 3, y: 1)
            Spacer()
        }
        .padding(.leading, 20)
        .padding(.trailing, 160) // the money and home button sits here
        .padding(.top, 12)
        .padding(.bottom, 8)
        .animation(.easeInOut(duration: 0.25), value: stageAskSpeaker)
    }

    // MARK: Study

    private var studyPanel: some View {
        let count = topic.phrases.count
        let last = studyIndex >= count - 1
        return VStack(spacing: 14) {
            studyGuide

            Text("Line \(studyIndex + 1) of \(count)")
                .font(Parla.uiBold(15))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.6), radius: 3)
                .frame(maxWidth: .infinity, alignment: .leading)

            studyCard(studyIndex)
                .id(studyIndex)
                .transition(.asymmetric(
                    insertion: .move(edge: studyForward ? .trailing : .leading).combined(with: .opacity),
                    removal: .move(edge: studyForward ? .leading : .trailing).combined(with: .opacity)
                ))
                .gesture(
                    DragGesture(minimumDistance: 24).onEnded { drag in
                        if drag.translation.width < -50 { showStudy(studyIndex + 1) }
                        if drag.translation.width > 50 { showStudy(studyIndex - 1) }
                    }
                )

            if isReplay || last {
                Button("Practice") {
                    if settings.language.needsCloudSpeech && !CloudSpeech.isReady {
                        showCloudSetup = true
                    } else {
                        startCards()
                    }
                }
                .buttonStyle(PrimaryButton())
            } else {
                Button("Next line") { showStudy(studyIndex + 1) }
                    .buttonStyle(PrimaryButton())
            }

            Button("Skip to scene") { skipToScene() }
                .buttonStyle(PrimaryButton(filled: false, tint: .white))
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 18)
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

    /// The guide stands in the scene and says each line, so studying is not just reading cards.
    private var studyGuide: some View {
        GeometryReader { geo in
            TalkingCharacter(
                spec: stageGuideSpec,
                pose: tts.isSpeaking ? .talk : .stand,
                expression: .happy,
                speaking: tts.isSpeaking
            )
            .frame(width: min(geo.size.width * 0.6, 240), height: max(geo.size.height * 1.5, 1))
            .position(x: geo.size.width / 2, y: geo.size.height * 0.75 + 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .mask(
            LinearGradient(stops: [.init(color: .black, location: 0.8), .init(color: .clear, location: 1)],
                           startPoint: .top, endPoint: .bottom)
        )
        .clipped()
    }

    private func showStudy(_ index: Int) {
        guard topic.phrases.indices.contains(index), index != studyIndex else { return }
        studyForward = index > studyIndex
        studyBreakdown = false
        withAnimation(.spring(response: 0.38, dampingFraction: 0.86)) { studyIndex = index }
        speakOnly(target(index))
    }

    /// Part-by-part meanings under a line — critical when nothing looks like English.
    @ViewBuilder
    private func glossStrip(_ gloss: String) -> some View {
        let parts = PathPhrase(id: "_", english: "", line: "", mustHear: [], gloss: gloss).glossParts
        if !parts.isEmpty {
            VStack(alignment: .leading, spacing: 3) {
                ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(part.part)
                            .font(Parla.uiBold(16))
                            .foregroundStyle(Parla.turnOnDark)
                        Text(part.meaning)
                            .font(Parla.ui(16))
                            .foregroundStyle(.white.opacity(0.88))
                    }
                }
            }
            .padding(.top, 2)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(parts.map { "\($0.part), \($0.meaning)" }.joined(separator: ". "))
        }
    }

    private func studyCard(_ index: Int) -> some View {
        let phrase = topic.phrases[index]
        let line = target(index)
        let hasBreakdown = !phrase.gloss.isEmpty || !phrase.tip.isEmpty
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(line)
                        .font(Parla.display(30))
                        .foregroundStyle(.white)
                    ReadingText(line: line, language: lang)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Button {
                    speakOnly(line)
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.white.opacity(0.18), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Hear the line")
            }
            Text(phrase.english)
                .font(Parla.ui(17))
                .foregroundStyle(.white.opacity(0.85))
            if hasBreakdown {
                if studyBreakdown {
                    if !phrase.gloss.isEmpty { glossStrip(phrase.gloss) }
                    if !phrase.tip.isEmpty {
                        Text(phrase.tip)
                            .font(Parla.ui(15))
                            .foregroundStyle(.white.opacity(0.88))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { studyBreakdown = true }
                    } label: {
                        Label("Break it down", systemImage: "chevron.down")
                            .labelStyle(.titleAndIcon)
                            .font(Parla.uiBold(15))
                            .foregroundStyle(.white)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .photoCard(cornerRadius: 14)
    }

    // MARK: Panels

    @ViewBuilder
    private var contentPanel: some View {
        VStack(spacing: 14) {
            switch phase {
            case .study: EmptyView()
            case .cards: cardPanel
            case .bridge: bridgePanel
            case .scene: scenePanel
            case .lockIn: lockInPanel
            case .review: EmptyView()
            }
        }
    }

    private var cardPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let success = cardSuccess {
                VStack(alignment: .leading, spacing: 10) {
                    Label("Got it", systemImage: "checkmark.circle.fill")
                        .font(Parla.uiBold(15))
                        .foregroundStyle(Parla.successOnDark)
                    Text(success.english)
                        .font(Parla.display(26))
                        .foregroundStyle(.white.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(success.line)
                        .font(Parla.uiBold(20))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    ReadingText(line: success.line, language: lang)
                    if !success.gloss.isEmpty {
                        glossStrip(success.gloss)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .photoCard(cornerRadius: 14)
                .transition(.opacity)
            } else if let idx = queue.first {
                VStack(alignment: .leading, spacing: 10) {
                    Text(correcting ? "Now say it" : "Say it in \(lang.displayName)")
                        .font(Parla.caption(13))
                        .foregroundStyle(.white.opacity(0.88))
                    Text(topic.phrases[idx].english)
                        .font(Parla.display(26))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    if answerShown || correcting {
                        Text(target(idx))
                            .font(Parla.uiBold(22))
                            .foregroundStyle(Parla.turnOnDark)
                            .fixedSize(horizontal: false, vertical: true)
                        ReadingText(line: target(idx), language: lang)
                        if !topic.phrases[idx].gloss.isEmpty {
                            glossStrip(topic.phrases[idx].gloss)
                        }
                    }
                    if let feedback, !Self.goodFeedback.contains(feedback) {
                        Text(feedback)
                            .font(Parla.ui(14))
                            .foregroundStyle(Parla.turnOnDark)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 2)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .photoCard(cornerRadius: 14)

                HStack(spacing: 10) {
                    if correcting {
                        pill("Hear it again", system: "speaker.wave.2.fill") { speakOnly(target(idx)) }
                        if (cardMisses[idx] ?? 0) >= Self.missesBeforeCount {
                            pill("Count it, move on", system: "checkmark") { countCard() }
                        }
                    } else if !answerShown {
                        pill("Hear it", system: "speaker.wave.2.fill") { speakOnly(target(idx)) }
                        pill("Show answer", system: "eye") {
                            beginCorrection(index: idx, heard: "", revealedOnly: true)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .animation(.easeInOut(duration: 0.2), value: cardSuccess?.line)
    }

    private var lockInPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let item = lockQueue.first {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Once more")
                        .font(Parla.caption(13))
                        .foregroundStyle(.white.opacity(0.88))
                    Text(item.english)
                        .font(Parla.display(24))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(item.line)
                        .font(Parla.uiBold(20))
                        .foregroundStyle(Parla.turnOnDark)
                        .fixedSize(horizontal: false, vertical: true)
                    if !item.gloss.isEmpty {
                        glossStrip(item.gloss)
                    }
                    if let feedback, !Self.goodFeedback.contains(feedback) {
                        Text(feedback)
                            .font(Parla.ui(14))
                            .foregroundStyle(Parla.turnOnDark)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .photoCard(cornerRadius: 14)
                pill("Hear it", system: "speaker.wave.2.fill") { speakOnly(item.line) }
            }
        }
        .padding(.horizontal, 20)
    }

    private var bridgePanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            if isDinner { familyRow }
            Text(isDinner ? "Family dinner" : "Scene")
                .font(Parla.display(28))
                .foregroundStyle(.white)
            Text(bridgeBlurb)
                .font(Parla.ui(15))
                .foregroundStyle(.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Button(isDinner ? "Sit down" : "Start") { isDinner ? sitDown() : startScene() }
                .buttonStyle(PrimaryButton())
        }
        .padding(22)
        .photoCard(cornerRadius: 14)
        .padding(.horizontal, 20)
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
        VStack(alignment: .leading, spacing: 14) {
            if let moment = beatMoment {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Now")
                        .font(Parla.caption(13))
                        .foregroundStyle(.white.opacity(0.88))
                    Text(moment)
                        .font(Parla.display(26))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Continue") { beginBeatDialogue() }
                        .buttonStyle(PrimaryButton())
                        .padding(.top, 4)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .photoCard(cornerRadius: 14)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text(scenePromptCaption)
                        .font(Parla.caption(13))
                        .foregroundStyle(.white.opacity(0.88))
                    if showReplyEnglish {
                        Text(replyEnglish.isEmpty ? "Answer" : replyEnglish)
                            .font(Parla.display(24))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text(sceneIndependentPrompt)
                            .font(Parla.display(22))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .photoCard(cornerRadius: 14)

                if hidesAsk, !tts.isSpeaking {
                    HStack(spacing: 10) {
                        pill("Again", system: "speaker.wave.2.fill") { sayAgain(slow: false) }
                        pill("Slower", system: "tortoise.fill") { sayAgain(slow: true) }
                    }
                }

                if sceneTries >= 1, !replyLine.isEmpty {
                    if answerShown {
                        let reply = SpeechGrade.coachOptions(replyLine).first ?? replyLine
                        VStack(alignment: .leading, spacing: 3) {
                            Text(reply)
                                .font(Parla.uiBold(18))
                                .foregroundStyle(.white)
                            ReadingText(line: reply, language: lang)
                        }
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .photoCard(cornerRadius: 12)
                    } else if let start = sceneHint {
                        HStack(spacing: 10) {
                            Text("Starts with: \(start)…")
                                .font(Parla.uiBold(15))
                                .foregroundStyle(.white)
                            Spacer(minLength: 0)
                            Button("Show answer") {
                                answerShown = true
                                stageSpeaker = .you
                                let primary = SpeechGrade.coachOptions(replyLine).first ?? replyLine
                                stageText = primary
                                stageTranslation = replyEnglish
                            }
                            .font(Parla.caption(13))
                            .foregroundStyle(.white.opacity(0.88))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .photoCard(cornerRadius: 12)
                    }
                }

                if let feedback {
                    feedbackLine(feedback)
                }
            }
        }
        .padding(.horizontal, 20)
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
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(!scenePassed ? "Not yet." : isDinner ? "They loved you." : reward != nil ? "You had a conversation." : "Nice work.")
                    .font(Parla.display(28))
                    .foregroundStyle(.white)
                if !scenePassed {
                    Text("\(turns.filter(\.ok).count) of \(turns.count) landed. Get half to move on.")
                        .font(Parla.ui(15))
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let reward {
                    Text("\(turns.filter(\.ok).count) of \(turns.count) landed\(isDinner ? ", by ear" : "").")
                        .font(Parla.ui(15))
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }

                // Your room, so what you earned has somewhere to go.
                RoomScene(life: settings.life, look: settings.playerLook)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        if let gift = reward?.gift {
                            Label("New: \(gift.title)", systemImage: "gift.fill")
                                .font(Parla.uiBold(13))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Parla.turn, in: Capsule())
                                .padding(10)
                        }
                    }

                if let reward {
                    RewardSummary(reward: reward)
                    HomeGoalNudge()
                } else if scenePassed {
                    Text("You've had this one before. Repeating it keeps your words sharp.")
                        .font(Parla.ui(14))
                        .foregroundStyle(.white.opacity(0.88))
                }

                DisclosureGroup {
                    detailsList
                        .padding(.top, 8)
                } label: {
                    Text("What you said")
                        .font(Parla.uiBold(15))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .tint(.white.opacity(0.8))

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
                .buttonStyle(PrimaryButton(filled: scenePassed, tint: scenePassed ? Parla.accent : .white))
            }
            .padding(20)
            .photoCard(cornerRadius: 14)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
    }

    /// The turn-by-turn notes, kept out of the way until you want them.
    private var detailsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(turns) { turn in
                VStack(alignment: .leading, spacing: 4) {
                    Text(turn.ask)
                        .font(Parla.uiBold(15))
                        .foregroundStyle(.white)
                    Text(turn.heard.isEmpty ? "Heard nothing" : turn.heard)
                        .font(Parla.ui(14))
                        .foregroundStyle(.white.opacity(0.88))
                    Text(turn.ok ? "Landed" : "Line to say: \(turn.coach)")
                        .font(Parla.caption(13))
                        .foregroundStyle(turn.ok ? Parla.successOnDark : Parla.turnOnDark)
                }
                .padding(.vertical, 4)
            }

            ForEach(DialogueReviewer.localNotes(topic: topic, turns: turns, language: lang)) { note in
                Text(note.why)
                    .font(Parla.ui(14))
                    .foregroundStyle(.white.opacity(0.88))
            }

            if let modelSummary {
                Text(modelSummary)
                    .font(Parla.ui(15))
                    .foregroundStyle(.white)
            } else if settings.canUseAI && turns.contains(where: { !$0.ok }) {
                Button(reviewing ? "Thinking…" : "Get an AI tip") {
                    Task { await askModel() }
                }
                .buttonStyle(PrimaryButton(filled: false, tint: .white))
                .disabled(reviewing)
            }

            if let reviewError {
                Text(reviewError)
                    .font(Parla.ui(14))
                    .foregroundStyle(Parla.danger)
            }
        }
    }

    private var unlockOverlay: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 14) {
                TutorMark(
                    name: settings.character.name,
                    active: true,
                    size: 88,
                    assetName: chapter.characterAsset,
                    stage: chapter.characterStage
                )
                Text(reward.map { "+\(Money.label($0.total))" } ?? "Done")
                    .font(Parla.display(40))
                    .foregroundStyle(.white)
                Text(isDinner ? "You held your own at dinner." : reward != nil ? "Something for your room." : "Nice work.")
                    .font(Parla.ui(15))
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(36)
            .photoCard(cornerRadius: 14)
        }
    }

    private var statusStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showTypeField || listenError != nil {
                HStack(spacing: 8) {
                    TextField("Type it in \(lang.displayName)", text: $typedAnswer)
                        .textInputAutocapitalization(.sentences)
                        .disableAutocorrection(true)
                        .font(Parla.ui(17))
                        .foregroundStyle(Parla.ink)
                        .submitLabel(.done)
                        .onSubmit { submitTypedAnswer() }
                        .disabled(phase == .review || phase == .bridge || settling)
                    Button { submitTypedAnswer() } label: {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(typedAnswer.isEmpty ? Parla.faint : Parla.turn, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(typedAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || settling)
                    .accessibilityLabel("Check")
                }
                .padding(.leading, 16)
                .padding(.trailing, 6)
                .frame(minHeight: 56)
                .background(Parla.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                HStack(spacing: 10) {
                    if listenError != nil {
                        pill("Mic is off", system: "mic.slash.fill") {
                            if speech.isAuthorized { retryListening() }
                            else if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                        }
                        .accessibilityHint(speech.isAuthorized ? "Tries the mic again" : "Opens Settings to turn it on")
                        Spacer(minLength: 0)
                        pill("Skip", system: "forward.fill") { skipWithoutMic() }
                    } else {
                        pill("Use mic", system: "mic") {
                            showTypeField = false
                            typedAnswer = ""
                            listen()
                        }
                    }
                }
            } else {
                // Fixed-height strip so “Listening…” / chips never shove the prompt up.
                Button {
                    if listening, showCommitChip {
                        speech.commitUtterance()
                    } else if !listening && !tts.isSpeaking && phase != .review {
                        listen()
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: listening ? "waveform" : (tts.isSpeaking ? "speaker.wave.2.fill" : "mic.fill"))
                            .font(.system(size: 18, weight: .semibold))
                            .symbolEffect(.variableColor.iterative, isActive: listening)
                        Text(statusText)
                            .font(Parla.uiBold(17))
                            .lineLimit(1)
                        if listening, showCommitChip {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 20, weight: .semibold))
                        }
                    }
                    .foregroundStyle(listening || tts.isSpeaking ? .white : Parla.ink)
                    .padding(.horizontal, 14)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(
                        listening ? Parla.turn : (tts.isSpeaking ? Color.black.opacity(0.5) : .white),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .disabled(phase == .review || phase == .bridge || settling || tts.isSpeaking || beatMoment != nil)

                ZStack(alignment: .leading) {
                    if !listening, !tts.isSpeaking, (phase == .cards || phase == .scene), sceneTries >= 1 || phase == .cards {
                        pill("Type instead", system: "keyboard") {
                            halt()
                            listening = false
                            showTypeField = true
                            typedAnswer = ""
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
            }
        }
        .animation(nil, value: listening)
        .animation(nil, value: showCommitChip)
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
        if listening { return showCommitChip ? "Tap when you’re done" : "Listening…" }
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
                .foregroundStyle(Parla.successOnDark)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            Text(text)
                .font(Parla.uiBold(15))
                .foregroundStyle(Parla.turnOnDark)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func pill(_ title: String, system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: system)
                .font(Parla.caption(13))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.18), in: Capsule())
        }
        .buttonStyle(.plain)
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
        showTypeField = false
        typedAnswer = ""
        attempt = ""
        feedback = nil
        cardSuccess = nil
        stageText = ""
        // Unfamiliar scripts: hear the line first on pass 1 so you're not guessing from English alone.
        if pass == 1, hearBeforeSay, let index = queue.first {
            let line = target(index)
            stageSpeaker = .guide
            stageText = line
            stageTranslation = topic.phrases[index].english
            say(line, readPause: 0.35) { listen() }
        } else {
            schedule(0.5) { listen() }
        }
    }

    /// The learner said the line. It leaves this pass, and the card's passes count goes up.
    private func credit(_ index: Int) {
        let english = topic.phrases[index].english
        let line = target(index)
        let gloss = topic.phrases[index].gloss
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

    /// Wrong answer: clear this card's pass credit, play the line, and stay until they say it right.
    /// Saying it right here does not count as a pass — the card goes to the back for a real try later.
    private func miss(_ index: Int, heard: String = "") {
        beginCorrection(index: index, heard: heard, revealedOnly: false)
    }

    private func beginCorrection(index: Int, heard: String, revealedOnly: Bool) {
        react(.miss)
        if !revealedOnly { cardMisses[index, default: 0] += 1 }
        // A miss wipes prior credit for this word. They need two clean passes again.
        passesDone[index] = 0
        correcting = true
        answerShown = true
        let line = target(index)
        feedback = SpeechGrade.genderNote(heard: heard, line: line, language: lang)
            ?? (revealedOnly
                ? "Listen, then say “\(line)”."
                : "Not quite. Listen, then say “\(line)”. That try won't count yet.")
        stageSpeaker = .you
        stageText = line
        stageTranslation = topic.phrases[index].english
        say(line) { listen() }
    }

    /// After they produce the line in correction mode, put the card at the back without crediting a pass.
    private func finishCorrection(index: Int) {
        let english = topic.phrases[index].english
        let line = target(index)
        let gloss = topic.phrases[index].gloss
        react(.good)
        feedback = nil
        correcting = false
        answerShown = false
        halt()
        settling = true
        if !queue.isEmpty { queue.append(queue.removeFirst()) }
        withAnimation(.easeInOut(duration: 0.2)) {
            cardSuccess = (english, line, gloss)
        }
        schedule(0.9) {
            withAnimation(.easeInOut(duration: 0.15)) { cardSuccess = nil }
            presentCard()
        }
    }

    /// Escape hatch after several failed corrective tries so a session never stalls forever.
    private func countCard() {
        guard !settling, let index = queue.first else { return }
        correcting = false
        credit(index)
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
        let line = target(index)
        let stems = topic.phrases[index].mustHear
        let others = topic.phrases.indices.filter { $0 != index }
        let minLen = lang == .mandarin ? 2 : 4
        let decoys = others.flatMap { SpeechGrade.words(target($0), language: lang) }.filter { $0.count >= minLen }
        let decoyStems = others.flatMap { topic.phrases[$0].mustHear }
        // Digits / € / English number words count when they spell the same price ("45 euros").
        let hit = SpeechGrade.credits(
            text,
            line: line,
            stems: stems,
            decoys: decoys,
            decoyStems: decoyStems,
            language: lang
        ) || (!stems.isEmpty && SpeechGrade.matches(text, mustHear: stems, language: lang))
        if hit {
            if correcting {
                finishCorrection(index: index)
            } else {
                credit(index)
            }
        } else if correcting {
            cardMisses[index, default: 0] += 1
            feedback = "Almost. Listen once more, then say it."
            say(target(index)) { listen() }
        } else {
            miss(index, heard: text)
        }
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
        } else if !beat.storyContext.isEmpty {
            halt()
            withAnimation(.easeInOut(duration: 0.25)) {
                beatMoment = beat.storyContext
            }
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
            let stems = topic.phrases[index].mustHear
            let others = topic.phrases.indices.filter { $0 != index }
            let minLen = lang == .mandarin ? 2 : 4
            let decoys = others.flatMap { SpeechGrade.words(target($0), language: lang) }.filter { $0.count >= minLen }
            let decoyStems = others.flatMap { topic.phrases[$0].mustHear }
            return SpeechGrade.credits(
                text,
                line: target(index),
                stems: stems,
                decoys: decoys,
                decoyStems: decoyStems,
                language: lang
            ) || (!stems.isEmpty && SpeechGrade.matches(text, mustHear: stems, language: lang))
        case .scene:
            guard let beat = sceneBeat else { return false }
            return SpeechGrade.evaluateSceneReply(
                transcript: text,
                beat: beat,
                topic: recallSources[beat.id] ?? topic,
                language: lang
            ) == .onTrack
        case .lockIn:
            guard let item = lockQueue.first else { return false }
            return SpeechGrade.credits(text, line: item.line, language: lang)
                || SpeechGrade.matches(text, mustHear: SpeechGrade.words(item.line, language: lang).filter { $0.count >= 3 }, language: lang)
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
        // After the dinner, only what you missed.
        let missed = Set(turns.filter { !$0.ok }.map(\.beatID))
        let beats = isDinner ? sceneBeats.filter { missed.contains($0.id) } : topic.beats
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
        lockQueue = Array(items.prefix(4))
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
            feedback = blanks >= 2 ? "Hear it, then try again." : "Nothing caught. Try again."
            if blanks >= 2 {
                speakOnly(item.line)
            }
            schedule(0.4) { listen() }
            return
        }
        let hit = SpeechGrade.credits(text, line: item.line, language: lang)
            || SpeechGrade.matches(text, mustHear: SpeechGrade.words(item.line, language: lang).filter { $0.count >= 3 }, language: lang)
        if hit {
            react(.good)
            feedback = nil
            advanceLock()
        } else {
            feedback = "Almost. Hear it once more."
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
        showCommitChip = false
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
        guard phase == .cards else {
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
        guard let index = queue.first else { return [] }
        return [spoken(target(index))]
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
                showCommitChip = false
                listenError = nil
                let commitID = loop
                try? await Task.sleep(nanoseconds: 1_400_000_000)
                guard commitID == loop, listening else { return }
                showCommitChip = true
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
