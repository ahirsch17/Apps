import Foundation

/// Brazilian Portuguese curriculum: 22 scenes across the five stages (101–401), with the seven street-survival
/// scenes from PortugueseSurvival woven in. Guide: Júlia.
///
/// Conventions:
/// - Brazilian Portuguese first (pt-BR). Where Portugal differs (ementa, autocarro, está a chover, tu), the tips say so.
/// - Everyday speech is taught: você, a gente, "Tudo bem?", "Pois não?", Pix, saudade.
/// - Lines that depend on the speaker's gender are written masculine and rewritten for a woman (cansado → cansada,
///   obrigado → obrigada). See `speakerAdjectives`.
enum PortuguesePath {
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
        lines: String,
        phrases: [PathPhrase],
        beats: [PathBeat]
    ) -> PathTopic {
        PathTopic(
            id: id, title: title, emoji: emoji, unit: unit, stage: stage,
            situation: situation, summaryLines: lines, sceneAsset: scene,
            phrases: phrases, beats: beats
        )
    }

    /// Core topics and the survival topics, in teaching order. Survival scenes sit where the learner first needs them.
    static let topics: [PathTopic] = {
        let core = Dictionary(uniqueKeysWithValues: coreTopics.map { ($0.id, $0) })
        let survival = Dictionary(uniqueKeysWithValues: PortugueseSurvival.topics.map { ($0.id, $0) })
        let order = [
            "pt-you", "pt-feel", "pt-weather", "pt-sv-repair", "pt-sv-prices", "pt-sv-clock", "pt-way", "pt-sv-way",
            "pt-home", "pt-sv-shop", "pt-sv-eat", "pt-work", "pt-past", "pt-family", "pt-sv-describe",
            "pt-friends", "pt-sv-trouble", "pt-city", "pt-childhood", "pt-community", "pt-roots",
            "pt-holidays", "pt-register", "pt-art", "pt-design", "pt-tech", "pt-science", "pt-change",
            "pt-planet", "pt-argue"
        ]
        return order.compactMap { core[$0] ?? survival[$0] }
    }()

    static let coreTopics: [PathTopic] = [
        // MARK: - Stage 1 · 101 Survive
        t("pt-you", "Introducing yourself", "👋", unit: .foundation, stage: .survive, scene: "scene_cafe",
          situation: "Júlia leans over the counter and asks who you are",
          lines: "Oi. Meu nome é… Tenho vinte anos. Sou de… Muito prazer.",
          phrases: [
            p("pt-you-hello", "Hello", "Oi", ["oi"],
              tip: "The everyday hello. Open with it, then say your name.", cue: "Oi!", cueEnglish: "Hello!"),
            p("pt-you-name", "My name is…", "Meu nome é…", ["meu", "nome"],
              tip: "Then your name. You'll also hear Eu me chamo… or just Me chamo…",
              cue: "Como você se chama?", cueEnglish: "What's your name?",
              nudge: "Meu nome é + your name.", example: "Meu nome é Maya"),
            p("pt-you-age", "I'm twenty years old", "Tenho vinte anos", ["tenho", "anos"],
              tip: "Portuguese ages with ter (to have): you “have” years. Swap vinte for your number.",
              cue: "Quantos anos você tem?", cueEnglish: "How old are you?",
              nudge: "Start with Tenho + number + anos.",
              gloss: "Tenho = I have · vinte = 20 · anos = years"),
            p("pt-you-from", "I'm from…", "Sou de…", ["sou"],
              tip: "Sou de + your city: Sou de Boston. Most countries take an article, so de + os becomes dos: Sou dos Estados Unidos, Sou do Brasil.",
              cue: "De onde você é?", cueEnglish: "Where are you from?",
              nudge: "Sou de + your town."),
            p("pt-you-meet", "Nice to meet you", "Muito prazer", ["prazer"],
              tip: "Say it right after you hear a name. Prazer on its own is just as common.",
              cue: "Eu sou a Júlia.", cueEnglish: "She told you her name.",
              nudge: "Two words, the second one starts with pr.")
          ],
          beats: [
            PathBeat(id: "pt-you-q0", ask: "Oi!", askEnglish: "Hello!", accept: ["oi"], coach: "Oi",
                     storyContext: "Júlia greets you at the café counter.", confirmsBack: true),
            b("pt-you-q1", "Como você se chama?", "What's your name?", ["nome"], "Meu nome é…",
              context: "Júlia slides a cafezinho across the counter.",
              nudge: "Say Meu nome é and your name.",
              rephrase: "Meu nome é + your name."),
            b("pt-you-q1b", "Eu sou a Júlia.", "I'm Júlia.", ["prazer"], "Muito prazer",
              context: "She wipes her hands and smiles.",
              nudge: "Say you're glad to meet her.",
              rephrase: "Muito prazer."),
            b("pt-you-q2", "De onde você é?", "Where are you from?", ["sou"], "Sou de…",
              context: "She heard your accent and is curious.",
              nudge: "Say Sou de… and your country.",
              rephrase: "Sou dos Estados Unidos, or Sou de + your town."),
            b("pt-you-q3", "Quantos anos você tem?", "How old are you?", ["tenho", "anos"], "Tenho vinte anos",
              context: "She asks it lightly while she wipes the bar.",
              nudge: "Say Tenho and your age.",
              rephrase: "Tenho vinte anos.")
          ]),

        t("pt-feel", "How are you", "💬", unit: .foundation, stage: .survive, scene: "scene_terrace",
          situation: "Júlia asks how you're holding up on day two",
          lines: "Tudo bem. Estou cansado. Estou nervoso. E você?",
          phrases: [
            p("pt-feel-tudo", "All good", "Tudo bem", ["tudo", "bem"],
              tip: "Tudo bem? is the everyday hello. You answer Tudo bem, and you can add e você? to ask back.",
              cue: "Oi! Tudo bem?", cueEnglish: "Hi! How's it going?",
              nudge: "Two short words starting with T and B."),
            p("pt-feel-ok", "I'm well", "Estou bem", ["estou", "bem"],
              tip: "Estar is for how you are right now. Estou is I am.",
              cue: "Como você está?", cueEnglish: "How are you?",
              nudge: "Estou + bem."),
            p("pt-feel-tired", "I'm tired", "Estou cansado", ["estou", "cansad"],
              tip: "End in -o or -a to match yourself. Parla adjusts it for you.",
              cue: "Você está cansado?", cueEnglish: "Are you tired?",
              nudge: "Estou + tired (-o/-a)."),
            p("pt-feel-nervous", "I'm nervous", "Estou nervoso", ["estou", "nervos"],
              tip: "Estou nervoso or nervosa. Not Sou: sou would mean you are a nervous person by nature.",
              cue: "Você está nervoso?", cueEnglish: "Are you nervous?",
              nudge: "Estou + nervous (-o/-a)."),
            p("pt-feel-you", "And you?", "E você?", ["voce"],
              tip: "Bounce it right back. With an older person you can say E o senhor? or E a senhora?",
              cue: "Estou bem.", cueEnglish: "She said she's well.",
              nudge: "Bounce it back in two tiny words.")
          ],
          beats: [
            b("pt-feel-q1", "Oi! Tudo bem?", "Hi! How's it going?", ["tudo", "estou+bem"], "Tudo bem, or Estou bem",
              context: "Morning sun hits the terrace tables.",
              nudge: "Answer with Tudo bem or Estou bem.",
              rephrase: "Tudo bem, or Estou bem."),
            b("pt-feel-q2", "Você está cansado?", "Are you tired?", ["cansad", "bem"], "Estou cansado",
              context: "You carried bags up three flights of stairs.",
              nudge: "Say if you're tired or fine.",
              rephrase: "Estou cansado/a, or Estou bem."),
            b("pt-feel-q3", "Você está nervoso?", "Are you nervous?", ["nervos", "bem"], "Estou nervoso",
              context: "Everyone around you speaks fast Portuguese.",
              nudge: "Be honest about nerves.",
              rephrase: "Estou nervoso/a, or Estou bem."),
            b("pt-feel-q4", "Eu estou bem. E você?", "I'm fine. And you?", ["estou+bem", "tudo"], "Estou bem, or Tudo bem",
              context: "She waits for you to ask her back.",
              nudge: "Answer, then you can ask E você?",
              rephrase: "Estou bem.")
          ]),

        t("pt-weather", "Weather", "🌤", unit: .foundation, stage: .survive, scene: "scene_plaza",
          situation: "Sharing a look at the sky on the square",
          lines: "Está sol. Está frio. Está calor. Está chovendo.",
          phrases: [
            p("pt-wx-sun", "It's sunny", "Está sol", ["esta", "sol"],
              tip: "Also Faz sol. Está is how it is right now.",
              cue: "Como está o tempo?", cueEnglish: "What's the weather like?"),
            p("pt-wx-cold", "It's cold", "Está frio", ["esta", "frio"],
              tip: "Faz frio works too. Estou com frio means you feel cold.",
              cue: "Está frio?", cueEnglish: "Is it cold?"),
            p("pt-wx-hot", "It's hot", "Está calor", ["esta", "calor"],
              tip: "Está calor, or Faz calor. Calor is a noun, so no muito agreeing with it: está muito calor.",
              cue: "Está calor?", cueEnglish: "Is it hot?"),
            p("pt-wx-rain", "It's raining", "Está chovendo", ["esta", "chovendo"],
              tip: "In Portugal people say Está a chover.",
              cue: "Está chovendo?", cueEnglish: "Is it raining?")
          ],
          beats: [
            b("pt-wx-q1", "Como está o tempo hoje?", "What's the weather like today?", ["sol", "frio", "calor", "chovendo"], "Está sol",
              context: "You step out onto the sunny square.",
              nudge: "Describe today's weather.",
              rephrase: "Está sol, Está frio, Está calor, or Está chovendo."),
            b("pt-wx-q2", "Está frio ou calor?", "Is it cold or hot?", ["frio", "calor"], "Está frio",
              context: "Júlia zips up her jacket.",
              nudge: "Pick cold or hot.",
              rephrase: "Está frio, or Está calor."),
            b("pt-wx-q3", "Está chovendo?", "Is it raining?", ["chovendo", "sol"], "Está chovendo",
              context: "A few drops hit the awning.",
              nudge: "Say whether it's raining.",
              rephrase: "Sim, está chovendo. Or Não, está sol.")
          ]),

        t("pt-way", "Directions", "🧭", unit: .foundation, stage: .survive, scene: "scene_road",
          situation: "Asking how to reach the station and the beach",
          lines: "Onde fica a estação? Siga em frente. Vire à direita. Eu pego o ônibus.",
          phrases: [
            p("pt-way-where", "Where is the station?", "Onde fica a estação?", ["onde", "fica", "estacao"],
              tip: "Onde fica…? is the usual way to ask where something is. Onde é…? also works.",
              cue: "O que você está procurando?", cueEnglish: "What are you looking for?"),
            p("pt-way-straight", "Go straight ahead", "Siga em frente", ["siga", "frente"],
              tip: "Siga is the polite command to one person. Também: Vá reto.",
              cue: "Como eu chego lá?", cueEnglish: "How do I get there?"),
            p("pt-way-right", "Turn right", "Vire à direita", ["vire", "direita"],
              tip: "Vire is turn. À esquerda is left. Dobre is also used.",
              cue: "À esquerda ou à direita?", cueEnglish: "Left or right?"),
            p("pt-way-bus", "I take the bus", "Eu pego o ônibus", ["pego", "onibus"],
              tip: "Pegar is how Brazilians say take a bus, train or taxi. In Portugal: autocarro.",
              cue: "Como você vai para o trabalho?", cueEnglish: "How do you get to work?")
          ],
          beats: [
            b("pt-way-q1", "O que você está procurando?", "What are you looking for?", ["estacao"], "Onde fica a estação?",
              context: "Two streets split at the fountain.",
              nudge: "Ask where the station is.",
              rephrase: "Onde fica a estação?"),
            b("pt-way-q2", "À esquerda ou à direita?", "Left or right?", ["direita", "frente"], "Vire à direita",
              context: "Júlia points past the market.",
              nudge: "Say right or straight ahead.",
              rephrase: "Vire à direita, or Siga em frente."),
            b("pt-way-q3", "Você pega o trem ou o ônibus?", "Do you take the train or the bus?", ["pego", "onibus"], "Eu pego o ônibus",
              context: "Morning commuters gather at the stop.",
              nudge: "Say you take the bus.",
              rephrase: "Eu pego o ônibus.")
          ]),

        // MARK: - Stage 2 · 102 Daily life
        t("pt-home", "Home & shelter", "🏠", unit: .foundation, stage: .dailyLife, scene: "home_room",
          situation: "Your first small room, with shutters over the street",
          lines: "Este é o meu quarto. Preciso de um lugar tranquilo. A janela está aberta. Eu me sinto bem aqui.",
          phrases: [
            p("pt-home-room", "This is my room", "Este é o meu quarto", ["meu", "quarto"],
              tip: "Quarto is a bedroom or a rented room. Casa is the whole house.",
              cue: "Onde você mora agora?", cueEnglish: "Where do you live now?"),
            p("pt-home-need", "I need a quiet place", "Preciso de um lugar tranquilo", ["preciso", "lugar", "tranquil"],
              tip: "Preciso de + thing. Not Preciso um: the de stays.",
              cue: "Do que você precisa?", cueEnglish: "What do you need?"),
            p("pt-home-win", "The window is open", "A janela está aberta", ["janela", "aberta"],
              tip: "Está aberta is how it is now. It matches janela, which is feminine.",
              cue: "Está quente aí dentro?", cueEnglish: "Is it warm in there?"),
            p("pt-home-peace", "I feel good here", "Eu me sinto bem aqui", ["sinto", "bem", "aqui"],
              tip: "Eu me sinto is I feel. Me sinto bem is how Brazilians say it too.",
              cue: "Como você se sente aqui?", cueEnglish: "How do you feel here?")
          ],
          beats: [
            b("pt-home-q1", "Como é a sua casa nova?", "What's your new place like?", ["quarto", "sinto"], "Este é o meu quarto",
              context: "Júlia peeks through the wooden shutters.",
              nudge: "Show your room.",
              rephrase: "Este é o meu quarto."),
            b("pt-home-q2", "Do que você precisa?", "What do you need?", ["preciso", "tranquil"], "Preciso de um lugar tranquilo",
              context: "Street noise drifts up from below.",
              nudge: "Say Preciso de…",
              rephrase: "Preciso de um lugar tranquilo."),
            b("pt-home-q3", "Você está gostando daqui?", "Are you liking it here?", ["sinto", "bem", "janela"], "Eu me sinto bem aqui",
              context: "Fresh air comes through the open window.",
              nudge: "Say you feel at ease here.",
              rephrase: "Eu me sinto bem aqui.")
          ]),

        t("pt-work", "Work and study", "💼", unit: .foundation, stage: .dailyLife, scene: "scene_cafe",
          situation: "Telling Júlia what keeps you busy all week",
          lines: "Eu trabalho. Eu estudo. Trabalho e estudo. O que você faz?",
          phrases: [
            p("pt-work-work", "I work", "Eu trabalho", ["trabalho"],
              tip: "Brazilians keep eu more often than Spanish speakers do, but it's optional.",
              cue: "O que você faz?", cueEnglish: "What do you do?"),
            p("pt-work-study", "I study", "Eu estudo", ["estudo"],
              tip: "Estudo, I study. The question is Você estuda?",
              cue: "Você estuda?", cueEnglish: "Do you study?"),
            p("pt-work-both", "I work and I study", "Trabalho e estudo", ["trabalho", "estudo"],
              tip: "Trabalho e estudo: two verbs joined by e.",
              cue: "Você estuda ou trabalha?", cueEnglish: "Do you study or work?"),
            p("pt-work-rest", "I work at a restaurant", "Trabalho em um restaurante", ["trabalho", "restaurante"],
              tip: "Em um is often shortened to num: trabalho num restaurante. In Portugal: num restaurante is standard.",
              cue: "Onde você trabalha?", cueEnglish: "Where do you work?"),
            p("pt-work-what", "What do you do?", "O que você faz?", ["que", "voce", "faz"],
              tip: "O que você faz? asks about work. O que você faz da vida? is the same, a bit warmer.",
              cueEnglish: "Ask what she does.", nudge: "Turn it around and ask her.")
          ],
          beats: [
            b("pt-work-q1", "O que você faz da vida?", "What do you do for a living?", ["trabalho", "estudo"], "Eu trabalho",
              context: "Between orders, Júlia asks about your days.",
              nudge: "Say whether you work or study.",
              rephrase: "Eu trabalho, or Eu estudo."),
            b("pt-work-q2", "Você estuda ou trabalha?", "Do you study or work?", ["estudo", "trabalho"], "Trabalho e estudo",
              context: "She sees notebooks next to your phone.",
              nudge: "Say you work and study.",
              rephrase: "Trabalho e estudo."),
            b("pt-work-q3", "Onde você trabalha?", "Where do you work?", ["restaurante"], "Trabalho em um restaurante",
              context: "She wipes the counter and waits.",
              nudge: "Say you work at a restaurant.",
              rephrase: "Trabalho em um restaurante."),
            b("pt-work-q4", "E você não vai perguntar pra mim?", "And aren't you going to ask me?", ["que", "faz"], "O que você faz?",
              context: "She taps the coffee machine, laughing.",
              nudge: "Ask her what she does.",
              rephrase: "O que você faz?")
          ]),

        t("pt-past", "Yesterday", "📖", unit: .foundation, stage: .dailyLife, scene: "scene_terrace",
          situation: "Telling Júlia how yesterday went",
          lines: "Ontem eu trabalhei. Eu estava muito cansado. Eu fui ao parque. Foi um dia bom.",
          phrases: [
            p("pt-past-work", "Yesterday I worked", "Ontem eu trabalhei", ["ontem", "trabalhei"],
              tip: "Trabalhei is the past for one finished event. -ei is I, in the past, for -ar verbs.",
              cue: "O que você fez ontem?", cueEnglish: "What did you do yesterday?"),
            p("pt-past-tired", "I was very tired", "Eu estava muito cansado", ["estava", "cansad"],
              tip: "Estava is the past for how things were, the background of the day.",
              cue: "Como você estava ontem à noite?", cueEnglish: "How were you last night?"),
            p("pt-past-park", "I went to the park", "Eu fui ao parque", ["fui", "parque"],
              tip: "Fui is I went (and also I was). Ao is a + o, to the.",
              cue: "Aonde você foi?", cueEnglish: "Where did you go?"),
            p("pt-past-good", "It was a good day", "Foi um dia bom", ["foi", "dia", "bom"],
              tip: "Foi is it was, one finished thing. Dia is masculine, so bom, not boa.",
              cue: "Como foi?", cueEnglish: "How did it go?")
          ],
          beats: [
            b("pt-past-q1", "O que você fez ontem?", "What did you do yesterday?", ["trabalhei", "parque"], "Ontem eu trabalhei",
              context: "Coffee and pão de queijo on the terrace.",
              nudge: "Say you worked or went to the park.",
              rephrase: "Ontem eu trabalhei, or Eu fui ao parque."),
            b("pt-past-q2", "Você estava cansado ontem à noite?", "Were you tired last night?", ["estava", "cansad"], "Eu estava muito cansado",
              context: "You stayed late closing up.",
              nudge: "Say Eu estava muito cansado.",
              rephrase: "Eu estava muito cansado/a."),
            b("pt-past-q3", "Aonde você foi?", "Where did you go?", ["fui", "parque"], "Eu fui ao parque",
              context: "She heard you were out after work.",
              nudge: "Say you went to the park.",
              rephrase: "Eu fui ao parque."),
            b("pt-past-q4", "E como foi no fim das contas?", "And how was it in the end?", ["dia", "bom"], "Foi um dia bom",
              context: "She waits to hear if it was worth it.",
              nudge: "Say it was a good day.",
              rephrase: "Foi um dia bom.")
          ]),

        t("pt-family", "Family", "🏡", unit: .families, stage: .dailyLife, scene: "scene_cabin",
          situation: "Talking about siblings, parents, and Sunday calls",
          lines: "Tenho dois irmãos. Meus pais moram longe. Sinto saudade da minha família.",
          phrases: [
            p("pt-fam-sib", "I have two brothers", "Tenho dois irmãos", ["tenho", "dois", "irmaos"],
              tip: "Dois irmãos can mean two brothers, or a brother and a sister. Two sisters: duas irmãs.",
              cue: "Você tem irmãos?", cueEnglish: "Do you have brothers or sisters?"),
            p("pt-fam-parents", "My parents live far away", "Meus pais moram longe", ["pais", "moram", "longe"],
              tip: "Pais is parents. Moram is they live, in the plural.",
              cue: "Onde os seus pais moram?", cueEnglish: "Where do your parents live?"),
            p("pt-fam-mom", "I'm close to my mom", "Sou muito próximo da minha mãe", ["proximo", "mae"],
              tip: "Próximo or próxima. Parla adjusts it for you. Da is de + a.",
              cue: "Você fala muito com a sua mãe?", cueEnglish: "Do you talk to your mom a lot?"),
            p("pt-fam-miss", "I miss my family", "Sinto saudade da minha família", ["saudade", "familia"],
              tip: "Saudade is that missing feeling with no exact English word. Sinto saudade de… says you miss someone.",
              cue: "Você sente falta deles?", cueEnglish: "Do you miss them?")
          ],
          beats: [
            b("pt-fam-q1", "Você tem irmãos?", "Do you have siblings?", ["irmaos"], "Tenho dois irmãos",
              context: "Sunday lunch plates are piled high.",
              nudge: "Tell her about your siblings.",
              rephrase: "Tenho dois irmãos."),
            b("pt-fam-q2", "Onde os seus pais moram?", "Where do your parents live?", ["pais", "moram"], "Meus pais moram longe",
              context: "She pours guaraná into your glass.",
              nudge: "Say they live far away.",
              rephrase: "Meus pais moram longe."),
            b("pt-fam-q3", "Você fala muito com a sua mãe?", "Do you talk to your mom a lot?", ["proximo", "mae"], "Sou muito próximo da minha mãe",
              context: "Her phone buzzes with a message from her own mother.",
              nudge: "Say you're close to your mom.",
              rephrase: "Sou muito próximo da minha mãe."),
            b("pt-fam-q4", "Você sente falta da sua família?", "Do you miss your family?", ["saudade", "familia"], "Sinto saudade da minha família",
              context: "Sunday always makes you think of home.",
              nudge: "Use Sinto saudade de…",
              rephrase: "Sinto saudade da minha família.")
          ]),

        t("pt-friends", "Friends and plans", "🎉", unit: .contemporary, stage: .dailyLife, scene: "scene_plaza",
          situation: "Making evening plans with new friends",
          lines: "Tenho bons amigos aqui. Gosto de ler e cozinhar. No fim de semana eu descanso. Hoje à noite a gente sai.",
          phrases: [
            p("pt-fr-friends", "I have good friends here", "Tenho bons amigos aqui", ["bons", "amigos"],
              tip: "Bons is the plural of bom. Amigos goes with it.",
              cue: "Você já tem amigos aqui?", cueEnglish: "Do you have friends here yet?"),
            p("pt-fr-like", "I like reading and cooking", "Gosto de ler e cozinhar", ["gosto", "cozinhar"],
              tip: "Gosto de + verb. The de stays: gosto de ler.",
              cue: "O que você gosta de fazer?", cueEnglish: "What do you like to do?"),
            p("pt-fr-wknd", "On weekends I rest", "No fim de semana eu descanso", ["fim", "semana", "descanso"],
              tip: "No fim de semana is on the weekend. In Portugal: ao fim de semana.",
              cue: "O que você faz no sábado?", cueEnglish: "What do you do on Saturday?"),
            p("pt-fr-tonight", "We're going out tonight", "Hoje à noite a gente sai", ["noite", "gente", "sai"],
              tip: "A gente means we in everyday Brazilian speech, with the verb in the he/she form. Nós saímos is the textbook version.",
              cue: "A gente sai hoje?", cueEnglish: "Are we going out today?")
          ],
          beats: [
            b("pt-fr-q1", "Você já fez amigos aqui?", "Have you made friends here?", ["amigos"], "Tenho bons amigos aqui",
              context: "Evening stroll under café lights.",
              nudge: "Mention good friends here.",
              rephrase: "Tenho bons amigos aqui."),
            b("pt-fr-q2", "O que você gosta de fazer no tempo livre?", "What do you like doing in your free time?", ["gosto", "cozinhar", "descanso"], "Gosto de ler e cozinhar",
              context: "Júlia plans a small get-together.",
              nudge: "Say what you like to do, or how you rest.",
              rephrase: "Gosto de ler e cozinhar."),
            b("pt-fr-q3", "Vamos sair hoje?", "Shall we go out today?", ["noite", "sai"], "Hoje à noite a gente sai",
              context: "Friends wave from across the square.",
              nudge: "Say you're going out tonight.",
              rephrase: "Hoje à noite a gente sai.")
          ]),

        // MARK: - Stage 3 · 201 Community & Identity
        t("pt-city", "Town or city", "🏙️", unit: .families, stage: .community, scene: "scene_plaza",
          situation: "Talking about the pace of a city, a small town, and your neighbors",
          lines: "As cidades grandes são barulhentas. A minha cidade é tranquila. Aqui todo mundo se conhece.",
          phrases: [
            p("pt-city-big", "Big cities are noisy", "As cidades grandes são barulhentas", ["cidades", "barulhentas"],
              tip: "The describing words agree: cidades grandes, barulhentas. Ser is for what a place is like.",
              cue: "Como é uma cidade grande?", cueEnglish: "What's a big city like?"),
            p("pt-city-quiet", "My town is quiet", "A minha cidade é tranquila", ["minha", "cidade", "tranquila"],
              tip: "A minha cidade, with the article. Brazilians also drop it: minha cidade.",
              cue: "Como é a sua cidade?", cueEnglish: "What's your town like?"),
            p("pt-city-know", "Here everybody knows everybody", "Aqui todo mundo se conhece", ["todo", "mundo", "conhece"],
              tip: "Todo mundo is everybody. It takes the he/she verb form: se conhece.",
              cue: "Os vizinhos se cumprimentam?", cueEnglish: "Do neighbors greet each other?"),
            p("pt-city-prefer", "I prefer a small town", "Prefiro uma cidade pequena", ["prefiro", "cidade", "pequena"],
              tip: "Prefiro is I prefer. Uma cidade pequena, with pequena matching cidade.",
              cue: "Você prefere cidade grande ou pequena?", cueEnglish: "Do you prefer a big or small town?")
          ],
          beats: [
            b("pt-city-q1", "Como é uma cidade grande?", "What's a big city like?", ["cidades", "barulhentas"], "As cidades grandes são barulhentas",
              context: "A bus rumbles past the square.",
              nudge: "Say big cities are noisy.",
              rephrase: "As cidades grandes são barulhentas."),
            b("pt-city-q2", "Como é a sua cidade?", "What's your town like?", ["minha", "tranquila"], "A minha cidade é tranquila",
              context: "Júlia leans on a lamppost.",
              nudge: "Say your town is quiet.",
              rephrase: "A minha cidade é tranquila."),
            b("pt-city-q3", "Os vizinhos se cumprimentam?", "Do neighbors greet each other?", ["todo", "mundo", "conhece"], "Aqui todo mundo se conhece",
              context: "An old man waves from his doorway.",
              nudge: "Say everyone knows everyone.",
              rephrase: "Aqui todo mundo se conhece."),
            b("pt-city-q4", "Então qual você prefere?", "So which do you prefer?", ["prefiro", "pequena"], "Prefiro uma cidade pequena",
              context: "She waits for your choice.",
              nudge: "Say what you prefer.",
              rephrase: "Prefiro uma cidade pequena.")
          ]),

        t("pt-childhood", "Growing up", "🧸", unit: .families, stage: .community, scene: "scene_cabin",
          situation: "Remembering what your childhood was like",
          lines: "Quando eu era criança, eu morava no interior. Eu brincava na rua. Minha avó cozinhava todo domingo.",
          phrases: [
            p("pt-child-lived", "When I was a kid, I lived in the countryside", "Quando eu era criança, eu morava no interior", ["era", "crianca", "morava", "interior"],
              tip: "Era and morava are the imperfect: how things used to be. O interior is the countryside, away from the coast.",
              cue: "Onde você morava quando era criança?", cueEnglish: "Where did you live as a kid?"),
            p("pt-child-played", "I played in the street", "Eu brincava na rua", ["brincava", "rua"],
              tip: "Brincava is the imperfect of brincar: a habit in the past.",
              cue: "O que você fazia depois da escola?", cueEnglish: "What did you do after school?"),
            p("pt-child-grandma", "My grandmother cooked every Sunday", "Minha avó cozinhava todo domingo", ["avo", "cozinhava", "domingo"],
              tip: "Cozinhava, she used to cook. Todo domingo is every Sunday, with no preposition.",
              cue: "Quem cozinhava na sua casa?", cueEnglish: "Who cooked at your house?"),
            p("pt-child-ate", "We always ate together", "A gente sempre comia junto", ["sempre", "comia", "junto"],
              tip: "Comia is the imperfect of comer. Junto stays singular after a gente.",
              cue: "Vocês comiam juntos?", cueEnglish: "Did you all eat together?")
          ],
          beats: [
            b("pt-child-q1", "Onde você morava quando era criança?", "Where did you live as a kid?", ["morava", "interior"], "Quando eu era criança, eu morava no interior",
              context: "A rainy afternoon, with time to talk.",
              nudge: "Start with Quando eu era criança…",
              rephrase: "Quando eu era criança, eu morava no interior."),
            b("pt-child-q2", "O que você fazia depois da escola?", "What did you do after school?", ["brincava", "rua"], "Eu brincava na rua",
              context: "Júlia smiles at the memory.",
              nudge: "Say you played in the street.",
              rephrase: "Eu brincava na rua."),
            b("pt-child-q3", "Quem cozinhava na sua casa?", "Who cooked at your house?", ["avo", "cozinhava"], "Minha avó cozinhava todo domingo",
              context: "The smell of beans comes from the kitchen next door.",
              nudge: "Say your grandmother cooked every Sunday.",
              rephrase: "Minha avó cozinhava todo domingo."),
            b("pt-child-q4", "Vocês comiam juntos?", "Did you all eat together?", ["sempre", "comia", "junto"], "A gente sempre comia junto",
              context: "She lets the memory linger.",
              nudge: "Say you always ate together.",
              rephrase: "A gente sempre comia junto.")
          ]),

        t("pt-community", "Helping out", "🤝", unit: .families, stage: .community, scene: "scene_stall",
          situation: "Offering a hand at a neighborhood stall",
          lines: "Posso ajudar? Eu ajudo os meus vizinhos. Sou voluntário. Cada um traz alguma coisa.",
          phrases: [
            p("pt-com-offer", "Can I help?", "Posso ajudar?", ["posso", "ajudar"],
              tip: "Posso + verb is can I. It's the friendliest way to offer a hand.",
              cue: "Está muito pesado!", cueEnglish: "It's really heavy!"),
            p("pt-com-neigh", "I help my neighbors", "Eu ajudo os meus vizinhos", ["ajudo", "vizinhos"],
              tip: "Ajudo is I help. Os meus vizinhos is my neighbors, plural.",
              cue: "Você ajuda as pessoas por aqui?", cueEnglish: "Do you help people around here?"),
            p("pt-com-vol", "I'm a volunteer", "Sou voluntário", ["sou", "voluntari"],
              tip: "Voluntário or voluntária. Parla adjusts it for you. Sou because it's what you are, not how you feel.",
              cue: "O que você faz nos fins de semana?", cueEnglish: "What do you do on weekends?"),
            p("pt-com-bring", "Everyone brings something", "Cada um traz alguma coisa", ["cada", "traz", "alguma", "coisa"],
              tip: "Cada um is each one, with the he/she verb: traz. Alguma coisa is something.",
              cue: "E a festa do bairro? Quem leva o quê?", cueEnglish: "And the neighborhood party? Who brings what?")
          ],
          beats: [
            b("pt-com-q1", "Está muito pesado!", "It's really heavy!", ["posso", "ajudar"], "Posso ajudar?",
              context: "A neighbor carries a table across the square.",
              nudge: "Offer to help.",
              rephrase: "Posso ajudar?"),
            b("pt-com-q2", "Você ajuda as pessoas por aqui?", "Do you help people around here?", ["ajudo", "vizinhos"], "Eu ajudo os meus vizinhos",
              context: "Júlia sorts oranges at the stall.",
              nudge: "Say you help your neighbors.",
              rephrase: "Eu ajudo os meus vizinhos."),
            b("pt-com-q3", "O que você faz nos fins de semana?", "What do you do on weekends?", ["sou", "voluntari"], "Sou voluntário",
              context: "She hands you a pile of flyers.",
              nudge: "Say you're a volunteer.",
              rephrase: "Sou voluntário/a."),
            b("pt-com-q4", "E a festa do bairro? Quem leva o quê?", "And the neighborhood party? Who brings what?", ["cada", "traz", "coisa"], "Cada um traz alguma coisa",
              context: "Folding tables are stacked behind the stall.",
              nudge: "Say everyone brings something.",
              rephrase: "Cada um traz alguma coisa.")
          ]),

        t("pt-roots", "Where you're from", "🕊️", unit: .identities, stage: .community, scene: "loc_church",
          situation: "Talking about where your family comes from",
          lines: "A minha família é de Minas Gerais. Tenho orgulho da minha origem. A gente mantém as nossas tradições.",
          phrases: [
            p("pt-roots-from", "My family is from Minas Gerais", "A minha família é de Minas Gerais", ["familia", "minas", "gerais"],
              tip: "Minas Gerais is a Brazilian state known for cheese and coffee. Swap in your own place.",
              cue: "De onde é a sua família?", cueEnglish: "Where is your family from?"),
            p("pt-roots-proud", "I'm proud of where I come from", "Tenho orgulho da minha origem", ["orgulho", "origem"],
              tip: "Tenho orgulho de is I'm proud of. Orgulho is a noun, so there's no -o/-a to change.",
              cue: "O que você sente pela sua origem?", cueEnglish: "How do you feel about where you come from?"),
            p("pt-roots-trad", "We keep our traditions", "A gente mantém as nossas tradições", ["mantem", "tradicoes"],
              tip: "Mantém is the he/she form, which goes with a gente. Tradições ends in -ões, the plural of -ão.",
              cue: "Vocês mantêm as tradições?", cueEnglish: "Do you keep up the traditions?"),
            p("pt-roots-grand", "My grandparents came from far away", "Os meus avós vieram de longe", ["avos", "vieram", "longe"],
              tip: "Vieram is they came, from vir. Avós covers both grandparents.",
              cue: "Os seus avós sempre moraram aqui?", cueEnglish: "Did your grandparents always live here?")
          ],
          beats: [
            b("pt-roots-q1", "De onde é a sua família?", "Where is your family from?", ["familia", "minas"], "A minha família é de Minas Gerais",
              context: "Church bells ring across the plaza.",
              nudge: "Say where your family is from.",
              rephrase: "A minha família é de Minas Gerais."),
            b("pt-roots-q2", "O que você sente pela sua origem?", "How do you feel about where you come from?", ["orgulho", "origem"], "Tenho orgulho da minha origem",
              context: "Júlia lights a candle by the door.",
              nudge: "Say you're proud of it.",
              rephrase: "Tenho orgulho da minha origem."),
            b("pt-roots-q3", "Vocês mantêm as tradições?", "Do you keep up the traditions?", ["mantem", "tradicoes"], "A gente mantém as nossas tradições",
              context: "Old photos hang on the church wall.",
              nudge: "Say you keep your traditions.",
              rephrase: "A gente mantém as nossas tradições."),
            b("pt-roots-q4", "Os seus avós sempre moraram aqui?", "Did your grandparents always live here?", ["avos", "vieram"], "Os meus avós vieram de longe",
              context: "She asks softly, curious about the story.",
              nudge: "Say they came from far away.",
              rephrase: "Os meus avós vieram de longe.")
          ]),

        t("pt-holidays", "Holidays & customs", "🏮", unit: .identities, stage: .community, scene: "scene_sunset",
          situation: "Describing the celebrations people look forward to",
          lines: "O Carnaval é uma festa enorme. No Ano Novo a gente veste branco. A gente comemora o Natal com a família.",
          phrases: [
            p("pt-hol-carnival", "Carnival is a huge party", "O Carnaval é uma festa enorme", ["carnaval", "festa", "enorme"],
              tip: "Carnaval is in February or March, depending on the year. Festa is a party or a festival.",
              cue: "Qual é a festa mais famosa daqui?", cueEnglish: "What's the most famous festival here?"),
            p("pt-hol-newyear", "At New Year's we wear white", "No Ano Novo a gente veste branco", ["ano", "novo", "veste", "branco"],
              tip: "Brazilians wear white at Réveillon, New Year's Eve, for peace. Veste is the he/she form, for a gente.",
              cue: "O que vocês fazem no Réveillon?", cueEnglish: "What do you do on New Year's Eve?"),
            p("pt-hol-xmas", "We celebrate Christmas with the family", "A gente comemora o Natal com a família", ["comemora", "natal", "familia"],
              tip: "Comemorar is to celebrate. In Brazil the big meal is usually on Christmas Eve.",
              cue: "Como vocês comemoram o Natal?", cueEnglish: "How do you celebrate Christmas?"),
            p("pt-hol-june", "In June there are festas juninas", "Em junho tem festa junina", ["junho", "festa", "junina"],
              tip: "Festas juninas are June street parties with corn, bonfires and dancing. Tem is there is, in everyday speech.",
              cue: "Tem alguma festa em junho?", cueEnglish: "Is there a party in June?")
          ],
          beats: [
            b("pt-hol-q1", "Qual é a festa mais famosa daqui?", "What's the most famous festival here?", ["carnaval", "festa"], "O Carnaval é uma festa enorme",
              context: "Lanterns sway on the sunset square.",
              nudge: "Talk about Carnaval.",
              rephrase: "O Carnaval é uma festa enorme."),
            b("pt-hol-q2", "O que vocês fazem no Réveillon?", "What do you do on New Year's Eve?", ["ano", "veste", "branco"], "No Ano Novo a gente veste branco",
              context: "Júlia is folding a white shirt for the night.",
              nudge: "Say you wear white.",
              rephrase: "No Ano Novo a gente veste branco."),
            b("pt-hol-q3", "Como vocês comemoram o Natal?", "How do you celebrate Christmas?", ["comemora", "natal", "familia"], "A gente comemora o Natal com a família",
              context: "A string of lights goes up over the stall.",
              nudge: "Say you celebrate with family.",
              rephrase: "A gente comemora o Natal com a família."),
            b("pt-hol-q4", "Tem alguma festa em junho?", "Is there a party in June?", ["junho", "junina"], "Em junho tem festa junina",
              context: "She points at a poster of paper flags.",
              nudge: "Say there's a festa junina.",
              rephrase: "Em junho tem festa junina.")
          ]),

        t("pt-register", "Polite vs casual", "🎩", unit: .identities, stage: .community, scene: "scene_cafe",
          situation: "Choosing how to talk to a shopkeeper, an older neighbor, and a friend",
          lines: "Com licença. Você pode me ajudar? O senhor poderia me ajudar? Muito obrigado. De nada.",
          phrases: [
            p("pt-reg-excuse", "Excuse me", "Com licença", ["licenca"],
              tip: "Com licença to get past or get attention. Desculpa is sorry, for a mistake.",
              cue: "Pois não?", cueEnglish: "Yes? How can I help? (a worker says it)"),
            p("pt-reg-casual", "Can you help me? (everyday)", "Você pode me ajudar?", ["voce", "pode", "ajudar"],
              tip: "Você is the normal everyday you in most of Brazil, even with a stranger. In parts of the south tu is common with friends, and in Portugal tu is for friends.",
              cue: "Bom dia! Pois não?", cueEnglish: "Good morning! How can I help?"),
            p("pt-reg-polite", "Could you help me? (respectful)", "O senhor poderia me ajudar?", ["senhor", "poderia", "ajudar"],
              tip: "O senhor is for an older man, a senhora for an older woman. Poderia (could) is softer than pode. In Brazil this shows respect, not distance.",
              cue: "Bom dia, meu jovem.", cueEnglish: "Good morning, young man. (an older man on a bench)"),
            p("pt-reg-thanks", "Thank you very much", "Muito obrigado", ["muito", "obrigad"],
              tip: "Men say obrigado, women say obrigada. It matches the person speaking, not the person you thank. Parla adjusts it for you.",
              cue: "Aqui está o seu troco.", cueEnglish: "Here's your change."),
            p("pt-reg-welcome", "You're welcome", "De nada", ["nada"],
              tip: "De nada is the standard answer. Imagina is more casual, and por nada is also common.",
              cue: "Obrigada pela ajuda!", cueEnglish: "Thanks for the help!")
          ],
          beats: [
            b("pt-reg-q1", "Bom dia! Pois não?", "Good morning! How can I help? (a young shop worker)", ["voce", "pode", "ajudar"], "Você pode me ajudar?",
              context: "A shop worker about your age waits at the counter.",
              nudge: "Ask for help in the everyday way.",
              rephrase: "Você pode me ajudar?"),
            b("pt-reg-q2", "Bom dia, meu jovem.", "Good morning, young man. (an older man)", ["senhor", "poderia"], "O senhor poderia me ajudar?",
              context: "An older man sits on a bench with a map.",
              nudge: "Ask respectfully, with o senhor.",
              rephrase: "O senhor poderia me ajudar?"),
            b("pt-reg-q3", "Aqui está o seu troco.", "Here's your change.", ["obrigad"], "Muito obrigado",
              context: "The cashier counts coins into your hand.",
              nudge: "Say thank you.",
              rephrase: "Muito obrigado."),
            b("pt-reg-q4", "Obrigada pela ajuda!", "Thanks for the help!", ["nada"], "De nada",
              context: "Júlia thanks you for carrying her bag.",
              nudge: "Say you're welcome.",
              rephrase: "De nada.")
          ]),

        // MARK: - Stage 4 · 301 Ideas & culture
        t("pt-art", "Art & music", "🎨", unit: .beauty, stage: .culture, scene: "scene_plaza",
          situation: "Talking about the music and art you like",
          lines: "Gosto de música brasileira. Este quadro é lindo. Eu prefiro a bossa nova ao samba. A música me deixa feliz.",
          phrases: [
            p("pt-art-music", "I like Brazilian music", "Gosto de música brasileira", ["gosto", "musica", "brasileira"],
              tip: "Brasileira agrees with música. Nationalities are lowercase in Portuguese.",
              cue: "Que tipo de música você gosta?", cueEnglish: "What kind of music do you like?"),
            p("pt-art-paint", "This painting is beautiful", "Este quadro é lindo", ["quadro", "lindo"],
              tip: "Quadro is a framed picture or painting. Lindo is beautiful, and it matches quadro.",
              cue: "O que você acha deste quadro?", cueEnglish: "What do you think of this painting?"),
            p("pt-art-prefer", "I prefer bossa nova to samba", "Eu prefiro a bossa nova ao samba", ["prefiro", "bossa", "nova", "samba"],
              tip: "Prefiro X a Y. A + o becomes ao.",
              cue: "Bossa nova ou samba?", cueEnglish: "Bossa nova or samba?"),
            p("pt-art-happy", "Music makes me happy", "A música me deixa feliz", ["musica", "deixa", "feliz"],
              tip: "Deixa feliz is makes happy. Feliz stays the same for men and women.",
              cue: "Como a música faz você se sentir?", cueEnglish: "How does music make you feel?")
          ],
          beats: [
            b("pt-art-q1", "Que tipo de música você gosta?", "What kind of music do you like?", ["gosto", "musica", "brasileira"], "Gosto de música brasileira",
              context: "A street guitarist plays on the square.",
              nudge: "Say you like Brazilian music.",
              rephrase: "Gosto de música brasileira."),
            b("pt-art-q2", "O que você acha deste quadro?", "What do you think of this painting?", ["quadro", "lindo"], "Este quadro é lindo",
              context: "A painter sells canvases next to the fountain.",
              nudge: "Say the painting is beautiful.",
              rephrase: "Este quadro é lindo."),
            b("pt-art-q3", "Bossa nova ou samba?", "Bossa nova or samba?", ["prefiro", "bossa", "samba"], "Eu prefiro a bossa nova ao samba",
              context: "Júlia hums a melody.",
              nudge: "Say which you prefer.",
              rephrase: "Eu prefiro a bossa nova ao samba."),
            b("pt-art-q4", "Como a música faz você se sentir?", "How does music make you feel?", ["musica", "deixa", "feliz"], "A música me deixa feliz",
              context: "The guitarist finishes a song and people clap.",
              nudge: "Say music makes you happy.",
              rephrase: "A música me deixa feliz.")
          ]),

        t("pt-design", "Buildings & style", "🏛️", unit: .beauty, stage: .culture, scene: "loc_church",
          situation: "Describing the old buildings around the plaza",
          lines: "Esta igreja é muito antiga. O prédio tem varandas de ferro. Gosto da arquitetura colonial. A praça é mais antiga que a igreja.",
          phrases: [
            p("pt-des-church", "This church is very old", "Esta igreja é muito antiga", ["igreja", "antiga"],
              tip: "Antiga matches igreja. For a masculine thing it's antigo.",
              cue: "O que você acha desta igreja?", cueEnglish: "What do you think of this church?"),
            p("pt-des-balcony", "The building has iron balconies", "O prédio tem varandas de ferro", ["predio", "varandas", "ferro"],
              tip: "Prédio is a building. De ferro is made of iron.",
              cue: "O que tem neste prédio?", cueEnglish: "What does this building have?"),
            p("pt-des-colonial", "I like colonial architecture", "Gosto da arquitetura colonial", ["arquitetura", "colonial"],
              tip: "Arquitetura colonial, in Brazil's old towns. Gosto de + a becomes gosto da.",
              cue: "Qual é o seu estilo favorito?", cueEnglish: "What's your favorite style?"),
            p("pt-des-older", "The square is older than the church", "A praça é mais antiga que a igreja", ["praca", "mais", "antiga", "igreja"],
              tip: "Mais + describing word + que compares two things.",
              cue: "A igreja ou a praça: qual é mais antiga?", cueEnglish: "The church or the square: which is older?")
          ],
          beats: [
            b("pt-des-q1", "O que você acha desta igreja?", "What do you think of this church?", ["igreja", "antiga"], "Esta igreja é muito antiga",
              context: "You stand in front of a white church with blue doors.",
              nudge: "Say the church is very old.",
              rephrase: "Esta igreja é muito antiga."),
            b("pt-des-q2", "O que tem neste prédio?", "What does this building have?", ["varandas", "ferro"], "O prédio tem varandas de ferro",
              context: "Júlia points to the second floor.",
              nudge: "Describe the balconies.",
              rephrase: "O prédio tem varandas de ferro."),
            b("pt-des-q3", "Qual é o seu estilo favorito?", "What's your favorite style?", ["arquitetura", "colonial"], "Gosto da arquitetura colonial",
              context: "Pastel houses line the street.",
              nudge: "Say you like colonial architecture.",
              rephrase: "Gosto da arquitetura colonial."),
            b("pt-des-q4", "A igreja ou a praça: qual é mais antiga?", "The church or the square: which is older?", ["praca", "mais", "antiga"], "A praça é mais antiga que a igreja",
              context: "She waits, testing you.",
              nudge: "Compare the square and the church.",
              rephrase: "A praça é mais antiga que a igreja.")
          ]),

        t("pt-tech", "Phones & technology", "📱", unit: .science, stage: .culture, scene: "scene_cafe",
          situation: "Talking about how phones shape the day",
          lines: "Eu uso o celular o dia todo. Eu mando mensagem pelo aplicativo. A tecnologia facilita a vida. Mas também distrai a gente.",
          phrases: [
            p("pt-tech-use", "I use my phone all day", "Eu uso o celular o dia todo", ["uso", "celular", "dia", "todo"],
              tip: "Celular is the phone in Brazil. In Portugal it's telemóvel. O dia todo is all day long.",
              cue: "Você usa muito o celular?", cueEnglish: "Do you use your phone a lot?"),
            p("pt-tech-msg", "I send messages through the app", "Eu mando mensagem pelo aplicativo", ["mando", "mensagem", "aplicativo"],
              tip: "Mandar mensagem is to text. Pelo is por + o: by way of.",
              cue: "Como você fala com os seus amigos?", cueEnglish: "How do you talk to your friends?"),
            p("pt-tech-easy", "Technology makes life easier", "A tecnologia facilita a vida", ["tecnologia", "facilita", "vida"],
              tip: "Facilitar is to make easier. A vida takes the article, like most general nouns.",
              cue: "A tecnologia ajuda?", cueEnglish: "Does technology help?"),
            p("pt-tech-distract", "But it distracts us too", "Mas também distrai a gente", ["mas", "tambem", "distrai", "gente"],
              tip: "Distrai a gente is the everyday way to say distracts us. Nos distrai is the textbook one.",
              cue: "E tem algum problema?", cueEnglish: "And is there a downside?")
          ],
          beats: [
            b("pt-tech-q1", "Você usa muito o celular?", "Do you use your phone a lot?", ["uso", "celular"], "Eu uso o celular o dia todo",
              context: "Júlia's phone buzzes on the table.",
              nudge: "Say you use it all day.",
              rephrase: "Eu uso o celular o dia todo."),
            b("pt-tech-q2", "Como você fala com os seus amigos?", "How do you talk to your friends?", ["mando", "mensagem", "aplicativo"], "Eu mando mensagem pelo aplicativo",
              context: "She shows you a busy group chat.",
              nudge: "Say you message through the app.",
              rephrase: "Eu mando mensagem pelo aplicativo."),
            b("pt-tech-q3", "A tecnologia ajuda?", "Does technology help?", ["tecnologia", "facilita"], "A tecnologia facilita a vida",
              context: "A delivery rider zooms by.",
              nudge: "Say it makes life easier.",
              rephrase: "A tecnologia facilita a vida."),
            b("pt-tech-q4", "E tem algum problema?", "And is there a downside?", ["tambem", "distrai"], "Mas também distrai a gente",
              context: "She puts her phone face down.",
              nudge: "Say it also distracts us.",
              rephrase: "Mas também distrai a gente.")
          ]),

        t("pt-science", "Science & health", "🔬", unit: .science, stage: .culture, scene: "loc_classroom",
          situation: "Describing how you feel and what science says",
          lines: "Estou com dor de cabeça. Preciso ir ao médico. Dormir oito horas faz bem. A ciência explica como as coisas funcionam.",
          phrases: [
            p("pt-sci-head", "I have a headache", "Estou com dor de cabeça", ["dor", "cabeca"],
              tip: "Estou com + the problem: estou com dor, estou com febre (fever), estou com fome (hungry).",
              cue: "O que você está sentindo?", cueEnglish: "What are you feeling?"),
            p("pt-sci-doctor", "I need to see a doctor", "Preciso ir ao médico", ["preciso", "medico"],
              tip: "Ir ao médico is to go to the doctor. Médica for a woman doctor: ir à médica.",
              cue: "Você já tomou algum remédio?", cueEnglish: "Have you taken any medicine?"),
            p("pt-sci-sleep", "Sleeping eight hours is good for you", "Dormir oito horas faz bem", ["dormir", "oito", "horas", "bem"],
              tip: "Faz bem is it's good for you. The verb leads the sentence: dormir faz bem.",
              cue: "Por que você deve dormir cedo?", cueEnglish: "Why should you sleep early?"),
            p("pt-sci-explain", "Science explains how things work", "A ciência explica como as coisas funcionam", ["ciencia", "explica", "coisas", "funcionam"],
              tip: "Funcionam is they work. Coisas is things, feminine plural.",
              cue: "Para que serve a ciência?", cueEnglish: "What is science for?")
          ],
          beats: [
            b("pt-sci-q1", "O que você está sentindo?", "What are you feeling?", ["dor", "cabeca"], "Estou com dor de cabeça",
              context: "Júlia notices you rubbing your forehead.",
              nudge: "Say you have a headache.",
              rephrase: "Estou com dor de cabeça."),
            b("pt-sci-q2", "Você já tomou algum remédio?", "Have you taken any medicine?", ["preciso", "medico"], "Preciso ir ao médico",
              context: "She points to the pharmacy across the road.",
              nudge: "Say you need a doctor.",
              rephrase: "Preciso ir ao médico."),
            b("pt-sci-q3", "Por que você deve dormir cedo?", "Why should you sleep early?", ["dormir", "oito", "bem"], "Dormir oito horas faz bem",
              context: "A poster of sleep tips hangs on the wall.",
              nudge: "Say sleeping eight hours is good for you.",
              rephrase: "Dormir oito horas faz bem."),
            b("pt-sci-q4", "Para que serve a ciência?", "What is science for?", ["ciencia", "explica", "funcionam"], "A ciência explica como as coisas funcionam",
              context: "A teacher draws a diagram on the board.",
              nudge: "Say science explains how things work.",
              rephrase: "A ciência explica como as coisas funcionam.")
          ]),

        t("pt-change", "Daily life & change", "⏳", unit: .contemporary, stage: .culture, scene: "loc_overlook",
          situation: "Comparing how life was before with how it is now",
          lines: "Hoje as pessoas trabalham em casa. A vida mudou muito. Antes eu acordava cedo, agora acordo tarde. Ano que vem vou aprender algo novo.",
          phrases: [
            p("pt-chg-home", "Today people work from home", "Hoje as pessoas trabalham em casa", ["pessoas", "trabalham", "casa"],
              tip: "Trabalham is they work. Em casa is at home.",
              cue: "Como o trabalho mudou?", cueEnglish: "How has work changed?"),
            p("pt-chg-life", "Life has changed a lot", "A vida mudou muito", ["vida", "mudou"],
              tip: "Mudou is it changed, one event over time. Muito stays the same here.",
              cue: "A vida é igual a antes?", cueEnglish: "Is life the same as before?"),
            p("pt-chg-before", "Before I woke up early, now I wake up late", "Antes eu acordava cedo, agora acordo tarde", ["antes", "acordava", "agora", "acordo"],
              tip: "Acordava is the imperfect for a past habit. Acordo is the present. Antes and agora mark the contrast.",
              cue: "E a sua rotina?", cueEnglish: "And your routine?"),
            p("pt-chg-next", "Next year I'm going to learn something new", "Ano que vem vou aprender algo novo", ["vem", "vou", "aprender", "novo"],
              tip: "Ano que vem is next year. Vou + verb is the everyday future. Aprenderei is the formal one.",
              cue: "O que você vai fazer ano que vem?", cueEnglish: "What are you going to do next year?")
          ],
          beats: [
            b("pt-chg-q1", "Como o trabalho mudou?", "How has work changed?", ["pessoas", "trabalham", "casa"], "Hoje as pessoas trabalham em casa",
              context: "You watch the city from the overlook.",
              nudge: "Say people work from home today.",
              rephrase: "Hoje as pessoas trabalham em casa."),
            b("pt-chg-q2", "A vida é igual a antes?", "Is life the same as before?", ["vida", "mudou"], "A vida mudou muito",
              context: "Júlia leans on the railing.",
              nudge: "Say life has changed a lot.",
              rephrase: "A vida mudou muito."),
            b("pt-chg-q3", "E a sua rotina?", "And your routine?", ["antes", "acordava", "agora"], "Antes eu acordava cedo, agora acordo tarde",
              context: "Lights come on across the valley.",
              nudge: "Contrast before and now.",
              rephrase: "Antes eu acordava cedo, agora acordo tarde."),
            b("pt-chg-q4", "O que você vai fazer ano que vem?", "What are you going to do next year?", ["vou", "aprender", "novo"], "Ano que vem vou aprender algo novo",
              context: "She asks it like a toast.",
              nudge: "Say what you'll do next year.",
              rephrase: "Ano que vem vou aprender algo novo.")
          ]),

        // MARK: - Stage 5 · 401 Nuance & argument
        t("pt-planet", "City & planet", "🌍", unit: .global, stage: .debate, scene: "scene_road",
          situation: "Arguing for what a city should do and what we owe the future",
          lines: "Precisamos cuidar do planeta. O transporte público deveria ser melhor. Se eu fosse prefeito, eu construiria mais parques.",
          phrases: [
            p("pt-pla-care", "We need to take care of the planet", "Precisamos cuidar do planeta", ["precisamos", "cuidar", "planeta"],
              tip: "Precisamos is we need. Cuidar de is to take care of, so de + o becomes do.",
              cue: "O que é mais importante hoje?", cueEnglish: "What's most important today?"),
            p("pt-pla-transit", "Public transport should be better", "O transporte público deveria ser melhor", ["transporte", "publico", "deveria"],
              tip: "Deveria is should, softer than deve. Melhor is better.",
              cue: "O que a cidade deveria melhorar?", cueEnglish: "What should the city improve?"),
            p("pt-pla-mayor", "If I were mayor, I would build more parks", "Se eu fosse prefeito, eu construiria mais parques", ["fosse", "prefeito", "construiria", "parques"],
              tip: "Se eu fosse… + would: the imperfect subjunctive and the conditional, together. Prefeito, or prefeita for a woman.",
              cue: "E se você fosse prefeito?", cueEnglish: "And if you were mayor?"),
            p("pt-pla-future", "Future generations are counting on us", "As próximas gerações contam com a gente", ["proximas", "geracoes", "contam"],
              tip: "Contar com is to count on. Gerações is the plural of geração.",
              cue: "Quem vai herdar o planeta?", cueEnglish: "Who will inherit the planet?")
          ],
          beats: [
            b("pt-pla-q1", "O que é mais importante hoje?", "What's most important today?", ["precisamos", "cuidar", "planeta"], "Precisamos cuidar do planeta",
              context: "A debate starts at a roadside café.",
              nudge: "Say we need to take care of the planet.",
              rephrase: "Precisamos cuidar do planeta."),
            b("pt-pla-q2", "O que a cidade deveria melhorar?", "What should the city improve?", ["transporte", "publico"], "O transporte público deveria ser melhor",
              context: "A crowded bus pulls away.",
              nudge: "Say public transport should be better.",
              rephrase: "O transporte público deveria ser melhor."),
            b("pt-pla-q3", "E se você fosse prefeito?", "And if you were mayor?", ["fosse", "construiria", "parques"], "Se eu fosse prefeito, eu construiria mais parques",
              context: "Júlia raises an eyebrow.",
              nudge: "Say what you'd do as mayor.",
              rephrase: "Se eu fosse prefeito, eu construiria mais parques."),
            b("pt-pla-q4", "Quem vai herdar o planeta?", "Who will inherit the planet?", ["geracoes", "contam"], "As próximas gerações contam com a gente",
              context: "Children play in the square behind you.",
              nudge: "Say future generations count on us.",
              rephrase: "As próximas gerações contam com a gente.")
          ]),

        t("pt-argue", "Making your case", "⚖️", unit: .global, stage: .debate, scene: "loc_harbor",
          situation: "Structuring a balanced opinion with clear connectors",
          lines: "Em primeiro lugar… Por um lado… por outro… Por exemplo… Em conclusão…",
          phrases: [
            p("pt-arg-first", "First of all, cost matters", "Em primeiro lugar, o custo importa", ["primeiro", "lugar", "custo", "importa"],
              tip: "Em primeiro lugar opens a point. Importa is it matters.",
              cue: "Como você começa a sua ideia?", cueEnglish: "How do you start your point?"),
            p("pt-arg-sides", "On one hand yes, on the other no", "Por um lado sim, por outro não", ["lado", "outro"],
              tip: "Por um lado… por outro… weighs two sides. Por outro lado is the full version.",
              cue: "Existem dois lados?", cueEnglish: "Are there two sides?"),
            p("pt-arg-ex", "For example, look at public transport", "Por exemplo, veja o transporte público", ["exemplo", "transporte"],
              tip: "Veja is look or see, the polite command. Por exemplo introduces proof.",
              cue: "Você tem um exemplo?", cueEnglish: "Do you have an example?"),
            p("pt-arg-end", "In conclusion, balance wins", "Em conclusão, o equilíbrio vence", ["conclusao", "equilibrio", "vence"],
              tip: "Em conclusão or Para concluir closes your argument. Equilíbrio is balance.",
              cue: "Qual é a sua conclusão?", cueEnglish: "What's your conclusion?")
          ],
          beats: [
            b("pt-arg-q1", "Como você abre o seu argumento?", "How do you open your argument?", ["primeiro", "custo", "lado"], "Em primeiro lugar, o custo importa",
              context: "A lively table debate at harbor dinner.",
              nudge: "Open with Em primeiro lugar…",
              rephrase: "Em primeiro lugar, o custo importa."),
            b("pt-arg-q2", "Você pode dar um exemplo concreto?", "Can you give a concrete example?", ["exemplo", "transporte", "lado", "outro"], "Por exemplo, veja o transporte público",
              context: "Júlia asks you to back it up.",
              nudge: "Use Por exemplo… or weigh both sides.",
              rephrase: "Por exemplo, veja o transporte público."),
            b("pt-arg-q3", "E qual é a sua conclusão?", "And what's your conclusion?", ["conclusao", "equilibrio"], "Em conclusão, o equilíbrio vence",
              context: "Glasses clink as everyone listens.",
              nudge: "Close with Em conclusão…",
              rephrase: "Em conclusão, o equilíbrio vence.")
          ])
    ]

    // MARK: - Brazilian Portuguese rules & time machine

    /// First-person words that change with the speaker's gender. Written masculine, rewritten for a woman.
    private static let speakerAdjectives: [String: String] = [
        "cansado": "cansada",
        "nervoso": "nervosa",
        "perdido": "perdida",
        "obrigado": "obrigada",
        "próximo": "próxima",
        "voluntário": "voluntária",
        "prefeito": "prefeita",
        "pronto": "pronta",
        "ocupado": "ocupada",
        "sozinho": "sozinha",
        "animado": "animada",
        "atrasado": "atrasada",
        "preocupado": "preocupada",
        "casado": "casada",
        "vegetariano": "vegetariana",
        "alérgico": "alérgica",
        "brasileiro": "brasileira",
        "americano": "americana"
    ]

    private static let speakerPattern: NSRegularExpression? = {
        let words = speakerAdjectives.keys.map { NSRegularExpression.escapedPattern(for: $0) }.joined(separator: "|")
        return try? NSRegularExpression(pattern: "\\b(\(words))\\b", options: .caseInsensitive)
    }()

    static let rules = LanguageRules(
        optionalWords: ["o", "a", "os", "as", "um", "uma", "uns", "umas", "e", "de", "do", "da", "dos", "das", "em", "no", "na", "nos", "nas", "com", "por", "ao", "aos", "eu"],
        polarityWords: ["nao", "nunca", "nenhum", "nenhuma", "ninguem"],
        articleGroups: [["o", "a"], ["os", "as"], ["um", "uma"], ["uns", "umas"], ["do", "da"], ["dos", "das"], ["no", "na"], ["nos", "nas"]],
        speakerAdjectives: speakerAdjectives,
        notGender: [
            "tenho", "tenha", "trabalho", "trabalha", "estudo", "estuda", "gosto", "gosta", "moro", "mora", "falo", "fala",
            "pego", "pega", "uso", "usa", "mando", "manda", "ajudo", "ajuda", "acordo", "acorda", "descanso", "descansa",
            "fico", "fica", "veja", "vejo", "prefiro", "prefira", "cuido", "cuida", "sinto", "sinta", "faco", "faca",
            "quero", "queira", "peco", "peca", "compro", "compra", "vendo", "venda", "como", "coma", "pergunto", "pergunta",
            "preciso", "precisa", "estou", "esta", "chamo", "chama", "mudo", "muda", "sigo", "siga", "vire", "viro",
            "casa", "caso", "fundo", "senhor", "senhora", "tudo", "este", "esta", "esse", "essa"
        ],
        feminineTokens: ["a", "as", "uma", "umas", "da", "das", "na", "nas"],
        masculineTokens: ["o", "os", "um", "uns", "do", "dos", "no", "nos"],
        polite: .init(
            hello: ["oi", "ola", "bom dia", "boa tarde", "boa noite", "tudo bem"],
            please: ["por favor", "com licenca", "desculpa", "desculpe", "pois nao"],
            thanks: ["obrigado", "obrigada", "valeu", "muito obrigado", "muito obrigada"],
            goodbye: ["tchau", "ate logo", "ate mais", "ate amanha", "a gente se ve", "boa noite"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "Ontem eu ___ o dia todo.", cue: "Yesterday (finished past)", options: ["trabalhei", "trabalho", "trabalharei", "trabalhava"], answer: "trabalhei", tense: "pretérito perfeito"),
            TenseItem(id: 2, sentence: "Agora eu ___ um café no bar.", cue: "Right now", options: ["tomo", "tomei", "tomarei", "tomava"], answer: "tomo", tense: "present"),
            TenseItem(id: 3, sentence: "Amanhã eu ___ de ônibus para o Rio.", cue: "Tomorrow (everyday future)", options: ["vou", "fui", "ia", "fosse"], answer: "vou", tense: "future with ir"),
            TenseItem(id: 4, sentence: "Quando eu era criança, eu ___ na rua.", cue: "When I was a kid (habit)", options: ["brincava", "brinquei", "brincarei", "brinco"], answer: "brincava", tense: "pretérito imperfeito"),
            TenseItem(id: 5, sentence: "Ontem à noite nós ___ ao parque.", cue: "Last night, one event", options: ["fomos", "vamos", "íamos", "iremos"], answer: "fomos", tense: "pretérito perfeito"),
            TenseItem(id: 6, sentence: "Se eu ___ tempo, eu leria mais.", cue: "Hypothetical if-clause", options: ["tivesse", "tenho", "terei", "tive"], answer: "tivesse", tense: "imperfect subjunctive"),
            TenseItem(id: 7, sentence: "Se eu fosse prefeito, ___ mais parques.", cue: "Conditional result", options: ["construiria", "construo", "construí", "construía"], answer: "construiria", tense: "conditional"),
            TenseItem(id: 8, sentence: "Todo dia eu ___ cedo.", cue: "Every day", options: ["acordo", "acordei", "acordava", "acordarei"], answer: "acordo", tense: "present"),
            TenseItem(id: 9, sentence: "Minha avó sempre ___ feijão aos domingos.", cue: "Repeated habit in the past", options: ["fazia", "faz", "fez", "fará"], answer: "fazia", tense: "pretérito imperfeito"),
            TenseItem(id: 10, sentence: "Ano que vem eu ___ uma nova língua.", cue: "Next year", options: ["vou aprender", "aprendi", "aprendia", "aprendo"], answer: "vou aprender", tense: "future with ir"),
            TenseItem(id: 11, sentence: "Quando eu cheguei, a festa já ___ começado.", cue: "Already finished before I arrived", options: ["tinha", "tenho", "terei", "tive"], answer: "tinha", tense: "pretérito mais-que-perfeito"),
            TenseItem(id: 12, sentence: "Espero que você ___ bem.", cue: "I hope that…", options: ["esteja", "está", "estará", "estava"], answer: "esteja", tense: "present subjunctive"),
            TenseItem(id: 13, sentence: "Ele disse que ___ amanhã.", cue: "Reported future", options: ["viria", "vem", "veio", "vinha"], answer: "viria", tense: "conditional"),
            TenseItem(id: 14, sentence: "Eu ___ ao mercado hoje de manhã.", cue: "This morning, already done", options: ["fui", "vou", "ia", "irei"], answer: "fui", tense: "pretérito perfeito")
        ],
        isGenderSwap: { a, b in
            let pairs = [("o", "a"), ("os", "as"), ("a", "o"), ("as", "os")]
            for (left, right) in pairs {
                guard a.hasSuffix(left), b.hasSuffix(right) else { continue }
                let stemA = String(a.dropLast(left.count))
                let stemB = String(b.dropLast(right.count))
                if stemA == stemB, stemA.count >= 3 { return true }
            }
            return false
        },
        isConjugationSwap: { a, b in
            let vowels: Set<Character> = ["a", "e", "o"]
            let aa = Array(a)
            let bb = Array(b)
            guard aa.count == bb.count, aa.count >= 4 else { return false }
            let diffs = zip(aa, bb).enumerated().filter { $0.element.0 != $0.element.1 }
            guard diffs.count == 1, let diff = diffs.first else { return false }
            return diff.offset == aa.count - 1 && vowels.contains(diff.element.0) && vowels.contains(diff.element.1)
        },
        localNotes: { _, turns in
            var notes: [DialogueNote] = []
            let blob = SpeechGrade.normalize(turns.map(\.heard).joined(separator: " "), language: .portuguese)
            if blob.contains("sou cansad") || blob.contains("sou nervos") || blob.contains("sou bem") {
                notes.append(DialogueNote(issue: "line", heard: "sou…", say: "Estou cansado", why: "How you feel right now takes estar: estou, not sou."))
            }
            if blob.contains("estou de ") && blob.contains("estados") {
                notes.append(DialogueNote(issue: "line", heard: "estou de", say: "Sou de…", why: "Where you're from takes ser: sou de."))
            }
            if blob.contains("tenho vinte ano ") || blob.hasSuffix("tenho vinte ano") {
                notes.append(DialogueNote(issue: "line", heard: "ano", say: "Tenho vinte anos", why: "Anos is plural when you say your age."))
            }
            return notes
        },
        speakerRewrite: { text, feminine in
            guard feminine, let regex = speakerPattern else { return text }
            var out = text
            let ns = out as NSString
            let matches = regex.matches(in: out, range: NSRange(location: 0, length: ns.length))
            for m in matches.reversed() {
                let word = ns.substring(with: m.range)
                guard let fem = speakerAdjectives[word.lowercased()] else { continue }
                let rep = word.first?.isUppercase == true ? fem.prefix(1).uppercased() + fem.dropFirst() : fem
                out = (out as NSString).replacingCharacters(in: m.range, with: rep)
            }
            return out
        }
    )
}
