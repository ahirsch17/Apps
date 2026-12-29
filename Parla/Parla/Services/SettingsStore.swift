import Foundation

@MainActor
final class SettingsStore: ObservableObject {
    @Published var language: Language {
        didSet {
            guard !applyingBook, language != oldValue else { return }
            switchLanguage(from: oldValue)
        }
    }
    /// The town you came from this session, so a new one can be backed out of.
    @Published var previousLanguage: Language?

    /// Somewhere to go back to from a town you haven't started: the last one, or any you've been placed in.
    var returnLanguage: Language? {
        // Only a town you've actually started. Onboarding switches away from the default language, which doesn't count.
        let started = { (lang: Language) in lang != self.language && self.placedLanguages.contains(lang.rawValue) }
        if let previousLanguage, started(previousLanguage) { return previousLanguage }
        return Language.offered.first(where: started)
    }

    /// The language the learner already speaks. Guide explanations use it. Saved apart from the per-language books.
    @Published var nativeLanguage: NativeLanguage {
        didSet {
            NativeLanguage.current = nativeLanguage
            save()
        }
    }
    @Published var level: ConversationLevel { didSet { if !applyingBook { save() } } }
    @Published var topic: ConversationTopic { didSet { save() } }
    @Published var apiKey: String {
        didSet {
            keychainError = nil
            if apiKey.isEmpty {
                KeychainService.delete()
                // A new key starts without consent, so sharing with OpenAI is always a fresh choice.
                AIDataConsent.set(false, in: d)
            } else {
                do { try KeychainService.save(apiKey) }
                catch { keychainError = error.localizedDescription }
            }
        }
    }
    @Published var keychainError: String?
    /// Set by "Erase all my data". The app then shows a restart screen, and nothing is written again.
    @Published private(set) var erased = false
    private var erasing = false
    /// Self-insert avatar chosen at welcome.
    @Published var playerAvatar: PlayerAvatar {
        didSet {
            SpeechGrade.speakerFeminine = playerAvatar.gender == .girl
            if !applyingBook { save() }
        }
    }
    @Published var model: String { didSet { save() } }
    @Published var autoSpeak: Bool { didSet { save() } }
    @Published var hasSeenWelcome: Bool { didSet { save() } }
    /// The learner's first name. The lessons say it out loud ("Me llamo Maya").
    @Published var playerName: String {
        didSet {
            SpeakPath.playerName = playerName
            save()
        }
    }
    /// The learner's age in years (0 means not set yet). Spanish lines say it as words.
    @Published var playerAge: Int {
        didSet {
            SpeakPath.playerAge = playerAge
            save()
        }
    }
    /// Where the learner is from, as they'd like to say it. Fills "Soy de…".
    @Published var playerHometown: String {
        didSet {
            SpeakPath.playerHometown = playerHometown
            save()
        }
    }
    /// Set when Back is tapped on the look picker during setup, so the details screen opens again. Not saved.
    @Published var editingDetails = false
    /// Setup asks for these before the lessons, since the lines are built from them.
    var needsPlayerDetails: Bool {
        editingDetails
            || playerName.trimmingCharacters(in: .whitespaces).isEmpty
            || !AgeGate.allows(playerAge)
            || playerHometown.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Saves who the learner is. Refuses and saves nothing when the age is outside the allowed range.
    @discardableResult
    func savePlayerDetails(name: String, age: Int, hometown: String) -> Bool {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let town = hometown.trimmingCharacters(in: .whitespacesAndNewlines)
        guard AgeGate.allows(age), !name.isEmpty, !town.isEmpty else { return false }
        playerName = String(name.prefix(20))
        playerHometown = String(town.prefix(30))
        playerAge = age
        editingDetails = false
        return true
    }

    /// The player's drawn character. Saved as JSON.
    @Published var playerLook: CharacterSpec { didSet { save() } }
    @Published var hasBuiltLook: Bool { didSet { save() } }
    /// Chapter openings already watched.
    @Published var seenIntros: Set<String> { didSet { save() } }
    /// Deep talk ratings and saved vocabulary.
    @Published var deep: DeepProgress { didSet { save() } }
    /// Best warm-up stars per game key (see WarmupGame.key). Never counts toward phrase reps.
    @Published var warmupBest: [String: Int] { didSet { save() } }
    /// Items missed in warm-ups and not yet mastered. Value is right answers in a row since the miss.
    @Published var warmupMissed: [String: Int] { didSet { save() } }
    /// Every language the learner chose to study, in the order they picked them.
    @Published var studyLanguages: [Language] { didSet { save() } }
    /// The learner's languages, always including the one on screen.
    var myLanguages: [Language] {
        studyLanguages.contains(language) ? studyLanguages : [language] + studyLanguages
    }
    /// True until the first setup is finished. Anyone already placed in a language is past it.
    var needsOnboarding: Bool {
        if needsPlayerDetails { return true }
        if !hasSeenWelcome { return true }
        let placed = placedLanguages.contains { Language(rawValue: $0)?.isOffered == true }
        return !placed && passedScenes.isEmpty && phraseReps.isEmpty
    }

    /// Sets the languages being studied and opens the first one.
    func chooseStudyLanguages(_ languages: [Language]) {
        var seen = Set<Language>()
        let chosen = languages.filter { $0.isOffered && seen.insert($0).inserted }
        guard let first = chosen.first else { return }
        studyLanguages = chosen
        if language != first { language = first }
    }

    /// Takes a language off the learner's list. Its progress stays saved.
    func stopStudying(_ lang: Language) {
        guard lang != language else { return }
        studyLanguages = myLanguages.filter { $0 != lang }
    }

    /// Languages whose starting level has been settled, by placement or by choosing to start at the beginning.
    @Published var placedLanguages: Set<String> { didSet { save() } }
    /// Money, home, job, and contacts for the active language. Each language keeps its own in its book.
    @Published var life: LifeState { didSet { if !applyingBook { save() } } }
    /// One-time soft coach on the first Call, not a settings toggle.
    @Published var hasSeenCallCoach: Bool { didSet { save() } }
    @Published var completedLessonIDs: Set<String> { didSet { if !applyingBook { save() } } }
    @Published var xp: Int { didSet { if !applyingBook { save() } } }
    /// Correct spoken repeats for the active language. Three checks a phrase off.
    @Published var phraseReps: [String: Int] { didSet { if !applyingBook { save() } } }
    /// Topic ids whose short conversation was passed, for the active language.
    @Published var passedScenes: Set<String> { didSet { if !applyingBook { save() } } }
    /// One spoken line to try next time. Saved per language. No extra API call to show it.
    @Published var lastCoach: String { didSet { if !applyingBook { save() } } }
    /// Consecutive calendar days with at least one clean practice. Habit cue, not a guilt trip.
    @Published var streak: Int { didSet { if !applyingBook { save() } } }
    @Published var lastPracticeDay: String { didSet { if !applyingBook { save() } } }

    private let d: UserDefaults
    private let domain: String?
    private var books: [String: LanguageProgress] = [:]
    private var applyingBook = false
    static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        // Saved keys must read back the same under any phone calendar, and on days where midnight is skipped for daylight saving.
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        f.isLenient = true
        return f
    }()

