import Foundation

/// German curriculum: 22 scenes across 5 college stages (101–401) and all 7 AP thematic units.
/// Guide: Anna. Keeps legacy IDs (`de-you`, `de-feel`, `de-weather`, `de-work`) intact.
enum GermanPath {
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
        t("de-you", "Introducing yourself", "👋", unit: .foundation, stage: .survive, scene: "scene_cafe",
          situation: "Anna asks who you are at the corner bakery",
          tensePlain: "Hallo. Ich heiße… Ich bin zwanzig Jahre alt. Ich komme aus… Freut mich.",
          phrases: [
            p("de-you-hello", "Hello", "Hallo", ["hallo"],
              tip: "The everyday hello. Open with it, then say your name.", cue: "Hallo!", cueEnglish: "Hello!"),
            p("de-you-name", "My name is…", "Ich heiße…", ["heisse"],
              tip: "Say Ich heiße then your name.", cue: "Wie heißt du?", cueEnglish: "What's your name?",
              nudge: "Start with Ich heiße…", example: "Ich heiße Alex"),
            p("de-you-age", "I'm twenty years old", "Ich bin zwanzig Jahre alt", ["bin", "jahre"],
              tip: "Like English: I am + number + years old. Swap zwanzig for your age.", cue: "Wie alt bist du?", cueEnglish: "How old are you?",
              nudge: "Use Ich bin + number + Jahre alt.",
              gloss: "Ich bin = I am · zwanzig = 20 · Jahre = years · alt = old"),
            p("de-you-from", "I'm from…", "Ich komme aus…", ["komme"],
              tip: "Cities and most countries need no article: aus Boston, aus Deutschland. A few take one: aus den USA, aus der Schweiz.",
              cue: "Woher kommst du?", cueEnglish: "Where are you from?",
              nudge: "Kommen aus = to come from."),
            p("de-you-meet", "Nice to meet you", "Freut mich", ["freut", "mich"],
              cue: "Ich heiße Anna.", cueEnglish: "She told you her name.",
              nudge: "Two short words: Freut…")
          ],
          beats: [
            PathBeat(id: "de-you-q0", ask: "Hallo!", askEnglish: "Hello!", accept: ["hallo"], coach: "Hallo",
                     storyContext: "Anna greets you at the bakery counter.", confirmsBack: true),
            b("de-you-q1", "Wie heißt du?", "What's your name?", ["heisse"], "Ich heiße…",
              context: "Anna pours two coffees and asks your name.",
              nudge: "Tell Anna your name in German.",
              rephrase: "Use the verb heißen in the ich form.",
              example: "Ich heiße Sam"),
            b("de-you-q2", "Wie alt bist du?", "How old are you?", ["jahre"], "Ich bin zwanzig Jahre alt",
              context: "She guesses you just finished school.",
              nudge: "Say your age with Jahre alt.",
              rephrase: "Ich bin [age] Jahre alt.",
              example: "Ich bin fünfundzwanzig Jahre alt"),
            b("de-you-q3", "Woher kommst du?", "Where are you from?", ["komme"], "Ich komme aus…",
              context: "She notices your accent.",
              nudge: "Tell her where you come from.",
              rephrase: "Ich komme aus…",
              example: "Ich komme aus Kanada")
          ]),

        t("de-feel", "How are you", "💬", unit: .foundation, stage: .survive, scene: "scene_terrace",
          situation: "Anna checks in on your first morning here",
          tensePlain: "Mir geht's gut. Ich bin müde. Ich bin nervös. Und du?",
          phrases: [
            p("de-feel-ok", "I'm well", "Mir geht's gut", ["geht", "gut"],
              cue: "Wie geht's dir?", cueEnglish: "How are you?",
              nudge: "Literally: to me it goes well."),
            p("de-feel-tired", "I'm tired", "Ich bin müde", ["bin", "mude"],
              cue: "Bist du müde?", cueEnglish: "Are you tired?",
              nudge: "Ich bin + tired."),
            p("de-feel-nervous", "I'm nervous", "Ich bin nervös", ["bin", "nervos"],
              cue: "Bist du nervös?", cueEnglish: "Are you nervous?",
              nudge: "Similar to English: nervös."),
            p("de-feel-you", "And you?", "Und du?", ["und", "du"],
              cue: "Mir geht's gut.", cueEnglish: "She said she's well.",
              nudge: "Two tiny words to bounce it back.")
          ],
          beats: [
            b("de-feel-q1", "Wie geht's dir?", "How are you?", ["gut", "mude", "nervos"], "Mir geht's gut",
              context: "Anna pulls up a chair on the terrace.",
              nudge: "Tell her honestly how you feel.",
              rephrase: "Say Mir geht's gut or Ich bin müde."),
            b("de-feel-q2", "Bist du müde?", "Are you tired?", ["mude", "gut"], "Ich bin müde",
              context: "Your train arrived late last night.",
              nudge: "Answer with müde or gut.",
              rephrase: "Say Ja, ich bin müde or Nein, mir geht's gut."),
            b("de-feel-q3", "Und du, bist du nervös?", "And you, are you nervous?", ["nervos", "gut"], "Ich bin nervös",
              context: "First day in a new town.",
              nudge: "Say whether you're nervous or doing fine.",
              rephrase: "Ich bin nervös or Mir geht's gut.")
          ]),

        t("de-weather", "Weather", "🌤", unit: .foundation, stage: .survive, scene: "scene_plaza",
          situation: "Anna looks at the sky over the town square",
          tensePlain: "Es ist sonnig. Es ist kalt. Es ist warm. Es regnet.",
          phrases: [
            p("de-wx-sun", "It's sunny", "Es ist sonnig", ["sonnig"],
              cue: "Wie ist das Wetter?", cueEnglish: "How's the weather?"),
            p("de-wx-cold", "It's cold", "Es ist kalt", ["kalt"],
              cue: "Ist es kalt?", cueEnglish: "Is it cold?"),
            p("de-wx-warm", "It's warm", "Es ist warm", ["warm"],
              cue: "Ist es warm?", cueEnglish: "Is it warm?"),
            p("de-wx-rain", "It's raining", "Es regnet", ["regnet"],
              cue: "Regnet es?", cueEnglish: "Is it raining?")
          ],
          beats: [
            b("de-wx-q1", "Wie ist das Wetter?", "How's the weather?", ["sonnig", "kalt", "warm", "regnet"], "Es ist sonnig",
              context: "You step outside together.",
              nudge: "Describe today's sky.",
              rephrase: "Start with Es ist… or Es regnet."),
            b("de-wx-q2", "Ist es kalt oder warm?", "Is it cold or warm?", ["kalt", "warm"], "Es ist kalt",
              context: "Anna reaches for her scarf.",
              nudge: "Pick cold or warm.",
              rephrase: "Es ist kalt or Es ist warm."),
            b("de-wx-q3", "Regnet es?", "Is it raining?", ["regnet", "sonnig"], "Ja, es regnet",
              context: "Dark clouds roll over the roofs.",
              nudge: "Say if it's raining or sunny.",
              rephrase: "Ja, es regnet or Nein, es ist sonnig.")
          ]),

