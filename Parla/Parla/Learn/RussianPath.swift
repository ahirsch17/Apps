import Foundation

/// Russian curriculum: 22 scenes across 5 college stages (101–401) and all 7 AP thematic units.
/// Guide: Katya (Катя). Preserves "й" vs "е/ё" in normalization and adapts speaker gender agreement.
enum RussianPath {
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
        // Cold-start Russian: three short lines only. Age / “nice to meet you” wait until the next chapter.
        t("ru-you", "Introducing yourself", "👋", unit: .foundation, stage: .survive, scene: "scene_cafe",
          situation: "Katya greets you at the tea shop. Just hello, your name, and where you're from",
          tensePlain: "Здравствуйте. Меня зовут… Я из другой страны.",
          phrases: [
            p("ru-you-hello", "Hello", "Здравствуйте", ["здравствуйте"],
              tip: "Zdrav-stvuy-te — formal hello. One long word; stress the v. Say it back when she greets you.",
              cue: "Здравствуйте!", cueEnglish: "Hello!"),
            p("ru-you-name", "My name is…", "Меня зовут…", ["меня", "зовут"],
              tip: "Меня = me (object). зовут = they call. Literally: me they call… + your name.",
              cue: "Как вас зовут?", cueEnglish: "What is your name?",
              nudge: "Literally: they call me…", example: "Меня зовут Алекс"),
            p("ru-you-from", "I'm from another country", "Я из другой страны", ["другой", "страны"],
              tip: "Я = I. из = from. другой страны = another country (genitive after из).",
              cue: "Откуда вы?", cueEnglish: "Where are you from?",
              nudge: "Из takes the genitive: из другой страны.")
          ],
          beats: [
            PathBeat(id: "ru-you-q0", ask: "Здравствуйте!", askEnglish: "Hello!", accept: ["здравствуйте"], coach: "Здравствуйте",
                     storyContext: "", confirmsBack: true, sceneOverlay: "kw_cafe"),
            b("ru-you-q1", "Как вас зовут?", "What's your name?", ["меня+зовут", "зовут"], "Меня зовут…",
              nudge: "Меня зовут + your name.",
              rephrase: "Меня зовут [name].",
              example: "Меня зовут Сэм"),
            b("ru-you-q2", "Откуда вы приехали?", "Where did you come from?", ["другой+страны", "страны"], "Я из другой страны",
              nudge: "Я из другой страны.",
              rephrase: "Я из другой страны.")
          ]),

        t("ru-feel", "How are you", "💬", unit: .foundation, stage: .survive, scene: "scene_terrace",
          situation: "Second morning — how you feel, then age if she asks",
          tensePlain: "Всё хорошо. Я устал. Я немного волнуюсь. Мне двадцать лет.",
          phrases: [
            p("ru-feel-ok", "I am doing well", "У меня всё хорошо", ["всё", "хорошо"],
              cue: "Как ваши дела?", cueEnglish: "How are you?",
              nudge: "Literally: all is well."),
            p("ru-feel-tired", "I'm tired", "Я сегодня устал", ["устал"],
              cue: "Вы устали?", cueEnglish: "Are you tired?",
              nudge: "устал (m) / устала (f)."),
            p("ru-feel-nerv", "I'm a little nervous", "Я немного волнуюсь", ["немного", "волнуюсь"],
              cue: "Вы волнуетесь?", cueEnglish: "Are you nervous?",
              nudge: "волнуюсь = I'm nervous/worried."),
            p("ru-feel-you", "And how about you?", "А как у вас дела?", ["у", "вас"],
              cue: "У меня всё хорошо.", cueEnglish: "She said she's fine.",
              nudge: "Ask back warmly with А как у вас…"),
            p("ru-feel-age", "I'm twenty years old", "Мне двадцать лет", ["двадцать", "лет"],
              tip: "Мне = to me (not “I am”). Number + лет/года/год. Swap двадцать for your age.",
              cue: "Сколько вам лет?", cueEnglish: "How old are you?",
              nudge: "Use Мне + age + лет/года.",
              gloss: "Мне = to me · двадцать = 20 · лет = years"),
            p("ru-feel-meet", "Nice to meet you", "Очень приятно", ["очень", "приятно"],
              tip: "O-chen pri-yat-no — very pleasant. Short warm reply when she introduces herself.",
              cue: "Меня зовут Катя.", cueEnglish: "She told you her name.",
              nudge: "Two warm words: Очень…")
          ],
          beats: [
            b("ru-feel-q1", "Как вы себя чувствуете сегодня?", "How are you feeling today?", ["хорошо", "устал", "волнуюсь"], "У меня всё хорошо",
              context: "Crisp morning air blows across the patio.",
              nudge: "Tell Katya how you feel.",
              rephrase: "У меня всё хорошо or Я устал(а)."),
            b("ru-feel-q2", "Вы сильно устали с дороги?", "Are you tired from the trip?", ["устал", "хорошо"], "Я сегодня устал",
              context: "The sleeper train arrived at dawn.",
              nudge: "Answer with устал(а) or всё хорошо.",
              rephrase: "Да, я сегодня устал(а)."),
            b("ru-feel-q3", "Вы немного волнуетесь?", "Are you a little nervous?", ["волнуюсь", "хорошо"], "Я немного волнуюсь",
              context: "All the street signs are in Cyrillic.",
              nudge: "Say whether you're nervous or doing fine.",
              rephrase: "Я немного волнуюсь."),
            b("ru-feel-q4", "Сколько вам лет?", "How old are you?", ["лет", "двадцать"], "Мне двадцать лет",
              nudge: "Мне + number + лет.",
              rephrase: "Мне двадцать лет."),
            b("ru-feel-q5", "Меня зовут Катя.", "My name is Katya.", ["очень", "приятно"], "Очень приятно",
              nudge: "Nice to meet you.",
              rephrase: "Очень приятно.")
          ]),