    init(defaults: UserDefaults = .standard, domain: String? = Bundle.main.bundleIdentifier) {
        self.d = defaults
        self.domain = domain
        let d = defaults
        let savedLanguage = Language(rawValue: d.string(forKey: "lang") ?? "") ?? .spanish
        let storedLanguage = savedLanguage.isOffered ? savedLanguage : .spanish
        let storedLevel = ConversationLevel(rawValue: d.string(forKey: "level") ?? "") ?? .warmup
        let loaded = Self.loadBooks(from: d, language: storedLanguage, fallbackLevel: storedLevel)
        let active = loaded[storedLanguage.rawValue] ?? LanguageProgress()

        language = storedLanguage
        let storedNative = d.string(forKey: "native.v1").flatMap(NativeLanguage.init(rawValue:)) ?? .deviceDefault
        nativeLanguage = storedNative
        NativeLanguage.current = storedNative
        level = ConversationLevel(rawValue: active.level) ?? storedLevel
        topic = ConversationTopic(rawValue: d.string(forKey: "topic") ?? "") ?? .freeform
        model = d.string(forKey: "model") ?? "gpt-4o-mini"
        autoSpeak = d.object(forKey: "autoSpeak") as? Bool ?? true
        hasSeenWelcome = d.bool(forKey: "welcome")
        let storedName = d.string(forKey: "player.name") ?? ""
        playerName = storedName
        SpeakPath.playerName = storedName
        let storedAge = d.integer(forKey: "player.age")
        playerAge = storedAge
        SpeakPath.playerAge = storedAge
        let storedTown = d.string(forKey: "player.from") ?? ""
        playerHometown = storedTown
        SpeakPath.playerHometown = storedTown
        warmupBest = d.data(forKey: "warmup.v1").flatMap { try? JSONDecoder().decode([String: Int].self, from: $0) } ?? [:]
        warmupMissed = d.data(forKey: "warmup.missed.v1").flatMap { try? JSONDecoder().decode([String: Int].self, from: $0) } ?? [:]
        deep = d.data(forKey: "deep.v1").flatMap { try? JSONDecoder().decode(DeepProgress.self, from: $0) } ?? DeepProgress()
        var books = loaded
        if let own = loaded[storedLanguage.rawValue]?.life {
            life = own
        } else {
            // Before towns were per language, one shared life was saved. It belongs to the language its chapters came from.
            let shared = d.data(forKey: "life.v1").flatMap { try? JSONDecoder().decode(LifeState.self, from: $0) }
            let owner = shared?.rewardedChapters.first.flatMap { id in Language.allCases.first { id.hasPrefix("\($0.rawValue)-") } } ?? storedLanguage
            if let shared, owner != storedLanguage, books[owner.rawValue]?.life == nil {
                var book = books[owner.rawValue] ?? LanguageProgress()
                book.life = shared
                books[owner.rawValue] = book
                life = LifeState()
            } else {
                life = shared ?? LifeState()
            }
        }
        hasSeenCallCoach = d.bool(forKey: "callCoach")
        completedLessonIDs = Set(d.stringArray(forKey: "lessons") ?? [])
        let storedAvatar = PlayerAvatar.migrated(from: d.string(forKey: "playerAvatar"))
        playerAvatar = storedAvatar
        SpeechGrade.speakerFeminine = storedAvatar.gender == .girl
        SpeechGrade.activeLanguage = storedLanguage
        Locations.activeLanguage = storedLanguage
        var storedLook: CharacterSpec
        if let data = d.data(forKey: "look.v1"), let saved = try? JSONDecoder().decode(CharacterSpec.self, from: data) {
            storedLook = saved
            hasBuiltLook = d.bool(forKey: "look.built")
        } else {
            storedLook = .preset(for: storedAvatar)
            // Anyone who already finished Welcome keeps their starting look. New players build one.
            hasBuiltLook = d.bool(forKey: "welcome")
        }
        if storedLook.art == nil {
            storedLook.art = ArtLook.closest(to: storedLook, gender: storedAvatar.gender).prefix
        }
        playerLook = storedLook
        seenIntros = Set(d.stringArray(forKey: "intros.v1") ?? [])
        if let placed = d.stringArray(forKey: "placed.v1") {
            placedLanguages = Set(placed)
        } else {
            // Anyone already learning keeps their place in every language they've started. The rest get placed.
            placedLanguages = Set(loaded.filter { !$0.value.passedScenes.isEmpty || !$0.value.phraseReps.isEmpty }.map(\.key))
        }
        let savedStudy = (d.stringArray(forKey: "study.v1") ?? []).compactMap(Language.init(rawValue:)).filter(\.isOffered)
        if d.object(forKey: "study.v1") != nil {
            studyLanguages = savedStudy
        } else {
            // Learners from before this list existed keep every language they've started.
            let started = loaded.filter { !$0.value.passedScenes.isEmpty || !$0.value.phraseReps.isEmpty }.map(\.key)
            let known = Set(started + (d.stringArray(forKey: "placed.v1") ?? []) + [storedLanguage.rawValue])
            let others = Language.offered.filter { known.contains($0.rawValue) && $0 != storedLanguage }
            studyLanguages = (d.bool(forKey: "welcome") || !started.isEmpty) ? [storedLanguage] + others : []
        }
        xp = active.xp
        phraseReps = active.phraseReps
        passedScenes = Set(active.passedScenes)
        lastCoach = active.lastCoach
        streak = active.streak
        lastPracticeDay = active.lastPracticeDay
        self.books = books
        apiKey = KeychainService.load() ?? ""
        refreshStreakIfBroken()
    }

