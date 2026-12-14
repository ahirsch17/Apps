import SwiftUI
import UIKit

// MARK: - Locations

struct StoryLocation: Identifiable, Hashable {
    let id: String
    let name: String
    /// Asset catalog name.
    var asset: String { id }
}

/// Every background a story frame can use. Add a name and an image to grow the list.
enum Locations {
    static let all: [StoryLocation] = [
        StoryLocation(id: "scene_cafe", name: "Café"),
        StoryLocation(id: "scene_terrace", name: "Café terrace"),
        StoryLocation(id: "scene_plaza", name: "Town square"),
        StoryLocation(id: "scene_road", name: "Coast road"),
        StoryLocation(id: "scene_cabin", name: "Coast cabin"),
        StoryLocation(id: "scene_stall", name: "Workshop stall"),
        StoryLocation(id: "scene_sunset", name: "Sunset overlook"),
        StoryLocation(id: "loc_busstop", name: "Bus stop"),
        StoryLocation(id: "loc_market", name: "Market"),
        StoryLocation(id: "loc_classroom", name: "Night class"),
        StoryLocation(id: "loc_dogpark", name: "Dog park"),
        StoryLocation(id: "loc_church", name: "Church plaza"),
        StoryLocation(id: "loc_overlook", name: "Night overlook"),
        StoryLocation(id: "loc_harbor", name: "Harbor dinner"),
        StoryLocation(id: "home_room", name: "Rented room"),
        StoryLocation(id: "home_studio", name: "Studio"),
        StoryLocation(id: "home_flat", name: "Sunny flat"),
        StoryLocation(id: "home_house", name: "House by the sea")
    ] + towns.keys.sorted { $0.rawValue < $1.rawValue }.flatMap { lang -> [StoryLocation] in
        let t = towns[lang]!
        return Set([t.work, t.market, t.street, t.square, t.evening]).sorted().map { StoryLocation(id: $0, name: "\(lang.displayName) town") }
    }

    /// The language whose story is on screen. Settings keeps it in step with the active language.
    nonisolated(unsafe) static var activeLanguage: Language = .spanish

    /// One town's own places. The shared scenes are the Spanish town; every other language swaps in these.
    struct Town {
        var work: String
        var market: String
        var street: String
        var square: String
        var evening: String
        /// Where the guide works, as the story says it.
        var workplace: String

        init(work: String, market: String, street: String, square: String? = nil, evening: String, workplace: String) {
            self.work = work
            self.market = market
            self.street = street
            self.square = square ?? street
            self.evening = evening
            self.workplace = workplace
        }

        func scene(for key: String) -> String? {
            switch key {
            case "scene_cafe": return work
            case "scene_stall", "loc_market": return market
            case "scene_road", "loc_busstop": return street
            case "scene_plaza", "loc_church": return square
            case "scene_terrace", "scene_cabin", "scene_sunset", "loc_harbor", "loc_overlook": return evening
            default: return nil
            }
        }
    }

    static let towns: [Language: Town] = [
        .portuguese: Town(work: "scene_pt_padaria", market: "scene_pt_feira", street: "scene_pt_rua", evening: "scene_pt_praia",
                          workplace: "padaria on the square"),
        .italian: Town(work: "scene_it_bar", market: "scene_it_mercato", street: "scene_it_vicolo", evening: "scene_it_colline",
                       workplace: "caffè on the piazza"),
        // Keep work/evening German-specific; market / square / overlook use distinct shared places so Altstadt ≠ bakery every time.
        .german: Town(work: "scene_de_baeckerei", market: "loc_market", street: "scene_de_bahnhof", square: "loc_church",
                      evening: "scene_de_biergarten", workplace: "Bäckerei on the market square"),
        .tagalog: Town(work: "scene_fil_karinderya", market: "scene_fil_palengke", street: "scene_fil_kalye", evening: "scene_fil_pantalan",
                       workplace: "carinderia by the pier"),
        .korean: Town(work: "scene_ko_bunsik", market: "scene_ko_sijang", street: "scene_ko_golmok", evening: "scene_ko_haebyeon",
                      workplace: "snack bar up the hill steps"),
        .hindi: Town(work: "scene_hi_chai", market: "scene_hi_bazaar", street: "scene_hi_gali", evening: "scene_hi_chhat",
                     workplace: "chai stall by the old gate"),
        .mandarin: Town(work: "scene_zh_chaguan", market: "scene_zh_shichang", street: "scene_zh_hutong", evening: "scene_zh_hupan",
                        workplace: "teahouse by the canal bridge"),
        .russian: Town(work: "scene_ru_pekarnya", market: "scene_ru_rynok", street: "scene_ru_ulitsa", evening: "scene_ru_naberezhnaya",
                       workplace: "bakery on the embankment")
    ]

