import Foundation

/// Italian curriculum: 22 scenes across 5 college stages (101–401) and all 7 AP thematic units.
/// Guide: Giulia. Keeps legacy IDs (`it-you`, `it-feel`, `it-weather`, `it-work`) intact.
enum ItalianPath {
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
        t("it-you", "Introducing yourself", "👋", unit: .foundation, stage: .survive, scene: "scene_cafe",
          situation: "Giulia leans over the counter and asks who you are",
          tensePlain: "Buongiorno. Mi chiamo… Ho venti anni. Vengo da… Piacere.",
          phrases: [
            p("it-you-hello", "Good morning", "Buongiorno", ["buongiorno"],
              tip: "The everyday good morning. Open with it, then say your name.", cue: "Buongiorno!", cueEnglish: "Hello!"),
            p("it-you-name", "My name is…", "Mi chiamo…", ["chiamo"],
              tip: "Then your name.", cue: "Come ti chiami?", cueEnglish: "What's your name?",
              nudge: "Literally: I call myself…", example: "Mi chiamo Alex"),
            p("it-you-age", "I'm twenty years old", "Ho venti anni", ["ho", "anni"],
              tip: "Italian ages with avere (to have): you “have” years. Swap venti for your number.", cue: "Quanti anni hai?", cueEnglish: "How old are you?",
              nudge: "Start with Ho + age + anni.",
              gloss: "Ho = I have · venti = 20 · anni = years"),
            p("it-you-from", "I'm from…", "Vengo da…", ["vengo"],
              tip: "Vengo da + your city: Vengo da Boston. Most countries take an article: Vengo dagli Stati Uniti.",
              cue: "Di dove sei?", cueEnglish: "Where are you from?",
              nudge: "Vengo da… = I come from…"),
            p("it-you-meet", "Nice to meet you", "Piacere", ["piacere"],
              cue: "Mi chiamo Giulia.", cueEnglish: "She told you her name.",
              nudge: "One warm word starting with P.")
          ],
          beats: [
            PathBeat(id: "it-you-q0", ask: "Buongiorno!", askEnglish: "Hello!", accept: ["buongiorno"], coach: "Buongiorno",
                     storyContext: "Giulia greets you at the café counter.", confirmsBack: true),
            b("it-you-q1", "Come ti chiami?", "What's your name?", ["chiamo"], "Mi chiamo…",
              context: "Giulia slides an espresso across the bar.",
              nudge: "Tell Giulia your name in Italian.",
              rephrase: "Mi chiamo + your name.",
              example: "Mi chiamo Sam"),
            b("it-you-q2", "Quanti anni hai?", "How old are you?", ["anni"], "Ho venti anni",
              context: "She asks if you're a student.",
              nudge: "Say your age using Ho… anni.",
              rephrase: "Ho [number] anni.",
              example: "Ho venticinque anni"),
            b("it-you-q3", "Di dove sei?", "Where are you from?", ["vengo"], "Vengo da…",
              context: "She listens to your vowels.",
              nudge: "Say where you come from.",
              rephrase: "Vengo da… or Sono di…")
          ]),

        t("it-feel", "How are you", "💬", unit: .foundation, stage: .survive, scene: "scene_terrace",
          situation: "Giulia asks how you're holding up on day two",
          tensePlain: "Sto bene. Sono stanco. Sono nervoso. E tu?",
          phrases: [
            p("it-feel-ok", "I'm well", "Sto bene", ["sto", "bene"],
              cue: "Come stai?", cueEnglish: "How are you?",
              nudge: "Two short words: Sto…"),
            p("it-feel-tired", "I'm tired", "Sono stanco", ["sono", "stanc"],
              cue: "Sei stanco?", cueEnglish: "Are you tired?",
              nudge: "End in -o or -a to match yourself."),
            p("it-feel-nervous", "I'm nervous", "Sono nervoso", ["sono", "nervos"],
              cue: "Sei nervoso?", cueEnglish: "Are you nervous?",
              nudge: "Sono + nervous (-o/-a)."),
            p("it-feel-you", "And you?", "E tu?", ["tu"],
              cue: "Sto bene.", cueEnglish: "She said she's well.",
              nudge: "Bounce it back in two tiny words.")
          ],
          beats: [
            b("it-feel-q1", "Come stai?", "How are you?", ["sto", "bene", "stanc", "nervos"], "Sto bene",
              context: "Morning sun hits the terrace tables.",
              nudge: "Answer with Sto bene or how you really feel.",
              rephrase: "Sto bene, Sono stanco/a, or Sono nervoso/a."),
            b("it-feel-q2", "Sei stanco?", "Are you tired?", ["stanc", "bene"], "Sono stanco",
              context: "You carried bags up three stone flights.",
              nudge: "Say if you're tired or fine.",
              rephrase: "Sono stanco/a or Sto bene."),
            b("it-feel-q3", "Sei nervoso?", "Are you nervous?", ["nervos", "bene"], "Sono nervoso",
              context: "Everyone around you speaks fast Italian.",
              nudge: "Be honest about nerves.",
              rephrase: "Sì, sono nervoso/a or No, sto bene.")
          ]),

        t("it-weather", "Weather", "🌤", unit: .foundation, stage: .survive, scene: "scene_plaza",
          situation: "Sharing a morning look at the piazza sky",
          tensePlain: "C'è il sole. Fa freddo. Fa caldo. Sta piovendo.",
          phrases: [
            p("it-wx-sun", "It's sunny", "C'è il sole", ["sole"],
              cue: "Che tempo fa?", cueEnglish: "What's the weather like?"),
            p("it-wx-cold", "It's cold", "Fa freddo", ["freddo"],
              cue: "Fa freddo?", cueEnglish: "Is it cold?"),
            p("it-wx-hot", "It's hot", "Fa caldo", ["caldo"],
              cue: "Fa caldo?", cueEnglish: "Is it hot?"),
            p("it-wx-rain", "It's raining", "Sta piovendo", ["piovendo"],
              cue: "Sta piovendo?", cueEnglish: "Is it raining?")
          ],
          beats: [
            b("it-wx-q1", "Che tempo fa oggi?", "What's the weather like today?", ["sole", "freddo", "caldo", "piovendo"], "C'è il sole",
              context: "You step out into the cobblestone piazza.",
              nudge: "Describe today's weather.",
              rephrase: "C'è il sole, Fa freddo, Fa caldo, or Sta piovendo."),
            b("it-wx-q2", "Fa freddo o caldo?", "Is it cold or hot?", ["freddo", "caldo"], "Fa freddo",
              context: "Giulia zips up her jacket.",
              nudge: "Pick cold or hot.",
              rephrase: "Fa freddo or Fa caldo."),
            b("it-wx-q3", "Sta piovendo?", "Is it raining?", ["piovendo", "sole"], "Sì, sta piovendo",
              context: "A few drops hit the awning.",
              nudge: "Confirm rain or sun.",
              rephrase: "Sì, sta piovendo or No, c'è il sole.")
          ]),