        t("de-way", "Directions", "🧭", unit: .foundation, stage: .survive, scene: "scene_road",
          situation: "Finding the train station before dusk",
          tensePlain: "Wo ist der Bahnhof? Immer geradeaus. Nach rechts. Ich nehme den Bus.",
          phrases: [
            p("de-way-where", "Where is the station?", "Wo ist der Bahnhof?", ["wo", "bahnhof"],
              tip: "Der Bahnhof is masculine.", cue: "Was suchst du?", cueEnglish: "What are you looking for?"),
            p("de-way-straight", "Go straight ahead", "Gehen Sie geradeaus", ["geradeaus"],
              cue: "Wie komme ich dorthin?", cueEnglish: "How do I get there?"),
            p("de-way-right", "On the right", "Auf der rechten Seite", ["rechten"],
              cue: "Links oder rechts?", cueEnglish: "Left or right?"),
            p("de-way-bus", "I take the bus", "Ich nehme den Bus", ["nehme", "bus"],
              cue: "Wie fährst du?", cueEnglish: "How are you traveling?")
          ],
          beats: [
            b("de-way-q1", "Was suchst du hier?", "What are you looking for here?", ["bahnhof"], "Wo ist der Bahnhof?",
              context: "You hold your bag at a crossroads.",
              nudge: "Ask where the station is.",
              rephrase: "Wo ist der…?"),
            b("de-way-q2", "Links oder rechts?", "Left or right?", ["rechten", "geradeaus"], "Auf der rechten Seite",
              context: "Anna checks your sense of direction.",
              nudge: "Say straight ahead or on the right.",
              rephrase: "Auf der rechten Seite or Geradeaus."),
            b("de-way-q3", "Fährst du mit dem Bus?", "Are you taking the bus?", ["nehme", "bus"], "Ich nehme den Bus",
              context: "Rain starts on the avenue.",
              nudge: "Say you take the bus.",
              rephrase: "Ich nehme den Bus.")
          ]),

        // MARK: - Stage 2 · 102 Daily life
        t("de-home", "Home & shelter", "🏠", unit: .foundation, stage: .dailyLife, scene: "home_room",
          situation: "Settling into a rented room above the bakery",
          tensePlain: "Das ist mein Zimmer. Ich brauche ein Bett. Das Fenster ist offen. Ich fühle mich wohl.",
          phrases: [
            p("de-home-room", "This is my room", "Das ist mein Zimmer", ["mein", "zimmer"],
              cue: "Wo wohnst du?", cueEnglish: "Where are you staying?"),
            p("de-home-need", "I need a quiet place", "Ich brauche einen ruhigen Ort", ["brauche", "ort"],
              cue: "Was brauchst du jetzt?", cueEnglish: "What do you need right now?"),
            p("de-home-window", "The window is open", "Das Fenster ist offen", ["fenster", "offen"],
              cue: "Ist es warm hier drinnen?", cueEnglish: "Is it warm in here?"),
            p("de-home-peace", "I feel at home", "Ich fühle mich wohl", ["fuhle", "wohl"],
              cue: "Wie fühlst du dich hier?", cueEnglish: "How do you feel here?")
          ],
          beats: [
            b("de-home-q1", "Wie ist deine neue Wohnung?", "How is your new place?", ["zimmer", "wohl"], "Das ist mein Zimmer",
              context: "Anna climbs the stairs to visit your room.",
              nudge: "Show her your room or say how you feel.",
              rephrase: "Das ist mein Zimmer or Ich fühle mich wohl."),
            b("de-home-q2", "Was brauchst du noch?", "What do you still need?", ["brauche"], "Ich brauche einen ruhigen Ort",
              context: "Boxes sit by the door.",
              nudge: "Use Ich brauche…",
              rephrase: "Ich brauche einen ruhigen Ort."),
            b("de-home-q3", "Fühlst du dich hier wohl?", "Do you feel comfortable here?", ["wohl", "fenster"], "Ich fühle mich wohl",
              context: "Sunlight hits the wooden floor.",
              nudge: "Say you feel at home.",
              rephrase: "Ja, ich fühle mich wohl.")
          ]),

        t("de-work", "Work and study", "💼", unit: .foundation, stage: .dailyLife, scene: "scene_cafe",
          situation: "Anna asks how you spend your weekdays",
          tensePlain: "Ich arbeite. Ich studiere. Ich arbeite und studiere. Was machst du?",
          phrases: [
            p("de-work-work", "I work", "Ich arbeite", ["arbeite"],
              cue: "Was machst du?", cueEnglish: "What are you doing?"),
            p("de-work-study", "I study", "Ich studiere", ["studiere"],
              cue: "Studierst du?", cueEnglish: "Do you study?"),
            p("de-work-both", "I work and I study", "Ich arbeite und studiere", ["arbeite", "studiere"],
              cue: "Arbeitest du oder studierst du?", cueEnglish: "Do you work or study?"),
            p("de-work-what", "What do you do?", "Was machst du?", ["machst"],
              cueEnglish: "Ask what they do.")
          ],
          beats: [
            b("de-work-q1", "Was machst du?", "What do you do?", ["arbeite", "studiere"], "Ich arbeite",
              context: "Anna packs her laptop across the table.",
              nudge: "Tell her if you work or study.",
              rephrase: "Ich arbeite or Ich studiere."),
            b("de-work-q2", "Arbeitest du oder studierst du?", "Do you work or study?", ["arbeite", "studiere"], "Ich arbeite und studiere",
              context: "Your calendar looks full.",
              nudge: "Mention both or one.",
              rephrase: "Ich arbeite und studiere."),
            b("de-work-q3", "Und fragst du mich nie?", "And don't you ever ask me?", ["machst"], "Was machst du?",
              context: "She laughs and leans in.",
              nudge: "Ask her what she does.",
              rephrase: "Was machst du?")
          ]),