        t("ru-weather", "Weather", "🌤", unit: .foundation, stage: .survive, scene: "scene_plaza",
          situation: "Looking up at the crisp northern sky",
          tensePlain: "Сегодня солнечно. Очень холодно. Тепло. Идёт дождь.",
          phrases: [
            p("ru-wx-sun", "Today it is sunny", "Сегодня яркое солнце", ["солнце"],
              cue: "Какая сегодня погода?", cueEnglish: "How's the weather today?"),
            p("ru-wx-cold", "Outside it is cold", "На улице очень холодно", ["очень", "холодно"],
              cue: "На улице холодно?", cueEnglish: "Is it cold outside?"),
            p("ru-wx-warm", "Today is nice and warm", "Сегодня довольно тепло", ["довольно", "тепло"],
              cue: "Сегодня тепло?", cueEnglish: "Is it warm today?"),
            p("ru-wx-rain", "It is raining", "На улице идёт дождь", ["идет", "дождь"],
              cue: "Идёт дождь?", cueEnglish: "Is it raining?")
          ],
          beats: [
            b("ru-wx-q1", "Какая сегодня погода?", "How's the weather today?", ["солнце", "холодно", "тепло", "дождь"], "Сегодня яркое солнце",
              context: "Stepping onto the stone square.",
              nudge: "Describe today's sky.",
              rephrase: "Сегодня солнце, холодно, or идёт дождь."),
            b("ru-wx-q2", "Холодно или тепло?", "Cold or warm?", ["холодно", "тепло"], "На улице очень холодно",
              context: "Katya zips her wool coat.",
              nudge: "Pick холодно or тепло.",
              rephrase: "На улице холодно."),
            b("ru-wx-q3", "Дождь идёт?", "Is it raining?", ["дождь", "солнце"], "На улице идёт дождь",
              context: "Grey clouds cross the rooftops.",
              nudge: "Say if it's raining or sunny.",
              rephrase: "Да, идёт дождь.")
          ]),

        t("ru-way", "Directions", "🧭", unit: .foundation, stage: .survive, scene: "scene_road",
          situation: "Finding the metro station and catching a bus",
          tensePlain: "Где метро? Идите прямо. Направо. Я еду на автобусе.",
          phrases: [
            p("ru-way-where", "Where is the metro?", "Где здесь станция метро?", ["станция", "метро"],
              cue: "Что вы ищете?", cueEnglish: "What are you looking for?"),
            p("ru-way-straight", "Go straight ahead", "Идите всё время прямо", ["время", "прямо"],
              cue: "Как туда пройти?", cueEnglish: "How do I walk there?"),
            p("ru-way-right", "On the right side", "Поверните сразу направо", ["сразу", "направо"],
              cue: "Налево или направо?", cueEnglish: "Left or right?"),
            p("ru-way-bus", "I take the bus", "Я обычно еду на автобусе", ["еду", "автобусе"],
              cue: "Как вы добираетесь?", cueEnglish: "How do you get there?")
          ],
          beats: [
            b("ru-way-q1", "Что вы ищете на карте?", "What are you looking for on the map?", ["метро", "станция"], "Где здесь станция метро?",
              context: "Two wide boulevards cross ahead.",
              nudge: "Ask where the metro station is.",
              rephrase: "Где здесь станция метро?"),
            b("ru-way-q2", "Нам налево или направо?", "Should we go left or right?", ["направо", "прямо"], "Поверните сразу направо",
              context: "Katya looks down the street.",
              nudge: "Say right or straight ahead.",
              rephrase: "Сразу направо or Всё время прямо."),
            b("ru-way-q3", "Поедете на автобусе?", "Will you take the bus?", ["еду", "автобусе"], "Я обычно еду на автобусе",
              context: "A city bus approaches the stop.",
              nudge: "Say you go by bus.",
              rephrase: "Да, я еду на автобусе.")
          ]),

        // MARK: - Stage 2 · 102 Daily life
        t("ru-home", "Home & shelter", "🏠", unit: .foundation, stage: .dailyLife, scene: "home_room",
          situation: "Making your rented room feel peaceful and yours",
          tensePlain: "Это моя комната. Мне нужно тихое место. Окно открыто. Здесь спокойно.",
          phrases: [
            p("ru-home-room", "This is my room", "Это моя маленькая комната", ["моя", "комната"],
              cue: "Где вы сейчас живёте?", cueEnglish: "Where are you staying now?"),
            p("ru-home-need", "I need a quiet place", "Мне нужно тихое место", ["нужно", "место"],
              cue: "Что вам сейчас нужно?", cueEnglish: "What do you need right now?"),
            p("ru-home-win", "The window is open", "В комнате открыто окно", ["открыто", "окно"],
              cue: "Здесь не душно?", cueEnglish: "Isn't it stuffy in here?"),
            p("ru-home-peace", "I feel calm here", "Здесь я чувствую себя спокойно", ["чувствую", "спокойно"],
              cue: "Как вам здесь живётся?", cueEnglish: "How does living here feel?")
          ],
          beats: [
            b("ru-home-q1", "Как ваша новая комната?", "How is your new room?", ["комната", "спокойно"], "Это моя маленькая комната",
              context: "Katya visits with warm pirozhki.",
              nudge: "Show your room or say you feel calm.",
              rephrase: "Это моя маленькая комната."),
            b("ru-home-q2", "Что вам ещё нужно для дома?", "What else do you need for your place?", ["нужно", "тихое", "место"], "Мне нужно тихое место",
              context: "Unpacked boxes sit near the desk.",
              nudge: "Use Мне нужно…",
              rephrase: "Мне нужно тихое место."),
            b("ru-home-q3", "Вам спокойно в этом доме?", "Do you feel at peace in this house?", ["спокойно", "чувствую", "окно"], "Здесь я чувствую себя спокойно",
              context: "Fresh air blows through the curtains.",
              nudge: "Say you feel calm here.",
              rephrase: "Да, здесь я чувствую себя спокойно.")
          ]),

        t("ru-work", "Work and study", "💼", unit: .foundation, stage: .dailyLife, scene: "scene_cafe",
          situation: "Talking about work, study, and weekday balance",
          tensePlain: "Я работаю. Я учусь. Я работаю и учусь. Чем вы занимаетесь?",
          phrases: [
            p("ru-work-work", "I work in an office", "Я работаю в небольшом офисе", ["работаю", "офисе"],
              cue: "Где вы работаете?", cueEnglish: "Where do you work?"),
            p("ru-work-study", "I study Russian every day", "Я каждый день учу русский язык", ["учу", "русский"],
              cue: "Что вы учите?", cueEnglish: "What do you study?"),
            p("ru-work-both", "I work and study", "Днём работаю, а вечером учусь", ["работаю", "учусь"],
              cue: "Вы работаете или учитесь?", cueEnglish: "Do you work or study?"),
            p("ru-work-what", "What do you do?", "А чем вы занимаетесь, Катя?", ["чем", "занимаетесь"],
              cueEnglish: "Ask what Katya does.")
          ],
          beats: [
            b("ru-work-q1", "Чем вы заняты в будни?", "What keeps you busy on weekdays?", ["работаю", "учу", "учусь"], "Я работаю в небольшом офисе",
              context: "Katya stirs honey into her tea.",
              nudge: "Say if you work, study, or both.",
              rephrase: "Я работаю or Я учу русский."),
            b("ru-work-q2", "Успеваете и работать, и учиться?", "Do you manage both work and study?", ["работаю", "учусь"], "Днём работаю, а вечером учусь",
              context: "Your notebook peeks out of your bag.",
              nudge: "Mention doing both.",
              rephrase: "Днём работаю, вечером учусь."),
            b("ru-work-q3", "А про меня не спросите?", "Won't you ask about me?", ["чем", "занимаетесь"], "А чем вы занимаетесь, Катя?",
              context: "She leans forward with a grin.",
              nudge: "Ask what she does.",
              rephrase: "Чем вы занимаетесь?")
          ]),