        t("it-way", "Directions", "🧭", unit: .foundation, stage: .survive, scene: "scene_road",
          situation: "Asking how to reach the train station and the sea",
          tensePlain: "Dov'è la stazione? Sempre dritto. A destra. Prendo l'autobus.",
          phrases: [
            p("it-way-where", "Where is the station?", "Dov'è la stazione?", ["dove", "stazione"],
              cue: "Che cosa cerchi?", cueEnglish: "What are you looking for?"),
            p("it-way-straight", "Go straight ahead", "Vada sempre dritto", ["sempre", "dritto"],
              cue: "Come ci arrivo?", cueEnglish: "How do I get there?"),
            p("it-way-right", "On the right", "A destra", ["destra"],
              cue: "A sinistra o a destra?", cueEnglish: "Left or right?"),
            p("it-way-bus", "I take the bus", "Prendo l'autobus", ["prendo", "autobus"],
              cue: "Come viaggi?", cueEnglish: "How do you travel?")
          ],
          beats: [
            b("it-way-q1", "Che cosa cerchi?", "What are you looking for?", ["stazione"], "Dov'è la stazione?",
              context: "Two alleys split at the fountain.",
              nudge: "Ask where the station is.",
              rephrase: "Dov'è la stazione?"),
            b("it-way-q2", "A sinistra o a destra?", "Left or right?", ["destra", "dritto"], "A destra",
              context: "Giulia points past the market.",
              nudge: "Say right or straight ahead.",
              rephrase: "A destra or Sempre dritto."),
            b("it-way-q3", "Prendi il treno o l'autobus?", "Are you taking the train or bus?", ["prendo", "autobus"], "Prendo l'autobus",
              context: "Morning commuters gather at the stop.",
              nudge: "Say you take the bus.",
              rephrase: "Prendo l'autobus.")
          ]),

        // MARK: - Stage 2 · 102 Daily life
        t("it-home", "Home & shelter", "🏠", unit: .foundation, stage: .dailyLife, scene: "home_room",
          situation: "Your first small room with shutters overlooking the alley",
          tensePlain: "Questa è la mia stanza. Ho bisogno di riposo. La finestra è aperta. Sto tranquillo.",
          phrases: [
            p("it-home-room", "This is my room", "Questa è la mia stanza", ["mia", "stanza"],
              cue: "Dove vivi adesso?", cueEnglish: "Where do you live now?"),
            p("it-home-need", "I need a quiet place", "Ho bisogno di un posto tranquillo", ["bisogno", "tranquillo"],
              cue: "Di che cosa hai bisogno?", cueEnglish: "What do you need?"),
            p("it-home-win", "The window is open", "La finestra è aperta", ["finestra", "aperta"],
              cue: "Fa caldo qui dentro?", cueEnglish: "Is it warm in here?"),
            p("it-home-peace", "I feel at peace here", "Qui mi sento bene", ["sento", "bene"],
              cue: "Come ti senti qui?", cueEnglish: "How do you feel here?")
          ],
          beats: [
            b("it-home-q1", "Com'è la tua nuova casa?", "How is your new place?", ["stanza", "bene"], "Questa è la mia stanza",
              context: "Giulia peeks through the wooden shutters.",
              nudge: "Show your room or say how it feels.",
              rephrase: "Questa è la mia stanza."),
            b("it-home-q2", "Di che cosa hai bisogno?", "What do you need?", ["bisogno", "tranquillo"], "Ho bisogno di un posto tranquillo",
              context: "Street noise drifts up from below.",
              nudge: "Say Ho bisogno di…",
              rephrase: "Ho bisogno di un posto tranquillo."),
            b("it-home-q3", "Ti trovi bene qui?", "Do you feel good here?", ["sento", "bene", "aperta"], "Qui mi sento bene",
              context: "Fresh air comes through the shutters.",
              nudge: "Say you feel at ease here.",
              rephrase: "Sì, qui mi sento bene.")
          ]),

        t("it-work", "Work and study", "💼", unit: .foundation, stage: .dailyLife, scene: "scene_cafe",
          situation: "Telling Giulia what keeps you busy all week",
          tensePlain: "Lavoro. Studio. Lavoro e studio. Che cosa fai?",
          phrases: [
            p("it-work-work", "I work", "Lavoro", ["lavoro"],
              cue: "Che cosa fai?", cueEnglish: "What do you do?"),
            p("it-work-study", "I study", "Studio", ["studio"],
              cue: "Studi?", cueEnglish: "Do you study?"),
            p("it-work-both", "I work and I study", "Lavoro e studio", ["lavoro", "studio"],
              cue: "Studi o lavori?", cueEnglish: "Do you study or work?"),
            p("it-work-what", "What do you do?", "Che cosa fai?", ["cosa", "fai"],
              cueEnglish: "Ask what they do.")
          ],
          beats: [
            b("it-work-q1", "Che cosa fai?", "What do you do?", ["lavoro", "studio"], "Lavoro",
              context: "Between orders, Giulia asks about your days.",
              nudge: "Say whether you work or study.",
              rephrase: "Lavoro or Studio."),
            b("it-work-q2", "Studi o lavori?", "Do you study or work?", ["studio", "lavoro"], "Lavoro e studio",
              context: "She sees notebooks next to your phone.",
              nudge: "Say you work and study.",
              rephrase: "Lavoro e studio."),
            b("it-work-q3", "E non chiedi a me?", "Aren't you asking me?", ["cosa", "fai"], "Che cosa fai?",
              context: "She taps the espresso bar laughing.",
              nudge: "Ask her what she does.",
              rephrase: "Che cosa fai?")
          ]),