        t("de-past", "Yesterday", "📖", unit: .foundation, stage: .dailyLife, scene: "scene_terrace",
          situation: "Catching Anna up on what happened yesterday",
          tensePlain: "Gestern habe ich gearbeitet. Ich war müde. Das Wetter war schön. Es war ein guter Tag.",
          phrases: [
            p("de-past-work", "Yesterday I worked", "Gestern habe ich gearbeitet", ["gestern", "gearbeitet"],
              tip: "German puts the past participle at the end.", cue: "Was hast du gestern gemacht?", cueEnglish: "What did you do yesterday?"),
            p("de-past-tired", "I was very tired", "Ich war sehr müde", ["war", "mude"],
              cue: "Wie warst du am Abend?", cueEnglish: "How were you in the evening?"),
            p("de-past-walk", "I went to the park", "Ich bin in den Park gegangen", ["park", "gegangen"],
              cue: "Wohin bist du gegangen?", cueEnglish: "Where did you go?"),
            p("de-past-good", "It was a good day", "Es war ein guter Tag", ["war", "tag"],
              cue: "War der Tag gut?", cueEnglish: "Was the day good?")
          ],
          beats: [
            b("de-past-q1", "Was hast du gestern gemacht?", "What did you do yesterday?", ["gearbeitet", "gegangen"], "Gestern habe ich gearbeitet",
              context: "Morning check-in over rolls and jam.",
              nudge: "Say what you did yesterday.",
              rephrase: "Gestern habe ich gearbeitet or Ich bin in den Park gegangen."),
            b("de-past-q2", "Warst du abends müde?", "Were you tired in the evening?", ["war", "mude"], "Ich war sehr müde",
              context: "It looked like a long shift.",
              nudge: "Use Ich war…",
              rephrase: "Ja, ich war sehr müde."),
            b("de-past-q3", "War es insgesamt ein guter Tag?", "Was it a good day overall?", ["tag", "war"], "Es war ein guter Tag",
              context: "She smiles waiting for the verdict.",
              nudge: "Say it was a good day.",
              rephrase: "Ja, es war ein guter Tag.")
          ]),

        t("de-family", "Family", "🏡", unit: .families, stage: .dailyLife, scene: "scene_cabin",
          situation: "Showing Anna photos of the people back home",
          tensePlain: "Ich habe zwei Geschwister. Meine Eltern wohnen weit weg. Ich vermisse sie.",
          phrases: [
            p("de-fam-sib", "I have two siblings", "Ich habe zwei Geschwister", ["habe", "geschwister"],
              cue: "Hast du Geschwister?", cueEnglish: "Do you have siblings?"),
            p("de-fam-parents", "My parents live far away", "Meine Eltern wohnen weit weg", ["eltern", "wohnen"],
              cue: "Wo wohnen deine Eltern?", cueEnglish: "Where do your parents live?"),
            p("de-fam-mom", "I call my mom often", "Ich rufe meine Mutter oft an", ["mutter", "rufe"],
              cue: "Rufst du deine Mutter oft an?", cueEnglish: "Do you call your mom often?"),
            p("de-fam-miss", "I miss my family", "Ich vermisse meine Familie", ["vermisse", "familie"],
              cue: "Vermisst du sie?", cueEnglish: "Do you miss them?")
          ],
          beats: [
            b("de-fam-q1", "Hast du Geschwister?", "Do you have siblings?", ["geschwister"], "Ich habe zwei Geschwister",
              context: "You scroll through family photos.",
              nudge: "Talk about brothers or sisters.",
              rephrase: "Ich habe zwei Geschwister."),
            b("de-fam-q2", "Wo wohnen deine Eltern?", "Where do your parents live?", ["eltern", "wohnen"], "Meine Eltern wohnen weit weg",
              context: "Anna looks at the backyard in the photo.",
              nudge: "Say where your parents live.",
              rephrase: "Meine Eltern wohnen weit weg."),
            b("de-fam-q3", "Vermisst du deine Familie?", "Do you miss your family?", ["vermisse", "mutter", "familie"], "Ich vermisse meine Familie",
              context: "The room gets quiet for a moment.",
              nudge: "Share if you miss them or call your mom.",
              rephrase: "Ich vermisse meine Familie.")
          ]),

        t("de-friends", "Friends and plans", "🎉", unit: .contemporary, stage: .dailyLife, scene: "scene_plaza",
          situation: "Making weekend plans with Anna and her friends",
          tensePlain: "Am Wochenende gehe ich aus. Ich habe gute Freunde. Willst du mitkommen?",
          phrases: [
            p("de-fr-friends", "I have good friends here", "Ich habe hier gute Freunde", ["gute", "freunde"],
              cue: "Hast du hier Freunde?", cueEnglish: "Do you have friends here?"),
            p("de-fr-read", "I like to read and cook", "Ich lese und koche gern", ["lese", "koche"],
              cue: "Was machst du gern?", cueEnglish: "What do you like to do?"),
            p("de-fr-weekend", "On weekends I rest", "Am Wochenende ruhe ich mich aus", ["wochenende", "ruhe"],
              cue: "Was machst du am Wochenende?", cueEnglish: "What do you do on weekends?"),
            p("de-fr-tonight", "We're going out tonight", "Heute Abend gehen wir aus", ["abend", "gehen"],
              cue: "Wann treffen wir uns?", cueEnglish: "When do we meet?")
          ],
          beats: [
            b("de-fr-q1", "Hast du hier schon Freunde?", "Do you have friends here yet?", ["freunde"], "Ich habe hier gute Freunde",
              context: "Friday afternoon outside the bakery.",
              nudge: "Mention your friends here.",
              rephrase: "Ich habe hier gute Freunde."),
            b("de-fr-q2", "Was machst du am Wochenende gern?", "What do you like doing on weekends?", ["lese", "koche", "wochenende", "ruhe"], "Am Wochenende ruhe ich mich aus",
              context: "Anna checks if you're free.",
              nudge: "Say you read, cook, or rest.",
              rephrase: "Ich lese und koche gern."),
            b("de-fr-q3", "Wollen wir heute Abend ausgehen?", "Should we go out tonight?", ["abend", "gehen"], "Heute Abend gehen wir aus",
              context: "Music drifts from the street.",
              nudge: "Confirm plans for tonight.",
              rephrase: "Ja, heute Abend gehen wir aus.")
          ]),

