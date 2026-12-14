import Foundation

/// AP Spanish Language and Culture, mapped onto the path.
///
/// Sources: College Board, AP Spanish Language and Culture Course and Exam Description.
/// - Six units, each with its essential questions and recommended instructional contexts.
/// - Skills 2.A to 2.D: grammatical structures, vocabulary, idiomatic and register choices, and cohesive devices.
/// - Skill 3.A: cultural products, practices, and perspectives.
/// - Project Presentation and Project Q&A, which are spoken tasks in the exam.
///
/// The CED names contexts and skills but not a grammar list. The grammar topics below cover the
/// tenses, moods, and pronoun systems those tasks need at intermediate-high to advanced-low.
enum SpanishAP {
    static let topics: [PathTopic] = [
        // MARK: Unit 1, Families and Communities

        t("ap-fam-city", "Town or city", "🏘️",
          "Sofía asks where you live and what you prefer",
          "Vivo en una ciudad grande. Prefiero un pueblo tranquilo. En la ciudad hay mucho tráfico. En un pueblo todos se conocen.",
          [
            p("ap-fam-city-live", "I live in a big city", "Vivo en una ciudad grande", ["vivo", "ciudad"], tip: "Ciudad is city. Pueblo is a small town.", cue: "¿Dónde vives?", cueEnglish: "Where do you live?"),
            p("ap-fam-city-prefer", "I prefer a quiet town", "Prefiero un pueblo tranquilo", ["prefiero", "pueblo"], tip: "Prefiero + noun. Prefiero vivir + infinitive for prefer to live.", cue: "¿Prefieres la ciudad o el campo?", cueEnglish: "Do you prefer the city or the countryside?"),
            p("ap-fam-city-traffic", "The city has a lot of traffic", "En la ciudad hay mucho tráfico", ["ciudad", "hay"], tip: "Hay means there is or there are, for any amount.", cue: "¿Qué es lo malo de la ciudad?", cueEnglish: "What's bad about the city?"),
            p("ap-fam-city-know", "In a small town everyone knows each other", "En un pueblo todos se conocen", ["pueblo", "conocen"], tip: "Se conocen means they know each other.", cue: "¿Y en el campo?", cueEnglish: "And in the countryside?")
          ],
          [
            b("ap-fam-city-q1", "¿Dónde vives?", "Where do you live?", ["ciudad", "pueblo"], "Vivo en una ciudad grande, or Vivo en un pueblo"),
            b("ap-fam-city-q2", "¿Prefieres la ciudad o el campo?", "Do you prefer the city or the countryside?", ["prefiero"], "Prefiero el campo, or Prefiero la ciudad"),
            b("ap-fam-city-q3", "¿Qué es lo malo de la ciudad?", "What's bad about the city?", ["trafico"], "En la ciudad hay mucho tráfico")
          ]),

        t("ap-fam-childhood", "Growing up", "🧒",
          "Sofía asks what your childhood was like",
          "Cuando era joven, vivíamos en un pueblo. Jugaba en la calle. Mi abuela cocinaba todos los domingos.",
          [
            p("ap-fam-child-town", "When I was young, we lived in a town", "Cuando era joven, vivíamos en un pueblo", ["era", "viviamos"], tip: "Imperfect is the ongoing past. Vivíamos means we used to live.", cue: "¿Cómo era tu infancia?", cueEnglish: "What was your childhood like?"),
            p("ap-fam-child-grandma", "My grandma cooked every Sunday", "Mi abuela cocinaba todos los domingos", ["abuela", "cocinaba"], tip: "Cocinaba means she used to cook. Imperfect for habits.", cue: "¿Quién cocinaba en tu casa?", cueEnglish: "Who did the cooking at your home?"),
            p("ap-fam-child-play", "I played in the street", "Jugaba en la calle", ["jugaba", "calle"], cue: "¿Qué hacías después de la escuela?", cueEnglish: "What did you do after school?"),
            p("ap-fam-child-happy", "Back then we were happy", "En ese tiempo éramos felices", ["tiempo", "eramos"], tip: "Éramos means we were.", cue: "¿Cómo era la vida entonces?", cueEnglish: "What was life like back then?")
          ],
          [
            b("ap-fam-child-q1", "¿Cómo era tu infancia?", "What was your childhood like?", ["viviamos", "jugaba"], "Vivíamos en un pueblo, or Jugaba en la calle"),
            b("ap-fam-child-q2", "¿Quién cocinaba en tu casa?", "Who did the cooking at your home?", ["abuela", "madre"], "Mi abuela cocinaba todos los domingos, or Mi madre cocinaba"),
            b("ap-fam-child-q3", "¿Qué hacías después de la escuela?", "What did you do after school?", ["jugaba"], "Jugaba en la calle")
          ]),

        t("ap-fam-community", "Community", "🤝",
          "Sofía asks how you help where you live",
          "Participo en un club del barrio. Ayudo en el comedor comunitario. Los vecinos organizan una fiesta. Me gusta hacer voluntariado.",
          [
            p("ap-fam-comm-club", "I'm in a neighborhood club", "Participo en un club del barrio", ["participo", "barrio"], tip: "Barrio is neighborhood.", cue: "¿Haces algo en tu comunidad?", cueEnglish: "Do you do anything in your community?"),
            p("ap-fam-comm-kitchen", "I help at the community kitchen", "Ayudo en el comedor comunitario", ["ayudo", "comunitario"], tip: "Comunitario is community, as an adjective.", cue: "¿Dónde ayudas?", cueEnglish: "Where do you help?"),
            p("ap-fam-comm-party", "The neighbors organize a party", "Los vecinos organizan una fiesta", ["vecinos", "organizan"], cue: "¿Hay fiestas en tu barrio?", cueEnglish: "Are there parties in your neighborhood?"),
            p("ap-fam-comm-volunteer", "I like to volunteer", "Me gusta hacer voluntariado", ["gusta", "voluntariado"], tip: "Hacer voluntariado means to do volunteer work.", cue: "¿Te gusta el voluntariado?", cueEnglish: "Do you like volunteering?")
          ],
          [
            b("ap-fam-comm-q1", "¿Haces algo en tu comunidad?", "Do you do anything in your community?", ["participo", "ayudo"], "Participo en un club del barrio, or Ayudo en el comedor comunitario"),
            b("ap-fam-comm-q2", "¿Hay fiestas en tu barrio?", "Are there parties in your neighborhood?", ["vecinos"], "Sí, los vecinos organizan una fiesta"),
            b("ap-fam-comm-q3", "¿Te gusta el voluntariado?", "Do you like volunteering?", ["voluntariado"], "Me gusta hacer voluntariado")
          ]),

        t("ap-fam-social", "Social life", "👥",
          "Sofía asks how you treat people and what matters socially",
          "Nos saludamos con un beso. Es importante ser amable. Me llevo bien con mis vecinos. Hablo con la gente en la calle.",
          [
            p("ap-fam-social-greet", "We greet each other with a kiss", "Nos saludamos con un beso", ["saludamos", "beso"], tip: "Nos saludamos means we greet each other. The reflexive can mean each other.", cue: "¿Cómo saludas a tus amigos?", cueEnglish: "How do you greet your friends?"),
            p("ap-fam-social-kind", "It's important to be kind", "Es importante ser amable", ["importante", "amable"], tip: "Es importante + infinitive.", cue: "¿Qué es importante para ti?", cueEnglish: "What's important to you?"),
            p("ap-fam-social-neighbors", "I get along well with my neighbors", "Me llevo bien con mis vecinos", ["llevo", "vecinos"], tip: "Llevarse bien con means to get along with.", cue: "¿Conoces a tus vecinos?", cueEnglish: "Do you know your neighbors?"),
            p("ap-fam-social-people", "I talk to people on the street", "Hablo con la gente en la calle", ["hablo", "gente"], tip: "Gente is people. It takes a singular verb.", cue: "¿Hablas con extraños?", cueEnglish: "Do you talk to strangers?")
          ],
          [
            b("ap-fam-social-q1", "¿Cómo saludas a tus amigos?", "How do you greet your friends?", ["saludamos", "beso"], "Nos saludamos con un beso"),
            b("ap-fam-social-q2", "¿Qué es importante para ti?", "What's important to you?", ["amable"], "Es importante ser amable"),
            b("ap-fam-social-q3", "¿Conoces a tus vecinos?", "Do you know your neighbors?", ["llevo"], "Me llevo bien con mis vecinos")
          ]),

        // MARK: Core grammar used across the units

        t("ap-gram-ser", "Ser or estar", "🔁",
          "Sofía asks who you are and how you are right now",
          "Soy de… Estoy en casa hoy. Descansar es importante. Estoy feliz aquí.",
          [
            p("ap-gram-ser-from", "I'm from…", "Soy de…", ["soy"], tip: "Ser is for identity and permanent traits. Estar is for location and current state.", cue: "¿De dónde eres?", cueEnglish: "Where are you from?"),
            p("ap-gram-ser-home", "I'm at home today", "Estoy en casa hoy", ["estoy", "casa", "hoy"], tip: "Estar + en = location.", cue: "¿Dónde estás?", cueEnglish: "Where are you?"),
            p("ap-gram-ser-rest", "Rest is important", "Descansar es importante", ["descansar", "importante"], tip: "Es + adjective is a general truth.", cue: "¿Y el descanso?", cueEnglish: "And rest?"),
            p("ap-gram-ser-happy", "I'm happy here", "Estoy feliz aquí", ["estoy", "feliz", "aqui"], tip: "Feliz is the same for every gender.", cue: "¿Cómo estás aquí?", cueEnglish: "How are you here?")
          ],
          [
            b("ap-gram-ser-q1", "¿De dónde eres?", "Where are you from?", ["soy"], "Soy de…"),
            b("ap-gram-ser-q2", "¿Dónde estás?", "Where are you?", ["casa"], "Estoy en casa hoy"),
            b("ap-gram-ser-q3", "¿Cómo estás aquí?", "How are you here?", ["feliz"], "Estoy feliz aquí")
          ]),

        t("ap-gram-past", "Past: preterite and imperfect", "🕰️",
          "Sofía asks what happened and what it used to be like",
          "Ayer fui al mercado. Cuando era joven, vivía en el campo. Estaba lloviendo cuando llegué. Fue un día muy bonito.",
          [
            p("ap-gram-past-yesterday", "Yesterday I went to the market", "Ayer fui al mercado", ["ayer", "fui", "mercado"], tip: "Preterite: a finished action with a clear point in time.", cue: "¿Qué hiciste ayer?", cueEnglish: "What did you do yesterday?"),
            p("ap-gram-past-lived", "When I was young, I lived in the country", "Cuando era joven, vivía en el campo", ["joven", "vivia", "campo"], tip: "Imperfect is background, habits, and what was going on.", cue: "¿Dónde vivías de joven?", cueEnglish: "Where did you live when you were young?"),
            p("ap-gram-past-raining", "It was raining when I arrived", "Estaba lloviendo cuando llegué", ["estaba", "lloviendo", "llegue"], tip: "Imperfect for the background, preterite for the event that interrupted it.", cue: "¿Qué pasaba cuando llegaste?", cueEnglish: "What was happening when you arrived?"),
            p("ap-gram-past-day", "It was a really nice day", "Fue un día muy bonito", ["fue", "dia", "bonito"], tip: "Fue is the preterite of ser, and it sums up a finished day.", cue: "¿Qué tal el día?", cueEnglish: "How was the day?")
          ],
          [
            b("ap-gram-past-q1", "¿Qué hiciste ayer?", "What did you do yesterday?", ["fui"], "Ayer fui al mercado"),
            b("ap-gram-past-q2", "¿Dónde vivías de joven?", "Where did you live when you were young?", ["vivia"], "Vivía en el campo"),
            b("ap-gram-past-q3", "¿Qué pasaba cuando llegaste?", "What was happening when you arrived?", ["lloviendo"], "Estaba lloviendo cuando llegué")
          ]),

        t("ap-gram-pron", "Object pronouns", "👉",
          "Sofía asks who you see and who you give things to",
          "Lo conozco bien. Le escribo a mi madre. Me lo dio ayer. Las veo los domingos.",
          [
            p("ap-gram-pron-know", "I know him well", "Lo conozco bien", ["conozco", "bien"], tip: "Lo means him as a direct object. It comes before the verb.", cue: "¿Conoces a Mateo?", cueEnglish: "Do you know Mateo?"),
            p("ap-gram-pron-write", "I write to my mom", "Le escribo a mi madre", ["escribo", "madre"], tip: "Le means to him, to her, or to you (formal). It is an indirect object.", cue: "¿A quién le escribes?", cueEnglish: "Who do you write to?"),
            p("ap-gram-pron-gave", "He gave it to me yesterday", "Me lo dio ayer", ["dio", "ayer"], tip: "Me lo means to me it. Pronouns go before the conjugated verb.", cue: "¿Te dio el libro?", cueEnglish: "Did he give you the book?"),
            p("ap-gram-pron-see", "I see them on Sundays", "Las veo los domingos", ["veo", "domingos"], tip: "Las means them, feminine. It goes before the verb.", cue: "¿Ves a tus primas?", cueEnglish: "Do you see your cousins?")
          ],
          [
            b("ap-gram-pron-q1", "¿Conoces a Mateo?", "Do you know Mateo?", ["conozco"], "Lo conozco bien"),
            b("ap-gram-pron-q2", "¿A quién le escribes?", "Who do you write to?", ["escribo"], "Le escribo a mi madre"),
            b("ap-gram-pron-q3", "¿Ves a tus primas?", "Do you see your cousins?", ["veo"], "Las veo los domingos")
          ]),

        t("ap-gram-pofor", "Por or para", "🎁",
          "Sofía asks who a gift is for and how you get around",
          "Trabajo para una empresa. Estudio por la mañana. Este regalo es para ti. Paso por el parque.",
          [
            p("ap-gram-pofor-company", "I work for a company", "Trabajo para una empresa", ["trabajo", "para", "empresa"], tip: "Para means for a recipient, a purpose, or an employer.", cue: "¿Para quién trabajas?", cueEnglish: "Who do you work for?"),
            p("ap-gram-pofor-morning", "I study in the morning", "Estudio por la mañana", ["estudio", "manana"], tip: "Por means during, around, or through.", cue: "¿Cuándo estudias?", cueEnglish: "When do you study?"),
            p("ap-gram-pofor-gift", "This gift is for you", "Este regalo es para ti", ["regalo", "para", "ti"], cue: "¿Es para mí?", cueEnglish: "Is it for me?"),
            p("ap-gram-pofor-park", "I go through the park", "Paso por el parque", ["paso", "parque"], tip: "Pasar por means to go through or by.", cue: "¿Por dónde vas?", cueEnglish: "Which way are you going?")
          ],
          [
            b("ap-gram-pofor-q1", "¿Para quién trabajas?", "Who do you work for?", ["empresa"], "Trabajo para una empresa"),
            b("ap-gram-pofor-q2", "¿Cuándo estudias?", "When do you study?", ["manana"], "Estudio por la mañana"),
            b("ap-gram-pofor-q3", "¿Es para mí?", "Is it for me?", ["regalo"], "Sí, este regalo es para ti")
          ]),

        // MARK: Unit 2, Language and Culture

        t("ap-lang-world", "Spanish in the world", "🌎",
          "Sofía asks where Spanish is spoken and where words come from",
          "Se habla español en unos veinte países. Muchas palabras españolas vienen del árabe. Cada región tiene su acento. El spanglish es una mezcla de dos idiomas.",
          [
            p("ap-lang-world-countries", "Spanish is spoken in about twenty countries", "Se habla español en unos veinte países", ["habla", "espanol"], tip: "Se habla means it is spoken. Se + third person is a passive with no subject.", cue: "¿Dónde se habla español?", cueEnglish: "Where is Spanish spoken?"),
            p("ap-lang-world-arabic", "Many Spanish words come from Arabic", "Muchas palabras españolas vienen del árabe", ["palabras", "arabe"], tip: "Vienen de means they come from.", cue: "¿De dónde vienen las palabras?", cueEnglish: "Where do the words come from?"),
            p("ap-lang-world-accent", "My accent is from…", "Mi acento es de…", ["acento"], cue: "¿De dónde eres?", cueEnglish: "Where are you from?"),
            p("ap-lang-world-spanglish", "Spanglish is a mix of two languages", "El spanglish es una mezcla de dos idiomas", ["spanglish", "mezcla"], tip: "Mezcla means mix.", cue: "¿Hablas spanglish?", cueEnglish: "Do you speak Spanglish?")
          ],
          [
            b("ap-lang-world-q1", "¿Dónde se habla español?", "Where is Spanish spoken?", ["habla"], "Se habla en muchos países"),
            b("ap-lang-world-q2", "¿De dónde vienen las palabras?", "Where do the words come from?", ["arabe"], "Muchas palabras vienen del árabe"),
            b("ap-lang-world-q3", "¿Hablas spanglish?", "Do you speak Spanglish?", ["mezcla"], "Sí, el spanglish es una mezcla")
          ]),

        t("ap-lang-customs", "Customs and celebrations", "🎊",
          "Sofía asks which holidays you celebrate",
          "Se celebra el Día de los Muertos en noviembre. Hay comida y música. Me encanta la Navidad. Mi familia prepara tamales.",
          [
            p("ap-lang-customs-muertos", "The Day of the Dead is celebrated in November", "Se celebra el Día de los Muertos en noviembre", ["celebra", "muertos"], tip: "Se celebra means it is celebrated.", cue: "¿Qué fiestas hay en tu país?", cueEnglish: "What holidays are there in your country?"),
            p("ap-lang-customs-food", "There's food and music", "Hay comida y música", ["comida", "musica"], cue: "¿Cómo son las fiestas?", cueEnglish: "What are the celebrations like?"),
            p("ap-lang-customs-christmas", "I love Christmas", "Me encanta la Navidad", ["encanta", "navidad"], tip: "Encantar works like gustar: me encanta.", cue: "¿Cuál es tu fiesta favorita?", cueEnglish: "What's your favorite holiday?"),
            p("ap-lang-customs-tamales", "My family makes tamales", "Mi familia prepara tamales", ["familia", "prepara"], cue: "¿Qué se come en Navidad?", cueEnglish: "What do people eat at Christmas?")
          ],
          [
            b("ap-lang-customs-q1", "¿Qué fiestas hay en tu país?", "What holidays are there in your country?", ["celebra"], "Se celebra el Día de los Muertos"),
            b("ap-lang-customs-q2", "¿Cuál es tu fiesta favorita?", "What's your favorite holiday?", ["navidad"], "Me encanta la Navidad"),
            b("ap-lang-customs-q3", "¿Qué se come en Navidad?", "What do people eat at Christmas?", ["prepara"], "Mi familia prepara tamales")
          ]),

        t("ap-lang-register", "Formal or casual", "🗣️",
          "Sofía asks you to switch from casual to polite",
          "¿Podría ayudarme, por favor? Disculpe, ¿dónde está el baño? Oye, ¿qué onda? Gracias por su tiempo.",
          [
            p("ap-lang-reg-polite", "Could you help me, please?", "¿Podría ayudarme, por favor?", ["podria", "ayudarme"], tip: "Podría is polite. It sounds softer than puedes.", cue: "¿Necesita algo?", cueEnglish: "Do you need something?"),
            p("ap-lang-reg-excuse", "Excuse me, where is the bathroom?", "Disculpe, ¿dónde está el baño?", ["disculpe", "bano"], tip: "Disculpe is the formal form of disculpa. Usted is the formal you.", cue: "Hola, ¿en qué le puedo ayudar?", cueEnglish: "Hi, how can I help you?"),
            p("ap-lang-reg-casual", "Hey, what's up?", "Oye, ¿qué onda?", ["oye", "onda"], tip: "Oye and onda are casual. Use them with friends.", cue: "¿Qué tal todo?", cueEnglish: "How's everything?"),
            p("ap-lang-reg-thanks", "Thank you for your time", "Gracias por su tiempo", ["gracias", "tiempo"], tip: "Su is the formal you.", cue: "Eso es todo por hoy.", cueEnglish: "That's all for today.")
          ],
          [
            b("ap-lang-reg-q1", "¿En qué le puedo ayudar?", "How can I help you?", ["podria", "ayudarme"], "¿Podría ayudarme, por favor?"),
            b("ap-lang-reg-q2", "¿Qué tal todo?", "How's everything?", ["onda"], "Oye, ¿qué onda?"),
            b("ap-lang-reg-q3", "Gracias por su ayuda.", "Thank you for your help.", ["tiempo"], "De nada, gracias por su tiempo")
          ]),

        // MARK: Unit 3, Art and Creativity

        t("ap-art-visual", "Murals and painting", "🎨",
          "Sofía shows you a mural and asks what it means",
          "Este mural cuenta la historia del barrio. El pintor usa colores vivos. Me impresiona el detalle. El arte refleja la comunidad.",
          [
            p("ap-art-visual-story", "This mural tells the story of the neighborhood", "Este mural cuenta la historia del barrio", ["mural", "historia"], tip: "Contar means to tell, as in a story.", cue: "¿Qué ves en este mural?", cueEnglish: "What do you see in this mural?"),
            p("ap-art-visual-colors", "The painter uses bright colors", "El pintor usa colores vivos", ["pintor", "colores"], cue: "¿Te gusta el estilo?", cueEnglish: "Do you like the style?"),
            p("ap-art-visual-detail", "The detail impresses me", "Me impresiona el detalle", ["impresiona", "detalle"], tip: "Me impresiona means it impresses me. Impresionar works like gustar.", cue: "¿Qué te parece?", cueEnglish: "What do you think?"),
            p("ap-art-visual-reflect", "Art reflects the community", "El arte refleja la comunidad", ["arte", "refleja"], tip: "Reflejar means to reflect or show.", cue: "¿Por qué es importante el arte?", cueEnglish: "Why is art important?")
          ],
          [
            b("ap-art-visual-q1", "¿Qué ves en este mural?", "What do you see in this mural?", ["historia"], "Este mural cuenta la historia del barrio"),
            b("ap-art-visual-q2", "¿Te gusta el estilo?", "Do you like the style?", ["colores"], "Me gustan los colores vivos"),
            b("ap-art-visual-q3", "¿Por qué es importante el arte?", "Why is art important?", ["refleja"], "El arte refleja la comunidad")
          ]),

        t("ap-art-music", "Music and dance", "💃",
          "Sofía asks what music moves you",
          "Me gusta la música latina. El flamenco es de Andalucía. Bailo salsa los fines de semana. Toco la guitarra desde los diez años.",
          [
            p("ap-art-music-latin", "I like Latin music", "Me gusta la música latina", ["gusta", "musica"], cue: "¿Qué música escuchas?", cueEnglish: "What music do you listen to?"),
            p("ap-art-music-flamenco", "Flamenco is from Andalusia", "El flamenco es de Andalucía", ["flamenco", "andalucia"], tip: "Andalucía is a region in southern Spain.", cue: "¿De dónde es el flamenco?", cueEnglish: "Where is flamenco from?"),
            p("ap-art-music-salsa", "I dance salsa on weekends", "Bailo salsa los fines de semana", ["bailo", "salsa"], cue: "¿Bailas?", cueEnglish: "Do you dance?"),
            p("ap-art-music-guitar", "I've played guitar since I was ten", "Toco la guitarra desde los diez años", ["toco", "guitarra"], tip: "Desde means since. Toco means I play an instrument.", cue: "¿Desde cuándo tocas?", cueEnglish: "Since when do you play?")
          ],
          [
            b("ap-art-music-q1", "¿Qué música escuchas?", "What music do you listen to?", ["musica"], "Me gusta la música latina"),
            b("ap-art-music-q2", "¿Bailas?", "Do you dance?", ["salsa"], "Bailo salsa los fines de semana"),
            b("ap-art-music-q3", "¿Desde cuándo tocas?", "Since when do you play?", ["guitarra"], "Toco la guitarra desde los diez años")
          ]),

        t("ap-art-architecture", "Architecture", "🏛️",
          "Sofía walks you past old buildings and asks what you notice",
          "Esta iglesia es más antigua que la plaza. El edificio tiene balcones de hierro. La arquitectura colonial es la más bonita. Las casas son tan coloridas como las flores.",
          [
            p("ap-art-arch-older", "This church is older than the square", "Esta iglesia es más antigua que la plaza", ["iglesia", "antigua"], tip: "Más + adjective + que means more... than.", cue: "¿Te gusta esta plaza?", cueEnglish: "Do you like this square?"),
            p("ap-art-arch-balconies", "The building has iron balconies", "El edificio tiene balcones de hierro", ["edificio", "balcones"], cue: "¿Qué tiene el edificio?", cueEnglish: "What does the building have?"),
            p("ap-art-arch-colonial", "Colonial architecture is the most beautiful", "La arquitectura colonial es la más bonita", ["arquitectura", "bonita"], tip: "La más bonita means the most beautiful. Bonita agrees with la arquitectura.", cue: "¿Cuál es tu estilo favorito?", cueEnglish: "What's your favorite style?"),
            p("ap-art-arch-colorful", "The houses are as colorful as the flowers", "Las casas son tan coloridas como las flores", ["casas", "coloridas"], tip: "Tan... como means as... as.", cue: "¿Cómo son las casas aquí?", cueEnglish: "What are the houses like here?")
          ],
          [
            b("ap-art-arch-q1", "¿Es más antigua la iglesia o la plaza?", "Is the church or the square older?", ["antigua"], "La iglesia es más antigua que la plaza"),
            b("ap-art-arch-q2", "¿Qué tiene el edificio?", "What does the building have?", ["balcones"], "Tiene balcones de hierro"),
            b("ap-art-arch-q3", "¿Cuál es tu estilo favorito?", "What's your favorite style?", ["arquitectura"], "Me gusta la arquitectura colonial")
          ]),

        t("ap-art-fashion", "Fashion and style", "👗",
          "Sofía compliments your outfit and asks what it says about you",
          "La ropa dice mucho de una persona. Me visto con colores oscuros. Lo que llevas es elegante. Compré esta camisa en el mercado.",
          [
            p("ap-art-fash-clothes", "Clothes say a lot about a person", "La ropa dice mucho de una persona", ["ropa", "dice"], tip: "Decir means to say. Dice means it says.", cue: "¿Qué dice tu ropa de ti?", cueEnglish: "What does your clothing say about you?"),
            p("ap-art-fash-dark", "I dress in dark colors", "Me visto con colores oscuros", ["visto", "oscuros"], tip: "Vestirse con means to dress in.", cue: "¿Qué colores te gustan?", cueEnglish: "What colors do you like?"),
            p("ap-art-fash-elegant", "What you wear is elegant", "Lo que llevas es elegante", ["lo", "que", "llevas"], tip: "Lo que means what, or the thing that.", cue: "Tu camisa es bonita.", cueEnglish: "Your shirt is nice."),
            p("ap-art-fash-bought", "I bought this shirt at the market", "Compré esta camisa en el mercado", ["compre", "camisa", "mercado"], tip: "Compré means I bought, preterite.", cue: "¿Dónde la compraste?", cueEnglish: "Where did you buy it?")
          ],
          [
            b("ap-art-fash-q1", "¿Qué dice tu ropa de ti?", "What does your clothing say about you?", ["ropa"], "La ropa dice mucho de una persona"),
            b("ap-art-fash-q2", "¿Qué colores te gustan?", "What colors do you like?", ["oscuros"], "Me visto con colores oscuros"),
            b("ap-art-fash-q3", "¿Dónde la compraste?", "Where did you buy it?", ["mercado"], "Compré la camisa en el mercado")
          ]),

        // MARK: Unit 4, Science and Technology

        t("ap-sci-phone", "My phone and me", "📱",
          "Sofía asks how much you depend on your phone",
          "Uso el celular para todo. Paso mucho tiempo en las redes sociales. Me ayuda a hablar con mi familia. Es una herramienta útil.",
          [
            p("ap-sci-phone-everything", "I use my phone for everything", "Uso el celular para todo", ["uso", "celular"], tip: "Celular is cell phone in Latin America.", cue: "¿Para qué usas el teléfono?", cueEnglish: "What do you use your phone for?"),
            p("ap-sci-phone-time", "I spend a lot of time on social media", "Paso mucho tiempo en las redes sociales", ["paso", "tiempo", "redes"], tip: "Paso means I spend, present tense.", cue: "¿Cuánto tiempo pasas en el celular?", cueEnglish: "How much time do you spend on your phone?"),
            p("ap-sci-phone-family", "It helps me talk with my family", "Me ayuda a hablar con mi familia", ["ayuda", "hablar"], tip: "Ayudar a + infinitive means to help someone do something.", cue: "¿Y te ayuda?", cueEnglish: "And does it help you?"),
            p("ap-sci-phone-useful", "It's a useful tool", "Es una herramienta útil", ["herramienta", "util"], cue: "¿Es útil?", cueEnglish: "Is it useful?")
          ],
          [
            b("ap-sci-phone-q1", "¿Para qué usas el teléfono?", "What do you use your phone for?", ["celular"], "Uso el celular para todo"),
            b("ap-sci-phone-q2", "¿Cuánto tiempo pasas en el celular?", "How much time do you spend on your phone?", ["tiempo"], "Paso mucho tiempo en las redes"),
            b("ap-sci-phone-q3", "¿Te ayuda el celular?", "Does your phone help you?", ["ayuda"], "Me ayuda a hablar con mi familia")
          ]),

        t("ap-sci-innov", "Innovation", "🔬",
          "Sofía tells you about a discovery in the news",
          "Los científicos descubrieron una vacuna nueva. La inteligencia artificial cambia el trabajo. Es un avance importante. Creo que el futuro será más rápido.",
          [
            p("ap-sci-innov-vaccine", "Scientists discovered a new vaccine", "Los científicos descubrieron una vacuna nueva", ["cientificos", "descubrieron"], tip: "Descubrieron means they discovered, preterite.", cue: "¿Leíste la noticia de ayer?", cueEnglish: "Did you read yesterday's news?"),
            p("ap-sci-innov-ai", "Artificial intelligence is changing work", "La inteligencia artificial cambia el trabajo", ["inteligencia", "cambia"], cue: "¿Qué opinas de la inteligencia artificial?", cueEnglish: "What do you think about artificial intelligence?"),
            p("ap-sci-innov-advance", "It's an important advance", "Es un avance importante", ["avance", "importante"], cue: "¿Crees que es bueno?", cueEnglish: "Do you think it's good?"),
            p("ap-sci-innov-future", "I think the future will be faster", "Creo que el futuro será más rápido", ["creo", "futuro", "sera"], tip: "Será means will be, future tense.", cue: "¿Cómo será el futuro?", cueEnglish: "What will the future be like?")
          ],
          [
            b("ap-sci-innov-q1", "¿Leíste la noticia de ayer?", "Did you read yesterday's news?", ["descubrieron"], "Los científicos descubrieron una vacuna nueva"),
            b("ap-sci-innov-q2", "¿Qué opinas de la inteligencia artificial?", "What do you think about artificial intelligence?", ["cambia"], "La inteligencia artificial cambia el trabajo"),
            b("ap-sci-innov-q3", "¿Cómo será el futuro?", "What will the future be like?", ["futuro"], "Creo que el futuro será más rápido")
          ]),

        t("ap-sci-everyday", "Science in daily life", "🧪",
          "Sofía asks what science you notice at home",
          "La ciencia está en la cocina. Cuando llueve, el agua se evapora. Los paneles solares ahorran dinero. Uso una aplicación para aprender.",
          [
            p("ap-sci-every-kitchen", "Science is in the kitchen", "La ciencia está en la cocina", ["ciencia", "cocina"], cue: "¿Dónde ves la ciencia?", cueEnglish: "Where do you see science?"),
            p("ap-sci-every-water", "When it rains, the water evaporates", "Cuando llueve, el agua se evapora", ["llueve", "evapora"], tip: "Cuando + present means whenever.", cue: "¿Qué pasa con el agua?", cueEnglish: "What happens to the water?"),
            p("ap-sci-every-solar", "Solar panels save money", "Los paneles solares ahorran dinero", ["paneles", "ahorran"], cue: "¿Tienes paneles solares?", cueEnglish: "Do you have solar panels?"),
            p("ap-sci-every-app", "I use an app to learn", "Uso una aplicación para aprender", ["aplicacion", "aprender"], tip: "Para + infinitive means in order to.", cue: "¿Cómo aprendes idiomas?", cueEnglish: "How do you learn languages?")
          ],
          [
            b("ap-sci-every-q1", "¿Dónde ves la ciencia?", "Where do you see science?", ["cocina"], "La ciencia está en la cocina"),
            b("ap-sci-every-q2", "¿Qué pasa con el agua cuando llueve?", "What happens to the water when it rains?", ["evapora"], "El agua se evapora"),
            b("ap-sci-every-q3", "¿Cómo aprendes idiomas?", "How do you learn languages?", ["aplicacion"], "Uso una aplicación para aprender")
          ]),

        t("ap-sci-impact", "Impact on society", "⚖️",
          "Sofía asks whether technology helps or hurts",
          "La tecnología crea empleos y también los destruye. Creo que es bueno, pero hay riesgos. Los jóvenes pasan mucho tiempo frente a la pantalla. Es necesario regular las redes sociales.",
          [
            p("ap-sci-impact-jobs", "Technology creates jobs and also destroys them", "La tecnología crea empleos y también los destruye", ["tecnologia", "empleos"], tip: "También means also. Los here means them.", cue: "¿La tecnología es buena o mala?", cueEnglish: "Is technology good or bad?"),
            p("ap-sci-impact-risks", "I think it's good, but there are risks", "Creo que es bueno, pero hay riesgos", ["creo", "pero", "riesgos"], tip: "Pero means but. Hay means there are.", cue: "¿Y qué riesgos ves?", cueEnglish: "And what risks do you see?"),
            p("ap-sci-impact-screens", "Young people spend a lot of time in front of the screen", "Los jóvenes pasan mucho tiempo frente a la pantalla", ["jovenes", "pantalla"], cue: "¿Y los jóvenes?", cueEnglish: "And young people?"),
            p("ap-sci-impact-regulate", "It's necessary to regulate social media", "Es necesario regular las redes sociales", ["necesario", "regular"], tip: "Es necesario + infinitive.", cue: "¿Qué se debe hacer?", cueEnglish: "What should be done?")
          ],
          [
            b("ap-sci-impact-q1", "¿La tecnología es buena o mala?", "Is technology good or bad?", ["empleos"], "Crea empleos y también los destruye"),
            b("ap-sci-impact-q2", "¿Y qué riesgos ves?", "And what risks do you see?", ["riesgos"], "Creo que es bueno, pero hay riesgos"),
            b("ap-sci-impact-q3", "¿Qué se debe hacer?", "What should be done?", ["regular"], "Es necesario regular las redes sociales")
          ]),

        // MARK: Grammar for Units 4 to 6

        t("ap-gram-compare", "Comparing things", "📊",
          "Sofía asks you to compare two places",
          "Madrid es más grande que mi pueblo. Es tan bonita como Barcelona. Tiene menos tráfico que Nueva York. Es el mejor lugar del mundo.",
          [
            p("ap-gram-cmp-bigger", "Madrid is bigger than my town", "Madrid es más grande que mi pueblo", ["madrid", "mas", "grande"], tip: "Más + adjective + que means more... than.", cue: "¿Es grande tu ciudad?", cueEnglish: "Is your city big?"),
            p("ap-gram-cmp-pretty", "It's as pretty as Barcelona", "Es tan bonita como Barcelona", ["tan", "bonita", "como"], tip: "Tan... como means as... as.", cue: "¿Y Barcelona?", cueEnglish: "And Barcelona?"),
            p("ap-gram-cmp-less", "It has less traffic than New York", "Tiene menos tráfico que Nueva York", ["menos", "trafico", "nueva", "york"], tip: "Menos... que means less... than.", cue: "¿Y el tráfico allí?", cueEnglish: "And the traffic there?"),
            p("ap-gram-cmp-best", "It's the best place in the world", "Es el mejor lugar del mundo", ["mejor", "lugar", "mundo"], tip: "El mejor means the best.", cue: "¿Cuál es tu lugar favorito?", cueEnglish: "What's your favorite place?")
          ],
          [
            b("ap-gram-cmp-q1", "¿Es más grande Madrid o tu pueblo?", "Is Madrid or your town bigger?", ["grande"], "Madrid es más grande que mi pueblo"),
            b("ap-gram-cmp-q2", "¿Y Madrid es bonita?", "And is Madrid pretty?", ["tan"], "Es tan bonita como Barcelona"),
            b("ap-gram-cmp-q3", "¿Cuál es tu lugar favorito?", "What's your favorite place?", ["mejor"], "Es el mejor lugar del mundo")
          ]),

        t("ap-gram-cond", "If and would: conditional", "🔀",
          "Sofía asks where you would go if you could",
          "Si pudiera, viajaría a Colombia. Podría ayudarte mañana. Me gustaría vivir cerca del mar. Si llueve, me quedo en casa.",
          [
            p("ap-gram-cond-colombia", "If I could, I'd travel to Colombia", "Si pudiera, viajaría a Colombia", ["pudiera", "viajaria", "colombia"], tip: "Si + imperfect subjunctive, then the conditional.", cue: "¿Adónde irías si pudieras?", cueEnglish: "Where would you go if you could?"),
            p("ap-gram-cond-help", "I could help you tomorrow", "Podría ayudarte mañana", ["podria", "ayudarte", "manana"], tip: "Podría means could, or would be able to.", cue: "¿Puedes ayudarme mañana?", cueEnglish: "Can you help me tomorrow?"),
            p("ap-gram-cond-sea", "I'd like to live near the sea", "Me gustaría vivir cerca del mar", ["gustaria", "vivir", "mar"], tip: "Me gustaría is the polite way to say I'd like.", cue: "¿Dónde te gustaría vivir?", cueEnglish: "Where would you like to live?"),
            p("ap-gram-cond-rain", "If it rains, I stay home", "Si llueve, me quedo en casa", ["llueve", "quedo", "casa"], tip: "Si + present, then present, is a real possibility.", cue: "¿Y si llueve mañana?", cueEnglish: "And if it rains tomorrow?")
          ],
          [
            b("ap-gram-cond-q1", "¿Adónde irías si pudieras?", "Where would you go if you could?", ["viajaria"], "Si pudiera, viajaría a Colombia"),
            b("ap-gram-cond-q2", "¿Dónde te gustaría vivir?", "Where would you like to live?", ["mar"], "Me gustaría vivir cerca del mar"),
            b("ap-gram-cond-q3", "¿Y si llueve mañana?", "And if it rains tomorrow?", ["quedo"], "Si llueve, me quedo en casa")
          ]),

        t("ap-gram-perfect", "Present perfect", "📝",
          "Sofía asks what you have done and tried lately",
          "He estudiado mucho esta semana. Ha llovido todo el día. Nunca he probado el mole. ¿Has comido tamales?",
          [
            p("ap-gram-perf-studied", "I've studied a lot this week", "He estudiado mucho esta semana", ["estudiado", "semana"], tip: "He + past participle means have done.", cue: "¿Qué has hecho esta semana?", cueEnglish: "What have you done this week?"),
            p("ap-gram-perf-rain", "It has rained all day", "Ha llovido todo el día", ["llovido", "dia"], cue: "¿Cómo ha estado el clima?", cueEnglish: "How has the weather been?"),
            p("ap-gram-perf-mole", "I've never tried mole", "Nunca he probado el mole", ["nunca", "probado", "mole"], tip: "Nunca he means I've never.", cue: "¿Has probado comida mexicana?", cueEnglish: "Have you tried Mexican food?"),
            p("ap-gram-perf-tamales", "Have you eaten tamales?", "¿Has comido tamales?", ["has", "comido", "tamales"], cue: "¿Te gustan los tamales?", cueEnglish: "Do you like tamales?")
          ],
          [
            b("ap-gram-perf-q1", "¿Qué has hecho esta semana?", "What have you done this week?", ["estudiado"], "He estudiado mucho esta semana"),
            b("ap-gram-perf-q2", "¿Cómo ha estado el clima?", "How has the weather been?", ["llovido"], "Ha llovido todo el día"),
            b("ap-gram-perf-q3", "¿Has probado comida mexicana?", "Have you tried Mexican food?", ["probado"], "Nunca he probado el mole")
          ]),

        t("ap-gram-relative", "Relative pronouns", "🔗",
          "Sofía asks about the people and things you mention",
          "La persona que conocí es mi maestra. El libro del que hablamos es bueno. Lo que más me gusta es la playa. Quien me ayudó fue Sofía.",
          [
            p("ap-gram-rel-person", "The person I met is my teacher", "La persona que conocí es mi maestra", ["persona", "que", "conoci"], tip: "Que means that, or who, for people or things.", cue: "¿Quién es esa persona?", cueEnglish: "Who is that person?"),
            p("ap-gram-rel-book", "The book we talked about is good", "El libro del que hablamos es bueno", ["libro", "hablamos", "bueno"], tip: "Del que means about which.", cue: "¿Qué libro?", cueEnglish: "Which book?"),
            p("ap-gram-rel-like", "What I like most is the beach", "Lo que más me gusta es la playa", ["lo", "que", "gusta", "playa"], tip: "Lo que means what, or the thing that.", cue: "¿Qué te gusta más de aquí?", cueEnglish: "What do you like most here?"),
            p("ap-gram-rel-who", "The one who helped me was Sofía", "Quien me ayudó fue Sofía", ["quien", "ayudo", "sofia"], tip: "Quien means who, for people.", cue: "¿Quién te ayudó?", cueEnglish: "Who helped you?")
          ],
          [
            b("ap-gram-rel-q1", "¿Quién es esa persona?", "Who is that person?", ["conoci"], "La persona que conocí es mi maestra"),
            b("ap-gram-rel-q2", "¿Qué libro?", "Which book?", ["hablamos"], "El libro del que hablamos es bueno"),
            b("ap-gram-rel-q3", "¿Quién te ayudó?", "Who helped you?", ["ayudo"], "Quien me ayudó fue Sofía")
          ]),

        t("ap-gram-subj", "Subjunctive: feelings, wishes, doubt", "💭",
          "Sofía asks how you feel about what other people do",
          "Me alegra que estés aquí. Espero que tengas un buen día. Dudo que sea fácil. Quiero que vengas conmigo.",
          [
            p("ap-gram-subj-glad", "I'm glad you're here", "Me alegra que estés aquí", ["alegra", "estes"], tip: "Subjunctive after feelings: me alegra que + subjunctive.", cue: "Gracias por venir.", cueEnglish: "Thanks for coming."),
            p("ap-gram-subj-hope", "I hope you have a good day", "Espero que tengas un buen día", ["espero", "tengas", "dia"], tip: "Espero que + subjunctive is a hope about someone else.", cue: "¿Qué vas a hacer hoy?", cueEnglish: "What are you going to do today?"),
            p("ap-gram-subj-doubt", "I doubt it's easy", "Dudo que sea fácil", ["dudo", "sea", "facil"], tip: "Dudar que + subjunctive. Sea is the subjunctive of ser.", cue: "¿Es difícil aprender español?", cueEnglish: "Is it hard to learn Spanish?"),
            p("ap-gram-subj-want", "I want you to come with me", "Quiero que vengas conmigo", ["quiero", "vengas", "conmigo"], tip: "Quiero que + subjunctive when someone else must do it.", cue: "¿Qué quieres que haga?", cueEnglish: "What do you want me to do?")
          ],
          [
            b("ap-gram-subj-q1", "Gracias por venir.", "Thanks for coming.", ["alegra"], "Me alegra que estés aquí"),
            b("ap-gram-subj-q2", "Mañana tengo un examen.", "I have an exam tomorrow.", ["espero"], "Espero que tengas suerte"),
            b("ap-gram-subj-q3", "¿Es difícil aprender español?", "Is it hard to learn Spanish?", ["dudo"], "Dudo que sea fácil")
          ]),

        t("ap-gram-passive", "Passive se", "🪧",
          "Sofía asks how things are sold, done, or said here",
          "Se vende pan en la esquina. Se necesita ayuda en el mercado. Se dice que el mole tarda muchas horas. Aquí se habla despacio.",
          [
            p("ap-gram-pass-bread", "Bread is sold on the corner", "Se vende pan en la esquina", ["vende", "pan", "esquina"], tip: "Se + third person is the passive: it is sold.", cue: "¿Dónde compro pan?", cueEnglish: "Where do I buy bread?"),
            p("ap-gram-pass-help", "Help is needed at the market", "Se necesita ayuda en el mercado", ["necesita", "ayuda", "mercado"], cue: "¿Necesitan ayuda aquí?", cueEnglish: "Do they need help here?"),
            p("ap-gram-pass-mole", "They say the mole takes many hours", "Se dice que el mole tarda muchas horas", ["dice", "mole", "horas"], tip: "Se dice que means it is said that.", cue: "¿Cuánto tarda la receta?", cueEnglish: "How long does the recipe take?"),
            p("ap-gram-pass-slow", "Here people speak slowly", "Aquí se habla despacio", ["aqui", "habla", "despacio"], cue: "¿Cómo se habla aquí?", cueEnglish: "How do people speak here?")
          ],
          [
            b("ap-gram-pass-q1", "¿Dónde compro pan?", "Where do I buy bread?", ["vende"], "Se vende pan en la esquina"),
            b("ap-gram-pass-q2", "¿Necesitan ayuda aquí?", "Do they need help here?", ["necesita"], "Sí, se necesita ayuda en el mercado"),
            b("ap-gram-pass-q3", "¿Cómo se habla aquí?", "How do people speak here?", ["despacio"], "Aquí se habla despacio")
          ]),

        // MARK: Unit 5, Contemporary Life

        t("ap-cont-career", "Career plans", "🎯",
          "Sofía asks what you studied, did, and want to do",
          "Quiero estudiar ingeniería. Trabajé en una oficina durante dos años. Algún día tendré mi propio negocio. Voy a solicitar un trabajo aquí.",
          [
            p("ap-cont-career-study", "I want to study engineering", "Quiero estudiar ingeniería", ["quiero", "estudiar", "ingenieria"], cue: "¿Qué quieres estudiar?", cueEnglish: "What do you want to study?"),
            p("ap-cont-career-worked", "I worked in an office for two years", "Trabajé en una oficina durante dos años", ["trabaje", "oficina", "anos"], tip: "Trabajé means I worked, preterite, a finished period.", cue: "¿Dónde trabajaste antes?", cueEnglish: "Where did you work before?"),
            p("ap-cont-career-business", "One day I'll have my own business", "Algún día tendré mi propio negocio", ["algun", "dia", "tendre", "negocio"], tip: "Tendré means I will have, future tense.", cue: "¿Qué quieres hacer en el futuro?", cueEnglish: "What do you want to do in the future?"),
            p("ap-cont-career-apply", "I'm going to apply for a job here", "Voy a solicitar un trabajo aquí", ["voy", "solicitar", "trabajo"], tip: "Ir a + infinitive means going to.", cue: "¿Y ahora qué haces?", cueEnglish: "And what are you doing now?")
          ],
          [
            b("ap-cont-career-q1", "¿Qué quieres estudiar?", "What do you want to study?", ["ingenieria"], "Quiero estudiar ingeniería"),
            b("ap-cont-career-q2", "¿Dónde trabajaste antes?", "Where did you work before?", ["oficina"], "Trabajé en una oficina durante dos años"),
            b("ap-cont-career-q3", "¿Qué quieres hacer en el futuro?", "What do you want to do in the future?", ["negocio"], "Algún día tendré mi propio negocio")
          ]),

        t("ap-cont-health", "Food and health", "🥗",
          "Sofía asks about your routine and what you eat",
          "Como más verduras que antes. Debo dormir ocho horas. Me duele la cabeza. Es importante hacer ejercicio.",
          [
            p("ap-cont-health-veg", "I eat more vegetables than before", "Como más verduras que antes", ["como", "verduras"], tip: "Más... que antes means more than before.", cue: "¿Cómo es tu dieta?", cueEnglish: "What's your diet like?"),
            p("ap-cont-health-sleep", "I have to sleep eight hours", "Debo dormir ocho horas", ["debo", "dormir", "ocho"], tip: "Deber + infinitive means should or must.", cue: "¿Cuántas horas duermes?", cueEnglish: "How many hours do you sleep?"),
            p("ap-cont-health-head", "My head hurts", "Me duele la cabeza", ["duele", "cabeza"], tip: "Doler works like gustar: me duele.", cue: "¿Cómo estás hoy?", cueEnglish: "How are you today?"),
            p("ap-cont-health-exercise", "Exercise is important", "Es importante hacer ejercicio", ["importante", "ejercicio"], cue: "¿Haces ejercicio?", cueEnglish: "Do you exercise?")
          ],
          [
            b("ap-cont-health-q1", "¿Cómo es tu dieta?", "What's your diet like?", ["verduras"], "Como más verduras"),
            b("ap-cont-health-q2", "¿Cuántas horas duermes?", "How many hours do you sleep?", ["ocho"], "Debo dormir ocho horas"),
            b("ap-cont-health-q3", "¿Haces ejercicio?", "Do you exercise?", ["ejercicio"], "Sí, es importante hacer ejercicio")
          ]),

        t("ap-cont-leisure", "Sports and free time", "⚽",
          "Sofía asks what you do on your day off",
          "Corro en el parque los martes. Juego al tenis. Mi equipo ganó el domingo. El partido fue bueno.",
          [
            p("ap-cont-leisure-run", "I run in the park on Tuesdays", "Corro en el parque los martes", ["corro", "parque", "martes"], cue: "¿Qué haces en tu tiempo libre?", cueEnglish: "What do you do in your free time?"),
            p("ap-cont-leisure-tennis", "I play tennis", "Juego al tenis", ["juego", "tenis"], tip: "Jugar al means to play a sport.", cue: "¿Qué deporte practicas?", cueEnglish: "What sport do you play?"),
            p("ap-cont-leisure-won", "My team won on Sunday", "Mi equipo ganó el domingo", ["equipo", "gano", "domingo"], tip: "Ganó means won, preterite.", cue: "¿Cómo jugó tu equipo?", cueEnglish: "How did your team play?"),
            p("ap-cont-leisure-game", "The game was good", "El partido fue bueno", ["partido", "fue"], tip: "Fue is the preterite of ser.", cue: "¿Qué tal el partido?", cueEnglish: "How was the game?")
          ],
          [
            b("ap-cont-leisure-q1", "¿Qué haces en tu tiempo libre?", "What do you do in your free time?", ["corro"], "Corro en el parque los martes"),
            b("ap-cont-leisure-q2", "¿Qué deporte practicas?", "What sport do you play?", ["tenis"], "Juego al tenis"),
            b("ap-cont-leisure-q3", "¿Cómo jugó tu equipo?", "How did your team play?", ["gano"], "Mi equipo ganó el domingo")
          ]),

        t("ap-cont-media", "Shows and podcasts", "📺",
          "Sofía asks what you watch and listen to",
          "Vi una película muy buena anoche. Las series en español son populares. Escucho podcasts en el tren. Hace diez años no existían.",
          [
            p("ap-cont-media-movie", "I watched a really good movie last night", "Vi una película muy buena anoche", ["vi", "pelicula", "anoche"], tip: "Vi is the preterite of ver: I saw or watched.", cue: "¿Qué viste?", cueEnglish: "What did you watch?"),
            p("ap-cont-media-series", "Spanish shows are popular", "Las series en español son populares", ["series", "espanol", "populares"], cue: "¿Ves series en español?", cueEnglish: "Do you watch shows in Spanish?"),
            p("ap-cont-media-podcast", "I listen to podcasts on the train", "Escucho podcasts en el tren", ["escucho", "podcasts", "tren"], cue: "¿Cómo practicas tu español?", cueEnglish: "How do you practice your Spanish?"),
            p("ap-cont-media-ago", "Ten years ago they didn't exist", "Hace diez años no existían", ["hace", "diez", "anos", "existian"], tip: "Hace + time means ago. Existían means used to exist.", cue: "¿Y hace diez años?", cueEnglish: "And ten years ago?")
          ],
          [
            b("ap-cont-media-q1", "¿Qué viste anoche?", "What did you watch last night?", ["pelicula"], "Vi una película muy buena anoche"),
            b("ap-cont-media-q2", "¿Ves series en español?", "Do you watch shows in Spanish?", ["series"], "Sí, las series en español son populares"),
            b("ap-cont-media-q3", "¿Cómo practicas tu español?", "How do you practice your Spanish?", ["podcasts"], "Escucho podcasts en el tren")
          ]),

        t("ap-cont-changed", "How life has changed", "⏳",
          "Sofía asks how life was before smartphones",
          "Hace veinte años no había internet. Antes, la gente escribía cartas. La vida ha cambiado mucho. Ahora todo es más rápido.",
          [
            p("ap-cont-changed-internet", "Twenty years ago there was no internet", "Hace veinte años no había internet", ["hace", "veinte", "internet"], tip: "Había means there was, or there used to be.", cue: "¿Cómo era la vida antes?", cueEnglish: "What was life like before?"),
            p("ap-cont-changed-letters", "People used to write letters", "Antes, la gente escribía cartas", ["antes", "escribia", "cartas"], tip: "Escribía means used to write. Imperfect for a habit.", cue: "¿Cómo te comunicabas?", cueEnglish: "How did you communicate?"),
            p("ap-cont-changed-has", "Life has changed a lot", "La vida ha cambiado mucho", ["vida", "ha", "cambiado"], tip: "Ha cambiado means has changed, present perfect.", cue: "¿Qué cambió más?", cueEnglish: "What changed the most?"),
            p("ap-cont-changed-faster", "Now everything is faster", "Ahora todo es más rápido", ["ahora", "todo", "rapido"], cue: "¿Te gusta más ahora?", cueEnglish: "Do you like it more now?")
          ],
          [
            b("ap-cont-changed-q1", "¿Cómo era la vida antes?", "What was life like before?", ["internet"], "Hace veinte años no había internet"),
            b("ap-cont-changed-q2", "¿Cómo te comunicabas?", "How did you communicate?", ["cartas"], "Antes, la gente escribía cartas"),
            b("ap-cont-changed-q3", "¿Qué cambió más?", "What changed the most?", ["cambiado"], "La vida ha cambiado mucho")
          ]),

        t("ap-cont-travel", "Travel and tourism", "🗺️",
          "Sofía asks where you have been and where you would love to go",
          "He viajado a Perú. Me encantaría visitar Machu Picchu. El tren es barato. Hay muchas playas bonitas.",
          [
            p("ap-cont-travel-peru", "I have traveled to Peru", "He viajado a Perú", ["viajado", "peru"], tip: "He viajado means I have traveled, present perfect.", cue: "¿Has viajado a otros países?", cueEnglish: "Have you traveled to other countries?"),
            p("ap-cont-travel-machu", "I'd love to visit Machu Picchu", "Me encantaría visitar Machu Picchu", ["encantaria", "visitar", "machu"], tip: "Encantaría means would love, conditional.", cue: "¿Qué lugar quieres visitar?", cueEnglish: "Which place do you want to visit?"),
            p("ap-cont-travel-train", "The train is cheap", "El tren es barato", ["tren", "barato"], cue: "¿Cómo viajas por allí?", cueEnglish: "How do you travel around there?"),
            p("ap-cont-travel-beaches", "There are many beautiful beaches", "Hay muchas playas bonitas", ["hay", "playas"], cue: "¿Qué hay allí?", cueEnglish: "What is there?")
          ],
          [
            b("ap-cont-travel-q1", "¿Has viajado a otros países?", "Have you traveled to other countries?", ["viajado"], "He viajado a Perú"),
            b("ap-cont-travel-q2", "¿Qué lugar quieres visitar?", "Which place do you want to visit?", ["encantaria"], "Me encantaría visitar Machu Picchu"),
            b("ap-cont-travel-q3", "¿Qué hay allí?", "What is there?", ["playas"], "Hay muchas playas bonitas")
          ]),

        // MARK: Unit 6, Global Contexts

        t("ap-glob-global", "Global communication", "🌐",
          "Sofía asks how you stay in touch with the world",
          "Las noticias llegan en segundos. Hablo con personas de otros países. Es importante saber otro idioma. Me comunico por videollamada.",
          [
            p("ap-glob-global-news", "News arrives in seconds", "Las noticias llegan en segundos", ["noticias", "llegan", "segundos"], cue: "¿Qué tan rápido llegan las noticias?", cueEnglish: "How fast does news arrive?"),
            p("ap-glob-global-people", "I talk with people from other countries", "Hablo con personas de otros países", ["hablo", "personas", "paises"], cue: "¿Con quién hablas por el mundo?", cueEnglish: "Who do you talk to around the world?"),
            p("ap-glob-global-language", "It's important to know another language", "Es importante saber otro idioma", ["saber", "otro", "idioma"], cue: "¿Por qué estudias español?", cueEnglish: "Why do you study Spanish?"),
            p("ap-glob-global-video", "I keep in touch by video call", "Me comunico por videollamada", ["comunico", "videollamada"], tip: "Por means by means of.", cue: "¿Cómo hablas con tu familia?", cueEnglish: "How do you talk to your family?")
          ],
          [
            b("ap-glob-global-q1", "¿Qué tan rápido llegan las noticias?", "How fast does news arrive?", ["segundos"], "Llegan en segundos"),
            b("ap-glob-global-q2", "¿Con quién hablas por el mundo?", "Who do you talk to around the world?", ["personas"], "Hablo con personas de otros países"),
            b("ap-glob-global-q3", "¿Cómo hablas con tu familia?", "How do you talk to your family?", ["videollamada"], "Me comunico por videollamada")
          ]),

        t("ap-glob-climate", "Climate and nature", "🌍",
          "Sofía asks what should change for the planet",
          "El cambio climático afecta a todos. Hay más sequías que antes. Hay que proteger los bosques. Es necesario reciclar.",
          [
            p("ap-glob-climate-affects", "Climate change affects everyone", "El cambio climático afecta a todos", ["cambio", "climatico", "afecta"], cue: "¿Qué problema es más urgente?", cueEnglish: "Which problem is most urgent?"),
            p("ap-glob-climate-drought", "There are more droughts than before", "Hay más sequías que antes", ["sequias", "antes"], tip: "Más... que antes means more than before.", cue: "¿Notas cambios en el clima?", cueEnglish: "Do you notice changes in the weather?"),
            p("ap-glob-climate-forests", "We have to protect the forests", "Hay que proteger los bosques", ["hay", "proteger", "bosques"], tip: "Hay que + infinitive means one must.", cue: "¿Qué se debe hacer?", cueEnglish: "What should be done?"),
            p("ap-glob-climate-recycle", "It's necessary to recycle", "Es necesario reciclar", ["necesario", "reciclar"], cue: "¿Tú reciclas?", cueEnglish: "Do you recycle?")
          ],
          [
            b("ap-glob-climate-q1", "¿Qué problema es más urgente?", "Which problem is most urgent?", ["climatico"], "El cambio climático afecta a todos"),
            b("ap-glob-climate-q2", "¿Notas cambios en el clima?", "Do you notice changes in the weather?", ["sequias"], "Sí, hay más sequías que antes"),
            b("ap-glob-climate-q3", "¿Qué se debe hacer?", "What should be done?", ["bosques"], "Hay que proteger los bosques")
          ]),

        t("ap-glob-history", "History and identity", "📜",
          "Sofía asks about the history behind a place",
          "La conquista cambió la región. El país se independizó en 1821. Durante la época colonial había muchas iglesias. Mi bisabuelo llegó en barco.",
          [
            p("ap-glob-hist-conquest", "The conquest changed the region", "La conquista cambió la región", ["conquista", "cambio", "region"], tip: "Preterite for finished events in history.", cue: "¿Qué pasó aquí en el pasado?", cueEnglish: "What happened here in the past?"),
            p("ap-glob-hist-independence", "The country became independent in 1821", "El país se independizó en 1821", ["independizo"], tip: "Se independizó means became independent.", cue: "¿Cuándo fue la independencia?", cueEnglish: "When was independence?"),
            p("ap-glob-hist-colonial", "In colonial times there were many churches", "Durante la época colonial había muchas iglesias", ["durante", "colonial", "habia", "iglesias"], tip: "Había is imperfect, a state in the past.", cue: "¿Cómo era la ciudad antes?", cueEnglish: "What was the city like before?"),
            p("ap-glob-hist-grandpa", "My great-grandfather arrived by boat", "Mi bisabuelo llegó en barco", ["bisabuelo", "llego", "barco"], cue: "¿De dónde viene tu familia?", cueEnglish: "Where does your family come from?")
          ],
          [
            b("ap-glob-hist-q1", "¿Qué pasó aquí en el pasado?", "What happened here in the past?", ["conquista"], "La conquista cambió la región"),
            b("ap-glob-hist-q2", "¿Cuándo fue la independencia?", "When was independence?", ["independiz"], "El país se independizó en 1821"),
            b("ap-glob-hist-q3", "¿De dónde viene tu familia?", "Where does your family come from?", ["bisabuelo"], "Mi bisabuelo llegó en barco")
          ]),

        t("ap-glob-policy", "Policy and planning", "🏙️",
          "Sofía asks what the city should do, and what you would do as mayor",
          "El gobierno debería invertir en transporte. Si yo fuera alcalde, construiría más parques. Si hay más bicis, hay menos tráfico. Según el artículo, la ciudad está creciendo.",
          [
            p("ap-glob-policy-invest", "The government should invest in transportation", "El gobierno debería invertir en transporte", ["gobierno", "deberia", "invertir"], tip: "Debería means should, the conditional of deber.", cue: "¿Qué debería hacer la ciudad?", cueEnglish: "What should the city do?"),
            p("ap-glob-policy-mayor", "If I were mayor, I would build more parks", "Si yo fuera alcalde, construiría más parques", ["fuera", "alcalde", "construiria", "parques"], tip: "Si + imperfect subjunctive, then conditional. Fuera means were, construiría means would build.", cue: "¿Y si fueras alcalde?", cueEnglish: "And if you were mayor?"),
            p("ap-glob-policy-bikes", "If there are more bikes, there's less traffic", "Si hay más bicis, hay menos tráfico", ["bicis", "menos", "trafico"], cue: "¿Cómo mejorar el tráfico?", cueEnglish: "How do we improve traffic?"),
            p("ap-glob-policy-article", "According to the article, the city is growing", "Según el artículo, la ciudad está creciendo", ["segun", "articulo", "creciendo"], tip: "Según means according to. Está creciendo means is growing.", cue: "¿Qué dice la noticia?", cueEnglish: "What does the news say?")
          ],
          [
            b("ap-glob-policy-q1", "¿Qué debería hacer la ciudad?", "What should the city do?", ["invertir"], "Debería invertir en transporte"),
            b("ap-glob-policy-q2", "¿Y si fueras alcalde?", "And if you were mayor?", ["construiria"], "Construiría más parques"),
            b("ap-glob-policy-q3", "¿Qué dice la noticia?", "What does the news say?", ["articulo"], "Según el artículo, la ciudad está creciendo")
          ]),

        t("ap-glob-argue", "Making your argument", "🧠",
          "Sofía asks you to take a side and defend it",
          "En primer lugar, es más barato. Por un lado, es rápido; por otro lado, es caro. Por ejemplo, el autobús pasa cada diez minutos. En conclusión, creo que vale la pena.",
          [
            p("ap-glob-argue-first", "First of all, it's cheaper", "En primer lugar, es más barato", ["primer", "lugar", "barato"], tip: "Connectors organize an argument: en primer lugar, por un lado, en conclusión.", cue: "¿Por qué lo crees?", cueEnglish: "Why do you think so?"),
            p("ap-glob-argue-sides", "On the one hand it's fast, on the other hand it's expensive", "Por un lado, es rápido; por otro lado, es caro", ["rapido", "caro", "otro"], tip: "Por un lado... por otro lado means on the one hand... on the other hand.", cue: "¿Tiene ventajas?", cueEnglish: "Does it have advantages?"),
            p("ap-glob-argue-example", "For example, the bus comes every ten minutes", "Por ejemplo, el autobús pasa cada diez minutos", ["ejemplo", "autobus", "pasa"], tip: "Por ejemplo gives evidence for your claim.", cue: "¿Puedes dar un ejemplo?", cueEnglish: "Can you give an example?"),
            p("ap-glob-argue-conclude", "In conclusion, I think it's worth it", "En conclusión, creo que vale la pena", ["conclusion", "creo", "vale"], cue: "¿Entonces, qué piensas?", cueEnglish: "So what do you think?")
          ],
          [
            b("ap-glob-argue-q1", "¿Por qué lo crees?", "Why do you think so?", ["primer"], "En primer lugar, es más barato"),
            b("ap-glob-argue-q2", "¿Tiene ventajas y desventajas?", "Does it have advantages and disadvantages?", ["lado"], "Por un lado es rápido, por otro lado es caro"),
            b("ap-glob-argue-q3", "¿Entonces, qué piensas?", "So what do you think?", ["conclusion"], "En conclusión, creo que vale la pena")
          ]),

        // MARK: Skills for the Project Presentation, Project Q&A, and cultural comparison

        t("ap-skill-cultural", "Products, practices, perspectives", "🔍",
          "Sofía asks how a custom in one place compares to yours",
          "En México, la gente comparte la comida. En mi familia, es una tradición. Eso refleja lo importante que es la familia. En Estados Unidos, la gente come más rápido.",
          [
            p("ap-skill-cult-mexico", "In Mexico, people share food", "En México, la gente comparte la comida", ["mexico", "gente", "comparte"], tip: "Comparte means shares.", cue: "¿Cómo es la comida en tu casa?", cueEnglish: "What is food like at your home?"),
            p("ap-skill-cult-tradition", "In my family, it's a tradition", "En mi familia, es una tradición", ["familia", "tradicion"], cue: "¿Es una costumbre?", cueEnglish: "Is it a custom?"),
            p("ap-skill-cult-reflects", "That shows how important family is", "Eso refleja lo importante que es la familia", ["refleja", "importante", "familia"], tip: "Lo + adjective + que means how + adjective.", cue: "¿Qué significa eso?", cueEnglish: "What does that mean?"),
            p("ap-skill-cult-faster", "In the US, people eat faster", "En Estados Unidos, la gente come más rápido", ["estados", "unidos", "come", "rapido"], tip: "Más rápido means faster.", cue: "¿Y en tu país?", cueEnglish: "And in your country?")
          ],
          [
            b("ap-skill-cult-q1", "¿Cómo es la comida en tu casa?", "What is food like at your home?", ["tradicion"], "En mi familia, es una tradición"),
            b("ap-skill-cult-q2", "¿Qué significa eso?", "What does that mean?", ["refleja"], "Eso refleja lo importante que es la familia"),
            b("ap-skill-cult-q3", "¿Y en tu país?", "And in your country?", ["rapido"], "En Estados Unidos, la gente come más rápido")
          ]),

        t("ap-skill-qa", "Answering follow-up questions", "🎙️",
          "Sofía asks follow-up questions about your research",
          "Encontré el dato en un artículo. Me sorprendió que la cifra fuera tan alta. Mi fuente es una entrevista. Creo que la cultura cambia con el tiempo.",
          [
            p("ap-skill-qa-source", "I found the fact in an article", "Encontré el dato en un artículo", ["encontre", "dato", "articulo"], tip: "Dato means fact or data.", cue: "¿Dónde lo encontraste?", cueEnglish: "Where did you find it?"),
            p("ap-skill-qa-surprise", "It surprised me that the number was so high", "Me sorprendió que la cifra fuera tan alta", ["sorprendio", "cifra", "fuera", "alta"], tip: "Sorprender que + subjunctive, for a reaction to a fact.", cue: "¿Qué te sorprendió?", cueEnglish: "What surprised you?"),
            p("ap-skill-qa-interview", "My source is an interview", "Mi fuente es una entrevista", ["fuente", "entrevista"], tip: "Fuente means source.", cue: "¿Cuál es tu fuente?", cueEnglish: "What's your source?"),
            p("ap-skill-qa-culture", "I think culture changes over time", "Creo que la cultura cambia con el tiempo", ["creo", "cultura", "tiempo"], cue: "¿Y la cultura?", cueEnglish: "And culture?")
          ],
          [
            b("ap-skill-qa-q1", "¿Dónde encontraste la información?", "Where did you find the information?", ["articulo"], "Encontré el dato en un artículo"),
            b("ap-skill-qa-q2", "¿Qué te sorprendió?", "What surprised you?", ["cifra"], "Me sorprendió que la cifra fuera tan alta"),
            b("ap-skill-qa-q3", "¿Cuál es tu fuente?", "What's your source?", ["entrevista"], "Mi fuente es una entrevista")
          ]),

        t("ap-skill-talk", "A one-minute talk", "🎤",
          "Sofía asks you to present on a topic you researched",
          "Hoy quiero hablarles de un tema importante. En mi opinión, la comida une a las familias. Para terminar, les doy un consejo. Muchas gracias por escuchar.",
          [
            p("ap-skill-talk-open", "Today I want to talk to you about an important topic", "Hoy quiero hablarles de un tema importante", ["hoy", "quiero", "hablarles", "tema"], tip: "Hablarles means to talk to you, plural.", cue: "Presenta tu tema.", cueEnglish: "Present your topic."),
            p("ap-skill-talk-opinion", "In my opinion, food brings families together", "En mi opinión, la comida une a las familias", ["opinion", "comida", "une", "familias"], tip: "Une means brings together, from unir.", cue: "¿Qué opinas?", cueEnglish: "What do you think?"),
            p("ap-skill-talk-advice", "To finish, here's some advice", "Para terminar, les doy un consejo", ["terminar", "consejo"], tip: "Les doy means I give you, plural.", cue: "¿Algo más antes de terminar?", cueEnglish: "Anything else before you finish?"),
            p("ap-skill-talk-thanks", "Thank you very much for listening", "Muchas gracias por escuchar", ["gracias", "escuchar"], cue: "Hablas muy bien.", cueEnglish: "You speak very well.")
          ],
          [
            b("ap-skill-talk-q1", "¿Cuál es tu tema?", "What's your topic?", ["tema"], "Hoy quiero hablarles de un tema importante"),
            b("ap-skill-talk-q2", "¿Qué opinas?", "What do you think?", ["opinion"], "En mi opinión, la comida une a las familias"),
            b("ap-skill-talk-q3", "¿Tienes un consejo final?", "Do you have a final piece of advice?", ["consejo"], "Para terminar, les doy un consejo")
          ])
    ]

