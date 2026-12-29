import Speech
import SwiftUI
import UIKit

// MARK: - Where to start

/// How much someone already knows, in their own words.
enum SelfLevel: String, CaseIterable, Identifiable {
    case new, words, simple, confident

    var id: String { rawValue }

    func title(_ language: Language) -> String {
        switch self {
        case .new: return "I’m new to \(language.displayName)"
        case .words: return "I know some words and phrases"
        case .simple: return "I can have simple conversations"
        case .confident: return "I can talk about most everyday things"
        }
    }

    var detail: String {
        switch self {
        case .new: return "Start at the very first hello."
        case .words: return "Greetings, numbers, ordering a coffee."
        case .simple: return "Introduce yourself, ask for things, small talk."
        case .confident: return "Work, plans, the past, opinions."
        }
    }

    var symbol: String {
        switch self {
        case .new: return "leaf"
        case .words: return "text.bubble"
        case .simple: return "bubble.left.and.bubble.right"
        case .confident: return "star.bubble"
        }
    }

    /// The free-talk difficulty to begin with before the check says more.
    var conversationLevel: ConversationLevel {
        switch self {
        case .new, .words: return .warmup
        case .simple: return .beginner
        case .confident: return .intermediate
        }
    }
}

struct PlacementItem: Identifiable {
    let id: String
    let topicIndex: Int
    let phrase: PathPhrase
}

enum PlacementPlan {
    /// Two lines per stage, from the middle and the end of it, so passing a stage means you can say what it teaches.
    static func items(language: Language, from start: Int = 0, oneStage: Bool = false) -> [PlacementItem] {
        let topics = SpeakPath.topics(for: language)
        guard topics.indices.contains(start) else { return [] }
        var runs: [[Int]] = []
        for index in start..<topics.count {
            if let last = runs.last?.last, topics[last].stage == topics[index].stage {
                runs[runs.count - 1].append(index)
            } else {
                runs.append([index])
            }
        }
        var out: [PlacementItem] = []
        for run in (oneStage ? Array(runs.prefix(1)) : runs) {
            let picks = Array(Set([run[run.count / 2], run[run.count - 1]])).sorted()
            for index in picks {
                guard let phrase = probe(topics[index]) else { continue }
                out.append(PlacementItem(id: "\(topics[index].id)-\(phrase.id)", topicIndex: index, phrase: phrase))
            }
        }
        return out
    }

    /// The fullest line in a topic that can be graded.
    private static func probe(_ topic: PathTopic) -> PathPhrase? {
        topic.phrases
            .filter { !$0.mustHear.isEmpty && !$0.line.contains("…") }
            .max { $0.line.split(separator: " ").count < $1.line.split(separator: " ").count }
    }
}

@MainActor
extension SettingsStore {
    /// A language that hasn't been started and hasn't had its starting point settled.
    var needsPlacement: Bool {
        !placedLanguages.contains(language.rawValue) && passedScenes.isEmpty
    }

    /// Counts every topic before `index` as known: lines learned, scenes passed, openings seen.
    /// Skipped conversations don't earn anything, and their story choices take the usual path, so nothing pops up afterward.
    func place(startingAt index: Int, level: ConversationLevel?) {
        let topics = SpeakPath.topics(for: language)
        let known = topics.prefix(max(0, min(index, topics.count)))
        var reps = phraseReps
        var passed = passedScenes
        var intros = seenIntros
        var world = life
        for topic in known {
            for phrase in topic.phrases where (reps[phrase.id] ?? 0) < SpeakPath.repsToPass {
                reps[phrase.id] = SpeakPath.repsToPass
            }
            passed.insert(topic.id)
            guard let chapter = StoryPath.chapter(containing: topic, language: language) else { continue }
            intros.insert(chapter.id)
            if !world.rewardedChapters.contains(chapter.id) { world.rewardedChapters.append(chapter.id) }
            // A skipped fork takes its usual path: the people and the job come along, the money doesn't.
            if let decision = LifeCatalog.decision(after: chapter), world.decisions[decision.id] == nil {
                world.decisions[decision.id] = decision.placementDefault
                if let option = decision.options.first(where: { $0.id == decision.placementDefault }) {
                    for id in option.grants where !world.contactIDs.contains(id) { world.contactIDs.append(id) }
                    if let job = option.job { world.job = job; world.jobPay = option.jobPay }
                    if let district = option.district { world.district = district }
                }
            }
            if let id = Contact.grant(for: chapter), !world.contactIDs.contains(id) {
                world.contactIDs.append(id)
            }
        }
        phraseReps = reps
        passedScenes = passed
        seenIntros = intros
        life = world
        if let level { self.level = level }
        placedLanguages.insert(language.rawValue)
    }
}

