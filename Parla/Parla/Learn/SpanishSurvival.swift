import Foundation

/// The things people actually say in a day out: repair phrases, prices, shops, food, directions,
/// describing things, and when something goes wrong.
///
/// Conventions, checked against RAE (tú y usted), the Instituto Cervantes functions inventory, and
/// learner references for shopping, restaurants and directions:
/// - To strangers and shop or restaurant staff the lines use usted (puede, tiene, sabe, siga, doble).
///   That is the safe choice in most of Latin America, and polite everywhere. In Spain tú is common with
///   shop staff, and the tips say so.
/// - Latin American words come first. Spain's words are named in the tips (manzana, gire, carta).
/// - Lines that don't depend on the speaker's gender are preferred (tengo alergia, not soy alérgico).
///   Where gender matters (estoy perdido), SpanishPath's speaker rewrite adjusts it.
/// - A prompt from the other person is written the way a real speaker says it, so the learner meets
///   "se acabó", "pregúntele a mi compañera" and "¿para comer aquí o para llevar?" before the street does.
enum SpanishSurvival {
    static let topics: [PathTopic] = [repair, prices, clock, way, shop, eat, describe, trouble]

    private static func p(
        _ id: String,
        _ english: String,
        _ line: String,
        _ mustHear: [String],
        tip: String = "",
        cue: String = "",
        cueEnglish: String = "",
        nudge: String = "",
        gloss: String = ""
    ) -> PathPhrase {
        PathPhrase(id: id, english: english, line: line, mustHear: mustHear, tip: tip, cue: cue, cueEnglish: cueEnglish, nudge: nudge, gloss: gloss)
    }

    private static func b(
        _ id: String,
        _ ask: String,
        _ askEnglish: String,
        _ accept: [String],
        _ coach: String,
        context: String = "",
        nudge: String = "",
        confirms: Bool = false,
        speaker: String = "",
        cast: String = "",
        overlay: String = ""
    ) -> PathBeat {
        PathBeat(
            id: id, ask: ask, askEnglish: askEnglish, accept: accept, coach: coach,
            storyContext: context, nudge: nudge, confirmsBack: confirms,
            askSpeaker: speaker, askCast: cast, sceneOverlay: overlay
        )
    }

    private static func t(
        _ id: String,
        _ title: String,
        _ emoji: String,
        stage: CurriculumStage,
        scene: String,
        situation: String,
        lines: String,
        phrases: [PathPhrase],
        beats: [PathBeat]
    ) -> PathTopic {
        PathTopic(
            id: id, title: title, emoji: emoji, unit: .foundation, stage: stage,
            situation: situation, summaryLines: lines, sceneAsset: scene,
            phrases: phrases, beats: beats
        )
    }

    // MARK: - 1. Repair kit

    static let repair = t(
        "es-sv-repair", "Say it again, please", "🔁", stage: .survive, scene: "scene_cafe",
        situation: "One morning at the café: Sofía talks fast, a customer jumps in, and you keep the chat going",
        lines: "No entiendo. Más despacio, por favor. ¿Puede repetirlo? ¿Cómo se dice…?",
        phrases: [
            p("es-sv-repair-noentiendo", "I don't understand", "No entiendo", ["no", "entiendo"],
              tip: "Say it right away, before they move on. It tells the other person to change how they talk.",
              cue: "¿Terraza o adentro?", cueEnglish: "Terrace or inside?"),
            p("es-sv-repair-slow", "Slower, please", "Más despacio, por favor", ["mas", "despacio"],
              tip: "When speed is the problem, this works better than asking them to repeat.",
              cue: "Café con leche y tostada, ¿sí?", cueEnglish: "Coffee with milk and toast, yes?"),
            p("es-sv-repair-again-tu", "Can you repeat that, please? (to a friend)", "¿Puedes repetirlo, por favor?", ["puedes", "repetirlo"],
              tip: "Puedes is for a friend or someone your age. With a stranger, say puede.",
              cue: "Café con leche y tostada, ¿sí?", cueEnglish: "Coffee with milk and toast, yes?"),
            p("es-sv-repair-again-usted", "Can you repeat that, please? (to a stranger)", "¿Puede repetirlo, por favor?", ["puede", "repetirlo"],
              tip: "Use puede with a stranger, a shop worker or anyone older. In Spain tú is common with shop staff, but puede is never rude.",
              cue: "Buenas, ¿el menú o ya sabe?", cueEnglish: "Hi — the menu, or do you already know?"),
            p("es-sv-repair-mean", "What does this mean?", "¿Qué significa esto?", ["que", "significa", "esto"],
              tip: "Point at the word or sign and say it.",
              cue: "Hoy el plato del día es el rabo de toro.", cueEnglish: "Today's special is oxtail stew."),
            p("es-sv-repair-dontknow", "I don't know how to say it in Spanish", "No sé cómo decirlo en español", ["no", "se", "como", "decirlo", "espanol"],
              tip: "Say this instead of going quiet. People will help you find the word.",
              cue: "¿Qué vas a pedir?", cueEnglish: "What are you going to order?"),
            p("es-sv-repair-howsay", "How do you say this in Spanish?", "¿Cómo se dice esto en español?", ["como", "dice", "esto", "espanol"],
              tip: "Point at the thing. You'll get the word and hear how it sounds.",
              cue: "¿Esto? ¿Lo quieres?", cueEnglish: "This? Do you want it?"),
            p("es-sv-repair-spell", "How do you spell it?", "¿Cómo se escribe?", ["como", "se", "escribe"],
              tip: "Good for names, streets and anything you only heard once.",
              cue: "La dueña se llama Itziar.", cueEnglish: "The owner is called Itziar.", nudge: "Ask how to spell the name."),
            p("es-sv-repair-moment", "One moment, please", "Un momento, por favor", ["un", "momento"],
              tip: "Buys you a few seconds while you think. Better than silence.",
              cue: "¿Qué vas a pedir?", cueEnglish: "What are you going to order?"),
            p("es-sv-repair-little", "I speak a little Spanish", "Hablo un poco de español", ["hablo", "poco", "espanol"],
              tip: "People slow down and use simpler words when they know.",
              cue: "¿Hablas español?", cueEnglish: "Do you speak Spanish?")
        ],
        beats: [
            // One café morning with Sofía — each line follows the last. A stranger steals one beat.
            b("es-sv-repair-q1", "¿Terraza o adentro?", "Terrace or inside?",
              ["no+entiendo", "mas+despacio"], "No entiendo, or Más despacio, por favor",
              overlay: "kw_cafe"),
            b("es-sv-repair-q2", "Café con leche y tostada, ¿sí?", "Coffee with milk and toast, yes?",
              ["puedes+repetirlo", "mas+despacio"], "¿Puedes repetirlo, por favor?, or Más despacio, por favor",
              overlay: "kw_cafe"),
            b("es-sv-repair-q3", "Buenas, ¿el menú o ya sabe?", "Hi — the menu, or do you already know?",
              ["puede+repetirlo", "mas+despacio", "no+entiendo"], "¿Puede repetirlo, por favor?, or Más despacio, por favor",
              nudge: "Stranger — use puede.",
              speaker: "Mateo", cast: "mateo", overlay: "kw_cafe"),
            b("es-sv-repair-q4", "Hoy el plato del día es el rabo de toro.", "Today's special is oxtail stew.",
              ["significa"], "¿Qué significa esto?",
              overlay: "kw_cafe"),
            b("es-sv-repair-q5", "¿Qué vas a pedir?", "What are you going to order?",
              ["un+momento", "decirlo"], "Un momento, por favor, or No sé cómo decirlo en español",
              overlay: "kw_cafe"),
            b("es-sv-repair-q6", "¿Esto? ¿Lo quieres?", "This? Do you want it?",
              ["como+dice+esto"], "¿Cómo se dice esto en español?",
              overlay: "kw_cafe"),
            b("es-sv-repair-q7", "La dueña se llama Itziar.", "The owner is called Itziar.",
              ["como+escribe"], "¿Cómo se escribe?",
              context: "A name.",
              nudge: "Ask how to spell it."),
            b("es-sv-repair-q8", "¿Hablas español?", "Do you speak Spanish?",
              ["hablo+poco"], "Hablo un poco de español")
        ]
    )