        t("ru-past", "Yesterday", "📖", unit: .foundation, stage: .dailyLife, scene: "scene_terrace",
          situation: "Sharing what happened yesterday with past tense endings",
          tensePlain: "Вчера я работал. Я очень устал. Я пошёл в парк. День был хороший.",
          phrases: [
            p("ru-past-work", "Yesterday I worked late", "Вчера я долго работал", ["вчера", "работал"],
              tip: "Past verbs end in -л (m) or -ла (f).", cue: "Что вы делали вчера?", cueEnglish: "What did you do yesterday?"),
            p("ru-past-tired", "By evening I was tired", "К вечеру я очень устал", ["вечеру", "устал"],
              cue: "Вы устали вчера вечером?", cueEnglish: "Were you tired last evening?"),
            p("ru-past-park", "I walked in the park", "Потом я пошёл в старый парк", ["пошел", "парк"],
              cue: "Куда вы пошли?", cueEnglish: "Where did you go?"),
            p("ru-past-good", "It turned out a good day", "День всё равно был хороший", ["день", "хороший"],
              cue: "Хороший был день?", cueEnglish: "Was it a good day?")
          ],
          beats: [
            b("ru-past-q1", "Что вы делали вчера весь день?", "What did you do all day yesterday?", ["работал", "пошел", "парк"], "Вчера я долго работал",
              context: "Morning tea on the sunny porch.",
              nudge: "Use past tense -л / -ла.",
              rephrase: "Вчера я долго работал(а) or пошёл/пошла в парк."),
            b("ru-past-q2", "К вечеру сильно устали?", "Were you very tired by evening?", ["устал"], "К вечеру я очень устал",
              context: "You stayed out late.",
              nudge: "Say you were tired.",
              rephrase: "К вечеру я очень устал(а)."),
            b("ru-past-q3", "Но день понравился?", "Still, did you enjoy the day?", ["день", "хороший"], "День всё равно был хороший",
              context: "She awaits your verdict.",
              nudge: "Say the day was good.",
              rephrase: "Да, день был хороший.")
          ]),

        t("ru-family", "Family", "🏡", unit: .families, stage: .dailyLife, scene: "scene_cabin",
          situation: "Showing family photos and talking about home",
          tensePlain: "У меня двое братьев и сестёр. Родители живут далеко. Я скучаю по семье.",
          phrases: [
            p("ru-fam-sib", "I have a brother and sister", "У меня есть брат и сестра", ["брат", "сестра"],
              cue: "У вас есть братья или сёстры?", cueEnglish: "Do you have siblings?"),
            p("ru-fam-par", "My parents live far away", "Мои родители живут очень далеко", ["родители", "далеко"],
              cue: "Где живут ваши родители?", cueEnglish: "Where do your parents live?"),
            p("ru-fam-mom", "I call my mom often", "Я часто звоню своей маме", ["звоню", "маме"],
              cue: "Часто звоните маме?", cueEnglish: "Do you call mom often?"),
            p("ru-fam-miss", "I miss my family", "Я очень скучаю по семье", ["скучаю", "семье"],
              cue: "Скучаете по дому?", cueEnglish: "Do you miss home?")
          ],
          beats: [
            b("ru-fam-q1", "У вас есть братья или сёстры?", "Do you have brothers or sisters?", ["брат", "сестра"], "У меня есть брат и сестра",
              context: "Flipping through photos on your phone.",
              nudge: "Talk about your siblings.",
              rephrase: "У меня есть брат и сестра."),
            b("ru-fam-q2", "Где сейчас живут родители?", "Where do your parents live right now?", ["родители", "далеко"], "Мои родители живут очень далеко",
              context: "Katya pours tea.",
              nudge: "Say they live far away.",
              rephrase: "Родители живут далеко."),
            b("ru-fam-q3", "Скучаете по родным?", "Do you miss your family?", ["скучаю", "семье", "маме"], "Я очень скучаю по семье",
              context: "The room quiets for a moment.",
              nudge: "Say you miss your family.",
              rephrase: "Да, очень скучаю по семье.")
          ]),

        t("ru-friends", "Friends and plans", "🎉", unit: .contemporary, stage: .dailyLife, scene: "scene_plaza",
          situation: "Making weekend plans with friends in town",
          tensePlain: "У меня здесь хорошие друзья. Я люблю читать и готовить. Пойдём гулять вечером.",
          phrases: [
            p("ru-fr-friends", "I have good friends here", "У меня здесь есть хорошие друзья", ["хорошие", "друзья"],
              cue: "Вы уже нашли друзей?", cueEnglish: "Made friends here yet?"),
            p("ru-fr-like", "I like reading and cooking", "Я люблю читать и готовить ужин", ["читать", "готовить"],
              cue: "Что вы любите делать?", cueEnglish: "What do you like doing?"),
            p("ru-fr-wknd", "On weekends I rest calmly", "В выходные я спокойно отдыхаю дома", ["выходные", "отдыхаю"],
              cue: "Что делаете в выходные?", cueEnglish: "What do you do weekends?"),
            p("ru-fr-tonight", "We are going out tonight", "Сегодня вечером мы пойдём гулять", ["вечером", "гулять"],
              cue: "Пойдём гулять вечером?", cueEnglish: "Walk out tonight?")
          ],
          beats: [
            b("ru-fr-q1", "У вас уже появились друзья здесь?", "Have you made friends here already?", ["друзья"], "У меня здесь есть хорошие друзья",
              context: "Evening street lamps flicker on.",
              nudge: "Mention good friends here.",
              rephrase: "Да, здесь есть хорошие друзья."),
            b("ru-fr-q2", "Как вы любите проводить выходные?", "How do you like spending weekends?", ["читать", "готовить", "отдыхаю"], "В выходные я спокойно отдыхаю дома",
              context: "Katya plans a small dinner.",
              nudge: "Say you read, cook, or rest.",
              rephrase: "Я люблю читать и готовить."),
            b("ru-fr-q3", "Пойдём сегодня вечером гулять?", "Shall we go out for a walk tonight?", ["вечером", "гулять"], "Сегодня вечером мы пойдём гулять",
              context: "Friends wave from across the square.",
              nudge: "Confirm plans for tonight.",
              rephrase: "Да, сегодня вечером пойдём гулять.")
          ]),

