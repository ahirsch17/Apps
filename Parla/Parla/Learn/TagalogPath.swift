import Foundation

/// Tagalog curriculum: 22 scenes across 5 college stages (101–401) and all 7 AP thematic units.
/// Guide: Maya. Keeps legacy IDs (`fil-you`, `fil-feel`, `fil-weather`, `fil-work`) intact.
enum TagalogPath {
    private static func p(
        _ id: String,
        _ english: String,
        _ line: String,
        _ mustHear: [String],
        tip: String = "",
        cue: String = "",
        cueEnglish: String = "",
        nudge: String = "",
        example: String = "",
        gloss: String = ""
    ) -> PathPhrase {
        PathPhrase(
            id: id, english: english, line: line, mustHear: mustHear,
            tip: tip, cue: cue, cueEnglish: cueEnglish, nudge: nudge, example: example, gloss: gloss
        )
    }

    private static func b(
        _ id: String,
        _ ask: String,
        _ askEnglish: String,
        _ accept: [String],
        _ coach: String,
        context: String = "",
        nudge: String = "",
        rephrase: String = "",
        example: String = ""
    ) -> PathBeat {
        PathBeat(
            id: id, ask: ask, askEnglish: askEnglish, accept: accept, coach: coach,
            storyContext: context, nudge: nudge, rephrase: rephrase, example: example
        )
    }

    private static func t(
        _ id: String,
        _ title: String,
        _ emoji: String,
        unit: CurriculumUnit,
        stage: CurriculumStage,
        scene: String,
        situation: String,
        tensePlain: String,
        phrases: [PathPhrase],
        beats: [PathBeat]
    ) -> PathTopic {
        PathTopic(
            id: id, title: title, emoji: emoji, unit: unit, stage: stage,
            tense: situation, tensePlain: tensePlain, sceneAsset: scene,
            phrases: phrases, beats: beats
        )
    }