    private func switchLanguage(from old: Language) {
        previousLanguage = old
        applyingBook = true
        books[old.rawValue] = capture(into: books[old.rawValue])
        let next = books[language.rawValue] ?? LanguageProgress()
        SpeechGrade.activeLanguage = language
        Locations.activeLanguage = language
        // Every language is its own town: its own money, home and people.
        life = next.life ?? LifeState()
        phraseReps = next.phraseReps
        passedScenes = Set(next.passedScenes)
        xp = next.xp
        lastCoach = next.lastCoach
        // The streak is yours, not the town's: practicing any language keeps it going.
        level = ConversationLevel(rawValue: next.level) ?? .warmup
        applyingBook = false
        if hasSeenWelcome, language.isOffered {
            var list = studyLanguages
            if !list.contains(old), old.isOffered { list.insert(old, at: 0) }
            if !list.contains(language) { list.append(language) }
            if list != studyLanguages { studyLanguages = list }
        }
        refreshStreakIfBroken()
        save()
    }

    /// Snapshot of the fields currently on screen. `language` may already be the new one, so callers pass the book to update.
    private func capture(into existing: LanguageProgress?) -> LanguageProgress {
        var book = existing ?? LanguageProgress()
        book.phraseReps = phraseReps
        book.passedScenes = Array(passedScenes).sorted()
        book.level = level.rawValue
        book.xp = xp
        book.lastCoach = lastCoach
        book.streak = streak
        book.lastPracticeDay = lastPracticeDay
        book.life = life
        return book
    }