        // MARK: - Stage 3 · 201 Community & Identity
        t("ru-city", "Town or city", "🏙️", unit: .families, stage: .community, scene: "scene_plaza",
          situation: "Comparing fast cities with warm neighborhoods",
          tensePlain: "Большой город шумный. Мой родной город тихий. Здесь все знают друг друга.",
          phrases: [
            p("ru-city-big", "Big cities feel noisy", "Большой город всегда шумный и быстрый", ["город", "шумный"],
              cue: "Какой ритм в мегаполисе?", cueEnglish: "What's the pace in a big city?"),
            p("ru-city-quiet", "My hometown is peaceful", "Мой родной город очень тихий", ["родной", "тихий"],
              cue: "Какой ваш родной город?", cueEnglish: "What's your hometown like?"),
            p("ru-city-know", "Here neighbors know everyone", "Здесь все соседи знают друг друга", ["соседи", "знают"],
              cue: "Люди здесь знакомы?", cueEnglish: "Do people know each other?"),
            p("ru-city-tram", "The tram runs on schedule", "Трамвай здесь ходит строго по расписанию", ["трамвай", "расписанию"],
              cue: "Как работает транспорт?", cueEnglish: "How's transit?")
          ],
          beats: [
            b("ru-city-q1", "Большой город похож на ваш родной?", "Is the big city like your hometown?", ["родной", "тихий", "шумный"], "Мой родной город очень тихий",
              context: "Trams clang gently past the plaza.",
              nudge: "Compare quiet hometown and noisy city.",
              rephrase: "Мой родной город очень тихий."),
            b("ru-city-q2", "Соседи на улице знают друг друга?", "Do neighbors on this street know each other?", ["соседи", "знают"], "Здесь все соседи знают друг друга",
              context: "The florist greets everyone passing by.",
              nudge: "Say all neighbors know each other.",
              rephrase: "Да, все соседи знают друг друга."),
            b("ru-city-q3", "Трамвай ходит вовремя?", "Does the tram run on time?", ["трамвай", "расписанию"], "Трамвай здесь ходит строго по расписанию",
              context: "Looking down the rails.",
              nudge: "Say it runs on schedule.",
              rephrase: "Трамвай ходит по расписанию.")
          ]),

        t("ru-childhood", "Growing up", "🧸", unit: .families, stage: .community, scene: "scene_cabin",
          situation: "Childhood memories, grandma's cooking, and summer games",
          tensePlain: "В детстве я играл во дворе. Бабушка всегда варила суп. Мы были счастливы.",
          phrases: [
            p("ru-ch-young", "In childhood I played outside", "В детстве я часто играл во дворе", ["детстве", "дворе"],
              cue: "Что вы делали в детстве?", cueEnglish: "What did you do as a child?"),
            p("ru-ch-baba", "Grandma always cooked warm soup", "Бабушка всегда варила вкусный суп", ["бабушка", "суп"],
              cue: "Кто готовил дома?", cueEnglish: "Who cooked at home?"),
            p("ru-ch-sum", "Every summer we rode bikes", "Каждое лето мы катались на велосипедах", ["лето", "велосипедах"],
              cue: "Что делали летом?", cueEnglish: "What did you do summers?"),
            p("ru-ch-happy", "We were happy with little", "Мы были счастливы даже с малым", ["были", "счастливы"],
              cue: "Какое было детство?", cueEnglish: "How was childhood?")
          ],
          beats: [
            b("ru-ch-q1", "Что вы любили делать в детстве?", "What did you love doing in childhood?", ["детстве", "дворе", "велосипедах"], "В детстве я часто играл во дворе",
              context: "Hot soup simmers on the stove.",
              nudge: "Talk about playing in the yard.",
              rephrase: "В детстве играл(а) во дворе."),
            b("ru-ch-q2", "Кто готовил обед у вас дома?", "Who made dinner at your house?", ["бабушка", "суп"], "Бабушка всегда варила вкусный суп",
              context: "Katya ladles soup into bowls.",
              nudge: "Mention grandma making soup.",
              rephrase: "Бабушка всегда варила суп."),
            b("ru-ch-q3", "Счастливое было время?", "Was that a happy time?", ["были", "счастливы"], "Мы были счастливы даже с малым",
              context: "Warm light hits the kitchen table.",
              nudge: "Say you were happy.",
              rephrase: "Да, мы были счастливы.")
          ]),

        t("ru-community", "Helping out", "🤝", unit: .families, stage: .community, scene: "scene_stall",
          situation: "Volunteering together in the neighborhood park",
          tensePlain: "Я помогаю в районе. Мы вместе убираем парк. Вместе мы сильнее.",
          phrases: [
            p("ru-com-help", "I help out in the district", "Я помогаю соседям в нашем районе", ["помогаю", "районе"],
              cue: "Как вы участвуете в районе?", cueEnglish: "How do you pitch in?"),
            p("ru-com-park", "We clean the park together", "В субботу мы вместе убираем парк", ["вместе", "парк"],
              cue: "Что делаете в субботу?", cueEnglish: "What do you do Saturday?"),
            p("ru-com-kids", "I read stories to the kids", "Я читаю сказки младшим детям", ["читаю", "детям"],
              cue: "Как помогаете в библиотеке?", cueEnglish: "How do you help at the library?"),
            p("ru-com-tog", "Together any task feels lighter", "Вместе любое дело идёт легче", ["вместе", "легче"],
              cue: "Почему важно делать вместе?", cueEnglish: "Why do it together?")
          ],
          beats: [
            b("ru-com-q1", "Как вы помогаете району в субботу?", "How are you helping the district Saturday?", ["помогаю", "парк", "убираем"], "В субботу мы вместе убираем парк",
              context: "Neighbors gather by the park gates.",
              nudge: "Mention helping the district or cleaning the park.",
              rephrase: "Мы вместе убираем парк."),
            b("ru-com-q2", "Что вы делаете в детской комнате?", "What do you do at the kids' room?", ["читаю", "детям"], "Я читаю сказки младшим детям",
              context: "Kids sit around the small bookshelves.",
              nudge: "Say you read stories to children.",
              rephrase: "Я читаю сказки детям."),
            b("ru-com-q3", "Успеем всё закончить до обеда?", "Will we finish before noon?", ["вместе", "легче"], "Вместе любое дело идёт легче",
              context: "Half the leaves are already bagged.",
              nudge: "Say together everything goes easier.",
              rephrase: "Вместе любое дело идёт легче.")
          ]),