    static let topics: [PathTopic] = [
        // MARK: - Stage 1 · 101 Survive
        // Cold-start Tagalog: three short lines only. Age / “nice to meet you” wait until the next chapter.
        t("fil-you", "Introducing yourself", "👋", unit: .foundation, stage: .survive, scene: "scene_cafe",
          situation: "Maya greets you at the carinderia. Just hello, your name, and where you're from",
          tensePlain: "Magandang umaga. Ako si… Taga-… ako.",
          phrases: [
            p("fil-you-hello", "Good morning", "Magandang umaga", ["magandang", "umaga"],
              tip: "Ma-gan-dang u-ma-ga. Two words: beautiful + morning. Say it back when she greets you.",
              cue: "Magandang umaga!", cueEnglish: "Good morning!"),
            p("fil-you-name", "My name is…", "Ako si…", ["ako", "si"],
              tip: "Ako = I. Si goes right before a name. Ako si Alex.",
              cue: "Ano ang pangalan mo?", cueEnglish: "What's your name?",
              nudge: "Start with Ako si…", example: "Ako si Alex"),
            p("fil-you-from", "I'm from…", "Taga-… ako", ["taga"],
              tip: "Taga- sticks to the place: Taga-Manila ako, Taga-California ako. Place in the middle, ako at the end.",
              cue: "Taga-saan ka?", cueEnglish: "Where are you from?",
              nudge: "Start with Taga-…")
          ],
          beats: [
            PathBeat(id: "fil-you-q0", ask: "Magandang umaga!", askEnglish: "Good morning!", accept: ["magandang", "umaga"], coach: "Magandang umaga",
                     storyContext: "", confirmsBack: true, sceneOverlay: "kw_cafe"),
            b("fil-you-q1", "Ano ang pangalan mo?", "What's your name?", ["si"], "Ako si…",
              nudge: "Ako si + your name.",
              rephrase: "Ako si + your name.",
              example: "Ako si Sam"),
            b("fil-you-q2", "Taga-saan ka?", "Where are you from?", ["taga"], "Taga-… ako",
              nudge: "Taga- + place + ako.",
              rephrase: "Taga-… ako.")
          ]),

        t("fil-feel", "How are you", "💬", unit: .foundation, stage: .survive, scene: "scene_terrace",
          situation: "Second morning — how you feel, then age if she asks",
          tensePlain: "Ayos lang ako. Pagod ako. Kinakabahan ako. Ikaw? Dalawampung taong gulang ako.",
          phrases: [
            p("fil-feel-ok", "I'm okay", "Ayos lang ako", ["ayos"],
              tip: "Ayos lang = fine / okay. Everyday answer to Kumusta ka?",
              cue: "Kumusta ka?", cueEnglish: "How are you?",
              nudge: "Start with Ayos lang…"),
            p("fil-feel-tired", "I'm tired", "Pagod ako", ["pagod"],
              tip: "Pa-god. Adjective + ako.",
              cue: "Pagod ka ba?", cueEnglish: "Are you tired?",
              nudge: "Pagod = tired."),
            p("fil-feel-nervous", "I'm nervous", "Kinakabahan ako", ["kinakabahan"],
              tip: "Long word — stress ki-na-ka-BA-han. Means my heart is racing a bit.",
              cue: "Kinakabahan ka ba?", cueEnglish: "Are you nervous?",
              nudge: "Starts with Kina-…"),
            p("fil-feel-you", "And you?", "Ikaw?", ["ikaw"],
              tip: "One word: you?",
              cue: "Ayos lang ako.", cueEnglish: "She said she's okay.",
              nudge: "One short word meaning you."),
            p("fil-feel-age", "I'm twenty years old", "Dalawampung taong gulang ako", ["taong", "gulang"],
              tip: "Dalawampu = 20 (linker -ng before taong). Taong gulang = years old. Ako = I. Or casual: Bente anyos ako.",
              cue: "Ilang taon ka na?", cueEnglish: "How old are you?",
              nudge: "Number + taong gulang + ako.",
              gloss: "Dalawampung = 20 · taong gulang = years old · ako = I"),
            p("fil-feel-meet", "Nice to meet you", "Masaya akong makilala ka", ["masaya", "makilala"],
              tip: "Ma-sa-ya a-kong ma-ki-la-la ka. Happy + I + to-meet + you.",
              cue: "Ako si Maya.", cueEnglish: "She told you her name.",
              nudge: "Happy to meet you.")
          ],
          beats: [
            b("fil-feel-q1", "Kumusta ka?", "How are you?", ["ayos", "pagod", "kinakabahan"], "Ayos lang ako",
              nudge: "Tell Maya how you feel.",
              rephrase: "Ayos lang ako, Pagod ako, or Kinakabahan ako."),
            b("fil-feel-q2", "Pagod ka ba?", "Are you tired?", ["pagod", "ayos"], "Pagod ako",
              nudge: "Answer if you're tired or okay.",
              rephrase: "Pagod ako or Ayos lang ako."),
            b("fil-feel-q3", "Kinakabahan ka ba?", "Are you nervous?", ["kinakabahan", "ayos"], "Kinakabahan ako",
              nudge: "Share if you're nervous or fine.",
              rephrase: "Kinakabahan ako or Ayos lang ako."),
            b("fil-feel-q4", "Ilang taon ka na?", "How old are you?", ["gulang", "anyos", "taon"], "Dalawampung taong gulang ako",
              nudge: "Your age — number + taong gulang + ako.",
              rephrase: "Dalawampung taong gulang ako."),
            b("fil-feel-q5", "Ako si Maya.", "I'm Maya.", ["masaya", "makilala"], "Masaya akong makilala ka",
              nudge: "Nice to meet you.",
              rephrase: "Masaya akong makilala ka.")
          ]),

        t("fil-weather", "Weather", "🌤", unit: .foundation, stage: .survive, scene: "scene_plaza",
          situation: "Talking about sun, heat, and sudden rain",
          tensePlain: "Maaraw ngayon. Malamig. Mainit. Umuulan.",
          phrases: [
            p("fil-wx-sun", "It's sunny", "Maaraw ngayon", ["maaraw"],
              cue: "Kumusta ang panahon?", cueEnglish: "How's the weather?"),
            p("fil-wx-cold", "It's cold", "Malamig", ["malamig"],
              cue: "Malamig ba?", cueEnglish: "Is it cold?"),
            p("fil-wx-hot", "It's hot", "Mainit", ["mainit"],
              cue: "Mainit ba?", cueEnglish: "Is it hot?"),
            p("fil-wx-rain", "It's raining", "Umuulan", ["umuulan"],
              cue: "Umuulan ba?", cueEnglish: "Is it raining?")
          ],
          beats: [
            b("fil-wx-q1", "Kumusta ang panahon?", "How's the weather?", ["maaraw", "malamig", "mainit", "umuulan"], "Maaraw ngayon",
              context: "Stepping out onto the sunlit pier.",
              nudge: "Describe today's weather.",
              rephrase: "Maaraw ngayon, Mainit, or Umuulan."),
            b("fil-wx-q2", "Malamig ba o mainit?", "Is it cold or hot?", ["malamig", "mainit"], "Mainit",
              context: "Maya fans herself with a menu.",
              nudge: "Pick cold or hot.",
              rephrase: "Malamig or Mainit."),
            b("fil-wx-q3", "Umuulan ba?", "Is it raining?", ["umuulan", "maaraw"], "Oo, umuulan",
              context: "Clouds drift in from the bay.",
              nudge: "Say if it's raining or sunny.",
              rephrase: "Oo, umuulan or Hindi, maaraw.")
          ]),

        t("fil-way", "Directions", "🧭", unit: .foundation, stage: .survive, scene: "scene_road",
          situation: "Asking where the port is and catching a jeepney",
          tensePlain: "Nasaan ang daungan? Diretso lang. Sa kanan. Sasakay ako ng dyip.",
          phrases: [
            p("fil-way-where", "Where is the port?", "Nasaan ang daungan?", ["nasaan", "daungan"],
              cue: "Ano ang hinahanap mo?", cueEnglish: "What are you looking for?"),
            p("fil-way-straight", "Go straight ahead", "Diretso lang", ["diretso"],
              cue: "Paano pumunta roon?", cueEnglish: "How do I get there?"),
            p("fil-way-right", "On the right", "Sa kanan", ["kanan"],
              cue: "Sa kaliwa o sa kanan?", cueEnglish: "Left or right?"),
            p("fil-way-ride", "I'll ride the jeepney", "Sasakay ako ng dyip", ["sasakay", "dyip"],
              cue: "Paano ka pupunta?", cueEnglish: "How are you going?")
          ],
          beats: [
            b("fil-way-q1", "Ano ang hinahanap mo?", "What are you looking for?", ["daungan", "nasaan"], "Nasaan ang daungan?",
              context: "Two coastal roads meet by the market.",
              nudge: "Ask where the port is.",
              rephrase: "Nasaan ang daungan?"),
            b("fil-way-q2", "Sa kaliwa o sa kanan?", "Left or right?", ["kanan", "diretso"], "Sa kanan",
              context: "Maya points down the palm-lined lane.",
              nudge: "Say right or straight ahead.",
              rephrase: "Sa kanan or Diretso lang."),
            b("fil-way-q3", "Paano ka uuwi?", "How are you getting back?", ["sasakay", "dyip"], "Sasakay ako ng dyip",
              context: "A brightly painted jeepney pulls up.",
              nudge: "Say you'll ride the jeepney.",
              rephrase: "Sasakay ako ng dyip.")
          ]),

        // MARK: - Stage 2 · 102 Daily life
        t("fil-home", "Home & shelter", "🏠", unit: .foundation, stage: .dailyLife, scene: "home_room",
          situation: "Making your rented room feel like yours",
          tensePlain: "Ito ang kwarto ko. Kailangan ko ng tahimik. Bukas ang bintana. Payapa ako rito.",
          phrases: [
            p("fil-home-room", "This is my room", "Ito ang kwarto ko", ["kwarto"],
              cue: "Nasaan ka nakatira?", cueEnglish: "Where are you staying?"),
            p("fil-home-need", "I need a quiet place", "Kailangan ko ng tahimik na lugar", ["kailangan", "tahimik"],
              cue: "Ano ang kailangan mo?", cueEnglish: "What do you need?"),
            p("fil-home-win", "The window is open", "Bukas ang bintana", ["bukas", "bintana"],
              cue: "Mainit ba sa loob?", cueEnglish: "Is it warm inside?"),
            p("fil-home-peace", "I feel at peace here", "Payapa ako rito", ["payapa"],
              cue: "Kumusta ka rito?", cueEnglish: "How do you feel here?")
          ],
          beats: [
            b("fil-home-q1", "Kumusta ang bago mong kwarto?", "How is your new room?", ["kwarto", "payapa"], "Ito ang kwarto ko",
              context: "Maya visits your second-floor room.",
              nudge: "Show your room or say you feel at peace.",
              rephrase: "Ito ang kwarto ko."),
            b("fil-home-q2", "Ano pa ang kailangan mo?", "What else do you need?", ["kailangan", "tahimik"], "Kailangan ko ng tahimik na lugar",
              context: "Unpacked bags sit in the corner.",
              nudge: "Use Kailangan ko ng…",
              rephrase: "Kailangan ko ng tahimik na lugar."),
            b("fil-home-q3", "Kumusta ang pakiramdam mo rito?", "How do you feel here?", ["payapa", "bintana"], "Payapa ako rito",
              context: "Ocean air blows through the window.",
              nudge: "Say you feel at peace here.",
              rephrase: "Payapa ako rito.")
          ]),

        t("fil-work", "Work and study", "💼", unit: .foundation, stage: .dailyLife, scene: "scene_cafe",
          situation: "Talking about daily work and study routines",
          tensePlain: "Nagtatrabaho ako. Nag-aaral ako. Nagtatrabaho at nag-aaral ako. Ano ang trabaho mo?",
          phrases: [
            p("fil-work-work", "I work", "Nagtatrabaho ako", ["nagtatrabaho"],
              cue: "Ano ang trabaho mo?", cueEnglish: "What's your job?"),
            p("fil-work-study", "I study", "Nag-aaral ako", ["aaral"],
              cue: "Nag-aaral ka ba?", cueEnglish: "Do you study?"),
            p("fil-work-both", "I work and I study", "Nagtatrabaho at nag-aaral ako", ["nagtatrabaho", "aaral"],
              cue: "Nagtatrabaho ka ba o nag-aaral?", cueEnglish: "Do you work or study?"),
            p("fil-work-what", "What's your job?", "Ano ang trabaho mo?", ["trabaho"],
              cueEnglish: "Ask what their job is.")
          ],
          beats: [
            b("fil-work-q1", "Ano ang trabaho mo?", "What's your job?", ["nagtatrabaho", "aaral"], "Nagtatrabaho ako",
              context: "Maya sits down with two glasses of calamansi juice.",
              nudge: "Tell her if you work or study.",
              rephrase: "Nagtatrabaho ako or Nag-aaral ako."),
            b("fil-work-q2", "Nagtatrabaho ka ba o nag-aaral?", "Do you work or study?", ["nagtatrabaho", "aaral"], "Nagtatrabaho at nag-aaral ako",
              context: "Your notebook is open next to your bag.",
              nudge: "Mention working and studying.",
              rephrase: "Nagtatrabaho at nag-aaral ako."),
            b("fil-work-q3", "Hindi mo ba itatanong ang sa akin?", "Won't you ask about mine?", ["trabaho"], "Ano ang trabaho mo?",
              context: "She waits with a teasing smile.",
              nudge: "Ask what her job is.",
              rephrase: "Ano ang trabaho mo?")
          ]),

        t("fil-past", "Yesterday", "📖", unit: .foundation, stage: .dailyLife, scene: "scene_terrace",
          situation: "Catching Maya up on what happened yesterday",
          tensePlain: "Nagtrabaho ako kahapon. Napagod ako. Pumunta ako sa parke. Maganda ang araw.",
          phrases: [
            p("fil-past-work", "I worked yesterday", "Nagtrabaho ako kahapon", ["nagtrabaho", "kahapon"],
              cue: "Ano ang ginawa mo kahapon?", cueEnglish: "What did you do yesterday?"),
            p("fil-past-tired", "I got very tired", "Napagod ako nang sobra", ["napagod"],
              cue: "Napagod ka ba kagabi?", cueEnglish: "Were you tired last night?"),
            p("fil-past-park", "I went to the park", "Pumunta ako sa parke", ["pumunta", "parke"],
              cue: "Saan ka pumunta?", cueEnglish: "Where did you go?"),
            p("fil-past-good", "The day went well", "Naging maganda ang araw ko", ["maganda", "araw"],
              cue: "Kumusta ang araw mo?", cueEnglish: "How was your day?")
          ],
          beats: [
            b("fil-past-q1", "Ano ang ginawa mo kahapon?", "What did you do yesterday?", ["nagtrabaho", "pumunta", "parke"], "Nagtrabaho ako kahapon",
              context: "Morning coffee on the porch.",
              nudge: "Say you worked or went to the park.",
              rephrase: "Nagtrabaho ako kahapon."),
            b("fil-past-q2", "Napagod ka ba kagabi?", "Did you get tired last night?", ["napagod"], "Napagod ako nang sobra",
              context: "It looked like a long evening.",
              nudge: "Use Napagod…",
              rephrase: "Oo, napagod ako nang sobra."),
            b("fil-past-q3", "Pero naging maganda ba ang araw?", "Still, was it a good day?", ["maganda", "araw"], "Naging maganda ang araw ko",
              context: "She leans in listening.",
              nudge: "Say your day was good.",
              rephrase: "Oo, naging maganda ang araw ko.")
          ]),

        t("fil-family", "Family", "🏡", unit: .families, stage: .dailyLife, scene: "scene_cabin",
          situation: "Talking about siblings, parents, and missing home",
          tensePlain: "May dalawa akong kapatid. Malayo ang mga magulang ko. Miss ko ang pamilya.",
          phrases: [
            p("fil-fam-sib", "I have two siblings", "May dalawa akong kapatid", ["dalawa", "kapatid"],
              cue: "May mga kapatid ka ba?", cueEnglish: "Do you have siblings?"),
            p("fil-fam-parents", "My parents live far away", "Malayo nakatira ang mga magulang ko", ["magulang", "malayo"],
              cue: "Saan nakatira ang mga magulang mo?", cueEnglish: "Where do your parents live?"),
            p("fil-fam-mom", "I'm close to my mom", "Malapit ako sa nanay ko", ["malapit", "nanay"],
              cue: "Kausap mo ba lagi si nanay?", cueEnglish: "Do you talk to mom often?"),
            p("fil-fam-miss", "I miss my family", "Namimiss ko ang pamilya ko", ["namimiss", "pamilya"],
              cue: "Namimiss mo ba sila?", cueEnglish: "Do you miss them?")
          ],
          beats: [
            b("fil-fam-q1", "May mga kapatid ka ba?", "Do you have siblings?", ["kapatid"], "May dalawa akong kapatid",
              context: "You show family snapshots on your phone.",
              nudge: "Tell her about your siblings.",
              rephrase: "May dalawa akong kapatid."),
            b("fil-fam-q2", "Saan nakatira ang mga magulang mo?", "Where do your parents live?", ["magulang", "malayo"], "Malayo nakatira ang mga magulang ko",
              context: "She asks about your hometown.",
              nudge: "Say your parents live far away.",
              rephrase: "Malayo nakatira ang mga magulang ko."),
            b("fil-fam-q3", "Namimiss mo ba sila?", "Do you miss them?", ["namimiss", "pamilya", "nanay"], "Namimiss ko ang pamilya ko",
              context: "The evening breeze grows quiet.",
              nudge: "Say you miss your family.",
              rephrase: "Oo, namimiss ko ang pamilya ko.")
          ]),

        t("fil-friends", "Friends and plans", "🎉", unit: .contemporary, stage: .dailyLife, scene: "scene_plaza",
          situation: "Making weekend plans with friends in town",
          tensePlain: "May mabubuting kaibigan ako. Mahilig akong magluto. Lalabas tayo mamaya.",
          phrases: [
            p("fil-fr-friends", "I have good friends here", "May mabubuting kaibigan ako rito", ["kaibigan"],
              cue: "May mga kaibigan ka na ba?", cueEnglish: "Do you have friends yet?"),
            p("fil-fr-like", "I like to read and cook", "Mahilig akong magbasa at magluto", ["magbasa", "magluto"],
              cue: "Ano ang libangan mo?", cueEnglish: "What are your hobbies?"),
            p("fil-fr-wknd", "On weekends I rest", "Tuwing weekend nagpapahinga ako", ["nagpapahinga"],
              cue: "Ano ang ginagawa mo sa weekend?", cueEnglish: "What do you do on weekends?"),
            p("fil-fr-tonight", "We're going out tonight", "Lalabas tayo mamayang gabi", ["lalabas", "gabi"],
              cue: "Lalabas ba tayo mamaya?", cueEnglish: "Going out later?")
          ],
          beats: [
            b("fil-fr-q1", "May mga kaibigan ka na ba rito?", "Do you have friends here yet?", ["kaibigan"], "May mabubuting kaibigan ako rito",
              context: "Friday evening by the town plaza.",
              nudge: "Mention your friends here.",
              rephrase: "Oo, may mabubuting kaibigan ako rito."),
            b("fil-fr-q2", "Ano ang gusto mong gawin sa weekend?", "What do you like doing on weekends?", ["magbasa", "magluto", "nagpapahinga"], "Mahilig akong magbasa at magluto",
              context: "Maya wants to invite you over.",
              nudge: "Say what you like or that you rest.",
              rephrase: "Mahilig akong magbasa at magluto."),
            b("fil-fr-q3", "Sasama ka ba mamayang gabi?", "Are you coming out tonight?", ["lalabas", "gabi"], "Lalabas tayo mamayang gabi",
              context: "Music plays down the street.",
              nudge: "Confirm going out tonight.",
              rephrase: "Oo, lalabas tayo mamayang gabi.")
          ]),

        // MARK: - Stage 3 · 201 Community & Identity
        t("fil-city", "Town or city", "🏙️", unit: .families, stage: .community, scene: "scene_plaza",
          situation: "Comparing fast cities with close-knit provincial towns",
          tensePlain: "Maingay sa malaking lungsod. Tahimik sa bayan ko. Magkakakilala ang lahat dito.",
          phrases: [
            p("fil-city-big", "Big cities are noisy", "Maingay sa malalaking lungsod", ["maingay", "lungsod"],
              cue: "Kumusta sa malaking lungsod?", cueEnglish: "How's life in big cities?"),
            p("fil-city-quiet", "My hometown is peaceful", "Tahimik sa bayan ko", ["tahimik", "bayan"],
              cue: "Kumusta ang bayan mo?", cueEnglish: "What's your town like?"),
            p("fil-city-know", "Here everyone knows everyone", "Magkakakilala ang lahat dito", ["magkakakilala", "lahat"],
              cue: "Kilala ba ng mga kapitbahay ang isa't isa?", cueEnglish: "Do neighbors know each other?"),
            p("fil-city-traff", "Traffic moves slowly at noon", "Mabagal ang trapiko sa tanghali", ["mabagal", "trapiko"],
              cue: "Kumusta ang daan?", cueEnglish: "How are the roads?")
          ],
          beats: [
            b("fil-city-q1", "Mas gusto mo ba ang lungsod o tahimik na bayan?", "Do you prefer city or quiet town?", ["tahimik", "bayan", "lungsod"], "Tahimik sa bayan ko",
              context: "Tricycles rumble past the square.",
              nudge: "Contrast quiet town and loud city.",
              rephrase: "Tahimik sa bayan ko."),
            b("fil-city-q2", "Kilala ba kayo ng mga kapitbahay?", "Do neighbors know you all?", ["magkakakilala", "lahat"], "Magkakakilala ang lahat dito",
              context: "Shopkeepers call out greetings.",
              nudge: "Say everyone knows everyone here.",
              rephrase: "Oo, magkakakilala ang lahat dito."),
            b("fil-city-q3", "Kamusta ang trapiko sa tanghali?", "How's traffic at noon?", ["mabagal", "trapiko"], "Mabagal ang trapiko sa tanghali",
              context: "You wait at the crossing.",
              nudge: "Mention slow traffic.",
              rephrase: "Mabagal ang trapiko sa tanghali.")
          ]),

        t("fil-childhood", "Growing up", "🧸", unit: .families, stage: .community, scene: "scene_cabin",
          situation: "Childhood memories, grandma's kitchen, and summer games",
          tensePlain: "Noong bata ako, naglalaro ako sa labas. Laging nagluluto si Lola. Masaya kami.",
          phrases: [
            p("fil-ch-young", "When I was young I played outside", "Noong bata ako, naglalaro ako sa labas", ["bata", "labas"],
              cue: "Ano ang ginagawa mo noong bata ka?", cueEnglish: "What did you do as a kid?"),
            p("fil-ch-lola", "Grandma always cooked warm soup", "Laging nagluluto si Lola ng sabaw", ["lola", "sabaw"],
              cue: "Sino ang nagluluto noon?", cueEnglish: "Who used to cook?"),
            p("fil-ch-sun", "We played till sunset", "Naglalaro kami hanggang dapithapon", ["naglalaro", "dapithapon"],
              cue: "Hanggang kailan kayo sa labas?", cueEnglish: "How late were you out?"),
            p("fil-ch-happy", "We were happy with simple things", "Masaya kami sa simpleng bagay", ["masaya", "simpleng"],
              cue: "Kumusta ang pagkabata mo?", cueEnglish: "How was childhood?")
          ],
          beats: [
            b("fil-ch-q1", "Ano ang ginagawa mo noong bata ka?", "What did you do as a child?", ["bata", "labas", "naglalaro"], "Noong bata ako, naglalaro ako sa labas",
              context: "Sharing old stories on the porch.",
              nudge: "Say you played outside as a child.",
              rephrase: "Noong bata ako, naglalaro ako sa labas."),
            b("fil-ch-q2", "Sino ang nagluluto sa bahay noon?", "Who cooked at home back then?", ["lola", "sabaw"], "Laging nagluluto si Lola ng sabaw",
              context: "Warm soup simmers in the kitchen.",
              nudge: "Mention Lola cooking.",
              rephrase: "Laging nagluluto si Lola ng sabaw."),
            b("fil-ch-q3", "Masaya ba kayo kahit simple lang?", "Were you happy even with little?", ["masaya", "simpleng"], "Masaya kami sa simpleng bagay",
              context: "Maya nods warmly.",
              nudge: "Say you were happy with simple things.",
              rephrase: "Oo, masaya kami sa simpleng bagay.")
          ]),

        t("fil-community", "Helping out", "🤝", unit: .families, stage: .community, scene: "scene_stall",
          situation: "Pitching in with neighbors (bayanihan)",
          tensePlain: "Tumutulong ako sa barangay. Naglilinis kami ng parke. Sama-sama tayong nagtutulungan.",
          phrases: [
            p("fil-com-help", "I help in the neighborhood", "Tumutulong ako sa barangay", ["tumutulong", "barangay"],
              cue: "Saan ka tumutulong?", cueEnglish: "Where do you help?"),
            p("fil-com-park", "We clean the park together", "Naglilinis kami ng parke nang sama-sama", ["naglilinis", "parke"],
              cue: "Ano ang gagawin natin sa Sabado?", cueEnglish: "What are we doing Saturday?"),
            p("fil-com-kids", "I read stories to the kids", "Nagbabasa ako ng kwento sa mga bata", ["nagbabasa", "bata"],
              cue: "Paano ka tumutulong sa mga bata?", cueEnglish: "How do you help kids?"),
            p("fil-com-unity", "Together everything gets lighter", "Kapag sama-sama, gumagaan ang gawain", ["sama", "gumagaan"],
              cue: "Bakit mahalaga ang bayanihan?", cueEnglish: "Why does helping together matter?")
          ],
          beats: [
            b("fil-com-q1", "Paano ka tumutulong sa Sabado?", "How are you helping Saturday?", ["tumutulong", "barangay", "parke"], "Tumutulong ako sa barangay",
              context: "Neighbors gather with brooms and baskets.",
              nudge: "Say you help in the neighborhood or clean the park.",
              rephrase: "Tumutulong ako sa barangay."),
            b("fil-com-q2", "Ano ang ginagawa mo sa library?", "What do you do at the library?", ["nagbabasa", "bata"], "Nagbabasa ako ng kwento sa mga bata",
              context: "Children sit under the mango tree.",
              nudge: "Say you read stories to the kids.",
              rephrase: "Nagbabasa ako ng kwento sa mga bata."),
            b("fil-com-q3", "Kaya ba natin ito ngayong umaga?", "Can we finish this morning?", ["sama", "gumagaan"], "Kapag sama-sama, gumagaan ang gawain",
              context: "Half the square is already swept clean.",
              nudge: "Share the spirit of working together.",
              rephrase: "Kapag sama-sama, gumagaan ang gawain.")
          ]),

        t("fil-roots", "Where you're from", "🕊️", unit: .identities, stage: .community, scene: "loc_church",
          situation: "Heritage, home languages, and belonging",
          tensePlain: "Sa bahay dalawang wika ang gamit namin. Ipinagmamalaki ko ang pinagmulan ko.",
          phrases: [
            p("fil-roots-lang", "At home we speak two languages", "Sa bahay dalawang wika ang gamit namin", ["dalawang", "wika"],
              cue: "Anong wika sa bahay ninyo?", cueEnglish: "What language is at your home?"),
            p("fil-roots-proud", "I'm proud of my roots", "Ipinagmamalaki ko ang pinagmulan ko", ["pinagmulan"],
              cue: "Ano ang tingin mo sa pinagmulan mo?", cueEnglish: "How do you view your roots?"),
            p("fil-roots-bridge", "This language connects us", "Pinag-uugnay tayo ng wikang ito", ["uugnay", "wikang"],
              cue: "Bakit ka nag-aaral ng Tagalog?", cueEnglish: "Why study Tagalog?"),
            p("fil-roots-home", "Stories keep memory alive", "Buhay ang alaala sa mga kwento", ["alaala", "kwento"],
              cue: "Paano nabubuhay ang kasaysayan?", cueEnglish: "How does family history stay alive?")
          ],
          beats: [
            b("fil-roots-q1", "Anong wika ang gamit sa bahay ninyo?", "What languages are used in your home?", ["dalawang", "wika"], "Sa bahay dalawang wika ang gamit namin",
              context: "Evening bells echo from the old plaza church.",
              nudge: "Say two languages are used at home.",
              rephrase: "Sa bahay dalawang wika ang gamit namin."),
            b("fil-roots-q2", "Ano ang nararamdaman mo sa iyong pinagmulan?", "How do you feel about your roots?", ["pinagmulan", "alaala"], "Ipinagmamalaki ko ang pinagmulan ko",
              context: "Maya listens quietly.",
              nudge: "Say you are proud of your roots.",
              rephrase: "Ipinagmamalaki ko ang pinagmulan ko."),
            b("fil-roots-q3", "Bakit mo ipinagpapatuloy ang pag-aaral?", "Why keep studying?", ["uugnay", "wikang"], "Pinag-uugnay tayo ng wikang ito",
              context: "She points between you two.",
              nudge: "Say this language connects us.",
              rephrase: "Pinag-uugnay tayo ng wikang ito.")
          ]),

        t("fil-holidays", "Holidays & customs", "🏮", unit: .identities, stage: .community, scene: "scene_sunset",
          situation: "Fiestas, shared meals, and keeping customs alive",
          tensePlain: "Nagtitipon ang buong pamilya. Nagluluto kami ng espesyal na pagkain.",
          phrases: [
            p("fil-hol-gather", "The whole family gathers", "Nagtitipon ang buong pamilya", ["nagtitipon", "pamilya"],
              cue: "Paano kayo nagdiriwang?", cueEnglish: "How do you celebrate?"),
            p("fil-hol-food", "We cook a special meal", "Nagluluto kami ng espesyal na pagkain", ["espesyal", "pagkain"],
              cue: "Ano ang handa ninyo?", cueEnglish: "What food do you prepare?"),
            p("fil-hol-trad", "We keep our traditions alive", "Pinananatili naming buhay ang tradisyon", ["buhay", "tradisyon"],
              cue: "Mahalaga ba ang tradisyon?", cueEnglish: "Are traditions important?"),
            p("fil-hol-music", "Laughter fills the whole house", "Napupuno ng tawanan ang bahay", ["tawanan", "bahay"],
              cue: "Kumusta ang pista?", cueEnglish: "How's the fiesta?")
          ],
          beats: [
            b("fil-hol-q1", "Paano nagdiriwang ang pamilya mo?", "How does your family celebrate?", ["nagtitipon", "pamilya", "tawanan"], "Nagtitipon ang buong pamilya",
              context: "Paper lanterns sway over the pier.",
              nudge: "Say the whole family gathers.",
              rephrase: "Nagtitipon ang buong pamilya."),
            b("fil-hol-q2", "Ano ang inihahanda ninyo sa mesa?", "What do you prepare on the table?", ["espesyal", "pagkain"], "Nagluluto kami ng espesyal na pagkain",
              context: "Savory smells drift from nearby kitchens.",
              nudge: "Say you cook a special meal.",
              rephrase: "Nagluluto kami ng espesyal na pagkain."),
            b("fil-hol-q3", "Bakit mahalaga ang mga tradisyong ito?", "Why do these traditions matter?", ["buhay", "tradisyon"], "Pinananatili naming buhay ang tradisyon",
              context: "Fireworks glow across the bay.",
              nudge: "Say you keep traditions alive.",
              rephrase: "Pinananatili naming buhay ang tradisyon.")
          ]),

        t("fil-register", "Polite vs casual", "🎩", unit: .identities, stage: .community, scene: "scene_cafe",
          situation: "Showing respect with po and opo vs talking casually with friends",
          tensePlain: "Puwede po bang magtanong? Salamat po. Sa kaibigan, walang po.",
          phrases: [
            p("fil-reg-ask", "May I ask politely?", "Puwede po bang magtanong?", ["puwede", "po"],
              tip: "Add po when speaking to elders or strangers.", cue: "Paano magtanong sa matanda?", cueEnglish: "How to ask an elder?"),
            p("fil-reg-sorry", "Excuse me, one moment please", "Pasensya na po, sandali lang", ["pasensya", "po"],
              cue: "Paano humingi ng paumanhin?", cueEnglish: "How to say excuse me politely?"),
            p("fil-reg-casual", "With friends, you can drop po", "Sa kaibigan, puwede nang walang po", ["kaibigan", "walang"],
              cue: "Kailan hindi kailangan ang po?", cueEnglish: "When is po optional?"),
            p("fil-reg-respect", "Politeness shows warmth and respect", "Ang paggalang ay nagbubukas ng pinto", ["paggalang", "pinto"],
              cue: "Bakit mahalaga ang po?", cueEnglish: "Why does po matter?")
          ],
          beats: [
            b("fil-reg-q1", "Paano ka magtatanong sa isang lola?", "How do you ask a grandmother?", ["puwede", "po", "pasensya"], "Puwede po bang magtanong?",
              context: "An elderly woman sells flowers at the corner.",
              nudge: "Include polite po in your ask.",
              rephrase: "Puwede po bang magtanong?"),
            b("fil-reg-q2", "Kailangan mo pa bang mag-po sa akin?", "Do you still need po with me?", ["kaibigan", "walang"], "Sa kaibigan, puwede nang walang po",
              context: "Maya laughs when you get too formal.",
              nudge: "Say with friends you don't need po.",
              rephrase: "Hindi na, sa kaibigan puwede nang walang po."),
            b("fil-reg-q3", "Bakit mahalaga ang magalang na pananalita?", "Why is respectful speech important?", ["paggalang", "pinto"], "Ang paggalang ay nagbubukas ng pinto",
              context: "The flower seller hands you an extra bloom.",
              nudge: "Say respect opens doors.",
              rephrase: "Ang paggalang ay nagbubukas ng pinto.")
          ]),

        // MARK: - Stage 4 · 301 Ideas & Culture
        t("fil-art", "Art & music", "🎨", unit: .beauty, stage: .culture, scene: "scene_plaza",
          situation: "Street murals, island music, and what moves you",
          tensePlain: "Nakaaantig ang kantang ito. May kwento ang bawat sining.",
          phrases: [
            p("fil-art-song", "This song touches the heart", "Nakaaantig ang kantang ito", ["nakaaantig", "kantang"],
              cue: "Ano ang nararamdaman mo sa kanta?", cueEnglish: "How does the song feel?"),
            p("fil-art-story", "Art tells a living story", "May buhay na kwento ang sining", ["kwento", "sining"],
              cue: "Ano ang ipinapakita ng pintura?", cueEnglish: "What does the mural show?"),
            p("fil-art-gal", "I enjoy local galleries", "Gusto kong bumisita sa lokal na galeriya", ["lokal", "galeriya"],
              cue: "Pumupunta ka ba sa museo?", cueEnglish: "Do you visit museums?"),
            p("fil-art-unite", "Music brings everyone together", "Pinagsasama ng musika ang lahat", ["musika", "lahat"],
              cue: "Ano ang dala ng musika?", cueEnglish: "What does music bring?")
          ],
          beats: [
            b("fil-art-q1", "Ano ang nakikita mo sa mural na iyan?", "What do you see in that mural?", ["kwento", "sining"], "May buhay na kwento ang sining",
              context: "Bright sea murals cover the market wall.",
              nudge: "Say art tells a living story.",
              rephrase: "May buhay na kwento ang sining."),
            b("fil-art-q2", "Nagustuhan mo ba ang tugtog?", "Did you like the music?", ["nakaaantig", "kantang"], "Nakaaantig ang kantang ito",
              context: "Someone strums an acoustic guitar by the pier.",
              nudge: "Say the song touches the heart.",
              rephrase: "Oo, nakaaantig ang kantang ito."),
            b("fil-art-q3", "Ano ang dala ng musika sa plaza?", "What does music bring to the plaza?", ["musika", "lahat"], "Pinagsasama ng musika ang lahat",
              context: "People hum along as evening falls.",
              nudge: "Say music brings everyone together.",
              rephrase: "Pinagsasama ng musika ang lahat.")
          ]),

        t("fil-design", "Buildings & style", "🏛️", unit: .beauty, stage: .culture, scene: "loc_church",
          situation: "Old wooden houses beside modern seaside design",
          tensePlain: "May kasaysayan ang lumang bahay. Nakakatipid ang bagong disenyo. May kahulugan ang estilo.",
          phrases: [
            p("fil-des-old", "Old houses carry history", "May kasaysayan ang mga lumang bahay", ["kasaysayan", "lumang"],
              cue: "Gusto mo ba ang lumang arkitektura?", cueEnglish: "Do you like old buildings?"),
            p("fil-des-mod", "Modern design stays cool", "Presko ang modernong disenyo", ["presko", "disenyo"],
              cue: "Ano ang maganda sa bagong gusali?", cueEnglish: "What's good about new design?"),
            p("fil-des-style", "Clothes express who we are", "Ipinapakita ng damit kung sino tayo", ["damit", "sino"],
              cue: "Mahalaga ba ang estilo?", cueEnglish: "Does style matter?"),
            p("fil-des-mix", "Old and new blend naturally", "Maganda ang halo ng luma at bago", ["halo", "luma"],
              cue: "Bagay ba silang magkatabi?", cueEnglish: "Do they fit side by side?")
          ],
          beats: [
            b("fil-des-q1", "Bakit mo gusto ang mga lumang bahay rito?", "Why do you like the old houses here?", ["kasaysayan", "lumang"], "May kasaysayan ang mga lumang bahay",
              context: "Capiz-shell windows glow beside a sleek café.",
              nudge: "Say old houses carry history.",
              rephrase: "May kasaysayan ang mga lumang bahay."),
            b("fil-des-q2", "Bagay ba ang luma at bago rito?", "Do old and new fit together here?", ["halo", "luma", "disenyo", "presko"], "Maganda ang halo ng luma at bago",
              context: "Sea breeze moves through open vents.",
              nudge: "Mention the blend or cool modern design.",
              rephrase: "Maganda ang halo ng luma at bago."),
            b("fil-des-q3", "Ano ang sinasabi ng estilo natin?", "What does our style say?", ["damit", "sino"], "Ipinapakita ng damit kung sino tayo",
              context: "Walking past local weavers' stalls.",
              nudge: "Say clothes show who we are.",
              rephrase: "Ipinapakita ng damit kung sino tayo.")
          ]),

        t("fil-tech", "Phones & technology", "📱", unit: .science, stage: .culture, scene: "scene_cafe",
          situation: "Weighing phone convenience against real face-to-face talk",
          tensePlain: "Malaking tulong ang cellphone, pero nakakaabala minsan. Mas maganda ang harapang usapan.",
          phrases: [
            p("fil-tech-help", "The phone helps every day", "Malaking tulong ang cellphone araw-araw", ["tulong", "cellphone"],
              cue: "Nakatutulong ba ang cellphone?", cueEnglish: "Does your phone help?"),
            p("fil-tech-dist", "Endless alerts distract us", "Nakakaabala ang sunod-sunod na mensahe", ["nakakaabala", "mensahe"],
              cue: "Ano ang problema sa sobrang gamit?", cueEnglish: "What's the problem with overuse?"),
            p("fil-tech-away", "I put it away at meals", "Itinatago ko ito habang kumakain", ["itinatago", "kumakain"],
              cue: "Paano ka nagpapahinga sa screen?", cueEnglish: "How do you take breaks?"),
            p("fil-tech-talk", "Talking in person is best", "Pinakamaganda pa rin ang harapang usapan", ["harapang", "usapan"],
              cue: "Chat lang ba o kita tayo?", cueEnglish: "Just chat or meet up?")
          ],
          beats: [
            b("fil-tech-q1", "Nakatutulong ba ang telepono sa biyahe?", "Does your phone help while traveling?", ["tulong", "cellphone"], "Malaking tulong ang cellphone araw-araw",
              context: "Maya shows a ferry timetable on her screen.",
              nudge: "Admit it helps every day.",
              rephrase: "Oo, malaking tulong ang cellphone araw-araw."),
            b("fil-tech-q2", "Kailan nakakasira ng oras ang cellphone?", "When does the phone ruin the moment?", ["nakakaabala", "mensahe", "itinatago"], "Nakakaabala ang sunod-sunod na mensahe",
              context: "Phones buzz at the next table.",
              nudge: "Mention distracting alerts or putting it away.",
              rephrase: "Nakakaabala ang sunod-sunod na mensahe."),
            b("fil-tech-q3", "Sapat na ba ang chat?", "Is texting enough?", ["harapang", "usapan"], "Pinakamaganda pa rin ang harapang usapan",
              context: "She pours fresh tea.",
              nudge: "Say in-person talk is best.",
              rephrase: "Hindi, pinakamaganda pa rin ang harapang usapan.")
          ]),

        t("fil-science", "Science & health", "🔬", unit: .science, stage: .culture, scene: "loc_classroom",
          situation: "Health habits, sleep research, and checking facts",
          tensePlain: "May bagong tuklas ang mga siyentipiko. Mahalaga ang sapat na tulog.",
          phrases: [
            p("fil-sci-found", "Scientists discovered new facts", "May bagong tuklas ang mga siyentipiko", ["tuklas", "siyentipiko"],
              cue: "Ano ang nabasa mo sa balita?", cueEnglish: "What did you read in the news?"),
            p("fil-sci-sleep", "Good sleep protects health", "Pinoprotektahan ng sapat na tulog ang kalusugan", ["tulog", "kalusugan"],
              cue: "Paano alagaan ang katawan?", cueEnglish: "How to care for the body?"),
            p("fil-sci-check", "Check sources before sharing", "Suriin muna ang pinagmulan bago ibahagi", ["suriin", "pinagmulan"],
              cue: "Totoo ba lahat ng nababasa online?", cueEnglish: "Is everything online true?"),
            p("fil-sci-tool", "Science guides better choices", "Gabay ang agham sa tamang desisyon", ["agham", "desisyon"],
              cue: "Paano tumutulong ang agham?", cueEnglish: "How does science help?")
          ],
          beats: [
            b("fil-sci-q1", "Ano ang bago sa artikulong nabasa mo?", "What's new in the article you read?", ["tuklas", "siyentipiko"], "May bagong tuklas ang mga siyentipiko",
              context: "Morning radio talks about a new health study.",
              nudge: "Say scientists discovered new facts.",
              rephrase: "May bagong tuklas ang mga siyentipiko."),
            b("fil-sci-q2", "Ano ang susi sa malusog na araw?", "What's key to a healthy day?", ["tulog", "kalusugan"], "Pinoprotektahan ng sapat na tulog ang kalusugan",
              context: "You talk about juggling work and study.",
              nudge: "Mention sleep protecting health.",
              rephrase: "Pinoprotektahan ng sapat na tulog ang kalusugan."),
            b("fil-sci-q3", "Dapat bang paniwalaan agad ang lahat online?", "Should we trust everything online right away?", ["suriin", "pinagmulan", "agham"], "Suriin muna ang pinagmulan bago ibahagi",
              context: "Maya raises an eyebrow at a viral post.",
              nudge: "Say to check the source first.",
              rephrase: "Hindi, suriin muna ang pinagmulan bago ibahagi.")
          ]),

        t("fil-change", "Daily life & change", "⏳", unit: .contemporary, stage: .culture, scene: "loc_overlook",
          situation: "Comparing life before constant screens with today",
          tensePlain: "Noon mas mabagal ang takbo ng buhay. Ngayon mabilis ang pagbabago.",
          phrases: [
            p("fil-chg-old", "Before smartphones life was slower", "Noon mas mabagal ang takbo ng buhay", ["noon", "mabagal"],
              cue: "Kumusta ang buhay noon?", cueEnglish: "What was life like before?"),
            p("fil-chg-now", "Today everything moves faster", "Ngayon mabilis magbago ang lahat", ["mabilis", "magbago"],
              cue: "Ano ang nagbago ngayon?", cueEnglish: "What changed now?"),
            p("fil-chg-habit", "Small habits shape the year", "Ang maliliit na gawi ang humuhubog sa taon", ["gawi", "taon"],
              cue: "Ano ang nakakaapekto sa buhay?", cueEnglish: "What shapes life?"),
            p("fil-chg-bal", "Balance takes daily intention", "Ang balanse ay sinasadyang piliin", ["balanse", "piliin"],
              cue: "Paano mahanap ang kapayapaan?", cueEnglish: "How do you find calm?")
          ],
          beats: [
            b("fil-chg-q1", "Ano ang pagkakaiba ng buhay noon?", "How was life different back then?", ["noon", "mabagal"], "Noon mas mabagal ang takbo ng buhay",
              context: "Watching dusk settle over the bay.",
              nudge: "Say life moved slower before.",
              rephrase: "Noon mas mabagal ang takbo ng buhay."),
            b("fil-chg-q2", "Bakit parang ang bilis ng panahon ngayon?", "Why does time feel so fast now?", ["mabilis", "magbago"], "Ngayon mabilis magbago ang lahat",
              context: "Boats speed across the strait.",
              nudge: "Say everything changes fast now.",
              rephrase: "Ngayon mabilis magbago ang lahat."),
            b("fil-chg-q3", "Paano mo pinapanatili ang balanse?", "How do you keep your balance?", ["balanse", "piliin", "gawi"], "Ang balanse ay sinasadyang piliin",
              context: "Maya waits quietly for your thought.",
              nudge: "Mention choosing balance or small habits.",
              rephrase: "Ang balanse ay sinasadyang piliin.")
          ]),

        // MARK: - Stage 5 · 401 Nuance & Argument
        t("fil-planet", "City & planet", "🌍", unit: .global, stage: .debate, scene: "scene_road",
          situation: "Protecting seas, transit, and the next generation",
          tensePlain: "Kung ako ang alkalde, aayusin ko ang transportasyon. Dapat ingatan ang tubig.",
          phrases: [
            p("fil-pl-mayor", "If I were mayor, I'd improve transit", "Kung ako ang alkalde, aayusin ko ang transportasyon", ["alkalde", "transportasyon"],
              tip: "Kung + noun = if I were…", cue: "Ano ang gagawin mo kung ikaw ang alkalde?", cueEnglish: "What would you do as mayor?"),
            p("fil-pl-water", "We must protect clean water", "Dapat nating ingatan ang malinis na tubig", ["ingatan", "tubig"],
              cue: "Ano ang una nating pangalagaan?", cueEnglish: "What should we guard first?"),
            p("fil-pl-city", "Towns must act alongside families", "Kailangang kumilos ang buong lungsod", ["kumilos", "lungsod"],
              cue: "Sapat na ba ang gawa sa bahay?", cueEnglish: "Is home effort enough?"),
            p("fil-pl-kids", "Future generations depend on us", "Umaasa sa atin ang susunod na henerasyon", ["umaasa", "henerasyon"],
              cue: "Para kanino ito?", cueEnglish: "Who is this for?")
          ],
          beats: [
            b("fil-pl-q1", "Kung ikaw ang alkalde, ano ang uunahin mo?", "If you were mayor, what comes first?", ["alkalde", "transportasyon", "tubig"], "Kung ako ang alkalde, aayusin ko ang transportasyon",
              context: "Standing beside the busy sea highway.",
              nudge: "Use Kung ako ang alkalde…",
              rephrase: "Kung ako ang alkalde, aayusin ko ang transportasyon."),
            b("fil-pl-q2", "Ano ang pinakamahalagang yaman sa isla?", "What's the island's most precious resource?", ["ingatan", "tubig", "kumilos"], "Dapat nating ingatan ang malinis na tubig",
              context: "Fishing boats anchor near clear shallows.",
              nudge: "Say we must protect clean water.",
              rephrase: "Dapat nating ingatan ang malinis na tubig."),
            b("fil-pl-q3", "Bakit natin ginagawa ito ngayon?", "Why do this right now?", ["umaasa", "henerasyon"], "Umaasa sa atin ang susunod na henerasyon",
              context: "Kids walk home along the seawall.",
              nudge: "Say the next generation depends on us.",
              rephrase: "Umaasa sa atin ang susunod na henerasyon.")
          ]),

        t("fil-argue", "Making your case", "⚖️", unit: .global, stage: .debate, scene: "loc_harbor",
          situation: "Building a structured argument with clear transitions",
          tensePlain: "Una sa lahat… Sa isang banda… sa kabilang banda… Halimbawa… Sa kabuuan…",
          phrases: [
            p("fil-arg-first", "First of all, costs matter", "Una sa lahat, mahalaga ang gastos", ["una", "gastos"],
              cue: "Paano mo sisimulan ang punto mo?", cueEnglish: "How do you open your point?"),
            p("fil-arg-sides", "On one hand yes, on the other no", "Sa isang banda oo, sa kabilang banda hindi", ["banda", "kabilang"],
              cue: "May dalawang panig ba?", cueEnglish: "Are there two sides?"),
            p("fil-arg-ex", "For example, look at public transit", "Halimbawa, tingnan ang pampublikong sasakyan", ["halimbawa", "sasakyan"],
              cue: "May halimbawa ka ba?", cueEnglish: "Do you have an example?"),
            p("fil-arg-end", "Overall, balance wins", "Sa kabuuan, balanse ang panalo", ["kabuuan", "balanse"],
              cue: "Ano ang buod mo?", cueEnglish: "What is your conclusion?")
          ],
          beats: [
            b("fil-arg-q1", "Paano mo sisimulan ang paliwanag mo?", "How do you begin your explanation?", ["una", "gastos"], "Una sa lahat, mahalaga ang gastos",
              context: "Dinner conversation by the harbor.",
              nudge: "Start with Una sa lahat…",
              rephrase: "Una sa lahat, mahalaga ang gastos."),
            b("fil-arg-q2", "May konkreto ka bang halimbawa?", "Do you have a concrete example?", ["halimbawa", "sasakyan", "banda", "kabilang"], "Halimbawa, tingnan ang pampublikong sasakyan",
              context: "Maya waits for your evidence.",
              nudge: "Give an example or mention both sides.",
              rephrase: "Halimbawa, tingnan ang pampublikong sasakyan."),
            b("fil-arg-q3", "Ano ang panghuling pasya mo?", "What is your final conclusion?", ["kabuuan", "balanse"], "Sa kabuuan, balanse ang panalo",
              context: "Everyone nods around the table.",
              nudge: "Sum up with Sa kabuuan…",
              rephrase: "Sa kabuuan, balanse ang panalo.")
          ])
    ]

