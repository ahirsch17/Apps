import Foundation

enum SpanishPath {
    static let repsToPass = 3
    static let scenesBeforeFreeTalk = 4

    /// Story foundations first (intros through future plans). Advanced units and grammar follow in SpanishAP.topics.
    static let topics: [PathTopic] = ordered + SpanishAP.topics

    /// The story topics with the street-survival topics woven in where a learner first needs them.
    /// The repair kit comes right after the first introduction, because everything else depends on it.
    private static let ordered: [PathTopic] = {
        let core = Dictionary(uniqueKeysWithValues: coreTopics.map { ($0.id, $0) })
        let survival = Dictionary(uniqueKeysWithValues: SpanishSurvival.topics.map { ($0.id, $0) })
        // Intro → repair (high-value street Spanish) → feelings → weather as one coherent sky chat → rest.
        let order = [
            "es-you", "es-sv-repair", "es-feel", "es-weather", "es-sv-prices", "es-sv-clock", "es-way", "es-sv-way",
            "es-home", "es-sv-shop", "es-sv-eat", "es-work", "es-past", "es-family", "es-pets", "es-school",
            "es-sv-describe", "es-friends", "es-travel", "es-sv-trouble", "es-faith", "es-views", "es-love"
        ]
        return order.compactMap { core[$0] ?? survival[$0] }
    }()

    static func topic(_ id: String) -> PathTopic? {
        topics.first { $0.id == id }
    }