        t("ru-roots", "Where you're from", "🕊️", unit: .identities, stage: .community, scene: "loc_church",
          situation: "Home languages, roots, and cultural bridges",
          tensePlain: "Дома мы говорим на двух языках. Я горжусь своими корнями. Язык объединяет нас.",
          phrases: [
            p("ru-roots-lang", "At home we speak two languages", "Дома мы говорим на двух языках", ["двух", "языках"],
              cue: "На каком языке говорят дома?", cueEnglish: "What language at home?"),
            p("ru-roots-proud", "I am proud of my roots", "Я искренне горжусь своими корнями", ["горжусь", "корнями"],
              cue: "Как вы относитесь к корням?", cueEnglish: "How do you view your roots?"),
            p("ru-roots-two", "Two cultures live inside me", "Во мне живут сразу две культуры", ["две", "культуры"],
              cue: "Каково расти между культурами?", cueEnglish: "How is living with two cultures?"),
            p("ru-roots-link", "This language brings people close", "Этот язык по-настоящему сближает людей", ["язык", "сближает"],
              cue: "Зачем вы учите русский?", cueEnglish: "Why learn Russian?")
          ],
          beats: [
            b("ru-roots-q1", "На каких языках говорили у вас дома?", "What languages were spoken in your home?", ["двух", "языках"], "Дома мы говорим на двух языках",
              context: "Evening bells echo across the square.",
              nudge: "Say two languages at home.",
              rephrase: "Дома говорим на двух языках."),
            b("ru-roots-q2", "Что для вас значат ваши корни?", "What do your roots mean to you?", ["горжусь", "корнями", "культуры"], "Я искренне горжусь своими корнями",
              context: "Katya listens thoughtfully.",
              nudge: "Say you are proud of your roots.",
              rephrase: "Я горжусь своими корнями."),
            b("ru-roots-q3", "Что вам даёт русский язык?", "What does Russian give you?", ["язык", "сближает"], "Этот язык по-настоящему сближает людей",
              context: "Your notebook sits between your cups.",
              nudge: "Say language brings people closer.",
              rephrase: "Этот язык сближает людей.")
          ]),

        t("ru-holidays", "Holidays & customs", "🏮", unit: .identities, stage: .community, scene: "scene_sunset",
          situation: "Winter tables, family stories, and living traditions",
          tensePlain: "Вся семья собирается вместе. Мы готовим праздничный ужин. Мы бережём традиции.",
          phrases: [
            p("ru-hol-gather", "The whole family gathers", "На праздники собирается вся семья", ["собирается", "семья"],
              cue: "Как вы отмечаете праздники?", cueEnglish: "How do you celebrate holidays?"),
            p("ru-hol-food", "We cook a special holiday dinner", "Мы готовим особенный праздничный ужин", ["праздничный", "ужин"],
              cue: "Что готовите к столу?", cueEnglish: "What do you cook for dinner?"),
            p("ru-hol-trad", "We keep family traditions alive", "Мы бережно храним семейные традиции", ["храним", "традиции"],
              cue: "Зачем беречь обычаи?", cueEnglish: "Why keep customs?"),
            p("ru-hol-story", "Everyone shares memories around the table", "За столом все делятся тёплыми историями", ["столом", "историями"],
              cue: "Что делаете после ужина?", cueEnglish: "What do you do after dinner?")
          ],
          beats: [
            b("ru-hol-q1", "Как ваша семья встречает праздники?", "How does your family greet holidays?", ["собирается", "семья"], "На праздники собирается вся семья",
              context: "Lights twinkle along the river embankment.",
              nudge: "Say the whole family gathers.",
              rephrase: "Собирается вся семья."),
            b("ru-hol-q2", "Что готовите для праздничного стола?", "What do you make for the holiday table?", ["праздничный", "ужин"], "Мы готовим особенный праздничный ужин",
              context: "Warm pastry smells drift from cafés.",
              nudge: "Mention making a festive dinner.",
              rephrase: "Готовим праздничный ужин."),
            b("ru-hol-q3", "Почему эти традиции дороги семье?", "Why are these traditions dear?", ["храним", "традиции", "историями"], "Мы бережно храним семейные традиции",
              context: "Sunset gleams on the water.",
              nudge: "Say you keep family traditions.",
              rephrase: "Мы храним семейные традиции.")
          ]),

        t("ru-register", "Polite vs casual", "🎩", unit: .identities, stage: .community, scene: "scene_cafe",
          situation: "Switching between respectful вы and friendly ты",
          tensePlain: "Извините, вы не подскажете? Можно перейти на ты. Вежливость открывает двери.",
          phrases: [
            p("ru-reg-vy", "Excuse me, could you help me?", "Извините, вы не могли бы помочь?", ["извините", "помочь"],
              tip: "Use вы with elders and strangers.", cue: "Как спросить незнакомца?", cueEnglish: "How to ask a stranger?"),
            p("ru-reg-wait", "Excuse me, just one minute", "Простите, пожалуйста, одну минуту", ["простите", "минуту"],
              cue: "Как вежливо попросить минутку?", cueEnglish: "How to ask for a moment politely?"),
            p("ru-reg-ty", "Can we switch to casual ty?", "Может, перейдём уже на ты?", ["перейдем", "ты"],
              cue: "Когда говорить ты?", cueEnglish: "When to use ty?"),
            p("ru-reg-warm", "Politeness opens every door", "Вежливость всегда открывает многие двери", ["вежливость", "двери"],
              cue: "Почему тон важен?", cueEnglish: "Why does tone matter?")
          ],
          beats: [
            b("ru-reg-q1", "Как вы обратитесь к незнакомому учителю?", "How will you address an unfamiliar teacher?", ["извините", "помочь", "простите"], "Извините, вы не могли бы помочь?",
              context: "An older librarian looks up from her desk.",
              nudge: "Use polite вы + Извините.",
              rephrase: "Извините, вы не могли бы помочь?"),
            b("ru-reg-q2", "Мы ведь уже друзья, зачем нам вы?", "We're already friends, why stick to vy?", ["перейдем", "ты"], "Может, перейдём уже на ты?",
              context: "Katya laughs gently over tea.",
              nudge: "Suggest switching to ты.",
              rephrase: "Давайте перейдём на ты."),
            b("ru-reg-q3", "Зачем так следить за вежливостью?", "Why pay such mind to politeness?", ["вежливость", "двери"], "Вежливость всегда открывает многие двери",
              context: "The librarian beams and helps right away.",
              nudge: "Say politeness opens doors.",
              rephrase: "Вежливость открывает многие двери.")
          ]),