    // MARK: - 2a. Prices (pattern: say any amount back — not one memorized price)

    static let prices = t(
        "es-sv-prices", "Prices at the stall", "💶", stage: .survive, scene: "scene_stall",
        situation: "Learn how Spanish prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "¿Cuánto cuesta? ¿Treinta y dos euros? Es muy caro. ¿Tiene algo más barato?",
        phrases: [
            p("es-sv-price-cuesta", "How much is it?", "¿Cuánto cuesta?", ["cuanto", "cuesta"],
              tip: "One thing: cuesta. Several: cuestan. At a till people also say ¿Cuánto es?",
              cue: "Esta chaqueta es de cuero auténtico.", cueEnglish: "This jacket is real leather."),
            p("es-sv-price-cuestan", "How much are they?", "¿Cuánto cuestan?", ["cuanto", "cuestan"],
              tip: "Cuestan for plural — apples, shoes, two jackets.",
              cue: "Esas manzanas están muy buenas.", cueEnglish: "Those apples are really good."),
            p("es-sv-price-pattern", "Thirty-two euros? (pattern)", "¿Treinta y dos euros?", ["treinta", "dos", "euros"],
              tip: "From 31–99: tens + y + ones. Cuarenta y cinco, sesenta y ocho — same shape. Say the price back to check you heard it.",
              cue: "Cuesta treinta y dos euros.", cueEnglish: "It costs thirty-two euros.",
              gloss: "Treinta = 30 · y = and · dos = 2 · euros = euros"),
            p("es-sv-price-cien", "A hundred euros? (pattern)", "¿Cien euros?", ["cien", "euros"],
              tip: "Cien is exactly 100. From 101–199 use ciento: ciento veinte, ciento cincuenta.",
              cue: "Son cien euros.", cueEnglish: "That's a hundred euros.",
              gloss: "Cien = 100 · euros = euros"),
            p("es-sv-price-ciento", "A hundred twenty euros? (pattern)", "¿Ciento veinte euros?", ["ciento", "veinte", "euros"],
              tip: "Ciento + the rest. Same idea for ciento treinta, ciento cuarenta…",
              cue: "Cuesta ciento veinte euros.", cueEnglish: "It costs a hundred twenty euros.",
              gloss: "Ciento = 100 (+rest) · veinte = 20 · euros = euros"),
            p("es-sv-price-doscientos", "Two hundred euros? (pattern)", "¿Doscientos euros?", ["doscientos", "euros"],
              tip: "Doscientos, trescientos, cuatrocientos… Before a feminine noun: doscientas camisas.",
              cue: "Cuesta doscientos euros.", cueEnglish: "It costs two hundred euros.",
              gloss: "Doscientos = 200 · euros = euros"),
            p("es-sv-price-caro", "It's very expensive", "Es muy caro", ["es", "muy", "caro"],
              tip: "Caro / cara matches the thing. Opposite: barato / barata.",
              cue: "Cuesta trescientos euros.", cueEnglish: "It costs three hundred euros.",
              gloss: "Es = it is · muy = very · caro = expensive"),
            p("es-sv-price-barato", "Do you have anything cheaper?", "¿Tiene algo más barato?", ["tiene", "algo", "mas", "barato"],
              tip: "Tiene is polite for shop staff.",
              cue: "Es de excelente calidad.", cueEnglish: "It's excellent quality.",
              gloss: "Tiene = do you have · algo = something · más barato = cheaper")
        ],
        beats: [
            // Scene amounts are NOT the card examples — you reuse the pattern.
            b("es-sv-price-q1", "Mira, esta chaqueta es de cuero auténtico.", "Look, this jacket is real leather.",
              ["cuanto+cuesta"], "¿Cuánto cuesta?",
              nudge: "Ask the price.",
              overlay: "kw_cafe"),
            b("es-sv-price-q2", "Cuesta cuarenta y cinco euros.", "It costs forty-five euros.",
              ["cuarenta+cinco"], "¿Cuarenta y cinco euros?",
              nudge: "Same pattern as treinta y dos — say this price back.", confirms: true),
            b("es-sv-price-q3", "La de lana cuesta ciento cincuenta euros.", "The wool one is a hundred fifty euros.",
              ["ciento+cincuenta"], "¿Ciento cincuenta euros?",
              nudge: "Ciento + the rest — say it back.", confirms: true),
            b("es-sv-price-q4", "Y el abrigo cuesta trescientos euros.", "And the coat costs three hundred euros.",
              ["trescientos", "muy+caro"], "¿Trescientos euros?, or Es muy caro",
              confirms: true),
            b("es-sv-price-q5", "Es de excelente calidad.", "It's excellent quality.",
              ["tiene+barato"], "¿Tiene algo más barato?",
              nudge: "Ask for something cheaper.")
        ]
    )

