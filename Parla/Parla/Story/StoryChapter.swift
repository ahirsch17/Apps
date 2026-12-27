import Foundation
import SwiftUI

enum CharacterStage: String, Codable, Hashable {
    case stranger, friend, ally

    var label: String {
        switch self {
        case .stranger: return "Stranger"
        case .friend: return "Friend"
        case .ally: return "Ally"
        }
    }

    /// Speaking pace multiplier for the guide. Strangers are slower and clearer; allies speak naturally.
    var speechRate: Float {
        switch self {
        case .stranger: return 0.84
        case .friend: return 0.90
        case .ally: return 0.94
        }
    }

    var gradient: [Color] {
        switch self {
        case .stranger:
            return [Color(red: 0.45, green: 0.38, blue: 0.34), Color(red: 0.28, green: 0.32, blue: 0.36)]
        case .friend:
            return [Color(red: 0.22, green: 0.48, blue: 0.52), Color(red: 0.55, green: 0.42, blue: 0.32)]
        case .ally:
            return [Color(red: 0.12, green: 0.38, blue: 0.42), Color(red: 0.72, green: 0.45, blue: 0.28)]
        }
    }
}

struct KeywordScene: Hashable {
    let keys: [String]
    let asset: String
}

struct StoryChapter: Identifiable, Hashable {
    let id: String
    let title: String
    let storyBeat: String
    /// Why the learner should care personally, underdog latch.
    let personalStake: String
    let worldUnlockTitle: String
    let characterStage: CharacterStage
    let sceneAsset: String
    let characterAsset: String
    let topic: PathTopic
    let keywordScenes: [KeywordScene]
    let isFullStory: Bool

    var topicID: String { topic.id }

    init(
        id: String,
        title: String,
        storyBeat: String,
        personalStake: String = "",
        worldUnlockTitle: String,
        characterStage: CharacterStage,
        sceneAsset: String,
        characterAsset: String,
        topic: PathTopic,
        keywordScenes: [KeywordScene],
        isFullStory: Bool
    ) {
        self.id = id
        self.title = title
        self.storyBeat = storyBeat
        self.personalStake = personalStake
        self.worldUnlockTitle = worldUnlockTitle
        self.characterStage = characterStage
        self.sceneAsset = sceneAsset
        self.characterAsset = characterAsset
        self.topic = topic
        self.keywordScenes = keywordScenes
        self.isFullStory = isFullStory
    }
}

extension CurriculumStage {
    var characterStage: CharacterStage {
        switch self {
        case .survive: return .stranger
        case .dailyLife: return .friend
        case .community, .culture, .debate: return .ally
        }
    }
}

enum StoryPath {
    static func chapters(for language: Language) -> [StoryChapter] {
        switch language {
        case .spanish:
            return SpanishStory.withFamily
        default:
            let guide = TutorCharacter.forLanguage(language).name
            return wrap(SpeakPath.topics(for: language), language: language, guide: guide)
        }
    }

    static func chapter(forTopicID id: String, language: Language) -> StoryChapter? {
        chapters(for: language).first { $0.topic.id == id }
    }

    static func chapter(containing topic: PathTopic, language: Language) -> StoryChapter? {
        chapter(forTopicID: topic.id, language: language)
    }