// MARK: - The screen

/// Shown once per language before the first conversation. Ask, optionally check out loud, then start in the right place.
struct PlacementView: View {
    @EnvironmentObject private var settings: SettingsStore
    /// Set when testing out of the current stage from the journey. Nil means first-time placement.
    var testOutFrom: Int?
    var header: OnboardingHeader?
    var onBack: (() -> Void)?
    var onDone: (() -> Void)?

    private enum Step: Equatable { case ask, offer, check, result }

    @StateObject private var speech = SpeechRecognitionService()
    @State private var step: Step = .ask
    @State private var selfLevel: SelfLevel = .new
    @State private var items: [PlacementItem] = []
    @State private var itemIndex = 0
    @State private var tries = 0
    @State private var blanks = 0
    @State private var lastKnownTopic: Int?
    @State private var missedStages: Set<CurriculumStage> = []
    @State private var feedback: String?
    @State private var listening = false
    @State private var micBlocked = false
    @State private var startIndex = 0
    @State private var showCloudSetup = false

    private var lang: Language { settings.language }
    private var topics: [PathTopic] { SpeakPath.topics(for: lang) }

    /// Where the self-rating alone would start you, for anyone who skips the check. Zero for the first two answers.
    private var selfStart: Int {
        let stage: CurriculumStage
        switch selfLevel {
        case .new, .words: return 0
        case .simple: stage = .dailyLife
        case .confident: stage = .community
        }
        return topics.firstIndex { $0.stage == stage } ?? 0
    }