        // MARK: - Stage 4 · 301 Ideas & Culture
        t("ru-art", "Art & music", "🎨", unit: .beauty, stage: .culture, scene: "scene_plaza",
          situation: "Street murals, moving songs, and shared culture",
          tensePlain: "Эта песня трогает душу. Искусство хранит историю. Музыка объединяет поколения.",
          phrases: [
            p("ru-art-song", "This song touches the soul", "Эта песня глубоко трогает душу", ["песня", "душу"],
              cue: "Как вам эта мелодия?", cueEnglish: "How did this song feel?"),
            p("ru-art-story", "Art tells a true human story", "Настоящее искусство рассказывает живую историю", ["искусство", "историю"],
              cue: "О чём эта картина?", cueEnglish: "What is this painting about?"),
            p("ru-art-gal", "I love small local museums", "Я люблю маленькие уютные музеи", ["маленькие", "музеи"],
              cue: "Вы часто ходите на выставки?", cueEnglish: "Do you visit exhibits often?"),
            p("ru-art-gen", "Music connects every generation", "Музыка объединяет разные поколения", ["музыка", "поколения"],
              cue: "В чём сила музыки?", cueEnglish: "What's the power of music?")
          ],
          beats: [
            b("ru-art-q1", "Что вас зацепило в этой росписи?", "What caught you in this mural?", ["искусство", "историю", "музеи"], "Настоящее искусство рассказывает живую историю",
              context: "Colorful murals brighten a brick courtyard.",
              nudge: "Say art tells a living story.",
              rephrase: "Искусство рассказывает живую историю."),
            b("ru-art-q2", "Как вам эта уличная песня?", "How did you like that street song?", ["песня", "душу"], "Эта песня глубоко трогает душу",
              context: "An accordion plays softly across the square.",
              nudge: "Say the song touches the soul.",
              rephrase: "Эта песня трогает душу."),
            b("ru-art-q3", "Почему музыка собирает столько разных людей?", "Why does music gather such different ages?", ["музыка", "поколения"], "Музыка объединяет разные поколения",
              context: "Grandparents and students listen together.",
              nudge: "Say music unites generations.",
              rephrase: "Музыка объединяет поколения.")
          ]),

        t("ru-design", "Buildings & style", "🏛️", unit: .beauty, stage: .culture, scene: "loc_church",
          situation: "Historic stonework next to clean modern buildings",
          tensePlain: "Старые дома хранят характер. Новый дизайн бережёт энергию. Стиль показывает личность.",
          phrases: [
            p("ru-des-old", "Old buildings hold deep character", "Старые здания хранят свой характер", ["старые", "характер"],
              cue: "Нравится старая архитектура?", cueEnglish: "Like the old architecture?"),
            p("ru-des-mod", "Modern buildings save energy", "Современный дизайн бережёт тепло и энергию", ["дизайн", "энергию"],
              cue: "Чем хороши новые дома?", cueEnglish: "What's good about new buildings?"),
            p("ru-des-style", "Clothing expresses personality", "Наша одежда отражает наш характер", ["одежда", "характер"],
              cue: "Что говорит наш стиль?", cueEnglish: "What does our style say?"),
            p("ru-des-mix", "Old and new blend naturally", "Старое и новое гармонично сочетаются", ["старое", "новое"],
              cue: "Подходят ли они рядом?", cueEnglish: "Do they fit side by side?")
          ],
          beats: [
            b("ru-des-q1", "Нравится гулять среди старых фасадов?", "Enjoy walking past old facades?", ["старые", "характер"], "Старые здания хранят свой характер",
              context: "Ornate stone archways meet glass towers.",
              nudge: "Say old buildings keep character.",
              rephrase: "Старые здания хранят характер."),
            b("ru-des-q2", "Как смотрятся вместе старые и новые дома?", "How do old and new look together?", ["старое", "новое", "дизайн"], "Старое и новое гармонично сочетаются",
              context: "Katya points across the boulevard.",
              nudge: "Say old and new blend harmoniously.",
              rephrase: "Старое и новое сочетаются."),
            b("ru-des-q3", "А личный стиль в одежде важен?", "Does personal style in clothes matter?", ["одежда", "характер"], "Наша одежда отражает наш характер",
              context: "Walking past local craft shops.",
              nudge: "Say clothing reflects character.",
              rephrase: "Одежда отражает характер.")
          ]),

        t("ru-tech", "Phones & technology", "📱", unit: .science, stage: .culture, scene: "scene_cafe",
          situation: "Convenience vs distraction in daily conversation",
          tensePlain: "Телефон удобен каждый день, но уведомления мешают. Живое общение лучше.",
          phrases: [
            p("ru-tech-use", "The phone is practical every day", "Телефон очень помогает каждый день", ["телефон", "помогает"],
              cue: "Телефон помогает в делах?", cueEnglish: "Does your phone help day to day?"),
            p("ru-tech-dist", "Constant alerts break attention", "Постоянные сообщения сильно отвлекают нас", ["сообщения", "отвлекают"],
              cue: "Что раздражает в гаджетах?", cueEnglish: "What's annoying about gadgets?"),
            p("ru-tech-off", "I put my phone away at meals", "За ужином я убираю телефон подальше", ["ужином", "убираю"],
              cue: "Как отдыхаете от экрана?", cueEnglish: "How do you take a break?"),
            p("ru-tech-talk", "Nothing replaces talking in person", "Ничто не заменит живой разговор", ["живой", "разговор"],
              cue: "Переписка или встреча?", cueEnglish: "Texting or meeting?")
          ],
          beats: [
            b("ru-tech-q1", "Смартфон выручает в поездках?", "Does a smartphone help on trips?", ["телефон", "помогает"], "Телефон очень помогает каждый день",
              context: "Katya checks a transit route then puts her phone down.",
              nudge: "Say the phone helps every day.",
              rephrase: "Телефон помогает каждый день."),
            b("ru-tech-q2", "Когда экран начинает мешать?", "When does the screen start getting in the way?", ["сообщения", "отвлекают", "убираю"], "Постоянные сообщения сильно отвлекают нас",
              context: "Phones chime at the next table.",
              nudge: "Mention constant messages distracting us.",
              rephrase: "Сообщения сильно отвлекают."),
            b("ru-tech-q3", "Чат может заменить встречу?", "Can chat replace meeting up?", ["живой", "разговор"], "Ничто не заменит живой разговор",
              context: "She pours two fresh mugs of tea.",
              nudge: "Say nothing replaces real conversation.",
              rephrase: "Ничто не заменит живой разговор.")
          ]),