    private static func wrap(_ topics: [PathTopic], language: Language, guide: String) -> [StoryChapter] {
        let fallbackScenes = ["scene_cafe", "scene_terrace", "scene_plaza", "scene_road", "scene_cabin", "scene_stall", "scene_sunset"]
        // Pay and decisions are remembered by chapter id, so the family lessons are numbered apart
        // and every other chapter keeps the id it had before they were added.
        var family = 0, regular = 0
        return topics.map { topic in
            let isFamily = FamilyTopics.isFamily(topic)
            if isFamily { family += 1 } else { regular += 1 }
            let idx = (isFamily ? family : regular) - 1
            let stage = topic.stage.characterStage
            let scene = topic.sceneAsset.isEmpty ? fallbackScenes[idx % fallbackScenes.count] : topic.sceneAsset
            let kind = topic.id.split(separator: "-", maxSplits: 1).last.map(String.init) ?? ""
            let town = TownChapters.beat(language: language, kind: kind)
            return StoryChapter(
                id: "\(language.rawValue)-ch-\(isFamily ? "f" : "")\(idx + 1)",
                title: town?.title ?? topic.title,
                storyBeat: town?.story ?? (topic.situation.isEmpty ? "Practice this scene with \(guide)." : topic.situation),
                personalStake: TownChapters.stake(language: language, index: idx),
                worldUnlockTitle: "\(topic.stage.title) · \(topic.unit.title)",
                characterStage: stage,
                sceneAsset: scene,
                characterAsset: "\(TutorCharacter.forLanguage(language).assetPrefix)_\(stage.rawValue)",
                topic: topic,
                keywordScenes: [],
                isFullStory: idx == 0 && !isFamily
            )
        }
    }

    /// The family lessons as chapters, for the one course whose chapters are written by hand.
    fileprivate static func familyChapters(for language: Language) -> [StoryChapter] {
        wrap(FamilyTopics.topics(for: language), language: language, guide: TutorCharacter.forLanguage(language).name)
    }
}

enum SpanishStory {
    static let withFamily: [StoryChapter] = {
        var all = chapters
        let feel = all.firstIndex { $0.topic.id == "es-feel" } ?? 0
        all.insert(contentsOf: StoryPath.familyChapters(for: .spanish), at: feel + 1)
        return all
    }()

    /// The story foundations (15 chapters), then one chapter per AP topic.
    static let chapters: [StoryChapter] = {
        let all = core + survivalChapters + apChapters(startingAt: core.count + 1)
        // The path order is the topic order, so a chapter always sits where its topic does.
        let rank = Dictionary(uniqueKeysWithValues: SpanishPath.topics.enumerated().map { ($1.id, $0) })
        return all.sorted { (rank[$0.topic.id] ?? Int.max) < (rank[$1.topic.id] ?? Int.max) }
    }()

    /// One chapter per street-survival topic. Ids start with "es-ch-s" so the numbered chapters keep their ids.
    private static let survivalChapters: [StoryChapter] = {
        let stages: [String: CharacterStage] = [
            "es-sv-repair": .stranger, "es-sv-prices": .stranger, "es-sv-clock": .friend,
            "es-sv-way": .friend, "es-sv-shop": .friend, "es-sv-eat": .friend,
            "es-sv-describe": .friend, "es-sv-trouble": .friend
        ]
        return SpanishSurvival.topics.enumerated().map { offset, topic in
            let stage = stages[topic.id] ?? .friend
            return StoryChapter(
                id: "es-ch-s\(offset + 1)",
                title: topic.title,
                storyBeat: "\(topic.situation).",
                personalStake: "This is the Spanish you'll need the moment something unexpected happens.",
                worldUnlockTitle: topic.title,
                characterStage: stage,
                sceneAsset: topic.sceneAsset,
                characterAsset: "char_sofia_\(stage.rawValue)",
                topic: topic,
                keywordScenes: [],
                isFullStory: false
            )
        }
    }()

    /// One chapter per AP topic. Each keeps its own scene and guide stage, and is replayable as a lesson.
    static func apChapters(startingAt first: Int) -> [StoryChapter] {
        SpanishAP.topics.enumerated().map { offset, topic in
            let setting = SpanishAP.setting(for: topic.id)
            return StoryChapter(
                id: "es-ch-\(first + offset)",
                title: topic.title,
                storyBeat: "\(topic.tense).",
                personalStake: "Say it out loud until it sounds like you.",
                worldUnlockTitle: topic.title,
                characterStage: setting.stage,
                sceneAsset: setting.scene,
                characterAsset: "char_sofia_\(setting.stage.rawValue)",
                topic: topic,
                keywordScenes: [],
                isFullStory: false
            )
        }
    }