    var todayKey: String { Self.dayFormatter.string(from: Date()) }

    /// If they skipped a day, drop the streak so the number stays honest.
    func refreshStreakIfBroken() {
        guard !lastPracticeDay.isEmpty else { return }
        let cal = Calendar.current
        guard let last = Self.dayFormatter.date(from: lastPracticeDay) else { return }
        let gap = cal.dateComponents([.day], from: cal.startOfDay(for: last), to: cal.startOfDay(for: Date())).day ?? 0
        if gap > 1 + life.perks.streakGrace, streak != 0 {
            applyingBook = true
            streak = 0
            applyingBook = false
        }
    }

    /// Call after any clean practice moment. Builds a light daily habit cue.
    func markPracticedToday() {
        let today = todayKey
        if lastPracticeDay == today { return }
        let cal = Calendar.current
        if let last = Self.dayFormatter.date(from: lastPracticeDay),
           let gap = cal.dateComponents([.day], from: cal.startOfDay(for: last), to: cal.startOfDay(for: Date())).day,
           gap >= 1, gap <= 1 + life.perks.streakGrace {
            streak += 1
        } else {
            streak = 1
        }
        lastPracticeDay = today
    }

    var practicedToday: Bool { lastPracticeDay == todayKey }

    var streakLabel: String {
        if practicedToday, streak > 0 { return "\(streak)-day streak" }
        if streak > 0 { return "\(streak)-day streak. Practice today to keep it." }
        return "No streak yet"
    }

    /// Relationship with the guide, driven by scenes passed.
    var relationshipStage: CharacterStage {
        let n = passedScenes.count
        if n >= 5 { return .ally }
        if n >= 2 { return .friend }
        return .stranger
    }

    var relationshipLabel: String {
        let name = character.name
        switch relationshipStage {
        case .stranger: return "\(name) is still a stranger"
        case .friend: return "\(name) is becoming a friend"
        case .ally: return "\(name) is your ally"
        }
    }

    /// Nil once every chapter is done.
    var currentChapter: StoryChapter? {
        guard let topic = currentTopic else { return nil }
        return StoryPath.chapter(containing: topic, language: language)
    }

    /// The chapter the story is at: the current one, or the last once the course is done.
    var storyChapter: StoryChapter? {
        currentChapter ?? StoryPath.chapters(for: language).last
    }

    /// Once every chapter is done, you repeat old conversations. Each one goes back to the next chapter in order, then starts over.
    var reviewTopic: PathTopic? {
        let passed = SpeakPath.topics(for: language).filter { passedScenes.contains($0.id) }
        guard !passed.isEmpty else { return nil }
        return passed[life.reviewsDone % passed.count]
    }

    func chapterLocked(_ chapter: StoryChapter) -> Bool {
        topicLocked(chapter.topic)
    }