        t("it-past", "Yesterday", "📖", unit: .foundation, stage: .dailyLife, scene: "scene_terrace",
          situation: "Sharing how yesterday went",
          tensePlain: "Ieri ho lavorato. Ero stanco. Sono andato al parco. È stata una bella giornata.",
          phrases: [
            p("it-past-work", "Yesterday I worked", "Ieri ho lavorato", ["ieri", "lavorato"],
              cue: "Che cosa hai fatto ieri?", cueEnglish: "What did you do yesterday?"),
            p("it-past-tired", "I was very tired", "Ero molto stanco", ["ero", "stanc"],
              cue: "Come stavi ieri sera?", cueEnglish: "How were you last night?"),
            p("it-past-park", "I went to the park", "Sono andato al parco", ["parco", "andat"],
              cue: "Dove sei andato?", cueEnglish: "Where did you go?"),
            p("it-past-good", "It was a good day", "È stata una bella giornata", ["bella", "giornata"],
              cue: "Com'è andata?", cueEnglish: "How did it go?")
          ],
          beats: [
            b("it-past-q1", "Che cosa hai fatto ieri?", "What did you do yesterday?", ["lavorato", "parco"], "Ieri ho lavorato",
              context: "Coffee and cornetto on the terrace.",
              nudge: "Say you worked or went to the park.",
              rephrase: "Ieri ho lavorato or Sono andato/a al parco."),
            b("it-past-q2", "Eri stanco ieri sera?", "Were you tired last night?", ["ero", "stanc"], "Ero molto stanco",
              context: "You stayed late closing up.",
              nudge: "Say Ero molto stanco/a.",
              rephrase: "Sì, ero molto stanco/a."),
            b("it-past-q3", "Com'è andata alla fine?", "How did it go in the end?", ["bella", "giornata"], "È stata una bella giornata",
              context: "She waits to hear if it was worth it.",
              nudge: "Say it was a lovely day.",
              rephrase: "È stata una bella giornata.")
          ]),

        t("it-family", "Family", "🏡", unit: .families, stage: .dailyLife, scene: "scene_cabin",
          situation: "Talking about siblings, parents, and Sunday calls",
          tensePlain: "Ho due fratelli. I miei genitori vivono lontano. Mi manca la famiglia.",
          phrases: [
            p("it-fam-sib", "I have two siblings", "Ho due fratelli", ["ho", "fratelli"],
              cue: "Hai fratelli o sorelle?", cueEnglish: "Do you have brothers or sisters?"),
            p("it-fam-parents", "My parents live far away", "I miei genitori vivono lontano", ["genitori", "vivono"],
              cue: "Dove vivono i tuoi?", cueEnglish: "Where do your parents live?"),
            p("it-fam-mom", "I'm close with my mom", "Sono molto legato a mia madre", ["legat", "madre"],
              cue: "Senti spesso tua madre?", cueEnglish: "Do you talk to your mom often?"),
            p("it-fam-miss", "I miss my family", "Mi manca la mia famiglia", ["manca", "famiglia"],
              cue: "Ti mancano?", cueEnglish: "Do you miss them?")
          ],
          beats: [
            b("it-fam-q1", "Hai fratelli o sorelle?", "Do you have siblings?", ["fratelli"], "Ho due fratelli",
              context: "Sunday lunch plates are piled high.",
              nudge: "Tell her about your siblings.",
              rephrase: "Ho due fratelli."),
            b("it-fam-q2", "Dove vivono i tuoi genitori?", "Where do your parents live?", ["genitori", "vivono"], "I miei genitori vivono lontano",
              context: "She pours sparkling water.",
              nudge: "Say they live far away.",
              rephrase: "I miei genitori vivono lontano."),
            b("it-fam-q3", "Ti manca la tua famiglia?", "Do you miss your family?", ["manca", "famiglia", "madre"], "Mi manca la mia famiglia",
              context: "Sunday always makes you think of home.",
              nudge: "Use Mi manca…",
              rephrase: "Sì, mi manca la mia famiglia.")
          ]),

        t("it-friends", "Friends and plans", "🎉", unit: .contemporary, stage: .dailyLife, scene: "scene_plaza",
          situation: "Making evening plans with new friends",
          tensePlain: "Ho buoni amici qui. Mi piace cucinare. Stasera usciamo.",
          phrases: [
            p("it-fr-friends", "I have good friends here", "Ho buoni amici qui", ["buoni", "amici"],
              cue: "Hai già amici qui?", cueEnglish: "Do you have friends here?"),
            p("it-fr-like", "I like reading and cooking", "Mi piace leggere e cucinare", ["piace", "cucinare"],
              cue: "Che cosa ti piace fare?", cueEnglish: "What do you like to do?"),
            p("it-fr-wknd", "On weekends I rest", "Nel fine settimana mi riposo", ["fine", "riposo"],
              cue: "Che fai il sabato?", cueEnglish: "What do you do Saturday?"),
            p("it-fr-tonight", "We're going out tonight", "Stasera usciamo insieme", ["stasera", "usciamo"],
              cue: "Usciamo stasera?", cueEnglish: "Are we going out tonight?")
          ],
          beats: [
            b("it-fr-q1", "Hai trovato amici qui?", "Have you found friends here?", ["amici"], "Ho buoni amici qui",
              context: "Evening stroll under café lights.",
              nudge: "Mention good friends here.",
              rephrase: "Sì, ho buoni amici qui."),
            b("it-fr-q2", "Che cosa ti piace fare nel tempo libero?", "What do you like doing in free time?", ["piace", "cucinare", "riposo"], "Mi piace leggere e cucinare",
              context: "Giulia plans a small get-together.",
              nudge: "Say what you like doing or resting.",
              rephrase: "Mi piace leggere e cucinare."),
            b("it-fr-q3", "Usciamo stasera?", "Shall we go out tonight?", ["stasera", "usciamo"], "Stasera usciamo insieme",
              context: "Friends wave from across the square.",
              nudge: "Say you're going out together tonight.",
              rephrase: "Sì, stasera usciamo insieme.")
          ]),