    static let coreTopics: [PathTopic] = [
        PathTopic(
            id: "es-you",
            title: "Introducing yourself",
            emoji: "👋",
            tense: "Sofía asks who you are",
            tensePlain: "Hola. Me llamo… Soy de… Empiezo de nuevo. Mucho gusto.",
            phrases: [
                PathPhrase(id: "es-you-hello", english: "Hello", line: "Hola", mustHear: ["hola"], tip: "The everyday hello. Open with it, then say your name.", cue: "¡Hola!", cueEnglish: "Hello!"),
                PathPhrase(id: "es-you-name", english: "My name is…", line: "Me llamo…", mustHear: ["llamo"], tip: "Me = myself. Llamo = I call. So “me llamo” is “I call myself”, and your name goes after it.", cue: "¿Cómo te llamas?", cueEnglish: "What's your name?"),
                PathPhrase(id: "es-you-from", english: "I'm from…", line: "Soy de…", mustHear: ["soy", "de"], tip: "Soy = I am. De = from. Your hometown goes after it.", cue: "¿De dónde eres?", cueEnglish: "Where are you from?"),
                PathPhrase(id: "es-you-again", english: "I'm starting over", line: "Empiezo de nuevo", mustHear: ["empiezo", "nuevo"], tip: "Your underdog line. It's why you're here.", cue: "¿Qué haces aquí?", cueEnglish: "What are you doing here?"),
                PathPhrase(id: "es-you-age", english: "I'm twenty years old", line: "Tengo veinte años", mustHear: ["tengo", "anos"], tip: "Spanish ages with tener (to have): you “have” years. Swap veinte for your number.", cue: "¿Cuántos años tienes?", cueEnglish: "How old are you?", gloss: "Tengo = I have · veinte = 20 · años = years"),
                PathPhrase(id: "es-you-meet", english: "Nice to meet you", line: "Mucho gusto", mustHear: ["mucho", "gusto"], tip: "Mucho = much. Gusto = pleasure. Say it when someone tells you their name.", cue: "Me llamo Sofía.", cueEnglish: "My name is Sofía.")
            ],
            beats: [
                PathBeat(id: "es-you-q0", ask: "¡Hola!", askEnglish: "Hello!", accept: ["hola"], coach: "Hola",
                         confirmsBack: true, sceneOverlay: "kw_cafe"),
                PathBeat(id: "es-you-q1", ask: "¿Cómo te llamas?", askEnglish: "What's your name?", accept: ["llamo"], coach: "Me llamo…",
                         sceneOverlay: "kw_cafe"),
                PathBeat(id: "es-you-q1b", ask: "Me llamo Sofía.", askEnglish: "My name is Sofía.", accept: ["mucho+gusto"], coach: "Mucho gusto",
                         sceneOverlay: "kw_cafe"),
                PathBeat(id: "es-you-q2", ask: "¿De dónde eres?", askEnglish: "Where are you from?", accept: ["soy", "de"], coach: "Soy de…",
                         sceneOverlay: "kw_cafe"),
                PathBeat(id: "es-you-q3", ask: "¿Qué haces aquí?", askEnglish: "What are you doing here?", accept: ["empiezo", "nuevo"], coach: "Empiezo de nuevo",
                         sceneOverlay: "kw_cafe"),
                PathBeat(id: "es-you-q4", ask: "¿Cuántos años tienes?", askEnglish: "How old are you?", accept: ["tengo", "anos"], coach: "Tengo veinte años",
                         sceneOverlay: "kw_cafe")
            ]
        ),
        PathTopic(
            id: "es-feel",
            title: "How are you",
            emoji: "💬",
            tense: "Sofía asks how you are",
            tensePlain: "Estoy bien. Estoy cansado. Estoy nervioso. ¿Y tú?",
            phrases: [
                PathPhrase(id: "es-feel-ok", english: "I'm well", line: "Estoy bien", mustHear: ["estoy", "bien"], cue: "¿Cómo estás?", cueEnglish: "How are you?"),
                PathPhrase(id: "es-feel-tired", english: "I'm tired", line: "Estoy cansado", mustHear: ["estoy", "cansad"], cue: "¿Estás cansado?", cueEnglish: "Are you tired?"),
                PathPhrase(id: "es-feel-nervous", english: "I'm nervous", line: "Estoy nervioso", mustHear: ["estoy", "nervios"], cue: "¿Estás nervioso?", cueEnglish: "Are you nervous?"),
                PathPhrase(id: "es-feel-you", english: "And you?", line: "¿Y tú?", mustHear: ["tu"], cue: "Estoy bien.", cueEnglish: "She said she's well.")
            ],
            beats: [
                PathBeat(id: "es-feel-q1", ask: "¿Cómo estás?", askEnglish: "How are you?", accept: ["bien", "cansad", "nervios"], coach: "Estoy bien",
                         storyContext: "Empty café.",
                         sceneOverlay: "kw_cafe"),
                PathBeat(id: "es-feel-q2", ask: "¿Estás cansado del viaje?", askEnglish: "Are you tired from the trip?", accept: ["cansad", "bien"], coach: "Estoy cansado, or No, estoy bien",
                         storyContext: "",
                         sceneOverlay: "kw_cafe"),
                PathBeat(id: "es-feel-q3", ask: "Yo estoy un poco nerviosa. ¿Tú?", askEnglish: "I'm a little nervous. You?", accept: ["nervios", "bien"], coach: "Estoy nervioso, or No, estoy bien",
                         storyContext: "Customers at the door.",
                         sceneOverlay: "kw_cafe")
            ]
        ),
        PathTopic(
            id: "es-weather",
            title: "Weather",
            emoji: "🌤",
            tense: "One morning on the terrace — the sky changes while you talk",
            tensePlain: "Hace sol. Hace calor. Está lloviendo. Hace frío.",
            phrases: [
                PathPhrase(id: "es-wx-sun", english: "It's sunny", line: "Hace sol", mustHear: ["hace", "sol"], tip: "Hace + weather noun. The picture of sun is the cue.", cue: "Mira el cielo. ¿Qué tiempo hace?", cueEnglish: "Look at the sky. What's the weather like?"),
                PathPhrase(id: "es-wx-hot", english: "It's hot", line: "Hace calor", mustHear: ["hace", "calor"], tip: "Same morning, sun climbing — it gets warm.", cue: "Con este sol… ¿hace frío o calor?", cueEnglish: "With this sun… is it cold or hot?"),
                PathPhrase(id: "es-wx-rain", english: "It's raining", line: "Está lloviendo", mustHear: ["esta", "lloviendo"], tip: "Está + -ando for what's happening now.", cue: "¿Y ahora? ¿Llueve?", cueEnglish: "And now? Is it raining?"),
                PathPhrase(id: "es-wx-cold", english: "It's cold", line: "Hace frío", mustHear: ["hace", "frio"], tip: "Save frío for a cold day — not right after saying hace calor.", cue: "En invierno, ¿qué tiempo hace?", cueEnglish: "In winter, what's the weather like?")
            ],
            beats: [
                // One morning: sun → heat → rain. Picture first — no essay under the characters.
                PathBeat(id: "es-wx-q1", ask: "Mira el cielo. ¿Qué tiempo hace?", askEnglish: "Look at the sky. What's the weather like?", accept: ["hace+sol", "sol"], coach: "Hace sol",
                         sceneOverlay: "kw_sol"),
                PathBeat(id: "es-wx-q2", ask: "Uy, con este sol… ¿hace frío o calor?", askEnglish: "Whoa, with this sun… is it cold or hot?", accept: ["hace+calor", "calor"], coach: "Hace calor",
                         sceneOverlay: "kw_calor"),
                PathBeat(id: "es-wx-q3", ask: "¡Mira esas nubes! ¿Qué pasa ahora?", askEnglish: "Look at those clouds! What's happening now?", accept: ["lloviendo", "esta+lloviendo"], coach: "Está lloviendo",
                         sceneOverlay: "kw_lluvia")
            ]
        ),
        PathTopic(
            id: "es-way",
            title: "Directions & travel",
            emoji: "🧭",
            tense: "Sofía helps you get somewhere",
            tensePlain: "¿Dónde está la playa? Está a la derecha. Sigue recto. Voy en bus.",
            phrases: [
                PathPhrase(id: "es-way-where", english: "Where is the beach?", line: "¿Dónde está la playa?", mustHear: ["donde", "playa"], tip: "Playa = beach.", cueEnglish: "Ask where the beach is."),
                PathPhrase(id: "es-way-right", english: "It's on the right", line: "Está a la derecha", mustHear: ["derecha"], tip: "Izquierda is left.", cue: "¿Dónde está la playa?", cueEnglish: "Where is the beach?"),
                PathPhrase(id: "es-way-straight", english: "Go straight", line: "Sigue recto", mustHear: ["sigue", "recto"], cue: "¿Cómo llego?", cueEnglish: "How do I get there?"),
                PathPhrase(id: "es-way-bus", english: "I'm going by bus", line: "Voy en bus", mustHear: ["voy", "bus"], tip: "Or: Voy en coche.", cue: "¿Cómo vas?", cueEnglish: "How are you going?")
            ],
            beats: [
                PathBeat(id: "es-way-q1", ask: "¿Dónde está la playa?", askEnglish: "Where is the beach?", accept: ["derecha", "recto", "izquierda"], coach: "Está a la derecha, or Está a la izquierda",
                         sceneOverlay: "kw_playa"),
                PathBeat(id: "es-way-q2", ask: "¿Cómo llego?", askEnglish: "How do I get there?", accept: ["sigue", "recto"], coach: "Sigue recto",
                         sceneOverlay: "kw_derecha"),
                PathBeat(id: "es-way-q3", ask: "¿Cómo vas?", askEnglish: "How are you going?", accept: ["voy+bus", "bus"], coach: "Voy en bus",
                         sceneOverlay: "kw_bus")
            ]
        ),
        PathTopic(
            id: "es-home",
            title: "Home & shelter",
            emoji: "🏠",
            unit: .foundation,
            stage: .dailyLife,
            tense: "You settle into a place of your own",
            tensePlain: "Esta es mi casa. Necesito un hogar. La puerta está abierta. Me siento en paz.",
            phrases: [
                PathPhrase(id: "es-home-casa", english: "This is my house", line: "Esta es mi casa", mustHear: ["esta", "casa"], cue: "¿Es tu casa?", cueEnglish: "Is this your house?"),
                PathPhrase(id: "es-home-need", english: "I need a home", line: "Necesito un hogar", mustHear: ["necesito", "hogar"], cue: "¿Qué necesitas?", cueEnglish: "What do you need?"),
                PathPhrase(id: "es-home-door", english: "The door is open", line: "La puerta está abierta", mustHear: ["puerta", "abierta"], cue: "¿Está abierta la puerta?", cueEnglish: "Is the door open?"),
                PathPhrase(id: "es-home-peace", english: "I feel at peace", line: "Me siento en paz", mustHear: ["siento", "paz"], cue: "¿Cómo te sientes aquí?", cueEnglish: "How do you feel here?")
            ],
            beats: [
                PathBeat(id: "es-home-q1", ask: "¿Es tu casa?", askEnglish: "Is this your house?", accept: ["casa"], coach: "Sí, esta es mi casa"),
                PathBeat(id: "es-home-q2", ask: "¿Qué necesitas?", askEnglish: "What do you need?", accept: ["necesito", "hogar"], coach: "Necesito un hogar"),
                PathBeat(id: "es-home-q3", ask: "¿Cómo te sientes aquí?", askEnglish: "How do you feel here?", accept: ["paz", "siento"], coach: "Me siento en paz")
            ]
        ),
        PathTopic(
            id: "es-work",
            title: "Work and study",
            emoji: "💼",
            unit: .foundation,
            stage: .dailyLife,
            tense: "Sofía asks what you’re building",
            tensePlain: "Trabajo. Estudio. Trabajo y estudio. ¿Qué haces?",
            phrases: [
                PathPhrase(id: "es-work-work", english: "I work", line: "Trabajo", mustHear: ["trabajo"], cue: "¿Qué haces?", cueEnglish: "What do you do?"),
                PathPhrase(id: "es-work-study", english: "I study", line: "Estudio", mustHear: ["estudio"], cue: "¿Estudias?", cueEnglish: "Do you study?"),
                PathPhrase(id: "es-work-both", english: "I work and I study", line: "Trabajo y estudio", mustHear: ["trabajo", "estudio"], cue: "¿Estudias o trabajas?", cueEnglish: "Do you study or work?"),
                PathPhrase(id: "es-work-what", english: "What do you do?", line: "¿Qué haces?", mustHear: ["haces"], cueEnglish: "Ask what they do.")
            ],
            beats: [
                PathBeat(id: "es-work-q1", ask: "¿Qué haces?", askEnglish: "What do you do?", accept: ["trabajo", "estudio"], coach: "Trabajo, or Estudio"),
                PathBeat(id: "es-work-q2", ask: "¿Estudias o trabajas?", askEnglish: "Do you study or work?", accept: ["trabajo", "estudio"], coach: "Trabajo y estudio"),
                PathBeat(id: "es-work-q3", ask: "¿Dónde trabajas?", askEnglish: "Where do you work?", accept: ["trabajo"], coach: "Trabajo en…")
            ]
        ),
        PathTopic(
            id: "es-past",
            title: "Yesterday",
            emoji: "📖",
            unit: .foundation,
            stage: .dailyLife,
            tense: "You tell Sofía how you got here",
            tensePlain: "Ayer fui al trabajo. Estaba cansado. Hizo sol. Fue un buen día.",
            phrases: [
                PathPhrase(id: "es-past-went", english: "Yesterday I went to work", line: "Ayer fui al trabajo", mustHear: ["ayer", "fui"], cue: "¿Qué hiciste ayer?", cueEnglish: "What did you do yesterday?"),
                PathPhrase(id: "es-past-was", english: "I was tired", line: "Estaba cansado", mustHear: ["estaba", "cansad"], cue: "¿Cómo estabas?", cueEnglish: "How were you?"),
                PathPhrase(id: "es-past-sun", english: "It was sunny", line: "Hizo sol", mustHear: ["hizo", "sol"], cue: "¿Qué tiempo hizo?", cueEnglish: "What was the weather?"),
                PathPhrase(id: "es-past-good", english: "It was a good day", line: "Fue un buen día", mustHear: ["fue"], cue: "¿Qué tal el día?", cueEnglish: "How was the day?")
            ],
            beats: [
                PathBeat(id: "es-past-q1", ask: "¿Qué hiciste ayer?", askEnglish: "What did you do yesterday?", accept: ["fui"], coach: "Ayer fui al trabajo"),
                PathBeat(id: "es-past-q2", ask: "¿Cómo estabas?", askEnglish: "How were you?", accept: ["estaba"], coach: "Estaba cansado"),
                PathBeat(id: "es-past-q3", ask: "¿Qué tiempo hizo?", askEnglish: "What was the weather?", accept: ["hizo"], coach: "Hizo sol")
            ]
        ),
        PathTopic(
            id: "es-family",
            title: "Family",
            emoji: "🏡",
            unit: .families,
            stage: .dailyLife,
            tense: "Sofía asks about the people you left behind",
            tensePlain: "Tengo dos hermanos. Mis padres viven lejos. Me llevo bien con mi madre. Extraño a mi familia.",
            phrases: [
                PathPhrase(id: "es-family-siblings", english: "I have two brothers", line: "Tengo dos hermanos", mustHear: ["hermano"], cue: "¿Tienes hermanos?", cueEnglish: "Do you have siblings?"),
                PathPhrase(id: "es-family-parents", english: "My parents live far away", line: "Mis padres viven lejos", mustHear: ["padres", "viven"], cue: "¿Dónde viven tus padres?", cueEnglish: "Where do your parents live?"),
                PathPhrase(id: "es-family-mom", english: "I'm close with my mom", line: "Me llevo bien con mi madre", mustHear: ["llevo", "madre"], cue: "¿Cómo es tu familia?", cueEnglish: "What's your family like?"),
                PathPhrase(id: "es-family-miss", english: "I miss my family", line: "Extraño a mi familia", mustHear: ["extrano", "familia"], cue: "¿Hablas mucho con ellos?", cueEnglish: "Do you talk to them often?")
            ],
            beats: [
                PathBeat(id: "es-family-q1", ask: "¿Tienes hermanos?", askEnglish: "Do you have siblings?", accept: ["hermano"], coach: "Tengo dos hermanos"),
                PathBeat(id: "es-family-q2", ask: "¿Dónde viven tus padres?", askEnglish: "Where do your parents live?", accept: ["viven"], coach: "Mis padres viven lejos"),
                PathBeat(id: "es-family-q3", ask: "¿Cómo es tu familia?", askEnglish: "What's your family like?", accept: ["madre"], coach: "Me llevo bien con mi madre")
            ]
        ),
        PathTopic(
            id: "es-pets",
            title: "Pets",
            emoji: "🐶",
            unit: .families,
            stage: .dailyLife,
            tense: "Sofía asks if you have any animals",
            tensePlain: "Tengo un perro. Se llama Max. Lo paseo cada mañana. Quiero un gato algún día.",
            phrases: [
                PathPhrase(id: "es-pets-dog", english: "I have a dog", line: "Tengo un perro", mustHear: ["perro"], cue: "¿Tienes mascotas?", cueEnglish: "Do you have any pets?"),
                PathPhrase(id: "es-pets-name", english: "His name is Max", line: "Se llama Max", mustHear: ["llama"], cue: "¿Cómo se llama tu perro?", cueEnglish: "What's your dog's name?"),
                PathPhrase(id: "es-pets-walk", english: "I walk him every morning", line: "Lo paseo cada mañana", mustHear: ["paseo", "manana"], cue: "¿Cuándo paseas al perro?", cueEnglish: "When do you walk the dog?"),
                PathPhrase(id: "es-pets-cat", english: "I want a cat someday", line: "Quiero un gato algún día", mustHear: ["quiero", "gato"], cue: "¿Te gustan los gatos?", cueEnglish: "Do you like cats?")
            ],
            beats: [
                PathBeat(id: "es-pets-q1", ask: "¿Tienes mascotas?", askEnglish: "Do you have any pets?", accept: ["perro"], coach: "Tengo un perro"),
                PathBeat(id: "es-pets-q2", ask: "¿Cómo se llama tu perro?", askEnglish: "What's your dog's name?", accept: ["llama"], coach: "Se llama Max"),
                PathBeat(id: "es-pets-q3", ask: "¿Cuándo paseas al perro?", askEnglish: "When do you walk the dog?", accept: ["paseo"], coach: "Lo paseo cada mañana")
            ]
        ),
        PathTopic(
            id: "es-school",
            title: "School and work",
            emoji: "🎓",
            unit: .contemporary,
            stage: .dailyLife,
            tense: "Sofía asks what you study and what you do all day",
            tensePlain: "Soy estudiante. Estudio inglés. Trabajo en un restaurante. Es difícil, pero me gusta.",
            phrases: [
                PathPhrase(id: "es-school-student", english: "I'm a student", line: "Soy estudiante", mustHear: ["soy", "estudiante"], cue: "¿Qué haces aquí todo el día?", cueEnglish: "What do you do here all day?"),
                PathPhrase(id: "es-school-english", english: "I study English", line: "Estudio inglés", mustHear: ["estudio", "ingles"], cue: "¿Qué estudias?", cueEnglish: "What do you study?"),
                PathPhrase(id: "es-school-work", english: "I work at a restaurant", line: "Trabajo en un restaurante", mustHear: ["trabajo", "restaurante"], cue: "¿Dónde trabajas?", cueEnglish: "Where do you work?"),
                PathPhrase(id: "es-school-hard", english: "It's hard, but I like it", line: "Es difícil, pero me gusta", mustHear: ["dificil", "gusta"], cue: "¿Es difícil?", cueEnglish: "Is it hard?")
            ],
            beats: [
                PathBeat(id: "es-school-q1", ask: "¿Qué estudias?", askEnglish: "What do you study?", accept: ["ingles"], coach: "Estudio inglés"),
                PathBeat(id: "es-school-q2", ask: "¿Dónde trabajas?", askEnglish: "Where do you work?", accept: ["restaurante"], coach: "Trabajo en un restaurante"),
                PathBeat(id: "es-school-q3", ask: "¿Es difícil?", askEnglish: "Is it hard?", accept: ["dificil"], coach: "Es difícil, pero me gusta")
            ]
        ),
        PathTopic(
            id: "es-friends",
            title: "Friends and weekends",
            emoji: "🎉",
            unit: .families,
            stage: .dailyLife,
            tense: "Sofía invites you out",
            tensePlain: "Tengo buenos amigos aquí. Me gusta leer. Juego al fútbol los fines de semana. Salimos esta noche.",
            phrases: [
                PathPhrase(id: "es-friends-have", english: "I have good friends here", line: "Tengo buenos amigos aquí", mustHear: ["amigos"], cue: "¿Tienes amigos aquí?", cueEnglish: "Do you have friends here?"),
                PathPhrase(id: "es-friends-read", english: "I like to read", line: "Me gusta leer", mustHear: ["gusta", "leer"], cue: "¿Qué te gusta hacer?", cueEnglish: "What do you like to do?"),
                PathPhrase(id: "es-friends-soccer", english: "I play soccer on weekends", line: "Juego al fútbol los fines de semana", mustHear: ["juego", "futbol"], cue: "¿Haces algún deporte?", cueEnglish: "Do you play any sport?"),
                PathPhrase(id: "es-friends-out", english: "Let's go out tonight", line: "Salimos esta noche", mustHear: ["salimos", "noche"], cue: "¿Quieres salir esta noche?", cueEnglish: "Do you want to go out tonight?")
            ],
            beats: [
                PathBeat(id: "es-friends-q1", ask: "¿Tienes amigos aquí?", askEnglish: "Do you have friends here?", accept: ["amigos"], coach: "Tengo buenos amigos aquí"),
                PathBeat(id: "es-friends-q2", ask: "¿Qué te gusta hacer?", askEnglish: "What do you like to do?", accept: ["gusta"], coach: "Me gusta leer"),
                PathBeat(id: "es-friends-q3", ask: "¿Quieres salir esta noche?", askEnglish: "Do you want to go out tonight?", accept: ["salimos"], coach: "Salimos esta noche")
            ]
        ),
        PathTopic(
            id: "es-travel",
            title: "Travel and plans",
            emoji: "✈️",
            unit: .contemporary,
            stage: .dailyLife,
            tense: "Sofía asks where you've been and where you're headed",
            tensePlain: "Fui a Madrid el año pasado. Voy a viajar el próximo verano. Mañana voy a estudiar. Me gustaría ir a México.",
            phrases: [
                PathPhrase(id: "es-travel-went", english: "I went to Madrid last year", line: "Fui a Madrid el año pasado", mustHear: ["fui", "madrid"], cue: "¿Has viajado?", cueEnglish: "Have you traveled?"),
                PathPhrase(id: "es-travel-next", english: "I'm going to travel next summer", line: "Voy a viajar el próximo verano", mustHear: ["voy", "viajar"], cue: "¿Qué vas a hacer este verano?", cueEnglish: "What are you going to do this summer?"),
                PathPhrase(id: "es-travel-tomorrow", english: "Tomorrow I'm going to study", line: "Mañana voy a estudiar", mustHear: ["manana", "voy"], cue: "¿Qué vas a hacer mañana?", cueEnglish: "What are you going to do tomorrow?"),
                PathPhrase(id: "es-travel-would", english: "I would like to go to Mexico", line: "Me gustaría ir a México", mustHear: ["gustaria", "mexico"], cue: "¿Adónde te gustaría ir?", cueEnglish: "Where would you like to go?")
            ],
            beats: [
                PathBeat(id: "es-travel-q1", ask: "¿Has viajado?", askEnglish: "Have you traveled?", accept: ["fui"], coach: "Fui a Madrid el año pasado"),
                PathBeat(id: "es-travel-q2", ask: "¿Qué vas a hacer este verano?", askEnglish: "What are you going to do this summer?", accept: ["viajar"], coach: "Voy a viajar el próximo verano"),
                PathBeat(id: "es-travel-q3", ask: "¿Qué vas a hacer mañana?", askEnglish: "What are you going to do tomorrow?", accept: ["manana+voy"], coach: "Mañana voy a estudiar")
            ]
        ),
        PathTopic(
            id: "es-faith",
            title: "Where you're from",
            emoji: "🕊️",
            unit: .identities,
            stage: .community,
            tense: "Sofía asks about your roots and what you grew up with",
            tensePlain: "Crecí en un pueblo pequeño. Mi familia tiene muchas tradiciones. Voy a las fiestas del pueblo. Creo en ayudar a los demás.",
            phrases: [
                PathPhrase(id: "es-faith-grew", english: "I grew up in a small town", line: "Crecí en un pueblo pequeño", mustHear: ["creci", "pueblo"], cue: "¿Dónde creciste?", cueEnglish: "Where did you grow up?"),
                PathPhrase(id: "es-faith-family", english: "My family has many traditions", line: "Mi familia tiene muchas tradiciones", mustHear: ["familia", "tradiciones"], cue: "¿Cómo es tu familia?", cueEnglish: "What is your family like?"),
                PathPhrase(id: "es-faith-church", english: "I go to the town festivals", line: "Voy a las fiestas del pueblo", mustHear: ["fiestas"], cue: "¿Qué hacías en tu pueblo?", cueEnglish: "What did you do in your town?"),
                PathPhrase(id: "es-faith-belief", english: "I believe in helping others", line: "Creo en ayudar a los demás", mustHear: ["creo", "ayudar"], cue: "¿Y en qué crees tú?", cueEnglish: "And what do you believe in?")
            ],
            beats: [
                PathBeat(id: "es-faith-q1", ask: "¿Dónde creciste?", askEnglish: "Where did you grow up?", accept: ["pueblo"], coach: "Crecí en un pueblo pequeño"),
                PathBeat(id: "es-faith-q2", ask: "¿Cómo es tu familia?", askEnglish: "What is your family like?", accept: ["tradiciones"], coach: "Mi familia tiene muchas tradiciones"),
                PathBeat(id: "es-faith-q3", ask: "¿Y en qué crees tú?", askEnglish: "And what do you believe in?", accept: ["ayudar"], coach: "Creo en ayudar a los demás")
            ]
        ),
        PathTopic(
            id: "es-views",
            title: "What matters",
            emoji: "🌅",
            unit: .identities,
            stage: .community,
            tense: "Sofía asks what you hope for and what you've learned",
            tensePlain: "Creo que la vida es corta. Lo importante para mí es mi familia. Espero que sea un buen año. Aprendo de mis errores.",
            phrases: [
                PathPhrase(id: "es-views-life", english: "I think life is short", line: "Creo que la vida es corta", mustHear: ["creo", "vida"], cue: "¿Qué piensas de la vida?", cueEnglish: "What do you think about life?"),
                PathPhrase(id: "es-views-matter", english: "What matters most to me is family", line: "Lo importante para mí es mi familia", mustHear: ["importante", "familia"], cue: "¿Qué es lo más importante para ti?", cueEnglish: "What matters most to you?"),
                PathPhrase(id: "es-views-hope", english: "I hope it's a good year", line: "Espero que sea un buen año", mustHear: ["espero", "buen"], cue: "¿Qué esperas de este año?", cueEnglish: "What do you hope for this year?"),
                PathPhrase(id: "es-views-learn", english: "I learn from my mistakes", line: "Aprendo de mis errores", mustHear: ["aprendo", "errores"], cue: "¿Y cuando te equivocas?", cueEnglish: "And when you make mistakes?")
            ],
            beats: [
                PathBeat(id: "es-views-q1", ask: "¿Qué piensas de la vida?", askEnglish: "What do you think about life?", accept: ["creo"], coach: "Creo que la vida es corta"),
                PathBeat(id: "es-views-q2", ask: "¿Qué es lo más importante para ti?", askEnglish: "What matters most to you?", accept: ["importante"], coach: "Lo importante para mí es mi familia"),
                PathBeat(id: "es-views-q3", ask: "¿Y cuando te equivocas?", askEnglish: "And when you make mistakes?", accept: ["aprendo"], coach: "Aprendo de mis errores")
            ]
        ),
        PathTopic(
            id: "es-love",
            title: "Future plans",
            emoji: "🌅",
            unit: .families,
            stage: .community,
            tense: "Sofía asks about your plans for the future",
            tensePlain: "Tengo muchos planes. Me gusta vivir aquí. Quiero aprender más español. ¿Quieres cenar con nosotros?",
            phrases: [
                PathPhrase(id: "es-love-partner", english: "I have a lot of plans", line: "Tengo muchos planes", mustHear: ["planes"], cue: "¿Tienes planes para el futuro?", cueEnglish: "Do you have plans for the future?"),
                PathPhrase(id: "es-love-like", english: "I like living here", line: "Me gusta vivir aquí", mustHear: ["gusta", "vivir"], cue: "¿Te gusta esta ciudad?", cueEnglish: "Do you like this town?"),
                PathPhrase(id: "es-love-kids", english: "I want to learn more Spanish", line: "Quiero aprender más español", mustHear: ["quiero", "aprender"], cue: "¿Qué quieres hacer el año que viene?", cueEnglish: "What do you want to do next year?"),
                PathPhrase(id: "es-love-dinner", english: "Would you like to have dinner with us?", line: "¿Quieres cenar con nosotros?", mustHear: ["cenar"], cue: "¿Qué le dirías a un amigo?", cueEnglish: "What would you say to a friend?")
            ],
            beats: [
                PathBeat(id: "es-love-q1", ask: "¿Tienes planes para el futuro?", askEnglish: "Do you have plans for the future?", accept: ["planes"], coach: "Tengo muchos planes"),
                PathBeat(id: "es-love-q2", ask: "¿Te gusta esta ciudad?", askEnglish: "Do you like this town?", accept: ["vivir"], coach: "Me gusta vivir aquí"),
                PathBeat(id: "es-love-q3", ask: "¿Qué quieres hacer el año que viene?", askEnglish: "What do you want to do next year?", accept: ["aprender"], coach: "Quiero aprender más español")
            ]
        )
    ]