    var journeyFraction: Double {
        let topics = SpeakPath.topics(for: language)
        guard !topics.isEmpty else { return 0 }
        return min(1, Double(passedScenes.count) / Double(topics.count))
    }

    /// A running score that climbs with clean practice.
    var confidence: Int {
        let phraseXP = phraseReps.values.reduce(0, +) * 2
        let sceneXP = passedScenes.count * 18
        let topicIDs = Set(SpeakPath.topics(for: language).map(\.id))
        let tenseKey = language == .spanish ? "tense" : "tense.\(language.rawValue)"
        let warmupXP = warmupBest.filter { key, _ in
            key == tenseKey || topicIDs.contains(String(key.split(separator: ".", maxSplits: 1).last ?? ""))
        }.values.reduce(0, +) * 3
        return phraseXP + sceneXP + warmupXP + min(streak, 30)
    }

    func chapterBeatLabel(for chapter: StoryChapter) -> String {
        let p = phraseProgress(for: chapter.topic)
        if passedScenes.contains(chapter.topic.id) { return "Place unlocked" }
        if phrasesReady(chapter.topic) { return "Ready to talk. Finish the scene" }
        if p.done == 0 { return "First lines with \(character.name)" }
        if p.done < p.total / 2 { return "Warming up · \(p.done)/\(p.total) lines" }
        return "Most lines in · \(p.done)/\(p.total) lines"
    }

    func rememberCoach(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        lastCoach = String(trimmed.prefix(180))
    }

    /// Lines they have already checked off, so a call stays inside what they can say.
    var spokenSoFar: String {
        let lines = SpeakPath.topics(for: language)
            .flatMap(\.phrases)
            .filter { reps(for: $0.id) >= SpeakPath.repsToPass }
            .map(\.line)
        if lines.isEmpty { return "Nothing checked off yet. Greet them and ask one very short question." }
        return lines.joined(separator: "; ")
    }

    func reps(for phraseID: String) -> Int {
        min(SpeakPath.repsToPass, phraseReps[phraseID] ?? 0)
    }

    /// Records one clean repeat. Returns the new count, capped at the check-off line.
    @discardableResult
    func notePhraseRep(_ phraseID: String) -> Int {
        markPracticedToday()
        let current = phraseReps[phraseID] ?? 0
        guard current < SpeakPath.repsToPass else { return current }
        let next = current + 1
        phraseReps[phraseID] = next
        if next == SpeakPath.repsToPass { xp += 5 }
        markPracticedToday()
        return next
    }

    func phrasesReady(_ topic: PathTopic) -> Bool {
        topic.phrases.allSatisfy { reps(for: $0.id) >= SpeakPath.repsToPass }
    }

    /// First topic whose scene hasn't been passed, in the active language. Passing the scene finishes the topic.
    var currentTopic: PathTopic? {
        SpeakPath.topics(for: language).first { !passedScenes.contains($0.id) }
    }

    func topicLocked(_ topic: PathTopic) -> Bool {
        // A lesson you've passed stays open even when new ones are added ahead of it.
        if passedScenes.contains(topic.id) { return false }
        let topics = SpeakPath.topics(for: language)
        guard let idx = topics.firstIndex(where: { $0.id == topic.id }), idx > 0 else { return false }
        return !passedScenes.contains(topics[idx - 1].id)
    }


    var freeTalkUnlocked: Bool { passedScenes.count >= SpeakPath.scenesBeforeFreeTalk }

    /// Deep talk opens once every scripted topic in the active language is passed.
    var deepUnlocked: Bool {
        let topics = SpeakPath.topics(for: language)
        return !topics.isEmpty && topics.allSatisfy { passedScenes.contains($0.id) }
    }

    /// Scopes deep-talk topic IDs by language (keeping legacy unprefixed Spanish keys).
    func deepKey(_ topicID: String) -> String {
        language == .spanish ? topicID : "\(language.rawValue).\(topicID)"
    }

    /// Silent warm-up result. Pays the XP the round earned, plus a bonus for beating the best stars on this game.
    /// Never touches phrase reps.
    @discardableResult
    func recordWarmup(key: String, correct: Int, total: Int, earned: Int) -> WarmupResult {
        let stars = WarmupBank.stars(correct: correct, total: total)
        let previous = warmupBest[key] ?? 0
        let improved = stars > previous && stars > 0
        warmupBest[key] = max(previous, stars)
        let bonus = improved ? WarmupBank.newBestBonus : 0
        let boost = Int((Double(earned) * Double(life.perks.warmupBoostPercent) / 100).rounded())
        let paid = earned + bonus + boost
        xp += paid
        if correct > 0 { markPracticedToday() }
        return WarmupResult(stars: stars, improved: improved, xpEarned: paid)
    }