        // MARK: - Stage 3 · 201 Community & Identity
        t("it-city", "Town or city", "🏙️", unit: .families, stage: .community, scene: "scene_plaza",
          situation: "Talking about neighborhood pace, traffic, and warmth",
          tensePlain: "La città è rumorosa. Il mio paese è tranquillo. Qui tutti si conoscono.",
          phrases: [
            p("it-city-big", "Big cities are noisy", "Le grandi città sono rumorose", ["citta", "rumorose"],
              cue: "Com'è la grande città?", cueEnglish: "What's the big city like?"),
            p("it-city-quiet", "My town is quiet", "Il mio paese è tranquillo", ["paese", "tranquillo"],
              cue: "Com'è il tuo paese?", cueEnglish: "What's your town like?"),
            p("it-city-know", "Here everyone knows everyone", "Qui tutti si conoscono", ["tutti", "conoscono"],
              cue: "I vicini si salutano?", cueEnglish: "Do neighbors greet each other?"),
            p("it-city-bus", "Traffic moves slowly at noon", "A mezzogiorno c'è traffico", ["mezzogiorno", "traffico"],
              cue: "Com'è il traffico?", cueEnglish: "How's traffic?")
          ],
          beats: [
            b("it-city-q1", "Preferisci la città o il paese?", "Do you prefer the city or town?", ["paese", "tranquillo", "citta"], "Il mio paese è tranquillo",
              context: "Scooters hum past the old arch.",
              nudge: "Contrast the quiet town and noisy city.",
              rephrase: "Il mio paese è tranquillo."),
            b("it-city-q2", "Qui i vicini si conoscono?", "Do neighbors know each other here?", ["tutti", "conoscono"], "Qui tutti si conoscono",
              context: "The baker calls out your name from his door.",
              nudge: "Say everyone knows everyone.",
              rephrase: "Sì, qui tutti si conoscono."),
            b("it-city-q3", "Com'è la strada a quest'ora?", "How's the road at this hour?", ["traffico", "mezzogiorno"], "A mezzogiorno c'è traffico",
              context: "Delivery vans pause by the fountain.",
              nudge: "Mention traffic at noon.",
              rephrase: "A mezzogiorno c'è traffico.")
          ]),

        t("it-childhood", "Growing up", "🧸", unit: .families, stage: .community, scene: "scene_cabin",
          situation: "Childhood memories in imperfect tense",
          tensePlain: "Da piccolo giocavo fuori. Mia nonna cucinava sempre. Eravamo felici.",
          phrases: [
            p("it-ch-young", "When I was young I played outside", "Da piccolo giocavo fuori", ["piccol", "giocavo"],
              cue: "Che facevi da bambino?", cueEnglish: "What did you do as a kid?"),
            p("it-ch-grandma", "My grandma always cooked pasta", "Mia nonna cucinava sempre la pasta", ["nonna", "pasta"],
              cue: "Chi cucinava la domenica?", cueEnglish: "Who cooked on Sunday?"),
            p("it-ch-summer", "In summer we went to the sea", "D'estate andavamo al mare", ["estate", "mare"],
              cue: "Dove andavate in vacanza?", cueEnglish: "Where did you go on vacation?"),
            p("it-ch-happy", "We were happy with little", "Eravamo felici con poco", ["eravamo", "felici"],
              cue: "Com'era la tua infanzia?", cueEnglish: "How was your childhood?")
          ],
          beats: [
            b("it-ch-q1", "Che cosa facevi da bambino?", "What did you do as a child?", ["giocavo", "piccol", "mare"], "Da piccolo giocavo fuori",
              context: "Old snapshots sit on the kitchen table.",
              nudge: "Use imperfect -avo/-avamo.",
              rephrase: "Da piccolo/a giocavo fuori."),
            b("it-ch-q2", "Chi cucinava a casa tua?", "Who cooked at your house?", ["nonna", "pasta"], "Mia nonna cucinava sempre la pasta",
              context: "The sauce simmers slowly on the stove.",
              nudge: "Talk about your grandma cooking.",
              rephrase: "Mia nonna cucinava sempre la pasta."),
            b("it-ch-q3", "Siete stati felici allora?", "Were you happy back then?", ["eravamo", "felici"], "Eravamo felici con poco",
              context: "Giulia nods with a warm smile.",
              nudge: "Say you were happy with little.",
              rephrase: "Sì, eravamo felici con poco.")
          ]),

        t("it-community", "Helping out", "🤝", unit: .families, stage: .community, scene: "scene_stall",
          situation: "Helping neighbors set up the street fair",
          tensePlain: "Aiuto i vicini. Puliamo il parco. Insieme siamo più forti.",
          phrases: [
            p("it-com-help", "I help in the neighborhood", "Aiuto nel quartiere", ["aiuto", "quartiere"],
              cue: "Come partecipi nel quartiere?", cueEnglish: "How do you pitch in?"),
            p("it-com-park", "We clean the park together", "Puliamo il parco insieme", ["puliamo", "parco"],
              cue: "Che fate sabato?", cueEnglish: "What are you doing Saturday?"),
            p("it-com-kids", "I read stories to the kids", "Leggo storie ai bambini", ["leggo", "bambini"],
              cue: "Come aiuti a scuola?", cueEnglish: "How do you help at school?"),
            p("it-com-together", "Together we build community", "Insieme creiamo comunità", ["insieme", "comunita"],
              cue: "Perché lo fate?", cueEnglish: "Why do you do it?")
          ],
          beats: [
            b("it-com-q1", "Come aiuti in piazza oggi?", "How are you helping in the square today?", ["aiuto", "quartiere", "parco"], "Aiuto nel quartiere",
              context: "Bunting stretches across the street.",
              nudge: "Mention helping the neighborhood or cleaning the park.",
              rephrase: "Aiuto nel quartiere."),
            b("it-com-q2", "Che fai con i bambini?", "What do you do with the kids?", ["leggo", "bambini"], "Leggo storie ai bambini",
              context: "Kids gather by the library steps.",
              nudge: "Say you read stories to the kids.",
              rephrase: "Leggo storie ai bambini."),
            b("it-com-q3", "Vale la pena tutto questo lavoro?", "Is all this work worth it?", ["insieme", "comunita"], "Insieme creiamo comunità",
              context: "Neighbors share a tray of pastries.",
              nudge: "Say together we build community.",
              rephrase: "Sì, insieme creiamo comunità.")
          ]),

        t("it-roots", "Where you're from", "🕊️", unit: .identities, stage: .community, scene: "loc_church",
          situation: "Exploring heritage, home speech, and belonging",
          tensePlain: "A casa parliamo due lingue. Sono fiero delle mie radici.",
          phrases: [
            p("it-roots-lang", "At home we speak two languages", "A casa parliamo due lingue", ["parliamo", "lingue"],
              cue: "Che lingua parlate a casa?", cueEnglish: "What language do you speak at home?"),
            p("it-roots-proud", "I'm proud of my roots", "Sono fiero delle mie radici", ["fier", "radici"],
              cue: "Che significano le tue origini?", cueEnglish: "What do your roots mean?"),
            p("it-roots-id", "Identity has many voices", "L'identità ha molte voci", ["identita", "voci"],
              cue: "Come vivi due culture?", cueEnglish: "How do you live two cultures?"),
            p("it-roots-link", "This language brings us closer", "Questa lingua ci avvicina", ["lingua", "avvicina"],
              cue: "Perché studi l'italiano?", cueEnglish: "Why study Italian?")
          ],
          beats: [
            b("it-roots-q1", "Che lingua si parla a casa tua?", "What language is spoken at your home?", ["parliamo", "lingue"], "A casa parliamo due lingue",
              context: "Church bells fade into evening hush.",
              nudge: "Say you speak two languages at home.",
              rephrase: "A casa parliamo due lingue."),
            b("it-roots-q2", "Come vivi le tue radici?", "How do you feel about your roots?", ["fier", "radici", "voci"], "Sono fiero delle mie radici",
              context: "Giulia asks with real curiosity.",
              nudge: "Say you're proud of your roots.",
              rephrase: "Sono fiero/a delle mie radici."),
            b("it-roots-q3", "Perché continui a studiare?", "Why keep studying?", ["avvicina", "lingua"], "Questa lingua ci avvicina",
              context: "You trade notebooks on the bench.",
              nudge: "Say this language brings us closer.",
              rephrase: "Questa lingua ci avvicina.")
          ]),

