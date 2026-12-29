import XCTest
@testable import Parla

/// A store backed by its own throwaway defaults.
@MainActor
class StoreTestCase: XCTestCase {
    var suite = ""
    var defaults: UserDefaults!

    override func setUp() async throws {
        suite = "parla.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        KeychainService.delete()
        AIDataConsent.set(false)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
        KeychainService.delete()
        AIDataConsent.set(false)
        SpeakPath.playerName = ""
        SpeakPath.playerAge = 0
        SpeakPath.playerHometown = ""
        Locations.activeLanguage = .spanish
    }

    func makeStore() -> SettingsStore { SettingsStore(defaults: defaults, domain: suite) }
}

final class ProgressTests: StoreTestCase {
    func testProgressSurvivesRelaunch() {
        let store = makeStore()
        store.hasSeenWelcome = true
        XCTAssertTrue(store.savePlayerDetails(name: "Maya", age: 24, hometown: "Denver"))
        let topic = SpeakPath.topics(for: .spanish)[0]
        store.completeTopic(topic)
        store.life.money = 75

        let again = makeStore()
        XCTAssertTrue(again.hasSeenWelcome)
        XCTAssertEqual(again.playerName, "Maya")
        XCTAssertEqual(again.playerAge, 24)
        XCTAssertEqual(again.playerHometown, "Denver")
        XCTAssertTrue(again.passedScenes.contains(topic.id))
        XCTAssertEqual(again.reps(for: topic.phrases[0].id), SpeakPath.repsToPass)
        XCTAssertEqual(again.life.money, 75)
        XCTAssertEqual(again.xp, store.xp)
        XCTAssertEqual(again.streak, 1)
    }

    func testEachLanguageKeepsItsOwnProgress() {
        let store = makeStore()
        store.passScene("es-you")
        store.life.money = 40
        store.language = .german
        XCTAssertTrue(store.passedScenes.isEmpty)
        XCTAssertEqual(store.life.money, 0)
        store.passScene("de-you")
        store.language = .spanish
        XCTAssertEqual(store.passedScenes, ["es-you"])
        XCTAssertEqual(store.life.money, 40)

        let again = makeStore()
        XCTAssertEqual(again.summary(for: .german).placesDone, 1)
    }

    func testNewLearnerNeedsOnboarding() {
        XCTAssertTrue(makeStore().needsOnboarding)
        XCTAssertTrue(makeStore().studyLanguages.isEmpty)
    }

    func testHalfFinishedOnboardingStartsOver() {
        // Build 1 could leave someone one step in, with a welcome flag and nothing else.
        let store = makeStore()
        store.hasSeenWelcome = true
        XCTAssertTrue(makeStore().needsOnboarding)
        XCTAssertTrue(store.savePlayerDetails(name: "Maya", age: 24, hometown: "Denver"))
        store.hasBuiltLook = true
        XCTAssertTrue(makeStore().needsOnboarding)

        store.hasSeenWelcome = false
        store.chooseStudyLanguages([.spanish, .german])
        store.place(startingAt: 0, level: .warmup)
        let again = makeStore()
        XCTAssertTrue(again.needsOnboarding)
        XCTAssertEqual(again.studyLanguages, [.spanish, .german])

        again.language = .german
        again.place(startingAt: 0, level: .warmup)
        again.hasSeenWelcome = true
        XCTAssertFalse(makeStore().needsOnboarding)
    }

    func testStudyingSeveralLanguages() {
        let store = makeStore()
        XCTAssertTrue(store.savePlayerDetails(name: "Maya", age: 24, hometown: "Denver"))
        store.chooseStudyLanguages([.german, .italian, .german, .tagalog])
        XCTAssertEqual(store.studyLanguages, [.german, .italian])
        XCTAssertEqual(store.language, .german)
        store.hasSeenWelcome = true
        store.place(startingAt: 0, level: .warmup)
        store.passScene("de-you")

        store.language = .korean
        XCTAssertEqual(store.studyLanguages, [.german, .italian, .korean])
        store.stopStudying(.german)
        store.stopStudying(.korean)
        let again = makeStore()
        XCTAssertEqual(again.myLanguages, [.italian, .korean])
        XCTAssertEqual(again.summary(for: .german).placesDone, 1)
        again.language = .german
        XCTAssertTrue(again.passedScenes.contains("de-you"))
    }

    func testAddingALanguageKeepsTheCurrentOne() {
        let store = makeStore()
        store.hasSeenWelcome = true
        store.language = .german
        XCTAssertEqual(store.myLanguages, [.spanish, .german])
    }