    var body: some View {
        ZStack {
            Parla.canvas.ignoresSafeArea()

            if step == .ask {
                askPanel
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    switch step {
                    case .ask: EmptyView()
                    case .offer: offerPanel
                    case .check: checkPanel
                    case .result: resultPanel
                    }
                }
                .padding(.horizontal, Parla.gutter)
                .padding(.top, 24)
                .padding(.bottom, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
        .onAppear {
            if testOutFrom != nil { beginCheck() }
            #if DEBUG
            switch ProcessInfo.processInfo.environment["PARLA_STEP"] {
            case "offer": step = .offer
            case "check": beginCheck()
            case "apply": finish(at: Int(ProcessInfo.processInfo.environment["PARLA_INDEX"] ?? "") ?? 6)
            case "result":
                startIndex = Int(ProcessInfo.processInfo.environment["PARLA_INDEX"] ?? "") ?? 6
                step = .result
            default: break
            }
            #endif
        }
        .onDisappear { speech.stopListening(cancel: true) }
        .sheet(isPresented: $showCloudSetup) {
            CloudSpeechSetupSheet(
                language: lang,
                onReady: {
                    showCloudSetup = false
                    beginCheck()
                },
                onCancel: { showCloudSetup = false }
            )
            .environmentObject(settings)
        }
    }

    // MARK: Ask

    private var askHeader: OnboardingHeader? {
        guard var shown = header else { return nil }
        shown.onBack = onBack
        return shown
    }

    private var askPanel: some View {
        OnboardingPage(
            header: askHeader,
            title: "How much \(lang.displayName) do you know?",
            subtitle: "\(settings.character.name) will start where you are."
        ) {
            VStack(spacing: 10) {
                ForEach(SelfLevel.allCases) { option in
                    let on = option == selfLevel
                    Button { selfLevel = option } label: {
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(option.title(lang))
                                    .font(Parla.uiBold(16))
                                    .foregroundStyle(on ? Parla.accentDeep : Parla.ink)
                                if on {
                                    Text(option.detail)
                                        .font(Parla.ui(14))
                                        .foregroundStyle(Parla.muted)
                                }
                            }
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            if on {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(Parla.accent)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 18)
                        .frame(minHeight: 64)
                        .choice(on)
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(option.title(lang)). \(option.detail)")
                    .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
                }
            }
            .animation(.easeOut(duration: 0.15), value: selfLevel)
            if selfLevel != .new {
                Button("Take a short spoken level check") { beginCheck() }
                    .font(Parla.caption(15))
                    .foregroundStyle(Parla.accent)
                    .buttonStyle(QuietButton(alignment: .leading))
                    .padding(.top, -18)
            }
        } footer: {
            Button(onBack == nil ? "Start learning" : "Continue") { finish(at: selfStart) }
                .buttonStyle(PrimaryButton())
            if onBack == nil, testOutFrom == nil, let back = settings.returnLanguage {
                Button("Back to \(back.displayName)") {
                    let previous = lang
                    settings.language = back
                    settings.stopStudying(previous)
                }
                .font(Parla.uiBold(15))
                .foregroundStyle(Parla.muted)
                .buttonStyle(QuietButton())
            }
        }
    }

    // MARK: Offer

    private var offerPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Find your level")
                .font(Parla.display(28))
                .foregroundStyle(Parla.ink)
            Text("Say a few lines out loud, from easy to hard. It stops at the first one you don’t know, and you start right there. Usually about two minutes.")
                .font(Parla.ui(15))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
            Label("You won’t have to sit through what you already know.", systemImage: "info.circle")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button("Start the check") { beginCheck() }
                .buttonStyle(PrimaryButton(tint: Parla.accent))
            if selfStart > 0 {
                Button("Skip the check, start at \(topics[selfStart].stage.title)") { finish(at: selfStart) }
                    .font(Parla.uiBold(15))
                    .foregroundStyle(Parla.ink)
                    .buttonStyle(QuietButton())
                    .frame(maxWidth: .infinity)
            }
            Button("Start from the beginning") { finish(at: 0) }
                .font(Parla.uiBold(15))
                .foregroundStyle(Parla.muted)
                .buttonStyle(QuietButton())
                .frame(maxWidth: .infinity)
        }
    }

    // MARK: Check

