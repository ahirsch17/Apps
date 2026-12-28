import XCTest
@testable import Parla

final class SpeechGradingTests: XCTestCase {
    override func setUp() {
        SpeakPath.playerName = ""
        SpeakPath.playerAge = 0
        SpeakPath.playerHometown = ""
        SpeechGrade.speakerFeminine = false
        SpeechGrade.activeLanguage = .spanish
    }

    override func tearDown() { setUp() }

    func testEveryCoachLineIsAccepted() {
        for language in Language.allCases {
            SpeechGrade.activeLanguage = language
            for topic in SpeakPath.topics(for: language) {
                for beat in topic.beats {
                    for option in SpeechGrade.coachOptions(beat.coach) {
                        XCTAssertTrue(SpeechGrade.accepted(option, beat: beat, topic: topic, language: language), "\(beat.id): \(option)")
                        let bare = option.lowercased().replacingOccurrences(of: "-", with: " ").filter { $0.isLetter || $0.isWhitespace || $0.isNumber }
                        XCTAssertTrue(SpeechGrade.accepted(bare, beat: beat, topic: topic, language: language), "\(beat.id) bare: \(bare)")
                    }
                    if !beat.confirmsBack {
                        XCTAssertNotEqual(SpeechGrade.evaluateSceneReply(transcript: beat.ask, beat: beat, topic: topic, language: language), .onTrack, "\(beat.id) accepts parroting")
                    }
                }
                for phrase in topic.phrases {
                    XCTAssertTrue(SpeechGrade.matches(phrase.line, mustHear: phrase.mustHear, language: language), phrase.id)
                }
            }
        }
    }

    func testPersonalizedLessonsStillGrade() {
        SpeakPath.playerName = "Maya"
        SpeakPath.playerAge = 24
        SpeakPath.playerHometown = "Denver"
        for language in Language.offered {
            SpeechGrade.activeLanguage = language
            guard let topic = SpeakPath.topics(for: language).first else { return XCTFail("\(language)") }
            for phrase in topic.phrases {
                XCTAssertTrue(SpeechGrade.matches(phrase.line, mustHear: phrase.mustHear, language: language), phrase.id)
            }
            for beat in topic.beats {
                for option in SpeechGrade.coachOptions(beat.coach) {
                    XCTAssertTrue(SpeechGrade.accepted(option, beat: beat, topic: topic, language: language), "\(beat.id): \(option)")
                }
            }
        }
    }

    func testUnrelatedAnswerIsRejected() {
        let topic = SpeakPath.topics(for: .spanish)[0]
        let beat = topic.beats.last!
        XCTAssertFalse(SpeechGrade.accepted("los elefantes vuelan", beat: beat, topic: topic, language: .spanish))
        XCTAssertFalse(SpeechGrade.matches("", mustHear: topic.phrases[0].mustHear, language: .spanish))
    }

    func testDigitsCreditSpelledOutNumbers() {
        let cases: [(Language, String, String)] = [
            (.spanish, "Tengo 23 años", "Tengo veintitrés años"),
            (.spanish, "Son 45 pesos", "Son cuarenta y cinco pesos"),
            (.portuguese, "Tenho 23 anos", "Tenho vinte e três anos"),
            (.italian, "Ho 28 anni", "Ho ventotto anni"),
            (.german, "Ich bin 23 Jahre alt", "Ich bin dreiundzwanzig Jahre alt"),
        ]
        for (language, heard, line) in cases {
            XCTAssertTrue(SpeechGrade.credits(heard, line: line, language: language), heard)
        }
    }

    func testNamesInOtherScripts() {
        SpeakPath.playerName = "Maya"
        SpeakPath.playerHometown = "Boston"
        XCTAssertTrue(SpeechGrade.credits("Меня зовут Майя", line: "Меня зовут Maya", language: .russian))
        XCTAssertTrue(SpeechGrade.credits("제 이름은 마야예요", line: "제 이름은 Maya이에요", language: .korean))
        XCTAssertTrue(SpeechGrade.credits("我叫玛雅", line: "我叫Maya", language: .mandarin))
        XCTAssertTrue(SpeechGrade.credits("मेरा नाम माया है", line: "मेरा नाम Maya है", language: .hindi))
        XCTAssertFalse(SpeechGrade.credits("Меня зовут", line: "Меня зовут Maya", language: .russian))
    }

    func testAgeWords() {
        XCTAssertEqual(AgeWords.line(21, language: .russian), "Мне двадцать один год")
        XCTAssertEqual(AgeWords.line(23, language: .korean), "저는 스물세 살이에요")
        XCTAssertEqual(AgeWords.line(23, language: .mandarin), "我今年二十三岁")
        XCTAssertEqual(AgeWords.line(23, language: .hindi), "मैं तेईस साल का हूँ")
    }

    func testSpeakerGenderAgreement() {
        SpeechGrade.speakerFeminine = true
        XCTAssertEqual(SpeechGrade.forSpeaker("मैं बीस साल का हूँ", language: .hindi), "मैं बीस साल की हूँ")
        XCTAssertEqual(SpeechGrade.forSpeaker("Вчера я долго работал", language: .russian), "Вчера я долго работала")
        XCTAssertEqual(SpeechGrade.forSpeaker("День всё равно был хороший", language: .russian), "День всё равно был хороший")
    }

    func testKoreanCopula() {
        XCTAssertEqual(PathTopic.koreanCopula("제 이름은 Maya이에요", name: "Maya", language: .korean), "제 이름은 Maya예요")
        XCTAssertEqual(PathTopic.koreanCopula("제 이름은 Jack이에요", name: "Jack", language: .korean), "제 이름은 Jack이에요")
    }

    func testMandarinVoiceSpellsOutNumbers() {
        XCTAssertEqual(NeuralVoiceEngine.spellingOutNumbers("我23岁"), "我二十三岁")
        XCTAssertEqual(NeuralVoiceEngine.spellingOutNumbers("你好"), "你好")
    }
}
