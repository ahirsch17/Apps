import Foundation

/// Advanced lessons for German, the same 39 lessons the Spanish AP path has, written in German.
/// Each lesson is one area: fam, gram, lang, art, sci, cont, glob or skill. The area decides its unit and stage.
enum GermanAdvanced {
    static let topics: [PathTopic] = [
        // MARK: Families and communities (fam)

        t("de-fam-city", "Town or city", "🏘️",
          "Anna asks where you live and what you prefer",
          "Ich wohne in einer großen Stadt. Ich wohne lieber in einer ruhigen Kleinstadt. In der Stadt gibt es viel Verkehr. In einem Dorf kennt jeder jeden.",
          [
            p("de-fam-city-live", "I live in a big city", "Ich wohne in einer großen Stadt", ["wohne", "stadt"],
              tip: "Where you live takes in + Dativ: in einer Stadt, in einem Dorf.", cue: "Wo wohnst du?", cueEnglish: "Where do you live?",
              nudge: "Start with Ich wohne in…", example: "Ich wohne in einer kleinen Stadt"),
            p("de-fam-city-prefer", "I'd rather live in a quiet small town", "Ich wohne lieber in einer ruhigen Kleinstadt", ["lieber", "kleinstadt"],
              tip: "Lieber after the verb means rather. The pattern is gern, lieber, am liebsten.", cue: "Wohnst du lieber in der Stadt oder auf dem Land?", cueEnglish: "Do you prefer living in the city or in the countryside?",
              nudge: "Use lieber after the verb.", example: "Ich wohne lieber auf dem Land"),
            p("de-fam-city-traffic", "There is a lot of traffic in the city", "In der Stadt gibt es viel Verkehr", ["stadt", "verkehr"],
              tip: "Es gibt + Akkusativ means there is or there are. Verkehr is traffic.", cue: "Was stört dich an der Stadt?", cueEnglish: "What bothers you about the city?",
              nudge: "Es gibt viel… is the pattern.", example: "In der Stadt gibt es viel Lärm"),
            p("de-fam-city-know", "In a village everybody knows everybody", "In einem Dorf kennt jeder jeden", ["dorf", "kennt"],
              tip: "Jeder is the subject and jeden is the object, so it means everyone knows everyone.", cue: "Und wie ist es auf dem Dorf?", cueEnglish: "And what is it like in a village?",
              nudge: "Say jeder kennt jeden.", example: "Auf dem Dorf kennt man sich")
          ],
          [
            b("de-fam-city-q1", "Wo wohnst du?", "Where do you live?", ["wohne+stadt", "wohne+dorf"], "Ich wohne in einer großen Stadt",
              context: "Anna spreads a map of the region on the café table.", nudge: "Say where you live with Ich wohne in…", rephrase: "Ich wohne in einer…", example: "Ich wohne in einem Dorf"),
            b("de-fam-city-q2", "Wohnst du lieber in der Stadt oder auf dem Land?", "Do you prefer living in the city or in the countryside?", ["lieber+kleinstadt", "lieber+dorf"], "Ich wohne lieber in einer ruhigen Kleinstadt",
              context: "She asks whether you would ever move.", nudge: "Use lieber to say what you prefer.", rephrase: "Ich wohne lieber in…", example: "Ich wohne lieber in einem Dorf"),
            b("de-fam-city-q3", "Was stört dich an der Stadt?", "What bothers you about the city?", ["verkehr"], "In der Stadt gibt es viel Verkehr",
              context: "A tram rattles past while you talk.", nudge: "Name the problem with Es gibt viel…", rephrase: "In der Stadt gibt es viel…", example: "In der Stadt gibt es viel Verkehr und wenig Platz")
          ]),

        t("de-fam-childhood", "Growing up", "🧒",
          "Anna asks what your childhood was like",
          "Als ich klein war, haben wir auf dem Land gewohnt. Meine Oma hat jeden Sonntag gekocht. Ich habe viel draußen gespielt. Damals waren wir glücklich.",
          [
            p("de-fam-child-town", "When I was little, we lived in the country", "Als ich klein war, haben wir auf dem Land gewohnt", ["als", "klein", "gewohnt"],
              tip: "Als introduces one past time or period. Wenn is for things that repeated.", cue: "Wie war deine Kindheit?", cueEnglish: "What was your childhood like?",
              nudge: "Start with Als ich klein war…", example: "Als ich klein war, haben wir in einer Stadt gewohnt"),
            p("de-fam-child-grandma", "My grandma cooked every Sunday", "Meine Oma hat jeden Sonntag gekocht", ["oma", "gekocht"],
              tip: "Jeden Sonntag is an accusative of time and means every Sunday.", cue: "Wer hat bei euch zu Hause gekocht?", cueEnglish: "Who did the cooking at your home?",
              nudge: "Say who cooked, with hat… gekocht.", example: "Meine Mutter hat meistens gekocht"),
            p("de-fam-child-play", "I played outside a lot", "Ich habe viel draußen gespielt", ["draussen", "gespielt"],
              tip: "Perfekt: habe + gespielt. Draußen means outside.", cue: "Was hast du nach der Schule gemacht?", cueEnglish: "What did you do after school?",
              nudge: "Use habe… gespielt.", example: "Ich habe mit Freunden Fußball gespielt"),
            p("de-fam-child-happy", "Back then we were happy", "Damals waren wir glücklich", ["damals", "glucklich"],
              tip: "Damals means back then. Waren is the Präteritum of sein, which speakers prefer to hat gewesen.", cue: "Wie war das Leben damals?", cueEnglish: "What was life like back then?",
              nudge: "Say Damals waren wir…", example: "Damals waren wir sehr zufrieden")
          ],
          [
            b("de-fam-child-q1", "Wie war deine Kindheit?", "What was your childhood like?", ["gewohnt", "gespielt"], "Als ich klein war, haben wir auf dem Land gewohnt, or Ich habe viel draußen gespielt",
              context: "Anna looks at an old photo of a village street.", nudge: "Tell her where you lived or what you did.", rephrase: "Als ich klein war…", example: "Ich habe viel draußen gespielt"),
            b("de-fam-child-q2", "Wer hat bei euch zu Hause gekocht?", "Who did the cooking at your home?", ["oma"], "Meine Oma hat jeden Sonntag gekocht",
              context: "She remembers the smell of Sunday lunch.", nudge: "Say who cooked.", rephrase: "Meine Oma hat…", example: "Meine Oma hat sonntags gekocht"),
            b("de-fam-child-q3", "Was hast du nach der Schule gemacht?", "What did you do after school?", ["gespielt"], "Ich habe viel draußen gespielt",
              context: "Children run past the window with a ball.", nudge: "Use the Perfekt: ich habe… gespielt.", rephrase: "Ich habe viel draußen…", example: "Ich habe mit Freunden gespielt")
          ]),

        t("de-fam-community", "Community", "🤝",
          "Anna asks how you help where you live",
          "Ich bin in einem Verein aktiv. Ich helfe samstags bei der Tafel. Die Nachbarn organisieren ein Straßenfest. Ich engagiere mich gern ehrenamtlich.",
          [
            p("de-fam-comm-club", "I'm active in a club", "Ich bin in einem Verein aktiv", ["verein", "aktiv"],
              tip: "Der Verein is a club or association, a big part of German community life.", cue: "Engagierst du dich in deiner Gemeinde?", cueEnglish: "Are you involved in your community?",
              nudge: "Say Ich bin in einem Verein…", example: "Ich bin in einem Sportverein aktiv"),
            p("de-fam-comm-food", "I help at the food bank on Saturdays", "Ich helfe samstags bei der Tafel", ["helfe", "tafel"],
              tip: "Die Tafel is the food bank. Helfen takes the Dativ, and bei takes the Dativ too.", cue: "Wo hilfst du mit?", cueEnglish: "Where do you help out?",
              nudge: "Use helfen with bei.", example: "Ich helfe bei einer Spendenaktion"),
            p("de-fam-comm-party", "The neighbors organize a street party", "Die Nachbarn organisieren ein Straßenfest", ["nachbarn", "strassenfest"],
              tip: "Das Fest is a party or festival. Straßenfest is a street party.", cue: "Gibt es Feste in deinem Viertel?", cueEnglish: "Are there parties in your neighborhood?",
              nudge: "Say who organizes it.", example: "Im Sommer feiern wir ein Straßenfest"),
            p("de-fam-comm-volunteer", "I like to volunteer", "Ich engagiere mich gern ehrenamtlich", ["engagiere", "ehrenamtlich"],
              tip: "Sich engagieren means to get involved. Ehrenamtlich means unpaid, as a volunteer.", cue: "Machst du gern etwas für andere?", cueEnglish: "Do you like doing something for others?",
              nudge: "Use sich engagieren with gern.", example: "Ich helfe gern anderen")
          ],
          [
            b("de-fam-comm-q1", "Engagierst du dich in deiner Gemeinde?", "Are you involved in your community?", ["verein", "tafel"], "Ich bin in einem Verein aktiv, or Ich helfe samstags bei der Tafel",
              context: "Anna is pinning a flyer to a notice board.", nudge: "Name a club or a place where you help.", rephrase: "Ich bin in einem Verein…", example: "Ich helfe bei der Tafel"),
            b("de-fam-comm-q2", "Gibt es Feste in deinem Viertel?", "Are there parties in your neighborhood?", ["nachbarn"], "Die Nachbarn organisieren ein Straßenfest",
              context: "Paper lanterns hang between two houses.", nudge: "Say who organizes the party.", rephrase: "Die Nachbarn organisieren…", example: "Die Nachbarn organisieren jeden Sommer ein Fest"),
            b("de-fam-comm-q3", "Machst du gern etwas für andere?", "Do you like doing something for others?", ["engagiere"], "Ich engagiere mich gern ehrenamtlich",
              context: "She asks why you give your free time.", nudge: "Use sich engagieren.", rephrase: "Ich engagiere mich gern…", example: "Ja, ich engagiere mich gern")
          ]),

        t("de-fam-social", "Social life", "👥",
          "Anna asks how people treat each other where you are",
          "Wir begrüßen uns mit einem Handschlag. Pünktlichkeit ist wichtig. Ich verstehe mich gut mit meinen Nachbarn. Ich unterhalte mich gern mit Leuten.",
          [
            p("de-fam-social-greet", "We greet each other with a handshake", "Wir begrüßen uns mit einem Handschlag", ["begrussen", "handschlag"],
              tip: "Uns here means each other. Mit takes the Dativ: mit einem Handschlag.", cue: "Wie begrüßt man sich bei euch?", cueEnglish: "How do people greet each other where you are?",
              nudge: "Say Wir begrüßen uns mit…", example: "Wir begrüßen uns mit einer Umarmung"),
            p("de-fam-social-punctual", "Punctuality is important", "Pünktlichkeit ist wichtig", ["punktlichkeit", "wichtig"],
              tip: "Pünktlich means on time. It is a core value in Germany.", cue: "Was ist bei euch besonders wichtig?", cueEnglish: "What is especially important where you are?",
              nudge: "One short sentence with wichtig.", example: "Ehrlichkeit ist wichtig"),
            p("de-fam-social-neighbors", "I get along well with my neighbors", "Ich verstehe mich gut mit meinen Nachbarn", ["verstehe", "nachbarn"],
              tip: "Sich verstehen mit + Dativ means to get along with. Dativ plural adds an n: meinen Nachbarn.", cue: "Kennst du deine Nachbarn?", cueEnglish: "Do you know your neighbors?",
              nudge: "Use sich gut verstehen mit.", example: "Ich verstehe mich gut mit meinen Kollegen"),
            p("de-fam-social-people", "I like chatting with people", "Ich unterhalte mich gern mit Leuten", ["unterhalte", "leuten"],
              tip: "Sich unterhalten means to have a conversation. The Dativ plural of Leute is Leuten.", cue: "Redest du gern mit Fremden?", cueEnglish: "Do you like talking to strangers?",
              nudge: "Say Ich unterhalte mich gern…", example: "Ich rede gern mit Menschen")
          ],
          [
            b("de-fam-social-q1", "Wie begrüßt man sich bei euch?", "How do people greet each other where you are?", ["begrussen", "handschlag"], "Wir begrüßen uns mit einem Handschlag",
              context: "Anna notices how you greeted the baker.", nudge: "Say how people greet each other.", rephrase: "Wir begrüßen uns mit…", example: "Wir begrüßen uns mit einer Umarmung"),
            b("de-fam-social-q2", "Was ist bei euch besonders wichtig?", "What is especially important where you are?", ["punktlichkeit"], "Pünktlichkeit ist wichtig",
              context: "She checks her watch and smiles.", nudge: "Name one value.", rephrase: "… ist wichtig.", example: "Pünktlichkeit ist sehr wichtig"),
            b("de-fam-social-q3", "Kennst du deine Nachbarn?", "Do you know your neighbors?", ["verstehe"], "Ich verstehe mich gut mit meinen Nachbarn",
              context: "A neighbor waves from a window across the street.", nudge: "Say you get along with them.", rephrase: "Ich verstehe mich gut mit…", example: "Ja, ich verstehe mich gut mit ihnen")
          ]),

        // MARK: Core grammar used across the units (gram)

        t("de-gram-identity", "Sein, haben and word order", "🔁",
          "Anna asks where you are and what you have",
          "Ich bin heute zu Hause. Ich habe zwei Geschwister. Heute habe ich frei. Im Sommer sind wir oft am See.",
          [
            p("de-gram-identity-home", "I'm at home today", "Ich bin heute zu Hause", ["bin", "hause"],
              tip: "Sein: ich bin, du bist, er ist, wir sind. Zu Hause says where you are.", cue: "Wo bist du heute?", cueEnglish: "Where are you today?",
              nudge: "Use ich bin.", example: "Ich bin heute im Büro"),
            p("de-gram-identity-siblings", "I have two siblings", "Ich habe zwei Geschwister", ["habe", "geschwister"],
              tip: "Haben: ich habe, du hast, er hat. Geschwister means siblings and has no singular.", cue: "Hast du Geschwister?", cueEnglish: "Do you have siblings?",
              nudge: "Use ich habe.", example: "Ich habe einen Bruder"),
            p("de-gram-identity-free", "Today I'm off", "Heute habe ich frei", ["heute", "frei"],
              tip: "The verb always comes second. When heute opens the sentence, habe comes next and ich after it.", cue: "Musst du heute arbeiten?", cueEnglish: "Do you have to work today?",
              nudge: "Start with Heute, then the verb.", example: "Heute bin ich zu Hause"),
            p("de-gram-identity-summer", "In summer we're often at the lake", "Im Sommer sind wir oft am See", ["sommer", "see"],
              tip: "Any phrase can open the sentence, but the conjugated verb stays in second place: Im Sommer sind wir…", cue: "Was macht ihr im Sommer?", cueEnglish: "What do you do in summer?",
              nudge: "Open with Im Sommer, then sind.", example: "Im Winter bleiben wir meistens zu Hause")
          ],
          [
            b("de-gram-identity-q1", "Wo bist du heute?", "Where are you today?", ["hause"], "Ich bin heute zu Hause",
              context: "Anna calls you on a Monday morning.", nudge: "Use ich bin.", rephrase: "Ich bin heute…", example: "Ich bin zu Hause"),
            b("de-gram-identity-q2", "Hast du Geschwister?", "Do you have siblings?", ["habe"], "Ich habe zwei Geschwister",
              context: "She points to a family photo on her shelf.", nudge: "Use ich habe.", rephrase: "Ich habe…", example: "Ich habe eine Schwester"),
            b("de-gram-identity-q3", "Musst du heute arbeiten?", "Do you have to work today?", ["frei"], "Heute habe ich frei",
              context: "It is a sunny holiday.", nudge: "Start with Heute and keep the verb second.", rephrase: "Heute habe ich…", example: "Nein, heute habe ich frei")
          ]),

        t("de-gram-past", "Past: Perfekt and Präteritum", "🕰️",
          "Anna asks what happened and what things used to be like",
          "Gestern bin ich zum Markt gegangen. Früher hatte ich viel Zeit. Es hat geregnet, als ich angekommen bin. Es war ein wirklich schöner Tag.",
          [
            p("de-gram-past-yesterday", "Yesterday I went to the market", "Gestern bin ich zum Markt gegangen", ["gestern", "gegangen"],
              tip: "In speech, the Perfekt is the normal past. Verbs of motion use sein: bin gegangen.", cue: "Was hast du gestern gemacht?", cueEnglish: "What did you do yesterday?",
              nudge: "Use bin… gegangen.", example: "Gestern habe ich eingekauft"),
            p("de-gram-past-before", "I used to have a lot of time", "Früher hatte ich viel Zeit", ["fruher", "hatte"],
              tip: "With sein, haben and modal verbs, speakers prefer the Präteritum: war, hatte, konnte.", cue: "Wie war das Leben früher?", cueEnglish: "What was life like before?",
              nudge: "Use hatte, not habe gehabt.", example: "Früher hatte ich mehr Freizeit"),
            p("de-gram-past-rain", "It was raining when I arrived", "Es hat geregnet, als ich angekommen bin", ["geregnet", "angekommen"],
              tip: "In an als-clause the verb goes to the end: als ich angekommen bin.", cue: "Wie war das Wetter, als du angekommen bist?", cueEnglish: "What was the weather like when you arrived?",
              nudge: "Say Es hat geregnet, then als…", example: "Es hat geschneit, als ich angekommen bin"),
            p("de-gram-past-day", "It was a really nice day", "Es war ein wirklich schöner Tag", ["war", "schoner", "tag"],
              tip: "War is the Präteritum of sein. It is far more common than ist gewesen.", cue: "Wie war dein Tag?", cueEnglish: "How was your day?",
              nudge: "Use es war.", example: "Es war ein langer Tag")
          ],
          [
            b("de-gram-past-q1", "Was hast du gestern gemacht?", "What did you do yesterday?", ["gegangen"], "Gestern bin ich zum Markt gegangen",
              context: "Anna spots a shopping bag next to you.", nudge: "Use the Perfekt with sein.", rephrase: "Gestern bin ich… gegangen.", example: "Gestern bin ich ins Kino gegangen"),
            b("de-gram-past-q2", "Wie war das Leben früher?", "What was life like before?", ["hatte"], "Früher hatte ich viel Zeit",
              context: "She is sorting through old school photos.", nudge: "Use the Präteritum of haben.", rephrase: "Früher hatte ich…", example: "Früher hatte ich mehr Zeit"),
            b("de-gram-past-q3", "Wie war das Wetter, als du angekommen bist?", "What was the weather like when you arrived?", ["geregnet"], "Es hat geregnet, als ich angekommen bin",
              context: "She remembers the day you came to town.", nudge: "Use the Perfekt for the weather.", rephrase: "Es hat geregnet, als…", example: "Es hat geregnet")
          ]),

        t("de-gram-pron", "Object pronouns", "👉",
          "Anna asks who you know, write to and see",
          "Ich kenne ihn gut. Ich schreibe ihr jeden Tag. Er hat es mir gestern gegeben. Ich sehe sie jeden Sonntag.",
          [
            p("de-gram-pron-know", "I know him well", "Ich kenne ihn gut", ["kenne", "ihn"],
              tip: "Ihn is him, the Akkusativ of er. Kennen takes a direct object.", cue: "Kennst du Max?", cueEnglish: "Do you know Max?",
              nudge: "Use ihn for a man.", example: "Ich kenne ihn schon lange"),
            p("de-gram-pron-write", "I write to her every day", "Ich schreibe ihr jeden Tag", ["schreibe", "ihr"],
              tip: "Ihr is to her, the Dativ of sie. Schreiben, geben and helfen put the person in the Dativ.", cue: "Schreibst du deiner Mutter?", cueEnglish: "Do you write to your mother?",
              nudge: "Use ihr, not sie.", example: "Ich schreibe ihr oft"),
            p("de-gram-pron-gave", "He gave it to me yesterday", "Er hat es mir gestern gegeben", ["hat", "mir", "gegeben"],
              tip: "When both are pronouns, the Akkusativ comes first: es mir. When one is a noun, the Dativ comes first.", cue: "Hat dir Max das Buch gegeben?", cueEnglish: "Did Max give you the book?",
              nudge: "Say es, then mir.", example: "Ja, er hat es mir gegeben"),
            p("de-gram-pron-see", "I see them every Sunday", "Ich sehe sie jeden Sonntag", ["sehe", "sie"],
              tip: "Sie means she, they, or her and them in the Akkusativ. The verb ending tells you which.", cue: "Siehst du deine Cousinen oft?", cueEnglish: "Do you see your cousins often?",
              nudge: "Use sie as the object.", example: "Ich sehe sie oft")
          ],
          [
            b("de-gram-pron-q1", "Kennst du Max?", "Do you know Max?", ["kenne"], "Ich kenne ihn gut",
              context: "Anna mentions a friend from her book club.", nudge: "Answer with ihn.", rephrase: "Ich kenne ihn…", example: "Ja, ich kenne ihn"),
            b("de-gram-pron-q2", "Schreibst du deiner Mutter?", "Do you write to your mother?", ["schreibe"], "Ich schreibe ihr jeden Tag",
              context: "Your phone buzzes with a message from home.", nudge: "Use ihr for to her.", rephrase: "Ich schreibe ihr…", example: "Ja, ich schreibe ihr oft"),
            b("de-gram-pron-q3", "Hat dir Max das Buch gegeben?", "Did Max give you the book?", ["mir"], "Er hat es mir gestern gegeben",
              context: "She sees the book in your bag.", nudge: "Say es mir.", rephrase: "Er hat es mir…", example: "Ja, er hat es mir gegeben")
          ]),

        t("de-gram-pofor", "Prepositions and cases", "🎁",
          "Anna asks where you work, how you travel and where things are",
          "Ich arbeite bei einer Firma. Ich fahre mit dem Bus zur Arbeit. Dieses Geschenk ist für dich. Das Buch liegt auf dem Tisch.",
          [
            p("de-gram-pofor-firm", "I work at a company", "Ich arbeite bei einer Firma", ["arbeite", "firma"],
              tip: "Bei always takes the Dativ: bei einer Firma, bei meinem Onkel.", cue: "Wo arbeitest du?", cueEnglish: "Where do you work?",
              nudge: "Use bei + Dativ.", example: "Ich arbeite bei einer Bank"),
            p("de-gram-pofor-bus", "I take the bus to work", "Ich fahre mit dem Bus zur Arbeit", ["fahre", "bus"],
              tip: "Mit always takes the Dativ: mit dem Bus, mit der Bahn. Zur is zu der.", cue: "Wie kommst du zur Arbeit?", cueEnglish: "How do you get to work?",
              nudge: "Say mit dem…", example: "Ich fahre mit dem Fahrrad zur Arbeit"),
            p("de-gram-pofor-gift", "This gift is for you", "Dieses Geschenk ist für dich", ["geschenk", "fur"],
              tip: "Für always takes the Akkusativ: für dich, für den Lehrer, für die Kinder.", cue: "Ist das für mich?", cueEnglish: "Is that for me?",
              nudge: "Use für + dich.", example: "Das Geschenk ist für meine Mutter"),
            p("de-gram-pofor-table", "The book is on the table", "Das Buch liegt auf dem Tisch", ["buch", "tisch"],
              tip: "Two-way prepositions: where something is takes the Dativ (auf dem Tisch). Where it goes takes the Akkusativ (auf den Tisch).", cue: "Wo liegt dein Buch?", cueEnglish: "Where is your book?",
              nudge: "Where is it? Dativ: auf dem Tisch.", example: "Das Buch liegt auf dem Sofa")
          ],
          [
            b("de-gram-pofor-q1", "Wo arbeitest du?", "Where do you work?", ["firma"], "Ich arbeite bei einer Firma",
              context: "Anna asks over breakfast on a work day.", nudge: "Use bei + Dativ.", rephrase: "Ich arbeite bei…", example: "Ich arbeite bei einer Bank"),
            b("de-gram-pofor-q2", "Wie kommst du zur Arbeit?", "How do you get to work?", ["bus"], "Ich fahre mit dem Bus zur Arbeit",
              context: "The tram stop is right outside the café.", nudge: "Use mit + Dativ.", rephrase: "Ich fahre mit dem…", example: "Ich fahre mit dem Bus"),
            b("de-gram-pofor-q3", "Wo liegt dein Buch?", "Where is your book?", ["tisch"], "Das Buch liegt auf dem Tisch",
              context: "You both look for the book you borrowed.", nudge: "Where it is takes the Dativ.", rephrase: "Das Buch liegt auf dem…", example: "Es liegt auf dem Tisch")
          ]),

        t("de-gram-compare", "Comparing", "⚖️",
          "Anna asks who is older, what is better and what is the best",
          "Mein Bruder ist älter als ich. Das Essen hier ist besser als zu Hause. Das ist das beste Café der Stadt. Hier ist es so ruhig wie auf dem Land.",
          [
            p("de-gram-compare-older", "My brother is older than me", "Mein Bruder ist älter als ich", ["alter", "als"],
              tip: "Komparativ is adjective + er, then als. Many short adjectives add an umlaut: alt, älter.", cue: "Bist du das älteste Kind?", cueEnglish: "Are you the oldest child?",
              nudge: "Say älter als…", example: "Meine Schwester ist jünger als ich"),
            p("de-gram-compare-better", "The food here is better than at home", "Das Essen hier ist besser als zu Hause", ["essen", "besser"],
              tip: "Some are irregular: gut, besser, am besten. Also viel, mehr, am meisten and gern, lieber, am liebsten.", cue: "Wie findest du das Essen hier?", cueEnglish: "What do you think of the food here?",
              nudge: "Use besser als.", example: "Das Brot hier ist besser als in der Stadt"),
            p("de-gram-compare-best", "That's the best café in town", "Das ist das beste Café der Stadt", ["beste", "cafe"],
              tip: "Before a noun, the Superlativ ends in -ste with an article: das beste Café. After sein, use am besten.", cue: "Welches Café magst du am liebsten?", cueEnglish: "Which café do you like best?",
              nudge: "Use das beste…", example: "Das ist die beste Bäckerei der Stadt"),
            p("de-gram-compare-calm", "It's as calm here as in the country", "Hier ist es so ruhig wie auf dem Land", ["ruhig", "wie"],
              tip: "So … wie means as … as, for things that are equal. Use als for unequal ones.", cue: "Ist es hier ruhig?", cueEnglish: "Is it quiet here?",
              nudge: "Use so ruhig wie…", example: "Hier ist es so schön wie im Urlaub")
          ],
          [
            b("de-gram-compare-q1", "Bist du das älteste Kind?", "Are you the oldest child?", ["als"], "Mein Bruder ist älter als ich",
              context: "Anna asks about your family while you wait for coffee.", nudge: "Compare with älter als.", rephrase: "Mein Bruder ist älter…", example: "Nein, mein Bruder ist älter als ich"),
            b("de-gram-compare-q2", "Wie findest du das Essen hier?", "What do you think of the food here?", ["besser"], "Das Essen hier ist besser als zu Hause",
              context: "You have just finished a large plate.", nudge: "Use besser als.", rephrase: "Das Essen hier ist besser…", example: "Es ist besser als zu Hause"),
            b("de-gram-compare-q3", "Welches Café magst du am liebsten?", "Which café do you like best?", ["beste"], "Das ist das beste Café der Stadt",
              context: "She walks you past three cafés on one street.", nudge: "Use the Superlativ with das.", rephrase: "Das ist das beste…", example: "Das ist das beste Café")
          ]),

        t("de-gram-cond", "Would and wish", "🌠",
          "Anna asks what you would do if things were different",
          "Wenn ich Zeit hätte, würde ich mehr reisen. Ich wäre gern in Italien. Ich hätte gern einen Kaffee. Könnten Sie mir bitte helfen?",
          [
            p("de-gram-cond-travel", "If I had time, I'd travel more", "Wenn ich Zeit hätte, würde ich mehr reisen", ["hatte", "wurde", "reisen"],
              tip: "Konjunktiv II: hätte is the form of haben. For most verbs, use würde + infinitive.", cue: "Was würdest du mit mehr Zeit machen?", cueEnglish: "What would you do with more time?",
              nudge: "Wenn ich… hätte, würde ich…", example: "Wenn ich Zeit hätte, würde ich viel lesen"),
            p("de-gram-cond-italy", "I'd like to be in Italy", "Ich wäre gern in Italien", ["ware", "italien"],
              tip: "Wäre is the Konjunktiv II of sein. Gern softens it into a wish.", cue: "Wo wärst du jetzt gern?", cueEnglish: "Where would you like to be right now?",
              nudge: "Use ich wäre gern…", example: "Ich wäre gern am Meer"),
            p("de-gram-cond-coffee", "I'd like a coffee", "Ich hätte gern einen Kaffee", ["hatte", "kaffee"],
              tip: "Ich hätte gern… is the polite way to order. Einen is the Akkusativ of ein.", cue: "Was darf es sein?", cueEnglish: "What can I get you?",
              nudge: "Start with Ich hätte gern…", example: "Ich hätte gern einen Tee"),
            p("de-gram-cond-help", "Could you help me, please?", "Könnten Sie mir bitte helfen?", ["konnten", "helfen"],
              tip: "Könnten Sie is a polite Sie request, the Konjunktiv II of können. Helfen takes the Dativ: mir.", cue: "Wie bittest du Fremde höflich um Hilfe?", cueEnglish: "How do you politely ask strangers for help?",
              nudge: "Use Könnten Sie…", example: "Könnten Sie mir bitte den Weg zeigen?")
          ],
          [
            b("de-gram-cond-q1", "Was würdest du mit mehr Zeit machen?", "What would you do with more time?", ["reisen"], "Wenn ich Zeit hätte, würde ich mehr reisen",
              context: "Anna sighs at her overflowing calendar.", nudge: "Use Wenn ich… hätte, würde ich…", rephrase: "Wenn ich Zeit hätte, würde ich…", example: "Wenn ich Zeit hätte, würde ich mehr reisen"),
            b("de-gram-cond-q2", "Wo wärst du jetzt gern?", "Where would you like to be right now?", ["ware"], "Ich wäre gern in Italien",
              context: "Rain taps on the window.", nudge: "Use wäre with gern.", rephrase: "Ich wäre gern in…", example: "Ich wäre gern am Meer"),
            b("de-gram-cond-q3", "Was darf es sein?", "What can I get you?", ["kaffee"], "Ich hätte gern einen Kaffee",
              context: "A server is waiting with a notepad.", nudge: "Order politely with hätte.", rephrase: "Ich hätte gern einen…", example: "Ich hätte gern einen Kaffee, bitte")
          ]),

        t("de-gram-perfect", "Before the past", "⏮️",
          "Anna asks what had already happened before something else",
          "Als ich ankam, war der Zug schon abgefahren. Ich hatte vorher nichts gegessen. Nachdem wir gegessen hatten, gingen wir spazieren. Ich war müde, weil ich schlecht geschlafen hatte.",
          [
            p("de-gram-perfect-train", "When I arrived, the train had already left", "Als ich ankam, war der Zug schon abgefahren", ["ankam", "zug", "abgefahren"],
              tip: "Plusquamperfekt is hatte or war + participle. It shows what happened earlier. Fahren uses sein: war abgefahren.", cue: "Hast du den Zug noch bekommen?", cueEnglish: "Did you still catch the train?",
              nudge: "Say war… abgefahren.", example: "Der Zug war schon weg"),
            p("de-gram-perfect-ate", "I hadn't eaten anything beforehand", "Ich hatte vorher nichts gegessen", ["hatte", "gegessen"],
              tip: "Most verbs form the Plusquamperfekt with hatte + participle.", cue: "Warum warst du so hungrig?", cueEnglish: "Why were you so hungry?",
              nudge: "Use hatte… gegessen.", example: "Ich hatte den ganzen Tag nichts gegessen"),
            p("de-gram-perfect-walk", "After we had eaten, we went for a walk", "Nachdem wir gegessen hatten, gingen wir spazieren", ["nachdem", "hatten", "spazieren"],
              tip: "Nachdem takes the Plusquamperfekt, and the verb goes to the end. The main clause follows in the Präteritum.", cue: "Was habt ihr nach dem Essen gemacht?", cueEnglish: "What did you do after the meal?",
              nudge: "Start with Nachdem wir gegessen hatten…", example: "Nachdem wir gegessen hatten, tranken wir Kaffee"),
            p("de-gram-perfect-sleep", "I was tired because I had slept badly", "Ich war müde, weil ich schlecht geschlafen hatte", ["weil", "geschlafen"],
              tip: "In a weil-clause, the conjugated verb goes to the end: weil ich schlecht geschlafen hatte.", cue: "Warum warst du so müde?", cueEnglish: "Why were you so tired?",
              nudge: "Use weil and put hatte last.", example: "Ich war müde, weil ich lange gearbeitet hatte")
          ],
          [
            b("de-gram-perfect-q1", "Hast du den Zug noch bekommen?", "Did you still catch the train?", ["abgefahren"], "Als ich ankam, war der Zug schon abgefahren",
              context: "Anna meets you after your late arrival.", nudge: "Use the earlier past with war.", rephrase: "Als ich ankam, war der Zug schon…", example: "Nein, der Zug war schon abgefahren"),
            b("de-gram-perfect-q2", "Warum warst du so hungrig?", "Why were you so hungry?", ["gegessen"], "Ich hatte vorher nichts gegessen",
              context: "You attack the bread basket the moment you sit down.", nudge: "Use hatte + participle.", rephrase: "Ich hatte vorher nichts…", example: "Ich hatte den ganzen Tag nichts gegessen"),
            b("de-gram-perfect-q3", "Was habt ihr nach dem Essen gemacht?", "What did you do after the meal?", ["spazieren"], "Nachdem wir gegessen hatten, gingen wir spazieren",
              context: "She asks about last Sunday.", nudge: "Use nachdem + Plusquamperfekt.", rephrase: "Nachdem wir gegessen hatten…", example: "Nachdem wir gegessen hatten, gingen wir spazieren")
          ]),

        t("de-gram-relative", "Relative clauses", "🔗",
          "Anna asks you to say which book, friend and neighbor you mean",
          "Das ist der Mann, der neben mir wohnt. Das Buch, das ich gerade lese, ist spannend. Der Freund, den ich besuche, wohnt in Wien. Der Nachbar, dem ich helfe, ist sehr nett.",
          [
            p("de-gram-relative-man", "That's the man who lives next to me", "Das ist der Mann, der neben mir wohnt", ["mann", "wohnt"],
              tip: "The relative pronoun matches the noun's gender: der Mann, der… The verb goes to the end, and a comma sets the clause off.", cue: "Wer ist der Mann dort?", cueEnglish: "Who is the man over there?",
              nudge: "Say der Mann, der…", example: "Das ist die Frau, die neben mir wohnt"),
            p("de-gram-relative-book", "The book I'm reading right now is exciting", "Das Buch, das ich gerade lese, ist spannend", ["buch", "lese", "spannend"],
              tip: "Das Buch is neuter, so the pronoun is das. The clause sits inside the main sentence between commas.", cue: "Was liest du gerade?", cueEnglish: "What are you reading right now?",
              nudge: "Say Das Buch, das ich…", example: "Der Roman, den ich lese, ist spannend"),
            p("de-gram-relative-friend", "The friend I'm visiting lives in Vienna", "Der Freund, den ich besuche, wohnt in Wien", ["freund", "besuche", "wien"],
              tip: "Besuchen takes the Akkusativ, so masculine der becomes den in the relative clause.", cue: "Wen besuchst du am Wochenende?", cueEnglish: "Who are you visiting this weekend?",
              nudge: "Use den for a masculine object.", example: "Die Freundin, die ich besuche, wohnt in Wien"),
            p("de-gram-relative-neighbor", "The neighbor I help is very nice", "Der Nachbar, dem ich helfe, ist sehr nett", ["nachbar", "helfe", "nett"],
              tip: "Helfen takes the Dativ, so the masculine relative pronoun is dem.", cue: "Wem hilfst du?", cueEnglish: "Who do you help?",
              nudge: "Use dem after helfen.", example: "Die Nachbarin, der ich helfe, ist sehr nett")
          ],
          [
            b("de-gram-relative-q1", "Was liest du gerade?", "What are you reading right now?", ["spannend"], "Das Buch, das ich gerade lese, ist spannend",
              context: "Anna sees a paperback sticking out of your bag.", nudge: "Use das for das Buch.", rephrase: "Das Buch, das ich…", example: "Das Buch, das ich gerade lese, ist sehr gut"),
            b("de-gram-relative-q2", "Wen besuchst du am Wochenende?", "Who are you visiting this weekend?", ["besuche"], "Der Freund, den ich besuche, wohnt in Wien",
              context: "She sees a train ticket in your hand.", nudge: "Use den for a masculine object.", rephrase: "Der Freund, den ich…", example: "Der Freund, den ich besuche, wohnt in Wien"),
            b("de-gram-relative-q3", "Wem hilfst du?", "Who do you help?", ["helfe"], "Der Nachbar, dem ich helfe, ist sehr nett",
              context: "She sees you carrying a stranger's shopping bags.", nudge: "Use dem after helfen.", rephrase: "Der Nachbar, dem ich…", example: "Der Nachbar, dem ich helfe, ist alt")
          ]),

        t("de-gram-subj", "Reported speech", "💬",
          "Anna asks what other people told you",
          "Er sagt, er habe keine Zeit. Sie sagte, sie sei krank. Er meinte, sie hätten schon gegessen. Sie sagte, sie komme später.",
          [
            p("de-gram-subj-time", "He says he has no time", "Er sagt, er habe keine Zeit", ["sagt", "habe", "zeit"],
              tip: "Konjunktiv I (er habe, er sei, er komme) marks reported speech, mostly in writing and news.", cue: "Was sagt Tom?", cueEnglish: "What does Tom say?",
              nudge: "Use habe for er in reported speech.", example: "Er sagt, er habe viel zu tun"),
            p("de-gram-subj-sick", "She said she was sick", "Sie sagte, sie sei krank", ["sagte", "sei", "krank"],
              tip: "Sei is the Konjunktiv I of sein. It stays the same for ich, er, sie and es.", cue: "Warum ist Lena nicht gekommen?", cueEnglish: "Why didn't Lena come?",
              nudge: "Say sie sei…", example: "Sie sagte, sie sei müde"),
            p("de-gram-subj-eaten", "He said they had already eaten", "Er meinte, sie hätten schon gegessen", ["meinte", "hatten", "gegessen"],
              tip: "When the Konjunktiv I looks like the normal form (sie haben), use Konjunktiv II instead: sie hätten.", cue: "Warum haben sie nichts bestellt?", cueEnglish: "Why didn't they order anything?",
              nudge: "Use hätten for sie plural.", example: "Er meinte, sie wären schon gegangen"),
            p("de-gram-subj-later", "She said she'd come later", "Sie sagte, sie komme später", ["sagte", "komme", "spater"],
              tip: "Konjunktiv I of kommen is er komme, sie komme. In everyday speech, many people use the normal indicative or würde instead.", cue: "Wann kommt Lena?", cueEnglish: "When is Lena coming?",
              nudge: "Say sie komme…", example: "Sie sagte, sie komme um acht")
          ],
          [
            b("de-gram-subj-q1", "Was sagt Tom?", "What does Tom say?", ["zeit"], "Er sagt, er habe keine Zeit",
              context: "Anna holds up her phone with an unread message.", nudge: "Report it with habe.", rephrase: "Er sagt, er habe…", example: "Er sagt, er habe keine Zeit"),
            b("de-gram-subj-q2", "Warum ist Lena nicht gekommen?", "Why didn't Lena come?", ["sei"], "Sie sagte, sie sei krank",
              context: "An empty chair stands at the table.", nudge: "Use sie sei.", rephrase: "Sie sagte, sie sei…", example: "Sie sagte, sie sei müde"),
            b("de-gram-subj-q3", "Warum haben sie nichts bestellt?", "Why didn't they order anything?", ["gegessen"], "Er meinte, sie hätten schon gegessen",
              context: "Two friends wave from another table.", nudge: "Use hätten for they.", rephrase: "Er meinte, sie hätten…", example: "Er meinte, sie hätten schon gegessen")
          ]),

        t("de-gram-passive", "The passive", "🏗️",
          "Anna points out how things are made and built around you",
          "Hier wird viel gebaut. Das Brot wird jeden Morgen frisch gebacken. Die Kirche wurde vor dreihundert Jahren gebaut. Das Auto wird gerade repariert.",
          [
            p("de-gram-passive-build", "A lot is being built here", "Hier wird viel gebaut", ["wird", "gebaut"],
              tip: "Passiv is werden + participle. You need no subject: Hier wird gebaut means building is going on.", cue: "Was ist hier los?", cueEnglish: "What's going on here?",
              nudge: "Use wird… gebaut.", example: "Hier wird eine Straße gebaut"),
            p("de-gram-passive-bread", "The bread is baked fresh every morning", "Das Brot wird jeden Morgen frisch gebacken", ["brot", "gebacken"],
              tip: "Present passive: wird gebacken. Von + Dativ names who does it, if needed.", cue: "Woher kommt das Brot?", cueEnglish: "Where does the bread come from?",
              nudge: "Say wird… gebacken.", example: "Das Brot wird in der Bäckerei gebacken"),
            p("de-gram-passive-church", "The church was built three hundred years ago", "Die Kirche wurde vor dreihundert Jahren gebaut", ["kirche", "wurde", "jahren"],
              tip: "Wurde + participle is the Präteritum passive, often used for history. Vor + Dativ means ago.", cue: "Wie alt ist die Kirche?", cueEnglish: "How old is the church?",
              nudge: "Use wurde… gebaut.", example: "Das Rathaus wurde vor fünfzig Jahren gebaut"),
            p("de-gram-passive-car", "The car is being repaired right now", "Das Auto wird gerade repariert", ["auto", "repariert"],
              tip: "Wird repariert is a process. Ist repariert describes the finished state.", cue: "Wo ist dein Auto?", cueEnglish: "Where is your car?",
              nudge: "Say wird gerade repariert.", example: "Mein Fahrrad wird gerade repariert")
          ],
          [
            b("de-gram-passive-q1", "Was ist hier los?", "What's going on here?", ["gebaut"], "Hier wird viel gebaut",
              context: "Cranes tower over the square.", nudge: "Use werden + participle.", rephrase: "Hier wird viel…", example: "Hier wird gebaut"),
            b("de-gram-passive-q2", "Woher kommt das Brot?", "Where does the bread come from?", ["gebacken"], "Das Brot wird jeden Morgen frisch gebacken",
              context: "Warm loaves sit in a basket on the counter.", nudge: "Use wird… gebacken.", rephrase: "Das Brot wird jeden Morgen…", example: "Es wird jeden Morgen gebacken"),
            b("de-gram-passive-q3", "Wie alt ist die Kirche?", "How old is the church?", ["jahren"], "Die Kirche wurde vor dreihundert Jahren gebaut",
              context: "You both stand in front of a dark stone tower.", nudge: "Use wurde for history.", rephrase: "Die Kirche wurde vor dreihundert…", example: "Sie wurde vor dreihundert Jahren gebaut")
          ]),

        // MARK: Language and culture (lang)

        t("de-lang-world", "German in the world", "🌍",
          "Anna asks where German is spoken and where words come from",
          "Deutsch wird in mehreren Ländern gesprochen. Viele Wörter kommen aus dem Lateinischen. Jede Region hat ihren eigenen Dialekt. Denglisch ist eine Mischung aus Deutsch und Englisch.",
          [
            p("de-lang-world-countries", "German is spoken in several countries", "Deutsch wird in mehreren Ländern gesprochen", ["deutsch", "gesprochen"],
              tip: "Wird gesprochen is the passive: is spoken. Germany, Austria, Switzerland and more.", cue: "Wo spricht man Deutsch?", cueEnglish: "Where do people speak German?",
              nudge: "Use wird gesprochen.", example: "Deutsch wird auch in Österreich gesprochen"),
            p("de-lang-world-latin", "Many words come from Latin", "Viele Wörter kommen aus dem Lateinischen", ["worter", "lateinischen"],
              tip: "Aus always takes the Dativ: aus dem Lateinischen. A language name used as a noun takes das.", cue: "Woher kommen viele Wörter?", cueEnglish: "Where do many words come from?",
              nudge: "Say aus dem…", example: "Viele Wörter kommen aus dem Englischen"),
            p("de-lang-world-dialect", "Every region has its own dialect", "Jede Region hat ihren eigenen Dialekt", ["region", "dialekt"],
              tip: "Ihren eigenen Dialekt is the Akkusativ masculine, because Dialekt is masculine.", cue: "Sprechen alle gleich?", cueEnglish: "Does everyone speak the same?",
              nudge: "Say jede Region hat…", example: "In Bayern spricht man einen anderen Dialekt"),
            p("de-lang-world-denglisch", "Denglisch is a mix of German and English", "Denglisch ist eine Mischung aus Deutsch und Englisch", ["denglisch", "mischung"],
              tip: "Eine Mischung aus… means a mix of…", cue: "Was ist Denglisch?", cueEnglish: "What is Denglisch?",
              nudge: "Use eine Mischung aus…", example: "Ich sage manchmal Meeting statt Besprechung")
          ],
          [
            b("de-lang-world-q1", "Wo spricht man Deutsch?", "Where do people speak German?", ["gesprochen"], "Deutsch wird in mehreren Ländern gesprochen",
              context: "Anna points to a map with three colored countries.", nudge: "Use the passive.", rephrase: "Deutsch wird in… gesprochen.", example: "Deutsch wird in vielen Ländern gesprochen"),
            b("de-lang-world-q2", "Woher kommen viele Wörter?", "Where do many words come from?", ["lateinischen"], "Viele Wörter kommen aus dem Lateinischen",
              context: "She is reading the origin of a word in a dictionary.", nudge: "Say aus dem…", rephrase: "Viele Wörter kommen aus dem…", example: "Viele Wörter kommen aus dem Lateinischen"),
            b("de-lang-world-q3", "Was ist Denglisch?", "What is Denglisch?", ["mischung"], "Denglisch ist eine Mischung aus Deutsch und Englisch",
              context: "A poster in the window says Sale and Rabatt on the same line.", nudge: "Say it is a mix.", rephrase: "Denglisch ist eine…", example: "Es ist eine Mischung aus zwei Sprachen")
          ]),

        t("de-lang-customs", "Customs and celebrations", "🎊",
          "Anna asks which holidays you celebrate",
          "Man feiert Weihnachten am Heiligabend. Es gibt Plätzchen und Glühwein. Ich liebe die Adventszeit. Meine Familie backt jedes Jahr Stollen.",
          [
            p("de-lang-customs-xmas", "People celebrate Christmas on Christmas Eve", "Man feiert Weihnachten am Heiligabend", ["feiert", "heiligabend"],
              tip: "Man means people in general. The main German Christmas celebration is on the evening of 24 December, Heiligabend.", cue: "Welche Feste gibt es in deinem Land?", cueEnglish: "What holidays are there in your country?",
              nudge: "Start with Man feiert…", example: "Man feiert Ostern im Frühling"),
            p("de-lang-customs-food", "There are cookies and mulled wine", "Es gibt Plätzchen und Glühwein", ["platzchen", "gluhwein"],
              tip: "Plätzchen are Christmas cookies. Glühwein is hot spiced wine from the Christmas markets.", cue: "Was gibt es auf dem Weihnachtsmarkt?", cueEnglish: "What is there at the Christmas market?",
              nudge: "Use es gibt.", example: "Es gibt auch gebrannte Mandeln"),
            p("de-lang-customs-advent", "I love Advent", "Ich liebe die Adventszeit", ["liebe", "adventszeit"],
              tip: "The Adventszeit is the four weeks before Christmas, with candles and calendars.", cue: "Was ist deine Lieblingszeit im Jahr?", cueEnglish: "What is your favorite time of the year?",
              nudge: "Say Ich liebe die…", example: "Ich liebe den Herbst"),
            p("de-lang-customs-stollen", "My family bakes Stollen every year", "Meine Familie backt jedes Jahr Stollen", ["familie", "backt", "stollen"],
              tip: "Stollen is a dense Christmas bread with dried fruit. Jedes Jahr means every year.", cue: "Was backt ihr zu Weihnachten?", cueEnglish: "What do you bake at Christmas?",
              nudge: "Say what your family bakes.", example: "Meine Oma backt Plätzchen")
          ],
          [
            b("de-lang-customs-q1", "Welche Feste gibt es in deinem Land?", "What holidays are there in your country?", ["weihnachten"], "Man feiert Weihnachten am Heiligabend",
              context: "Lights are strung across the market square.", nudge: "Say which holiday people celebrate.", rephrase: "Man feiert… am…", example: "Man feiert Weihnachten"),
            b("de-lang-customs-q2", "Was ist deine Lieblingszeit im Jahr?", "What is your favorite time of the year?", ["adventszeit"], "Ich liebe die Adventszeit",
              context: "She lights a candle on the table.", nudge: "Name the season.", rephrase: "Ich liebe die…", example: "Ich liebe die Adventszeit"),
            b("de-lang-customs-q3", "Was backt ihr zu Weihnachten?", "What do you bake at Christmas?", ["stollen"], "Meine Familie backt jedes Jahr Stollen",
              context: "A bakery window is full of golden loaves.", nudge: "Say what your family bakes.", rephrase: "Meine Familie backt…", example: "Wir backen Stollen")
          ]),

        t("de-lang-register", "Formal or casual", "🗣️",
          "Anna asks you to switch between Sie and du",
          "Dürfte ich Sie etwas fragen? Entschuldigung, wo ist die Toilette? Hey, wie geht's dir? Vielen Dank für Ihre Zeit.",
          [
            p("de-lang-reg-polite", "May I ask you something?", "Dürfte ich Sie etwas fragen?", ["durfte", "sie", "fragen"],
              tip: "Dürfte ich is very polite. Sie with a capital S is the formal you, for strangers, shopkeepers and older people.", cue: "Vor dir steht eine ältere Dame. Wie sprichst du sie an?", cueEnglish: "An older woman is standing in front of you. How do you address her?",
              nudge: "Use dürfte ich and Sie.", example: "Könnte ich Sie kurz etwas fragen?"),
            p("de-lang-reg-excuse", "Excuse me, where is the restroom?", "Entschuldigung, wo ist die Toilette?", ["entschuldigung", "toilette"],
              tip: "Entschuldigung gets someone's attention politely. It works with both Sie and du.", cue: "Guten Tag, kann ich Ihnen helfen?", cueEnglish: "Hello, can I help you?",
              nudge: "Start with Entschuldigung.", example: "Entschuldigung, wo ist der Bahnhof?"),
            p("de-lang-reg-casual", "Hey, how are you?", "Hey, wie geht's dir?", ["hey", "dir"],
              tip: "Wie geht's dir? is for friends. With a stranger you say Wie geht es Ihnen?", cue: "Da kommt Jonas, dein Freund. Was sagst du?", cueEnglish: "Here comes your friend Jonas. What do you say?",
              nudge: "Keep it casual with dir.", example: "Hallo, wie geht's dir?"),
            p("de-lang-reg-thanks", "Thank you very much for your time", "Vielen Dank für Ihre Zeit", ["vielen", "ihre", "zeit"],
              tip: "Ihre with a capital I is the formal your. Für takes the Akkusativ.", cue: "Das war alles für heute.", cueEnglish: "That is all for today.",
              nudge: "Use vielen Dank and Ihre.", example: "Vielen Dank für Ihre Hilfe")
          ],
          [
            b("de-lang-reg-q1", "Guten Tag, kann ich Ihnen helfen?", "Hello, can I help you?", ["toilette"], "Entschuldigung, wo ist die Toilette?",
              context: "You walk up to a shopkeeper.", nudge: "Get her attention politely, then ask where the restroom is.", rephrase: "Entschuldigung, wo ist die…", example: "Entschuldigung, wo ist die Toilette, bitte?"),
            b("de-lang-reg-q2", "Vor dir steht eine ältere Dame. Wie sprichst du sie an?", "An older woman is standing in front of you. How do you address her?", ["durfte"], "Dürfte ich Sie etwas fragen?",
              context: "Anna nudges you to try the formal register.", nudge: "Use the formal Sie and a polite verb.", rephrase: "Dürfte ich Sie…", example: "Dürfte ich Sie etwas fragen?"),
            b("de-lang-reg-q3", "Da kommt Jonas, dein Freund. Was sagst du?", "Here comes your friend Jonas. What do you say?", ["hey"], "Hey, wie geht's dir?",
              context: "Now the opposite: a friend your age.", nudge: "Keep it casual with du.", rephrase: "Hey, wie geht's…", example: "Hey, wie geht's dir?")
          ]),

        // MARK: Art and creativity (art)

        t("de-art-visual", "Murals and painting", "🎨",
          "Anna shows you a mural and asks what it means",
          "Dieses Wandbild erzählt die Geschichte des Viertels. Der Künstler benutzt kräftige Farben. Mich beeindrucken besonders die Details. Kunst spiegelt die Gesellschaft wider.",
          [
            p("de-art-visual-story", "This mural tells the story of the neighborhood", "Dieses Wandbild erzählt die Geschichte des Viertels", ["wandbild", "geschichte"],
              tip: "Des Viertels is the Genitiv, of the neighborhood. Masculine and neuter nouns add -s.", cue: "Was siehst du auf diesem Wandbild?", cueEnglish: "What do you see in this mural?",
              nudge: "Say Dieses Wandbild erzählt…", example: "Dieses Wandbild zeigt das Leben im Viertel"),
            p("de-art-visual-colors", "The artist uses bold colors", "Der Künstler benutzt kräftige Farben", ["kunstler", "kraftige", "farben"],
              tip: "Kräftig means strong or bold. Without an article, a plural adjective ends in -e: kräftige Farben.", cue: "Gefällt dir der Stil?", cueEnglish: "Do you like the style?",
              nudge: "Mention the colors.", example: "Der Künstler benutzt helle Farben"),
            p("de-art-visual-detail", "The details impress me especially", "Mich beeindrucken besonders die Details", ["beeindrucken", "details"],
              tip: "Beeindrucken takes an Akkusativ object: mich. The subject is plural, die Details, so the verb is beeindrucken.", cue: "Was fällt dir daran besonders auf?", cueEnglish: "What stands out to you about it?",
              nudge: "Start with Mich beeindrucken…", example: "Mich beeindruckt der Stil"),
            p("de-art-visual-reflect", "Art reflects society", "Kunst spiegelt die Gesellschaft wider", ["kunst", "spiegelt", "wider"],
              tip: "Widerspiegeln is separable: Kunst spiegelt… wider, with wider at the end.", cue: "Warum ist Kunst wichtig?", cueEnglish: "Why is art important?",
              nudge: "Put wider at the end.", example: "Kunst zeigt, wie Menschen leben")
          ],
          [
            b("de-art-visual-q1", "Was siehst du auf diesem Wandbild?", "What do you see in this mural?", ["geschichte"], "Dieses Wandbild erzählt die Geschichte des Viertels",
              context: "You stand before a huge painted wall.", nudge: "Say what the mural tells.", rephrase: "Dieses Wandbild erzählt…", example: "Dieses Wandbild erzählt eine Geschichte"),
            b("de-art-visual-q2", "Gefällt dir der Stil?", "Do you like the style?", ["farben"], "Der Künstler benutzt kräftige Farben",
              context: "Red and yellow cover the whole wall.", nudge: "Talk about the colors.", rephrase: "Der Künstler benutzt…", example: "Ja, der Künstler benutzt kräftige Farben"),
            b("de-art-visual-q3", "Warum ist Kunst wichtig?", "Why is art important?", ["spiegelt"], "Kunst spiegelt die Gesellschaft wider",
              context: "Anna looks at the passers-by in front of the wall.", nudge: "Use spiegelt… wider.", rephrase: "Kunst spiegelt die Gesellschaft…", example: "Kunst spiegelt die Gesellschaft wider")
          ]),

        t("de-art-music", "Music and dance", "💃",
          "Anna asks what music moves you",
          "Ich höre gern klassische Musik. Beethoven wurde in Bonn geboren. Am Wochenende gehe ich oft auf Konzerte. Ich spiele seit zehn Jahren Gitarre.",
          [
            p("de-art-music-classic", "I like listening to classical music", "Ich höre gern klassische Musik", ["hore", "klassische", "musik"],
              tip: "Gern after the verb means like to. Klassische ends in -e because Musik is feminine and has no article.", cue: "Welche Musik hörst du?", cueEnglish: "What music do you listen to?",
              nudge: "Say Ich höre gern…", example: "Ich höre gern Jazz"),
            p("de-art-music-beethoven", "Beethoven was born in Bonn", "Beethoven wurde in Bonn geboren", ["beethoven", "bonn", "geboren"],
              tip: "Wurde geboren means was born. It is a passive form of the Präteritum.", cue: "Wo wurde Beethoven geboren?", cueEnglish: "Where was Beethoven born?",
              nudge: "Say wurde… geboren.", example: "Mozart wurde in Salzburg geboren"),
            p("de-art-music-concerts", "On weekends I often go to concerts", "Am Wochenende gehe ich oft auf Konzerte", ["wochenende", "konzerte"],
              tip: "Am Wochenende means on the weekend. The verb stays second, so gehe comes before ich.", cue: "Gehst du oft aus?", cueEnglish: "Do you often go out?",
              nudge: "Start with Am Wochenende.", example: "Am Wochenende gehe ich gern tanzen"),
            p("de-art-music-guitar", "I've been playing guitar for ten years", "Ich spiele seit zehn Jahren Gitarre", ["spiele", "seit", "gitarre"],
              tip: "Seit + Dativ with the present tense is for something that is still going on: seit zehn Jahren.", cue: "Spielst du ein Instrument?", cueEnglish: "Do you play an instrument?",
              nudge: "Use seit with the present tense.", example: "Ich spiele seit fünf Jahren Klavier")
          ],
          [
            b("de-art-music-q1", "Welche Musik hörst du?", "What music do you listen to?", ["klassische"], "Ich höre gern klassische Musik",
              context: "A street violinist plays near the café.", nudge: "Say what you listen to.", rephrase: "Ich höre gern…", example: "Ich höre gern klassische Musik"),
            b("de-art-music-q2", "Wo wurde Beethoven geboren?", "Where was Beethoven born?", ["bonn"], "Beethoven wurde in Bonn geboren",
              context: "A poster announces a Beethoven concert.", nudge: "Use wurde… geboren.", rephrase: "Beethoven wurde in… geboren.", example: "In Bonn"),
            b("de-art-music-q3", "Spielst du ein Instrument?", "Do you play an instrument?", ["gitarre"], "Ich spiele seit zehn Jahren Gitarre",
              context: "She sees a guitar case in the hallway.", nudge: "Use seit with the present tense.", rephrase: "Ich spiele seit… Jahren…", example: "Ich spiele Gitarre")
          ]),

        t("de-art-architecture", "Architecture", "🏛️",
          "Anna walks you past old buildings and asks what you notice",
          "Die Kirche ist älter als der Marktplatz. Das Gebäude hat Balkone aus Eisen. Der Dom ist das schönste Gebäude der Stadt. Die Fachwerkhäuser sind so bunt wie Blumen.",
          [
            p("de-art-arch-older", "The church is older than the market square", "Die Kirche ist älter als der Marktplatz", ["kirche", "alter", "als"],
              tip: "Komparativ + als compares two things. Alt becomes älter with an umlaut.", cue: "Was ist älter, die Kirche oder der Marktplatz?", cueEnglish: "Which is older, the church or the market square?",
              nudge: "Say älter als…", example: "Der Dom ist älter als das Rathaus"),
            p("de-art-arch-balconies", "The building has iron balconies", "Das Gebäude hat Balkone aus Eisen", ["gebaude", "balkone", "eisen"],
              tip: "Aus names the material and takes the Dativ: aus Eisen, aus Holz, aus Stein.", cue: "Was hat das Gebäude?", cueEnglish: "What does the building have?",
              nudge: "Say what it has, then aus…", example: "Das Haus hat Fenster aus Holz"),
            p("de-art-arch-dom", "The cathedral is the most beautiful building in town", "Der Dom ist das schönste Gebäude der Stadt", ["dom", "schonste"],
              tip: "Superlativ before a noun: das schönste Gebäude. Der Stadt is the Genitiv.", cue: "Was gefällt dir hier am besten?", cueEnglish: "What do you like best here?",
              nudge: "Use das schönste.", example: "Das Rathaus ist das älteste Gebäude der Stadt"),
            p("de-art-arch-timber", "The half-timbered houses are as colorful as flowers", "Die Fachwerkhäuser sind so bunt wie Blumen", ["fachwerkhauser", "bunt", "blumen"],
              tip: "Fachwerk is timber framing with a visible pattern of beams. So … wie means as … as.", cue: "Wie sehen die Häuser hier aus?", cueEnglish: "What do the houses here look like?",
              nudge: "Use so bunt wie…", example: "Die Häuser sind so bunt wie ein Regenbogen")
          ],
          [
            b("de-art-arch-q1", "Was ist älter, die Kirche oder der Marktplatz?", "Which is older, the church or the market square?", ["als"], "Die Kirche ist älter als der Marktplatz",
              context: "You walk across a cobbled square.", nudge: "Compare with älter als.", rephrase: "Die Kirche ist älter…", example: "Die Kirche ist älter als der Platz"),
            b("de-art-arch-q2", "Was hat das Gebäude?", "What does the building have?", ["balkone"], "Das Gebäude hat Balkone aus Eisen",
              context: "She points up at a decorated façade.", nudge: "Say what you see, and the material.", rephrase: "Das Gebäude hat…", example: "Es hat Balkone"),
            b("de-art-arch-q3", "Was gefällt dir hier am besten?", "What do you like best here?", ["schonste"], "Der Dom ist das schönste Gebäude der Stadt",
              context: "The cathedral towers over the roofs.", nudge: "Use the Superlativ.", rephrase: "Der Dom ist das schönste…", example: "Der Dom ist das schönste Gebäude")
          ]),

        t("de-art-fashion", "Fashion and style", "👗",
          "Anna compliments your outfit and asks what it says about you",
          "Kleidung sagt viel über einen Menschen aus. Ich trage am liebsten dunkle Farben. Was du trägst, ist sehr elegant. Ich habe diese Jacke auf dem Flohmarkt gekauft.",
          [
            p("de-art-fash-clothes", "Clothes say a lot about a person", "Kleidung sagt viel über einen Menschen aus", ["kleidung", "menschen"],
              tip: "Aussagen über + Akkusativ means to say something about. Aus goes at the end. Mensch adds -en: einen Menschen.", cue: "Was sagt deine Kleidung über dich?", cueEnglish: "What does your clothing say about you?",
              nudge: "Use sagt… aus.", example: "Kleidung zeigt, wer man ist"),
            p("de-art-fash-dark", "I like wearing dark colors best", "Ich trage am liebsten dunkle Farben", ["trage", "dunkle"],
              tip: "Am liebsten means most of all. Tragen means to wear.", cue: "Welche Farben magst du?", cueEnglish: "Which colors do you like?",
              nudge: "Start with Ich trage am liebsten…", example: "Ich trage am liebsten helle Farben"),
            p("de-art-fash-elegant", "What you're wearing is very elegant", "Was du trägst, ist sehr elegant", ["tragst", "elegant"],
              tip: "Was means what, the thing that. The verb of the was-clause goes last, and a comma follows.", cue: "Anna trägt einen eleganten Mantel. Was sagst du zu ihr?", cueEnglish: "Anna is wearing an elegant coat. What do you say to her?",
              nudge: "Say Was du trägst…", example: "Dein Mantel ist sehr elegant"),
            p("de-art-fash-bought", "I bought this jacket at the flea market", "Ich habe diese Jacke auf dem Flohmarkt gekauft", ["jacke", "flohmarkt", "gekauft"],
              tip: "Perfekt: habe… gekauft, with the participle last. Auf dem Flohmarkt tells where, so it is Dativ.", cue: "Wo hast du die Jacke gekauft?", cueEnglish: "Where did you buy the jacket?",
              nudge: "Use habe… gekauft.", example: "Ich habe sie im Second-Hand-Laden gekauft")
          ],
          [
            b("de-art-fash-q1", "Was sagt deine Kleidung über dich?", "What does your clothing say about you?", ["menschen"], "Kleidung sagt viel über einen Menschen aus",
              context: "Anna looks at your scarf and boots.", nudge: "Answer in general terms.", rephrase: "Kleidung sagt viel über… aus.", example: "Kleidung sagt viel über einen Menschen aus"),
            b("de-art-fash-q2", "Welche Farben magst du?", "Which colors do you like?", ["dunkle"], "Ich trage am liebsten dunkle Farben",
              context: "She holds two scarves, one bright, one dark.", nudge: "Use am liebsten.", rephrase: "Ich trage am liebsten…", example: "Ich trage am liebsten dunkle Farben"),
            b("de-art-fash-q3", "Wo hast du die Jacke gekauft?", "Where did you buy the jacket?", ["flohmarkt"], "Ich habe diese Jacke auf dem Flohmarkt gekauft",
              context: "She admires the cut of your jacket.", nudge: "Use the Perfekt.", rephrase: "Ich habe diese Jacke auf dem… gekauft.", example: "Ich habe sie auf dem Flohmarkt gekauft")
          ]),

        // MARK: Science and technology (sci)

        t("de-sci-phone", "My phone and me", "📱",
          "Anna asks how much you depend on your phone",
          "Ich benutze mein Handy für alles. Ich verbringe viel Zeit in den sozialen Medien. Es hilft mir, mit meiner Familie zu sprechen. Es ist ein nützliches Werkzeug.",
          [
            p("de-sci-phone-everything", "I use my phone for everything", "Ich benutze mein Handy für alles", ["benutze", "handy", "alles"],
              tip: "Handy is what Germans call a mobile phone. Für takes the Akkusativ.", cue: "Wofür benutzt du dein Handy?", cueEnglish: "What do you use your phone for?",
              nudge: "Say Ich benutze… für…", example: "Ich benutze mein Handy für Nachrichten"),
            p("de-sci-phone-time", "I spend a lot of time on social media", "Ich verbringe viel Zeit in den sozialen Medien", ["verbringe", "zeit", "medien"],
              tip: "In den sozialen Medien is Dativ plural, so the adjective and noun get -n.", cue: "Wie viel Zeit verbringst du am Handy?", cueEnglish: "How much time do you spend on your phone?",
              nudge: "Use verbringen.", example: "Ich verbringe zu viel Zeit online"),
            p("de-sci-phone-family", "It helps me talk to my family", "Es hilft mir, mit meiner Familie zu sprechen", ["hilft", "familie", "sprechen"],
              tip: "Helfen takes the Dativ: mir. Zu + infinitive goes at the end, after a comma.", cue: "Hilft dir das Handy?", cueEnglish: "Does your phone help you?",
              nudge: "Say es hilft mir, … zu…", example: "Es hilft mir, Freunde zu sehen"),
            p("de-sci-phone-tool", "It's a useful tool", "Es ist ein nützliches Werkzeug", ["nutzliches", "werkzeug"],
              tip: "Ein nützliches Werkzeug: after ein, a neuter noun's adjective ends in -es.", cue: "Ist das Handy nützlich?", cueEnglish: "Is the phone useful?",
              nudge: "Use ein nützliches Werkzeug.", example: "Es ist ein praktisches Werkzeug")
          ],
          [
            b("de-sci-phone-q1", "Wofür benutzt du dein Handy?", "What do you use your phone for?", ["alles"], "Ich benutze mein Handy für alles",
              context: "Her phone buzzes next to the cups.", nudge: "Use für.", rephrase: "Ich benutze mein Handy für…", example: "Ich benutze es für alles"),
            b("de-sci-phone-q2", "Wie viel Zeit verbringst du am Handy?", "How much time do you spend on your phone?", ["medien"], "Ich verbringe viel Zeit in den sozialen Medien",
              context: "She puts her phone face down.", nudge: "Say where you spend time.", rephrase: "Ich verbringe viel Zeit in den…", example: "Ich verbringe viel Zeit online"),
            b("de-sci-phone-q3", "Hilft dir das Handy?", "Does your phone help you?", ["familie"], "Es hilft mir, mit meiner Familie zu sprechen",
              context: "A video call from home lights up the screen.", nudge: "Use helfen with the Dativ.", rephrase: "Es hilft mir, mit meiner Familie…", example: "Ja, es hilft mir, mit meiner Familie zu sprechen")
          ]),

        t("de-sci-innov", "Innovation", "🔬",
          "Anna tells you about a discovery in the news",
          "Forscher haben einen neuen Impfstoff entwickelt. Künstliche Intelligenz verändert die Arbeitswelt. Das ist ein wichtiger Fortschritt. Ich glaube, in Zukunft wird alles noch schneller gehen.",
          [
            p("de-sci-innov-vaccine", "Researchers have developed a new vaccine", "Forscher haben einen neuen Impfstoff entwickelt", ["forscher", "impfstoff", "entwickelt"],
              tip: "Perfekt of entwickeln: haben + entwickelt. No ge- is added because of the prefix ent-.", cue: "Was stand in den Nachrichten?", cueEnglish: "What was in the news?",
              nudge: "Use haben + entwickelt.", example: "Forscher haben ein neues Medikament entdeckt"),
            p("de-sci-innov-ai", "Artificial intelligence is changing the world of work", "Künstliche Intelligenz verändert die Arbeitswelt", ["kunstliche", "intelligenz", "verandert"],
              tip: "In German, KI stands for künstliche Intelligenz. Verändern means to change.", cue: "Was verändert die Arbeit?", cueEnglish: "What is changing work?",
              nudge: "Say künstliche Intelligenz.", example: "Die Technik verändert unser Leben"),
            p("de-sci-innov-progress", "That is an important step forward", "Das ist ein wichtiger Fortschritt", ["wichtiger", "fortschritt"],
              tip: "Der Fortschritt is masculine, so after ein the adjective ends in -er.", cue: "Was hältst du davon?", cueEnglish: "What do you think of that?",
              nudge: "Say ein wichtiger…", example: "Das ist ein großer Fortschritt"),
            p("de-sci-innov-future", "I think everything will go even faster in the future", "Ich glaube, in Zukunft wird alles noch schneller gehen", ["glaube", "zukunft", "schneller"],
              tip: "Werden + infinitive forms the future. After glauben, a clause without dass keeps normal verb-second order.", cue: "Wie wird die Zukunft?", cueEnglish: "What will the future be like?",
              nudge: "Use werden + infinitive.", example: "Ich glaube, die Welt wird sich schnell verändern")
          ],
          [
            b("de-sci-innov-q1", "Was stand in den Nachrichten?", "What was in the news?", ["impfstoff"], "Forscher haben einen neuen Impfstoff entwickelt",
              context: "Anna taps a headline on her tablet.", nudge: "Use the Perfekt.", rephrase: "Forscher haben einen neuen… entwickelt.", example: "Forscher haben einen neuen Impfstoff entwickelt"),
            b("de-sci-innov-q2", "Was verändert die Arbeit?", "What is changing work?", ["intelligenz"], "Künstliche Intelligenz verändert die Arbeitswelt",
              context: "She talks about her office.", nudge: "Say what changes the workplace.", rephrase: "Künstliche… verändert die Arbeitswelt.", example: "Künstliche Intelligenz"),
            b("de-sci-innov-q3", "Wie wird die Zukunft?", "What will the future be like?", ["schneller"], "Ich glaube, in Zukunft wird alles noch schneller gehen",
              context: "She looks out at fast trains on the horizon.", nudge: "Use werden + infinitive.", rephrase: "Ich glaube, in Zukunft wird alles noch…", example: "Ich glaube, alles wird schneller")
          ]),

        t("de-sci-everyday", "Science in daily life", "🧪",
          "Anna asks what science you notice at home",
          "Die Wissenschaft steckt in der Küche. Wenn es warm ist, verdunstet das Wasser schneller. Solarzellen sparen Strom und Geld. Ich lerne mit einer App.",
          [
            p("de-sci-everyday-kitchen", "Science is in the kitchen", "Die Wissenschaft steckt in der Küche", ["wissenschaft", "kuche"],
              tip: "In etwas stecken means to be hidden in it. In der Küche is Dativ, because it tells where.", cue: "Wo siehst du Wissenschaft im Alltag?", cueEnglish: "Where do you see science in everyday life?",
              nudge: "Say in der Küche.", example: "Wissenschaft steckt in jedem Kochrezept"),
            p("de-sci-everyday-water", "When it's warm, water evaporates faster", "Wenn es warm ist, verdunstet das Wasser schneller", ["warm", "verdunstet"],
              tip: "After a wenn-clause, the main clause starts with the verb: …, verdunstet das Wasser.", cue: "Was passiert mit Wasser, wenn es warm ist?", cueEnglish: "What happens to water when it's warm?",
              nudge: "Start with Wenn es warm ist…", example: "Wenn es kalt ist, gefriert das Wasser"),
            p("de-sci-everyday-solar", "Solar panels save electricity and money", "Solarzellen sparen Strom und Geld", ["solarzellen", "strom", "geld"],
              tip: "Der Strom is electricity. Sparen means to save.", cue: "Was bringt Solarenergie?", cueEnglish: "What does solar energy bring?",
              nudge: "Use sparen.", example: "Solarzellen sparen auch Energie"),
            p("de-sci-everyday-app", "I learn with an app", "Ich lerne mit einer App", ["lerne", "app"],
              tip: "Mit takes the Dativ: mit einer App.", cue: "Wie lernst du Deutsch?", cueEnglish: "How do you learn German?",
              nudge: "Use mit + Dativ.", example: "Ich lerne mit einem Buch")
          ],
          [
            b("de-sci-everyday-q1", "Wo siehst du Wissenschaft im Alltag?", "Where do you see science in everyday life?", ["kuche"], "Die Wissenschaft steckt in der Küche",
              context: "A pot of water boils on the stove behind you.", nudge: "Name the room.", rephrase: "Die Wissenschaft steckt in der…", example: "Die Wissenschaft steckt in der Küche"),
            b("de-sci-everyday-q2", "Was passiert mit Wasser, wenn es warm ist?", "What happens to water when it's warm?", ["verdunstet"], "Wenn es warm ist, verdunstet das Wasser schneller",
              context: "A puddle shrinks on the sunny pavement.", nudge: "Say it evaporates.", rephrase: "Wenn es warm ist, verdunstet…", example: "Das Wasser verdunstet"),
            b("de-sci-everyday-q3", "Was bringt Solarenergie?", "What does solar energy bring?", ["geld"], "Solarzellen sparen Strom und Geld",
              context: "Panels glint on a neighboring roof.", nudge: "Say what solar panels save.", rephrase: "Solarzellen sparen…", example: "Sie sparen Geld")
          ]),

        t("de-sci-impact", "Impact on society", "⚖️",
          "Anna asks whether technology helps or hurts",
          "Technik schafft Arbeitsplätze, aber sie vernichtet auch einige. Ich finde Technik nützlich, aber es gibt Risiken. Junge Leute sitzen viel vor dem Bildschirm. Soziale Medien sollten reguliert werden.",
          [
            p("de-sci-impact-jobs", "Technology creates jobs, but it also destroys some", "Technik schafft Arbeitsplätze, aber sie vernichtet auch einige", ["technik", "arbeitsplatze", "vernichtet"],
              tip: "Einige means some of them. It stands in for Arbeitsplätze, so you don't repeat the noun.", cue: "Hilft Technik oder schadet sie?", cueEnglish: "Does technology help or hurt?",
              nudge: "Use schafft and vernichtet.", example: "Technik schafft neue Berufe"),
            p("de-sci-impact-risks", "I find technology useful, but there are risks", "Ich finde Technik nützlich, aber es gibt Risiken", ["finde", "nutzlich", "risiken"],
              tip: "Aber starts a new main clause, so the word order stays normal: es gibt Risiken.", cue: "Findest du Technik gut oder schlecht?", cueEnglish: "Do you find technology good or bad?",
              nudge: "Say finden + adjective.", example: "Ich finde Technik wichtig, aber gefährlich"),
            p("de-sci-impact-screen", "Young people sit in front of a screen a lot", "Junge Leute sitzen viel vor dem Bildschirm", ["junge", "leute", "bildschirm"],
              tip: "Vor + Dativ tells where: vor dem Bildschirm. Junge Leute has no article, so the adjective ends in -e.", cue: "Wie nutzen junge Leute Technik?", cueEnglish: "How do young people use technology?",
              nudge: "Say vor dem Bildschirm.", example: "Junge Leute spielen viel am Computer"),
            p("de-sci-impact-regulate", "Social media should be regulated", "Soziale Medien sollten reguliert werden", ["medien", "sollten", "reguliert"],
              tip: "Passive with a modal verb: sollten + participle + werden at the end.", cue: "Was sollte sich ändern?", cueEnglish: "What should change?",
              nudge: "Use sollten… werden.", example: "Kinder sollten besser geschützt werden")
          ],
          [
            b("de-sci-impact-q1", "Hilft Technik oder schadet sie?", "Does technology help or hurt?", ["arbeitsplatze"], "Technik schafft Arbeitsplätze, aber sie vernichtet auch einige",
              context: "A robot arm assembles cars on the TV in the café.", nudge: "Say it creates and destroys jobs.", rephrase: "Technik schafft Arbeitsplätze, aber…", example: "Technik schafft Arbeitsplätze"),
            b("de-sci-impact-q2", "Findest du Technik gut oder schlecht?", "Do you find technology good or bad?", ["risiken", "nutzlich"], "Ich finde Technik nützlich, aber es gibt Risiken",
              context: "Anna pauses mid-sentence, waiting for your view.", nudge: "Give both sides.", rephrase: "Ich finde Technik…, aber…", example: "Ich finde Technik nützlich"),
            b("de-sci-impact-q3", "Was sollte sich ändern?", "What should change?", ["reguliert"], "Soziale Medien sollten reguliert werden",
              context: "She reads a news piece about teenagers online.", nudge: "Use the passive with sollten.", rephrase: "Soziale Medien sollten… werden.", example: "Soziale Medien sollten reguliert werden")
          ]),

        // MARK: Contemporary life (cont)

        t("de-cont-career", "Career plans", "🎯",
          "Anna asks what you studied, did, and want to do",
          "Ich möchte Informatik studieren. Ich habe zwei Jahre in einem Büro gearbeitet. Eines Tages werde ich ein eigenes Geschäft haben. Ich werde mich hier um eine Stelle bewerben.",
          [
            p("de-cont-career-study", "I'd like to study computer science", "Ich möchte Informatik studieren", ["mochte", "informatik", "studieren"],
              tip: "Ich möchte + infinitive at the end. Studieren means to study a subject at university.", cue: "Was ist dein Plan für die Zukunft?", cueEnglish: "What is your plan for the future?",
              nudge: "Use ich möchte… studieren.", example: "Ich möchte Medizin studieren"),
            p("de-cont-career-office", "I worked in an office for two years", "Ich habe zwei Jahre in einem Büro gearbeitet", ["zwei", "jahre", "buro", "gearbeitet"],
              tip: "Zwei Jahre needs no preposition for how long. In einem Büro tells where, so it is Dativ.", cue: "Wo hast du schon gearbeitet?", cueEnglish: "Where have you worked before?",
              nudge: "Use the Perfekt with gearbeitet.", example: "Ich habe drei Jahre in einem Laden gearbeitet"),
            p("de-cont-career-business", "One day I'll have my own business", "Eines Tages werde ich ein eigenes Geschäft haben", ["eines", "tages", "werde", "geschaft"],
              tip: "Eines Tages means one day. Werden + infinitive is the future. After the time phrase, werde comes second.", cue: "Was ist dein Traum?", cueEnglish: "What is your dream?",
              nudge: "Start with Eines Tages…", example: "Eines Tages werde ich ein Café eröffnen"),
            p("de-cont-career-apply", "I'm going to apply for a job here", "Ich werde mich hier um eine Stelle bewerben", ["werde", "stelle", "bewerben"],
              tip: "Sich bewerben um + Akkusativ means to apply for. Bewerben goes at the end.", cue: "Wie sieht dein nächster Schritt aus?", cueEnglish: "What is your next step?",
              nudge: "Use sich bewerben um.", example: "Ich werde mich um ein Praktikum bewerben")
          ],
          [
            b("de-cont-career-q1", "Was ist dein Plan für die Zukunft?", "What is your plan for the future?", ["studieren"], "Ich möchte Informatik studieren",
              context: "Anna is helping you read a university brochure.", nudge: "Say what you want to study.", rephrase: "Ich möchte… studieren.", example: "Ich möchte Informatik studieren"),
            b("de-cont-career-q2", "Wo hast du schon gearbeitet?", "Where have you worked before?", ["buro"], "Ich habe zwei Jahre in einem Büro gearbeitet",
              context: "She looks over your résumé.", nudge: "Use the Perfekt and say how long.", rephrase: "Ich habe zwei Jahre in einem… gearbeitet.", example: "Ich habe in einem Büro gearbeitet"),
            b("de-cont-career-q3", "Was ist dein Traum?", "What is your dream?", ["geschaft"], "Eines Tages werde ich ein eigenes Geschäft haben",
              context: "She asks you to look ten years ahead.", nudge: "Start with Eines Tages…", rephrase: "Eines Tages werde ich ein eigenes…", example: "Eines Tages werde ich ein Geschäft haben")
          ]),

        t("de-cont-health", "Food and health", "🥗",
          "Anna asks about your routine and what you eat",
          "Ich esse mehr Gemüse als früher. Ich sollte acht Stunden schlafen. Mir tut der Kopf weh. Es ist wichtig, Sport zu treiben.",
          [
            p("de-cont-health-veg", "I eat more vegetables than before", "Ich esse mehr Gemüse als früher", ["esse", "mehr", "gemuse"],
              tip: "Mehr … als means more than. Gemüse is a collective noun with no plural.", cue: "Wie ernährst du dich?", cueEnglish: "How do you eat?",
              nudge: "Use mehr… als früher.", example: "Ich esse weniger Fleisch als früher"),
            p("de-cont-health-sleep", "I should sleep eight hours", "Ich sollte acht Stunden schlafen", ["sollte", "stunden", "schlafen"],
              tip: "Sollte is the Konjunktiv II of sollen. It gives a softer should, like advice.", cue: "Schläfst du genug?", cueEnglish: "Do you sleep enough?",
              nudge: "Use ich sollte…", example: "Ich sollte früher ins Bett gehen"),
            p("de-cont-health-head", "My head hurts", "Mir tut der Kopf weh", ["tut", "kopf", "weh"],
              tip: "Wehtun takes the Dativ: mir tut… weh. With body parts, German uses der, die, das, not mein.", cue: "Du siehst blass aus. Was ist los?", cueEnglish: "You look pale. What's wrong?",
              nudge: "Start with Mir tut…", example: "Mir tut der Rücken weh"),
            p("de-cont-health-sport", "It's important to exercise", "Es ist wichtig, Sport zu treiben", ["wichtig", "sport", "treiben"],
              tip: "Es ist wichtig, … zu + infinitive. Sport treiben means to do sports.", cue: "Was ist für die Gesundheit wichtig?", cueEnglish: "What is important for your health?",
              nudge: "Use zu + infinitive.", example: "Es ist wichtig, viel zu trinken")
          ],
          [
            b("de-cont-health-q1", "Wie ernährst du dich?", "How do you eat?", ["gemuse"], "Ich esse mehr Gemüse als früher",
              context: "Anna looks at the salad on your plate.", nudge: "Compare with als früher.", rephrase: "Ich esse mehr… als früher.", example: "Ich esse mehr Gemüse"),
            b("de-cont-health-q2", "Schläfst du genug?", "Do you sleep enough?", ["sollte"], "Ich sollte acht Stunden schlafen",
              context: "You yawn into your coffee cup.", nudge: "Use ich sollte…", rephrase: "Ich sollte acht Stunden…", example: "Nein, ich sollte mehr schlafen"),
            b("de-cont-health-q3", "Was ist für die Gesundheit wichtig?", "What is important for your health?", ["sport"], "Es ist wichtig, Sport zu treiben",
              context: "She is reading a health leaflet.", nudge: "Use es ist wichtig, … zu…", rephrase: "Es ist wichtig, Sport zu…", example: "Es ist wichtig, Sport zu treiben")
          ]),

        t("de-cont-leisure", "Sports and free time", "⚽",
          "Anna asks what you do on your day off",
          "Dienstags gehe ich im Park joggen. Ich spiele gern Tennis. Meine Mannschaft hat am Sonntag gewonnen. Das Spiel war richtig gut.",
          [
            p("de-cont-leisure-run", "On Tuesdays I go jogging in the park", "Dienstags gehe ich im Park joggen", ["dienstags", "park", "joggen"],
              tip: "Dienstags means every Tuesday. Gehen + infinitive: gehe joggen.", cue: "Was machst du in deiner Freizeit?", cueEnglish: "What do you do in your free time?",
              nudge: "Start with a weekday.", example: "Samstags gehe ich schwimmen"),
            p("de-cont-leisure-tennis", "I like playing tennis", "Ich spiele gern Tennis", ["spiele", "tennis"],
              tip: "Spielen goes with ball sports and games. Gern after the verb means like to.", cue: "Machst du Sport?", cueEnglish: "Do you do sports?",
              nudge: "Use spielen + gern.", example: "Ich spiele gern Fußball"),
            p("de-cont-leisure-won", "My team won on Sunday", "Meine Mannschaft hat am Sonntag gewonnen", ["mannschaft", "gewonnen"],
              tip: "Perfekt with haben: hat gewonnen. Am Sonntag means on Sunday.", cue: "Wie ist euer Spiel ausgegangen?", cueEnglish: "How did your game end?",
              nudge: "Use hat… gewonnen.", example: "Wir haben am Sonntag gewonnen"),
            p("de-cont-leisure-game", "The game was really good", "Das Spiel war richtig gut", ["spiel", "richtig", "gut"],
              tip: "War is the Präteritum of sein. Richtig gut means really good.", cue: "Und wie war das Spiel?", cueEnglish: "And how was the game?",
              nudge: "Use war.", example: "Das Spiel war sehr spannend")
          ],
          [
            b("de-cont-leisure-q1", "Was machst du in deiner Freizeit?", "What do you do in your free time?", ["joggen"], "Dienstags gehe ich im Park joggen",
              context: "It is Tuesday morning and you look sporty.", nudge: "Start with a weekday.", rephrase: "Dienstags gehe ich…", example: "Dienstags gehe ich joggen"),
            b("de-cont-leisure-q2", "Wie ist euer Spiel ausgegangen?", "How did your game end?", ["gewonnen"], "Meine Mannschaft hat am Sonntag gewonnen",
              context: "She heard you had a match.", nudge: "Use the Perfekt.", rephrase: "Meine Mannschaft hat am Sonntag…", example: "Wir haben gewonnen"),
            b("de-cont-leisure-q3", "Machst du Sport?", "Do you do sports?", ["tennis"], "Ich spiele gern Tennis",
              context: "She spots a racket in your bag.", nudge: "Use spielen + gern.", rephrase: "Ich spiele gern…", example: "Ja, ich spiele gern Tennis")
          ]),

        t("de-cont-media", "Shows and podcasts", "📺",
          "Anna asks what you watch and listen to",
          "Gestern Abend habe ich einen sehr guten Film gesehen. Deutsche Serien sind sehr beliebt. Ich höre im Zug oft Podcasts. Vor zehn Jahren gab es keine Podcasts.",
          [
            p("de-cont-media-film", "Last night I watched a really good film", "Gestern Abend habe ich einen sehr guten Film gesehen", ["gestern", "film", "gesehen"],
              tip: "Einen sehr guten Film is Akkusativ masculine. Perfekt: habe… gesehen.", cue: "Was hast du gestern Abend gemacht?", cueEnglish: "What did you do last night?",
              nudge: "Use habe… gesehen.", example: "Gestern Abend habe ich eine Serie gesehen"),
            p("de-cont-media-series", "German series are very popular", "Deutsche Serien sind sehr beliebt", ["deutsche", "serien", "beliebt"],
              tip: "Beliebt means popular. Serie has the plural Serien.", cue: "Was schauen die Leute gern?", cueEnglish: "What do people like to watch?",
              nudge: "Use sind sehr beliebt.", example: "Krimis sind sehr beliebt"),
            p("de-cont-media-podcast", "I often listen to podcasts on the train", "Ich höre im Zug oft Podcasts", ["hore", "zug", "podcasts"],
              tip: "Im Zug is in dem Zug, so it is Dativ. The verb stays second, so höre comes right after ich.", cue: "Was machst du auf dem Weg zur Arbeit?", cueEnglish: "What do you do on your way to work?",
              nudge: "Say Ich höre… Podcasts.", example: "Ich höre im Bus Musik"),
            p("de-cont-media-before", "Ten years ago there were no podcasts", "Vor zehn Jahren gab es keine Podcasts", ["zehn", "jahren", "keine", "podcasts"],
              tip: "Gab es means there was or there were, the Präteritum of es gibt. Keine negates a plural noun.", cue: "Gab es Podcasts schon vor zehn Jahren?", cueEnglish: "Were there podcasts ten years ago?",
              nudge: "Say Vor zehn Jahren gab es keine…", example: "Vor zwanzig Jahren gab es keine Streamingdienste")
          ],
          [
            b("de-cont-media-q1", "Was hast du gestern Abend gemacht?", "What did you do last night?", ["film"], "Gestern Abend habe ich einen sehr guten Film gesehen",
              context: "She asks on Friday morning.", nudge: "Use the Perfekt.", rephrase: "Gestern Abend habe ich einen… Film gesehen.", example: "Ich habe einen Film gesehen"),
            b("de-cont-media-q2", "Was machst du auf dem Weg zur Arbeit?", "What do you do on your way to work?", ["podcasts"], "Ich höre im Zug oft Podcasts",
              context: "You both ride the same morning train.", nudge: "Say what you listen to.", rephrase: "Ich höre im Zug…", example: "Ich höre Podcasts"),
            b("de-cont-media-q3", "Gab es Podcasts schon vor zehn Jahren?", "Were there podcasts ten years ago?", ["keine"], "Vor zehn Jahren gab es keine Podcasts",
              context: "She wonders how people passed the time back then.", nudge: "Say there weren't any.", rephrase: "Vor zehn Jahren gab es…", example: "Nein, es gab keine Podcasts")
          ]),

        t("de-cont-changed", "How life has changed", "⏳",
          "Anna asks how life was before smartphones",
          "Vor zwanzig Jahren hatten nur wenige Leute ein Smartphone. Früher haben die Leute Briefe geschrieben. Das Leben hat sich sehr verändert. Heute geht alles viel schneller.",
          [
            p("de-cont-changed-phone", "Twenty years ago only a few people had a smartphone", "Vor zwanzig Jahren hatten nur wenige Leute ein Smartphone", ["zwanzig", "wenige", "smartphone"],
              tip: "Nur wenige means only a few. Hatten is the Präteritum of haben. Vor + Dativ means ago.", cue: "Wie war das Leben vor zwanzig Jahren?", cueEnglish: "What was life like twenty years ago?",
              nudge: "Use hatten and nur wenige.", example: "Vor dreißig Jahren hatten nur wenige Leute ein Handy"),
            p("de-cont-changed-letters", "In the past people wrote letters", "Früher haben die Leute Briefe geschrieben", ["fruher", "briefe", "geschrieben"],
              tip: "Früher means in the past. Perfekt: haben + geschrieben. After früher, the verb comes second.", cue: "Wie hat man früher Kontakt gehalten?", cueEnglish: "How did people keep in touch back then?",
              nudge: "Start with Früher haben…", example: "Früher haben die Leute oft telefoniert"),
            p("de-cont-changed-life", "Life has changed a lot", "Das Leben hat sich sehr verändert", ["leben", "verandert"],
              tip: "Sich verändern is reflexive. The Perfekt uses haben: hat sich verändert.", cue: "Hat sich seitdem viel geändert?", cueEnglish: "Has a lot changed since then?",
              nudge: "Use hat sich verändert.", example: "Alles hat sich verändert"),
            p("de-cont-changed-fast", "Today everything goes much faster", "Heute geht alles viel schneller", ["heute", "alles", "schneller"],
              tip: "With Heute first, geht comes second. Viel schneller means much faster.", cue: "Und wie ist es heute?", cueEnglish: "And what is it like today?",
              nudge: "Start with Heute geht…", example: "Heute ist alles schneller")
          ],
          [
            b("de-cont-changed-q1", "Wie war das Leben vor zwanzig Jahren?", "What was life like twenty years ago?", ["wenige"], "Vor zwanzig Jahren hatten nur wenige Leute ein Smartphone",
              context: "Anna holds up an old photo of a street without phones.", nudge: "Use hatten and nur wenige.", rephrase: "Vor zwanzig Jahren hatten nur…", example: "Nur wenige Leute hatten ein Smartphone"),
            b("de-cont-changed-q2", "Wie hat man früher Kontakt gehalten?", "How did people keep in touch back then?", ["briefe"], "Früher haben die Leute Briefe geschrieben",
              context: "She tells you about her grandparents' postcards.", nudge: "Use the Perfekt.", rephrase: "Früher haben die Leute… geschrieben.", example: "Früher haben die Leute Briefe geschrieben"),
            b("de-cont-changed-q3", "Hat sich seitdem viel geändert?", "Has a lot changed since then?", ["verandert"], "Das Leben hat sich sehr verändert",
              context: "A tram full of people on their phones passes by.", nudge: "Use sich verändern.", rephrase: "Das Leben hat sich sehr…", example: "Ja, das Leben hat sich verändert")
          ]),

        t("de-cont-travel", "Travel and tourism", "🗺️",
          "Anna asks where you have been and where you would love to go",
          "Ich bin schon nach Österreich gereist. Ich würde gern einmal Wien besuchen. Der Zug ist günstig und bequem. Es gibt viele schöne Seen.",
          [
            p("de-cont-travel-been", "I have already travelled to Austria", "Ich bin schon nach Österreich gereist", ["bin", "osterreich", "gereist"],
              tip: "Reisen forms the Perfekt with sein. Countries without an article use nach: nach Österreich.", cue: "Warst du schon einmal im Ausland?", cueEnglish: "Have you ever been abroad?",
              nudge: "Use bin… gereist.", example: "Ich bin schon nach Italien gereist"),
            p("de-cont-travel-vienna", "I'd like to visit Vienna someday", "Ich würde gern einmal Wien besuchen", ["wurde", "wien", "besuchen"],
              tip: "Ich würde gern + infinitive means I would like to. Einmal softens it to someday.", cue: "Wohin möchtest du als Nächstes reisen?", cueEnglish: "Where would you like to travel next?",
              nudge: "Use ich würde gern…", example: "Ich würde gern einmal Berlin besuchen"),
            p("de-cont-travel-train", "The train is cheap and comfortable", "Der Zug ist günstig und bequem", ["zug", "gunstig", "bequem"],
              tip: "Günstig means good value. Bequem means comfortable.", cue: "Wie reist man hier am besten?", cueEnglish: "What is the best way to travel here?",
              nudge: "Say der Zug ist…", example: "Der Bus ist billig"),
            p("de-cont-travel-lakes", "There are many beautiful lakes", "Es gibt viele schöne Seen", ["gibt", "schone", "seen"],
              tip: "Der See is a lake, plural die Seen. Die See is the sea.", cue: "Was gibt es dort zu sehen?", cueEnglish: "What is there to see there?",
              nudge: "Use es gibt viele…", example: "Es gibt viele schöne Berge")
          ],
          [
            b("de-cont-travel-q1", "Warst du schon einmal im Ausland?", "Have you ever been abroad?", ["gereist"], "Ich bin schon nach Österreich gereist",
              context: "Anna spreads a map of Europe on the table.", nudge: "Use sein in the Perfekt.", rephrase: "Ich bin schon nach… gereist.", example: "Ja, ich bin schon nach Österreich gereist"),
            b("de-cont-travel-q2", "Wohin möchtest du als Nächstes reisen?", "Where would you like to travel next?", ["besuchen"], "Ich würde gern einmal Wien besuchen",
              context: "She circles a city on the map.", nudge: "Use ich würde gern…", rephrase: "Ich würde gern einmal… besuchen.", example: "Ich würde gern Wien besuchen"),
            b("de-cont-travel-q3", "Wie reist man hier am besten?", "What is the best way to travel here?", ["gunstig"], "Der Zug ist günstig und bequem",
              context: "A regional train pulls into the station behind you.", nudge: "Say what is cheap and comfortable.", rephrase: "Der Zug ist…", example: "Der Zug ist günstig")
          ]),

        // MARK: Global challenges (glob)

        t("de-glob-global", "Global communication", "🌐",
          "Anna asks how you stay in touch with the world",
          "Nachrichten erreichen uns in Sekunden. Ich spreche mit Menschen aus anderen Ländern. Es ist wichtig, eine Fremdsprache zu sprechen. Wir kommunizieren per Videochat.",
          [
            p("de-glob-global-news", "News reaches us in seconds", "Nachrichten erreichen uns in Sekunden", ["nachrichten", "sekunden"],
              tip: "Die Nachrichten is plural, the news. In Sekunden is Dativ plural, in seconds.", cue: "Wie erfährst du, was in der Welt passiert?", cueEnglish: "How do you find out what's happening in the world?",
              nudge: "Say in Sekunden.", example: "Nachrichten erreichen uns schnell"),
            p("de-glob-global-people", "I talk to people from other countries", "Ich spreche mit Menschen aus anderen Ländern", ["spreche", "menschen", "landern"],
              tip: "Mit and aus take the Dativ plural: mit Menschen, aus anderen Ländern.", cue: "Mit wem sprichst du?", cueEnglish: "Who do you talk to?",
              nudge: "Use aus anderen Ländern.", example: "Ich spreche mit Freunden aus Europa"),
            p("de-glob-global-language", "It's important to speak a foreign language", "Es ist wichtig, eine Fremdsprache zu sprechen", ["wichtig", "fremdsprache"],
              tip: "Es ist wichtig, … zu + infinitive. Die Fremdsprache is a foreign language.", cue: "Warum lernst du Deutsch?", cueEnglish: "Why are you learning German?",
              nudge: "Use es ist wichtig, … zu…", example: "Es ist wichtig, andere Kulturen zu verstehen"),
            p("de-glob-global-video", "We communicate by video chat", "Wir kommunizieren per Videochat", ["kommunizieren", "videochat"],
              tip: "Per means by means of: per Videochat, per E-Mail, per Telefon.", cue: "Wie bleibt ihr in Kontakt?", cueEnglish: "How do you stay in touch?",
              nudge: "Use per…", example: "Wir schreiben uns per E-Mail")
          ],
          [
            b("de-glob-global-q1", "Wie erfährst du, was in der Welt passiert?", "How do you find out what's happening in the world?", ["sekunden"], "Nachrichten erreichen uns in Sekunden",
              context: "A news alert flashes on Anna's phone.", nudge: "Say how fast news arrives.", rephrase: "Nachrichten erreichen uns in…", example: "Nachrichten erreichen uns in Sekunden"),
            b("de-glob-global-q2", "Mit wem sprichst du?", "Who do you talk to?", ["landern"], "Ich spreche mit Menschen aus anderen Ländern",
              context: "She sees you texting in three languages.", nudge: "Say who you talk to.", rephrase: "Ich spreche mit Menschen aus…", example: "Ich spreche mit Menschen aus anderen Ländern"),
            b("de-glob-global-q3", "Wie bleibt ihr in Kontakt?", "How do you stay in touch?", ["videochat"], "Wir kommunizieren per Videochat",
              context: "Your family is far away.", nudge: "Use per.", rephrase: "Wir kommunizieren per…", example: "Wir sprechen per Videochat")
          ]),

        t("de-glob-climate", "Climate and nature", "🌍",
          "Anna asks what should change for the planet",
          "Der Klimawandel betrifft uns alle. Es gibt mehr Dürren als früher. Man muss die Wälder schützen. Wir sollten mehr recyceln.",
          [
            p("de-glob-climate-change", "Climate change affects all of us", "Der Klimawandel betrifft uns alle", ["klimawandel", "betrifft"],
              tip: "Betreffen takes the Akkusativ: uns alle.", cue: "Was ist das größte Umweltproblem?", cueEnglish: "What is the biggest environmental problem?",
              nudge: "Say der Klimawandel betrifft…", example: "Der Klimawandel ist ein großes Problem"),
            p("de-glob-climate-drought", "There are more droughts than before", "Es gibt mehr Dürren als früher", ["mehr", "durren", "fruher"],
              tip: "Die Dürre is a drought, plural Dürren. Mehr … als compares.", cue: "Was hat sich in der Natur verändert?", cueEnglish: "What has changed in nature?",
              nudge: "Use es gibt mehr… als früher.", example: "Es gibt mehr Hitze als früher"),
            p("de-glob-climate-forest", "We have to protect the forests", "Man muss die Wälder schützen", ["muss", "walder", "schutzen"],
              tip: "Man muss means one must. Der Wald has the plural Wälder.", cue: "Was muss man tun?", cueEnglish: "What do we have to do?",
              nudge: "Use man muss…", example: "Man muss die Natur schützen"),
            p("de-glob-climate-recycle", "We should recycle more", "Wir sollten mehr recyceln", ["sollten", "recyceln"],
              tip: "Sollten is the Konjunktiv II of sollen, a polite should.", cue: "Was kannst du selbst tun?", cueEnglish: "What can you do yourself?",
              nudge: "Use wir sollten… recyceln.", example: "Wir sollten weniger Plastik benutzen")
          ],
          [
            b("de-glob-climate-q1", "Was ist das größte Umweltproblem?", "What is the biggest environmental problem?", ["klimawandel"], "Der Klimawandel betrifft uns alle",
              context: "A heat warning scrolls across a screen in the café.", nudge: "Name the problem.", rephrase: "Der Klimawandel betrifft…", example: "Der Klimawandel"),
            b("de-glob-climate-q2", "Was muss man tun?", "What do we have to do?", ["walder"], "Man muss die Wälder schützen",
              context: "She points to a forest on the horizon.", nudge: "Use man muss…", rephrase: "Man muss die… schützen.", example: "Man muss die Wälder schützen"),
            b("de-glob-climate-q3", "Was kannst du selbst tun?", "What can you do yourself?", ["recyceln"], "Wir sollten mehr recyceln",
              context: "Bins for paper and glass line the street.", nudge: "Use wir sollten…", rephrase: "Wir sollten mehr…", example: "Ich sollte mehr recyceln")
          ]),

        t("de-glob-history", "History and identity", "📜",
          "Anna asks about the history behind a place",
          "Die Mauer fiel, und Deutschland wurde wiedervereinigt. Danach hat sich vieles verändert. Im Mittelalter gab es viele Burgen. Mein Urgroßvater ist mit dem Schiff gekommen.",
          [
            p("de-glob-history-wall", "The Wall fell, and Germany was reunified", "Die Mauer fiel, und Deutschland wurde wiedervereinigt", ["mauer", "fiel", "wiedervereinigt"],
              tip: "History is told in the Präteritum: fiel, wurde. Wurde wiedervereinigt is a passive: was reunified.", cue: "Was war ein großer Moment der deutschen Geschichte?", cueEnglish: "What was a big moment in German history?",
              nudge: "Use fiel and wurde.", example: "Die Mauer fiel im November"),
            p("de-glob-history-after", "A lot changed afterward", "Danach hat sich vieles verändert", ["danach", "vieles", "verandert"],
              tip: "Vieles means a lot of things. After danach, the verb hat comes second.", cue: "Und was passierte danach?", cueEnglish: "And what happened after that?",
              nudge: "Start with Danach hat sich…", example: "Danach hat sich das Land verändert"),
            p("de-glob-history-castles", "In the Middle Ages there were many castles", "Im Mittelalter gab es viele Burgen", ["mittelalter", "gab", "burgen"],
              tip: "Im is in dem. Gab es means there were, the Präteritum of es gibt.", cue: "Wie sah das Land im Mittelalter aus?", cueEnglish: "What did the country look like in the Middle Ages?",
              nudge: "Use gab es…", example: "Im Mittelalter gab es viele Dörfer"),
            p("de-glob-history-ship", "My great-grandfather came by ship", "Mein Urgroßvater ist mit dem Schiff gekommen", ["urgrossvater", "schiff", "gekommen"],
              tip: "Kommen uses sein in the Perfekt. Mit dem Schiff is Dativ.", cue: "Wie kam deine Familie hierher?", cueEnglish: "How did your family get here?",
              nudge: "Use ist… gekommen.", example: "Meine Familie ist mit dem Zug gekommen")
          ],
          [
            b("de-glob-history-q1", "Was war ein großer Moment der deutschen Geschichte?", "What was a big moment in German history?", ["mauer"], "Die Mauer fiel, und Deutschland wurde wiedervereinigt",
              context: "You stand beside a preserved piece of old wall.", nudge: "Use the Präteritum.", rephrase: "Die Mauer fiel, und…", example: "Die Mauer fiel"),
            b("de-glob-history-q2", "Wie sah das Land im Mittelalter aus?", "What did the country look like in the Middle Ages?", ["burgen"], "Im Mittelalter gab es viele Burgen",
              context: "A castle stands on the hill above the town.", nudge: "Use gab es…", rephrase: "Im Mittelalter gab es viele…", example: "Im Mittelalter gab es viele Burgen"),
            b("de-glob-history-q3", "Wie kam deine Familie hierher?", "How did your family get here?", ["schiff"], "Mein Urgroßvater ist mit dem Schiff gekommen",
              context: "She asks about your family story.", nudge: "Use ist… gekommen.", rephrase: "Mein Urgroßvater ist mit dem… gekommen.", example: "Er ist mit dem Schiff gekommen")
          ]),

        t("de-glob-policy", "Policy and planning", "🏙️",
          "Anna asks what the city should do, and what you would do if you could decide",
          "Die Stadt sollte in den öffentlichen Verkehr investieren. Wenn ich entscheiden könnte, würde ich mehr Parks bauen. Wenn mehr Leute Rad fahren, gibt es weniger Verkehr. Laut dem Artikel wächst die Stadt.",
          [
            p("de-glob-policy-invest", "The city should invest in public transport", "Die Stadt sollte in den öffentlichen Verkehr investieren", ["sollte", "offentlichen", "verkehr", "investieren"],
              tip: "Investieren in + Akkusativ: in den öffentlichen Verkehr. Sollte is a polite should.", cue: "Was sollte die Stadt tun?", cueEnglish: "What should the city do?",
              nudge: "Use sollte… investieren.", example: "Die Stadt sollte mehr Busse einsetzen"),
            p("de-glob-policy-parks", "If I could decide, I would build more parks", "Wenn ich entscheiden könnte, würde ich mehr Parks bauen", ["entscheiden", "konnte", "wurde", "parks"],
              tip: "An unreal condition uses Konjunktiv II in both clauses: könnte… würde bauen.", cue: "Was würdest du als Erstes ändern?", cueEnglish: "What would you change first?",
              nudge: "Use Wenn ich… könnte, würde ich…", example: "Wenn ich entscheiden könnte, würde ich mehr Bäume pflanzen"),
            p("de-glob-policy-bikes", "If more people cycle, there is less traffic", "Wenn mehr Leute Rad fahren, gibt es weniger Verkehr", ["rad", "fahren", "weniger", "verkehr"],
              tip: "Weniger means less. After the wenn-clause, the main clause starts with the verb: gibt es.", cue: "Was bringt das Fahrrad?", cueEnglish: "What does the bicycle bring?",
              nudge: "Use wenn… gibt es weniger…", example: "Wenn mehr Leute Rad fahren, gibt es weniger Lärm"),
            p("de-glob-policy-article", "According to the article, the city is growing", "Laut dem Artikel wächst die Stadt", ["laut", "artikel", "wachst"],
              tip: "Laut means according to. Wachsen is irregular: sie wächst.", cue: "Wie entwickelt sich die Stadt?", cueEnglish: "How is the city developing?",
              nudge: "Start with Laut dem Artikel…", example: "Laut dem Bericht wächst die Stadt schnell")
          ],
          [
            b("de-glob-policy-q1", "Was sollte die Stadt tun?", "What should the city do?", ["investieren"], "Die Stadt sollte in den öffentlichen Verkehr investieren",
              context: "A crowded bus pulls away from the stop.", nudge: "Use sollte…", rephrase: "Die Stadt sollte in den öffentlichen Verkehr…", example: "Die Stadt sollte investieren"),
            b("de-glob-policy-q2", "Was würdest du als Erstes ändern?", "What would you change first?", ["parks"], "Wenn ich entscheiden könnte, würde ich mehr Parks bauen",
              context: "Anna unrolls a city plan on the table.", nudge: "Use Konjunktiv II in both clauses.", rephrase: "Wenn ich entscheiden könnte, würde ich mehr… bauen.", example: "Ich würde mehr Parks bauen"),
            b("de-glob-policy-q3", "Was bringt das Fahrrad?", "What does the bicycle bring?", ["weniger"], "Wenn mehr Leute Rad fahren, gibt es weniger Verkehr",
              context: "A line of cyclists rides past.", nudge: "Use wenn… gibt es weniger…", rephrase: "Wenn mehr Leute Rad fahren, gibt es…", example: "Es gibt weniger Verkehr")
          ]),

        t("de-glob-argue", "Making your argument", "🧠",
          "Anna asks you to take a side and defend it",
          "Erstens ist es billiger. Einerseits ist es schnell, andererseits ist es teuer. Zum Beispiel fährt der Bus alle zehn Minuten. Zusammenfassend finde ich, dass es sich lohnt.",
          [
            p("de-glob-argue-first", "First, it's cheaper", "Erstens ist es billiger", ["erstens", "billiger"],
              tip: "Erstens, zweitens, drittens list your points. The verb stays second after erstens.", cue: "Warum bist du dafür?", cueEnglish: "Why are you in favor?",
              nudge: "Start with Erstens…", example: "Zweitens ist es umweltfreundlicher"),
            p("de-glob-argue-sides", "On one hand it's fast, on the other it's expensive", "Einerseits ist es schnell, andererseits ist es teuer", ["einerseits", "andererseits"],
              tip: "Einerseits … andererseits weighs two sides. The verb stays second in each part.", cue: "Gibt es auch Nachteile?", cueEnglish: "Are there downsides too?",
              nudge: "Use einerseits and andererseits.", example: "Einerseits ist es bequem, andererseits ist es laut"),
            p("de-glob-argue-example", "For example, the bus runs every ten minutes", "Zum Beispiel fährt der Bus alle zehn Minuten", ["beispiel", "bus", "zehn", "minuten"],
              tip: "With Zum Beispiel first, fährt comes second. Alle zehn Minuten means every ten minutes.", cue: "Hast du ein Beispiel?", cueEnglish: "Do you have an example?",
              nudge: "Start with Zum Beispiel…", example: "Zum Beispiel fährt die Bahn jede Stunde"),
            p("de-glob-argue-end", "In conclusion, I think it's worth it", "Zusammenfassend finde ich, dass es sich lohnt", ["zusammenfassend", "finde", "lohnt"],
              tip: "Dass sends the verb to the end: dass es sich lohnt. Sich lohnen means to be worth it.", cue: "Was ist dein Fazit?", cueEnglish: "What is your conclusion?",
              nudge: "Use dass… sich lohnt.", example: "Zusammenfassend finde ich, dass es richtig ist")
          ],
          [
            b("de-glob-argue-q1", "Warum bist du dafür?", "Why are you in favor?", ["billiger"], "Erstens ist es billiger",
              context: "A friendly debate begins over lunch.", nudge: "Give your first reason.", rephrase: "Erstens ist es…", example: "Erstens ist es billiger"),
            b("de-glob-argue-q2", "Gibt es auch Nachteile?", "Are there downsides too?", ["einerseits+andererseits"], "Einerseits ist es schnell, andererseits ist es teuer",
              context: "Anna plays devil's advocate.", nudge: "Weigh both sides.", rephrase: "Einerseits…, andererseits…", example: "Einerseits ist es bequem, andererseits ist es laut"),
            b("de-glob-argue-q3", "Was ist dein Fazit?", "What is your conclusion?", ["lohnt"], "Zusammenfassend finde ich, dass es sich lohnt",
              context: "Everyone looks at you for the final word.", nudge: "Sum up with Zusammenfassend…", rephrase: "Zusammenfassend finde ich, dass es sich…", example: "Zusammenfassend finde ich, dass es sich lohnt")
          ]),

        // MARK: Skills (skill)

        t("de-skill-cultural", "Products, practices, perspectives", "🔍",
          "Anna asks how a custom in one place compares to yours",
          "In Deutschland gehört Kaffee und Kuchen am Sonntag dazu. In meiner Familie ist das eine Tradition. Das zeigt, wie wichtig Zeit füreinander ist. Bei uns essen viele Leute schneller.",
          [
            p("de-skill-cultural-cake", "In Germany coffee and cake belong to Sunday", "In Deutschland gehört Kaffee und Kuchen am Sonntag dazu", ["deutschland", "kaffee", "kuchen", "dazu"],
              tip: "Dazugehören means to be part of something. Dazu goes at the end.", cue: "Was ist in Deutschland am Sonntag typisch?", cueEnglish: "What is typical in Germany on Sunday?",
              nudge: "Say what belongs to Sunday.", example: "In Deutschland gehört ein Spaziergang am Sonntag dazu"),
            p("de-skill-cultural-family", "In my family that's a tradition", "In meiner Familie ist das eine Tradition", ["familie", "tradition"],
              tip: "In meiner Familie is Dativ feminine. Das points back to the custom.", cue: "Machst du das auch?", cueEnglish: "Do you do that too?",
              nudge: "Say in meiner Familie…", example: "In meiner Familie ist das ein Brauch"),
            p("de-skill-cultural-time", "That shows how important time for each other is", "Das zeigt, wie wichtig Zeit füreinander ist", ["zeigt", "wichtig", "fureinander"],
              tip: "Wie wichtig … ist is an indirect question, so the verb goes to the end. Füreinander means for each other.", cue: "Was sagt das über die Kultur?", cueEnglish: "What does that say about the culture?",
              nudge: "Use Das zeigt, wie wichtig…", example: "Das zeigt, wie wichtig die Familie ist"),
            p("de-skill-cultural-fast", "Where I'm from, many people eat faster", "Bei uns essen viele Leute schneller", ["essen", "schneller"],
              tip: "Bei uns means in our home or country. Schneller is the Komparativ of schnell.", cue: "Und wie ist es in deinem Land?", cueEnglish: "And what is it like in your country?",
              nudge: "Start with Bei uns…", example: "Bei uns essen viele Leute unterwegs")
          ],
          [
            b("de-skill-cultural-q1", "Was ist in Deutschland am Sonntag typisch?", "What is typical in Germany on Sunday?", ["kuchen"], "In Deutschland gehört Kaffee und Kuchen am Sonntag dazu",
              context: "A café window shows cake stands and Sunday crowds.", nudge: "Use dazugehören.", rephrase: "In Deutschland gehört Kaffee und… am Sonntag dazu.", example: "Kaffee und Kuchen gehören dazu"),
            b("de-skill-cultural-q2", "Machst du das auch?", "Do you do that too?", ["tradition"], "In meiner Familie ist das eine Tradition",
              context: "Anna compares it with her own family.", nudge: "Say it is a tradition.", rephrase: "In meiner Familie ist das eine…", example: "In meiner Familie ist das eine Tradition"),
            b("de-skill-cultural-q3", "Was sagt das über die Kultur?", "What does that say about the culture?", ["fureinander"], "Das zeigt, wie wichtig Zeit füreinander ist",
              context: "She asks you to link a custom to a value.", nudge: "Start with Das zeigt, wie wichtig…", rephrase: "Das zeigt, wie wichtig Zeit… ist.", example: "Das zeigt, wie wichtig Zeit füreinander ist")
          ]),

        t("de-skill-qa", "Answering follow-up questions", "🎙️",
          "Anna asks follow-up questions about your research",
          "Ich habe die Zahl in einem Artikel gefunden. Es hat mich überrascht, dass die Zahl so hoch war. Meine Quelle ist ein Interview. Kultur verändert sich mit der Zeit.",
          [
            p("de-skill-qa-found", "I found the figure in an article", "Ich habe die Zahl in einem Artikel gefunden", ["zahl", "artikel", "gefunden"],
              tip: "Perfekt: habe… gefunden. In einem Artikel is Dativ, since it tells where.", cue: "Woher hast du diese Zahl?", cueEnglish: "Where did you get that figure?",
              nudge: "Use habe… gefunden.", example: "Ich habe die Zahl im Internet gefunden"),
            p("de-skill-qa-surprise", "It surprised me that the figure was so high", "Es hat mich überrascht, dass die Zahl so hoch war", ["uberrascht", "dass", "hoch"],
              tip: "Überraschen takes the Akkusativ: mich. After dass, the verb goes to the end: dass die Zahl so hoch war.", cue: "Hat dich etwas überrascht?", cueEnglish: "Did anything surprise you?",
              nudge: "Use dass and put war last.", example: "Es hat mich überrascht, dass es so viele waren"),
            p("de-skill-qa-source", "My source is an interview", "Meine Quelle ist ein Interview", ["quelle", "interview"],
              tip: "Die Quelle is a source. Das Interview is neuter.", cue: "Was ist deine Quelle?", cueEnglish: "What is your source?",
              nudge: "Say meine Quelle ist…", example: "Meine Quelle ist ein Buch"),
            p("de-skill-qa-culture", "Culture changes over time", "Kultur verändert sich mit der Zeit", ["kultur", "verandert", "zeit"],
              tip: "Sich verändern is reflexive: verändert sich. Mit der Zeit means over time.", cue: "Bleibt Kultur immer gleich?", cueEnglish: "Does culture always stay the same?",
              nudge: "Use verändert sich.", example: "Kultur verändert sich langsam")
          ],
          [
            b("de-skill-qa-q1", "Woher hast du diese Zahl?", "Where did you get that figure?", ["artikel"], "Ich habe die Zahl in einem Artikel gefunden",
              context: "Anna points to a number on your slide.", nudge: "Use the Perfekt.", rephrase: "Ich habe die Zahl in einem… gefunden.", example: "Ich habe sie in einem Artikel gefunden"),
            b("de-skill-qa-q2", "Hat dich etwas überrascht?", "Did anything surprise you?", ["hoch"], "Es hat mich überrascht, dass die Zahl so hoch war",
              context: "She asks what stood out in your research.", nudge: "Use dass and put the verb last.", rephrase: "Es hat mich überrascht, dass die Zahl so… war.", example: "Es hat mich überrascht, dass die Zahl so hoch war"),
            b("de-skill-qa-q3", "Was ist deine Quelle?", "What is your source?", ["interview"], "Meine Quelle ist ein Interview",
              context: "She asks you to back up a claim.", nudge: "Name your source.", rephrase: "Meine Quelle ist ein…", example: "Meine Quelle ist ein Interview")
          ]),

        t("de-skill-talk", "A one-minute talk", "🎤",
          "Anna asks you to present on a topic you researched, speaking to a room of listeners",
          "Heute möchte ich Ihnen ein wichtiges Thema vorstellen. Meiner Meinung nach verbindet Essen die Familie. Zum Schluss gebe ich Ihnen einen Tipp. Vielen Dank fürs Zuhören.",
          [
            p("de-skill-talk-open", "Today I'd like to present an important topic to you", "Heute möchte ich Ihnen ein wichtiges Thema vorstellen", ["mochte", "ihnen", "thema", "vorstellen"],
              tip: "Ihnen is the formal you, for an audience. Vorstellen is separable and goes to the end after möchte.", cue: "Womit beginnst du deinen Vortrag?", cueEnglish: "How do you begin your talk?",
              nudge: "Start with Heute möchte ich Ihnen…", example: "Heute möchte ich Ihnen mein Projekt vorstellen"),
            p("de-skill-talk-opinion", "In my opinion, food brings the family together", "Meiner Meinung nach verbindet Essen die Familie", ["meinung", "verbindet", "familie"],
              tip: "Meiner Meinung nach is a fixed phrase. Then the verb comes second: verbindet.", cue: "Was ist deine Hauptthese?", cueEnglish: "What is your main claim?",
              nudge: "Start with Meiner Meinung nach…", example: "Meiner Meinung nach verbindet Musik die Menschen"),
            p("de-skill-talk-tip", "Finally, I'll give you a tip", "Zum Schluss gebe ich Ihnen einen Tipp", ["schluss", "gebe", "tipp"],
              tip: "Geben takes the Dativ first, then the Akkusativ: Ihnen einen Tipp. Zum Schluss means finally.", cue: "Wie beendest du deinen Vortrag?", cueEnglish: "How do you end your talk?",
              nudge: "Start with Zum Schluss…", example: "Zum Schluss gebe ich Ihnen einen Rat"),
            p("de-skill-talk-thanks", "Thank you for listening", "Vielen Dank fürs Zuhören", ["vielen", "dank", "zuhoren"],
              tip: "Fürs is für das. Zuhören is used as a noun here, so it has a capital letter.", cue: "Du bist fertig. Was sagst du zum Publikum?", cueEnglish: "You're done. What do you say to the audience?",
              nudge: "Say Vielen Dank fürs…", example: "Vielen Dank für Ihre Aufmerksamkeit")
          ],
          [
            b("de-skill-talk-q1", "Womit beginnst du deinen Vortrag?", "How do you begin your talk?", ["thema"], "Heute möchte ich Ihnen ein wichtiges Thema vorstellen",
              context: "Anna plays the audience in the front row.", nudge: "Greet the audience formally.", rephrase: "Heute möchte ich Ihnen ein wichtiges… vorstellen.", example: "Heute möchte ich Ihnen mein Thema vorstellen"),
            b("de-skill-talk-q2", "Was ist deine Hauptthese?", "What is your main claim?", ["verbindet"], "Meiner Meinung nach verbindet Essen die Familie",
              context: "She asks you to state your point in one sentence.", nudge: "Start with Meiner Meinung nach…", rephrase: "Meiner Meinung nach… Essen die Familie.", example: "Meiner Meinung nach verbindet Essen die Familie"),
            b("de-skill-talk-q3", "Wie beendest du deinen Vortrag?", "How do you end your talk?", ["tipp"], "Zum Schluss gebe ich Ihnen einen Tipp",
              context: "Your minute is almost up.", nudge: "Start with Zum Schluss…", rephrase: "Zum Schluss gebe ich Ihnen einen…", example: "Zum Schluss gebe ich Ihnen einen Tipp")
          ])
    ]