        // MARK: - Stage 3 · 201 Community & Identity
        t("de-city", "Town or city", "🏙️", unit: .families, stage: .community, scene: "scene_plaza",
          situation: "Comparing your hometown with Anna's neighborhood",
          tensePlain: "Die Stadt ist laut. Mein Dorf ist ruhig. Hier kennt jeder jeden.",
          phrases: [
            p("de-city-big", "Big cities move fast", "Große Städte sind schnell", ["stadte", "schnell"],
              cue: "Wie findest du die Großstadt?", cueEnglish: "What do you think of big cities?"),
            p("de-city-quiet", "My hometown is quiet", "Meine Heimatstadt ist ruhig", ["heimatstadt", "ruhig"],
              cue: "Wie ist deine Stadt?", cueEnglish: "What's your town like?"),
            p("de-city-know", "Here everyone knows everyone", "Hier kennt jeder jeden", ["kennt", "jeder"],
              cue: "Kennen sich die Nachbarn?", cueEnglish: "Do neighbors know each other?"),
            p("de-city-transit", "The tram is always on time", "Die Straßenbahn ist pünktlich", ["strassenbahn", "punktlich"],
              cue: "Wie ist der Verkehr?", cueEnglish: "How's the transit?")
          ],
          beats: [
            b("de-city-q1", "Wie findest du das Leben hier?", "What do you think of life here?", ["ruhig", "kennt", "punktlich", "stadte"], "Meine Heimatstadt ist ruhig",
              context: "Waiting at the tram stop together.",
              nudge: "Compare the quiet town and big cities.",
              rephrase: "Hier kennt jeder jeden or Meine Heimatstadt ist ruhig."),
            b("de-city-q2", "Kennen sich die Leute in deiner Straße?", "Do people on your street know each other?", ["kennt", "jeder"], "Hier kennt jeder jeden",
              context: "Three neighbors wave as they pass.",
              nudge: "Say everyone knows everyone.",
              rephrase: "Ja, hier kennt jeder jeden."),
            b("de-city-q3", "Kommt die Straßenbahn bald?", "Is the tram coming soon?", ["strassenbahn", "punktlich"], "Die Straßenbahn ist pünktlich",
              context: "You glance down the tracks.",
              nudge: "Say it's on time.",
              rephrase: "Ja, die Straßenbahn ist pünktlich.")
          ]),

        t("de-childhood", "Growing up", "🧸", unit: .families, stage: .community, scene: "scene_cabin",
          situation: "Sharing memories from when you were small",
          tensePlain: "Als ich klein war, spielte ich draußen. Meine Oma kochte immer.",
          phrases: [
            p("de-ch-young", "When I was small I played outside", "Als ich klein war, spielte ich draußen", ["klein", "draussen"],
              tip: "Als = when (single period in the past).", cue: "Was hast du als Kind gemacht?", cueEnglish: "What did you do as a kid?"),
            p("de-ch-grandma", "My grandma always cooked soup", "Meine Oma kochte immer Suppe", ["oma", "suppe"],
              cue: "Wer hat gekocht?", cueEnglish: "Who cooked?"),
            p("de-ch-bike", "Every summer we rode bikes", "Jeden Sommer fuhren wir Rad", ["sommer", "rad"],
              cue: "Was habt ihr im Sommer gemacht?", cueEnglish: "What did you do in summer?"),
            p("de-ch-happy", "We were happy with little", "Wir waren mit wenig glücklich", ["waren", "glucklich"],
              cue: "Wie war deine Kindheit?", cueEnglish: "How was your childhood?")
          ],
          beats: [
            b("de-ch-q1", "Was hast du als Kind gern gemacht?", "What did you like doing as a child?", ["klein", "draussen", "rad"], "Als ich klein war, spielte ich draußen",
              context: "Rain taps the window while tea steeps.",
              nudge: "Talk about playing outside or riding bikes.",
              rephrase: "Als ich klein war, spielte ich draußen."),
            b("de-ch-q2", "Wer hat sonntags gekocht?", "Who cooked on Sundays?", ["oma", "suppe"], "Meine Oma kochte immer Suppe",
              context: "The smell of fresh bread fills the kitchen.",
              nudge: "Mention your grandma cooking.",
              rephrase: "Meine Oma kochte immer Suppe."),
            b("de-ch-q3", "Warst du damals glücklich?", "Were you happy back then?", ["glucklich", "waren"], "Wir waren mit wenig glücklich",
              context: "Anna smiles warmly.",
              nudge: "Say you were happy.",
              rephrase: "Ja, wir waren mit wenig glücklich.")
          ]),

        t("de-community", "Helping out", "🤝", unit: .families, stage: .community, scene: "scene_stall",
          situation: "Volunteering at the neighborhood Saturday market",
          tensePlain: "Ich helfe den Nachbarn. Wir räumen den Park auf. Zusammen schaffen wir das.",
          phrases: [
            p("de-com-help", "I help in the neighborhood", "Ich helfe in der Nachbarschaft", ["helfe", "nachbarschaft"],
              cue: "Wo engagierst du dich?", cueEnglish: "Where do you pitch in?"),
            p("de-com-clean", "We clean the park together", "Wir räumen zusammen den Park auf", ["park", "zusammen"],
              cue: "Was macht ihr am Samstag?", cueEnglish: "What do you do Saturday?"),
            p("de-com-teach", "I read to the kids", "Ich lese den Kindern vor", ["lese", "kindern"],
              cue: "Wie hilfst du in der Schule?", cueEnglish: "How do you help at school?"),
            p("de-com-strong", "Together we can do more", "Zusammen schaffen wir mehr", ["zusammen", "schaffen"],
              cue: "Warum macht ihr das?", cueEnglish: "Why do you do it?")
          ],
          beats: [
            b("de-com-q1", "Wie hilfst du hier am Samstag?", "How do you help here on Saturday?", ["helfe", "park", "kindern"], "Ich helfe in der Nachbarschaft",
              context: "Tables and crates line the square.",
              nudge: "Say how you volunteer or clean the park.",
              rephrase: "Ich helfe in der Nachbarschaft."),
            b("de-com-q2", "Hilfst du den Kindern beim Lesen?", "Do you help the kids read?", ["lese", "kindern"], "Ich lese den Kindern vor",
              context: "Kids run past the book table.",
              nudge: "Mention reading to the kids.",
              rephrase: "Ja, ich lese den Kindern vor."),
            b("de-com-q3", "Schaffen wir das bis Mittag?", "Will we finish by noon?", ["zusammen", "schaffen"], "Zusammen schaffen wir mehr",
              context: "Half the crates still need unpacking.",
              nudge: "Encourage the team: together we can.",
              rephrase: "Zusammen schaffen wir mehr.")
          ]),