    /// The art to show for a generic scene key in the active language.
    static func resolve(_ key: String) -> String {
        towns[activeLanguage]?.scene(for: key) ?? key
    }

    /// Where the guide works, as the story says it: "café on the square", or that town's own place.
    static func workplace(for language: Language) -> String {
        towns[language]?.workplace ?? "café on the square"
    }
}

// MARK: - Frames

enum Shot {
    case wide, medium, close

    /// Character height and ground line as fractions of the screen height.
    var height: CGFloat {
        switch self { case .wide: return 0.40; case .medium: return 0.50; case .close: return 0.92 }
    }
    var ground: CGFloat {
        switch self { case .wide: return 0.74; case .medium: return 0.80; case .close: return 1.04 }
    }
}

struct CastMember: Identifiable, Equatable {
    var id: String
    var spec: CharacterSpec
    /// Horizontal position, 0 is the left edge and 1 the right.
    var x: CGFloat
    var pose: Pose = .stand
    var expression: Expression = .neutral
    var prop: Prop = .none
    var flipped = false
    var scale: CGFloat = 1
}

struct StoryFrame {
    var location: String
    var cast: [CastMember]
    var speaker: String?
    var text: String
    var translation: String?
    var shot: Shot = .medium
    /// Cast id of whoever is talking. Defaults to the first cast member who isn't the player.
    var talker: String? = nil
}

// MARK: - Player

/// Plays a short sequence of frames. Tap to advance. Characters keep their identity between frames,
/// so poses, expressions, and positions animate instead of cutting.
struct StoryFramePlayer: View {
    let frames: [StoryFrame]
    var onBack: (() -> Void)? = nil
    var onFinish: () -> Void

    @EnvironmentObject private var settings: SettingsStore
    @StateObject private var tts = SpeechSynthesisService()
    @State private var index = 0

    /// An empty script shows a blank frame and finishes at once, so it can never index into nothing.
    private var frame: StoryFrame {
        frames.isEmpty
            ? StoryFrame(location: "scene_cafe", cast: [], speaker: nil, text: "", translation: nil)
            : frames[min(index, frames.count - 1)]
    }
    private var isLast: Bool { index >= frames.count - 1 }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                backdrop(frame.location, size: geo.size)