    // MARK: - 2b. Clock (pattern: any hour — not one memorized time)

    static let clock = t(
        "es-sv-clock", "Telling the time", "🕐", stage: .survive, scene: "scene_plaza",
        situation: "Learn the clock patterns, then use them when someone asks what time it is or when you finish",
        lines: "¿Qué hora es? Son las cinco y media. ¿A qué hora sales? Salgo a las seis.",
        phrases: [
            p("es-sv-clock-ask", "What time is it?", "¿Qué hora es?", ["que", "hora", "es"],
              tip: "Ask whenever you're unsure. People are glad to tell you.",
              cueEnglish: "Ask what time it is.", nudge: "Ask what time it is.",
              gloss: "Qué = what · hora = hour · es = is"),
            p("es-sv-clock-hour", "It's two o'clock (pattern)", "Son las dos", ["son", "las", "dos"],
              tip: "Son las + hour for 2–12. One o'clock is Es la una — only one uses es/la.",
              cue: "¿Qué hora es?", cueEnglish: "What time is it?",
              gloss: "Son = they are · las = the · dos = 2"),
            p("es-sv-clock-media", "It's half past three (pattern)", "Son las tres y media", ["son", "las", "tres", "media"],
              tip: "Y media = half past — any hour. Half past five is Son las cinco y media. Don't lock onto three.",
              cue: "¿Qué hora es?", cueEnglish: "What time is it?",
              gloss: "Son las = it is · tres = 3 · y = and · media = half"),
            p("es-sv-clock-cuarto", "It's quarter past four (pattern)", "Son las cuatro y cuarto", ["son", "las", "cuatro", "cuarto"],
              tip: "Y cuarto = quarter past. Quarter to is menos cuarto: Son las cinco menos cuarto.",
              cue: "¿Qué hora es?", cueEnglish: "What time is it?",
              gloss: "Son las = it is · cuatro = 4 · y = and · cuarto = quarter"),
            p("es-sv-clock-at", "At seven (pattern)", "A las siete", ["las", "siete"],
              tip: "A las + hour answers ¿A qué hora…? One o'clock: A la una.",
              cue: "¿A qué hora quedamos?", cueEnglish: "What time shall we meet?",
              gloss: "A = at · las = the · siete = 7"),
            p("es-sv-clock-salgo", "I get off at five (pattern)", "Salgo a las cinco", ["salgo", "cinco"],
              tip: "Salgo a las… = I leave / get off work at… Swap the hour: Salgo a las seis, a las ocho…",
              cue: "¿A qué hora sales del trabajo?", cueEnglish: "What time do you get off work?",
              gloss: "Salgo = I leave · a las = at · cinco = 5")
        ],
        beats: [
            // Transfer: cards used 2 / 3:30 / 4:15 / 7 / 5 — scene uses other hours.
            b("es-sv-clock-q1", "Uy, se nos hace tarde.", "Oh, we're running late.",
              ["que+hora"], "¿Qué hora es?",
              nudge: "Ask what time it is.",
              overlay: "kw_sol"),
            b("es-sv-clock-q2", "¿Qué hora es?", "What time is it?",
              ["cinco+media", "son+las"], "Son las cinco y media",
              nudge: "Same pattern as tres y media — half past five."),
            b("es-sv-clock-q3", "¿A qué hora sales del trabajo?", "What time do you get off work?",
              ["salgo+seis", "las+seis"], "Salgo a las seis",
              nudge: "You get off at six — use Salgo a las…"),
            b("es-sv-clock-q4", "Perfecto. ¿A qué hora quedamos entonces?", "Perfect. What time shall we meet then?",
              ["las+ocho"], "A las ocho",
              nudge: "Pick eight — A las + hour.")
        ]
    )

    // MARK: - 3. Asking the way