        t("de-roots", "Where you're from", "🕊️", unit: .identities, stage: .community, scene: "loc_church",
          situation: "Talking about heritage, home languages, and identity",
          tensePlain: "Zu Hause sprechen wir zwei Sprachen. Ich bin stolz auf meine Wurzeln.",
          phrases: [
            p("de-roots-lang", "At home we speak two languages", "Zu Hause sprechen wir zwei Sprachen", ["hause", "sprachen"],
              cue: "Welche Sprache sprecht ihr zu Hause?", cueEnglish: "What language do you speak at home?"),
            p("de-roots-proud", "I'm proud of my roots", "Ich bin stolz auf meine Wurzeln", ["stolz", "wurzeln"],
              cue: "Was bedeutet deine Herkunft für dich?", cueEnglish: "What does your background mean to you?"),
            p("de-roots-mix", "My identity has two sides", "Meine Identität hat zwei Seiten", ["identitat", "seiten"],
              cue: "Fühlst du dich zwischen zwei Kulturen?", cueEnglish: "Do you feel between cultures?"),
            p("de-roots-learn", "Learning this connects us", "Diese Sprache verbindet uns", ["sprache", "verbindet"],
              cue: "Warum lernst du Deutsch?", cueEnglish: "Why learn German?")
          ],
          beats: [
            b("de-roots-q1", "Welche Sprachen sprecht ihr zu Hause?", "What languages do you speak at home?", ["hause", "sprachen"], "Zu Hause sprechen wir zwei Sprachen",
              context: "Evening bells echo across the square.",
              nudge: "Say you speak two languages at home.",
              rephrase: "Zu Hause sprechen wir zwei Sprachen."),
            b("de-roots-q2", "Wie fühlst du dich zwischen den Kulturen?", "How do you feel between cultures?", ["stolz", "wurzeln", "seiten"], "Ich bin stolz auf meine Wurzeln",
              context: "Anna listens closely.",
              nudge: "Say you're proud of your roots or have two sides.",
              rephrase: "Ich bin stolz auf meine Wurzeln."),
            b("de-roots-q3", "Warum lernst du weiter Deutsch?", "Why keep learning German?", ["verbindet", "sprache"], "Diese Sprache verbindet uns",
              context: "Your notebook sits between you.",
              nudge: "Say the language connects people.",
              rephrase: "Diese Sprache verbindet uns.")
          ]),

        t("de-holidays", "Holidays & customs", "🏮", unit: .identities, stage: .community, scene: "scene_sunset",
          situation: "Trading favorite family traditions and celebrations",
          tensePlain: "Im Winter feiern wir zusammen. Wir kochen ein besonderes Essen.",
          phrases: [
            p("de-hol-gather", "My whole family gathers", "Die ganze Familie kommt zusammen", ["familie", "zusammen"],
              cue: "Wie feiert ihr Feste?", cueEnglish: "How do you celebrate holidays?"),
            p("de-hol-food", "We cook a special meal", "Wir kochen ein besonderes Essen", ["kochen", "essen"],
              cue: "Was gibt es zu essen?", cueEnglish: "What is there to eat?"),
            p("de-hol-trad", "We keep traditions alive", "Wir halten Traditionen lebendig", ["traditionen", "lebendig"],
              cue: "Sind Bräuche wichtig?", cueEnglish: "Are customs important?"),
            p("de-hol-stories", "Older relatives tell stories", "Die Älteren erzählen Geschichten", ["erzahlen", "geschichten"],
              cue: "Was macht ihr nach dem Essen?", cueEnglish: "What do you do after dinner?")
          ],
          beats: [
            b("de-hol-q1", "Wie feiert deine Familie große Feste?", "How does your family celebrate big holidays?", ["familie", "zusammen", "essen"], "Die ganze Familie kommt zusammen",
              context: "Lanterns glow along the promenade.",
              nudge: "Mention family gathering or cooking.",
              rephrase: "Die ganze Familie kommt zusammen."),
            b("de-hol-q2", "Was kocht ihr an diesen Tagen?", "What do you cook on those days?", ["kochen", "essen"], "Wir kochen ein besonderes Essen",
              context: "Anna loves hearing family recipes.",
              nudge: "Mention cooking a special meal.",
              rephrase: "Wir kochen ein besonderes Essen."),
            b("de-hol-q3", "Warum pflegt ihr diese Bräuche?", "Why keep those customs?", ["traditionen", "lebendig", "geschichten"], "Wir halten Traditionen lebendig",
              context: "A warm breeze blows off the water.",
              nudge: "Say you keep traditions alive.",
              rephrase: "Wir halten Traditionen lebendig.")
          ]),

        t("de-register", "Polite vs casual", "🎩", unit: .identities, stage: .community, scene: "scene_cafe",
          situation: "Switching naturally between Sie (formal) and du (casual)",
          tensePlain: "Können Sie mir bitte helfen? Sag mir einfach du. Entschuldigung, haben Sie Zeit?",
          phrases: [
            p("de-reg-sie", "Could you help me, please?", "Könnten Sie mir bitte helfen?", ["konnten", "helfen"],
              tip: "Use Sie + verb ending in -en with strangers or elders.", cue: "Wie fragst du eine fremde Person?", cueEnglish: "How do you ask a stranger?"),
            p("de-reg-sorry", "Excuse me, do you have a moment?", "Entschuldigung, haben Sie kurz Zeit?", ["entschuldigung", "zeit"],
              cue: "Wie sprichst du eine Lehrerin an?", cueEnglish: "How do you address a teacher?"),
            p("de-reg-du", "We can say du to each other", "Wir können uns duzen", ["duzen"],
              cue: "Wann sagt man du?", cueEnglish: "When do you say du?"),
            p("de-reg-respect", "Politeness opens many doors", "Höflichkeit öffnet viele Türen", ["hoflichkeit", "turen"],
              cue: "Warum ist der Ton wichtig?", cueEnglish: "Why does tone matter?")
          ],
          beats: [
            b("de-reg-q1", "Wie fragst du eine ältere Dame nach dem Weg?", "How do you ask an older woman for directions?", ["konnten", "helfen", "entschuldigung", "zeit"], "Könnten Sie mir bitte helfen?",
              context: "You step up to an unfamiliar shopkeeper.",
              nudge: "Use polite Sie form.",
              rephrase: "Könnten Sie mir bitte helfen?"),
            b("de-reg-q2", "Müssen wir Sie sagen?", "Do we have to use Sie?", ["duzen"], "Wir können uns duzen",
              context: "Anna laughs when you suddenly get stiff.",
              nudge: "Say you can use du with each other.",
              rephrase: "Nein, wir können uns duzen."),
            b("de-reg-q3", "Warum achtest du so auf den Ton?", "Why pay so much attention to tone?", ["hoflichkeit", "turen"], "Höflichkeit öffnet viele Türen",
              context: "The shopkeeper beams after your polite ask.",
              nudge: "Say politeness opens doors.",
              rephrase: "Höflichkeit öffnet viele Türen.")
          ]),