        t("it-holidays", "Holidays & customs", "🏮", unit: .identities, stage: .community, scene: "scene_sunset",
          situation: "Comparing holiday tables, stories, and traditions",
          tensePlain: "Tutta la famiglia si riunisce. Prepariamo un piatto speciale. Teniamo vive le tradizioni.",
          phrases: [
            p("it-hol-gather", "The whole family gathers", "Tutta la famiglia si riunisce", ["famiglia", "riunisce"],
              cue: "Come festeggiate le feste?", cueEnglish: "How do you celebrate holidays?"),
            p("it-hol-meal", "We make a special dish", "Prepariamo un piatto speciale", ["piatto", "speciale"],
              cue: "Che cosa preparate?", cueEnglish: "What do you make?"),
            p("it-hol-trad", "We keep traditions alive", "Teniamo vive le tradizioni", ["vive", "tradizioni"],
              cue: "Perché sono importanti?", cueEnglish: "Why do they matter?"),
            p("it-hol-laugh", "Everyone laughs around the table", "Tutti ridono intorno alla tavola", ["ridono", "tavola"],
              cue: "Com'è l'atmosfera?", cueEnglish: "What's the mood like?")
          ],
          beats: [
            b("it-hol-q1", "Come passate le feste in famiglia?", "How does your family spend holidays?", ["famiglia", "riunisce", "tavola"], "Tutta la famiglia si riunisce",
              context: "Festive lights flicker above the street.",
              nudge: "Say the whole family gathers.",
              rephrase: "Tutta la famiglia si riunisce."),
            b("it-hol-q2", "Che cosa cucinate di speciale?", "What special food do you cook?", ["piatto", "speciale"], "Prepariamo un piatto speciale",
              context: "Giulia wants the recipe.",
              nudge: "Mention making a special dish.",
              rephrase: "Prepariamo un piatto speciale."),
            b("it-hol-q3", "Perché conservate queste usanze?", "Why preserve those customs?", ["tradizioni", "vive"], "Teniamo vive le tradizioni",
              context: "Lanterns reflect in the harbor.",
              nudge: "Say you keep traditions alive.",
              rephrase: "Teniamo vive le tradizioni.")
          ]),

        t("it-register", "Polite vs casual", "🎩", unit: .identities, stage: .community, scene: "scene_cafe",
          situation: "Knowing when to say Lei (formal) vs tu (casual)",
          tensePlain: "Mi scusi, può aiutarmi? Possiamo darci del tu. La cortesia apre ogni porta.",
          phrases: [
            p("it-reg-lei", "Excuse me, could you help me?", "Mi scusi, può aiutarmi?", ["scusi", "aiutarmi"],
              tip: "Mi scusi and può use polite Lei.", cue: "Come parli a un professore?", cueEnglish: "How do you address a teacher?"),
            p("it-reg-moment", "Excuse me, do you have a minute?", "Scusi, ha un minuto?", ["scusi", "minuto"],
              cue: "Come fermi uno sconosciuto?", cueEnglish: "How do you stop a stranger?"),
            p("it-reg-tu", "We can use tu with each other", "Possiamo darci del tu", ["darci", "tu"],
              cue: "Tra amici come si parla?", cueEnglish: "How do friends speak?"),
            p("it-reg-kind", "Courtesy opens every door", "La cortesia apre ogni porta", ["cortesia", "porta"],
              cue: "Perché cambia il tono?", cueEnglish: "Why change tone?")
          ],
          beats: [
            b("it-reg-q1", "Come chiedi aiuto al direttore?", "How do you ask the director for help?", ["scusi", "aiutarmi", "minuto"], "Mi scusi, può aiutarmi?",
              context: "An older shopkeeper greets you formally.",
              nudge: "Use polite Mi scusi / Lei.",
              rephrase: "Mi scusi, può aiutarmi?"),
            b("it-reg-q2", "Devo darle del Lei ancora?", "Should I still use Lei with you?", ["darci", "tu"], "Possiamo darci del tu",
              context: "Giulia grins when you sound too formal.",
              nudge: "Say we can use tu.",
              rephrase: "No, possiamo darci del tu."),
            b("it-reg-q3", "Perché curi tanto il registro?", "Why care so much about register?", ["cortesia", "porta"], "La cortesia apre ogni porta",
              context: "Politeness earns you an extra pastry.",
              nudge: "Say courtesy opens every door.",
              rephrase: "La cortesia apre ogni porta.")
          ]),

        // MARK: - Stage 4 · 301 Ideas & Culture
        t("it-art", "Art & music", "🎨", unit: .beauty, stage: .culture, scene: "scene_plaza",
          situation: "Talking about murals, street music, and beauty",
          tensePlain: "Questa canzone mi emoziona. L'arte racconta una storia. Amo la musica dal vivo.",
          phrases: [
            p("it-art-song", "This song moves me", "Questa canzone mi emoziona", ["canzone", "emoziona"],
              cue: "Che effetto ti fa?", cueEnglish: "How does it make you feel?"),
            p("it-art-story", "Art tells a true story", "L'arte racconta una storia vera", ["arte", "storia"],
              cue: "Che cosa dice questo quadro?", cueEnglish: "What does this painting say?"),
            p("it-art-visit", "I love small galleries", "Amo le piccole gallerie", ["piccole", "gallerie"],
              cue: "Vai spesso ai musei?", cueEnglish: "Do you visit museums often?"),
            p("it-art-live", "Live music unites the square", "La musica dal vivo unisce la piazza", ["musica", "unisce"],
              cue: "Ti piace suonare fuori?", cueEnglish: "Do you like outdoor music?")
          ],
          beats: [
            b("it-art-q1", "Che cosa ti colpisce di questo murale?", "What strikes you about this mural?", ["arte", "storia", "gallerie"], "L'arte racconta una storia vera",
              context: "Warm ochre paint covers the plaza wall.",
              nudge: "Say art tells a story.",
              rephrase: "L'arte racconta una storia vera."),
            b("it-art-q2", "Ti piace questa canzone?", "Do you like this song?", ["canzone", "emoziona"], "Questa canzone mi emoziona",
              context: "An acoustic guitar plays nearby.",
              nudge: "Say the song moves you.",
              rephrase: "Sì, questa canzone mi emoziona."),
            b("it-art-q3", "Che effetto ha la musica sul quartiere?", "What effect does music have on the neighborhood?", ["musica", "unisce"], "La musica dal vivo unisce la piazza",
              context: "Neighbors stop to listen together.",
              nudge: "Say live music unites the square.",
              rephrase: "La musica dal vivo unisce la piazza.")
          ]),