    // MARK: - Tagalog Rules & Time Machine

    static let rules = LanguageRules(
        optionalWords: ["ako", "ikaw", "ka", "siya", "kami", "tayo", "kayo", "sila", "oo", "hindi", "po", "opo", "na", "lang", "nang"],
        polarityWords: ["hindi", "huwag", "wala"],
        polite: .init(
            hello: ["kumusta", "magandang umaga", "magandang hapon", "magandang gabi", "hello"],
            please: ["pakiusap", "paki", "pasensya", "po"],
            thanks: ["salamat", "maraming salamat"],
            goodbye: ["paalam", "ingat", "sige po", "hanggang sa muli"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "___ ako sa opisina kahapon.", cue: "Yesterday (completed)", options: ["Nagtrabaho", "Nagtatrabaho", "Magtatrabaho", "Magtrabaho"], answer: "Nagtrabaho", tense: "completed aspect (past)"),
            TenseItem(id: 2, sentence: "___ ako ngayon sa library.", cue: "Right now (ongoing)", options: ["Nag-aaral", "Nag-aral", "Mag-aaral", "Aral"], answer: "Nag-aaral", tense: "contemplated/ongoing aspect (present)"),
            TenseItem(id: 3, sentence: "___ tayo sa dagat bukas.", cue: "Tomorrow (future)", options: ["Pupunta", "Pumunta", "Pumupunta", "Punta"], answer: "Pupunta", tense: "contemplated aspect (future)"),
            TenseItem(id: 4, sentence: "Noong bata ako, ___ ako sa labas.", cue: "Used to play (habitual past)", options: ["naglalaro", "maglalaro", "laro", "paglalaro"], answer: "naglalaro", tense: "imperfective habit"),
            TenseItem(id: 5, sentence: "Kagabi ___ kami ng mainit na sabaw.", cue: "Last night (ate, completed)", options: ["kumain", "kakain", "kumakain", "kain"], answer: "kumain", tense: "completed aspect (past)"),
            TenseItem(id: 6, sentence: "Tuwing umaga ___ siya ng kape.", cue: "Every morning (habit)", options: ["umiinom", "iinom", "uminom", "inom"], answer: "umiinom", tense: "ongoing aspect (present habit)"),
            TenseItem(id: 7, sentence: "Sa susunod na linggo ___ siya sa Maynila.", cue: "Next week (will travel)", options: ["bibisita", "bumisita", "bumibisita", "bisita"], answer: "bibisita", tense: "contemplated aspect (future)"),
            TenseItem(id: 8, sentence: "Kahapon ___ siya ng liham sa nanay niya.", cue: "Yesterday (wrote)", options: ["sumulat", "susulat", "sumusulat", "sulat"], answer: "sumulat", tense: "completed aspect (past)"),
            TenseItem(id: 9, sentence: "Ngayon ___ kami sa parke kasama ang mga kapitbahay.", cue: "Right now (cleaning)", options: ["naglilinis", "naglinis", "maglilinis", "linis"], answer: "naglilinis", tense: "ongoing aspect (present)"),
            TenseItem(id: 10, sentence: "Bukas ___ ako ng maaga para sa trabaho.", cue: "Tomorrow morning (will wake up)", options: ["gigising", "gumising", "gumigising", "gising"], answer: "gigising", tense: "contemplated aspect (future)")
        ],
        wordSuffixAccepts: { word, token in
            // Handle Tagalog -ng linker on stems/words (e.g. "bata" / "batang", "kanta" / "kantang", "bagay")
            if word == token + "ng" || word == token + "g" || token == word + "ng" { return true }
            return false
        }
    )
}