    @ViewBuilder
    private var checkPanel: some View {
        if micBlocked {
            VStack(alignment: .leading, spacing: 14) {
                Text("The mic is off")
                    .font(Parla.display(26))
                    .foregroundStyle(Parla.ink)
                Text("The check needs to hear you. Turn on the microphone and speech recognition for Parla in iOS Settings, or start from the beginning.")
                    .font(Parla.ui(15))
                    .foregroundStyle(Parla.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if testOutFrom == nil, selfStart > 0 {
                    Button("Start at \(topics[selfStart].stage.title)") { finish(at: selfStart) }
                        .buttonStyle(PrimaryButton(tint: Parla.accent))
                }
                Button(testOutFrom == nil ? "Start from the beginning" : "Back to the journey") { finish(at: testOutFrom ?? 0) }
                    .buttonStyle(PrimaryButton(filled: !(testOutFrom == nil && selfStart > 0)))
            }
        } else if items.indices.contains(itemIndex) {
            let item = items[itemIndex]
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(testOutFrom == nil ? "Level check" : "Test out")
                        .font(Parla.caption(13))
                        .foregroundStyle(Parla.muted)
                    Spacer()
                    Text("\(itemIndex + 1) of up to \(items.count)")
                        .font(Parla.caption(13))
                        .foregroundStyle(Parla.muted)
                }
                ProgressMeter(done: itemIndex + 1, total: max(items.count, 1))

                VStack(alignment: .leading, spacing: 28) {
                    if !item.phrase.cue.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            LineText(item.phrase.cue, size: 20)
                                .foregroundStyle(Parla.accentDeep)
                            if !item.phrase.cueEnglish.isEmpty {
                                Text(item.phrase.cueEnglish)
                                    .font(Parla.ui(14))
                                    .foregroundStyle(Parla.muted)
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Say it in \(lang.displayName)")
                            .font(Parla.caption(14))
                            .foregroundStyle(Parla.muted)
                        Text(item.phrase.english)
                            .font(Parla.display(30))
                            .foregroundStyle(Parla.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 24)

                HStack(spacing: 8) {
                    Image(systemName: listening ? "waveform" : "mic.slash")
                        .foregroundStyle(listening ? Parla.turn : Parla.faint)
                    Text(speech.transcript.isEmpty ? (listening ? "Listening…" : "Getting the mic ready…") : speech.transcript)
                        .font(Parla.body(speech.transcript, 15))
                        .foregroundStyle(Parla.ink)
                        .lineLimit(3)
                }
                if let feedback {
                    Text(feedback)
                        .font(Parla.uiBold(14))
                        .foregroundStyle(Parla.turn)
                }
                Spacer(minLength: 0)
                Button("I’m done, check it") { speech.commitUtterance() }
                    .buttonStyle(PrimaryButton(tint: Parla.accent))
                    .disabled(!listening)
                Button("I don’t know this one") { stopHere() }
                    .font(Parla.uiBold(15))
                    .foregroundStyle(Parla.muted)
                    .buttonStyle(QuietButton())
                    .frame(maxWidth: .infinity)
            }
        } else {
            ProgressView().tint(Parla.accent).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: Result

    private var resultPanel: some View {
        let skipped = startIndex - (testOutFrom ?? 0)
        let landing = topics.indices.contains(startIndex) ? topics[startIndex] : nil
        let chapter = landing.flatMap { StoryPath.chapter(containing: $0, language: lang) }
        return VStack(alignment: .leading, spacing: 14) {
            Text(skipped > 0 ? "Nice. You skip ahead." : (testOutFrom == nil ? "Start at the beginning" : "Not yet"))
                .font(Parla.display(28))
                .foregroundStyle(Parla.ink)
            Group {
                if skipped > 0, let chapter {
                    Text("You start at “\(chapter.title)”. \(skipped) \(skipped == 1 ? "conversation you already know is" : "conversations you already know are") done.")
                } else if testOutFrom != nil {
                    Text("Keep going with this one. You can test out again any time.")
                } else {
                    Text("The first conversations go quickly if some of it is familiar.")
                }
            }
            .font(Parla.ui(16))
            .foregroundStyle(Parla.muted)
            .fixedSize(horizontal: false, vertical: true)
            if testOutFrom == nil {
                VStack(alignment: .leading, spacing: 6) {
                    Text("How it works")
                        .font(Parla.uiBold(15))
                        .foregroundStyle(Parla.ink)
                    Text("Learn a few lines, practice them out loud, then talk with \(settings.character.name). Each conversation earns a little something for your room.")
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 12)
            }
            Spacer(minLength: 0)
            Button(testOutFrom == nil ? "Continue" : "Back to the journey") { apply() }
                .buttonStyle(PrimaryButton(tint: Parla.accent))
        }
    }

    // MARK: Flow

    private func beginCheck() {
        // Tagalog is heard by OpenAI, so it needs the learner's key and yes first.
        if lang.needsCloudSpeech && !CloudSpeech.isReady {
            showCloudSetup = true
            return
        }
        items = PlacementPlan.items(language: lang, from: testOutFrom ?? 0, oneStage: testOutFrom != nil)
        itemIndex = 0
        lastKnownTopic = nil
        missedStages = []
        withAnimation { step = .check }
        guard !items.isEmpty else { stopHere(); return }
        speech.onUtteranceComplete = { text in
            Task { @MainActor in grade(text) }
        }
        speech.onListenFailed = { _ in
            Task { @MainActor in listening = false }
        }
        Task {
            await speech.requestPermissions(for: lang)
            speech.prepare(for: lang)
            if speech.isAuthorized {
                ask()
            } else {
                micBlocked = true
            }
        }
    }

    private func ask() {
        tries = 0
        blanks = 0
        feedback = nil
        listen()
    }

    private func listen() {
        Task { @MainActor in
            do {
                try await speech.startListening(style: .drill, hints: [], taskHint: .dictation, pace: .sentence)
                listening = true
            } catch {
                listening = false
                feedback = "The mic didn’t start. Tap “I don’t know this one” to finish here."
            }
        }
    }

    private func grade(_ text: String) {
        guard step == .check, items.indices.contains(itemIndex) else { return }
        listening = false
        speech.stopListening(cancel: true)
        let item = items[itemIndex]
        if text.trimmingCharacters(in: .whitespaces).isEmpty {
            blanks += 1
            if blanks < 3 {
                feedback = "Nothing caught. Try again."
                listen()
            } else {
                stopHere()
            }
            return
        }
        let line = SpeechGrade.forSpeaker(item.phrase.line, language: lang)
        // Fluent speakers say things their own way, so the key words are enough here, not the exact sentence.
        let keyWords = SpeechGrade.matches(text, mustHear: item.phrase.mustHear, language: lang)
            && SpeechGrade.genderNote(heard: text, line: line, language: lang) == nil
        if keyWords || SpeechGrade.credits(text, line: line, stems: item.phrase.mustHear, language: lang) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            lastKnownTopic = item.topicIndex
            itemIndex += 1
            if items.indices.contains(itemIndex) {
                ask()
            } else {
                showResult()
            }
        } else if tries == 0 {
            tries += 1
            feedback = "Not quite. One more try. Your own words are fine if they mean the same."
            listen()
        } else {
            skipOrStop()
        }
    }

    /// One line per stage can be missed: a stage is two lines, and one slip shouldn't place a fluent speaker too low.
    private func skipOrStop() {
        let stage = topics[items[itemIndex].topicIndex].stage
        let next = itemIndex + 1
        if !missedStages.contains(stage), items.indices.contains(next), topics[items[next].topicIndex].stage == stage {
            missedStages.insert(stage)
            itemIndex = next
            ask()
        } else {
            stopHere()
        }
    }

    private func stopHere() {
        speech.stopListening(cancel: true)
        listening = false
        showResult()
    }

    private func showResult() {
        let base = testOutFrom ?? 0
        if let known = lastKnownTopic {
            if testOutFrom != nil {
                // Testing out only counts when the whole stage is passed.
                startIndex = itemIndex >= items.count ? min(known + 1, topics.count - 1) : base
            } else {
                startIndex = min(known + 1, max(topics.count - 1, 0))
            }
        } else {
            startIndex = base
        }
        withAnimation { step = .result }
    }

    private func finish(at index: Int) {
        startIndex = index
        apply()
    }

    private func apply() {
        speech.stopListening(cancel: true)
        let level: ConversationLevel?
        if testOutFrom != nil {
            level = nil
        } else if startIndex == 0 {
            level = selfLevel == .new ? .warmup : selfLevel.conversationLevel
        } else {
            switch topics[startIndex].stage {
            case .survive: level = .warmup
            case .dailyLife: level = .beginner
            case .community: level = .intermediate
            case .culture, .debate: level = .advanced
            }
        }
        if testOutFrom == nil, settings.life.backstory == nil {
            settings.chooseBackstory(selfLevel == .new ? .freshStart : .someContext)
        }
        settings.place(startingAt: startIndex, level: level)
        onDone?()
    }
}