        t("it-design", "Buildings & style", "🏛️", unit: .beauty, stage: .culture, scene: "loc_church",
          situation: "Noticing centuries-old stone next to everyday Italian style",
          tensePlain: "Gli edifici antichi hanno anima. Il design moderno è pratico. Lo stile parla di noi.",
          phrases: [
            p("it-des-old", "Old buildings have soul", "Gli edifici antichi hanno anima", ["edifici", "anima"],
              cue: "Ti piace il centro storico?", cueEnglish: "Do you like the old center?"),
            p("it-des-mod", "Modern design saves space", "Il design moderno risparmia spazio", ["design", "spazio"],
              cue: "Che porta il nuovo design?", cueEnglish: "What does new design bring?"),
            p("it-des-style", "Clothes reflect personality", "I vestiti riflettono la personalità", ["vestiti", "personalita"],
              cue: "La moda conta per te?", cueEnglish: "Does style matter to you?"),
            p("it-des-mix", "Old and new live well together", "Antico e moderno vivono bene insieme", ["antico", "moderno"],
              cue: "Funzionano insieme?", cueEnglish: "Do they work together?")
          ],
          beats: [
            b("it-des-q1", "Perché ti piace passeggiare qui?", "Why do you like walking here?", ["edifici", "anima"], "Gli edifici antichi hanno anima",
              context: "Stone arches meet sleek glass cafés.",
              nudge: "Say old buildings have soul.",
              rephrase: "Gli edifici antichi hanno anima."),
            b("it-des-q2", "Che ne pensi del nuovo palazzo?", "What do you think of the new building?", ["design", "spazio", "antico", "moderno"], "Antico e moderno vivono bene insieme",
              context: "Giulia glances between the tower and church.",
              nudge: "Say old and new live well together.",
              rephrase: "Antico e moderno vivono bene insieme."),
            b("it-des-q3", "Perché scegli con cura come vestirti?", "Why choose carefully how you dress?", ["vestiti", "personalita"], "I vestiti riflettono la personalità",
              context: "Walking past local tailor shops.",
              nudge: "Say clothes reflect personality.",
              rephrase: "I vestiti riflettono la personalità.")
          ]),

        t("it-tech", "Phones & technology", "📱", unit: .science, stage: .culture, scene: "scene_cafe",
          situation: "Weighing convenience against distraction",
          tensePlain: "Il telefono è utile, ma distrae. Preferisco parlare faccia a faccia.",
          phrases: [
            p("it-tech-use", "The phone is useful every day", "Il telefono è utile ogni giorno", ["telefono", "utile"],
              cue: "Usi molto il telefono?", cueEnglish: "Do you use your phone much?"),
            p("it-tech-dist", "Too many alerts distract us", "Troppi avvisi ci distraggono", ["avvisi", "distraggono"],
              cue: "Qual è il lato negativo?", cueEnglish: "What's the downside?"),
            p("it-tech-off", "I put it away at dinner", "A cena metto via il telefono", ["cena", "telefono"],
              cue: "Come stacchi la spina?", cueEnglish: "How do you unplug?"),
            p("it-tech-face", "Talking in person is better", "Parlare dal vivo è molto meglio", ["vivo", "meglio"],
              cue: "Messaggio o caffè?", cueEnglish: "Text or coffee?")
          ],
          beats: [
            b("it-tech-q1", "Quanto ti aiuta il telefono qui?", "How much does your phone help here?", ["telefono", "utile"], "Il telefono è utile ogni giorno",
              context: "Giulia checks a map then puts it down.",
              nudge: "Say it's useful every day.",
              rephrase: "Il telefono è utile ogni giorno."),
            b("it-tech-q2", "Che cosa ti stanca degli schermi?", "What tires you about screens?", ["avvisi", "distraggono", "cena"], "Troppi avvisi ci distraggono",
              context: "Notifications chime across the room.",
              nudge: "Say too many alerts distract us.",
              rephrase: "Troppi avvisi ci distraggono."),
            b("it-tech-q3", "Basta scriversi su chat?", "Is messaging in chat enough?", ["vivo", "meglio"], "Parlare dal vivo è molto meglio",
              context: "She raises her coffee cup.",
              nudge: "Say talking in person is better.",
              rephrase: "No, parlare dal vivo è molto meglio.")
          ]),

        t("it-science", "Science & health", "🔬", unit: .science, stage: .culture, scene: "loc_classroom",
          situation: "Discussing health studies, sleep, and reliable facts",
          tensePlain: "Gli scienziati hanno scoperto molto. Dormire bene fa bene alla salute.",
          phrases: [
            p("it-sci-found", "Researchers found clear proof", "I ricercatori hanno trovato prove chiare", ["ricercatori", "prove"],
              cue: "Che dice lo studio?", cueEnglish: "What does the study say?"),
            p("it-sci-sleep", "Sleeping well protects health", "Dormire bene protegge la salute", ["dormire", "salute"],
              cue: "Perché conta il riposo?", cueEnglish: "Why does rest matter?"),
            p("it-sci-check", "We should check sources carefully", "Bisogna verificare le fonti", ["verificare", "fonti"],
              cue: "Credi a tutto online?", cueEnglish: "Do you believe everything online?"),
            p("it-sci-tool", "Science helps when we listen", "La scienza aiuta se ascoltiamo", ["scienza", "ascoltiamo"],
              cue: "La ricerca migliora la vita?", cueEnglish: "Does research improve life?")
          ],
          beats: [
            b("it-sci-q1", "Che hai letto sull'articolo di oggi?", "What did you read in today's article?", ["ricercatori", "prove", "dormire"], "I ricercatori hanno trovato prove chiare",
              context: "Morning paper on the café table.",
              nudge: "Say researchers found clear proof.",
              rephrase: "I ricercatori hanno trovato prove chiare."),
            b("it-sci-q2", "Come si protegge la salute ogni giorno?", "How do you protect health each day?", ["dormire", "salute"], "Dormire bene protegge la salute",
              context: "Giulia yawns after a late night.",
              nudge: "Mention sleeping well.",
              rephrase: "Dormire bene protegge la salute."),
            b("it-sci-q3", "Ci si può fidare di ogni notizia?", "Can we trust every news item?", ["verificare", "fonti", "scienza"], "Bisogna verificare le fonti",
              context: "She points at a rumor online.",
              nudge: "Say we must check sources.",
              rephrase: "No, bisogna verificare le fonti.")
          ]),