    static let way = t(
        "es-sv-way", "Asking the way", "📍", stage: .dailyLife, scene: "scene_road",
        situation: "You ask a stranger for directions, then give some yourself",
        lines: "Disculpe, ¿sabe dónde está la estación? ¿Queda lejos? Siga derecho y doble a la izquierda.",
        phrases: [
            p("es-sv-way-ask", "Excuse me, do you know where the station is?", "Disculpe, ¿sabe dónde está la estación?", ["disculpe", "sabe", "donde", "estacion"],
              tip: "Disculpe plus sabe: the polite way to stop a stranger. In Spain, tú is common with people your age: Perdona, ¿sabes dónde está…?",
              cueEnglish: "Stop a stranger and ask where the station is.", nudge: "Get their attention, then ask where the station is."),
            p("es-sv-way-far", "Is it far?", "¿Queda lejos?", ["queda", "lejos"],
              tip: "Queda is very common in Latin America for where something is. In Spain: ¿Está lejos?",
              cue: "Sí, está en la calle Mayor, pasando el banco.", cueEnglish: "Yes, it's on Calle Mayor, past the bank."),
            p("es-sv-way-confirm", "Straight, then left, right?", "Derecho, y luego a la izquierda, ¿verdad?", ["derecho", "luego", "izquierda", "verdad"],
              tip: "Say the key parts back with ¿verdad? to check you got them. Siga derecho in Latin America, siga recto in Spain.",
              cue: "Siga derecho dos cuadras y luego doble a la izquierda.", cueEnglish: "Go straight two blocks, then turn left."),
            p("es-sv-way-bank", "Right at the bank?", "¿A la derecha en el banco?", ["derecha", "banco"],
              tip: "Doble (Latin America) and gire (Spain) both mean turn. A cuadra is a block in Latin America, a manzana in Spain.",
              cue: "Y en el banco, doble a la derecha.", cueEnglish: "And at the bank, turn right."),
            p("es-sv-way-blocks", "How many blocks is it?", "¿Cuántas cuadras son?", ["cuantas", "cuadras"],
              tip: "In Spain: ¿Cuántas manzanas son?",
              cue: "Está por aquí cerca.", cueEnglish: "It's right around here."),
            p("es-sv-way-lost", "I'm lost", "Estoy perdido", ["estoy", "perdido"],
              tip: "Perdido for a man, perdida for a woman. Parla adjusts it for you.",
              cue: "¿Necesita ayuda?", cueEnglish: "Do you need help?"),
            p("es-sv-way-thanks", "Thank you very much for your help", "Muchas gracias por su ayuda", ["muchas", "gracias", "ayuda"],
              tip: "Su ayuda is the polite form. A friend would hear: gracias por tu ayuda.",
              cue: "Está enfrente del parque. Que le vaya bien.", cueEnglish: "It's across from the park. Have a good one."),
            p("es-sv-way-give", "Go straight and turn left", "Siga derecho y doble a la izquierda", ["siga", "derecho", "doble", "izquierda"],
              tip: "Giving directions to a stranger: siga and doble are polite commands. To a friend: sigue and dobla.",
              cue: "Perdón, ¿cómo llego a la plaza?", cueEnglish: "Excuse me, how do I get to the plaza?"),
            p("es-sv-way-next", "It's next to the bank", "Está al lado del banco", ["esta", "lado", "banco"],
              tip: "Al lado de is next to, enfrente de is across from, cerca de is near.",
              cue: "¿Y dónde está la farmacia?", cueEnglish: "And where's the pharmacy?"),
            p("es-sv-way-across", "It's across from the park", "Está enfrente del parque", ["esta", "enfrente", "parque"],
              tip: "Del is de plus el. Enfrente de la plaza keeps the la.",
              cue: "¿Y el banco?", cueEnglish: "And the bank?")
        ],
        beats: [
            b("es-sv-way-q1", "Buenas tardes.", "Good afternoon.",
              ["disculpe+estacion"], "Disculpe, ¿sabe dónde está la estación?",
              context: "You're on a street corner. A stranger is about to walk past.",
              nudge: "Stop them politely and ask where the station is."),
            b("es-sv-way-q2", "Sí, está en la calle Mayor, pasando el banco.", "Yes, it's on Calle Mayor, past the bank.",
              ["queda+lejos"], "¿Queda lejos?",
              context: "They pointed vaguely. Check the distance."),
            b("es-sv-way-q3", "Siga derecho dos cuadras y luego doble a la izquierda.", "Go straight two blocks, then turn left.",
              ["derecho+izquierda"], "Derecho, y luego a la izquierda, ¿verdad?",
              context: "Now the directions. Say the key parts back.",
              nudge: "Say the key parts back to check."),
            b("es-sv-way-q4", "Sí. Y en el banco, doble a la derecha.", "Yes. And at the bank, turn right.",
              ["derecha+banco"], "¿A la derecha en el banco?",
              context: "One more turn — confirm it.",
              nudge: "Say that part back to check."),
            b("es-sv-way-q5", "Sí, correcto. Está enfrente del parque. Que le vaya bien.", "Yes, right. It's across from the park. Have a good one.",
              ["gracias+ayuda"], "Muchas gracias por su ayuda",
              context: "You've got it. Thank them."),
            b("es-sv-way-q6", "Perdón, ¿cómo llego a la plaza?", "Excuse me, how do I get to the plaza?",
              ["siga+doble"], "Siga derecho y doble a la izquierda",
              context: "Two blocks later, a tourist stops you.",
              nudge: "Now you give directions."),
            b("es-sv-way-q7", "¿Y dónde está la farmacia?", "And where's the pharmacy?",
              ["lado+banco"], "Está al lado del banco",
              context: "Same tourist — one more question.")
        ]
    )

