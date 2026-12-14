import Foundation

/// Advanced lessons for Italian, the same 39 lessons the Spanish AP path has, written in Italian.
/// Each lesson is one area: fam, gram, lang, art, sci, cont, glob or skill. The area decides its unit and stage.
enum ItalianAdvanced {
    static let topics: [PathTopic] = [
        // MARK: Families and communities (fam)

        t("it-fam-city", "Town or city", "🏘️",
          "Giulia asks where you live and what you prefer",
          "Abito in una grande città. Preferisco un paese tranquillo. In città c'è molto traffico. In un paese tutti si conoscono.",
          [
            p("it-fam-city-live", "I live in a big city", "Abito in una grande città", ["abito", "citta"],
              tip: "Abitare means to live somewhere. Grande goes before the noun when it means big or great.", cue: "Dove abiti?", cueEnglish: "Where do you live?",
              nudge: "Start with Abito in…", example: "Abito in una grande città sul mare"),
            p("it-fam-city-prefer", "I prefer a quiet town", "Preferisco un paese tranquillo", ["preferisco", "paese"],
              tip: "Paese is a small town or village. Preferisco + noun, or preferisco + infinitive.", cue: "Preferisci la città o la campagna?", cueEnglish: "Do you prefer the city or the countryside?",
              nudge: "Preferisco + what you like.", example: "Preferisco un paese tranquillo vicino al mare"),
            p("it-fam-city-traffic", "There is a lot of traffic in the city", "In città c'è molto traffico", ["citta", "traffico"],
              tip: "C'è means there is. Molto stays molto before a singular noun.", cue: "Che cosa non ti piace della città?", cueEnglish: "What don't you like about the city?",
              nudge: "In città c'è…", example: "In città c'è troppo traffico"),
            p("it-fam-city-know", "In a small town everyone knows each other", "In un paese tutti si conoscono", ["paese", "conoscono"],
              tip: "Si conoscono is reciprocal: they know each other.", cue: "E in un paese piccolo, come sono i rapporti?", cueEnglish: "And in a small town, what are relationships like?",
              nudge: "Tutti si… (they know each other).", example: "In un paese tutti si conoscono e si salutano")
          ],
          [
            b("it-fam-city-q1", "Dove abiti?", "Where do you live?", ["abito"], "Abito in una grande città",
              context: "Giulia sets two coffees on a terrace table.",
              nudge: "Say where you live.", rephrase: "Abito in + place.", example: "Abito in una grande città"),
            b("it-fam-city-q2", "Preferisci la città o la campagna?", "Do you prefer the city or the countryside?", ["preferisco", "tranquillo"], "Preferisco un paese tranquillo",
              context: "She waves toward the quiet hills.",
              nudge: "Say which you prefer.", rephrase: "Preferisco + noun.", example: "Preferisco un paese tranquillo"),
            b("it-fam-city-q3", "Com'è la vita in un paese piccolo?", "What is life like in a small town?", ["conoscono"], "In un paese tutti si conoscono",
              context: "A neighbor waves at you both.",
              nudge: "Say that everyone knows each other.", rephrase: "Tutti si conoscono.", example: "In un paese tutti si conoscono")
          ]),

        t("it-fam-childhood", "Growing up", "🧒",
          "Giulia asks what your childhood was like",
          "Ho passato l'infanzia in un piccolo paese. Mia nonna cucinava sempre la domenica. Giocavamo in strada con i bambini del vicinato. Ho tanti bei ricordi di quegli anni.",
          [
            p("it-fam-childhood-town", "I spent my childhood in a small town", "Ho passato l'infanzia in un piccolo paese", ["passato", "infanzia", "paese"],
              tip: "Ho passato: passato prossimo with avere, so it works for anyone. Piccolo goes before paese here.", cue: "Dove hai passato i primi anni della tua vita?", cueEnglish: "Where did you spend the first years of your life?",
              nudge: "Ho passato + l'infanzia + where.", example: "Ho passato l'infanzia in un piccolo paese di montagna"),
            p("it-fam-childhood-nonna", "My grandmother always cooked on Sundays", "Mia nonna cucinava sempre la domenica", ["nonna", "cucinava"],
              tip: "Imperfetto (cucinava) for a habit in the past. Sempre signals it.", cue: "Chi cucinava a casa tua la domenica?", cueEnglish: "Who cooked at your house on Sundays?",
              nudge: "Mia nonna + imperfetto.", example: "Mia nonna cucinava sempre la lasagna"),
            p("it-fam-childhood-play", "We used to play in the street with the neighborhood kids", "Giocavamo in strada con i bambini del vicinato", ["giocavamo", "strada"],
              tip: "Giocavamo is the noi form of the imperfetto of giocare.", cue: "Che cosa facevate dopo la scuola?", cueEnglish: "What did you do after school?",
              nudge: "Giocavamo + where.", example: "Giocavamo in strada fino a sera"),
            p("it-fam-childhood-memories", "I have so many fond memories of those years", "Ho tanti bei ricordi di quegli anni", ["ricordi", "anni"],
              tip: "Bei is bello before a plural noun. Quegli goes with anni.", cue: "Che ricordi hai di quegli anni?", cueEnglish: "What do you remember of those years?",
              nudge: "Ho tanti bei ricordi…", example: "Ho tanti bei ricordi di quegli anni felici")
          ],
          [
            b("it-fam-childhood-q1", "Raccontami: dove hai passato l'infanzia?", "Tell me: where did you spend your childhood?", ["paese", "infanzia"], "Ho passato l'infanzia in un piccolo paese",
              context: "Giulia stirs her espresso and looks curious.",
              nudge: "Say you spent your childhood in a small town.", rephrase: "Ho passato l'infanzia in…", example: "Ho passato l'infanzia in un piccolo paese"),
            b("it-fam-childhood-q2", "Chi cucinava a casa tua la domenica?", "Who cooked at your house on Sundays?", ["nonna"], "Mia nonna cucinava sempre la domenica",
              context: "She smiles at the smell of the bakery.",
              nudge: "Say your grandmother always cooked.", rephrase: "Mia nonna cucinava sempre.", example: "Mia nonna cucinava sempre la domenica"),
            b("it-fam-childhood-q3", "Che cosa facevate dopo la scuola?", "What did you do after school?", ["giocavamo"], "Giocavamo in strada con i bambini del vicinato",
              context: "Children run past on the cobblestones.",
              nudge: "Say you played in the street.", rephrase: "Giocavamo in strada.", example: "Giocavamo in strada con i bambini del vicinato")
          ]),

        t("it-fam-community", "Community", "🤝",
          "Giulia asks how you take part in your neighborhood",
          "Faccio volontariato al banco alimentare il sabato. I miei vicini si aiutano sempre. È importante partecipare alla vita del quartiere. Ogni anno organizziamo una festa in piazza.",
          [
            p("it-fam-community-volunteer", "I volunteer at the food bank on Saturdays", "Faccio volontariato al banco alimentare il sabato", ["volontariato", "sabato"],
              tip: "Fare volontariato means to volunteer. Il sabato means every Saturday.", cue: "Come aiuti la tua comunità?", cueEnglish: "How do you help your community?",
              nudge: "Faccio volontariato + when.", example: "Faccio volontariato in una mensa il sabato"),
            p("it-fam-community-neighbors", "My neighbors always help each other", "I miei vicini si aiutano sempre", ["vicini", "aiutano"],
              tip: "Si aiutano is reciprocal: they help each other.", cue: "Come sono i tuoi vicini?", cueEnglish: "What are your neighbors like?",
              nudge: "I miei vicini si…", example: "I miei vicini si aiutano sempre con la spesa"),
            p("it-fam-community-take-part", "It's important to take part in neighborhood life", "È importante partecipare alla vita del quartiere", ["importante", "partecipare"],
              tip: "È importante + infinitive says what matters in general.", cue: "Che cosa pensi della vita di quartiere?", cueEnglish: "What do you think about neighborhood life?",
              nudge: "È importante + partecipare.", example: "È importante partecipare alla vita del quartiere"),
            p("it-fam-community-festival", "Every year we organize a festival in the square", "Ogni anno organizziamo una festa in piazza", ["organizziamo", "festa"],
              tip: "Organizziamo is the noi form of organizzare.", cue: "Che cosa fate insieme ogni anno?", cueEnglish: "What do you do together every year?",
              nudge: "Organizziamo una festa…", example: "Ogni anno organizziamo una festa in piazza con la musica")
          ],
          [
            b("it-fam-community-q1", "Come aiuti la tua comunità?", "How do you help your community?", ["volontariato"], "Faccio volontariato al banco alimentare il sabato",
              context: "Giulia carries a crate of oranges from the market.",
              nudge: "Say you volunteer on Saturdays.", rephrase: "Faccio volontariato…", example: "Faccio volontariato al banco alimentare il sabato"),
            b("it-fam-community-q2", "Come vanno i rapporti tra i vicini?", "How are relationships among neighbors?", ["aiutano"], "I miei vicini si aiutano sempre",
              context: "A neighbor offers to hold the door.",
              nudge: "Say your neighbors help each other.", rephrase: "I miei vicini si aiutano.", example: "I miei vicini si aiutano sempre"),
            b("it-fam-community-q3", "Che cosa fate insieme ogni anno?", "What do you all do together every year?", ["festa", "organizziamo"], "Ogni anno organizziamo una festa in piazza",
              context: "Paper lanterns hang across the street.",
              nudge: "Say you organize a festival.", rephrase: "Organizziamo una festa.", example: "Ogni anno organizziamo una festa in piazza")
          ]),

        t("it-fam-social", "Social life", "👥",
          "Giulia asks about your friends and your weekends",
          "Il venerdì sera esco con gli amici. Ci vediamo spesso per l'aperitivo. Resto in contatto con gli amici scrivendo messaggi. Un vero amico c'è sempre nel momento del bisogno.",
          [
            p("it-fam-social-friday", "On Friday evenings I go out with friends", "Il venerdì sera esco con gli amici", ["venerdi", "esco"],
              tip: "Il + day means every week on that day. Esco is uscire, to go out.", cue: "Che programmi hai per il venerdì sera?", cueEnglish: "What are your plans for Friday evening?",
              nudge: "Il venerdì sera esco…", example: "Il venerdì sera esco con gli amici e andiamo a cena"),
            p("it-fam-social-aperitivo", "We often meet up for an aperitivo", "Ci vediamo spesso per l'aperitivo", ["vediamo", "aperitivo"],
              tip: "Ci vediamo means we see each other, so we meet up.", cue: "Dove vi vedete di solito?", cueEnglish: "Where do you usually meet?",
              nudge: "Ci vediamo spesso per…", example: "Ci vediamo spesso per l'aperitivo in centro"),
            p("it-fam-social-touch", "I keep in touch with my friends by writing messages", "Resto in contatto con gli amici scrivendo messaggi", ["contatto", "messaggi"],
              tip: "Scrivendo is the gerund: by writing. Restare in contatto = keep in touch.", cue: "Come resti in contatto con gli amici lontani?", cueEnglish: "How do you keep in touch with far-away friends?",
              nudge: "Resto in contatto + scrivendo…", example: "Resto in contatto con gli amici scrivendo messaggi ogni giorno"),
            p("it-fam-social-friend", "A true friend is always there when you need them", "Un vero amico c'è sempre nel momento del bisogno", ["vero", "amico"],
              tip: "Esserci means to be there for someone. Vero amico = true friend.", cue: "Che cos'è per te l'amicizia?", cueEnglish: "What is friendship for you?",
              nudge: "Un vero amico…", example: "Un vero amico c'è sempre nel momento del bisogno")
          ],
          [
            b("it-fam-social-q1", "Che programmi hai per venerdì sera?", "What are your plans for Friday evening?", ["esco"], "Il venerdì sera esco con gli amici",
              context: "Giulia checks her phone for messages.",
              nudge: "Say you go out with friends.", rephrase: "Esco con gli amici.", example: "Il venerdì sera esco con gli amici"),
            b("it-fam-social-q2", "Dove vi vedete di solito?", "Where do you usually meet?", ["aperitivo"], "Ci vediamo spesso per l'aperitivo",
              context: "The bars on the square start to fill up.",
              nudge: "Say you meet for an aperitivo.", rephrase: "Ci vediamo per l'aperitivo.", example: "Ci vediamo spesso per l'aperitivo"),
            b("it-fam-social-q3", "Come resti in contatto con gli amici lontani?", "How do you keep in touch with distant friends?", ["messaggi"], "Resto in contatto con gli amici scrivendo messaggi",
              context: "Giulia shows you a long group chat.",
              nudge: "Say you keep in touch by writing messages.", rephrase: "Scrivendo messaggi.", example: "Resto in contatto con gli amici scrivendo messaggi")
          ]),

        // MARK: Core grammar (gram)

        t("it-gram-identity", "Essere or stare", "🔁",
          "Giulia asks who you are and how you are right now",
          "Sono di… Oggi sto a casa. Riposarsi è importante. Sono felice di essere qui.",
          [
            p("it-gram-identity-from", "I'm from…", "Sono di…", ["sono"],
              tip: "Essere for identity and origin: Sono di + city. The subject io is usually left out.", cue: "Di dove sei?", cueEnglish: "Where are you from?",
              nudge: "Sono di + your city.", example: "Sono di Boston"),
            p("it-gram-identity-home", "Today I'm staying at home", "Oggi sto a casa", ["oggi", "sto", "casa"],
              tip: "Stare is for staying put and for how you are. After a time word the verb stays in second place.", cue: "Che programmi hai per oggi?", cueEnglish: "What are your plans for today?",
              nudge: "Oggi sto a…", example: "Oggi sto a casa e studio"),
            p("it-gram-identity-rest", "Resting is important", "Riposarsi è importante", ["riposarsi", "importante"],
              tip: "An infinitive can be the subject: Riposarsi è + adjective, for a general truth.", cue: "E il riposo, che ne pensi?", cueEnglish: "And rest, what do you think?",
              nudge: "Riposarsi è…", example: "Riposarsi è importante dopo il lavoro"),
            p("it-gram-identity-happy", "I'm happy to be here", "Sono felice di essere qui", ["felice", "essere"],
              tip: "Felice ends in -e for everyone, so you never have to choose -o or -a.", cue: "Come ti senti qui?", cueEnglish: "How do you feel here?",
              nudge: "Sono felice di…", example: "Sono felice di essere qui con voi")
          ],
          [
            b("it-gram-identity-q1", "Di dove sei?", "Where are you from?", ["sono"], "Sono di…",
              context: "Giulia is meeting your friends for the first time.",
              nudge: "Say Sono di + your city.", rephrase: "Sono di…", example: "Sono di Boston"),
            b("it-gram-identity-q2", "Che programmi hai per oggi?", "What are your plans for today?", ["casa"], "Oggi sto a casa",
              context: "Rain taps the shutters.",
              nudge: "Say you're staying home.", rephrase: "Oggi sto a casa.", example: "Oggi sto a casa"),
            b("it-gram-identity-q3", "Come ti senti qui in Italia?", "How do you feel here in Italy?", ["felice"], "Sono felice di essere qui",
              context: "She spreads her arms toward the square.",
              nudge: "Say you're happy to be here.", rephrase: "Sono felice di…", example: "Sono felice di essere qui")
          ]),

        t("it-gram-past", "Passato prossimo or imperfetto", "🕰️",
          "Giulia asks what happened and what it used to be like",
          "Ieri ho fatto la spesa al mercato. Quando andavo a scuola, vivevo in campagna. Stava piovendo quando ho preso l'autobus. È stata una giornata bellissima.",
          [
            p("it-gram-past-yesterday", "Yesterday I did the shopping at the market", "Ieri ho fatto la spesa al mercato", ["ieri", "fatto", "mercato"],
              tip: "Passato prossimo (ho + participle): a finished action at a clear time.", cue: "Che cosa hai fatto ieri?", cueEnglish: "What did you do yesterday?",
              nudge: "Ieri ho + participle.", example: "Ieri ho fatto la spesa al mercato"),
            p("it-gram-past-school", "When I went to school, I lived in the countryside", "Quando andavo a scuola, vivevo in campagna", ["andavo", "vivevo", "campagna"],
              tip: "Imperfetto for background and habits: andavo, vivevo.", cue: "Dove vivevi quando andavi a scuola?", cueEnglish: "Where did you live when you went to school?",
              nudge: "Quando andavo a scuola, vivevo…", example: "Quando andavo a scuola, vivevo in campagna"),
            p("it-gram-past-raining", "It was raining when I took the bus", "Stava piovendo quando ho preso l'autobus", ["piovendo", "preso", "autobus"],
              tip: "Stava + gerund (or imperfetto) for what was going on; passato prossimo for the event.", cue: "Che tempo faceva quando hai preso l'autobus?", cueEnglish: "What was the weather like when you took the bus?",
              nudge: "Stava piovendo quando…", example: "Stava piovendo quando ho preso l'autobus"),
            p("it-gram-past-day", "It was a really beautiful day", "È stata una giornata bellissima", ["stata", "giornata", "bellissima"],
              tip: "È stata agrees with giornata (feminine), not with the speaker. Giornata stresses the whole day.", cue: "Com'è andata la giornata?", cueEnglish: "How did the day go?",
              nudge: "È stata una giornata…", example: "È stata una giornata bellissima")
          ],
          [
            b("it-gram-past-q1", "Che cosa hai fatto ieri?", "What did you do yesterday?", ["spesa", "mercato"], "Ieri ho fatto la spesa al mercato",
              context: "Giulia sees your full shopping bag.",
              nudge: "Use ieri + ho + participle.", rephrase: "Ieri ho fatto la spesa.", example: "Ieri ho fatto la spesa al mercato"),
            b("it-gram-past-q2", "Com'era la tua vita quando eri a scuola?", "What was your life like when you were at school?", ["vivevo", "campagna"], "Quando andavo a scuola, vivevo in campagna",
              context: "She asks about the place you remember.",
              nudge: "Use the imperfetto: vivevo.", rephrase: "Vivevo in campagna.", example: "Quando andavo a scuola, vivevo in campagna"),
            b("it-gram-past-q3", "Che tempo faceva quando hai preso l'autobus?", "What was the weather like when you took the bus?", ["piovendo"], "Stava piovendo quando ho preso l'autobus",
              context: "Her umbrella is still dripping.",
              nudge: "Say it was raining.", rephrase: "Stava piovendo.", example: "Stava piovendo quando ho preso l'autobus")
          ]),

        t("it-gram-pron", "Object pronouns", "👉",
          "Giulia asks who you know, who you write to and how many you want",
          "Lo conosco bene. Le scrivo ogni settimana. Ci vado ogni domenica. Ne prendo due.",
          [
            p("it-gram-pron-know", "I know him well", "Lo conosco bene", ["conosco", "bene"],
              tip: "Lo (him, it) and la (her, it) are direct objects. They go before the verb.", cue: "Conosci Marco?", cueEnglish: "Do you know Marco?",
              nudge: "Lo + verb.", example: "Lo conosco bene da anni"),
            p("it-gram-pron-write", "I write to her every week", "Le scrivo ogni settimana", ["scrivo", "settimana"],
              tip: "Gli means to him or to them. Le means to her. Both are indirect objects.", cue: "Scrivi spesso a tua madre?", cueEnglish: "Do you write to your mother often?",
              nudge: "Le + scrivo…", example: "Le scrivo ogni settimana"),
            p("it-gram-pron-there", "I go there every Sunday", "Ci vado ogni domenica", ["vado", "domenica"],
              tip: "Ci replaces a place that was already mentioned: there.", cue: "Vai spesso al mercato?", cueEnglish: "Do you often go to the market?",
              nudge: "Ci + vado…", example: "Ci vado ogni domenica mattina"),
            p("it-gram-pron-some", "I'll take two of them", "Ne prendo due", ["prendo", "due"],
              tip: "Ne stands for of it or of them. It is used with quantities.", cue: "Quanti cornetti prendi?", cueEnglish: "How many croissants are you taking?",
              nudge: "Ne + prendo + number.", example: "Ne prendo due, grazie")
          ],
          [
            b("it-gram-pron-q1", "Scrivi spesso a tua madre?", "Do you write to your mother often?", ["scrivo"], "Le scrivo ogni settimana",
              context: "Giulia waits for a train, phone in hand.",
              nudge: "Use le before the verb.", rephrase: "Le scrivo…", example: "Le scrivo ogni settimana"),
            b("it-gram-pron-q2", "Vai spesso al mercato?", "Do you go to the market often?", ["vado", "domenica"], "Ci vado ogni domenica",
              context: "You both pass the market stalls.",
              nudge: "Use ci for there.", rephrase: "Ci vado…", example: "Ci vado ogni domenica"),
            b("it-gram-pron-q3", "Quanti cornetti prendi?", "How many croissants are you taking?", ["due", "prendo"], "Ne prendo due",
              context: "The baker holds the tongs over the tray.",
              nudge: "Use ne with a number.", rephrase: "Ne prendo…", example: "Ne prendo due")
          ]),

        t("it-gram-pofor", "Per, da, di, a, in", "🎁",
          "Giulia asks who you work for, where you are going and where you live",
          "Lavoro per un'azienda. Stasera vado da Marco. Questo libro è di mia sorella. Abito a Firenze, in Toscana.",
          [
            p("it-gram-pofor-work", "I work for a company", "Lavoro per un'azienda", ["lavoro", "azienda"],
              tip: "Per introduces who or what something is for, including an employer.", cue: "Per chi lavori?", cueEnglish: "Who do you work for?",
              nudge: "Lavoro per…", example: "Lavoro per un'azienda di Milano"),
            p("it-gram-pofor-from", "Tonight I'm going to Marco's", "Stasera vado da Marco", ["stasera", "vado", "marco"],
              tip: "Da + a person means to or at that person's place.", cue: "Dove vai stasera?", cueEnglish: "Where are you going tonight?",
              nudge: "Stasera vado da + a person.", example: "Stasera vado da Marco a cena"),
            p("it-gram-pofor-poss", "This book belongs to my sister", "Questo libro è di mia sorella", ["libro", "sorella"],
              tip: "Di shows who something belongs to. Mia sorella takes no article with a singular relative.", cue: "Di chi è questo libro?", cueEnglish: "Whose book is this?",
              nudge: "Questo libro è di…", example: "Questo libro è di mia sorella"),
            p("it-gram-pofor-live", "I live in Florence, in Tuscany", "Abito a Firenze, in Toscana", ["abito", "firenze", "toscana"],
              tip: "A goes with a city, in with a region or country.", cue: "In quale città e regione abiti?", cueEnglish: "Which city and region do you live in?",
              nudge: "Abito a + city, in + region.", example: "Abito a Firenze, in Toscana")
          ],
          [
            b("it-gram-pofor-q1", "Per chi lavori?", "Who do you work for?", ["azienda"], "Lavoro per un'azienda",
              context: "Giulia straightens her badge at a lunch break.",
              nudge: "Use per + employer.", rephrase: "Lavoro per…", example: "Lavoro per un'azienda"),
            b("it-gram-pofor-q2", "Dove vai stasera?", "Where are you going tonight?", ["marco"], "Stasera vado da Marco",
              context: "The sun is going down over the roofs.",
              nudge: "Use da + a person.", rephrase: "Vado da Marco.", example: "Stasera vado da Marco"),
            b("it-gram-pofor-q3", "Di chi è questo libro?", "Whose book is this?", ["sorella"], "Questo libro è di mia sorella",
              context: "She finds a book left on the bench.",
              nudge: "Use di for whose it is.", rephrase: "È di mia sorella.", example: "Questo libro è di mia sorella")
          ]),

        t("it-gram-compare", "Comparing things", "📊",
          "Giulia asks which is faster, how the coffee is and how you feel",
          "Il treno è più veloce dell'autobus. Questo caffè è buono come quello di Napoli. È la città più bella d'Italia. Oggi sto meglio di ieri.",
          [
            p("it-gram-compare-train", "The train is faster than the bus", "Il treno è più veloce dell'autobus", ["treno", "veloce"],
              tip: "Più + adjective + di + noun. Use che when you compare two adjectives or verbs.", cue: "Il treno o l'autobus: qual è più veloce?", cueEnglish: "The train or the bus: which is faster?",
              nudge: "Il treno è più… di…", example: "Il treno è più veloce dell'autobus"),
            p("it-gram-compare-coffee", "This coffee is as good as the one in Naples", "Questo caffè è buono come quello di Napoli", ["caffe", "buono", "napoli"],
              tip: "Buono come = as good as. Quello replaces caffè.", cue: "Com'è il caffè qui rispetto a Napoli?", cueEnglish: "How is the coffee here compared to Naples?",
              nudge: "Buono come…", example: "Questo caffè è buono come quello di Napoli"),
            p("it-gram-compare-city", "It's the most beautiful city in Italy", "È la città più bella d'Italia", ["citta", "piu", "bella"],
              tip: "Superlative: article + più + adjective + di or in. Bella agrees with città.", cue: "Che cosa pensi di Firenze?", cueEnglish: "What do you think of Florence?",
              nudge: "È la città più…", example: "È la città più bella d'Italia"),
            p("it-gram-compare-better", "Today I'm doing better than yesterday", "Oggi sto meglio di ieri", ["meglio", "ieri"],
              tip: "Meglio is the adverb better (sto meglio). Migliore is the adjective (un caffè migliore).", cue: "Come stai oggi?", cueEnglish: "How are you today?",
              nudge: "Oggi sto meglio di…", example: "Oggi sto meglio di ieri")
          ],
          [
            b("it-gram-compare-q1", "Meglio il treno o l'autobus per andare in centro?", "Train or bus to get downtown?", ["veloce"], "Il treno è più veloce dell'autobus",
              context: "The tram bell rings across the square.",
              nudge: "Say the train is faster.", rephrase: "Il treno è più veloce.", example: "Il treno è più veloce dell'autobus"),
            b("it-gram-compare-q2", "Com'è il caffè qui rispetto a Napoli?", "How is the coffee here compared to Naples?", ["buono"], "Questo caffè è buono come quello di Napoli",
              context: "You both sip at the bar.",
              nudge: "Say it is as good as Naples.", rephrase: "È buono come quello di Napoli.", example: "Questo caffè è buono come quello di Napoli"),
            b("it-gram-compare-q3", "Come stai oggi?", "How are you today?", ["meglio"], "Oggi sto meglio di ieri",
              context: "Giulia noticed you were tired yesterday.",
              nudge: "Use meglio for better.", rephrase: "Sto meglio di ieri.", example: "Oggi sto meglio di ieri")
          ]),

        t("it-gram-cond", "Would and could: condizionale", "🔀",
          "Giulia plays a waiter and a shopkeeper, then asks about your dreams",
          "Vorrei un tavolo per due. Potrebbe aiutarmi, per favore? Se avessi tempo, viaggerei di più. Sarebbe bello vivere al mare.",
          [
            p("it-gram-cond-table", "I would like a table for two", "Vorrei un tavolo per due", ["vorrei", "tavolo"],
              tip: "Vorrei is a polite way to ask. It sounds softer than voglio.", cue: "Buonasera, desidera?", cueEnglish: "Good evening, what would you like? (waiter, formal)",
              nudge: "Start with Vorrei…", example: "Vorrei un tavolo per due, per favore"),
            p("it-gram-cond-help", "Could you help me, please?", "Potrebbe aiutarmi, per favore?", ["potrebbe", "aiutarmi"],
              tip: "Potrebbe is the Lei form of potere in the condizionale. Use it with strangers and shopkeepers.", cue: "Buongiorno, ha bisogno di qualcosa?", cueEnglish: "Good morning, do you need something? (shopkeeper, formal)",
              nudge: "Potrebbe + aiutarmi.", example: "Potrebbe aiutarmi, per favore?"),
            p("it-gram-cond-time", "If I had time, I would travel more", "Se avessi tempo, viaggerei di più", ["avessi", "viaggerei"],
              tip: "Se + congiuntivo imperfetto, then the condizionale: avessi… viaggerei.", cue: "Che cosa faresti con più tempo libero?", cueEnglish: "What would you do with more free time?",
              nudge: "Se avessi tempo, viaggerei…", example: "Se avessi tempo, viaggerei di più"),
            p("it-gram-cond-sea", "It would be nice to live by the sea", "Sarebbe bello vivere al mare", ["sarebbe", "bello", "vivere"],
              tip: "Sarebbe = it would be. Sarebbe bello + infinitive for a wish.", cue: "Dove vivresti, potendo scegliere?", cueEnglish: "Where would you live, if you could choose?",
              nudge: "Sarebbe bello…", example: "Sarebbe bello vivere al mare")
          ],
          [
            b("it-gram-cond-q1", "Buonasera, desidera?", "Good evening, what would you like?", ["vorrei"], "Vorrei un tavolo per due",
              context: "A waiter in a white apron greets you at the door.",
              nudge: "Ask politely with Vorrei.", rephrase: "Vorrei…", example: "Vorrei un tavolo per due"),
            b("it-gram-cond-q2", "Buongiorno, ha bisogno di qualcosa?", "Good morning, do you need something?", ["potrebbe"], "Potrebbe aiutarmi, per favore?",
              context: "A shopkeeper looks up from the counter.",
              nudge: "Use the formal Potrebbe.", rephrase: "Potrebbe aiutarmi?", example: "Potrebbe aiutarmi, per favore?"),
            b("it-gram-cond-q3", "Che cosa faresti con più tempo libero?", "What would you do with more free time?", ["viaggerei"], "Se avessi tempo, viaggerei di più",
              context: "Giulia dreams over a map.",
              nudge: "Say if you had time, you would travel.", rephrase: "Se avessi tempo, viaggerei…", example: "Se avessi tempo, viaggerei di più")
          ]),

        t("it-gram-perfect", "Trapassato prossimo", "📝",
          "Giulia asks what had already happened before something else",
          "Avevo già mangiato quando è cominciato il film. Non avevo mai visto quel film. Il negozio aveva già chiuso, così abbiamo mangiato a casa. I miei amici erano già usciti quando ho chiamato.",
          [
            p("it-gram-perfect-ate", "I had already eaten when the film started", "Avevo già mangiato quando è cominciato il film", ["avevo", "mangiato", "film"],
              tip: "Trapassato prossimo: avevo + participle, for what happened first.", cue: "Avevi cenato prima di andare al cinema?", cueEnglish: "Had you had dinner before going to the cinema?",
              nudge: "Avevo già + participle.", example: "Avevo già mangiato quando è cominciato il film"),
            p("it-gram-perfect-seen", "I had never seen that film", "Non avevo mai visto quel film", ["avevo", "visto", "film"],
              tip: "Non avevo mai + participle: had never.", cue: "Conoscevi già quel film?", cueEnglish: "Did you already know that film?",
              nudge: "Non avevo mai…", example: "Non avevo mai visto quel film"),
            p("it-gram-perfect-shop", "The shop had already closed, so we ate at home", "Il negozio aveva già chiuso, così abbiamo mangiato a casa", ["negozio", "aveva", "chiuso"],
              tip: "Aveva is the he, she or it form. Così means so.", cue: "Perché avete mangiato a casa?", cueEnglish: "Why did you eat at home?",
              nudge: "Il negozio aveva già…", example: "Il negozio aveva già chiuso, così abbiamo mangiato a casa"),
            p("it-gram-perfect-left", "My friends had already gone out when I called", "I miei amici erano già usciti quando ho chiamato", ["amici", "erano", "usciti"],
              tip: "Uscire takes essere, so the participle agrees: amici erano usciti.", cue: "Dov'erano i tuoi amici quando hai chiamato?", cueEnglish: "Where were your friends when you called?",
              nudge: "I miei amici erano già…", example: "I miei amici erano già usciti quando ho chiamato")
          ],
          [
            b("it-gram-perfect-q1", "Avevi cenato prima di andare al cinema?", "Had you eaten before going to the cinema?", ["mangiato"], "Avevo già mangiato quando è cominciato il film",
              context: "Popcorn is already in Giulia's hand.",
              nudge: "Say you had already eaten.", rephrase: "Avevo già mangiato.", example: "Avevo già mangiato quando è cominciato il film"),
            b("it-gram-perfect-q2", "Conoscevi già quel film?", "Did you already know that film?", ["visto"], "Non avevo mai visto quel film",
              context: "The credits roll on the poster.",
              nudge: "Say you had never seen it.", rephrase: "Non avevo mai visto…", example: "Non avevo mai visto quel film"),
            b("it-gram-perfect-q3", "Perché avete mangiato a casa?", "Why did you eat at home?", ["negozio", "chiuso"], "Il negozio aveva già chiuso, così abbiamo mangiato a casa",
              context: "Giulia sees the dark shop window.",
              nudge: "Say the shop had already closed.", rephrase: "Il negozio aveva già chiuso.", example: "Il negozio aveva già chiuso, così abbiamo mangiato a casa")
          ]),

        t("it-gram-relative", "Relative pronouns", "🔗",
          "Giulia asks about the friend, the book and the place you mean",
          "L'amico di cui ti ho parlato abita a Torino. Il libro che sto leggendo è molto interessante. La città in cui vivo è molto tranquilla. Ho parlato con la direttrice, la quale ha approvato il progetto.",
          [
            p("it-gram-relative-friend", "The friend I told you about lives in Turin", "L'amico di cui ti ho parlato abita a Torino", ["amico", "cui", "parlato"],
              tip: "Preposition + cui: di cui = about whom. Che cannot take a preposition.", cue: "Chi abita a Torino?", cueEnglish: "Who lives in Turin?",
              nudge: "L'amico di cui…", example: "L'amico di cui ti ho parlato abita a Torino"),
            p("it-gram-relative-book", "The book I'm reading is very interesting", "Il libro che sto leggendo è molto interessante", ["libro", "che", "leggendo"],
              tip: "Che is who, which or that, as subject or direct object.", cue: "Che cosa pensi del libro?", cueEnglish: "What do you think of the book?",
              nudge: "Il libro che sto…", example: "Il libro che sto leggendo è molto interessante"),
            p("it-gram-relative-city", "The city where I live is very quiet", "La città in cui vivo è molto tranquilla", ["citta", "cui", "vivo"],
              tip: "In cui = in which, so where. Tranquilla agrees with città.", cue: "Com'è il posto dove vivi?", cueEnglish: "What is the place where you live like?",
              nudge: "La città in cui…", example: "La città in cui vivo è molto tranquilla"),
            p("it-gram-relative-quale", "I spoke with the director, who approved the project", "Ho parlato con la direttrice, la quale ha approvato il progetto", ["direttrice", "quale", "progetto"],
              tip: "La quale agrees with the noun it refers to. It is more formal than che and clears up who is meant.", cue: "Che cosa ha deciso la direttrice?", cueEnglish: "What did the director decide?",
              nudge: "…la quale ha approvato…", example: "Ho parlato con la direttrice, la quale ha approvato il progetto")
          ],
          [
            b("it-gram-relative-q1", "Chi abita a Torino?", "Who lives in Turin?", ["amico", "cui"], "L'amico di cui ti ho parlato abita a Torino",
              context: "Giulia is planning a weekend trip.",
              nudge: "Use di cui for about whom.", rephrase: "L'amico di cui ti ho parlato.", example: "L'amico di cui ti ho parlato abita a Torino"),
            b("it-gram-relative-q2", "Che cosa pensi di quel libro?", "What do you think of that book?", ["leggendo", "interessante"], "Il libro che sto leggendo è molto interessante",
              context: "A bookshop window catches her eye.",
              nudge: "Use che for the book you're reading.", rephrase: "Il libro che sto leggendo…", example: "Il libro che sto leggendo è molto interessante"),
            b("it-gram-relative-q3", "Com'è il posto dove vivi?", "What is the place where you live like?", ["tranquilla", "citta"], "La città in cui vivo è molto tranquilla",
              context: "She asks over the noise of the street.",
              nudge: "Use in cui for where.", rephrase: "La città in cui vivo…", example: "La città in cui vivo è molto tranquilla")
          ]),

        t("it-gram-subj", "Congiuntivo presente", "💭",
          "Giulia asks what you think, hope and feel",
          "Penso che sia vero. Spero che tu possa venire. È importante che tutti abbiano la possibilità di parlare. Mi fa piacere che tu sia qui.",
          [
            p("it-gram-subj-think", "I think it's true", "Penso che sia vero", ["penso", "sia", "vero"],
              tip: "Penso che + congiuntivo. Sia is the congiuntivo presente of essere.", cue: "Che cosa pensi della notizia?", cueEnglish: "What do you think about the news?",
              nudge: "Penso che sia…", example: "Penso che sia vero"),
            p("it-gram-subj-hope", "I hope you can come", "Spero che tu possa venire", ["spero", "possa", "venire"],
              tip: "Sperare che + congiuntivo. Possa is potere, with tu.", cue: "Domani c'è la festa. Che cosa speri?", cueEnglish: "The party is tomorrow. What do you hope?",
              nudge: "Spero che tu…", example: "Spero che tu possa venire"),
            p("it-gram-subj-important", "It's important that everyone has the chance to speak", "È importante che tutti abbiano la possibilità di parlare", ["importante", "abbiano", "possibilita"],
              tip: "Impersonal expressions like è importante che take the congiuntivo. Abbiano is avere with tutti.", cue: "Perché è importante il dialogo?", cueEnglish: "Why is dialogue important?",
              nudge: "È importante che tutti…", example: "È importante che tutti abbiano la possibilità di parlare"),
            p("it-gram-subj-glad", "I'm glad you are here", "Mi fa piacere che tu sia qui", ["piacere", "sia"],
              tip: "Mi fa piacere che + congiuntivo. It works for anyone, with no -o or -a ending to choose.", cue: "Eccomi, sono appena arrivata!", cueEnglish: "Here I am, I just got here!",
              nudge: "Mi fa piacere che tu…", example: "Mi fa piacere che tu sia qui")
          ],
          [
            b("it-gram-subj-q1", "Che cosa pensi della notizia?", "What do you think about the news?", ["penso", "vero"], "Penso che sia vero",
              context: "A headline lights up Giulia's phone.",
              nudge: "Use penso che + sia.", rephrase: "Penso che sia…", example: "Penso che sia vero"),
            b("it-gram-subj-q2", "Domani c'è la festa. Che cosa speri?", "The party is tomorrow. What do you hope?", ["spero", "possa"], "Spero che tu possa venire",
              context: "Giulia holds out an invitation.",
              nudge: "Use spero che + possa.", rephrase: "Spero che tu possa…", example: "Spero che tu possa venire"),
            b("it-gram-subj-q3", "Perché è importante il dialogo?", "Why is dialogue important?", ["abbiano", "possibilita"], "È importante che tutti abbiano la possibilità di parlare",
              context: "A town meeting is about to begin.",
              nudge: "Use è importante che + abbiano.", rephrase: "È importante che tutti…", example: "È importante che tutti abbiano la possibilità di parlare")
          ]),

        t("it-gram-passive", "Passive: essere and si", "🪧",
          "Giulia asks who built, wrote and sells things",
          "Il ponte è stato costruito nell'Ottocento. In questo negozio si vendono prodotti locali. La lettera è stata scritta da mio nonno. In Svizzera si parla anche italiano.",
          [
            p("it-gram-passive-bridge", "The bridge was built in the nineteenth century", "Il ponte è stato costruito nell'Ottocento", ["ponte", "costruito", "ottocento"],
              tip: "Essere + participle: è stato costruito. The participle agrees with ponte.", cue: "Da quanto tempo c'è questo ponte?", cueEnglish: "How long has this bridge been here?",
              nudge: "Il ponte è stato…", example: "Il ponte è stato costruito nell'Ottocento"),
            p("it-gram-passive-shop", "In this shop local products are sold", "In questo negozio si vendono prodotti locali", ["vendono", "prodotti", "locali"],
              tip: "Si passivante: si + verb. The verb agrees with the thing: si vendono prodotti.", cue: "Che cosa si vende in questo negozio?", cueEnglish: "What do they sell in this shop?",
              nudge: "Si vendono + what.", example: "In questo negozio si vendono prodotti locali"),
            p("it-gram-passive-letter", "The letter was written by my grandfather", "La lettera è stata scritta da mio nonno", ["lettera", "scritta", "nonno"],
              tip: "È stata scritta agrees with lettera. Da introduces who did it.", cue: "Chi ha scritto questa lettera?", cueEnglish: "Who wrote this letter?",
              nudge: "La lettera è stata scritta da…", example: "La lettera è stata scritta da mio nonno"),
            p("it-gram-passive-swiss", "In Switzerland Italian is spoken too", "In Svizzera si parla anche italiano", ["svizzera", "parla", "italiano"],
              tip: "Si parla = is spoken. A singular thing takes a singular verb.", cue: "Dove si parla italiano oltre all'Italia?", cueEnglish: "Where is Italian spoken besides Italy?",
              nudge: "In Svizzera si…", example: "In Svizzera si parla anche italiano")
          ],
          [
            b("it-gram-passive-q1", "Da quanto tempo c'è questo ponte?", "How long has this bridge been here?", ["costruito", "ottocento"], "Il ponte è stato costruito nell'Ottocento",
              context: "You and Giulia lean on an old stone parapet.",
              nudge: "Use è stato costruito.", rephrase: "È stato costruito nell'Ottocento.", example: "Il ponte è stato costruito nell'Ottocento"),
            b("it-gram-passive-q2", "Che cosa si vende in questo negozio?", "What do they sell in this shop?", ["prodotti", "vendono"], "In questo negozio si vendono prodotti locali",
              context: "Baskets of cheese line the shelves.",
              nudge: "Use si vendono.", rephrase: "Si vendono prodotti locali.", example: "In questo negozio si vendono prodotti locali"),
            b("it-gram-passive-q3", "Chi ha scritto questa lettera?", "Who wrote this letter?", ["nonno"], "La lettera è stata scritta da mio nonno",
              context: "Giulia holds a yellowed envelope.",
              nudge: "Use è stata scritta da…", rephrase: "È stata scritta da mio nonno.", example: "La lettera è stata scritta da mio nonno")
          ]),

        // MARK: Language and culture (lang)

        t("it-lang-world", "Italian in the world", "🌍",
          "Giulia asks where Italian is spoken and who learns it",
          "L'italiano si parla in Italia, in Svizzera e a San Marino. Ci sono molti dialetti e ogni regione ha il suo accento. Milioni di persone nel mondo studiano l'italiano. In Argentina e in Brasile molte persone hanno origini italiane.",
          [
            p("it-lang-world-where", "Italian is spoken in Italy, Switzerland and San Marino", "L'italiano si parla in Italia, in Svizzera e a San Marino", ["italiano", "svizzera", "marino"],
              tip: "Si parla is the impersonal passive: is spoken. Countries take in, the small republic takes a.", cue: "Dove si parla italiano?", cueEnglish: "Where is Italian spoken?",
              nudge: "L'italiano si parla in…", example: "L'italiano si parla in Italia, in Svizzera e a San Marino"),
            p("it-lang-world-dialects", "There are many dialects, and every region has its own accent", "Ci sono molti dialetti e ogni regione ha il suo accento", ["dialetti", "regione", "accento"],
              tip: "Ogni is always singular: ogni regione ha.", cue: "Tutti parlano allo stesso modo?", cueEnglish: "Does everyone speak the same way?",
              nudge: "Ci sono molti dialetti e…", example: "Ci sono molti dialetti e ogni regione ha il suo accento"),
            p("it-lang-world-learners", "Millions of people around the world study Italian", "Milioni di persone nel mondo studiano l'italiano", ["milioni", "studiano"],
              tip: "Milioni di + noun. The verb is plural: studiano.", cue: "Quante persone studiano l'italiano fuori dall'Italia?", cueEnglish: "How many people study Italian outside Italy?",
              nudge: "Milioni di persone…", example: "Milioni di persone nel mondo studiano l'italiano"),
            p("it-lang-world-roots", "In Argentina and Brazil many people have Italian roots", "In Argentina e in Brasile molte persone hanno origini italiane", ["argentina", "brasile", "origini"],
              tip: "Avere origini italiane means to have Italian roots.", cue: "Dove vivono molti discendenti di italiani?", cueEnglish: "Where do many descendants of Italians live?",
              nudge: "In Argentina e in Brasile…", example: "In Argentina e in Brasile molte persone hanno origini italiane")
          ],
          [
            b("it-lang-world-q1", "Dove si parla italiano, oltre che in Italia?", "Where is Italian spoken, besides Italy?", ["svizzera", "marino"], "L'italiano si parla in Italia, in Svizzera e a San Marino",
              context: "Giulia spreads a map on the table.",
              nudge: "Name Switzerland and San Marino.", rephrase: "L'italiano si parla in…", example: "L'italiano si parla in Italia, in Svizzera e a San Marino"),
            b("it-lang-world-q2", "Tutti parlano allo stesso modo?", "Does everyone speak the same way?", ["dialetti", "accento"], "Ci sono molti dialetti e ogni regione ha il suo accento",
              context: "A Sicilian and a Venetian argue happily at the next table.",
              nudge: "Say there are many dialects.", rephrase: "Ci sono molti dialetti.", example: "Ci sono molti dialetti e ogni regione ha il suo accento"),
            b("it-lang-world-q3", "Quante persone studiano la nostra lingua?", "How many people study our language?", ["milioni"], "Milioni di persone nel mondo studiano l'italiano",
              context: "Giulia is proud of the numbers.",
              nudge: "Say millions of people.", rephrase: "Milioni di persone…", example: "Milioni di persone nel mondo studiano l'italiano")
          ]),

        t("it-lang-customs", "Customs and celebrations", "🎊",
          "Giulia asks about holidays and food traditions",
          "A Pasquetta facciamo un picnic. A Natale tutta la famiglia si riunisce a tavola. A Capodanno si mangiano le lenticchie per portare fortuna. Mi piacciono le maschere di Carnevale.",
          [
            p("it-lang-customs-pasquetta", "On Easter Monday we have a picnic", "A Pasquetta facciamo un picnic", ["pasquetta", "picnic"],
              tip: "Pasquetta is Easter Monday, the day for an outing in the country.", cue: "Come passate il lunedì di Pasqua?", cueEnglish: "How do you spend Easter Monday?",
              nudge: "A Pasquetta facciamo…", example: "A Pasquetta facciamo un picnic con gli amici"),
            p("it-lang-customs-christmas", "At Christmas the whole family gathers at the table", "A Natale tutta la famiglia si riunisce a tavola", ["natale", "famiglia", "tavola"],
              tip: "Tutta la famiglia is singular, so the verb is singular too: si riunisce.", cue: "Come si festeggia il Natale in famiglia?", cueEnglish: "How is Christmas celebrated in the family?",
              nudge: "A Natale tutta la famiglia…", example: "A Natale tutta la famiglia si riunisce a tavola"),
            p("it-lang-customs-lentils", "At New Year's we eat lentils for good luck", "A Capodanno si mangiano le lenticchie per portare fortuna", ["capodanno", "lenticchie"],
              tip: "Si mangiano agrees with le lenticchie. Per + infinitive gives the purpose.", cue: "Che cosa si mangia a Capodanno?", cueEnglish: "What do people eat at New Year's?",
              nudge: "A Capodanno si mangiano…", example: "A Capodanno si mangiano le lenticchie per portare fortuna"),
            p("it-lang-customs-carnival", "I like the Carnival masks", "Mi piacciono le maschere di Carnevale", ["piacciono", "maschere", "carnevale"],
              tip: "Piacere agrees with what is liked: piace for one thing, piacciono for several.", cue: "Quali feste ti piacciono di più?", cueEnglish: "Which holidays do you like most?",
              nudge: "Mi piacciono…", example: "Mi piacciono le maschere di Carnevale")
          ],
          [
            b("it-lang-customs-q1", "Come passate il lunedì di Pasqua?", "How do you spend Easter Monday?", ["pasquetta", "picnic"], "A Pasquetta facciamo un picnic",
              context: "The first warm weekend of spring.",
              nudge: "Say what you do on Pasquetta.", rephrase: "A Pasquetta facciamo…", example: "A Pasquetta facciamo un picnic"),
            b("it-lang-customs-q2", "Che cosa si mangia l'ultimo dell'anno?", "What do people eat on New Year's Eve?", ["lenticchie"], "A Capodanno si mangiano le lenticchie per portare fortuna",
              context: "Giulia stirs a pot in her kitchen.",
              nudge: "Say lentils bring good luck.", rephrase: "Si mangiano le lenticchie.", example: "A Capodanno si mangiano le lenticchie per portare fortuna"),
            b("it-lang-customs-q3", "Come si festeggia il Natale in famiglia?", "How is Christmas celebrated at home?", ["tavola"], "A Natale tutta la famiglia si riunisce a tavola",
              context: "She lays out an extra place setting.",
              nudge: "Say the family gathers at the table.", rephrase: "Tutta la famiglia si riunisce a tavola.", example: "A Natale tutta la famiglia si riunisce a tavola")
          ]),

        t("it-lang-register", "Formal or casual", "🗣️",
          "Giulia plays a shopkeeper, then a friend, and asks you to switch register",
          "Mi scusi, potrebbe aiutarmi? Ciao, come va? Possiamo darci del tu? La ringrazio per il suo tempo.",
          [
            p("it-lang-register-formal", "Excuse me, could you help me?", "Mi scusi, potrebbe aiutarmi?", ["scusi", "potrebbe"],
              tip: "Mi scusi and potrebbe are Lei forms. Use them with strangers, shopkeepers and elders.", cue: "Buongiorno, mi dica.", cueEnglish: "Good morning, how can I help? (shopkeeper, formal)",
              nudge: "Mi scusi, potrebbe…", example: "Mi scusi, potrebbe aiutarmi?"),
            p("it-lang-register-casual", "Hi, how's it going?", "Ciao, come va?", ["ciao", "come", "va"],
              tip: "Ciao and come va are for friends and peers, who are on tu terms.", cue: "Ciao! Da quanto tempo!", cueEnglish: "Hi! It's been a while!",
              nudge: "Ciao, come…", example: "Ciao, come va?"),
            p("it-lang-register-tu", "Shall we use tu with each other?", "Possiamo darci del tu?", ["possiamo", "darci", "tu"],
              tip: "Darsi del tu means to start using tu. The older person usually offers.", cue: "Ormai ci conosciamo da un po'.", cueEnglish: "We've known each other a while now.",
              nudge: "Possiamo darci…", example: "Possiamo darci del tu?"),
            p("it-lang-register-thanks", "Thank you for your time", "La ringrazio per il suo tempo", ["ringrazio", "tempo"],
              tip: "La is the Lei object pronoun. Suo is the formal your.", cue: "Ecco, abbiamo finito.", cueEnglish: "There, we're done. (formal)",
              nudge: "La ringrazio per…", example: "La ringrazio per il suo tempo")
          ],
          [
            b("it-lang-register-q1", "Buongiorno, mi dica.", "Good morning, how can I help? (shopkeeper)", ["potrebbe"], "Mi scusi, potrebbe aiutarmi?",
              context: "An older shopkeeper waits behind the counter.",
              nudge: "Ask formally, with Lei.", rephrase: "Mi scusi, potrebbe…", example: "Mi scusi, potrebbe aiutarmi?"),
            b("it-lang-register-q2", "Ciao! Da quanto tempo!", "Hi! It's been a while!", ["come+va"], "Ciao, come va?",
              context: "An old friend waves from across the street.",
              nudge: "Greet a friend casually.", rephrase: "Ciao, come va?", example: "Ciao, come va?"),
            b("it-lang-register-q3", "Ormai ci conosciamo da un po'.", "We've known each other a while now.", ["darci"], "Possiamo darci del tu?",
              context: "Giulia smiles; you have been formal all evening.",
              nudge: "Offer to switch to tu.", rephrase: "Possiamo darci del tu?", example: "Possiamo darci del tu?")
          ]),

        // MARK: Art and creativity (art)

        t("it-art-visual", "Murals and painting", "🎨",
          "Giulia shows you a mural and asks what it means",
          "Questo murale racconta la storia del quartiere. Il pittore usa colori vivaci. Mi colpisce il dettaglio. L'arte riflette la comunità.",
          [
            p("it-art-visual-story", "This mural tells the story of the neighborhood", "Questo murale racconta la storia del quartiere", ["murale", "storia"],
              tip: "Raccontare means to tell a story.", cue: "Che cosa vedi in questo murale?", cueEnglish: "What do you see in this mural?",
              nudge: "Questo murale racconta…", example: "Questo murale racconta la storia del quartiere"),
            p("it-art-visual-colors", "The painter uses bright colors", "Il pittore usa colori vivaci", ["pittore", "colori", "vivaci"],
              tip: "Colori vivaci: vivace becomes vivaci in the plural.", cue: "Ti piace lo stile?", cueEnglish: "Do you like the style?",
              nudge: "Il pittore usa…", example: "Il pittore usa colori vivaci"),
            p("it-art-visual-detail", "The detail strikes me", "Mi colpisce il dettaglio", ["colpisce", "dettaglio"],
              tip: "Mi colpisce works like mi piace: the thing is the subject.", cue: "Che effetto ti fa?", cueEnglish: "How does it make you feel?",
              nudge: "Mi colpisce…", example: "Mi colpisce il dettaglio"),
            p("it-art-visual-reflect", "Art reflects the community", "L'arte riflette la comunità", ["arte", "riflette", "comunita"],
              tip: "Riflettere means to reflect. Note the accent on comunità.", cue: "Perché l'arte è importante per una città?", cueEnglish: "Why is art important for a city?",
              nudge: "L'arte riflette…", example: "L'arte riflette la comunità")
          ],
          [
            b("it-art-visual-q1", "Che cosa racconta questo murale?", "What does this mural tell?", ["storia", "quartiere"], "Questo murale racconta la storia del quartiere",
              context: "Warm ochre paint covers a whole wall.",
              nudge: "Say it tells the story of the neighborhood.", rephrase: "Racconta la storia del quartiere.", example: "Questo murale racconta la storia del quartiere"),
            b("it-art-visual-q2", "Ti piace lo stile?", "Do you like the style?", ["colori", "vivaci"], "Il pittore usa colori vivaci",
              context: "Giulia steps back to see the whole image.",
              nudge: "Mention the bright colors.", rephrase: "Il pittore usa colori…", example: "Il pittore usa colori vivaci"),
            b("it-art-visual-q3", "Perché l'arte è importante per una città?", "Why is art important for a city?", ["riflette"], "L'arte riflette la comunità",
              context: "A small crowd has gathered around the wall.",
              nudge: "Say art reflects the community.", rephrase: "L'arte riflette…", example: "L'arte riflette la comunità")
          ]),

        t("it-art-music", "Music and dance", "💃",
          "Giulia asks what music moves you",
          "Ascolto un po' di tutto, ma amo l'opera. Verdi ha scritto molte opere famose. Alle feste di paese si balla la tarantella. Suono la chitarra da dodici anni.",
          [
            p("it-art-music-taste", "I listen to a bit of everything, but I love opera", "Ascolto un po' di tutto, ma amo l'opera", ["ascolto", "opera"],
              tip: "Un po' di tutto means a bit of everything. Amo is stronger than mi piace.", cue: "Che musica ascolti?", cueEnglish: "What music do you listen to?",
              nudge: "Ascolto un po' di tutto, ma…", example: "Ascolto un po' di tutto, ma amo l'opera"),
            p("it-art-music-verdi", "Verdi wrote many famous operas", "Verdi ha scritto molte opere famose", ["verdi", "opere", "famose"],
              tip: "Opere is the plural of opera. Famose agrees with it.", cue: "Chi era Giuseppe Verdi?", cueEnglish: "Who was Giuseppe Verdi?",
              nudge: "Verdi ha scritto…", example: "Verdi ha scritto molte opere famose"),
            p("it-art-music-dance", "At village festivals people dance the tarantella", "Alle feste di paese si balla la tarantella", ["feste", "balla", "tarantella"],
              tip: "Si balla is impersonal: people dance. The tarantella is a folk dance from southern Italy.", cue: "Che balli ci sono alle feste di paese?", cueEnglish: "What dances are there at village festivals?",
              nudge: "Alle feste di paese si…", example: "Alle feste di paese si balla la tarantella"),
            p("it-art-music-guitar", "I've played the guitar for twelve years", "Suono la chitarra da dodici anni", ["suono", "chitarra"],
              tip: "Present tense + da = for, when it is still going on.", cue: "Da quanto suoni uno strumento?", cueEnglish: "How long have you played an instrument?",
              nudge: "Suono la chitarra da…", example: "Suono la chitarra da dodici anni")
          ],
          [
            b("it-art-music-q1", "Che musica ascolti di solito?", "What music do you usually listen to?", ["opera", "tutto"], "Ascolto un po' di tutto, ma amo l'opera",
              context: "A street violinist starts a tune nearby.",
              nudge: "Say you love opera.", rephrase: "Amo l'opera.", example: "Ascolto un po' di tutto, ma amo l'opera"),
            b("it-art-music-q2", "Sai chi era Giuseppe Verdi?", "Do you know who Giuseppe Verdi was?", ["opere"], "Verdi ha scritto molte opere famose",
              context: "You pass a theater with a Verdi poster.",
              nudge: "Say he wrote famous operas.", rephrase: "Ha scritto molte opere.", example: "Verdi ha scritto molte opere famose"),
            b("it-art-music-q3", "Da quanto tempo suoni?", "How long have you been playing?", ["chitarra"], "Suono la chitarra da dodici anni",
              context: "Giulia spots the case on your back.",
              nudge: "Use suono + da.", rephrase: "Suono la chitarra da…", example: "Suono la chitarra da dodici anni")
          ]),

        t("it-art-architecture", "Architecture", "🏛️",
          "Giulia walks you past old buildings and asks what you notice",
          "Questa chiesa è più antica della piazza. Il Duomo ha una cupola enorme. Il barocco è lo stile che mi piace di più. Molti palazzi antichi sono stati restaurati.",
          [
            p("it-art-architecture-older", "This church is older than the square", "Questa chiesa è più antica della piazza", ["chiesa", "antica"],
              tip: "Più + adjective + di + noun. Antica agrees with chiesa.", cue: "Qual è più antica, la chiesa o la piazza?", cueEnglish: "Which is older, the church or the square?",
              nudge: "Questa chiesa è più…", example: "Questa chiesa è più antica della piazza"),
            p("it-art-architecture-dome", "The cathedral has an enormous dome", "Il Duomo ha una cupola enorme", ["duomo", "cupola"],
              tip: "Il Duomo is the cathedral. Enorme is the same for masculine and feminine.", cue: "Che cosa ha di speciale il Duomo?", cueEnglish: "What is special about the cathedral?",
              nudge: "Il Duomo ha…", example: "Il Duomo ha una cupola enorme"),
            p("it-art-architecture-baroque", "Baroque is the style I like best", "Il barocco è lo stile che mi piace di più", ["barocco", "stile", "piace"],
              tip: "Lo stile che mi piace is a relative clause. Di più means most.", cue: "Qual è il tuo stile preferito?", cueEnglish: "What is your favorite style?",
              nudge: "Il barocco è lo stile che…", example: "Il barocco è lo stile che mi piace di più"),
            p("it-art-architecture-restored", "Many old buildings have been restored", "Molti palazzi antichi sono stati restaurati", ["palazzi", "restaurati"],
              tip: "Sono stati restaurati: passive, agreeing with palazzi.", cue: "Come si conservano i palazzi antichi?", cueEnglish: "How are old buildings preserved?",
              nudge: "Molti palazzi antichi sono stati…", example: "Molti palazzi antichi sono stati restaurati")
          ],
          [
            b("it-art-architecture-q1", "È più vecchia la chiesa o la piazza?", "Which is older, the church or the square?", ["antica"], "Questa chiesa è più antica della piazza",
              context: "Pigeons scatter from the church steps.",
              nudge: "Compare the church and the square.", rephrase: "La chiesa è più antica.", example: "Questa chiesa è più antica della piazza"),
            b("it-art-architecture-q2", "Che cosa ha di speciale il Duomo?", "What is special about the cathedral?", ["cupola"], "Il Duomo ha una cupola enorme",
              context: "Giulia points up at the red tiles.",
              nudge: "Mention the dome.", rephrase: "Ha una cupola enorme.", example: "Il Duomo ha una cupola enorme"),
            b("it-art-architecture-q3", "Qual è il tuo stile architettonico preferito?", "What is your favorite architectural style?", ["barocco"], "Il barocco è lo stile che mi piace di più",
              context: "You stand under an ornate façade.",
              nudge: "Name your favorite style.", rephrase: "Il barocco è lo stile che…", example: "Il barocco è lo stile che mi piace di più")
          ]),

        t("it-art-fashion", "Fashion and style", "👗",
          "Giulia compliments your outfit and asks about your style",
          "La moda italiana è famosa in tutto il mondo. Preferisco uno stile semplice ed elegante. Ho comprato questa giacca al mercato. La qualità conta più della quantità.",
          [
            p("it-art-fashion-world", "Italian fashion is famous all over the world", "La moda italiana è famosa in tutto il mondo", ["moda", "famosa", "mondo"],
              tip: "Famosa agrees with moda. In tutto il mondo means all over the world.", cue: "Perché Milano è così conosciuta?", cueEnglish: "Why is Milan so well known?",
              nudge: "La moda italiana è…", example: "La moda italiana è famosa in tutto il mondo"),
            p("it-art-fashion-style", "I prefer a simple, elegant style", "Preferisco uno stile semplice ed elegante", ["preferisco", "semplice", "elegante"],
              tip: "Ed instead of e before a word starting with e. Semplice and elegante work for any noun.", cue: "Che stile preferisci?", cueEnglish: "What style do you prefer?",
              nudge: "Preferisco uno stile…", example: "Preferisco uno stile semplice ed elegante"),
            p("it-art-fashion-jacket", "I bought this jacket at the market", "Ho comprato questa giacca al mercato", ["comprato", "giacca"],
              tip: "Ho comprato: passato prossimo with avere.", cue: "Che bella giacca! Dove l'hai comprata?", cueEnglish: "What a nice jacket! Where did you buy it?",
              nudge: "Ho comprato questa giacca…", example: "Ho comprato questa giacca al mercato"),
            p("it-art-fashion-quality", "Quality matters more than quantity", "La qualità conta più della quantità", ["qualita", "conta", "quantita"],
              tip: "Più + di + noun to compare. Contare here means to matter.", cue: "Meglio comprare tanto o comprare bene?", cueEnglish: "Better to buy a lot or to buy well?",
              nudge: "La qualità conta…", example: "La qualità conta più della quantità")
          ],
          [
            b("it-art-fashion-q1", "Come viene vista la moda italiana?", "How is Italian fashion seen?", ["famosa"], "La moda italiana è famosa in tutto il mondo",
              context: "Shop windows glitter along the street.",
              nudge: "Say it is famous worldwide.", rephrase: "È famosa in tutto il mondo.", example: "La moda italiana è famosa in tutto il mondo"),
            b("it-art-fashion-q2", "Che stile preferisci?", "What style do you prefer?", ["semplice", "elegante"], "Preferisco uno stile semplice ed elegante",
              context: "Giulia holds up two scarves.",
              nudge: "Say simple and elegant.", rephrase: "Preferisco uno stile semplice.", example: "Preferisco uno stile semplice ed elegante"),
            b("it-art-fashion-q3", "Dove hai comprato la giacca?", "Where did you buy the jacket?", ["mercato"], "Ho comprato questa giacca al mercato",
              context: "She touches the sleeve with admiration.",
              nudge: "Say you bought it at the market.", rephrase: "Al mercato.", example: "Ho comprato questa giacca al mercato")
          ]),

        // MARK: Science and technology (sci)

        t("it-sci-phone", "My phone and me", "📱",
          "Giulia asks how you use your phone",
          "Uso il telefono tutto il giorno. Ho scaricato un'app per imparare l'italiano. Senza il telefono non so come orientarmi. Di notte spengo le notifiche.",
          [
            p("it-sci-phone-day", "I use my phone all day", "Uso il telefono tutto il giorno", ["uso", "telefono"],
              tip: "Tutto il giorno means all day long.", cue: "Quanto tempo passi al telefono?", cueEnglish: "How much time do you spend on your phone?",
              nudge: "Uso il telefono…", example: "Uso il telefono tutto il giorno"),
            p("it-sci-phone-app", "I downloaded an app to learn Italian", "Ho scaricato un'app per imparare l'italiano", ["scaricato", "app", "imparare"],
              tip: "Scaricare means to download. Per + infinitive gives the purpose.", cue: "Come impari le lingue con il telefono?", cueEnglish: "How do you learn languages with your phone?",
              nudge: "Ho scaricato un'app per…", example: "Ho scaricato un'app per imparare l'italiano"),
            p("it-sci-phone-lost", "Without my phone I don't know how to find my way", "Senza il telefono non so come orientarmi", ["senza", "telefono", "orientarmi"],
              tip: "Orientarsi means to find your way around. It avoids a masculine or feminine adjective.", cue: "Che cosa succede se dimentichi il telefono a casa?", cueEnglish: "What happens if you forget your phone at home?",
              nudge: "Senza il telefono non so…", example: "Senza il telefono non so come orientarmi"),
            p("it-sci-phone-night", "At night I turn off the notifications", "Di notte spengo le notifiche", ["notte", "spengo", "notifiche"],
              tip: "Spengo is io of spegnere, an irregular verb.", cue: "Che cosa fai con le notifiche?", cueEnglish: "What do you do with notifications?",
              nudge: "Di notte spengo…", example: "Di notte spengo le notifiche")
          ],
          [
            b("it-sci-phone-q1", "Quanto tempo passi al telefono?", "How much time do you spend on your phone?", ["uso", "giorno"], "Uso il telefono tutto il giorno",
              context: "Giulia's screen lights up with another message.",
              nudge: "Say all day.", rephrase: "Uso il telefono…", example: "Uso il telefono tutto il giorno"),
            b("it-sci-phone-q2", "Come impari le lingue con il telefono?", "How do you learn languages with your phone?", ["scaricato", "app"], "Ho scaricato un'app per imparare l'italiano",
              context: "She points at your language app.",
              nudge: "Say you downloaded an app.", rephrase: "Ho scaricato un'app.", example: "Ho scaricato un'app per imparare l'italiano"),
            b("it-sci-phone-q3", "Che cosa succede se dimentichi il telefono a casa?", "What happens if you forget your phone at home?", ["senza", "orientarmi"], "Senza il telefono non so come orientarmi",
              context: "You both stand at a confusing crossroads.",
              nudge: "Say you can't find your way without it.", rephrase: "Non so come orientarmi.", example: "Senza il telefono non so come orientarmi")
          ]),

        t("it-sci-innov", "Innovation", "🔬",
          "Giulia asks what innovation means to you",
          "Una nuova invenzione può cambiare la vita quotidiana. Molti ricercatori italiani vanno a lavorare all'estero. I robot aiutano i medici in sala operatoria. L'innovazione ha bisogno di investimenti.",
          [
            p("it-sci-innov-invention", "A new invention can change everyday life", "Una nuova invenzione può cambiare la vita quotidiana", ["invenzione", "cambiare"],
              tip: "Può + infinitive: can. Quotidiana agrees with vita.", cue: "Che cosa può fare una nuova tecnologia?", cueEnglish: "What can a new technology do?",
              nudge: "Una nuova invenzione può…", example: "Una nuova invenzione può cambiare la vita quotidiana"),
            p("it-sci-innov-abroad", "Many Italian researchers go to work abroad", "Molti ricercatori italiani vanno a lavorare all'estero", ["ricercatori", "estero"],
              tip: "All'estero means abroad. Vanno a + infinitive: they go to do.", cue: "Perché alcuni ricercatori lasciano l'Italia?", cueEnglish: "Why do some researchers leave Italy?",
              nudge: "Molti ricercatori vanno…", example: "Molti ricercatori italiani vanno a lavorare all'estero"),
            p("it-sci-innov-robots", "Robots help doctors in the operating room", "I robot aiutano i medici in sala operatoria", ["robot", "medici", "operatoria"],
              tip: "Robot does not change in the plural. Aiutare takes a direct object.", cue: "Come aiutano i robot in ospedale?", cueEnglish: "How do robots help in a hospital?",
              nudge: "I robot aiutano…", example: "I robot aiutano i medici in sala operatoria"),
            p("it-sci-innov-invest", "Innovation needs investment", "L'innovazione ha bisogno di investimenti", ["innovazione", "investimenti"],
              tip: "Avere bisogno di + noun means to need.", cue: "Che cosa serve per innovare?", cueEnglish: "What do you need to innovate?",
              nudge: "L'innovazione ha bisogno di…", example: "L'innovazione ha bisogno di investimenti")
          ],
          [
            b("it-sci-innov-q1", "Che cosa può fare una nuova tecnologia?", "What can a new technology do?", ["invenzione", "cambiare"], "Una nuova invenzione può cambiare la vita quotidiana",
              context: "Giulia shows you a gadget at a fair.",
              nudge: "Say it can change daily life.", rephrase: "Può cambiare la vita quotidiana.", example: "Una nuova invenzione può cambiare la vita quotidiana"),
            b("it-sci-innov-q2", "Perché alcuni ricercatori lasciano l'Italia?", "Why do some researchers leave Italy?", ["estero"], "Molti ricercatori italiani vanno a lavorare all'estero",
              context: "Giulia's cousin just moved to Zurich.",
              nudge: "Say they go abroad to work.", rephrase: "Vanno a lavorare all'estero.", example: "Molti ricercatori italiani vanno a lavorare all'estero"),
            b("it-sci-innov-q3", "Che cosa serve per innovare?", "What do you need to innovate?", ["investimenti"], "L'innovazione ha bisogno di investimenti",
              context: "A lab door stands half open.",
              nudge: "Say it needs investment.", rephrase: "Ha bisogno di investimenti.", example: "L'innovazione ha bisogno di investimenti")
          ]),

        t("it-sci-everyday", "Science in daily life", "🧪",
          "Giulia asks where you see science in everyday life",
          "Cucinare è chimica: il calore cambia gli ingredienti. L'acqua bolle a cento gradi. Dormire bene aiuta la memoria. Le previsioni del tempo usano i satelliti.",
          [
            p("it-sci-everyday-cooking", "Cooking is chemistry: heat changes the ingredients", "Cucinare è chimica: il calore cambia gli ingredienti", ["cucinare", "chimica", "calore"],
              tip: "An infinitive can be the subject: Cucinare è…", cue: "Che cosa c'entra la scienza con la cucina?", cueEnglish: "What does science have to do with cooking?",
              nudge: "Cucinare è…", example: "Cucinare è chimica: il calore cambia gli ingredienti"),
            p("it-sci-everyday-water", "Water boils at a hundred degrees", "L'acqua bolle a cento gradi", ["acqua", "bolle", "gradi"],
              tip: "Bolle is bollire. Cento gradi is a hundred degrees Celsius.", cue: "Quando bolle l'acqua?", cueEnglish: "When does water boil?",
              nudge: "L'acqua bolle a…", example: "L'acqua bolle a cento gradi"),
            p("it-sci-everyday-sleep", "Sleeping well helps memory", "Dormire bene aiuta la memoria", ["dormire", "memoria"],
              tip: "Dormire bene is the subject, so the verb is singular: aiuta.", cue: "Perché è importante riposare la notte?", cueEnglish: "Why is it important to rest at night?",
              nudge: "Dormire bene aiuta…", example: "Dormire bene aiuta la memoria"),
            p("it-sci-everyday-weather", "Weather forecasts use satellites", "Le previsioni del tempo usano i satelliti", ["previsioni", "satelliti"],
              tip: "Previsioni is feminine plural, so the verb is plural: usano.", cue: "Come fanno a prevedere il tempo?", cueEnglish: "How do they predict the weather?",
              nudge: "Le previsioni usano…", example: "Le previsioni del tempo usano i satelliti")
          ],
          [
            b("it-sci-everyday-q1", "Che cosa c'entra la scienza con la cucina?", "What does science have to do with cooking?", ["chimica"], "Cucinare è chimica: il calore cambia gli ingredienti",
              context: "A pot starts to simmer on the stove.",
              nudge: "Say cooking is chemistry.", rephrase: "Cucinare è chimica.", example: "Cucinare è chimica: il calore cambia gli ingredienti"),
            b("it-sci-everyday-q2", "Quando bolle l'acqua per la pasta?", "When does the pasta water boil?", ["gradi", "cento"], "L'acqua bolle a cento gradi",
              context: "Giulia watches the bubbles rise.",
              nudge: "Give the temperature.", rephrase: "A cento gradi.", example: "L'acqua bolle a cento gradi"),
            b("it-sci-everyday-q3", "Perché è importante riposare la notte?", "Why is it important to rest at night?", ["memoria"], "Dormire bene aiuta la memoria",
              context: "She yawns after a long study session.",
              nudge: "Say sleep helps memory.", rephrase: "Aiuta la memoria.", example: "Dormire bene aiuta la memoria")
          ]),

        t("it-sci-impact", "Impact on society", "⚖️",
          "Giulia asks what technology has done to society",
          "La tecnologia ha cambiato il modo di lavorare. I social uniscono le persone, ma possono anche dividerle. Mi preoccupa la privacy. Servono regole chiare per l'intelligenza artificiale.",
          [
            p("it-sci-impact-work", "Technology has changed the way we work", "La tecnologia ha cambiato il modo di lavorare", ["tecnologia", "cambiato", "lavorare"],
              tip: "Il modo di + infinitive: the way of doing something.", cue: "Com'è cambiato il lavoro negli ultimi anni?", cueEnglish: "How has work changed in recent years?",
              nudge: "La tecnologia ha…", example: "La tecnologia ha cambiato il modo di lavorare"),
            p("it-sci-impact-social", "Social media bring people together, but can also divide them", "I social uniscono le persone, ma possono anche dividerle", ["social", "uniscono", "dividerle"],
              tip: "Dividerle is dividere + le (them). The pronoun attaches to the infinitive.", cue: "I social sono un bene o un male?", cueEnglish: "Is social media good or bad?",
              nudge: "I social uniscono…", example: "I social uniscono le persone, ma possono anche dividerle"),
            p("it-sci-impact-privacy", "Privacy worries me", "Mi preoccupa la privacy", ["preoccupa", "privacy"],
              tip: "Mi preoccupa works like mi piace: the thing is the subject.", cue: "Quali sono i rischi di internet?", cueEnglish: "What are the risks of the internet?",
              nudge: "Mi preoccupa…", example: "Mi preoccupa la privacy"),
            p("it-sci-impact-ai", "We need clear rules for artificial intelligence", "Servono regole chiare per l'intelligenza artificiale", ["regole", "chiare", "intelligenza"],
              tip: "Servono agrees with regole: it is needed, they are needed.", cue: "Che cosa pensi dell'intelligenza artificiale?", cueEnglish: "What do you think of artificial intelligence?",
              nudge: "Servono regole…", example: "Servono regole chiare per l'intelligenza artificiale")
          ],
          [
            b("it-sci-impact-q1", "Com'è cambiato il lavoro negli ultimi anni?", "How has work changed in recent years?", ["tecnologia"], "La tecnologia ha cambiato il modo di lavorare",
              context: "Giulia closes her laptop at a café.",
              nudge: "Say technology changed how we work.", rephrase: "La tecnologia ha cambiato…", example: "La tecnologia ha cambiato il modo di lavorare"),
            b("it-sci-impact-q2", "I social sono un bene o un male?", "Is social media good or bad?", ["uniscono", "dividerle"], "I social uniscono le persone, ma possono anche dividerle",
              context: "Notifications buzz on every table.",
              nudge: "Give both sides.", rephrase: "I social uniscono le persone, ma…", example: "I social uniscono le persone, ma possono anche dividerle"),
            b("it-sci-impact-q3", "Che cosa ti preoccupa di internet?", "What worries you about the internet?", ["privacy"], "Mi preoccupa la privacy",
              context: "She covers her camera with a sticker.",
              nudge: "Name one concern.", rephrase: "Mi preoccupa…", example: "Mi preoccupa la privacy")
          ]),

        // MARK: Contemporary life (cont)

        t("it-cont-career", "Career plans", "🎯",
          "Giulia plays an interviewer and asks about your plans",
          "Vorrei lavorare nel turismo. Ho esperienza nel servizio clienti. Studio ingegneria all'università. Tra cinque anni spero di guidare una squadra.",
          [
            p("it-cont-career-tourism", "I would like to work in tourism", "Vorrei lavorare nel turismo", ["vorrei", "turismo"],
              tip: "Vorrei + infinitive is a polite way to say what you want.", cue: "Che lavoro vorrebbe fare in futuro?", cueEnglish: "What job would you like to do in the future? (interviewer, formal)",
              nudge: "Vorrei lavorare…", example: "Vorrei lavorare nel turismo"),
            p("it-cont-career-experience", "I have experience in customer service", "Ho esperienza nel servizio clienti", ["esperienza", "clienti"],
              tip: "Avere esperienza in or nel + field.", cue: "Che esperienza ha nel settore?", cueEnglish: "What experience do you have in the field? (interviewer, formal)",
              nudge: "Ho esperienza nel…", example: "Ho esperienza nel servizio clienti"),
            p("it-cont-career-study", "I'm studying engineering at the university", "Studio ingegneria all'università", ["studio", "ingegneria", "universita"],
              tip: "All'università: a + l' + università, so at the university.", cue: "Che cosa studia?", cueEnglish: "What do you study? (interviewer, formal)",
              nudge: "Studio… all'università.", example: "Studio ingegneria all'università"),
            p("it-cont-career-goal", "In five years I hope to lead a team", "Tra cinque anni spero di guidare una squadra", ["cinque", "guidare", "squadra"],
              tip: "Tra + time means in. Sperare di + infinitive when the subject is the same.", cue: "Dove si vede tra cinque anni?", cueEnglish: "Where do you see yourself in five years? (interviewer, formal)",
              nudge: "Tra cinque anni spero di…", example: "Tra cinque anni spero di guidare una squadra")
          ],
          [
            b("it-cont-career-q1", "Che lavoro vorrebbe fare in futuro?", "What job would you like to do in the future?", ["vorrei", "turismo"], "Vorrei lavorare nel turismo",
              context: "Giulia opens a notebook, playing the interviewer.",
              nudge: "Say you would like to work in tourism.", rephrase: "Vorrei lavorare…", example: "Vorrei lavorare nel turismo"),
            b("it-cont-career-q2", "Che esperienza ha nel settore?", "What experience do you have in the field?", ["clienti"], "Ho esperienza nel servizio clienti",
              context: "She keeps a formal tone, like a real interview.",
              nudge: "Mention customer service.", rephrase: "Ho esperienza nel…", example: "Ho esperienza nel servizio clienti"),
            b("it-cont-career-q3", "Dove si vede tra cinque anni?", "Where do you see yourself in five years?", ["guidare", "squadra"], "Tra cinque anni spero di guidare una squadra",
              context: "The interview is nearly over.",
              nudge: "Say you hope to lead a team.", rephrase: "Spero di guidare…", example: "Tra cinque anni spero di guidare una squadra")
          ]),

        t("it-cont-health", "Food and health", "🥗",
          "Giulia asks about your diet, then plays a pharmacist",
          "Cerco di mangiare in modo equilibrato. La dieta mediterranea fa bene al cuore. Ho mal di gola. Cosa mi consiglia? Cammino ogni giorno per tenermi in forma.",
          [
            p("it-cont-health-balanced", "I try to eat in a balanced way", "Cerco di mangiare in modo equilibrato", ["cerco", "equilibrato"],
              tip: "Cercare di + infinitive means to try to. In modo + adjective makes an adverb phrase.", cue: "Come mangi di solito?", cueEnglish: "How do you usually eat?",
              nudge: "Cerco di mangiare…", example: "Cerco di mangiare in modo equilibrato"),
            p("it-cont-health-med", "The Mediterranean diet is good for the heart", "La dieta mediterranea fa bene al cuore", ["dieta", "mediterranea", "cuore"],
              tip: "Fare bene a means to be good for.", cue: "Perché molti medici consigliano la cucina italiana?", cueEnglish: "Why do many doctors recommend Italian cooking?",
              nudge: "La dieta mediterranea fa…", example: "La dieta mediterranea fa bene al cuore"),
            p("it-cont-health-pharmacy", "I have a sore throat. What do you recommend?", "Ho mal di gola. Cosa mi consiglia?", ["mal", "gola", "consiglia"],
              tip: "Ho mal di + body part. Mi consiglia is the Lei form, right for a pharmacist.", cue: "Buongiorno, di che cosa ha bisogno?", cueEnglish: "Good morning, what do you need? (pharmacist, formal)",
              nudge: "Ho mal di… Cosa mi…", example: "Ho mal di gola. Cosa mi consiglia?"),
            p("it-cont-health-walk", "I walk every day to keep in shape", "Cammino ogni giorno per tenermi in forma", ["cammino", "forma"],
              tip: "Per + infinitive gives the purpose. Tenersi in forma means to keep fit.", cue: "Che cosa fai per tenerti in salute?", cueEnglish: "What do you do to stay healthy?",
              nudge: "Cammino ogni giorno per…", example: "Cammino ogni giorno per tenermi in forma")
          ],
          [
            b("it-cont-health-q1", "Come mangi di solito?", "How do you usually eat?", ["cerco", "equilibrato"], "Cerco di mangiare in modo equilibrato",
              context: "Giulia reads the menu at a trattoria.",
              nudge: "Say you try to eat in a balanced way.", rephrase: "Cerco di mangiare…", example: "Cerco di mangiare in modo equilibrato"),
            b("it-cont-health-q2", "Che cosa fai per tenerti in salute?", "What do you do to stay healthy?", ["cammino"], "Cammino ogni giorno per tenermi in forma",
              context: "She laces up her walking shoes.",
              nudge: "Say you walk every day.", rephrase: "Cammino ogni giorno.", example: "Cammino ogni giorno per tenermi in forma"),
            b("it-cont-health-q3", "Buongiorno, di che cosa ha bisogno?", "Good morning, what do you need?", ["gola", "consiglia"], "Ho mal di gola. Cosa mi consiglia?",
              context: "Giulia is now the pharmacist behind a counter, speaking formally.",
              nudge: "Say your throat hurts and ask for advice.", rephrase: "Ho mal di… Cosa mi consiglia?", example: "Ho mal di gola. Cosa mi consiglia?")
          ]),

        t("it-cont-leisure", "Sports and free time", "⚽",
          "Giulia asks what you do in your free time",
          "La domenica gioco a calcio con gli amici. Tifo per la Roma. Nel fine settimana mi piace fare escursioni in montagna. Faccio parte di un gruppo di lettura.",
          [
            p("it-cont-leisure-football", "On Sundays I play football with friends", "La domenica gioco a calcio con gli amici", ["domenica", "gioco", "calcio"],
              tip: "Giocare a + sport. La domenica means every Sunday.", cue: "Che sport pratichi?", cueEnglish: "What sport do you play?",
              nudge: "La domenica gioco a…", example: "La domenica gioco a calcio con gli amici"),
            p("it-cont-leisure-team", "I support Roma", "Tifo per la Roma", ["tifo", "roma"],
              tip: "Tifare per means to root for. Teams take the article: la Roma.", cue: "Per quale squadra tifi?", cueEnglish: "Which team do you root for?",
              nudge: "Tifo per…", example: "Tifo per la Roma"),
            p("it-cont-leisure-hiking", "On weekends I like to go hiking in the mountains", "Nel fine settimana mi piace fare escursioni in montagna", ["escursioni", "montagna"],
              tip: "Mi piace + infinitive. Fare escursioni means to go hiking.", cue: "Che cosa ti piace fare nel tempo libero?", cueEnglish: "What do you like to do in your free time?",
              nudge: "Mi piace fare…", example: "Nel fine settimana mi piace fare escursioni in montagna"),
            p("it-cont-leisure-club", "I'm part of a reading group", "Faccio parte di un gruppo di lettura", ["parte", "gruppo", "lettura"],
              tip: "Fare parte di means to be part of.", cue: "Hai altri hobby?", cueEnglish: "Do you have other hobbies?",
              nudge: "Faccio parte di…", example: "Faccio parte di un gruppo di lettura")
          ],
          [
            b("it-cont-leisure-q1", "Che sport pratichi con i tuoi amici?", "What sport do you play with your friends?", ["calcio"], "La domenica gioco a calcio con gli amici",
              context: "A football bounces past on the square.",
              nudge: "Say you play football on Sundays.", rephrase: "Gioco a calcio.", example: "La domenica gioco a calcio con gli amici"),
            b("it-cont-leisure-q2", "Per quale squadra tifi?", "Which team do you root for?", ["roma"], "Tifo per la Roma",
              context: "Giulia wears a scarf in team colors.",
              nudge: "Name your team.", rephrase: "Tifo per…", example: "Tifo per la Roma"),
            b("it-cont-leisure-q3", "Che cosa ti piace fare nel tempo libero?", "What do you like to do in your free time?", ["escursioni", "montagna"], "Nel fine settimana mi piace fare escursioni in montagna",
              context: "The Alps glow on the horizon.",
              nudge: "Mention hiking.", rephrase: "Mi piace fare escursioni.", example: "Nel fine settimana mi piace fare escursioni in montagna")
          ]),

        t("it-cont-media", "Shows and podcasts", "📺",
          "Giulia asks what you watch, hear and read",
          "Guardo serie italiane per allenare l'ascolto. Ascolto i podcast sul treno. Il film mi è piaciuto più del libro. Leggo le notizie online ogni mattina.",
          [
            p("it-cont-media-series", "I watch Italian series to train my listening", "Guardo serie italiane per allenare l'ascolto", ["guardo", "serie", "allenare"],
              tip: "Serie does not change in the plural. Per + infinitive gives the purpose.", cue: "Che cosa guardi per imparare l'italiano?", cueEnglish: "What do you watch to learn Italian?",
              nudge: "Guardo serie italiane per…", example: "Guardo serie italiane per allenare l'ascolto"),
            p("it-cont-media-podcast", "I listen to podcasts on the train", "Ascolto i podcast sul treno", ["ascolto", "podcast", "treno"],
              tip: "Sul = su + il. Podcast stays podcast in the plural.", cue: "Che cosa ascolti quando viaggi?", cueEnglish: "What do you listen to when you travel?",
              nudge: "Ascolto i podcast…", example: "Ascolto i podcast sul treno"),
            p("it-cont-media-film", "I liked the film more than the book", "Il film mi è piaciuto più del libro", ["film", "piaciuto", "libro"],
              tip: "Mi è piaciuto agrees with il film. Più di + noun to compare.", cue: "Ti è piaciuto di più il film o il libro?", cueEnglish: "Did you like the film or the book more?",
              nudge: "Il film mi è piaciuto…", example: "Il film mi è piaciuto più del libro"),
            p("it-cont-media-news", "I read the news online every morning", "Leggo le notizie online ogni mattina", ["leggo", "notizie", "mattina"],
              tip: "Notizie is the plural of notizia. Ogni + singular noun.", cue: "Come ti informi?", cueEnglish: "How do you keep informed?",
              nudge: "Leggo le notizie…", example: "Leggo le notizie online ogni mattina")
          ],
          [
            b("it-cont-media-q1", "Che cosa guardi per imparare l'italiano?", "What do you watch to learn Italian?", ["serie", "allenare"], "Guardo serie italiane per allenare l'ascolto",
              context: "Giulia scrolls through a streaming app.",
              nudge: "Say you watch Italian series.", rephrase: "Guardo serie italiane.", example: "Guardo serie italiane per allenare l'ascolto"),
            b("it-cont-media-q2", "Che cosa ascolti quando viaggi?", "What do you listen to when you travel?", ["podcast"], "Ascolto i podcast sul treno",
              context: "You both wear one earbud on a commuter train.",
              nudge: "Say you listen to podcasts.", rephrase: "Ascolto i podcast.", example: "Ascolto i podcast sul treno"),
            b("it-cont-media-q3", "Come ti informi?", "How do you keep informed?", ["notizie"], "Leggo le notizie online ogni mattina",
              context: "A newsstand sits at the corner.",
              nudge: "Say you read the news online.", rephrase: "Leggo le notizie…", example: "Leggo le notizie online ogni mattina")
          ]),

        t("it-cont-changed", "How life has changed", "⏳",
          "Giulia asks how life was before and how it is now",
          "Una volta la gente scriveva lettere. Oggi facciamo tutto online. I miei nonni non avevano la macchina. La vita è diventata più veloce, ma non sempre migliore.",
          [
            p("it-cont-changed-letters", "Once, people wrote letters", "Una volta la gente scriveva lettere", ["volta", "gente", "scriveva"],
              tip: "Gente is singular in Italian, so the verb is singular: scriveva.", cue: "Che cosa facevano le persone prima dei telefonini?", cueEnglish: "What did people do before mobile phones?",
              nudge: "Una volta la gente…", example: "Una volta la gente scriveva lettere"),
            p("it-cont-changed-online", "Today we do everything online", "Oggi facciamo tutto online", ["facciamo", "online"],
              tip: "Facciamo is the noi form of fare. Tutto here means everything.", cue: "E oggi?", cueEnglish: "And today?",
              nudge: "Oggi facciamo…", example: "Oggi facciamo tutto online"),
            p("it-cont-changed-grandparents", "My grandparents didn't have a car", "I miei nonni non avevano la macchina", ["nonni", "avevano", "macchina"],
              tip: "Imperfetto avevano: what they had in those days.", cue: "Com'era la vita dei tuoi nonni?", cueEnglish: "What was your grandparents' life like?",
              nudge: "I miei nonni non…", example: "I miei nonni non avevano la macchina"),
            p("it-cont-changed-faster", "Life has become faster, but not always better", "La vita è diventata più veloce, ma non sempre migliore", ["diventata", "veloce", "migliore"],
              tip: "È diventata agrees with vita. Migliore is the adjective better.", cue: "La vita è cambiata in meglio?", cueEnglish: "Has life changed for the better?",
              nudge: "La vita è diventata…", example: "La vita è diventata più veloce, ma non sempre migliore")
          ],
          [
            b("it-cont-changed-q1", "Che cosa facevano le persone prima dei telefonini?", "What did people do before mobile phones?", ["scriveva", "lettere"], "Una volta la gente scriveva lettere",
              context: "Giulia finds an old postcard in a drawer.",
              nudge: "Use the imperfetto: scriveva.", rephrase: "La gente scriveva lettere.", example: "Una volta la gente scriveva lettere"),
            b("it-cont-changed-q2", "Com'era la vita dei tuoi nonni?", "What was your grandparents' life like?", ["macchina", "avevano"], "I miei nonni non avevano la macchina",
              context: "An old black-and-white photo sits on the table.",
              nudge: "Say they didn't have a car.", rephrase: "Non avevano la macchina.", example: "I miei nonni non avevano la macchina"),
            b("it-cont-changed-q3", "La vita è cambiata in meglio?", "Has life changed for the better?", ["diventata", "migliore"], "La vita è diventata più veloce, ma non sempre migliore",
              context: "Giulia checks her watch and sighs.",
              nudge: "Say faster, but not always better.", rephrase: "È diventata più veloce.", example: "La vita è diventata più veloce, ma non sempre migliore")
          ]),

        t("it-cont-travel", "Travel and tourism", "🗺️",
          "Giulia plays a hotel clerk and a ticket seller, then asks what you like to see",
          "Ho una prenotazione a nome… Due biglietti per Firenze, per favore. A che ora parte il treno? Mi piace visitare i borghi, non solo le città.",
          [
            p("it-cont-travel-booking", "I have a reservation under the name…", "Ho una prenotazione a nome…", ["prenotazione", "nome"],
              tip: "A nome + surname is how you give the name on a booking.", cue: "Buonasera, posso aiutarla?", cueEnglish: "Good evening, may I help you? (hotel clerk, formal)",
              nudge: "Ho una prenotazione a…", example: "Ho una prenotazione a nome Rossi"),
            p("it-cont-travel-tickets", "Two tickets for Florence, please", "Due biglietti per Firenze, per favore", ["biglietti", "firenze"],
              tip: "Per + city: the destination.", cue: "Buongiorno, dove vuole andare?", cueEnglish: "Good morning, where would you like to go? (ticket seller, formal)",
              nudge: "Due biglietti per…", example: "Due biglietti per Firenze, per favore"),
            p("it-cont-travel-train", "What time does the train leave?", "A che ora parte il treno?", ["ora", "parte", "treno"],
              tip: "A che ora…? asks the time of an event.", cue: "Allora, che cosa chiedi all'impiegato?", cueEnglish: "So, what do you ask the clerk?",
              nudge: "A che ora…", example: "A che ora parte il treno?"),
            p("it-cont-travel-villages", "I like visiting villages, not only cities", "Mi piace visitare i borghi, non solo le città", ["visitare", "borghi", "citta"],
              tip: "Borghi are small historic villages, a big draw in Italy. Non solo… means not only.", cue: "Che cosa ti piace vedere quando viaggi?", cueEnglish: "What do you like to see when you travel?",
              nudge: "Mi piace visitare…", example: "Mi piace visitare i borghi, non solo le città")
          ],
          [
            b("it-cont-travel-q1", "Buonasera, posso aiutarla?", "Good evening, may I help you?", ["prenotazione"], "Ho una prenotazione a nome…",
              context: "Giulia is a hotel clerk behind a polished desk, speaking formally.",
              nudge: "Say you have a reservation.", rephrase: "Ho una prenotazione…", example: "Ho una prenotazione a nome Rossi"),
            b("it-cont-travel-q2", "Buongiorno, dove vuole andare?", "Good morning, where would you like to go?", ["biglietti", "firenze"], "Due biglietti per Firenze, per favore",
              context: "She is now the ticket seller at the station window.",
              nudge: "Ask for two tickets to Florence.", rephrase: "Due biglietti per…", example: "Due biglietti per Firenze, per favore"),
            b("it-cont-travel-q3", "Allora, che cosa chiedi all'impiegato?", "So, what do you ask the clerk?", ["parte", "treno"], "A che ora parte il treno?",
              context: "The departure board flickers behind you.",
              nudge: "Ask when the train leaves.", rephrase: "A che ora parte…", example: "A che ora parte il treno?")
          ]),

        // MARK: Global challenges (glob)

        t("it-glob-global", "Global communication", "🌐",
          "Giulia asks how languages connect people",
          "L'inglese serve per parlare con persone di tutto il mondo. Quando viaggio, voglio parlare la lingua del posto. Le videochiamate accorciano le distanze. I traduttori automatici sono utili, ma non sono perfetti.",
          [
            p("it-glob-global-english", "English is useful for talking with people from all over the world", "L'inglese serve per parlare con persone di tutto il mondo", ["inglese", "parlare", "mondo"],
              tip: "Servire per + infinitive: to be used for. Di tutto il mondo means from all over the world.", cue: "Perché molti imparano l'inglese?", cueEnglish: "Why do so many people learn English?",
              nudge: "L'inglese serve per…", example: "L'inglese serve per parlare con persone di tutto il mondo"),
            p("it-glob-global-local", "When I travel, I want to speak the local language", "Quando viaggio, voglio parlare la lingua del posto", ["viaggio", "lingua", "posto"],
              tip: "La lingua del posto means the local language.", cue: "E quando viaggi?", cueEnglish: "And when you travel?",
              nudge: "Quando viaggio, voglio…", example: "Quando viaggio, voglio parlare la lingua del posto"),
            p("it-glob-global-video", "Video calls shorten distances", "Le videochiamate accorciano le distanze", ["videochiamate", "distanze"],
              tip: "Accorciare means to make shorter. The verb agrees with videochiamate.", cue: "Come ci si tiene in contatto a distanza?", cueEnglish: "How do people keep in touch over a distance?",
              nudge: "Le videochiamate…", example: "Le videochiamate accorciano le distanze"),
            p("it-glob-global-translate", "Machine translators are useful, but they're not perfect", "I traduttori automatici sono utili, ma non sono perfetti", ["traduttori", "utili", "perfetti"],
              tip: "Utili and perfetti agree with traduttori (masculine plural).", cue: "Che cosa pensi dei traduttori automatici?", cueEnglish: "What do you think of machine translators?",
              nudge: "I traduttori sono utili, ma…", example: "I traduttori automatici sono utili, ma non sono perfetti")
          ],
          [
            b("it-glob-global-q1", "Perché molti imparano l'inglese?", "Why do so many people learn English?", ["mondo"], "L'inglese serve per parlare con persone di tutto il mondo",
              context: "Voices in five languages mix at a crowded station.",
              nudge: "Say it helps you talk with the world.", rephrase: "Serve per parlare con tutto il mondo.", example: "L'inglese serve per parlare con persone di tutto il mondo"),
            b("it-glob-global-q2", "E quando viaggi?", "And when you travel?", ["lingua", "posto"], "Quando viaggio, voglio parlare la lingua del posto",
              context: "Giulia waves a guidebook.",
              nudge: "Say you want the local language.", rephrase: "Voglio parlare la lingua del posto.", example: "Quando viaggio, voglio parlare la lingua del posto"),
            b("it-glob-global-q3", "Che cosa pensi dei traduttori automatici?", "What do you think of machine translators?", ["utili", "perfetti"], "I traduttori automatici sono utili, ma non sono perfetti",
              context: "A phone translates a menu with strange results.",
              nudge: "Give both sides.", rephrase: "Sono utili, ma non perfetti.", example: "I traduttori automatici sono utili, ma non sono perfetti")
          ]),

        t("it-glob-climate", "Climate and nature", "🌍",
          "Giulia asks about the climate and what we can do",
          "Il clima sta cambiando e le estati sono più calde. Dobbiamo usare meno plastica. Vado in bicicletta invece di prendere la macchina. Proteggere la natura è responsabilità di tutti.",
          [
            p("it-glob-climate-warm", "The climate is changing and summers are hotter", "Il clima sta cambiando e le estati sono più calde", ["clima", "cambiando", "estati"],
              tip: "Sta cambiando is the present progressive: it is changing right now.", cue: "Che cosa sta succedendo al clima?", cueEnglish: "What is happening to the climate?",
              nudge: "Il clima sta…", example: "Il clima sta cambiando e le estati sono più calde"),
            p("it-glob-climate-plastic", "We must use less plastic", "Dobbiamo usare meno plastica", ["dobbiamo", "plastica"],
              tip: "Dobbiamo is dovere with noi. Meno + noun means less.", cue: "Che cosa possiamo fare per ridurre i rifiuti?", cueEnglish: "What can we do to cut waste?",
              nudge: "Dobbiamo usare…", example: "Dobbiamo usare meno plastica"),
            p("it-glob-climate-bike", "I ride my bike instead of taking the car", "Vado in bicicletta invece di prendere la macchina", ["bicicletta", "invece", "macchina"],
              tip: "Invece di + infinitive means instead of doing.", cue: "Come ti sposti in città?", cueEnglish: "How do you get around town?",
              nudge: "Vado in bicicletta invece di…", example: "Vado in bicicletta invece di prendere la macchina"),
            p("it-glob-climate-nature", "Protecting nature is everyone's responsibility", "Proteggere la natura è responsabilità di tutti", ["proteggere", "natura", "responsabilita"],
              tip: "Responsabilità di tutti: no article needed after è.", cue: "Chi deve difendere l'ambiente?", cueEnglish: "Who has to defend the environment?",
              nudge: "Proteggere la natura è…", example: "Proteggere la natura è responsabilità di tutti")
          ],
          [
            b("it-glob-climate-q1", "Che cosa sta succedendo al clima?", "What is happening to the climate?", ["estati"], "Il clima sta cambiando e le estati sono più calde",
              context: "A heat haze shimmers over the harbor.",
              nudge: "Say summers are hotter.", rephrase: "Le estati sono più calde.", example: "Il clima sta cambiando e le estati sono più calde"),
            b("it-glob-climate-q2", "Che cosa possiamo fare per ridurre i rifiuti?", "What can we do to cut waste?", ["plastica"], "Dobbiamo usare meno plastica",
              context: "Plastic bags tumble along the pier.",
              nudge: "Say use less plastic.", rephrase: "Dobbiamo usare meno…", example: "Dobbiamo usare meno plastica"),
            b("it-glob-climate-q3", "Come ti sposti in città?", "How do you get around town?", ["bicicletta"], "Vado in bicicletta invece di prendere la macchina",
              context: "Bikes line the quay.",
              nudge: "Say you ride a bike.", rephrase: "Vado in bicicletta.", example: "Vado in bicicletta invece di prendere la macchina")
          ]),

        t("it-glob-history", "History and identity", "📜",
          "Giulia asks how history shapes who we are",
          "Il Risorgimento ha unito l'Italia nell'Ottocento. Roma è stata la capitale di un grande impero. Ogni regione ha la sua storia e le sue tradizioni. La storia ci aiuta a capire chi siamo.",
          [
            p("it-glob-history-unity", "The Risorgimento united Italy in the nineteenth century", "Il Risorgimento ha unito l'Italia nell'Ottocento", ["risorgimento", "unito", "ottocento"],
              tip: "Ha unito: passato prossimo of unire. Nell'Ottocento means in the 1800s.", cue: "Come si è formata l'Italia?", cueEnglish: "How was Italy formed?",
              nudge: "Il Risorgimento ha…", example: "Il Risorgimento ha unito l'Italia nell'Ottocento"),
            p("it-glob-history-rome", "Rome was the capital of a great empire", "Roma è stata la capitale di un grande impero", ["roma", "capitale", "impero"],
              tip: "È stata: passato prossimo of essere, with Roma (feminine).", cue: "Che cosa ha rappresentato Roma nell'antichità?", cueEnglish: "What did Rome represent in ancient times?",
              nudge: "Roma è stata…", example: "Roma è stata la capitale di un grande impero"),
            p("it-glob-history-regions", "Every region has its own history and traditions", "Ogni regione ha la sua storia e le sue tradizioni", ["regione", "storia", "tradizioni"],
              tip: "Ogni takes a singular noun and verb. La sua and le sue agree with the things owned.", cue: "Le regioni italiane sono tutte uguali?", cueEnglish: "Are Italian regions all the same?",
              nudge: "Ogni regione ha…", example: "Ogni regione ha la sua storia e le sue tradizioni"),
            p("it-glob-history-understand", "History helps us understand who we are", "La storia ci aiuta a capire chi siamo", ["storia", "aiuta", "capire"],
              tip: "Ci is us here. Aiutare a + infinitive.", cue: "A che cosa serve studiare il passato?", cueEnglish: "What is the point of studying the past?",
              nudge: "La storia ci aiuta a…", example: "La storia ci aiuta a capire chi siamo")
          ],
          [
            b("it-glob-history-q1", "Come si è formata l'Italia?", "How was Italy formed?", ["risorgimento", "unito"], "Il Risorgimento ha unito l'Italia nell'Ottocento",
              context: "Giulia stands beneath a statue of Garibaldi.",
              nudge: "Mention the Risorgimento.", rephrase: "Il Risorgimento ha unito…", example: "Il Risorgimento ha unito l'Italia nell'Ottocento"),
            b("it-glob-history-q2", "Le regioni italiane sono tutte uguali?", "Are Italian regions all the same?", ["storia", "tradizioni"], "Ogni regione ha la sua storia e le sue tradizioni",
              context: "A map on the wall shows twenty colors.",
              nudge: "Say each has its own history.", rephrase: "Ogni regione ha la sua storia.", example: "Ogni regione ha la sua storia e le sue tradizioni"),
            b("it-glob-history-q3", "A che cosa serve studiare il passato?", "What is the point of studying the past?", ["capire"], "La storia ci aiuta a capire chi siamo",
              context: "Ancient stones glow in the evening light.",
              nudge: "Say it helps us understand who we are.", rephrase: "Ci aiuta a capire chi siamo.", example: "La storia ci aiuta a capire chi siamo")
          ]),

        t("it-glob-policy", "Policy and planning", "🏙️",
          "Giulia asks what your city should do",
          "La città dovrebbe investire nei trasporti pubblici. Più spazi verdi migliorerebbero la vita. Gli affitti sono troppo cari per i giovani. Proporrei autobus gratuiti per gli studenti.",
          [
            p("it-glob-policy-transport", "The city should invest in public transport", "La città dovrebbe investire nei trasporti pubblici", ["dovrebbe", "investire", "trasporti"],
              tip: "Dovrebbe is the condizionale of dovere: should.", cue: "Come si può ridurre il traffico in città?", cueEnglish: "How can traffic in the city be reduced?",
              nudge: "La città dovrebbe…", example: "La città dovrebbe investire nei trasporti pubblici"),
            p("it-glob-policy-green", "More green spaces would improve life", "Più spazi verdi migliorerebbero la vita", ["spazi", "verdi", "migliorerebbero"],
              tip: "Migliorerebbero is the condizionale, loro form: would improve.", cue: "Che cosa migliorerebbe la qualità della vita?", cueEnglish: "What would improve quality of life?",
              nudge: "Più spazi verdi…", example: "Più spazi verdi migliorerebbero la vita"),
            p("it-glob-policy-rent", "Rents are too expensive for young people", "Gli affitti sono troppo cari per i giovani", ["affitti", "cari", "giovani"],
              tip: "Troppo before an adjective means too. Cari agrees with affitti.", cue: "Qual è il problema per i giovani?", cueEnglish: "What is the problem for young people?",
              nudge: "Gli affitti sono troppo…", example: "Gli affitti sono troppo cari per i giovani"),
            p("it-glob-policy-bus", "I would propose free buses for students", "Proporrei autobus gratuiti per gli studenti", ["proporrei", "gratuiti", "studenti"],
              tip: "Proporrei is the condizionale of proporre, for a polite suggestion.", cue: "Qual è la tua proposta per gli universitari?", cueEnglish: "What is your proposal for university students?",
              nudge: "Proporrei…", example: "Proporrei autobus gratuiti per gli studenti")
          ],
          [
            b("it-glob-policy-q1", "Come si può ridurre il traffico in città?", "How can traffic in the city be reduced?", ["trasporti"], "La città dovrebbe investire nei trasporti pubblici",
              context: "A town hall meeting is about to begin.",
              nudge: "Say invest in public transport.", rephrase: "Dovrebbe investire nei trasporti.", example: "La città dovrebbe investire nei trasporti pubblici"),
            b("it-glob-policy-q2", "Qual è il problema per i giovani?", "What is the problem for young people?", ["affitti"], "Gli affitti sono troppo cari per i giovani",
              context: "Giulia holds a flyer about housing.",
              nudge: "Say rents are too expensive.", rephrase: "Gli affitti sono troppo cari.", example: "Gli affitti sono troppo cari per i giovani"),
            b("it-glob-policy-q3", "Qual è la tua proposta per gli universitari?", "What is your proposal for university students?", ["proporrei", "gratuiti"], "Proporrei autobus gratuiti per gli studenti",
              context: "Giulia hands you the microphone.",
              nudge: "Say you would propose free buses.", rephrase: "Proporrei autobus gratuiti.", example: "Proporrei autobus gratuiti per gli studenti")
          ]),

        t("it-glob-argue", "Making your argument", "🧠",
          "Giulia asks you to defend a point of view",
          "A mio parere, è un tema importante. Da un lato è utile, dall'altro è rischioso. Per esempio, molte persone lavorano da casa. In conclusione, dobbiamo trovare un equilibrio.",
          [
            p("it-glob-argue-opinion", "In my opinion, it's an important topic", "A mio parere, è un tema importante", ["parere", "tema", "importante"],
              tip: "A mio parere is a formal way to say in my opinion. Secondo me is more casual.", cue: "Che cosa ne pensi?", cueEnglish: "What do you think about it?",
              nudge: "A mio parere…", example: "A mio parere, è un tema importante"),
            p("it-glob-argue-sides", "On one hand it's useful, on the other it's risky", "Da un lato è utile, dall'altro è rischioso", ["lato", "utile", "rischioso"],
              tip: "Da un lato… dall'altro… sets out two sides.", cue: "È un vantaggio o un rischio?", cueEnglish: "Is it an advantage or a risk?",
              nudge: "Da un lato…", example: "Da un lato è utile, dall'altro è rischioso"),
            p("it-glob-argue-example", "For example, many people work from home", "Per esempio, molte persone lavorano da casa", ["esempio", "lavorano", "casa"],
              tip: "Per esempio introduces an example. Da casa means from home.", cue: "Puoi farmi un esempio?", cueEnglish: "Can you give me an example?",
              nudge: "Per esempio…", example: "Per esempio, molte persone lavorano da casa"),
            p("it-glob-argue-conclusion", "In conclusion, we must find a balance", "In conclusione, dobbiamo trovare un equilibrio", ["conclusione", "trovare", "equilibrio"],
              tip: "In conclusione closes an argument. Trovare un equilibrio means to find a balance.", cue: "Come concludi?", cueEnglish: "How do you conclude?",
              nudge: "In conclusione…", example: "In conclusione, dobbiamo trovare un equilibrio")
          ],
          [
            b("it-glob-argue-q1", "Che cosa ne pensi di questo tema?", "What do you think about this topic?", ["parere", "importante"], "A mio parere, è un tema importante",
              context: "Giulia opens a debate at a café table.",
              nudge: "Start with A mio parere.", rephrase: "A mio parere…", example: "A mio parere, è un tema importante"),
            b("it-glob-argue-q2", "È un vantaggio o un rischio?", "Is it an advantage or a risk?", ["utile", "rischioso"], "Da un lato è utile, dall'altro è rischioso",
              context: "She plays devil's advocate.",
              nudge: "Give both sides.", rephrase: "Da un lato…, dall'altro…", example: "Da un lato è utile, dall'altro è rischioso"),
            b("it-glob-argue-q3", "Come concludi?", "How do you conclude?", ["conclusione", "equilibrio"], "In conclusione, dobbiamo trovare un equilibrio",
              context: "The café clock shows closing time.",
              nudge: "Wrap up with In conclusione.", rephrase: "In conclusione…", example: "In conclusione, dobbiamo trovare un equilibrio")
          ]),

        // MARK: Skills for the presentation, Q&A and cultural comparison (skill)

        t("it-skill-cultural", "Products, practices, perspectives", "🔍",
          "Giulia asks how a custom in Italy compares to yours",
          "In Italia il caffè al bar è un rito quotidiano. Nella mia famiglia il pranzo della domenica è una tradizione. Questo mostra quanto sia importante la famiglia. Dove vivo io, la gente mangia più in fretta.",
          [
            p("it-skill-cultural-coffee", "In Italy, coffee at the bar is a daily ritual", "In Italia il caffè al bar è un rito quotidiano", ["caffe", "bar", "rito"],
              tip: "Un rito quotidiano is a daily ritual. This is a cultural practice.", cue: "Qual è un'abitudine tipica italiana?", cueEnglish: "What is a typical Italian habit?",
              nudge: "In Italia il caffè…", example: "In Italia il caffè al bar è un rito quotidiano"),
            p("it-skill-cultural-lunch", "In my family, Sunday lunch is a tradition", "Nella mia famiglia il pranzo della domenica è una tradizione", ["famiglia", "pranzo", "tradizione"],
              tip: "Nella = in + la. Il pranzo della domenica: Sunday lunch.", cue: "E nella tua famiglia, che cosa si fa la domenica?", cueEnglish: "And in your family, what do you do on Sundays?",
              nudge: "Nella mia famiglia…", example: "Nella mia famiglia il pranzo della domenica è una tradizione"),
            p("it-skill-cultural-shows", "This shows how important family is", "Questo mostra quanto sia importante la famiglia", ["mostra", "quanto", "importante"],
              tip: "Quanto sia importante: the congiuntivo can follow a verb of showing or thinking.", cue: "Che cosa significa tutto questo per la cultura?", cueEnglish: "What does all this mean for the culture?",
              nudge: "Questo mostra quanto…", example: "Questo mostra quanto sia importante la famiglia"),
            p("it-skill-cultural-faster", "Where I live, people eat faster", "Dove vivo io, la gente mangia più in fretta", ["gente", "mangia", "fretta"],
              tip: "Più in fretta means faster. Io adds emphasis: where I live.", cue: "E nel posto in cui vivi tu, com'è?", cueEnglish: "And in the place where you live, what is it like?",
              nudge: "Dove vivo io…", example: "Dove vivo io, la gente mangia più in fretta")
          ],
          [
            b("it-skill-cultural-q1", "Qual è un'abitudine tipica italiana?", "What is a typical Italian habit?", ["caffe", "rito"], "In Italia il caffè al bar è un rito quotidiano",
              context: "Giulia leans on the bar counter.",
              nudge: "Mention coffee at the bar.", rephrase: "Il caffè al bar è un rito.", example: "In Italia il caffè al bar è un rito quotidiano"),
            b("it-skill-cultural-q2", "E nella tua famiglia, che cosa si fa la domenica?", "And in your family, what do you do on Sundays?", ["pranzo", "tradizione"], "Nella mia famiglia il pranzo della domenica è una tradizione",
              context: "She smiles, remembering her own Sundays.",
              nudge: "Say Sunday lunch is a tradition.", rephrase: "Il pranzo della domenica è una tradizione.", example: "Nella mia famiglia il pranzo della domenica è una tradizione"),
            b("it-skill-cultural-q3", "Che cosa significa tutto questo per la cultura?", "What does all this mean for the culture?", ["mostra", "importante"], "Questo mostra quanto sia importante la famiglia",
              context: "The table is crowded with plates.",
              nudge: "Say it shows how important family is.", rephrase: "Mostra quanto sia importante…", example: "Questo mostra quanto sia importante la famiglia")
          ]),

        t("it-skill-qa", "Answering follow-up questions", "🎙️",
          "Giulia asks follow-up questions about your research",
          "Ho trovato questi dati in un articolo. Mi ha sorpreso che il numero fosse così alto. La mia fonte è un'intervista a un esperto. Penso che la cultura cambi nel tempo.",
          [
            p("it-skill-qa-source", "I found this data in an article", "Ho trovato questi dati in un articolo", ["trovato", "dati", "articolo"],
              tip: "Dati is the plural of dato. Ho trovato: passato prossimo with avere.", cue: "Dove hai trovato le informazioni?", cueEnglish: "Where did you find the information?",
              nudge: "Ho trovato questi dati…", example: "Ho trovato questi dati in un articolo"),
            p("it-skill-qa-surprise", "It surprised me that the number was so high", "Mi ha sorpreso che il numero fosse così alto", ["sorpreso", "numero", "fosse"],
              tip: "A feeling + che takes the congiuntivo: fosse is the imperfect subjunctive of essere.", cue: "Che cosa ti ha sorpreso?", cueEnglish: "What surprised you?",
              nudge: "Mi ha sorpreso che…", example: "Mi ha sorpreso che il numero fosse così alto"),
            p("it-skill-qa-interview", "My source is an interview with an expert", "La mia fonte è un'intervista a un esperto", ["fonte", "intervista", "esperto"],
              tip: "Una fonte is a source. Intervista a means interview with.", cue: "Qual è la tua fonte?", cueEnglish: "What is your source?",
              nudge: "La mia fonte è…", example: "La mia fonte è un'intervista a un esperto"),
            p("it-skill-qa-culture", "I think culture changes over time", "Penso che la cultura cambi nel tempo", ["penso", "cultura", "cambi"],
              tip: "Penso che + congiuntivo: cambi, not cambia.", cue: "E la cultura, secondo te, rimane uguale?", cueEnglish: "And culture, in your view, stays the same?",
              nudge: "Penso che la cultura…", example: "Penso che la cultura cambi nel tempo")
          ],
          [
            b("it-skill-qa-q1", "Dove hai trovato le informazioni?", "Where did you find the information?", ["articolo"], "Ho trovato questi dati in un articolo",
              context: "Giulia taps her pen on your notes.",
              nudge: "Say you found the data in an article.", rephrase: "Ho trovato i dati in…", example: "Ho trovato questi dati in un articolo"),
            b("it-skill-qa-q2", "Che cosa ti ha colpito di più?", "What struck you most?", ["numero", "fosse"], "Mi ha sorpreso che il numero fosse così alto",
              context: "She points at a chart.",
              nudge: "Say the number surprised you.", rephrase: "Mi ha sorpreso che…", example: "Mi ha sorpreso che il numero fosse così alto"),
            b("it-skill-qa-q3", "Qual è la tua fonte?", "What is your source?", ["intervista"], "La mia fonte è un'intervista a un esperto",
              context: "The panel waits for your answer.",
              nudge: "Say it was an interview.", rephrase: "La mia fonte è…", example: "La mia fonte è un'intervista a un esperto")
          ]),

        t("it-skill-talk", "A one-minute talk", "🎤",
          "Giulia asks you to present a topic you researched",
          "Oggi vorrei parlarvi di un tema importante. Secondo me, il cibo unisce le famiglie. Per concludere, vorrei darvi un consiglio. Grazie mille per l'attenzione.",
          [
            p("it-skill-talk-open", "Today I'd like to talk to you about an important topic", "Oggi vorrei parlarvi di un tema importante", ["vorrei", "parlarvi", "tema"],
              tip: "Parlarvi is parlare + vi (to you all). Vorrei keeps the opening polite.", cue: "Presenta il tuo tema.", cueEnglish: "Present your topic.",
              nudge: "Oggi vorrei…", example: "Oggi vorrei parlarvi di un tema importante"),
            p("it-skill-talk-opinion", "In my view, food brings families together", "Secondo me, il cibo unisce le famiglie", ["cibo", "unisce", "famiglie"],
              tip: "Secondo me introduces your opinion. Unisce is unire.", cue: "Qual è la tua opinione?", cueEnglish: "What is your opinion?",
              nudge: "Secondo me…", example: "Secondo me, il cibo unisce le famiglie"),
            p("it-skill-talk-advice", "To conclude, I'd like to give you a piece of advice", "Per concludere, vorrei darvi un consiglio", ["concludere", "darvi", "consiglio"],
              tip: "Darvi is dare + vi (to you all). Per concludere signals the end.", cue: "Hai qualcosa da aggiungere prima di finire?", cueEnglish: "Anything to add before you finish?",
              nudge: "Per concludere, vorrei…", example: "Per concludere, vorrei darvi un consiglio"),
            p("it-skill-talk-thanks", "Thank you very much for your attention", "Grazie mille per l'attenzione", ["grazie", "attenzione"],
              tip: "Grazie mille is warm and standard. Per l'attenzione is the usual close of a talk.", cue: "Ecco, il tempo è finito.", cueEnglish: "There, time is up.",
              nudge: "Grazie mille per…", example: "Grazie mille per l'attenzione")
          ],
          [
            b("it-skill-talk-q1", "Qual è il tuo tema?", "What is your topic?", ["vorrei", "parlarvi"], "Oggi vorrei parlarvi di un tema importante",
              context: "Giulia faces you like an audience of one.",
              nudge: "Open with Oggi vorrei.", rephrase: "Oggi vorrei parlarvi di…", example: "Oggi vorrei parlarvi di un tema importante"),
            b("it-skill-talk-q2", "Qual è la tua opinione sul cibo?", "What is your opinion on food?", ["unisce", "famiglie"], "Secondo me, il cibo unisce le famiglie",
              context: "She sets down a plate of bread.",
              nudge: "Say food brings families together.", rephrase: "Secondo me…", example: "Secondo me, il cibo unisce le famiglie"),
            b("it-skill-talk-q3", "Hai un consiglio finale?", "Do you have a final piece of advice?", ["concludere", "darvi"], "Per concludere, vorrei darvi un consiglio",
              context: "Your minute is almost up.",
              nudge: "Say to conclude, you'd like to give advice.", rephrase: "Per concludere, vorrei…", example: "Per concludere, vorrei darvi un consiglio")
          ])
    ]

    /// Grammar lessons that sit in the later culture stage. The rest of the grammar lessons are community stage.
    static let lateGrammar: Set<String> = [
        "it-gram-compare", "it-gram-cond", "it-gram-perfect",
        "it-gram-relative", "it-gram-subj", "it-gram-passive"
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