    private static let core: [StoryChapter] = [
        StoryChapter(
            id: "es-ch-1",
            title: "The Arrival",
            storyBeat: "You left everything that stopped fitting. In this café, nobody knows the old you, only the voice you use now.",
            personalStake: "Say who you are out loud. This voice is yours now, and the restart becomes real.",
            worldUnlockTitle: "Café interior",
            characterStage: .stranger,
            sceneAsset: "scene_cafe",
            characterAsset: "char_sofia_stranger",
            topic: SpanishPath.coreTopics[0],
            keywordScenes: [
                KeywordScene(keys: ["cafe", "café"], asset: "kw_cafe"),
                KeywordScene(keys: ["llamo", "gusto"], asset: "scene_cafe")
            ],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-2",
            title: "First Warmth",
            storyBeat: "Sofía remembers your name. She asks how you are. Not a quiz. Care. You’re allowed to be tired and still stay.",
            personalStake: "Someone is waiting for your answer. That alone is new.",
            worldUnlockTitle: "Café terrace",
            characterStage: .stranger,
            sceneAsset: "scene_terrace",
            characterAsset: "char_sofia_stranger",
            topic: SpanishPath.coreTopics[1],
            keywordScenes: [
                KeywordScene(keys: ["bien", "cansad", "nervios"], asset: "scene_terrace")
            ],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-3",
            title: "Same Sky",
            storyBeat: "You share the weather like a secret. Strangers become people when they look at the same sky and mean it.",
            personalStake: "Small talk is how you stop being alone in a new language.",
            worldUnlockTitle: "Town square",
            characterStage: .friend,
            sceneAsset: "scene_plaza",
            characterAsset: "char_sofia_friend",
            topic: SpanishPath.coreTopics[2],
            keywordScenes: [
                KeywordScene(keys: ["sol"], asset: "kw_sol"),
                KeywordScene(keys: ["frio", "frío"], asset: "kw_frio"),
                KeywordScene(keys: ["calor"], asset: "kw_calor"),
                KeywordScene(keys: ["lloviendo", "lluvia"], asset: "kw_lluvia")
            ],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-4",
            title: "The Ride",
            storyBeat: "Sofía draws you a map to a beach she loves, then quizzes you on it: left, right, straight on, and how you'll get there.",
            personalStake: "You’re done being stuck in one block of this town.",
            worldUnlockTitle: "The road",
            characterStage: .friend,
            sceneAsset: "scene_road",
            characterAsset: "char_sofia_friend",
            topic: SpanishPath.coreTopics[3],
            keywordScenes: [
                KeywordScene(keys: ["derecha"], asset: "kw_derecha"),
                KeywordScene(keys: ["izquierda"], asset: "kw_izquierda"),
                KeywordScene(keys: ["bus", "autobus", "autobús"], asset: "kw_bus"),
                KeywordScene(keys: ["playa", "mar"], asset: "kw_playa")
            ],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-5",
            title: "The Land",
            storyBeat: "A door that opens for you. A roof. For the first time the word home isn’t someone else’s.",
            personalStake: "A roof that is yours. Room someday for a partner, maybe kids. First, stay.",
            worldUnlockTitle: "Coast cabin",
            characterStage: .friend,
            sceneAsset: "scene_cabin",
            characterAsset: "char_sofia_friend",
            topic: SpanishPath.coreTopics[4],
            keywordScenes: [
                KeywordScene(keys: ["casa", "hogar"], asset: "kw_casa"),
                KeywordScene(keys: ["playa"], asset: "kw_playa")
            ],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-6",
            title: "Make It Yours",
            storyBeat: "Sofía won’t carry you forever. Work, study, a stall. Something that is yours in this language.",
            personalStake: "Survival was chapter one. Dignity is having something to build.",
            worldUnlockTitle: "Workshop stall",
            characterStage: .ally,
            sceneAsset: "scene_stall",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[5],
            keywordScenes: [
                KeywordScene(keys: ["trabajo", "estudio"], asset: "kw_trabajo")
            ],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-7",
            title: "Looking Back",
            storyBeat: "Tell yesterday out loud. Proof you already began, and that Sofía was there for the hard first lines.",
            personalStake: "Narrate yesterday and you can choose what’s next: work, love, maybe a family someday.",
            worldUnlockTitle: "Sunset overlook",
            characterStage: .ally,
            sceneAsset: "scene_sunset",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[6],
            keywordScenes: [
                KeywordScene(keys: ["ayer", "sol", "fue"], asset: "scene_sunset"),
                KeywordScene(keys: ["playa"], asset: "kw_playa")
            ],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-8",
            title: "Family Table",
            storyBeat: "Sofía asks about the people you left behind. Some of them you still call on Sundays.",
            personalStake: "Family is where the hardest questions start, and where your answers matter most.",
            worldUnlockTitle: "Family kitchen",
            characterStage: .ally,
            sceneAsset: "scene_cabin",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[7],
            keywordScenes: [],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-9",
            title: "Four Paws",
            storyBeat: "A dog waits by the bench in the park every morning. Sofía knows his name now, and so do you.",
            personalStake: "Small responsibilities make a place feel like yours.",
            worldUnlockTitle: "Dog park",
            characterStage: .ally,
            sceneAsset: "loc_dogpark",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[8],
            keywordScenes: [],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-10",
            title: "School Days",
            storyBeat: "Night classes, a job that pays the rent, and a teacher who says your accent is getting better.",
            personalStake: "You’re not only surviving here. You’re studying, working, growing.",
            worldUnlockTitle: "Night class",
            characterStage: .ally,
            sceneAsset: "loc_classroom",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[9],
            keywordScenes: [],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-11",
            title: "Weekend Plans",
            storyBeat: "Friday night. Sofía and her friends are heading out, and they expect you to come.",
            personalStake: "Friends are proof you belong. They also make the language stick.",
            worldUnlockTitle: "The market",
            characterStage: .ally,
            sceneAsset: "loc_market",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[10],
            keywordScenes: [],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-12",
            title: "Long Way Round",
            storyBeat: "You take the long road to the coast to see the sea with someone who asked you to come.",
            personalStake: "Talking about trips is how you dream out loud in a second language.",
            worldUnlockTitle: "Bus to the coast",
            characterStage: .ally,
            sceneAsset: "scene_road",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[11],
            keywordScenes: [],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-13",
            title: "Where You’re From",
            storyBeat: "Sofía asks about your roots, your childhood town, and what your family believes. You don’t have to agree to be curious.",
            personalStake: "Your background is part of who you are. Saying it out loud makes it yours again.",
            worldUnlockTitle: "Church steps",
            characterStage: .ally,
            sceneAsset: "loc_church",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[12],
            keywordScenes: [],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-14",
            title: "Big Questions",
            storyBeat: "Late on the overlook, the talk turns to what matters, what you hope for, and what you’ve learned from getting it wrong.",
            personalStake: "Deep talk is where fluency stops being a drill and starts being you.",
            worldUnlockTitle: "Night overlook",
            characterStage: .ally,
            sceneAsset: "loc_overlook",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[13],
            keywordScenes: [],
            isFullStory: true
        ),
        StoryChapter(
            id: "es-ch-15",
            title: "Someone Special",
            storyBeat: "A dinner invitation, a question about kids someday, a nervous pause. Love is the hardest conversation, and the best one to practice.",
            personalStake: "Say what you want, then let someone answer. That is the whole test.",
            worldUnlockTitle: "Harbor dinner",
            characterStage: .ally,
            sceneAsset: "loc_harbor",
            characterAsset: "char_sofia_ally",
            topic: SpanishPath.coreTopics[14],
            keywordScenes: [],
            isFullStory: true
        )
    ]
}