                LinearGradient(
                    colors: [.black.opacity(0.18), .clear, .black.opacity(0.55)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .allowsHitTesting(false)

                stage(size: geo.size)
                    .allowsHitTesting(false)

                bubbleLayer(size: geo.size)

                VStack(spacing: 0) {
                    topBar
                    Spacer()
                    caption
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .onTapGesture { advance() }
        }
        .ignoresSafeArea()
        .onAppear {
            if frames.isEmpty { onFinish() } else { speakFrame() }
        }
        .onChange(of: index) { _, _ in speakFrame() }
        .onDisappear { tts.stop(invokeFinish: false) }
    }

    /// Dialogue is read aloud, so the learner hears the line before reading it.
    private func speakFrame() {
        guard frame.speaker != nil, !frame.text.isEmpty else { return }
        tts.speak(frame.text, language: settings.language, voice: voiceProfile)
    }

    /// Each person in the story has their own voice. The player speaks in their own gender.
    private var voiceProfile: VoiceProfile {
        VoiceProfile.cast(talkerMember?.id ?? "guide", playerGender: settings.playerAvatar.gender)
    }

    private var talkerMember: CastMember? {
        guard frame.speaker != nil else { return nil }
        if let id = frame.talker, let member = frame.cast.first(where: { $0.id == id }) { return member }
        return frame.cast.last { $0.id != "me" }
    }

    /// Dialogue sits in a speech bubble just above the talker's head. Narration stays in the caption.
    @ViewBuilder
    private func bubbleLayer(size: CGSize) -> some View {
        if let speaker = frame.speaker, let talker = talkerMember {
            let h = size.height * frame.shot.height * talker.scale
            let headTop = max(0, size.height * frame.shot.ground - h - 6)
            let onRight = talker.x > 0.5
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                HStack(spacing: 0) {
                    if onRight { Spacer(minLength: 0) }
                    SpeechBubble(
                        speaker: speaker,
                        text: frame.text,
                        translation: frame.translation,
                        tail: onRight ? .trailing : .leading,
                        onReplay: { tts.speak(frame.text, language: settings.language, voice: voiceProfile) }
                    )
                    .frame(maxWidth: size.width * 0.74)
                    if !onRight { Spacer(minLength: 0) }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 14)
            }
            .frame(width: size.width, height: headTop)
            .frame(width: size.width, height: size.height, alignment: .top)
            .allowsHitTesting(false)
        }
    }

    private func advance() {
        if isLast {
            onFinish()
        } else {
            withAnimation(.easeInOut(duration: 0.5)) { index += 1 }
        }
    }

    @ViewBuilder
    private func backdrop(_ generic: String, size: CGSize) -> some View {
        let key = Locations.resolve(generic)
        ZStack {
            if UIImage(named: key) != nil {
                Image(key)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
            } else {
                LinearGradient(colors: [Parla.accentDeep, Parla.turn], startPoint: .top, endPoint: .bottom)
            }
        }
        .id(key)
        .transition(.opacity)
    }