    /// Grammar lessons that sit in the later culture stage. The rest of the grammar lessons are community stage.
    static let lateGrammar: Set<String> = [
        "de-gram-compare", "de-gram-cond", "de-gram-perfect",
        "de-gram-relative", "de-gram-subj", "de-gram-passive"
    ]

    /// Scene image for each area. Every scene key here already exists in the app.
    private static func scene(for area: String) -> String {
        switch area {
        case "fam": return "scene_terrace"
        case "gram": return "scene_plaza"
        case "lang": return "loc_market"
        case "art": return "loc_overlook"
        case "sci": return "loc_classroom"
        case "cont": return "scene_road"
        case "glob": return "loc_harbor"
        default: return "scene_plaza"
        }
    }

    private static func t(
        _ id: String,
        _ title: String,
        _ emoji: String,
        _ situation: String,
        _ summaryLines: String,
        _ phrases: [PathPhrase],
        _ beats: [PathBeat]
    ) -> PathTopic {
        let area = id.split(separator: "-").dropFirst().first.map(String.init) ?? ""
        let unit: CurriculumUnit
        let stage: CurriculumStage
        switch area {
        case "fam": unit = .families; stage = .community
        case "gram": unit = .identities; stage = lateGrammar.contains(id) ? .culture : .community
        case "lang": unit = .identities; stage = .community
        case "art": unit = .beauty; stage = .culture
        case "sci": unit = .science; stage = .culture
        case "cont": unit = .contemporary; stage = .culture
        case "glob": unit = .global; stage = .debate
        case "skill": unit = .global; stage = .debate
        default: unit = .foundation; stage = .community
        }
        return PathTopic(
            id: id, title: title, emoji: emoji, unit: unit, stage: stage,
            situation: situation, summaryLines: summaryLines, sceneAsset: scene(for: area),
            phrases: phrases, beats: beats
        )
    }

    private static func p(
        _ id: String,
        _ english: String,
        _ line: String,
        _ mustHear: [String],
        tip: String = "",
        cue: String = "",
        cueEnglish: String = "",
        nudge: String = "",
        example: String = ""
    ) -> PathPhrase {
        PathPhrase(
            id: id, english: english, line: line, mustHear: mustHear,
            tip: tip, cue: cue, cueEnglish: cueEnglish, nudge: nudge, example: example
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
}