    /// Called on every warm-up answer, so progress is kept even if the learner leaves mid-round.
    /// Returns true when this answer cleared a due item (the moment a missed line is mastered).
    @discardableResult
    func noteWarmupAnswer(itemID: String, correct: Bool) -> Bool {
        let before = warmupMissed[itemID]
        warmupMissed[itemID] = WarmupBank.updatedMiss(before, correct: correct)
        return before != nil && warmupMissed[itemID] == nil
    }

    /// Missed items this game should review in this place. Phrase games share ids, so a miss in one carries over to the others.
    /// True while a phrase is missed and not yet mastered. Shared by warm-ups and the speaking drill.
    func isDue(_ itemID: String) -> Bool {
        warmupMissed[itemID] != nil
    }

    /// Due phrases in this place.
    func dueItemIDs(in topic: PathTopic) -> Set<String> {
        Set(warmupMissed.keys).intersection(topic.phrases.map(\.id))
    }

    /// Only items this game can actually ask, so the "to review" count matches the round.
    func reviewIDs(for game: WarmupGame, topic: PathTopic) -> Set<String> {
        let scope: Set<String>
        switch game {
        case .tense:
            let prefix = language == .spanish ? "tense-" : "tense-\(language.rawValue)-"
            scope = Set(WarmupBank.tenseItems(for: language).map { "\(prefix)\($0.id)" })
        default:
            scope = Set(WarmupBank.questions(for: game, topic: topic, language: language).map(\.itemID))
        }
        return Set(warmupMissed.keys).intersection(scope)
    }

    /// Keeps the best rating per topic. An unrated attempt never replaces a real one.
    func recordDeep(topicID: String, rating: String, passed: Bool) {
        let key = deepKey(topicID)
        var next = deep
        if DeepTalk.rank(rating) > DeepTalk.rank(next.ratings[key] ?? "") {
            next.ratings[key] = rating
        }
        if passed {
            next.passed.insert(key)
            next.finishReached = true
        }
        if next != deep { deep = next }
    }

    /// Keeps the tutor's useful phrases for review. Capped so the list stays short enough to scan.
    func recordDeepVocab(_ phrases: [KeyPhrase]) {
        var vocab = deep.vocab
        for item in phrases {
            let text = item.phrase.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { continue }
            let entry = item.meaning.map { "\(text): \($0)" } ?? text
            if !vocab.contains(entry) { vocab.append(entry) }
        }
        // Keep the newest phrases; the saved list is for review, not an archive.
        if vocab.count > 200 { vocab.removeFirst(vocab.count - 200) }
        if vocab != deep.vocab { deep.vocab = vocab }
    }


    /// How hard Talk and Chat should be, from the lines actually checked off.
    var dialogueLevel: ConversationLevel {
        let known = SpeakPath.topics(for: language)
            .flatMap(\.phrases)
            .filter { reps(for: $0.id) >= SpeakPath.repsToPass }
            .count
        if known < 6 { return .warmup }
        if known < 14 { return .beginner }
        if known < 22 { return .intermediate }
        return .advanced
    }

    /// The easier of the measured level and the level chosen in Settings.
    var talkLevel: ConversationLevel {
        let order: [ConversationLevel] = [.warmup, .beginner, .intermediate, .advanced]
        guard let measured = order.firstIndex(of: dialogueLevel),
              let chosen = order.firstIndex(of: level) else { return dialogueLevel }
        return order[min(measured, chosen)]
    }

    /// How many of their turns a hands-free talk runs before it closes.
    var turnBudget: Int {
        switch talkLevel {
        case .warmup: return 4
        case .beginner: return 6
        case .intermediate: return 8
        case .advanced: return 12
        }
    }

    /// The end of a session: the scene is passed and its lines count as learned.
    func completeTopic(_ topic: PathTopic) {
        var reps = phraseReps
        for phrase in topic.phrases where (reps[phrase.id] ?? 0) < SpeakPath.repsToPass {
            reps[phrase.id] = SpeakPath.repsToPass
        }
        phraseReps = reps
        passScene(topic.id)
    }