        // MARK: - Stage 4 · 301 Ideas & Culture
        t("de-art", "Art & music", "🎨", unit: .beauty, stage: .culture, scene: "scene_plaza",
          situation: "Talking about street murals, songs, and what moves you",
          tensePlain: "Dieses Lied berührt mich. Kunst erzählt eine Geschichte. Ich höre gern klassische Musik.",
          phrases: [
            p("de-art-song", "This song moves me", "Dieses Lied berührt mich", ["lied", "beruhrt"],
              cue: "Was macht diese Musik mit dir?", cueEnglish: "How does this music affect you?"),
            p("de-art-story", "Art tells a true story", "Kunst erzählt eine echte Geschichte", ["kunst", "geschichte"],
              cue: "Warum magst du das Wandbild?", cueEnglish: "Why do you like the mural?"),
            p("de-art-museum", "I like visiting small galleries", "Ich besuche gern kleine Galerien", ["besuche", "galerien"],
              cue: "Gehst du oft ins Museum?", cueEnglish: "Do you go to museums often?"),
            p("de-art-play", "Music connects different generations", "Musik verbindet Generationen", ["musik", "verbindet"],
              cue: "Welche Rolle spielt Musik hier?", cueEnglish: "What role does music play here?")
          ],
          beats: [
            b("de-art-q1", "Warum stehst du so lange vor diesem Bild?", "Why stand so long in front of that painting?", ["kunst", "geschichte", "galerien"], "Kunst erzählt eine echte Geschichte",
              context: "A bright mural covers the brick alley.",
              nudge: "Say art tells a story.",
              rephrase: "Kunst erzählt eine echte Geschichte."),
            b("de-art-q2", "Wie findest du dieses Lied?", "What do you think of this song?", ["lied", "beruhrt", "verbindet"], "Dieses Lied berührt mich",
              context: "A street cellist starts playing.",
              nudge: "Say how the song moves you.",
              rephrase: "Dieses Lied berührt mich."),
            b("de-art-q3", "Bringt Musik Menschen zusammen?", "Does music bring people together?", ["musik", "verbindet"], "Musik verbindet Generationen",
              context: "Young and old stop to listen.",
              nudge: "Say music connects generations.",
              rephrase: "Ja, Musik verbindet Generationen.")
          ]),

        t("de-design", "Buildings & style", "🏛️", unit: .beauty, stage: .culture, scene: "loc_church",
          situation: "Noticing old stone architecture alongside modern design",
          tensePlain: "Alte Gebäude haben Charakter. Mein Stil ist schlicht. Mode drückt Persönlichkeit aus.",
          phrases: [
            p("de-des-old", "Old buildings have character", "Alte Gebäude haben Charakter", ["gebaude", "charakter"],
              cue: "Magst du die alte Architektur?", cueEnglish: "Do you like the old architecture?"),
            p("de-des-mod", "Modern design saves energy", "Modernes Design spart Energie", ["design", "energie"],
              cue: "Was bringt neue Architektur?", cueEnglish: "What does new architecture bring?"),
            p("de-des-style", "Clothing shows who we are", "Kleidung zeigt, wer wir sind", ["kleidung", "zeigt"],
              cue: "Ist Stil für dich wichtig?", cueEnglish: "Does style matter to you?"),
            p("de-des-mix", "The mix of old and new works", "Die Mischung aus alt und neu passt", ["mischung", "passt"],
              cue: "Passen die zwei Stile zusammen?", cueEnglish: "Do the two styles fit together?")
          ],
          beats: [
            b("de-des-q1", "Gefallen dir diese alten Häuser?", "Do you like these old houses?", ["gebaude", "charakter", "mischung"], "Alte Gebäude haben Charakter",
              context: "Timber frames meet glass offices across the street.",
              nudge: "Say old buildings have character.",
              rephrase: "Alte Gebäude haben Charakter."),
            b("de-des-q2", "Passt das neue Glasgebäude hierher?", "Does the new glass building fit here?", ["design", "energie", "mischung", "passt"], "Die Mischung aus alt und neu passt",
              context: "Anna points up at the skyline.",
              nudge: "Mention the mix or energy savings.",
              rephrase: "Die Mischung aus alt und neu passt."),
            b("de-des-q3", "Was sagt unsere Kleidung über uns?", "What do our clothes say about us?", ["kleidung", "zeigt"], "Kleidung zeigt, wer wir sind",
              context: "Window shopping on a cobblestone lane.",
              nudge: "Say clothes show who we are.",
              rephrase: "Kleidung zeigt, wer wir sind.")
          ]),

        t("de-tech", "Phones & technology", "📱", unit: .science, stage: .culture, scene: "scene_cafe",
          situation: "Debating whether constant notifications help or distract us",
          tensePlain: "Das Handy ist praktisch, aber es lenkt ab. Ein echtes Gespräch ist besser.",
          phrases: [
            p("de-tech-handy", "The phone is practical every day", "Das Handy ist im Alltag praktisch", ["handy", "praktisch"],
              cue: "Hilft dir dein Handy?", cueEnglish: "Does your phone help you?"),
            p("de-tech-dist", "Constant messages distract us", "Ständige Nachrichten lenken uns ab", ["nachrichten", "lenken"],
              cue: "Was ist das Problem mit Apps?", cueEnglish: "What's the problem with apps?"),
            p("de-tech-limit", "I turn my screen off at dinner", "Beim Essen schalte ich das Handy aus", ["schalte", "handy"],
              cue: "Wie schützt du deine Zeit?", cueEnglish: "How do you protect your time?"),
            p("de-tech-talk", "Nothing beats talking in person", "Nichts ersetzt ein echtes Gespräch", ["echtes", "gesprach"],
              cue: "Chatten oder treffen?", cueEnglish: "Chatting or meeting up?")
          ],
          beats: [
            b("de-tech-q1", "Hilft dir dein Handy im Alltag?", "Does your phone help day to day?", ["handy", "praktisch"], "Das Handy ist im Alltag praktisch",
              context: "Anna sets her phone face down.",
              nudge: "Admit it's practical.",
              rephrase: "Ja, das Handy ist im Alltag praktisch."),
            b("de-tech-q2", "Wann nervt dich die Technik?", "When does tech annoy you?", ["nachrichten", "lenken", "schalte"], "Ständige Nachrichten lenken uns ab",
              context: "A message buzzes twice on the table.",
              nudge: "Mention constant notifications or turning it off.",
              rephrase: "Ständige Nachrichten lenken uns ab."),
            b("de-tech-q3", "Ist ein Text genauso gut wie ein Treffen?", "Is texting as good as meeting?", ["echtes", "gesprach"], "Nichts ersetzt ein echtes Gespräch",
              context: "She gestures between you two.",
              nudge: "Say nothing replaces a real conversation.",
              rephrase: "Nichts ersetzt ein echtes Gespräch.")
          ]),