    // MARK: - 4. At the shop

    static let shop = t(
        "es-sv-shop", "At the shop", "🛒", stage: .dailyLife, scene: "loc_market",
        situation: "You're shopping. Ask, find, and pay, even when they don't have it",
        lines: "Estoy buscando pan. ¿Tienen huevos? Se acabaron. Medio kilo, por favor. ¿Aceptan tarjeta?",
        phrases: [
            p("es-sv-shop-help", "Excuse me, can you help me?", "Disculpe, ¿me puede ayudar?", ["disculpe", "me", "puede", "ayudar"],
              tip: "Disculpe plus puede: polite for any worker. In Spain you'll also hear Perdona.",
              cueEnglish: "Get a worker's attention.", nudge: "Say excuse me, then ask for help."),
            p("es-sv-shop-looking", "I'm just looking, thanks", "Solo estoy mirando, gracias", ["solo", "estoy", "mirando", "gracias"],
              tip: "The easy way to say no to a worker who offers help.",
              cue: "¿Le puedo ayudar en algo?", cueEnglish: "Can I help you with anything?"),
            p("es-sv-shop-bread", "I'm looking for bread", "Estoy buscando pan", ["estoy", "buscando", "pan"],
              tip: "Estoy buscando plus the thing. Swap pan for leche, arroz, huevos.",
              cue: "Claro. ¿Qué está buscando?", cueEnglish: "Of course. What are you looking for?"),
            p("es-sv-shop-aisle", "Which aisle are the eggs in?", "¿En qué pasillo están los huevos?", ["pasillo", "estan", "huevos"],
              tip: "Pasillo is the aisle. Está for one thing, están for several.",
              cue: "Los lácteos están al fondo, a la derecha.", cueEnglish: "Dairy is at the back, on the right."),
            p("es-sv-shop-have", "Do you have eggs?", "¿Tienen huevos?", ["tienen", "huevos"],
              tip: "To one person: tiene. To the shop as a whole, tienen is natural.",
              cue: "¿Necesita algo más?", cueEnglish: "Do you need anything else?", nudge: "Ask if they have eggs."),
            p("es-sv-shop-buywhere", "Do you know where I can buy them?", "¿Sabe dónde puedo comprarlos?", ["sabe", "donde", "puedo", "comprarlos"],
              tip: "When they don't have it, ask for a next step. Comprarlo for one thing, comprarlos for several.",
              cue: "Lo siento, se acabaron los huevos.", cueEnglish: "Sorry, we've run out of eggs."),
            p("es-sv-shop-halfkilo", "Half a kilo, please", "Medio kilo, por favor", ["medio", "kilo"],
              tip: "Un kilo, medio kilo, cuarto de kilo. For counters: ¿Me da…? also works.",
              cue: "¿Cuánto quiere?", cueEnglish: "How much do you want?"),
            p("es-sv-shop-take", "I'll take this one", "Me llevo este", ["me", "llevo", "este"],
              tip: "Me llevo is how you decide out loud. Este for masculine things, esta for feminine.",
              cue: "Tenemos este y este otro. ¿Cuál va a llevar?", cueEnglish: "We have this one and this other one. Which will you take?"),
            p("es-sv-shop-thatsall", "That's all, thanks", "Eso es todo, gracias", ["eso", "es", "todo", "gracias"],
              tip: "The answer to ¿Algo más?",
              cue: "¿Algo más?", cueEnglish: "Anything else?"),
            p("es-sv-shop-card", "Do you accept cards?", "¿Aceptan tarjeta?", ["aceptan", "tarjeta"],
              tip: "Small shops and markets often don't. It's good to ask before they ring you up.",
              cue: "Son doce euros con veinte.", cueEnglish: "That's twelve euros twenty.")
        ],
        beats: [
            b("es-sv-shop-q1", "Buenas tardes. ¿Le puedo ayudar en algo?", "Good afternoon. Can I help you with anything?",
              ["solo+mirando", "estoy+buscando"], "Estoy buscando pan, or Solo estoy mirando, gracias",
              context: "Corner shop. A worker steps toward you."),
            b("es-sv-shop-q2", "Los lácteos están al fondo, a la derecha.", "Dairy is at the back, on the right.",
              ["pasillo"], "¿En qué pasillo están los huevos?",
              context: "You still need eggs. Ask which aisle.",
              nudge: "Ask which aisle the eggs are in."),
            b("es-sv-shop-q3", "¿Necesita algo más?", "Do you need anything else?",
              ["tienen+huevos"], "¿Tienen huevos?",
              context: "Bread is in the basket. Confirm the eggs.",
              nudge: "Ask if they have eggs."),
            b("es-sv-shop-q4", "Lo siento, se acabaron los huevos.", "Sorry, we've run out of eggs.",
              ["sabe+donde"], "¿Sabe dónde puedo comprarlos?",
              context: "Out of luck here — ask where else to try.",
              nudge: "Ask if they know where you can buy them."),
            b("es-sv-shop-q5", "Tenemos este y este otro. ¿Cuál va a llevar?", "We have this one and this other one. Which will you take?",
              ["llevo+este"], "Me llevo este",
              context: "At the cheese counter while you're here anyway."),
            b("es-sv-shop-q6", "¿Cuánto quiere?", "How much do you want?",
              ["medio+kilo"], "Medio kilo, por favor",
              context: "Same counter — they scoop from a wheel."),
            b("es-sv-shop-q7", "¿Algo más?", "Anything else?",
              ["eso+todo"], "Eso es todo, gracias",
              context: "At the till."),
            b("es-sv-shop-q8", "Son doce euros con veinte.", "That's twelve euros twenty.",
              ["aceptan+tarjeta"], "¿Aceptan tarjeta?",
              context: "You're short on cash.",
              nudge: "Ask if they take cards.")
        ]
    )