    func testExistingLearnerKeepsProgressWithoutOnboarding() {
        let store = makeStore()
        store.hasSeenWelcome = true
        XCTAssertTrue(store.savePlayerDetails(name: "Maya", age: 24, hometown: "Denver"))
        store.language = .italian
        store.place(startingAt: 2, level: .warmup)
        store.language = .spanish
        store.place(startingAt: 1, level: .warmup)
        defaults.removeObject(forKey: "study.v1")
        defaults.removeObject(forKey: "look.built")

        let again = makeStore()
        XCTAssertFalse(again.needsOnboarding)
        XCTAssertEqual(again.myLanguages, [.spanish, .italian])
        XCTAssertEqual(again.summary(for: .spanish).placesDone, 1)
        XCTAssertEqual(again.summary(for: .italian).placesDone, 2)
    }

    func testTooYoungLearnerStaysInOnboarding() {
        let store = makeStore()
        XCTAssertFalse(store.savePlayerDetails(name: "Sam", age: 12, hometown: "Denver"))
        store.hasSeenWelcome = true
        store.place(startingAt: 0, level: .warmup)
        XCTAssertTrue(makeStore().needsOnboarding)
    }

    func testPhraseRepsAreCapped() {
        let store = makeStore()
        for _ in 0..<6 { store.notePhraseRep("x") }
        XCTAssertEqual(store.reps(for: "x"), SpeakPath.repsToPass)
        XCTAssertEqual(store.xp, 5)
    }

    func testFreeTalkUnlocksAfterFourConversations() {
        let store = makeStore()
        for i in 0..<SpeakPath.scenesBeforeFreeTalk {
            XCTAssertFalse(store.freeTalkUnlocked)
            store.passScene("es-\(i)")
        }
        XCTAssertTrue(store.freeTalkUnlocked)
        XCTAssertFalse(store.deepUnlocked)
    }

    func testLegacyProgressMigratesToSpanish() throws {
        defaults.set(try JSONEncoder().encode(["es-you-hello": 3]), forKey: "phraseReps")
        defaults.set(["es-you"], forKey: "scenes")
        defaults.set(55, forKey: "xp")
        defaults.set("beginner", forKey: "level")
        defaults.set("river", forKey: "playerAvatar")
        defaults.set(true, forKey: "welcome")

        let store = makeStore()
        XCTAssertEqual(store.language, .spanish)
        XCTAssertEqual(store.reps(for: "es-you-hello"), 3)
        XCTAssertTrue(store.passedScenes.contains("es-you"))
        XCTAssertEqual(store.xp, 55)
        XCTAssertEqual(store.level, .beginner)
        XCTAssertEqual(store.playerAvatar, .girlWhiteSlim)
        XCTAssertTrue(store.placedLanguages.contains("es"))
        XCTAssertTrue(store.hasBuiltLook)

        store.flushProgress()
        XCTAssertNotNil(defaults.data(forKey: "progressByLanguage"))
        XCTAssertEqual(makeStore().xp, 55)
    }

    func testPartialSaveStillLoads() {
        defaults.set(Data(#"{"es":{"xp":12}}"#.utf8), forKey: "progressByLanguage")
        let store = makeStore()
        XCTAssertEqual(store.xp, 12)
        XCTAssertTrue(store.passedScenes.isEmpty)
    }

    func testSharedLifeMovesToItsLanguage() {
        defaults.set(Data(#"{"money":-5,"rewardedChapters":["de-ch-1"]}"#.utf8), forKey: "life.v1")
        let store = makeStore()
        XCTAssertTrue(store.life.rewardedChapters.isEmpty)
        store.language = .german
        XCTAssertEqual(store.life.rewardedChapters, ["de-ch-1"])
        XCTAssertEqual(store.life.money, 0)
    }

    func testHiddenLanguageFallsBackToSpanish() {
        defaults.set("fil", forKey: "lang")
        XCTAssertEqual(makeStore().language, .spanish)
    }

    func testPlacementMarksEarlierLessons() {
        let store = makeStore()
        XCTAssertTrue(store.needsPlacement)
        store.place(startingAt: 3, level: .beginner)
        XCTAssertEqual(store.passedScenes.count, 3)
        XCTAssertFalse(store.needsPlacement)
        XCTAssertEqual(store.currentTopic?.id, SpeakPath.topics(for: .spanish)[3].id)
    }

    func testPhrasebookPersists() {
        let book = PhrasebookStore(defaults: defaults)
        XCTAssertTrue(book.add(phrase: "Hola", prompt: "Hello", note: "", language: .spanish, source: .lesson))
        XCTAssertEqual(PhrasebookStore(defaults: defaults).phrases(for: .spanish).count, 1)
    }
}