        t("de-science", "Science & health", "🔬", unit: .science, stage: .culture, scene: "loc_classroom",
          situation: "Discussing a study on sleep, climate, and daily habits",
          tensePlain: "Forscher haben etwas Wichtiges entdeckt. Genug Schlaf schützt die Gesundheit.",
          phrases: [
            p("de-sci-study", "Scientists found something new", "Forscher haben etwas Neues entdeckt", ["forscher", "entdeckt"],
              cue: "Was stand in dem Artikel?", cueEnglish: "What was in the article?"),
            p("de-sci-sleep", "Good sleep protects our health", "Guter Schlaf schützt unsere Gesundheit", ["schlaf", "gesundheit"],
              cue: "Warum ist Pause wichtig?", cueEnglish: "Why is rest important?"),
            p("de-sci-check", "We should check sources carefully", "Man sollte Quellen genau prüfen", ["quellen", "prufen"],
              cue: "Glaubst du jeder Schlagzeile?", cueEnglish: "Do you believe every headline?"),
            p("de-sci-tool", "Technology is a tool, not a master", "Technik ist ein Werkzeug, kein Herr", ["werkzeug"],
              cue: "Hilft Forschung unserem Alltag?", cueEnglish: "Does research help daily life?")
          ],
          beats: [
            b("de-sci-q1", "Was hast du heute in der Zeitung gelesen?", "What did you read in the paper today?", ["forscher", "entdeckt", "schlaf"], "Forscher haben etwas Neues entdeckt",
              context: "Morning news sits next to the espresso.",
              nudge: "Say scientists discovered something new.",
              rephrase: "Forscher haben etwas Neues entdeckt."),
            b("de-sci-q2", "Wie bleiben wir im Winter gesund?", "How do we stay healthy in winter?", ["schlaf", "gesundheit"], "Guter Schlaf schützt unsere Gesundheit",
              context: "Everyone at the café has a cold.",
              nudge: "Say sleep protects health.",
              rephrase: "Guter Schlaf schützt unsere Gesundheit."),
            b("de-sci-q3", "Kann man jeder Meldung trauen?", "Can you trust every report?", ["quellen", "prufen"], "Man sollte Quellen genau prüfen",
              context: "Anna raises an eyebrow at a wild headline.",
              nudge: "Say we should check sources carefully.",
              rephrase: "Man sollte Quellen genau prüfen.")
          ]),

        t("de-change", "Daily life & change", "⏳", unit: .contemporary, stage: .culture, scene: "loc_overlook",
          situation: "Looking back at how routines changed over the last ten years",
          tensePlain: "Früher hatten wir mehr Geduld. Heute läuft alles schneller. Gewohnheiten ändern sich.",
          phrases: [
            p("de-chg-before", "Before smartphones life was slower", "Vor Smartphones war das Leben langsamer", ["leben", "langsamer"],
              cue: "Wie war der Alltag früher?", cueEnglish: "How was daily life before?"),
            p("de-chg-fast", "Today everything moves faster", "Heute ändert sich alles schneller", ["andert", "schneller"],
              cue: "Was ist heute anders?", cueEnglish: "What's different today?"),
            p("de-chg-habit", "Small habits shape a whole year", "Kleine Gewohnheiten prägen das Jahr", ["gewohnheiten", "pragen"],
              cue: "Wie hältst du deinen Rhythmus?", cueEnglish: "How do you keep your rhythm?"),
            p("de-chg-balance", "Balance takes deliberate choices", "Gleichgewicht braucht bewusste Entscheidungen", ["gleichgewicht", "entscheidungen"],
              cue: "Wie findest du Ruhe?", cueEnglish: "How do you find calm?")
          ],
          beats: [
            b("de-chg-q1", "Wie war der Alltag vor zehn Jahren?", "What was daily life like ten years ago?", ["leben", "langsamer"], "Vor Smartphones war das Leben langsamer",
              context: "Looking over the town lights at dusk.",
              nudge: "Say life was slower before.",
              rephrase: "Vor Smartphones war das Leben langsamer."),
            b("de-chg-q2", "Warum fühlt sich heute alles so gehetzt an?", "Why does everything feel rushed today?", ["andert", "schneller", "gewohnheiten"], "Heute ändert sich alles schneller",
              context: "Trains rush below the bridge.",
              nudge: "Say everything changes faster now.",
              rephrase: "Heute ändert sich alles schneller."),
            b("de-chg-q3", "Wie hältst du dein Gleichgewicht?", "How do you keep your balance?", ["gleichgewicht", "entscheidungen", "gewohnheiten"], "Gleichgewicht braucht bewusste Entscheidungen",
              context: "Anna waits for your perspective.",
              nudge: "Mention habits or conscious choices.",
              rephrase: "Gleichgewicht braucht bewusste Entscheidungen.")
          ]),

        // MARK: - Stage 5 · 401 Nuance & Argument
        t("de-planet", "City & planet", "🌍", unit: .global, stage: .debate, scene: "scene_road",
          situation: "If you were mayor: transit, clean water, and shared solutions",
          tensePlain: "Wenn ich Bürgermeister wäre, würde ich in Züge investieren. Wir müssen Wasser schützen.",
          phrases: [
            p("de-pl-mayor", "If I were mayor, I'd fund trains", "Wenn ich Bürgermeister wäre, würde ich Züge fördern", ["ware", "zuge"],
              tip: "Subjunctive II: wäre + würde + infinitive.", cue: "Was würdest du als Bürgermeister ändern?", cueEnglish: "What would you change as mayor?"),
            p("de-pl-water", "We must protect clean water", "Wir müssen sauberes Wasser schützen", ["wasser", "schutzen"],
              cue: "Was hat Priorität für die Umwelt?", cueEnglish: "What's priority for the environment?"),
            p("de-pl-recycle", "Recycling helps only if cities act", "Recycling hilft nur, wenn Städte handeln", ["recycling", "handeln"],
              cue: "Reicht Mülltrennung allein?", cueEnglish: "Is sorting trash enough alone?"),
            p("de-pl-future", "Future generations depend on us", "Künftige Generationen zählen auf uns", ["generationen", "zahlen"],
              cue: "Warum jetzt handeln?", cueEnglish: "Why act now?")
          ],
          beats: [
            b("de-pl-q1", "Was würdest du als Bürgermeister zuerst tun?", "What would you do first as mayor?", ["ware", "zuge", "wasser"], "Wenn ich Bürgermeister wäre, würde ich Züge fördern",
              context: "City election posters line the station.",
              nudge: "Use Wenn ich… wäre, würde ich…",
              rephrase: "Wenn ich Bürgermeister wäre, würde ich Züge fördern."),
            b("de-pl-q2", "Reicht es, wenn nur wir zu Hause recyceln?", "Is it enough if only we recycle at home?", ["recycling", "handeln", "wasser", "schutzen"], "Recycling hilft nur, wenn Städte handeln",
              context: "Sorting bins stand beside a busy road.",
              nudge: "Point out cities must act too or water must be protected.",
              rephrase: "Recycling hilft nur, wenn Städte handeln."),
            b("de-pl-q3", "Warum lohnt sich diese Mühe überhaupt?", "Why is the effort even worth it?", ["generationen", "zahlen", "schutzen"], "Künftige Generationen zählen auf uns",
              context: "Anna nods toward a school group passing by.",
              nudge: "Say future generations count on us.",
              rephrase: "Künftige Generationen zählen auf uns.")
          ]),