        t("it-change", "Daily life & change", "⏳", unit: .contemporary, stage: .culture, scene: "loc_overlook",
          situation: "Reflecting on how daily rhythm has changed",
          tensePlain: "Prima avevamo più calma. Oggi tutto corre. Le piccole abitudini contano.",
          phrases: [
            p("it-chg-slow", "Before smartphones life was calmer", "Prima degli smartphone la vita era più calma", ["vita", "calma"],
              cue: "Com'era la vita prima?", cueEnglish: "What was life like before?"),
            p("it-chg-fast", "Today everything changes quickly", "Oggi tutto cambia in fretta", ["cambia", "fretta"],
              cue: "Che cosa è cambiato?", cueEnglish: "What changed?"),
            p("it-chg-habit", "Daily habits shape the year", "Le abitudini quotidiane formano l'anno", ["abitudini", "anno"],
              cue: "Come mantieni il ritmo?", cueEnglish: "How do you keep your pace?"),
            p("it-chg-bal", "Balance asks for clear choices", "L'equilibrio chiede scelte chiare", ["equilibrio", "scelte"],
              cue: "Come trovi pace?", cueEnglish: "How do you find peace?")
          ],
          beats: [
            b("it-chg-q1", "Com'era la giornata dieci anni fa?", "What was the day like ten years ago?", ["vita", "calma"], "Prima degli smartphone la vita era più calma",
              context: "Warm streetlights blink on across the hills.",
              nudge: "Say life was calmer before.",
              rephrase: "Prima degli smartphone la vita era più calma."),
            b("it-chg-q2", "Perché sembra che tutto corra?", "Why does everything feel rushed?", ["cambia", "fretta"], "Oggi tutto cambia in fretta",
              context: "People hurry down the steps below.",
              nudge: "Say today everything changes fast.",
              rephrase: "Oggi tutto cambia in fretta."),
            b("it-chg-q3", "Come trovi equilibrio?", "How do you find balance?", ["equilibrio", "scelte", "abitudini"], "L'equilibrio chiede scelte chiare",
              context: "She leans on the stone rail.",
              nudge: "Say balance requires clear choices.",
              rephrase: "L'equilibrio chiede scelte chiare.")
          ]),

        // MARK: - Stage 5 · 401 Nuance & Argument
        t("it-planet", "City & planet", "🌍", unit: .global, stage: .debate, scene: "scene_road",
          situation: "Hypothetical policies for water, trains, and the future",
          tensePlain: "Se fossi sindaco, investirei nei treni. Dobbiamo proteggere l'acqua.",
          phrases: [
            p("it-pl-mayor", "If I were mayor, I'd fund trains", "Se fossi sindaco, investirei nei treni", ["fossi", "treni"],
              tip: "Imperfect subjunctive (fossi) + conditional (investirei).", cue: "Che faresti da sindaco?", cueEnglish: "What would you do as mayor?"),
            p("it-pl-water", "We must protect clean water", "Dobbiamo proteggere l'acqua pulita", ["acqua", "proteggere"],
              cue: "Qual è la priorità?", cueEnglish: "What is the priority?"),
            p("it-pl-city", "Recycling works when cities act", "Riciclare funziona se la città agisce", ["riciclare", "agisce"],
              cue: "Basta farlo a casa?", cueEnglish: "Is doing it at home enough?"),
            p("it-pl-kids", "Future generations count on us", "Le future generazioni contano su di noi", ["generazioni", "contano"],
              cue: "Perché agire subito?", cueEnglish: "Why act now?")
          ],
          beats: [
            b("it-pl-q1", "Se fossi sindaco, che cambieresti?", "If you were mayor, what would you change?", ["fossi", "treni", "acqua"], "Se fossi sindaco, investirei nei treni",
              context: "Walking past crowded buses by the harbor.",
              nudge: "Use Se fossi sindaco, investirei…",
              rephrase: "Se fossi sindaco, investirei nei treni."),
            b("it-pl-q2", "Che cosa va protetto prima di tutto?", "What needs protecting first of all?", ["acqua", "proteggere", "riciclare"], "Dobbiamo proteggere l'acqua pulita",
              context: "A dry summer hit the olive groves.",
              nudge: "Say we must protect clean water.",
              rephrase: "Dobbiamo proteggere l'acqua pulita."),
            b("it-pl-q3", "Perché farlo già quest'anno?", "Why do it already this year?", ["generazioni", "contano", "agisce"], "Le future generazioni contano su di noi",
              context: "Kids play along the stone wall.",
              nudge: "Say future generations count on us.",
              rephrase: "Le future generazioni contano su di noi.")
          ]),