    /// Scene and guide stage for a path topic, by its area code (ap-AREA-name).
    static func setting(for id: String) -> (scene: String, stage: CharacterStage) {
        let area = id.split(separator: "-").dropFirst().first.map(String.init) ?? ""
        switch area {
        case "fam": return ("scene_terrace", .ally)
        case "gram": return ("scene_plaza", .ally)
        case "lang": return ("loc_market", .ally)
        case "art": return ("loc_overlook", .ally)
        case "sci": return ("loc_classroom", .ally)
        case "cont": return ("scene_road", .ally)
        case "glob": return ("loc_harbor", .ally)
        default: return ("scene_plaza", .ally)
        }
    }

    // Short builders so each topic reads as its lines.

    private static func p(
        _ id: String,
        _ english: String,
        _ line: String,
        _ mustHear: [String],
        tip: String = "",
        cue: String = "",
        cueEnglish: String = ""
    ) -> PathPhrase {
        PathPhrase(id: id, english: english, line: line, mustHear: mustHear, tip: tip, cue: cue, cueEnglish: cueEnglish)
    }

    private static func b(_ id: String, _ ask: String, _ askEnglish: String, _ accept: [String], _ coach: String) -> PathBeat {
        PathBeat(id: id, ask: ask, askEnglish: askEnglish, accept: accept, coach: coach)
    }