        t("de-argue", "Making your case", "⚖️", unit: .global, stage: .debate, scene: "loc_harbor",
          situation: "Weighing two sides cleanly and defending your conclusion",
          tensePlain: "Erstens… Einerseits… andererseits… Zum Beispiel… Zusammenfassend lässt sich sagen…",
          phrases: [
            p("de-arg-first", "First of all, costs matter", "Erstens spielen die Kosten eine Rolle", ["erstens", "kosten"],
              cue: "Wie beginnst du dein Argument?", cueEnglish: "How do you open your point?"),
            p("de-arg-sides", "On one hand yes, on the other no", "Einerseits ja, andererseits nein", ["einerseits", "andererseits"],
              cue: "Gibt es zwei Seiten?", cueEnglish: "Are there two sides?"),
            p("de-arg-ex", "For example, look at public transit", "Zum Beispiel der öffentliche Nahverkehr", ["beispiel", "nahverkehr"],
              cue: "Hast du ein Beispiel?", cueEnglish: "Do you have an example?"),
            p("de-arg-end", "In conclusion, balance wins", "Zusammenfassend gewinnt das Gleichgewicht", ["zusammenfassend", "gleichgewicht"],
              cue: "Was ist dein Fazit?", cueEnglish: "What is your conclusion?")
          ],
          beats: [
            b("de-arg-q1", "Wie fängst du deine Begründung an?", "How do you start your argument?", ["erstens", "einerseits"], "Erstens spielen die Kosten eine Rolle",
              context: "A friendly debate over dinner by the harbor.",
              nudge: "Start with Erstens or Einerseits.",
              rephrase: "Erstens spielen die Kosten eine Rolle."),
            b("de-arg-q2", "Kannst du ein konkretes Beispiel nennen?", "Can you give a concrete example?", ["beispiel", "nahverkehr", "einerseits", "andererseits"], "Zum Beispiel der öffentliche Nahverkehr",
              context: "Anna asks you to back up your view.",
              nudge: "Use Zum Beispiel… or weigh both sides.",
              rephrase: "Zum Beispiel der öffentliche Nahverkehr."),
            b("de-arg-q3", "Und wie lautet dein Fazit am Ende?", "And what is your final conclusion?", ["zusammenfassend", "gleichgewicht"], "Zusammenfassend gewinnt das Gleichgewicht",
              context: "Everyone at the table looks to you.",
              nudge: "Sum up with Zusammenfassend…",
              rephrase: "Zusammenfassend gewinnt das Gleichgewicht.")
          ])
    ]

    // MARK: - German Rules & Time Machine

    static let rules = LanguageRules(
        optionalWords: ["ich", "du", "wir", "ihr", "sie", "es", "ja", "nein", "auch", "noch", "sehr", "hier", "heute", "mal"],
        polarityWords: ["nicht", "kein", "keine", "keinen", "nie", "niemals"],
        articleGroups: [["der", "die", "das", "den", "dem", "des"], ["ein", "eine", "einen", "einem", "einer"]],
        polite: .init(
            hello: ["hallo", "guten tag", "guten morgen", "guten abend", "moin"],
            please: ["bitte", "entschuldigung"],
            thanks: ["danke", "vielen dank"],
            goodbye: ["tschuss", "auf wiedersehen", "bis bald", "bis spater"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "Gestern ___ ich lange gearbeitet.", cue: "Yesterday (finished past)", options: ["habe", "werde", "hatte", "bin"], answer: "habe", tense: "perfect past (Perfekt)"),
            TenseItem(id: 2, sentence: "Jetzt ___ ich einen Kaffee.", cue: "Right now", options: ["trinke", "trank", "getrunken", "werde trinken"], answer: "trinke", tense: "present"),
            TenseItem(id: 3, sentence: "Morgen ___ wir nach Berlin fahren.", cue: "Tomorrow", options: ["werden", "waren", "sind", "wurden"], answer: "werden", tense: "future"),
            TenseItem(id: 4, sentence: "Als ich klein war, ___ ich oft draußen.", cue: "When I was young (ongoing)", options: ["spielte", "spiele", "werde spielen", "gespielt"], answer: "spielte", tense: "simple past (Präteritum)"),
            TenseItem(id: 5, sentence: "Letztes Jahr ___ sie in München gewohnt.", cue: "Last year (with gewohnt)", options: ["hat", "ist", "wird", "war"], answer: "hat", tense: "perfect past (Perfekt)"),
            TenseItem(id: 6, sentence: "Ich ___ in den Park gegangen.", cue: "Motion verb in past (Perfekt)", options: ["bin", "habe", "werde", "war"], answer: "bin", tense: "perfect past with sein"),
            TenseItem(id: 7, sentence: "Wenn ich Zeit hätte, ___ ich mehr lesen.", cue: "Hypothetical wish", options: ["würde", "werde", "war", "bin"], answer: "würde", tense: "subjunctive II (Konjunktiv II)"),
            TenseItem(id: 8, sentence: "Jeden Morgen ___ er früh auf.", cue: "Habit every morning", options: ["steht", "stand", "gestanden", "wird stehen"], answer: "steht", tense: "present"),
            TenseItem(id: 9, sentence: "Gestern ___ es den ganzen Tag kalt.", cue: "Yesterday (state with sein)", options: ["war", "ist", "wird", "wäre"], answer: "war", tense: "simple past (Präteritum)"),
            TenseItem(id: 10, sentence: "Am Wochenende ___ meine Freunde mich besuchen.", cue: "This coming weekend", options: ["werden", "waren", "sind", "hatten"], answer: "werden", tense: "future")
        ],
        sttFold: { s in
            s.replacingOccurrences(of: "ae", with: "a")
                .replacingOccurrences(of: "oe", with: "o")
                .replacingOccurrences(of: "ue", with: "u")
        },
        wordSuffixAccepts: { word, token in
            guard token.count >= 4, word.hasPrefix(token) else { return false }
            let rest = String(word.dropFirst(token.count))
            return ["e", "en", "er", "es", "st", "t", "n"].contains(rest)
        }
    )
}
