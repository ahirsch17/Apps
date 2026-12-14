import Foundation

var failures = 0
var checked = 0
let only = CommandLine.arguments.dropFirst().first
var seenIDs = Set<String>()
for language in Language.allCases {
if let only, language.rawValue != only { continue }
SpeechGrade.activeLanguage = language
let langChecked = checked, langFail = failures
for topic in SpeakPath.topics(for: language) {
    if !seenIDs.insert(topic.id).inserted { print("DUP topic id \(topic.id)"); failures += 1 }
    var ids = Set<String>()
    for x in topic.phrases.map(\.id) + topic.beats.map(\.id) where !ids.insert(x).inserted { print("DUP id \(x)"); failures += 1 }
    if topic.phrases.isEmpty || topic.beats.isEmpty { print("EMPTY topic \(topic.id)"); failures += 1 }
    for beat in topic.beats {
        for option in SpeechGrade.coachOptions(beat.coach) {
            checked += 1
            // The learner says the coaching line exactly.
            if !SpeechGrade.accepted(option, beat: beat, topic: topic, language: language) {
                print("REJECTED own coach line: [\(topic.id)] \(beat.id): \(option)")
                failures += 1
            }
            // Speech recognition drops punctuation and capitals.
            let bare = option.lowercased().filter { $0.isLetter || $0.isWhitespace || $0.isNumber }
            if !SpeechGrade.accepted(bare, beat: beat, topic: topic, language: language) {
                print("REJECTED bare transcript: [\(topic.id)] \(beat.id): \(bare)")
                failures += 1
            }
        }
        // Parroting the question back must not pass (except beats that ask for a repeat-back).
        if !beat.confirmsBack {
            let result = SpeechGrade.evaluateSceneReply(transcript: beat.ask, beat: beat, topic: topic, language: language)
            if result == .onTrack { print("PARROT passes: [\(topic.id)] \(beat.id): \(beat.ask)"); failures += 1 }
        }
        // A line from a different beat in the same topic must not pass for this beat.
        let own = Set(SpeechGrade.coachOptions(beat.coach).map { SpeechGrade.normalize($0, language: language) })
        for other in topic.beats where other.id != beat.id && topic.id.contains("-sv-") {
            for option in SpeechGrade.coachOptions(other.coach) where !own.contains(SpeechGrade.normalize(option, language: language)) {
                if SpeechGrade.accepted(option, beat: beat, topic: topic, language: language) {
                    print("CROSS passes: \(beat.id) accepts \(other.id)'s \"\(option)\"")
                    failures += 1
                }
            }
        }
    }
    // Every phrase must be creditable when said as written.
    for phrase in topic.phrases {
        checked += 1
        if !SpeechGrade.matches(phrase.line, mustHear: phrase.mustHear, language: language) {
            print("PHRASE fails own mustHear: \(phrase.id)")
            failures += 1
        }
    }
}
print("\(language.rawValue): checked \(checked - langChecked), failures \(failures - langFail)")
}
// Recognizers write numbers as digits. A spelled-out line must still credit them.
for (language, transcript, line) in [
    (Language.spanish, "Tengo 23 años", "Tengo veintitrés años"),
    (.spanish, "Son 45 pesos", "Son cuarenta y cinco pesos"),
    (.portuguese, "Tenho 23 anos", "Tenho vinte e três anos"),
    (.italian, "Ho 28 anni", "Ho ventotto anni"),
    (.german, "Ich bin 23 Jahre alt", "Ich bin dreiundzwanzig Jahre alt")
] {
    checked += 1
    if !SpeechGrade.credits(transcript, line: line, language: language) {
        print("DIGITS rejected: \(transcript) for \(line)")
        failures += 1
    }
}
// The learner's name is in Latin letters, but a recognizer writes it in its own script. It must still credit.
SpeakPath.playerName = "Alex"
SpeakPath.playerHometown = "Boston"
for (language, transcript, line, want) in [
    (Language.russian, "Меня зовут Алекс", "Меня зовут Alex", true),
    (.korean, "제 이름은 알렉스예요", "제 이름은 Alex이에요", true),
    (.mandarin, "我叫亚历克斯", "我叫Alex", true),
    (.hindi, "मेरा नाम एलेक्स है", "मेरा नाम Alex है", true),
    (.russian, "Меня зовут", "Меня зовут Alex", false)
] {
    checked += 1
    if SpeechGrade.credits(transcript, line: line, language: language) != want {
        print("NAME slot wrong: \(transcript) for \(line)")
        failures += 1
    }
}
// Real ages, in each language that spells them.
for (language, age, want) in [
    (Language.russian, 21, "Мне двадцать один год"), (.russian, 23, "Мне двадцать три года"), (.russian, 35, "Мне тридцать пять лет"),
    (.korean, 20, "저는 스무 살이에요"), (.korean, 23, "저는 스물세 살이에요"), (.korean, 31, "저는 서른한 살이에요"),
    (.mandarin, 23, "我今年二十三岁"), (.hindi, 23, "मैं तेईस साल का हूँ"),
    (.tagalog, 25, "Dalawampu't limang taong gulang ako"), (.tagalog, 36, "Tatlumpu't anim na taong gulang ako")
] {
    checked += 1
    if AgeWords.line(age, language: language) != want {
        print("AGE wrong: \(language) \(age) gave \(AgeWords.line(age, language: language) ?? "nil")")
        failures += 1
    }
}
// A female speaker changes only her own sentences.
SpeechGrade.speakerFeminine = true
for (language, line, want) in [
    (Language.hindi, "मैं बीस साल का हूँ", "मैं बीस साल की हूँ"),
    (.hindi, "कल का दिन बहुत अच्छा था", "कल का दिन बहुत अच्छा था"),
    (.hindi, "शाम तक मैं बहुत थक गया था", "शाम तक मैं बहुत थक गई थी"),
    (.russian, "День всё равно был хороший", "День всё равно был хороший"),
    (.russian, "Вчера я долго работал", "Вчера я долго работала")
] {
    checked += 1
    if SpeechGrade.forSpeaker(line, language: language) != want {
        print("SPEAKER wrong: \(line) gave \(SpeechGrade.forSpeaker(line, language: language))")
        failures += 1
    }
}
SpeechGrade.speakerFeminine = false
// Korean picks 이에요 or 예요 from how the name ends.
for (name, want) in [("Alex", "제 이름은 Alex예요"), ("Jack", "제 이름은 Jack이에요"), ("지연", "제 이름은 지연이에요")] {
    checked += 1
    let line = PathTopic.koreanCopula("제 이름은 \(name)이에요", name: name, language: .korean)
    if line != want { print("COPULA wrong: \(line)"); failures += 1 }
}
SpeakPath.playerName = ""
SpeakPath.playerHometown = ""
print("checked \(checked), failures \(failures)")
exit(failures == 0 ? 0 : 1)