    private static func t(
        _ id: String,
        _ title: String,
        _ emoji: String,
        _ tense: String,
        _ tensePlain: String,
        _ phrases: [PathPhrase],
        _ beats: [PathBeat]
    ) -> PathTopic {
        let area = id.split(separator: "-").dropFirst().first.map(String.init) ?? ""
        let unit: CurriculumUnit
        let stage: CurriculumStage
        switch area {
        case "fam": unit = .families; stage = .community
        // The later grammar topics come after the 301 science topics, so they sit in 301 too and the stages stay in order.
        case "gram": unit = .identities; stage = Self.lateGrammar.contains(id) ? .culture : .community
        case "lang": unit = .identities; stage = .community
        case "art": unit = .beauty; stage = .culture
        case "sci": unit = .science; stage = .culture
        case "cont": unit = .contemporary; stage = .culture
        case "glob": unit = .global; stage = .debate
        case "skill": unit = .global; stage = .debate
        default: unit = .foundation; stage = .community
        }
        return PathTopic(
            id: id,
            title: title,
            emoji: emoji,
            unit: unit,
            stage: stage,
            situation: tense,
            summaryLines: tensePlain,
            sceneAsset: setting(for: id).scene,
            phrases: phrases,
            beats: beats
        )
    }
}

extension SpanishAP {
    static let lateGrammar: Set<String> = [
        "ap-gram-compare", "ap-gram-cond", "ap-gram-perfect", "ap-gram-relative", "ap-gram-subj", "ap-gram-passive"
    ]