    private func stage(size: CGSize) -> some View {
        let shot = frame.shot
        let baseH = size.height * shot.height
        return ZStack {
            ForEach(frame.cast) { member in
                let h = baseH * member.scale
                CharacterView(
                    spec: member.spec,
                    pose: member.pose,
                    expression: member.expression,
                    prop: member.prop,
                    flipped: member.flipped,
                    alive: true
                )
                .frame(width: h * 200 / 440, height: h)
                .position(x: size.width * member.x, y: size.height * shot.ground - h / 2)
                .transition(.opacity)
            }
        }
        .frame(width: size.width, height: size.height)
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            Button(action: onFinish) {
                Text("Skip")
                    .font(Parla.uiBold(14))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background {
                        ZStack {
                            Capsule().fill(.ultraThinMaterial)
                            Capsule().fill(Color.black.opacity(0.32))
                        }
                    }
            }
            if let onBack, index == 0 {
                Button(action: onBack) {
                    Label("Back", systemImage: "chevron.left")
                        .font(Parla.uiBold(14))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background {
                            ZStack {
                                Capsule().fill(.ultraThinMaterial)
                                Capsule().fill(Color.black.opacity(0.32))
                            }
                        }
                }
            }
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.top, 56)
    }

    private var caption: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Dialogue lives in its bubble above the speaker. The caption carries narration, and any dialogue with no one on screen to bubble above.
            if talkerMember == nil {
                if let speaker = frame.speaker {
                    Text(speaker)
                        .font(Parla.caption(12))
                        .foregroundStyle(.white.opacity(0.72))
                }
                Text(frame.text)
                    .font(Parla.ui(19))
                    .foregroundStyle(.white)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                if let translation = frame.translation {
                    Text(translation)
                        .font(Parla.ui(14))
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            HStack(spacing: 6) {
                ForEach(frames.indices, id: \.self) { i in
                    Capsule()
                        .fill(i == index ? Color.white : Color.white.opacity(0.35))
                        .frame(width: i == index ? 20 : 7, height: 7)
                }
                Spacer()
                Text(isLast ? "Tap to begin" : "Tap to continue")
                    .font(Parla.caption(12))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .padding(.top, 4)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .photoCard(cornerRadius: 24)
        .padding(.horizontal, 16)
        .padding(.bottom, 26)
    }
}

// MARK: - Scripts

/// Story frames are data. Chapters without a hand-written script still get one built from their own text.
enum FrameScripts {
    private static func me(_ spec: CharacterSpec, _ pose: Pose, _ expression: Expression, x: CGFloat, prop: Prop = .none, flipped: Bool = false) -> CastMember {
        CastMember(id: "me", spec: spec, x: x, pose: pose, expression: expression, prop: prop, flipped: flipped)
    }

    private static func guide(_ spec: CharacterSpec, _ pose: Pose, _ expression: Expression, x: CGFloat, flipped: Bool = false) -> CastMember {
        CastMember(id: "guide", spec: spec, x: x, pose: pose, expression: expression, flipped: flipped)
    }

    private static func other(_ id: String, _ pose: Pose, _ expression: Expression, x: CGFloat, flipped: Bool = false) -> CastMember {
        CastMember(id: id, spec: Cast.person(id), x: x, pose: pose, expression: expression, flipped: flipped)
    }

    /// A short opening for a chapter, played before its first scene.
    static func intro(for chapter: StoryChapter, player: CharacterSpec, guideName: String, language: Language = .spanish) -> [StoryFrame] {
        let guideSpec = Cast.guide(for: language, stage: chapter.characterStage)
        let sofia = guideSpec
        let loc = chapter.sceneAsset

        func line(_ location: String, _ speaker: String, _ text: String, _ en: String, cast: [CastMember], shot: Shot = .medium) -> StoryFrame {
            StoryFrame(location: location, cast: cast, speaker: speaker, text: text, translation: en, shot: shot)
        }
        func narrate(_ location: String, _ text: String, cast: [CastMember], shot: Shot = .medium) -> StoryFrame {
            StoryFrame(location: location, cast: cast, speaker: nil, text: text, translation: nil, shot: shot)
        }

        switch chapter.id {
        case _ where chapter.id.hasSuffix("-ch-1"):
            let greetings: [Language: String] = [
                .spanish: "¡Hola!", .german: "Hallo!", .italian: "Ciao!", .portuguese: "Oi!", .tagalog: "Kumusta!",
                .korean: "안녕하세요!", .hindi: "नमस्ते!", .mandarin: "你好！", .russian: "Привет!"
            ]
            return [
                narrate(loc, "You have almost no money and a bare room. \(guideName) works the counter at the \(Locations.workplace(for: language)), and the owner, \(TownStory.of(language).owner.name), needs another pair of hands. If you can talk with people, there is work for you.",
                        cast: [me(player, .shy, .nervous, x: 0.5)], shot: .wide),
                line(loc, guideName, greetings[language] ?? "Hello!", "Hello!",
                     cast: [me(player, .shy, .nervous, x: 0.3), guide(sofia, .wave, .happy, x: 0.7, flipped: true)]),
                narrate(loc, "How it works: study a few lines, practice them, then do your shift. Do well and you get paid. The pay fixes up your room.",
                        cast: [me(player, .think, .thinking, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-2":
            return [
                narrate(loc, "Sofía remembers your name now. She asks how you are, and she waits for the answer.",
                        cast: [me(player, .stand, .happy, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)]),
                line(loc, guideName, "¿Cómo estás?", "How are you?",
                     cast: [me(player, .shy, .nervous, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-3":
            return [
                narrate(loc, "Strangers become people when they look at the same sky and mean it.",
                        cast: [me(player, .stand, .neutral, x: 0.3), guide(sofia, .point, .happy, x: 0.7, flipped: true)]),
                line(loc, guideName, "Hace sol, ¿verdad?", "It's sunny, isn't it?",
                     cast: [me(player, .talk, .happy, x: 0.3), guide(sofia, .talk, .laugh, x: 0.7, flipped: true)])
            ]
        case "es-ch-4":
            return [
                narrate("loc_busstop", "Sofía draws you a map to a beach she loves. Then she quizzes you on it, like a teacher.",
                        cast: [me(player, .stand, .happy, x: 0.3), guide(sofia, .point, .happy, x: 0.7, flipped: true)]),
                line("loc_busstop", guideName, "Vamos a la playa.", "Let's go to the beach.",
                     cast: [me(player, .cheer, .laugh, x: 0.3), guide(sofia, .wave, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-5":
            return [
                narrate(loc, "A door that opens for you. For the first time, the word home isn't someone else's.",
                        cast: [me(player, .heart, .happy, x: 0.5)], shot: .wide),
                line(loc, guideName, "Esta es tu casa.", "This is your home.",
                     cast: [me(player, .heart, .happy, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-6":
            return [
                narrate(loc, "Sofía won't carry you forever. It's time to build something that's yours.",
                        cast: [me(player, .hips, .happy, x: 0.3), guide(sofia, .hips, .happy, x: 0.7, flipped: true)]),
                line(loc, guideName, "Necesito ayuda en el puesto.", "I need help at the stall.",
                     cast: [me(player, .stand, .surprised, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-7":
            return [
                narrate(loc, "Sunset. You look back at how far you came, and Sofía was there for the hard first lines.",
                        cast: [me(player, .heart, .happy, x: 0.3), guide(sofia, .heart, .happy, x: 0.7, flipped: true)]),
                line(loc, guideName, "¿Qué hiciste ayer?", "What did you do yesterday?",
                     cast: [me(player, .think, .thinking, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-8":
            return [
                narrate(loc, "A kitchen table, a warm light, and a question about the people you left behind.",
                        cast: [me(player, .sip, .sad, x: 0.3, prop: .cup), guide(sofia, .heart, .happy, x: 0.7, flipped: true)]),
                line(loc, guideName, "Háblame de tu familia.", "Tell me about your family.",
                     cast: [me(player, .sip, .happy, x: 0.3, prop: .cup), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-9":
            return [
                narrate(loc, "A dog waits by the bench every morning. Sofía knows his name, and now you will too.",
                        cast: [me(player, .stand, .happy, x: 0.3), guide(sofia, .wave, .laugh, x: 0.7, flipped: true)], shot: .wide),
                line(loc, guideName, "¡Mira, un perro!", "Look, a dog!",
                     cast: [me(player, .cheer, .laugh, x: 0.3), guide(sofia, .point, .laugh, x: 0.7, flipped: true)])
            ]
        case "es-ch-10":
            return [
                narrate(loc, "Night class. A job that pays the rent. A teacher who says your accent is getting better.",
                        cast: [me(player, .think, .thinking, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)]),
                line(loc, guideName, "¿Qué estudias?", "What do you study?",
                     cast: [me(player, .think, .thinking, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-11":
            return [
                narrate(loc, "Friday. Sofía and her friends are heading out, and they expect you to come.",
                        cast: [me(player, .stand, .happy, x: 0.3), guide(sofia, .cheer, .laugh, x: 0.7, flipped: true)]),
                line(loc, guideName, "¿Salimos esta noche?", "Are we going out tonight?",
                     cast: [me(player, .cheer, .laugh, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-12":
            return [
                narrate(loc, "The long road to the coast. Talking about trips is how you dream out loud.",
                        cast: [me(player, .walk, .happy, x: 0.3, prop: .suitcase), guide(sofia, .walk, .happy, x: 0.7, flipped: true)], shot: .wide),
                line(loc, guideName, "¿Adónde quieres ir?", "Where do you want to go?",
                     cast: [me(player, .think, .thinking, x: 0.3), guide(sofia, .point, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-13":
            return [
                narrate("loc_church", "Church steps at golden hour. You don't have to agree to be curious.",
                        cast: [me(player, .shy, .nervous, x: 0.3), guide(sofia, .heart, .happy, x: 0.7, flipped: true)]),
                line("loc_church", guideName, "Cuéntame de tu pueblo.", "Tell me about your hometown.",
                     cast: [me(player, .heart, .happy, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-14":
            return [
                narrate("loc_overlook", "Late on the overlook, the talk turns to what matters, and what you've learned from getting it wrong.",
                        cast: [me(player, .think, .thinking, x: 0.3), guide(sofia, .stand, .happy, x: 0.7, flipped: true)]),
                line("loc_overlook", guideName, "Hablemos de la vida.", "Let's talk about life.",
                     cast: [me(player, .heart, .sad, x: 0.3), guide(sofia, .heart, .happy, x: 0.7, flipped: true)])
            ]
        case "es-ch-15":
            return [
                narrate("loc_harbor", "Dinner by the water. Sofía has someone she wants you to meet.",
                        cast: [me(player, .shy, .nervous, x: 0.22), guide(sofia, .wave, .happy, x: 0.5, flipped: true), other("dani", .stand, .happy, x: 0.8, flipped: true)], shot: .wide),
                line("loc_harbor", "Dani", "Mucho gusto. Me llamo Dani.", "Nice to meet you. My name is Dani.",
                     cast: [me(player, .shy, .happy, x: 0.28), other("dani", .talk, .happy, x: 0.72, flipped: true)]),
                line("loc_harbor", "Dani", "Me gusta tu sonrisa.", "I like your smile.",
                     cast: [me(player, .shy, .flirty, x: 0.28), other("dani", .heart, .flirty, x: 0.72, flipped: true)])
            ]
        default:
            if let firstBeat = chapter.topic.beats.first {
                return [
                    narrate(loc, chapter.storyBeat,
                            cast: [me(player, .stand, .happy, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)]),
                    line(loc, guideName, firstBeat.ask, firstBeat.askEnglish,
                         cast: [me(player, .shy, .thinking, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)])
                ]
            }
            return [
                narrate(loc, chapter.storyBeat,
                        cast: [me(player, .stand, .happy, x: 0.3), guide(sofia, .talk, .happy, x: 0.7, flipped: true)]),
                narrate(loc, chapter.personalStake,
                        cast: [me(player, .think, .thinking, x: 0.3), guide(sofia, .stand, .happy, x: 0.7, flipped: true)])
            ]
        }
    }

    /// The opening after you pick why you came. Three beats, ending in a bare room.
    static func backstory(_ story: Backstory, language: Language, player: CharacterSpec) -> [StoryFrame] {
        let lines = story.narration(for: language)
        let moods: [Expression]
        switch story {
        case .freshStart: moods = [.neutral, .thinking, .sad]
        case .followedSomeone: moods = [.sad, .thinking, .sad]
        case .family: moods = [.thinking, .nervous, .nervous]
        case .someContext: moods = [.thinking, .nervous, .thinking]
        case .jobFellThrough: moods = [.surprised, .sad, .thinking]
        }
        let spots: [(String, Pose, Prop)] = [
            ("loc_busstop", .carry, .suitcase),
            ("scene_road", .walk, .suitcase),
            ("home_room", .shy, .none)
        ]
        return lines.indices.map { i in
            let spot = spots[min(i, spots.count - 1)]
            return StoryFrame(
                location: spot.0,
                cast: [CastMember(id: "me", spec: player, x: 0.5, pose: spot.1, expression: moods[min(i, moods.count - 1)], prop: spot.2)],
                speaker: nil,
                text: lines[i],
                translation: nil,
                shot: .medium
            )
        }
    }
}