    // MARK: - 5. Eating out

    static let eat = t(
        "es-sv-eat", "Ordering food", "🍽️", stage: .dailyLife, scene: "scene_terrace",
        situation: "You sit down to eat. Order, ask what's in it, and pay",
        lines: "Una mesa para dos, por favor. ¿Qué me recomienda? Tengo alergia al marisco. La cuenta, por favor.",
        phrases: [
            p("es-sv-eat-table", "A table for two, please", "Una mesa para dos, por favor", ["mesa", "para", "dos"],
              tip: "Change dos to tres, cuatro and so on for a bigger group.",
              cue: "Buenas noches. ¿Cuántos son?", cueEnglish: "Good evening. How many are you?"),
            p("es-sv-eat-menu", "Could you bring me the menu, please?", "¿Me puede traer el menú, por favor?", ["me", "puede", "traer", "menu"],
              tip: "El menú in Latin America. In Spain people say la carta, and tú is common: ¿Me traes la carta?",
              cueEnglish: "Ask the server for the menu.", nudge: "Politely ask them to bring the menu."),
            p("es-sv-eat-recommend", "What do you recommend?", "¿Qué me recomienda?", ["que", "me", "recomienda"],
              tip: "In Spain, with tú: ¿Qué me recomiendas?",
              cue: "¿Ya sabe qué va a pedir?", cueEnglish: "Do you know what you'll order?"),
            p("es-sv-eat-order", "I'd like the chicken, please", "Quisiera el pollo, por favor", ["quisiera", "pollo"],
              tip: "Quisiera is a soft, polite I'd like. Quiero is fine too, but quisiera sounds kinder to a stranger.",
              cue: "El pollo es el favorito de la casa.", cueEnglish: "The chicken is the house favorite."),
            p("es-sv-eat-inside", "What's in this dish?", "¿Qué lleva este plato?", ["que", "lleva", "este", "plato"],
              tip: "In Latin America you'll also hear ¿Qué tiene este plato?",
              cue: "El plato del día lleva camarones.", cueEnglish: "Today's dish has shrimp in it."),
            p("es-sv-eat-allergy", "I'm allergic to shellfish", "Tengo alergia al marisco", ["tengo", "alergia", "marisco"],
              tip: "Same words for a man or a woman. Peanuts are cacahuate in Mexico, cacahuete in Spain, maní in South America.",
              cue: "¿Alguna alergia?", cueEnglish: "Any allergies?"),
            p("es-sv-eat-drink", "To drink, water please", "Para tomar, agua, por favor", ["tomar", "agua"],
              tip: "Agua sin gas is still water, and con gas is sparkling.",
              cue: "¿Y para tomar?", cueEnglish: "And to drink?"),
            p("es-sv-eat-here", "For here", "Para comer aquí", ["para", "comer", "aqui"],
              tip: "In Spain: ¿Para tomar aquí o para llevar? And you answer Para tomar aquí.",
              cue: "¿Para comer aquí o para llevar?", cueEnglish: "For here or to go?"),
            p("es-sv-eat-togo", "To go", "Para llevar", ["para", "llevar"],
              tip: "Always the same two words. Add por favor to be polite.",
              cue: "¿Para comer aquí o para llevar?", cueEnglish: "For here or to go?"),
            p("es-sv-eat-good", "It was very tasty", "Estuvo muy rico", ["estuvo", "muy", "rico"],
              tip: "Estuvo is the past: a meal that's over. Rico means tasty, and delicioso works too.",
              cue: "¿Cómo estuvo todo?", cueEnglish: "How was everything?"),
            p("es-sv-eat-bill", "The check, please", "La cuenta, por favor", ["cuenta"],
              tip: "In Spain the server waits for you to ask, so asking is normal.",
              cueEnglish: "You're done. Ask for the bill.", nudge: "Ask for the bill.")
        ],
        beats: [
            b("es-sv-eat-q1", "Buenas noches. ¿Cuántos son?", "Good evening. How many are you?",
              ["mesa+dos"], "Una mesa para dos, por favor",
              context: "Dinner with Sofía. The host is waiting at the door."),
            b("es-sv-eat-q2", "¿Ya sabe qué va a pedir?", "Do you know what you'll order?",
              ["recomienda", "quisiera+pollo"], "¿Qué me recomienda?, or Quisiera el pollo, por favor",
              context: "Menus are open. Order, or ask what they recommend."),
            b("es-sv-eat-q3", "El plato del día lleva camarones. ¿Alguna alergia?", "Today's dish has shrimp in it. Any allergies?",
              ["tengo+alergia", "que+lleva"], "Tengo alergia al marisco, or ¿Qué lleva este plato?",
              context: "Before you commit — check what's in it."),
            b("es-sv-eat-q4", "¿Y para tomar?", "And to drink?",
              ["tomar+agua"], "Para tomar, agua, por favor",
              context: "Food's decided. Now the drink."),
            b("es-sv-eat-q5", "¿Para comer aquí o para llevar?", "For here or to go?",
              ["comer+aqui", "para+llevar"], "Para comer aquí, or Para llevar",
              context: "They're confirming how you want it."),
            b("es-sv-eat-q6", "¿Cómo estuvo todo?", "How was everything?",
              ["estuvo+rico"], "Estuvo muy rico",
              context: "Plates are cleared."),
            b("es-sv-eat-q7", "¿Postre o café?", "Dessert or coffee?",
              ["cuenta"], "La cuenta, por favor",
              context: "You're done.",
              nudge: "Ask for the bill.")
        ]
    )