        t("ru-science", "Science & health", "🔬", unit: .science, stage: .culture, scene: "loc_classroom",
          situation: "Health research, solid sleep, and checking sources",
          tensePlain: "Учёные сделали важное открытие. Хороший сон бережёт здоровье. Проверяйте источники.",
          phrases: [
            p("ru-sci-found", "Scientists discovered new proof", "Учёные недавно сделали новое открытие", ["ученые", "открытие"],
              cue: "Что писали в статье?", cueEnglish: "What was in the article?"),
            p("ru-sci-sleep", "Good sleep protects our health", "Крепкий сон отлично бережёт здоровье", ["сон", "здоровье"],
              cue: "Как укрепить здоровье?", cueEnglish: "How to protect health?"),
            p("ru-sci-check", "Always check the source first", "Всегда нужно проверять источник новости", ["проверять", "источник"],
              cue: "Верите любому заголовку?", cueEnglish: "Trust every headline?"),
            p("ru-sci-tool", "Science guides clear daily choices", "Наука помогает принимать верные решения", ["наука", "решения"],
              cue: "Зачем нам исследования?", cueEnglish: "Why do studies help?")
          ],
          beats: [
            b("ru-sci-q1", "Что интересного нашли в статье сегодня?", "What interesting finding was in today's article?", ["ученые", "открытие"], "Учёные недавно сделали новое открытие",
              context: "Morning paper rests beside your tea.",
              nudge: "Say scientists made a new discovery.",
              rephrase: "Учёные сделали новое открытие."),
            b("ru-sci-q2", "Что главное для здоровья зимой?", "What matters most for winter health?", ["сон", "здоровье"], "Крепкий сон отлично бережёт здоровье",
              context: "Everyone around the office has a cold.",
              nudge: "Say strong sleep protects health.",
              rephrase: "Крепкий сон бережёт здоровье."),
            b("ru-sci-q3", "Можно верить любой статье подряд?", "Can we trust every single article?", ["проверять", "источник"], "Всегда нужно проверять источник новости",
              context: "Katya points at an absurd headline.",
              nudge: "Say always verify the source.",
              rephrase: "Нужно проверять источник.")
          ]),

        t("ru-change", "Daily life & change", "⏳", unit: .contemporary, stage: .culture, scene: "loc_overlook",
          situation: "Slower years before smartphones vs today's pace and balance",
          tensePlain: "Раньше жизнь шла спокойнее. Сегодня всё меняется быстро. Важно держать баланс.",
          phrases: [
            p("ru-chg-old", "Before screens life ran calmer", "Раньше жизнь текла гораздо спокойнее", ["раньше", "спокойнее"],
              cue: "Как жили раньше?", cueEnglish: "How was life before?"),
            p("ru-chg-fast", "Today everything changes fast", "Сегодня всё вокруг меняется слишком быстро", ["меняется", "быстро"],
              cue: "Что изменилось сейчас?", cueEnglish: "What changed now?"),
            p("ru-chg-hab", "Small habits shape a whole year", "Маленькие привычки формируют весь год", ["привычки", "год"],
              cue: "От чего зависит результат?", cueEnglish: "What shapes the year?"),
            p("ru-chg-bal", "Balance asks for clear choices", "Баланс требует осознанного выбора каждый день", ["баланс", "выбора"],
              cue: "Как найти равновесие?", cueEnglish: "How do you keep balance?")
          ],
          beats: [
            b("ru-chg-q1", "Каким был обычный день десять лет назад?", "What was a normal day like ten years ago?", ["раньше", "спокойнее"], "Раньше жизнь текла гораздо спокойнее",
              context: "City lights glimmer below the hillside.",
              nudge: "Say life flowed much calmer before.",
              rephrase: "Раньше жизнь текла спокойнее."),
            b("ru-chg-q2", "Почему кажется, что время летит?", "Why does time seem to fly now?", ["меняется", "быстро"], "Сегодня всё вокруг меняется слишком быстро",
              context: "Traffic streaks past the river bridge.",
              nudge: "Say everything changes fast today.",
              rephrase: "Сегодня всё меняется быстро."),
            b("ru-chg-q3", "Как вам удаётся держать баланс?", "How do you manage to keep balance?", ["баланс", "выбора", "привычки"], "Баланс требует осознанного выбора каждый день",
              context: "Katya leans against the railing.",
              nudge: "Mention conscious daily choice or habits.",
              rephrase: "Баланс требует осознанного выбора.")
          ]),

        // MARK: - Stage 5 · 401 Nuance & Argument
        t("ru-planet", "City & planet", "🌍", unit: .global, stage: .debate, scene: "scene_road",
          situation: "Mayor's priorities: trains, clean water, and shared future",
          tensePlain: "Если бы я был мэром, я бы развивал поезда. Нужно беречь чистую воду.",
          phrases: [
            p("ru-pl-mayor", "If I were mayor, I'd fund trains", "Если бы я был мэром, развивал бы поезда", ["мэром", "поезда"],
              tip: "Если бы + past + бы expresses hypothetical ideas.", cue: "Что бы вы сделали как мэр?", cueEnglish: "What would you do as mayor?"),
            p("ru-pl-water", "We must guard clean water", "Мы обязаны беречь чистую пресную воду", ["беречь", "воду"],
              cue: "Что нужно защитить первым?", cueEnglish: "What must be protected first?"),
            p("ru-pl-city", "Cities must act with residents", "Города должны действовать вместе с людьми", ["города", "действовать"],
              cue: "Достаточно ли усилий дома?", cueEnglish: "Is home effort enough?"),
            p("ru-pl-kids", "Future generations rely on us", "Будущие поколения надеются на нас", ["поколения", "надеются"],
              cue: "Ради кого действовать сейчас?", cueEnglish: "Who are we acting for?")
          ],
          beats: [
            b("ru-pl-q1", "Если бы вы стали мэром, с чего бы начали?", "If you became mayor, where would you start?", ["мэром", "поезда", "воду"], "Если бы я был мэром, развивал бы поезда",
              context: "Standing outside the busy commuter station.",
              nudge: "Use Если бы я был(а) мэром…",
              rephrase: "Если бы я был(а) мэром, развивал(а) бы поезда."),
            b("ru-pl-q2", "Какой ресурс важнее всего беречь?", "Which resource is most urgent to protect?", ["беречь", "воду"], "Мы обязаны беречь чистую пресную воду",
              context: "Looking down at the wide river.",
              nudge: "Say we must protect clean water.",
              rephrase: "Мы обязаны беречь чистую воду."),
            b("ru-pl-q3", "Почему нельзя откладывать на потом?", "Why can't we put this off?", ["поколения", "надеются"], "Будущие поколения надеются на нас",
              context: "Schoolkids cycle along the riverfront.",
              nudge: "Say future generations count on us.",
              rephrase: "Будущие поколения надеются на нас.")
          ]),