    func passScene(_ topicID: String) {
        guard !passedScenes.contains(topicID) else { return }
        passedScenes.insert(topicID)
        xp += 30
        markPracticedToday()
        if passedScenes.count >= 6 { bumpLevel(to: .intermediate) }
        else if passedScenes.count >= 3 { bumpLevel(to: .beginner) }
    }

    /// Phrases ready vs remaining for the current topic, used for clear progress labels.
    func phraseProgress(for topic: PathTopic) -> (done: Int, total: Int) {
        let total = topic.phrases.count
        let done = topic.phrases.filter { reps(for: $0.id) >= SpeakPath.repsToPass }.count
        return (done, total)
    }

    func cleanAnswerProgress(for topic: PathTopic) -> (done: Int, total: Int) {
        let total = max(topic.phrases.count * SpeakPath.repsToPass, 1)
        let done = topic.phrases.reduce(0) { $0 + reps(for: $1.id) }
        return (done, total)
    }

    func nextAction(for topic: PathTopic) -> String {
        if passedScenes.contains(topic.id) { return "Familiar. Practice will move on" }
        if phrasesReady(topic) { return "Phrases ready. Finish the short conversation" }
        let left = topic.phrases.filter { reps(for: $0.id) < SpeakPath.repsToPass }.count
        return "\(left) phrase\(left == 1 ? "" : "s") left · \(SpeakPath.repsToPass) clean answers each"
    }

    private func bumpLevel(to new: ConversationLevel) {
        let order: [ConversationLevel] = [.warmup, .beginner, .intermediate, .advanced]
        guard let current = order.firstIndex(of: level), let next = order.firstIndex(of: new), next > current else { return }
        level = new
    }