    // MARK: - 6. Describing things

    static let describe = t(
        "es-sv-describe", "Describing things", "🎨", stage: .dailyLife, scene: "scene_stall",
        situation: "Tell someone what something looks like, what it's for, and where it is",
        lines: "Es una bolsa pequeña y roja. Es de cuero. Sirve para llevar libros. Parece un teléfono.",
        phrases: [
            p("es-sv-desc-bag", "It's a small red bag", "Es una bolsa pequeña y roja", ["es", "bolsa", "pequena", "roja"],
              tip: "The describing word goes after the thing and matches it: una bolsa roja, un bolso rojo.",
              cue: "¿Cómo es su bolsa?", cueEnglish: "What does your bag look like?"),
            p("es-sv-desc-round", "It's big and round", "Es grande y redondo", ["es", "grande", "redondo"],
              tip: "Shapes: redondo (round), cuadrado (square), largo (long), ancho (wide), estrecho (narrow).",
              cue: "¿Y cómo es el reloj?", cueEnglish: "And what does the watch look like?"),
            p("es-sv-desc-leather", "It's made of leather", "Es de cuero", ["es", "de", "cuero"],
              tip: "Es de plus the material: madera (wood), plástico, metal, tela (cloth), vidrio (glass).",
              cue: "¿De qué es?", cueEnglish: "What's it made of?"),
            p("es-sv-desc-use", "It's for carrying books", "Sirve para llevar libros", ["sirve", "para", "llevar", "libros"],
              tip: "Sirve para plus a verb says what something is for.",
              cue: "¿Para qué sirve?", cueEnglish: "What is it for?"),
            p("es-sv-desc-pockets", "It has two pockets", "Tiene dos bolsillos", ["tiene", "dos", "bolsillos"],
              tip: "Tiene plus a number: tiene tres botones, tiene una cremallera.",
              cue: "¿Tiene algo especial?", cueEnglish: "Does it have anything special?"),
            p("es-sv-desc-table", "It's on the table", "Está sobre la mesa", ["esta", "sobre", "mesa"],
              tip: "Sobre or en is on. Debajo de is under, detrás de is behind, dentro de is inside.",
              cue: "¿Dónde la dejó?", cueEnglish: "Where did you leave it?"),
            p("es-sv-desc-bigger", "It's bigger than that one", "Es más grande que ese", ["es", "mas", "grande", "que", "ese"],
              tip: "Más plus the describing word plus que compares two things.",
              cue: "¿Es más grande que el otro?", cueEnglish: "Is it bigger than the other one?"),
            p("es-sv-desc-looks", "It looks like a phone", "Parece un teléfono", ["parece", "telefono"],
              tip: "Parece un or una is for when you don't know the word. Describe what it resembles.",
              cue: "¿Qué busca exactamente?", cueEnglish: "What exactly are you looking for?"),
            p("es-sv-desc-something", "It's something you use to cook", "Es algo que se usa para cocinar", ["es", "algo", "usa", "cocinar"],
              tip: "When you can't find the word, describe it: es algo que se usa para…",
              cue: "¿Y qué es?", cueEnglish: "And what is it?"),
            p("es-sv-desc-black", "The black one, not the white one", "El negro, no el blanco", ["negro", "blanco"],
              tip: "For a feminine thing: la negra, no la blanca.",
              cue: "¿Cuál? ¿El negro o el blanco?", cueEnglish: "Which? The black one or the white one?")
        ],
        beats: [
            // One lost-bag chat at the stall: describe it until they find it.
            b("es-sv-desc-q1", "¿Cómo es su bolsa?", "What does your bag look like?",
              ["bolsa"], "Es una bolsa pequeña y roja",
              context: "You left a bag at the stall. Sofía is helping you describe it to the seller."),
            b("es-sv-desc-q2", "¿De qué es?", "What's it made of?",
              ["de+cuero"], "Es de cuero",
              context: "He holds up two bags. Narrow it down."),
            b("es-sv-desc-q3", "¿Para qué sirve?", "What is it for?",
              ["sirve+libros"], "Sirve para llevar libros",
              context: "He still isn't sure which one is yours."),
            b("es-sv-desc-q4", "¿Tiene algo especial?", "Does it have anything special?",
              ["dos+bolsillos"], "Tiene dos bolsillos",
              context: "Almost — give him one more detail."),
            b("es-sv-desc-q5", "¿Dónde la dejó?", "Where did you leave it?",
              ["sobre+mesa"], "Está sobre la mesa",
              context: "He asks where you last had it."),
            b("es-sv-desc-q6", "¿Y el reloj que iba dentro?", "And the watch that was inside?",
              ["grande+redondo"], "Es grande y redondo",
              context: "He found a watch in a pocket. Confirm it's yours."),
            b("es-sv-desc-q7", "¿Es más grande que este?", "Is it bigger than this one?",
              ["mas+grande"], "Es más grande que ese",
              context: "He's comparing two watches now."),
            b("es-sv-desc-q8", "¿Busca algo más en la bolsa?", "Looking for anything else in the bag?",
              ["algo+cocinar", "parece"], "Es algo que se usa para cocinar, or Parece un teléfono",
              context: "There's one more thing you packed — you don't know the Spanish word."),
            b("es-sv-desc-q9", "¿Cuál correa? ¿La negra o la blanca?", "Which strap? The black one or the white one?",
              ["negro"], "El negro, no el blanco",
              context: "Last check before he hands everything back.")
        ]
    )

    // MARK: - 7. When something goes wrong