    // MARK: - Spanish Rules & Tense Bank

    private static let speakerAdjectives: [String: String] = [
        "cansado": "cansada", "nervioso": "nerviosa", "contento": "contenta", "listo": "lista",
        "ocupado": "ocupada", "preocupado": "preocupada", "aburrido": "aburrida", "emocionado": "emocionada",
        "enfermo": "enferma", "perdido": "perdida"
    ]

    private static let speakerPattern: NSRegularExpression = {
        // First person (what you say) and second person (what Sofía asks you): estás cansado → estás cansada.
        let verbs = "estoy|estaba|estuve|soy|era|fui|siento|est[aá]s|estabas"
        let adverbs = "muy|tan|bastante|un poco"
        let adjectives = speakerAdjectives.keys.joined(separator: "|")
        let pattern = "\\b(?:\(verbs))\\s+(?:(?:\(adverbs))\\s+)?(\(adjectives))\\b"
        return try! NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }()

    private static let preterite = "preterite (a finished past action)"
    private static let imperfect = "imperfect (an ongoing or repeated past)"
    private static let present = "present"
    private static let future = "future"

    static let rules = LanguageRules(
        // "por" / "favor" often drop from Apple STT on short polite tags — don't fail a good line for that.
        optionalWords: ["el", "la", "los", "las", "un", "una", "unos", "unas", "y", "e", "o", "a", "en", "al", "del", "con", "por", "favor", "de"],
        polarityWords: ["no"],
        articleGroups: [["el", "la"], ["los", "las"], ["un", "una"], ["unos", "unas"]],
        speakerAdjectives: speakerAdjectives,
        notGender: [
            "llamo", "llama", "llamas", "tengo", "tiene", "tienes", "estoy", "estas", "esta",
            "soy", "eres", "es", "gusto", "gusta", "gustan", "hago", "hace", "haces",
            "trabajo", "trabaja", "trabajas", "estudio", "estudia", "estudias",
            "sigo", "sigue", "vengo", "viene", "fue", "fui", "estaba", "estabas", "hizo"
        ],
        feminineTokens: ["la", "las", "una", "unas"],
        masculineTokens: ["el", "los", "un", "unos"],
        polite: .init(
            hello: ["hola", "buenos dias", "buenas tardes", "buenas noches", "buenas"],
            please: ["por favor", "perdon", "disculpa", "disculpe"],
            thanks: ["gracias"],
            goodbye: ["adios", "hasta luego", "hasta manana", "hasta pronto", "chao", "nos vemos"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "Ayer yo ___ al mercado.", cue: "Yesterday", options: ["fui", "voy", "iré", "fue"], answer: "fui", tense: preterite),
            TenseItem(id: 2, sentence: "Todos los días yo ___ al mercado.", cue: "Every day", options: ["fui", "voy", "iré", "fue"], answer: "voy", tense: present),
            TenseItem(id: 3, sentence: "Cuando era niño, yo ___ en la playa.", cue: "When I was a kid", options: ["vivía", "viviré", "vivo", "vivirá"], answer: "vivía", tense: imperfect),
            TenseItem(id: 4, sentence: "Mañana ___ a la fiesta.", cue: "Tomorrow", options: ["iré", "fui", "fue", "fueron"], answer: "iré", tense: future),
            TenseItem(id: 5, sentence: "La semana pasada nosotros ___ una película.", cue: "Last week", options: ["vimos", "veremos", "vemos", "verán"], answer: "vimos", tense: preterite),
            TenseItem(id: 6, sentence: "Siempre que llovía, nosotros ___ en casa.", cue: "Whenever it rained", options: ["nos quedamos", "nos quedábamos", "nos quedaremos", "nos quedaron"], answer: "nos quedábamos", tense: imperfect),
            TenseItem(id: 7, sentence: "En 2030 ___ en otro país.", cue: "In 2030", options: ["viviré", "viví", "vivía", "viviste"], answer: "viviré", tense: future),
            TenseItem(id: 8, sentence: "¿Qué ___ anoche?", cue: "Last night", options: ["hiciste", "haces", "harás", "harías"], answer: "hiciste", tense: preterite),
            TenseItem(id: 9, sentence: "Mientras yo ___, mi hermana escribía.", cue: "While my sister was writing", options: ["cocinaba", "cocinaré", "cocino", "cocinará"], answer: "cocinaba", tense: imperfect),
            TenseItem(id: 10, sentence: "Ayer ___ dos horas en el tren.", cue: "Yesterday, two hours", options: ["estuve", "estaba", "estaré", "estoy"], answer: "estuve", tense: preterite),
            TenseItem(id: 11, sentence: "De niña, ___ muchos libros.", cue: "As a child", options: ["leía", "leeré", "leo", "leerá"], answer: "leía", tense: imperfect),
            TenseItem(id: 12, sentence: "Ahora mismo ___ la cena.", cue: "Right now", options: ["cocino", "cociné", "cocinaste", "cocinaba"], answer: "cocino", tense: present),
            TenseItem(id: 13, sentence: "Esta mañana ___ café con mi amigo.", cue: "This morning, already done", options: ["tomé", "tomaría", "tomaré", "tomo"], answer: "tomé", tense: preterite),
            TenseItem(id: 14, sentence: "Ayer ___ a mi abuela.", cue: "Yesterday", options: ["llamé", "llamaría", "llamaré", "llamo"], answer: "llamé", tense: preterite),
            TenseItem(id: 15, sentence: "Antes, ___ en una oficina.", cue: "Back then", options: ["trabajaba", "trabajaré", "trabajo", "trabajará"], answer: "trabajaba", tense: imperfect),
            TenseItem(id: 16, sentence: "El año pasado, todas las noches ___ la tele.", cue: "Every night, last year", options: ["veía", "veré", "veo", "vería"], answer: "veía", tense: imperfect),
            TenseItem(id: 17, sentence: "Anoche ellos ___ la mesa a las ocho.", cue: "Last night, one event", options: ["ponen", "pusieron", "pondrán", "pondrían"], answer: "pusieron", tense: preterite),
            TenseItem(id: 18, sentence: "El fin de semana pasado ___ a la playa.", cue: "Last weekend", options: ["fuimos", "iríamos", "iremos", "vamos"], answer: "fuimos", tense: preterite),
            TenseItem(id: 19, sentence: "¿Cuántos años ___ cuando te mudaste?", cue: "How old were you", options: ["tenías", "tuviste", "tendrás", "tienes"], answer: "tenías", tense: imperfect),
            TenseItem(id: 20, sentence: "Hace dos años ___ a Colombia.", cue: "Two years ago", options: ["viajé", "viajaría", "viajaré", "viajo"], answer: "viajé", tense: preterite),
            TenseItem(id: 21, sentence: "Dentro de un rato ___ tu llamada.", cue: "In a little while", options: ["recibiré", "recibí", "recibía", "recibiste"], answer: "recibiré", tense: future),
            TenseItem(id: 22, sentence: "Cuando eras joven, ¿qué ___?", cue: "When you were young", options: ["quisiste", "querías", "querrás", "quieres"], answer: "querías", tense: imperfect),
            TenseItem(id: 23, sentence: "Ahora siempre ___ café por la mañana.", cue: "Now, every morning", options: ["bebí", "bebía", "beberé", "bebo"], answer: "bebo", tense: present),
            TenseItem(id: 24, sentence: "Ayer ___ el examen.", cue: "Yesterday", options: ["tuve", "tendría", "tendré", "tengo"], answer: "tuve", tense: preterite)
        ],
        sttFold: { s in
            var t = s
            if t.hasPrefix("ll") { t = "y" + t.dropFirst(2) }
            else if t.hasPrefix("j") { t = "y" + t.dropFirst(1) }
            if t.hasPrefix("h") { t.removeFirst() }
            return t.replacingOccurrences(of: "v", with: "b").replacingOccurrences(of: "z", with: "s")
        },
        isGenderSwap: { a, b in
            let pairs = [("o", "a"), ("os", "as"), ("a", "o"), ("as", "os")]
            for (left, right) in pairs {
                guard a.hasSuffix(left), b.hasSuffix(right) else { continue }
                let stemA = String(a.dropLast(left.count))
                let stemB = String(b.dropLast(right.count))
                if stemA == stemB, stemA.count >= 3 { return true }
            }
            let apocope: Set<String> = ["buen", "mal", "primer", "tercer", "algun", "ningun"]
            if apocope.contains(a), b == a + "a" || b == a + "o" { return true }
            if apocope.contains(b), a == b + "a" || a == b + "o" { return true }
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
            let blob = SpeechGrade.normalize(turns.map(\.heard).joined(separator: " "), language: .spanish)
            if blob.contains("soy bien") || blob.contains("soy mal") || blob.contains("soy cansad") || blob.contains("soy nervios") {
                notes.append(DialogueNote(issue: "line", heard: "soy…", say: "Estoy bien", why: "Say estoy bien."))
            }
            if blob.contains("estoy de") {
                notes.append(DialogueNote(issue: "line", heard: "estoy de", say: "Soy de…", why: "Say soy de."))
            }
            if blob.contains("yo gusto") {
                notes.append(DialogueNote(issue: "line", heard: "yo gusto", say: "Me gusta el perro", why: "Say me gusta…"))
            }
            return notes
        },
        speakerRewrite: { text, feminine in
            LanguageRules.spanishSpeakerRewrite(text, feminine: feminine, adjectives: speakerAdjectives, pattern: speakerPattern)
        }
    )
}

extension LanguageRules {
    /// Applies Spanish speaker gender agreement when feminine is enabled.
    static func spanishSpeakerRewrite(_ text: String, feminine: Bool, adjectives: [String: String], pattern: NSRegularExpression) -> String {
        guard feminine else { return text }
        let ns = text as NSString
        var result = text
        for match in pattern.matches(in: text, range: NSRange(location: 0, length: ns.length)).reversed() {
            let range = match.range(at: 1)
            let word = ns.substring(with: range)
            guard var fem = adjectives[word.lowercased()] else { continue }
            if word.first?.isUppercase == true { fem = fem.prefix(1).uppercased() + fem.dropFirst() }
            result = (result as NSString).replacingCharacters(in: range, with: fem)
        }
        return result
    }
}