    var hasAPIKey: Bool { !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    /// OpenAI is only used with a key and the learner's explicit consent.
    var canUseAI: Bool { hasAPIKey && AIDataConsent.isGranted(in: d) }
    var character: TutorCharacter { .forLanguage(language) }

    func completeLesson(_ id: String) {
        guard !completedLessonIDs.contains(id) else { return }
        completedLessonIDs.insert(id)
        xp += 20
    }

        struct LanguageSummary {
        var started: Bool
        var placesDone: Int
        var money: Int
        var home: HomeTier
    }

    /// What you have in each language, for the language switcher.
    func summary(for lang: Language) -> LanguageSummary {
        if lang == language {
            return LanguageSummary(started: true, placesDone: passedScenes.count, money: life.money, home: life.homeTier)
        }
        // A town only counts as started once you've placed into it or practiced there. Onboarding can leave an empty one behind.
        guard let book = books[lang.rawValue],
              placedLanguages.contains(lang.rawValue) || !book.passedScenes.isEmpty || !book.phraseReps.isEmpty else {
            return LanguageSummary(started: false, placesDone: 0, money: 0, home: .rentedRoom)
        }
        let world = book.life ?? LifeState()
        return LanguageSummary(started: true, placesDone: book.passedScenes.count, money: world.money, home: world.homeTier)
    }

    /// Writes every saved field to disk now. Called when the app leaves the foreground so a force-quit can't lose progress.
    func flushProgress() {
        save()
    }

    /// Removes everything Parla keeps on this iPhone: progress, details, look, money and home, settings and the key.
    /// Nothing is sent anywhere. The app shows a restart screen afterward, so no old state can be saved back.
    func eraseEverything() {
        erasing = true
        if let domain {
            d.removePersistentDomain(forName: domain)
        }
        KeychainService.delete()
        VoiceLibrary.shared.eraseAll()
        let fm = FileManager.default
        let leftovers = [fm.temporaryDirectory] + fm.urls(for: .cachesDirectory, in: .userDomainMask)
        for folder in leftovers {
            for item in (try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? [] {
                try? fm.removeItem(at: item)
            }
        }
        URLCache.shared.removeAllCachedResponses()
        HTTPCookieStorage.shared.removeCookies(since: .distantPast)
        erased = true
    }

    private func save() {
        guard !erasing else { return }
        d.set(language.rawValue, forKey: "lang")
        d.set(nativeLanguage.rawValue, forKey: "native.v1")
        d.set(level.rawValue, forKey: "level")
        d.set(topic.rawValue, forKey: "topic")
        d.set(model, forKey: "model")
        d.set(autoSpeak, forKey: "autoSpeak")
        d.set(hasSeenWelcome, forKey: "welcome")
        d.set(playerName, forKey: "player.name")
        d.set(playerAge, forKey: "player.age")
        d.set(playerHometown, forKey: "player.from")
        d.set(hasBuiltLook, forKey: "look.built")
        d.set(Array(seenIntros).sorted(), forKey: "intros.v1")
        d.set(Array(placedLanguages).sorted(), forKey: "placed.v1")
        d.set(studyLanguages.map(\.rawValue), forKey: "study.v1")
        if let lookData = try? JSONEncoder().encode(playerLook) {
            d.set(lookData, forKey: "look.v1")
        }
        if let warmupData = try? JSONEncoder().encode(warmupBest) {
            d.set(warmupData, forKey: "warmup.v1")
        }
        if let missedData = try? JSONEncoder().encode(warmupMissed) {
            d.set(missedData, forKey: "warmup.missed.v1")
        }
        if let deepData = try? JSONEncoder().encode(deep) {
            d.set(deepData, forKey: "deep.v1")
        }
        if let lifeData = try? JSONEncoder().encode(life) {
            d.set(lifeData, forKey: "life.v1")
        }
        d.set(hasSeenCallCoach, forKey: "callCoach")
        d.set(Array(completedLessonIDs), forKey: "lessons")
        d.set(playerAvatar.rawValue, forKey: "playerAvatar")
        books[language.rawValue] = capture(into: books[language.rawValue])
        if let data = try? JSONEncoder().encode(books) {
            d.set(data, forKey: "progressByLanguage")
        }
    }

    private static func loadBooks(from d: UserDefaults, language: Language, fallbackLevel: ConversationLevel) -> [String: LanguageProgress] {
        if let data = d.data(forKey: "progressByLanguage"),
           let decoded = try? JSONDecoder().decode([String: LanguageProgress].self, from: data) {
            return decoded
        }
        var legacyReps: [String: Int] = [:]
        if let data = d.data(forKey: "phraseReps"),
           let decoded = try? JSONDecoder().decode([String: Int].self, from: data) {
            legacyReps = decoded
        }
        let legacyScenes = d.stringArray(forKey: "scenes") ?? []
        var books: [String: LanguageProgress] = [:]
        var spanish = LanguageProgress()
        spanish.phraseReps = legacyReps
        spanish.passedScenes = legacyScenes
        spanish.level = d.string(forKey: "level") ?? fallbackLevel.rawValue
        spanish.xp = d.integer(forKey: "xp")
        books["es"] = spanish
        if language != .spanish, books[language.rawValue] == nil {
            books[language.rawValue] = LanguageProgress(level: fallbackLevel.rawValue)
        }
        return books
    }
}

struct LanguageProgress: Codable, Equatable {
    var phraseReps: [String: Int] = [:]
    var passedScenes: [String] = []
    var level: String = ConversationLevel.warmup.rawValue
    var xp: Int = 0
    var lastCoach: String = ""
    var streak: Int = 0
    var lastPracticeDay: String = ""
    /// Money and home in this language. Nil for a language that hasn't been started.
    var life: LifeState?

    init(level: String = ConversationLevel.warmup.rawValue) {
        self.level = level
    }

    enum CodingKeys: String, CodingKey {
        case phraseReps, passedScenes, level, xp, lastCoach, streak, lastPracticeDay, life
    }

    /// Fields added later are missing from older saves. Each one falls back, so an old save still loads.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        phraseReps = try c.decodeIfPresent([String: Int].self, forKey: .phraseReps) ?? [:]
        passedScenes = try c.decodeIfPresent([String].self, forKey: .passedScenes) ?? []
        level = try c.decodeIfPresent(String.self, forKey: .level) ?? ConversationLevel.warmup.rawValue
        xp = try c.decodeIfPresent(Int.self, forKey: .xp) ?? 0
        lastCoach = try c.decodeIfPresent(String.self, forKey: .lastCoach) ?? ""
        streak = try c.decodeIfPresent(Int.self, forKey: .streak) ?? 0
        lastPracticeDay = try c.decodeIfPresent(String.self, forKey: .lastPracticeDay) ?? ""
        life = try? c.decodeIfPresent(LifeState.self, forKey: .life)
    }
}