    /// English for coached answers that aren't one of the topic's phrase lines, so the learner always sees what to say.
    static let coachEnglish: [String: String] = [
        "es-sv-repair-q1": "I don't understand, or Slower, please",
        "es-sv-repair-q2": "Can you repeat that (to Sofía), or Slower, please",
        "es-sv-repair-q3": "Can you repeat that (to the customer — polite), or Slower, please",
        "es-sv-repair-q4": "What does this mean?",
        "es-sv-repair-q5": "One moment, please, or I don't know how to say it in Spanish",
        "es-sv-repair-q6": "How do you say this in Spanish?",
        "es-sv-repair-q7": "How do you spell it?",
        "es-sv-repair-q8": "I speak a little Spanish",
        "es-feel-q2": "I'm tired, or No, I'm fine",
        "es-feel-q3": "I'm nervous, or No, I'm fine",
        "es-wx-q1": "It's sunny",
        "es-wx-q2": "It's hot",
        "es-wx-q3": "It's raining",
        "es-sv-price-q4": "Three hundred euros?, or It's very expensive",
        "es-sv-clock-q2": "It's five thirty",
        "es-sv-clock-q3": "I get off at six",
        "es-sv-clock-q4": "At eight",
        "es-way-q1": "It's on the right, or It's on the left",
        "es-home-q1": "Yes, this is my house",
        "es-sv-shop-q1": "I'm looking for bread, or I'm just looking, thanks",
        "es-sv-eat-q2": "What do you recommend?, or I'd like the chicken, please",
        "es-sv-eat-q3": "I'm allergic to shellfish, or What's in this dish?",
        "es-sv-eat-q5": "For here, or To go",
        "es-work-q1": "Work, or Study",
        "es-sv-desc-q8": "It's something you use to cook, or It looks like a phone",
        "es-sv-trouble-q3": "I'd like a refund, or It doesn't work",
        "es-sv-trouble-q6": "I lost my wallet, or I need help, please",
        "es-love-q1": "I have a partner, or I don't have a partner",
        "ap-fam-city-q1": "I live in a big city, or I live in a village",
        "ap-fam-child-q1": "We lived in a village, or I used to play in the street",
        "ap-fam-child-q2": "My grandmother cooked every Sunday, or My mother cooked",
        "ap-fam-comm-q1": "I take part in a neighborhood club, or I help at the community kitchen",
        "ap-fam-comm-q2": "Yes, the neighbors organize a party",
        "ap-gram-pofor-q3": "Yes, this gift is for you",
        "ap-gram-pass-q2": "Yes, help is needed at the market",
        "ap-cont-health-q3": "Yes, it's important to exercise",
        "ap-cont-media-q2": "Yes, Spanish series are popular",
        "ap-glob-climate-q2": "Yes, there are more droughts than before",
        "ap-glob-argue-q2": "On the one hand it's fast, on the other hand it's expensive",
        "es-work-q3": "I work at …",
        "ap-fam-city-q2": "I prefer the countryside, or I prefer the city",
        "ap-gram-past-q2": "I lived in the countryside",
        "ap-lang-world-q1": "It's spoken in many countries",
        "ap-lang-world-q2": "Many words come from Arabic",
        "ap-lang-world-q3": "Yes, Spanglish is a mix",
        "ap-lang-customs-q1": "Day of the Dead is celebrated",
        "ap-lang-reg-q3": "You're welcome, thank you for your time",
        "ap-art-visual-q2": "I like bright colors",
        "ap-art-arch-q1": "The church is older than the square",
        "ap-art-arch-q2": "It has iron balconies",
        "ap-art-arch-q3": "I like colonial architecture",
        "ap-art-fash-q3": "I bought the shirt at the market",
        "ap-sci-phone-q2": "I spend a lot of time on social media",
        "ap-sci-every-q2": "The water evaporates",
        "ap-sci-impact-q1": "It creates jobs and also destroys them",
        "ap-gram-subj-q2": "I hope you get lucky",
        "ap-cont-health-q1": "I eat more vegetables",
        "ap-glob-global-q1": "They arrive in seconds",
        "ap-glob-policy-q1": "It should invest in transportation",
        "ap-glob-policy-q2": "I would build more parks"
    ]
}
