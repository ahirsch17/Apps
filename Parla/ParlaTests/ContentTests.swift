import UIKit
import XCTest
@testable import Parla

final class ContentTests: XCTestCase {
    override func setUp() {
        SpeakPath.playerName = ""
        SpeakPath.playerAge = 0
        SpeakPath.playerHometown = ""
    }

    private func filled(_ text: String) -> Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func testOfferedLanguagesWorkWithoutAKey() {
        XCTAssertEqual(Language.offered.count, 8)
        XCTAssertFalse(Language.offered.contains(.tagalog))
        XCTAssertTrue(Language.offered.allSatisfy { !$0.needsCloudSpeech })
    }

    func testLessonContentForEveryLanguage() {
        var topicIDs = Set<String>()
        for language in Language.allCases {
            let topics = SpeakPath.topics(for: language)
            XCTAssertGreaterThanOrEqual(topics.count, 10, "\(language)")
            var phraseIDs = Set<String>()
            var beatIDs = Set<String>()
            for topic in topics {
                XCTAssertTrue(topicIDs.insert(topic.id).inserted, "duplicate topic \(topic.id)")
                XCTAssertTrue(filled(topic.title), topic.id)
                XCTAssertTrue(filled(topic.situation), topic.id)
                XCTAssertFalse(topic.phrases.isEmpty, topic.id)
                XCTAssertFalse(topic.beats.isEmpty, topic.id)
                // The family dinner replays lines from the family lessons on purpose.
                let replay = FamilyTopics.isDinner(topic)
                XCTAssertEqual(Set(topic.phrases.map(\.id)).count, topic.phrases.count, "duplicate phrase in \(topic.id)")
                XCTAssertEqual(Set(topic.beats.map(\.id)).count, topic.beats.count, "duplicate beat in \(topic.id)")
                for phrase in topic.phrases {
                    XCTAssertTrue(phraseIDs.insert(phrase.id).inserted || replay, "duplicate phrase \(phrase.id)")
                    XCTAssertTrue(filled(phrase.line), "\(phrase.id) line")
                    XCTAssertTrue(filled(phrase.english), "\(phrase.id) english")
                    XCTAssertFalse(phrase.mustHear.isEmpty, "\(phrase.id) mustHear")
                    XCTAssertTrue(phrase.mustHear.allSatisfy(filled), "\(phrase.id) empty token")
                    if filled(phrase.cue) { XCTAssertTrue(filled(phrase.cueEnglish), "\(phrase.id) cueEnglish") }
                    for text in [phrase.line, phrase.english, phrase.cue, phrase.cueEnglish, phrase.tip] {
                        XCTAssertFalse(text.contains("TODO") || text.lowercased().contains("lorem"), phrase.id)
                    }
                }
                for beat in topic.beats {
                    XCTAssertTrue(beatIDs.insert(beat.id).inserted || replay, "duplicate beat \(beat.id)")
                    XCTAssertTrue(filled(beat.ask), "\(beat.id) ask")
                    XCTAssertTrue(filled(beat.askEnglish), "\(beat.id) askEnglish")
                    XCTAssertTrue(filled(beat.coach), "\(beat.id) coach")
                    XCTAssertFalse(beat.accept.isEmpty, "\(beat.id) accept")
                    XCTAssertFalse(topic.replyEnglish(for: beat, language: language).isEmpty, "\(beat.id) reply english")
                }
            }
        }
    }

    func testWelcomeLinesExist() {
        for language in Language.offered {
            let phrases = SpeakPath.topics(for: language).first?.phrases ?? []
            XCTAssertNotNil(phrases.first { $0.id.hasSuffix("-you-hello") && filled($0.cue) }, "\(language)")
            XCTAssertNotNil(phrases.first { $0.id.hasSuffix("-you-name") }, "\(language)")
        }
    }

    func testEveryLessonHasAChapterAndArt() {
        for language in Language.offered {
            Locations.activeLanguage = language
            let chapters = StoryPath.chapters(for: language)
            XCTAssertEqual(Set(chapters.map(\.id)).count, chapters.count, "\(language)")
            for topic in SpeakPath.topics(for: language) {
                XCTAssertNotNil(StoryPath.chapter(containing: topic, language: language), topic.id)
            }
            for chapter in chapters {
                XCTAssertTrue(filled(chapter.title), chapter.id)
                XCTAssertNotNil(UIImage(named: Locations.resolve(chapter.sceneAsset)), "\(chapter.id) \(chapter.sceneAsset)")
            }
        }
        Locations.activeLanguage = .spanish
        for tier in HomeTier.allCases { XCTAssertNotNil(UIImage(named: tier.asset), tier.asset) }
    }

    func testDecisionsAreConsistent() {
        for language in Language.offered {
            for decision in LifeCatalog.decisions(for: language) {
                XCTAssertTrue(decision.options.contains { $0.id == decision.placementDefault }, decision.id)
                XCTAssertGreaterThanOrEqual(decision.options.count, 2, decision.id)
            }
        }
    }
}