    static let trouble = t(
        "es-sv-trouble", "When something goes wrong", "😬", stage: .dailyLife, scene: "scene_plaza",
        situation: "A wrong order, a lost wallet, a worker who says it's not up to them",
        lines: "Esto no es lo que pedí. Perdí mi cartera. ¿Con quién puedo hablar? Quisiera un reembolso.",
        phrases: [
            p("es-sv-trouble-wrong", "This isn't what I ordered", "Esto no es lo que pedí", ["esto", "no", "pedi"],
              tip: "Pedí is the past: one finished moment, the order you placed.",
              cue: "Aquí tiene su pollo con arroz.", cueEnglish: "Here's your chicken with rice."),
            p("es-sv-trouble-bill", "There's a mistake on the bill", "Hay un error en la cuenta", ["hay", "error", "cuenta"],
              tip: "Hay is there is. Error is a mistake.",
              cue: "Son noventa euros en total.", cueEnglish: "That's ninety euros in total."),
            p("es-sv-trouble-lost", "I lost my wallet", "Perdí mi cartera", ["perdi", "mi", "cartera"],
              tip: "Cartera in Mexico and much of Latin America. Billetera in other places and in Spain.",
              cue: "¿Qué le pasó?", cueEnglish: "What happened?"),
            p("es-sv-trouble-left", "I left my phone on the bus", "Dejé mi teléfono en el autobús", ["deje", "mi", "telefono", "autobus"],
              tip: "Dejé is I left something behind. The bus is camión in Mexico and colectivo in Argentina.",
              cue: "¿Y su teléfono?", cueEnglish: "And your phone?"),
            p("es-sv-trouble-find", "Can you help me find it?", "¿Me puede ayudar a encontrarlo?", ["me", "puede", "ayudar", "encontrarlo"],
              tip: "Puede is polite. Encontrarlo is it; encontrarla for a feminine thing like la cartera.",
              cue: "No lo veo por aquí.", cueEnglish: "I don't see it here."),
            p("es-sv-trouble-who", "Who can I talk to?", "¿Con quién puedo hablar?", ["con", "quien", "puedo", "hablar"],
              tip: "The question for when they say it's not their job. Real workers will often say they don't know.",
              cue: "Yo no sé. Pregúntele a mi compañera.", cueEnglish: "I don't know. Ask my coworker."),
            p("es-sv-trouble-manager", "Can I talk to the person in charge?", "¿Puedo hablar con el encargado?", ["puedo", "hablar", "encargado"],
              tip: "El encargado or la encargada is the person in charge. Gerente is manager.",
              cue: "Eso no depende de mí.", cueEnglish: "That's not up to me."),
            p("es-sv-trouble-refund", "I'd like a refund", "Quisiera un reembolso", ["quisiera", "reembolso"],
              tip: "Reembolso is a refund. To return something: Quisiera devolver esto.",
              cue: "¿En qué puedo ayudarle?", cueEnglish: "How can I help you?"),
            p("es-sv-trouble-broken", "It doesn't work", "No funciona", ["no", "funciona"],
              tip: "Says what's wrong in two words. Add the thing: no funciona el teléfono.",
              cue: "¿Cuál es el problema?", cueEnglish: "What's the problem?"),
            p("es-sv-trouble-help", "I need help, please", "Necesito ayuda, por favor", ["necesito", "ayuda"],
              tip: "For a real emergency say it louder and clearer, and use the word ayuda.",
              cue: "¿Qué pasa?", cueEnglish: "What's going on?")
        ],
        beats: [
            // One dinner that goes wrong: wrong plate → bill → card → manager.
            b("es-sv-trouble-q1", "Aquí tiene su pollo con arroz.", "Here's your chicken with rice.",
              ["no+pedi"], "Esto no es lo que pedí",
              context: "You ordered fish. This isn't it.",
              nudge: "Say this isn't what you ordered."),
            b("es-sv-trouble-q2", "Son noventa euros en total.", "That's ninety euros in total.",
              ["error+cuenta"], "Hay un error en la cuenta",
              context: "They still bring the bill with the chicken on it.",
              nudge: "Tell them there's a mistake on the bill."),
            b("es-sv-trouble-q3", "¿En qué puedo ayudarle?", "How can I help you?",
              ["quisiera+reembolso", "no+funciona"], "Quisiera un reembolso, or No funciona",
              context: "A different waiter comes over. Ask for a refund — or say the card reader isn't working."),
            b("es-sv-trouble-q4", "Eso no depende de mí.", "That's not up to me.",
              ["hablar+encargado"], "¿Puedo hablar con el encargado?",
              context: "He's brushing you off. Ask for the person in charge."),
            b("es-sv-trouble-q5", "Yo no sé. Pregúntele a mi compañera.", "I don't know. Ask my coworker.",
              ["con+quien"], "¿Con quién puedo hablar?",
              context: "Still no manager. Push once more."),
            b("es-sv-trouble-q6", "¿Qué le pasó?", "What happened?",
              ["perdi+cartera", "necesito+ayuda"], "Perdí mi cartera, or Necesito ayuda, por favor",
              context: "Outside after dinner you realize your wallet is gone. A stranger notices."),
            b("es-sv-trouble-q7", "¿Y su teléfono?", "And your phone?",
              ["deje+telefono"], "Dejé mi teléfono en el autobús",
              context: "You're checking pockets — the phone is missing too."),
            b("es-sv-trouble-q8", "No lo veo por aquí.", "I don't see it here.",
              ["ayudar+encontrarlo"], "¿Me puede ayudar a encontrarlo?",
              context: "You're back at the restaurant entrance, searching the ground together.")
        ]
    )
}