        t("it-argue", "Making your case", "⚖️", unit: .global, stage: .debate, scene: "loc_harbor",
          situation: "Structuring a balanced opinion with clear connectors",
          tensePlain: "Prima di tutto… Da un lato… dall'altro… Per esempio… In conclusione…",
          phrases: [
            p("it-arg-first", "First of all, costs matter", "Prima di tutto, i costi contano", ["prima", "costi"],
              cue: "Come inizi la tua idea?", cueEnglish: "How do you start your point?"),
            p("it-arg-sides", "On one hand yes, on the other no", "Da un lato sì, dall'altro no", ["lato", "altro"],
              cue: "Ci sono due lati?", cueEnglish: "Are there two sides?"),
            p("it-arg-ex", "For example, look at public transit", "Per esempio, guarda i trasporti pubblici", ["esempio", "trasporti"],
              cue: "Hai un esempio?", cueEnglish: "Do you have an example?"),
            p("it-arg-end", "In conclusion, balance wins", "In conclusione, vince l'equilibrio", ["conclusione", "equilibrio"],
              cue: "Qual è la conclusione?", cueEnglish: "What is your conclusion?")
          ],
          beats: [
            b("it-arg-q1", "Come apri il tuo discorso?", "How do you open your argument?", ["prima", "costi", "lato"], "Prima di tutto, i costi contano",
              context: "A lively table debate at harbor dinner.",
              nudge: "Open with Prima di tutto…",
              rephrase: "Prima di tutto, i costi contano."),
            b("it-arg-q2", "Puoi fare un esempio concreto?", "Can you give a concrete example?", ["esempio", "trasporti", "lato", "altro"], "Per esempio, guarda i trasporti pubblici",
              context: "Giulia asks you to back it up.",
              nudge: "Use Per esempio… or weigh both sides.",
              rephrase: "Per esempio, guarda i trasporti pubblici."),
            b("it-arg-q3", "E qual è la tua conclusione?", "And what is your conclusion?", ["conclusione", "equilibrio"], "In conclusione, vince l'equilibrio",
              context: "Glasses clink as everyone listens.",
              nudge: "Close with In conclusione…",
              rephrase: "In conclusione, vince l'equilibrio.")
          ])
    ]

    // MARK: - Italian Rules & Time Machine

    private static let speakerAdjectives: [String: String] = [
        "stanco": "stanca",
        "nervoso": "nervosa",
        "legato": "legata",
        "fiero": "fiera",
        "piccolo": "piccola",
        "pronto": "pronta",
        "andato": "andata"
    ]

    static let rules = LanguageRules(
        optionalWords: ["io", "tu", "lui", "lei", "noi", "voi", "loro", "si", "no", "molto", "qui", "oggi", "anche", "gia"],
        polarityWords: ["non", "mai", "nessuno", "niente", "nulla"],
        articleGroups: [["il", "lo", "la", "l", "i", "gli", "le"], ["un", "uno", "una"]],
        speakerAdjectives: speakerAdjectives,
        notGender: ["sono", "molto", "tempo", "freddo", "caldo", "lavoro", "studio", "tutto", "troppo", "subito", "presto", "solo", "giorno", "anno", "posto", "fatto", "vero", "certo"],
        polite: .init(
            hello: ["ciao", "buongiorno", "buonasera", "salve"],
            please: ["per favore", "per piacere", "scusi", "scusa", "mi scusi"],
            thanks: ["grazie", "mille grazie"],
            goodbye: ["arrivederci", "a presto", "ci vediamo", "buona giornata"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "Ieri ___ lavorato tutto il giorno.", cue: "Yesterday (finished past)", options: ["ho", "sono", "avro", "avevo"], answer: "ho", tense: "passato prossimo"),
            TenseItem(id: 2, sentence: "Adesso ___ un caffè al bar.", cue: "Right now", options: ["prendo", "presi", "prendero", "prendevo"], answer: "prendo", tense: "present"),
            TenseItem(id: 3, sentence: "Domani ___ a Roma in treno.", cue: "Tomorrow", options: ["andro", "sono andato", "andavo", "vado"], answer: "andro", tense: "future"),
            TenseItem(id: 4, sentence: "Da piccolo ___ sempre fuori.", cue: "When I was young (habit)", options: ["giocavo", "gioco", "giochero", "ho giocato"], answer: "giocavo", tense: "imperfetto"),
            TenseItem(id: 5, sentence: "Ieri sera ___ al parco con Giulia.", cue: "Motion verb in past", options: ["sono andato", "ho andato", "andro", "andavo"], answer: "sono andato", tense: "passato prossimo with essere"),
            TenseItem(id: 6, sentence: "Se ___ tempo, leggerei di più.", cue: "Hypothetical if-clause", options: ["avessi", "ho", "avro", "ebbi"], answer: "avessi", tense: "congiuntivo imperfetto"),
            TenseItem(id: 7, sentence: "Se fossi sindaco, ___ nei treni.", cue: "Conditional result", options: ["investirei", "investo", "ho investito", "investivo"], answer: "investirei", tense: "condizionale"),
            TenseItem(id: 8, sentence: "Ogni mattina ___ presto.", cue: "Every morning", options: ["mi alzo", "mi alzai", "mi alzavo", "mi alzero"], answer: "mi alzo", tense: "present"),
            TenseItem(id: 9, sentence: "Mia nonna ___ sempre la pasta.", cue: "Repeated habit in the past", options: ["cucinava", "cucina", "cucinera", "ha cucinato"], answer: "cucinava", tense: "imperfetto"),
            TenseItem(id: 10, sentence: "L'anno prossimo ___ una nuova lingua.", cue: "Next year", options: ["imparero", "imparavo", "ho imparato", "imparo"], answer: "imparero", tense: "future")
        ],
        isGenderSwap: { a, b in
            let pairs = [("o", "a"), ("a", "o"), ("i", "e"), ("e", "i")]
            for (l, r) in pairs {
                guard a.hasSuffix(l), b.hasSuffix(r) else { continue }
                let sa = String(a.dropLast(l.count))
                let sb = String(b.dropLast(r.count))
                if sa == sb, sa.count >= 4 { return true }
            }
            return false
        },
        wordSuffixAccepts: { word, token in
            // Handle apostrophe elisions joined by SpeechGrade.normalize (e.g., "l'autobus" -> "lautobus", "dall'altro" -> "dallaltro")
            let elisions = ["dall", "dell", "nell", "sull", "quest", "quell", "all", "un", "l", "d"]
            if elisions.contains(where: { word == $0 + token }) { return true }
            guard token.count >= 4, word.hasPrefix(token) else { return false }
            let rest = String(word.dropFirst(token.count))
            return ["o", "a", "i", "e"].contains(rest)
        },
        speakerRewrite: { text, feminine in
            guard feminine else { return text }
            var out = text
            for (masc, fem) in speakerAdjectives {
                guard let regex = try? NSRegularExpression(pattern: "\\b\(NSRegularExpression.escapedPattern(for: masc))\\b", options: .caseInsensitive) else { continue }
                let ns = out as NSString
                let matches = regex.matches(in: out, range: NSRange(location: 0, length: ns.length))
                for m in matches.reversed() {
                    let word = ns.substring(with: m.range)
                    let rep = word.first?.isUppercase == true ? fem.prefix(1).uppercased() + fem.dropFirst() : fem
                    out = (out as NSString).replacingCharacters(in: m.range, with: rep)
                }
            }
            return out
        }
    )
}
