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

    private func passes(_ heard: String, _ line: String, _ language: Language, file: StaticString = #filePath, at: UInt = #line) {
        SpeechGrade.activeLanguage = language
        XCTAssertTrue(SpeechGrade.credits(heard, line: line, language: language), "\(heard) should pass for \(line)", file: file, line: at)
    }

    private func fails(_ heard: String, _ line: String, _ language: Language, file: StaticString = #filePath, at: UInt = #line) {
        SpeechGrade.activeLanguage = language
        XCTAssertFalse(SpeechGrade.credits(heard, line: line, language: language), "\(heard) should fail for \(line)", file: file, line: at)
    }

    func testReportedAgeLineIsAccepted() {
        SpeakPath.playerName = "Maya"
        SpeakPath.playerAge = 22
        SpeakPath.playerHometown = "Denver"
        guard let topic = SpeakPath.topics(for: .spanish).first,
              let index = topic.phrases.firstIndex(where: { $0.id == "es-you-age" }) else { return XCTFail("age card missing") }
        let card = topic.phrases[index]
        XCTAssertEqual(card.line, "Tengo veintidós años")
        let others = topic.phrases.indices.filter { $0 != index }.map { topic.phrases[$0] }
        let decoys = others.flatMap { SpeechGrade.words($0.line, language: .spanish) }.filter { $0.count >= 4 }
        for heard in ["Tengo veintidós años", "tengo veintidos anos", "Tengo 22 años", "Tengo 22 años.", "Tengo veinti dós años",
                      "Tengo veinte y dos años", "Eh, tengo veintidós años", "Tengo twenty two años", "Tengo baintidós años"] {
            XCTAssertTrue(SpeechGrade.credits(heard, line: card.line, stems: card.mustHear, decoys: decoys,
                                              decoyStems: others.flatMap(\.mustHear), language: .spanish), heard)
        }
        for heard in ["Tengo", "veintidós años", "Tengo 22", "Tengo veinte años", "Tengo 23 años", "Tengo años", "Me llamo Maya"] {
            XCTAssertFalse(SpeechGrade.credits(heard, line: card.line, stems: card.mustHear, decoys: decoys,
                                               decoyStems: others.flatMap(\.mustHear), language: .spanish), heard)
        }
        XCTAssertTrue(SpeechGrade.isUnfinished("Tengo", line: card.line, language: .spanish))
        XCTAssertTrue(SpeechGrade.isUnfinished("Tengo 22", line: card.line, language: .spanish))
        XCTAssertFalse(SpeechGrade.isUnfinished("Tengo 22 años", line: card.line, language: .spanish))
        XCTAssertFalse(SpeechGrade.isUnfinished("Hola", line: card.line, language: .spanish))
    }

    func testEveryAgeGradesAsDigits() {
        let formats: [Language: (String, String)] = [
            .spanish: ("Tengo ", " años"), .german: ("Ich bin ", " Jahre alt"), .italian: ("Ho ", " anni"),
            .portuguese: ("Tenho ", " anos"), .korean: ("저는 ", "살이에요"), .hindi: ("मैं ", " साल का हूँ"),
            .mandarin: ("我今年", "岁"), .russian: ("Мне ", " "),
        ]
        for language in Language.offered where language != .tagalog {
            guard let (head, tail) = formats[language] else { XCTFail("no format for \(language)"); continue }
            for age in stride(from: 13, through: 70, by: 1) {
                guard let line = AgeWords.line(age, language: language) else { XCTFail("\(language) \(age)"); continue }
                let suffix = language == .russian ? " " + String(line.split(separator: " ").last!) : tail
                passes("\(head)\(age)\(suffix)", line, language)
                passes(line.lowercased(), line, language)
                fails("\(head)\(age + 1)\(suffix)", line, language)
            }
        }
    }

    func testPricesGradeFromDigitsAndSymbols() {
        let cases: [(Language, String, String, String)] = [
            (.spanish, "¿Treinta y dos euros?", "32 euros", "€42"),
            (.spanish, "¿Treinta y dos euros?", "€32", "€3"),
            (.spanish, "¿Cien euros?", "100 €", "110 €"),
            (.german, "Zweiunddreißig Euro?", "32 €", "33 €"),
            (.german, "Hundert Euro?", "€100", "€200"),
            (.italian, "Trentadue euro?", "€32", "€23"),
            (.italian, "Cento euro?", "100 euro", "200 euro"),
            (.portuguese, "Trinta e dois reais?", "R$ 32", "R$ 42"),
            (.portuguese, "Duzentos reais?", "200 reais", "300 reais"),
            (.korean, "삼만 이천 원요?", "32,000원요?", "42,000원요?"),
            (.korean, "삼만 이천 원요?", "3만 2천 원요?", "3만 원요?"),
            (.hindi, "बत्तीस रुपये?", "32 रुपये", "42 रुपये"),
            (.hindi, "सौ रुपये?", "₹100", "₹200"),
            (.mandarin, "三十二块？", "32块", "42块"),
            (.mandarin, "一百块？", "¥100", "¥200"),
            (.russian, "Тридцать два рубля?", "32 ₽", "42 ₽"),
            (.russian, "Сто рублей?", "100 рублей", "200 рублей"),
        ]
        for (language, line, good, bad) in cases {
            passes(good, line, language)
            fails(bad, line, language)
        }
        XCTAssertTrue(SpeechGrade.matches("€32", mustHear: ["trentadue", "euro"], language: .italian))
        XCTAssertTrue(SpeechGrade.matches("32元", mustHear: ["三十", "二", "块"], language: .mandarin))
    }

    func testClockTimesGradeAsDigits() {
        let cases: [(Language, String, String, String)] = [
            (.spanish, "Son las dos", "Son las 2:00", "Son las 3:00"),
            (.spanish, "Son las tres y media", "Son las 3:30", "Son las 3:00"),
            (.spanish, "Son las cuatro y cuarto", "Son las 4:15", "Son las 5:15"),
            (.german, "Es ist zwei Uhr", "Es ist 2:00 Uhr", "Es ist 3:00 Uhr"),
            (.german, "Es ist halb sechs", "Es ist 5:30", "Es ist 6:30"),
            (.italian, "Sono le tre e mezza", "Sono le 3.30", "Sono le 4.30"),
            (.italian, "Alle sette", "Alle 7", "Alle 8"),
            (.portuguese, "São duas", "São 2", "São 3"),
            (.portuguese, "São três e meia", "São 3:30", "São 4:30"),
            (.korean, "두 시예요", "2시예요", "3시예요"),
            (.korean, "세 시 반이에요", "3시 반이에요", "4시 반이에요"),
            (.hindi, "दो बजे हैं", "2 बजे हैं", "3 बजे हैं"),
            (.hindi, "साढ़े तीन बजे", "3:30", "4:30"),
            (.mandarin, "两点了", "2点了", "3点了"),
            (.mandarin, "三点半", "3:30", "4:30"),
            (.russian, "Два часа", "2 часа", "3 часа"),
            (.russian, "Половина шестого", "5:30", "6:30"),
            (.russian, "В семь", "В 7:00", "В 8:00"),
        ]
        for (language, line, good, bad) in cases {
            passes(good, line, language)
            fails(bad, line, language)
        }
    }

    func testEveryCardCreditsItsOwnLine() {
        SpeakPath.playerName = "Maya"
        SpeakPath.playerAge = 22
        SpeakPath.playerHometown = "Denver"
        for language in Language.offered {
            SpeechGrade.activeLanguage = language
            let minLen = language == .mandarin ? 2 : 4
            for topic in SpeakPath.topics(for: language) {
                for card in topic.phrases {
                    let others = topic.phrases.filter { $0.id != card.id }
                    let line = SpeechGrade.forSpeaker(card.line, language: language)
                    XCTAssertTrue(SpeechGrade.credits(line, line: line, stems: card.mustHear,
                        decoys: others.flatMap { SpeechGrade.words($0.line, language: language) }.filter { $0.count >= minLen },
                        decoyStems: others.flatMap(\.mustHear), language: language), "\(card.id): \(line)")
                }
            }
        }
    }

    func testTranscriptSurvivesRecognizerRestarts() {
        var heard = TranscriptAssembler()
        heard.update("Teng")
        heard.update("Tengo")
        XCTAssertEqual(heard.text, "Tengo")
        heard.update("veintidós")
        heard.update("veintidós años")
        XCTAssertEqual(heard.text, "Tengo veintidós años")
        passes(heard.text, "Tengo veintidós años", .spanish)

        heard.reset()
        heard.update("Tengo")
        heard.update("Tengo veinte")
        heard.update("Tengo 22")
        heard.update("Tengo 22 años", closesSegment: true)
        XCTAssertEqual(heard.text, "Tengo 22 años")
        heard.endRequest()
        XCTAssertEqual(heard.text, "Tengo 22 años")

        heard.reset()
        heard.update("Sí", closesSegment: true)
        heard.update("me gusta")
        XCTAssertEqual(heard.text, "Sí me gusta")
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