        t("ru-argue", "Making your case", "⚖️", unit: .global, stage: .debate, scene: "loc_harbor",
          situation: "Building a structured, balanced argument",
          tensePlain: "Во-первых… С одной стороны… с другой стороны… Например… В итоге…",
          phrases: [
            p("ru-arg-first", "First of all, costs matter", "Во-первых, стоимость играет большую роль", ["первых", "стоимость"],
              cue: "С чего вы начнёте аргумент?", cueEnglish: "How will you open your case?"),
            p("ru-arg-sides", "On one hand yes, on the other no", "С одной стороны да, с другой нет", ["одной", "другой"],
              cue: "Есть ли две стороны?", cueEnglish: "Are there two sides?"),
            p("ru-arg-ex", "For example, look at public transit", "Например, посмотрите на городской транспорт", ["например", "транспорт"],
              cue: "Можете привести пример?", cueEnglish: "Can you give an example?"),
            p("ru-arg-end", "In conclusion, balance wins", "В итоге побеждает разумный баланс", ["итоге", "баланс"],
              cue: "Какой ваш главный вывод?", cueEnglish: "What is your conclusion?")
          ],
          beats: [
            b("ru-arg-q1", "Какой будет ваш первый довод?", "What will your first argument be?", ["первых", "стоимость"], "Во-первых, стоимость играет большую роль",
              context: "Debating town ideas over harbor dinner.",
              nudge: "Open with Во-первых…",
              rephrase: "Во-первых, стоимость играет роль."),
            b("ru-arg-q2", "А можете взвесить стороны и привести пример?", "Can you weigh sides and give an example?", ["одной", "другой", "например", "транспорт"], "Например, посмотрите на городской транспорт",
              context: "Katya waits for concrete evidence.",
              nudge: "Use С одной стороны / Например…",
              rephrase: "Например, посмотрите на городской транспорт."),
            b("ru-arg-q3", "И какой вывод вы делаете в конце?", "And what conclusion do you draw at the end?", ["итоге", "баланс"], "В итоге побеждает разумный баланс",
              context: "Everyone at the table nods attentively.",
              nudge: "Finish with В итоге…",
              rephrase: "В итоге побеждает разумный баланс.")
          ])
    ]

    // MARK: - Russian Rules & Time Machine

    private static let speakerSwapMap: [(masc: String, fem: String)] = [
        ("устал", "устала"),
        ("работал", "работала"),
        ("пошёл", "пошла"),
        ("пошел", "пошла"),
        ("играл", "играла"),
        ("был", "была"),
        ("развивал", "развивала"),
        ("жил", "жила"),
        ("приехал", "приехала"),
        ("рад", "рада"),
        ("готов", "готова")
    ]

    private static let caseEndings: Set<String> = [
        "а", "я", "о", "е", "ы", "и", "у", "ю", "ой", "ей", "ом", "ем", "ах", "ях", "ам", "ям", "ла"
    ]

    static let rules = LanguageRules(
        optionalWords: ["я", "вы", "ты", "мы", "он", "она", "они", "да", "нет", "очень", "просто", "здесь", "сегодня", "сейчас"],
        polarityWords: ["не", "нет", "никогда", "ничего", "никто"],
        polite: .init(
            hello: ["привет", "здравствуй", "здравствуйте", "доброе утро", "добрый день", "добрый вечер"],
            please: ["пожалуйста", "извините", "простите"],
            thanks: ["спасибо", "большое спасибо", "благодарю"],
            goodbye: ["до свидания", "пока", "до встречи", "всего доброго"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "Вчера я весь день ___ в офисе.", cue: "Yesterday (past)", options: ["работал", "работаю", "буду работать", "работает"], answer: "работал", tense: "past tense (-л)"),
            TenseItem(id: 2, sentence: "Сейчас я ___ горячий чай.", cue: "Right now (present)", options: ["пью", "пил", "буду пить", "выпил"], answer: "пью", tense: "present tense"),
            TenseItem(id: 3, sentence: "Завтра мы ___ в Москву на поезде.", cue: "Tomorrow (future)", options: ["поедем", "поехали", "ездим", "ехали"], answer: "поедем", tense: "future perfective"),
            TenseItem(id: 4, sentence: "В детстве бабушка всегда ___ вкусный суп.", cue: "Repeated habit in the past", options: ["варила", "варит", "сварит", "варила бы"], answer: "варила", tense: "imperfective past"),
            TenseItem(id: 5, sentence: "К вечеру я очень ___.", cue: "Yesterday evening (past)", options: ["устал", "устаю", "устану", "устаёт"], answer: "устал", tense: "past tense (-л)"),
            TenseItem(id: 6, sentence: "На следующей неделе они ___ новый парк.", cue: "Next week (future)", options: ["откроют", "открыли", "открывают", "открывали"], answer: "откроют", tense: "future perfective"),
            TenseItem(id: 7, sentence: "Если бы я стал мэром, я ___ транспорт.", cue: "Hypothetical conditional", options: ["улучшил бы", "улучшил", "улучшаю", "улучшу"], answer: "улучшил бы", tense: "conditional (бы)"),
            TenseItem(id: 8, sentence: "Каждое утро он ___ по улице пешком.", cue: "Every morning (habit)", options: ["идёт", "шёл", "пойдёт", "пошёл"], answer: "идёт", tense: "present habitual"),
            TenseItem(id: 9, sentence: "В прошлом году мы ___ в маленьком городе.", cue: "Last year (past)", options: ["жили", "живём", "будем жить", "живёт"], answer: "жили", tense: "past plural (-ли)"),
            TenseItem(id: 10, sentence: "Скоро на улице ___ тёплая весна.", cue: "Soon (future)", options: ["наступит", "наступила", "наступает", "наступала"], answer: "наступит", tense: "future perfective")
        ],
        isGenderSwap: { a, b in
            speakerSwapMap.contains { ($0.masc == a && $0.fem == b) || ($0.fem == a && $0.masc == b) }
        },
        wordSuffixAccepts: { word, token in
            guard token.count >= 3 else { return false }
            if word.hasPrefix(token) {
                let rest = String(word.dropFirst(token.count))
                if caseEndings.contains(rest) { return true }
            }
            if speakerSwapMap.contains(where: { ($0.masc == word && $0.fem == token) || ($0.fem == word && $0.masc == token) }) {
                return true
            }
            return false
        },
        speakerRewrite: { text, feminine in
            guard feminine else { return text }
            // Past tense agrees with its subject, so only sentences with я follow the speaker. "День был хороший" stays as it is.
            guard text.range(of: "(?<!\\p{L})я(?!\\p{L})", options: [.regularExpression, .caseInsensitive]) != nil else { return text }
            var out = text
            for (masc, fem) in speakerSwapMap {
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
