import Foundation

/// Advanced lessons for Russian, the same 39 lessons the Spanish AP path has, written in Russian.
/// Each lesson is one area: fam, gram, lang, art, sci, cont, glob or skill. The area decides its unit and stage.
enum RussianAdvanced {
    static let topics: [PathTopic] = [
        // MARK: Families and communities (fam)

        t("ru-fam-city", "Town or city", "🏘️",
          "Katya asks where you live and what you prefer",
          "Я живу в большом городе. Я предпочитаю тихий городок. В городе много машин. В маленьком городе все знают друг друга.",
          [
            p("ru-fam-city-live", "I live in a big city", "Я живу в большом городе", ["живу", "городе"],
              tip: "В + prepositional answers where: в большом городе.", cue: "Где вы живёте?", cueEnglish: "Where do you live?",
              nudge: "Say Я живу в… and the kind of place.", example: "Мы живём в маленьком городе"),
            p("ru-fam-city-prefer", "I prefer a quiet town", "Я предпочитаю тихий городок", ["предпочитаю", "городок"],
              tip: "Предпочитать takes the accusative. An inanimate masculine noun keeps its form: тихий городок.", cue: "Что вы предпочитаете: город или деревню?", cueEnglish: "What do you prefer: a city or a village?",
              nudge: "Start with Я предпочитаю…", example: "Я предпочитаю жить за городом"),
            p("ru-fam-city-traffic", "The city has a lot of cars", "В городе много машин", ["городе", "много", "машин"],
              tip: "Много takes the genitive plural: много машин.", cue: "Что вам не нравится в большом городе?", cueEnglish: "What don't you like about a big city?",
              nudge: "Много + genitive plural.", example: "В центре много людей"),
            p("ru-fam-city-know", "In a small town everyone knows each other", "В маленьком городе все знают друг друга", ["знают", "друг"],
              tip: "Друг друга means each other. The second word changes with the case: друг с другом, друг о друге.", cue: "А как в маленьком городе?", cueEnglish: "And what about a small town?",
              nudge: "Все знают друг друга.", example: "Соседи помогают друг другу")
          ],
          [
            b("ru-fam-city-q1", "Где вы живёте?", "Where do you live?", ["живу", "городе"], "Я живу в большом городе, or В маленьком городе все знают друг друга",
              context: "Katya unfolds a map of the city on the table.", nudge: "Start with Я живу в…", rephrase: "Я живу в большом городе.", example: "Я живу в большом городе"),
            b("ru-fam-city-q2", "Что вы предпочитаете: город или деревню?", "What do you prefer: a city or a village?", ["предпочитаю"], "Я предпочитаю тихий городок",
              context: "She points to a quiet street outside the window.", nudge: "Say what you prefer with Я предпочитаю…", rephrase: "Я предпочитаю тихий городок.", example: "Я предпочитаю тихий городок"),
            b("ru-fam-city-q3", "Что вам не нравится в большом городе?", "What don't you like about a big city?", ["машин"], "В городе много машин",
              context: "A tram rattles past the café.", nudge: "Много + genitive plural.", rephrase: "В городе много машин.", example: "В городе много машин")
          ]),

        t("ru-fam-childhood", "Growing up", "🧒",
          "Katya asks what your childhood was like",
          "В детстве мы жили в маленьком городе. Летом мы целыми днями играли во дворе. Мама читала нам книги перед сном. Тогда мы были очень счастливы.",
          [
            p("ru-fam-child-town", "In childhood we lived in a small town", "В детстве мы жили в маленьком городе", ["детстве", "жили", "городе"],
              tip: "Жили is the imperfective past plural: we used to live. The past of жить ends in -ли for plural.", cue: "Где вы жили в детстве?", cueEnglish: "Where did you live in your childhood?",
              nudge: "В детстве мы жили…", example: "В детстве мы жили у бабушки"),
            p("ru-fam-child-play", "In summer we played in the yard all day", "Летом мы целыми днями играли во дворе", ["летом", "играли", "дворе"],
              tip: "Целыми днями is instrumental plural: all day long, day after day.", cue: "Что вы делали летом?", cueEnglish: "What did you do in summer?",
              nudge: "Летом мы играли…", example: "Зимой мы катались на санках"),
            p("ru-fam-child-mom", "Mom read us books before bed", "Мама читала нам книги перед сном", ["мама", "читала", "книги"],
              tip: "Читала is imperfective: she read regularly. Перед + instrumental: перед сном.", cue: "Что делала ваша мама вечером?", cueEnglish: "What did your mom do in the evening?",
              nudge: "Мама читала нам…", example: "Папа рассказывал нам сказки"),
            p("ru-fam-child-happy", "Back then we were very happy", "Тогда мы были очень счастливы", ["тогда", "счастливы"],
              tip: "Были счастливы: plural past of быть plus the short adjective.", cue: "Какой была ваша жизнь тогда?", cueEnglish: "What was your life like back then?",
              nudge: "Тогда мы были…", example: "Тогда всё было проще")
          ],
          [
            b("ru-fam-child-q1", "Где вы жили в детстве?", "Where did you live in your childhood?", ["городе"], "В детстве мы жили в маленьком городе",
              context: "Katya looks at an old family photo.", nudge: "В детстве мы жили в…", rephrase: "В детстве мы жили в маленьком городе.", example: "В детстве мы жили в маленьком городе"),
            b("ru-fam-child-q2", "Что вы делали летом?", "What did you do in summer?", ["играли"], "Летом мы целыми днями играли во дворе",
              context: "She laughs, remembering her own summers.", nudge: "Летом мы играли…", rephrase: "Летом мы целыми днями играли во дворе.", example: "Летом мы целыми днями играли во дворе"),
            b("ru-fam-child-q3", "Что делала ваша мама вечером?", "What did your mom do in the evening?", ["книги"], "Мама читала нам книги перед сном",
              context: "The lamp on the table glows warmly.", nudge: "Мама читала нам…", rephrase: "Мама читала нам книги перед сном.", example: "Мама читала нам книги перед сном")
          ]),

        t("ru-fam-community", "Community", "🤝",
          "Katya asks how you help where you live",
          "Я помогаю в благотворительной столовой. Я хожу в районный клуб. Соседи организуют праздник во дворе. Мне нравится быть волонтёром.",
          [
            p("ru-fam-comm-kitchen", "I help at the charity kitchen", "Я помогаю в благотворительной столовой", ["помогаю", "столовой"],
              tip: "В + prepositional feminine ends in -ой: в столовой.", cue: "Вы помогаете кому-нибудь в своём районе?", cueEnglish: "Do you help anyone in your neighborhood?",
              nudge: "Я помогаю в…", example: "Я помогаю в библиотеке"),
            p("ru-fam-comm-club", "I go to the neighborhood club", "Я хожу в районный клуб", ["хожу", "клуб"],
              tip: "Ходить в + accusative: a regular trip somewhere. Хожу is the я form of ходить.", cue: "Вы ходите в какой-нибудь клуб?", cueEnglish: "Do you go to any club?",
              nudge: "Я хожу в…", example: "Я хожу в спортивный клуб"),
            p("ru-fam-comm-party", "The neighbors organize a party in the yard", "Соседи организуют праздник во дворе", ["соседи", "организуют", "праздник"],
              tip: "Во дворе: во is в before a tricky consonant group.", cue: "У вас в районе бывают праздники?", cueEnglish: "Are there parties in your neighborhood?",
              nudge: "Соседи организуют…", example: "Соседи убирают двор вместе"),
            p("ru-fam-comm-volunteer", "I like being a volunteer", "Мне нравится быть волонтёром", ["нравится", "волонтером"],
              tip: "Быть + instrumental: быть волонтёром. Мне нравится + infinitive.", cue: "Вам нравится волонтёрство?", cueEnglish: "Do you like volunteering?",
              nudge: "Мне нравится быть…", example: "Мне нравится быть частью команды")
          ],
          [
            b("ru-fam-comm-q1", "Вы чем-нибудь помогаете в своём районе?", "Do you help with anything in your neighborhood?", ["помогаю", "хожу"], "Я помогаю в благотворительной столовой, or Я хожу в районный клуб",
              context: "Katya stirs her tea and waits for your answer.", nudge: "Я помогаю… or Я хожу…", rephrase: "Я помогаю в благотворительной столовой.", example: "Я хожу в районный клуб"),
            b("ru-fam-comm-q2", "У вас в районе бывают праздники?", "Are there parties in your neighborhood?", ["соседи"], "Соседи организуют праздник во дворе",
              context: "Children's voices drift in from the yard.", nudge: "Соседи организуют…", rephrase: "Соседи организуют праздник во дворе.", example: "Соседи организуют праздник во дворе"),
            b("ru-fam-comm-q3", "Вам нравится волонтёрство?", "Do you like volunteering?", ["волонтером"], "Мне нравится быть волонтёром",
              context: "She shows you a volunteer's badge.", nudge: "Мне нравится быть…", rephrase: "Мне нравится быть волонтёром.", example: "Мне нравится быть волонтёром")
          ]),

        t("ru-fam-social", "Social life", "👥",
          "Katya asks how you treat people and what matters socially",
          "Друзья здороваются за руку. Со старшими нужно говорить на «вы». У меня хорошие отношения с соседями. Я часто разговариваю с незнакомыми людьми.",
          [
            p("ru-fam-social-greet", "Friends greet each other with a handshake", "Друзья здороваются за руку", ["друзья", "здороваются", "руку"],
              tip: "Здороваться за руку: to shake hands. Здороваться takes -ся and is used for greeting each other.", cue: "Как здороваются ваши друзья?", cueEnglish: "How do your friends greet each other?",
              nudge: "Друзья здороваются за…", example: "Подруги целуются при встрече"),
            p("ru-fam-social-formal", "With elders you should say «вы»", "Со старшими нужно говорить на «вы»", ["старшими", "говорить", "вы"],
              tip: "Use вы with strangers, shopkeepers and elders; ты with friends, family and children.", cue: "Как нужно говорить со старшими?", cueEnglish: "How should you speak with older people?",
              nudge: "Со старшими нужно говорить на…", example: "С друзьями мы говорим на «ты»"),
            p("ru-fam-social-neighbors", "I have good relations with my neighbors", "У меня хорошие отношения с соседями", ["отношения", "соседями"],
              tip: "С + instrumental plural: с соседями.", cue: "Вы ладите с соседями?", cueEnglish: "Do you get along with your neighbors?",
              nudge: "У меня хорошие отношения с…", example: "У меня хорошие отношения с коллегами"),
            p("ru-fam-social-strangers", "I often talk with strangers", "Я часто разговариваю с незнакомыми людьми", ["разговариваю", "незнакомыми"],
              tip: "Instrumental plural: с незнакомыми людьми.", cue: "Вы разговариваете с незнакомыми людьми?", cueEnglish: "Do you talk with strangers?",
              nudge: "Я часто разговариваю с…", example: "Я люблю разговаривать с людьми")
          ],
          [
            b("ru-fam-social-q1", "Как здороваются ваши друзья?", "How do your friends greet each other?", ["руку"], "Друзья здороваются за руку",
              context: "Katya greets a passing friend with a smile.", nudge: "Друзья здороваются за…", rephrase: "Друзья здороваются за руку.", example: "Друзья здороваются за руку"),
            b("ru-fam-social-q2", "Как нужно говорить со старшими?", "How should you speak with older people?", ["вы"], "Со старшими нужно говорить на «вы»",
              context: "An older neighbor walks by and nods.", nudge: "Say на «вы».", rephrase: "Со старшими нужно говорить на «вы».", example: "Со старшими нужно говорить на «вы»"),
            b("ru-fam-social-q3", "Вы ладите с соседями?", "Do you get along with your neighbors?", ["отношения"], "У меня хорошие отношения с соседями",
              context: "She waves at a neighbor across the street.", nudge: "У меня хорошие отношения с…", rephrase: "У меня хорошие отношения с соседями.", example: "У меня хорошие отношения с соседями")
          ]),

        // MARK: Core grammar used across the units

        t("ru-gram-identity", "Is, are and have: no verb", "🔁",
          "Katya asks who people are and what you have",
          "Мой брат — студент. Здесь очень красиво. У меня есть собака. У меня нет машины.",
          [
            p("ru-gram-identity-brother", "My brother is a student", "Мой брат — студент", ["брат", "студент"],
              tip: "There is no word for am, is or are in the present. You say just Мой брат — студент.", cue: "Чем занимается ваш брат?", cueEnglish: "What does your brother do?",
              nudge: "Two nouns side by side, no verb.", example: "Моя сестра — врач"),
            p("ru-gram-identity-here", "It is very beautiful here", "Здесь очень красиво", ["здесь", "красиво"],
              tip: "Again no verb: Здесь красиво. A short adverb describes a place or situation.", cue: "Как вам здесь?", cueEnglish: "How do you like it here?",
              nudge: "Здесь очень…", example: "Сегодня очень тепло"),
            p("ru-gram-identity-dog", "I have a dog", "У меня есть собака", ["меня", "есть", "собака"],
              tip: "У меня есть + nominative says I have. The thing you have stays in the nominative.", cue: "У вас есть домашнее животное?", cueEnglish: "Do you have a pet?",
              nudge: "У меня есть…", example: "У меня есть младший брат"),
            p("ru-gram-identity-nocar", "I don't have a car", "У меня нет машины", ["нет", "машины"],
              tip: "Нет takes the genitive: нет машины. Compare У меня есть машина.", cue: "У вас есть машина?", cueEnglish: "Do you have a car?",
              nudge: "У меня нет + genitive.", example: "У меня нет времени")
          ],
          [
            b("ru-gram-identity-q1", "Чем занимается ваш брат?", "What does your brother do?", ["студент"], "Мой брат — студент",
              context: "Katya shows a photo of her family.", nudge: "Мой брат — and the job, with no verb.", rephrase: "Мой брат — студент.", example: "Мой брат — студент"),
            b("ru-gram-identity-q2", "Как вам здесь?", "How do you like it here?", ["красиво"], "Здесь очень красиво",
              context: "You stand on a terrace above the river.", nudge: "Здесь очень…", rephrase: "Здесь очень красиво.", example: "Здесь очень красиво"),
            b("ru-gram-identity-q3", "У вас есть домашнее животное?", "Do you have a pet?", ["собака"], "У меня есть собака",
              context: "A neighbor's dog trots past.", nudge: "У меня есть…", rephrase: "У меня есть собака.", example: "У меня есть собака")
          ]),

        t("ru-gram-past", "Past: perfective or imperfective", "🕰️",
          "Katya asks what happened and what used to happen",
          "Вчера весь день шёл дождь. Мы читали эту книгу всю неделю. Наконец мы прочитали эту книгу. Бабушка каждое воскресенье пекла пирожки.",
          [
            p("ru-gram-past-rain", "It rained all day yesterday", "Вчера весь день шёл дождь", ["вчера", "шел", "дождь"],
              tip: "Imperfective past (шёл) shows a process that lasted. Шёл is masculine because дождь is masculine.", cue: "Какая вчера была погода?", cueEnglish: "What was the weather like yesterday?",
              nudge: "Вчера весь день шёл…", example: "Вчера весь день шёл снег"),
            p("ru-gram-past-reading", "We read this book all week", "Мы читали эту книгу всю неделю", ["читали", "неделю"],
              tip: "Imperfective читали: the activity, with no result implied. Всю неделю is accusative of duration.", cue: "Как долго вы читали эту книгу?", cueEnglish: "How long did you read this book?",
              nudge: "Мы читали… всю неделю.", example: "Мы смотрели фильм два часа"),
            p("ru-gram-past-finished", "We finally finished reading this book", "Наконец мы прочитали эту книгу", ["наконец", "прочитали"],
              tip: "Perfective прочитали (with the prefix про-) shows a finished result: we read it to the end.", cue: "Вы дочитали эту книгу?", cueEnglish: "Did you finish this book?",
              nudge: "Наконец мы про-читали…", example: "Мы уже написали письмо"),
            p("ru-gram-past-grandma", "Grandma baked pies every Sunday", "Бабушка каждое воскресенье пекла пирожки", ["бабушка", "пекла", "пирожки"],
              tip: "Imperfective for repeated past habits. Каждое воскресенье is a signal for it.", cue: "Что делала ваша бабушка по воскресеньям?", cueEnglish: "What did your grandmother do on Sundays?",
              nudge: "Бабушка каждое воскресенье пекла…", example: "Дедушка каждое утро читал газету")
          ],
          [
            b("ru-gram-past-q1", "Какая вчера была погода?", "What was the weather like yesterday?", ["дождь"], "Вчера весь день шёл дождь",
              context: "Katya shakes the rain off her umbrella.", nudge: "Вчера весь день шёл…", rephrase: "Вчера весь день шёл дождь.", example: "Вчера весь день шёл дождь"),
            b("ru-gram-past-q2", "Как долго вы читали эту книгу?", "How long did you read this book?", ["неделю"], "Мы читали эту книгу всю неделю",
              context: "She holds up a thick novel.", nudge: "Мы читали… всю неделю.", rephrase: "Мы читали эту книгу всю неделю.", example: "Мы читали эту книгу всю неделю"),
            b("ru-gram-past-q3", "Что делала ваша бабушка по воскресеньям?", "What did your grandmother do on Sundays?", ["пирожки"], "Бабушка каждое воскресенье пекла пирожки",
              context: "A warm smell of baking fills the kitchen.", nudge: "Бабушка каждое воскресенье пекла…", rephrase: "Бабушка каждое воскресенье пекла пирожки.", example: "Бабушка каждое воскресенье пекла пирожки")
          ]),

        t("ru-gram-pron", "Me, to me, with me", "👉",
          "Katya asks who knows you, who calls you and who goes with you",
          "Они хорошо меня знают. Друзья часто звонят мне. Сестра пойдёт со мной в кино. Мне нравится эта песня.",
          [
            p("ru-gram-pron-know", "They know me well", "Они хорошо меня знают", ["меня", "знают"],
              tip: "Меня is the accusative of я: the person who is known. Знать + accusative.", cue: "Ваши соседи вас знают?", cueEnglish: "Do your neighbors know you?",
              nudge: "Они хорошо меня…", example: "Мама видит меня каждый день"),
            p("ru-gram-pron-call", "My friends often call me", "Друзья часто звонят мне", ["друзья", "звонят", "мне"],
              tip: "Звонить takes the dative: мне, тебе, ему, ей, нам, вам, им.", cue: "Вам часто звонят друзья?", cueEnglish: "Do your friends call you often?",
              nudge: "Друзья часто звонят…", example: "Я часто звоню ей"),
            p("ru-gram-pron-with", "My sister will go to the movies with me", "Сестра пойдёт со мной в кино", ["со", "мной", "кино"],
              tip: "С + instrumental: со мной, с тобой, с ним, с ней, с нами, с вами, с ними. It is со before мной.", cue: "Кто пойдёт с вами в кино?", cueEnglish: "Who is going to the movies with you?",
              nudge: "Сестра пойдёт со… в кино.", example: "Подруга пойдёт с нами"),
            p("ru-gram-pron-like", "I like this song", "Мне нравится эта песня", ["мне", "нравится", "песня"],
              tip: "Нравиться takes the dative of the person: мне нравится. The thing liked is the subject.", cue: "Вам нравится эта песня?", cueEnglish: "Do you like this song?",
              nudge: "Мне нравится…", example: "Нам нравится этот город")
          ],
          [
            b("ru-gram-pron-q1", "Ваши соседи вас знают?", "Do your neighbors know you?", ["меня"], "Они хорошо меня знают",
              context: "Katya nods to a neighbor in the doorway.", nudge: "Они хорошо… меня.", rephrase: "Они хорошо меня знают.", example: "Они хорошо меня знают"),
            b("ru-gram-pron-q2", "Вам часто звонят друзья?", "Do your friends call you often?", ["мне"], "Друзья часто звонят мне",
              context: "Her phone buzzes on the table.", nudge: "Звонят… мне.", rephrase: "Друзья часто звонят мне.", example: "Друзья часто звонят мне"),
            b("ru-gram-pron-q3", "Кто пойдёт с вами в кино?", "Who is going to the movies with you?", ["мной"], "Сестра пойдёт со мной в кино",
              context: "She points at a poster on the wall.", nudge: "Сестра пойдёт со… в кино.", rephrase: "Сестра пойдёт со мной в кино.", example: "Сестра пойдёт со мной в кино")
          ]),

        t("ru-gram-pofor", "Prepositions and cases", "🏷️",
          "Katya asks where people work, why you stayed home and why you made it",
          "Мой брат работает на заводе, а сестра в банке. Этот подарок для вас. Из-за дождя мы остались дома. Благодаря вам мы успели на поезд.",
          [
            p("ru-gram-pofor-work", "My brother works at a factory and my sister at a bank", "Мой брат работает на заводе, а сестра в банке", ["заводе", "банке"],
              tip: "Both в and на take the prepositional for location, but each place has its own habit: на заводе, на почте, в банке, в школе.", cue: "Где работают ваши брат и сестра?", cueEnglish: "Where do your brother and sister work?",
              nudge: "На заводе… в банке.", example: "Я работаю на почте"),
            p("ru-gram-pofor-gift", "This gift is for you", "Этот подарок для вас", ["подарок", "для", "вас"],
              tip: "Для + genitive: для вас, для меня, для него.", cue: "Для кого этот подарок?", cueEnglish: "Who is this gift for?",
              nudge: "Этот подарок для…", example: "Эти цветы для мамы"),
            p("ru-gram-pofor-reason", "Because of the rain we stayed home", "Из-за дождя мы остались дома", ["дождя", "остались", "дома"],
              tip: "Из-за + genitive gives a reason, often a bad one: из-за дождя, из-за пробок.", cue: "Почему вы остались дома?", cueEnglish: "Why did you stay home?",
              nudge: "Из-за… мы остались дома.", example: "Из-за пробок мы опоздали"),
            p("ru-gram-pofor-thanks", "Thanks to you we made the train", "Благодаря вам мы успели на поезд", ["благодаря", "вам", "поезд"],
              tip: "Благодаря + dative gives a good reason: благодаря вам, благодаря помощи.", cue: "Как вы успели на поезд?", cueEnglish: "How did you make the train?",
              nudge: "Благодаря… мы успели.", example: "Благодаря помощи мы закончили рано")
          ],
          [
            b("ru-gram-pofor-q1", "Где работают ваши брат и сестра?", "Where do your brother and sister work?", ["заводе", "банке"], "Мой брат работает на заводе, а сестра в банке",
              context: "Katya points at a factory chimney in the distance.", nudge: "На заводе… в банке.", rephrase: "Мой брат работает на заводе, а сестра в банке.", example: "Мой брат работает на заводе, а сестра в банке"),
            b("ru-gram-pofor-q2", "Почему вы остались дома?", "Why did you stay home?", ["дождя"], "Из-за дождя мы остались дома",
              context: "Rain taps on the window.", nudge: "Из-за + genitive.", rephrase: "Из-за дождя мы остались дома.", example: "Из-за дождя мы остались дома"),
            b("ru-gram-pofor-q3", "Как вы успели на поезд?", "How did you make the train?", ["благодаря"], "Благодаря вам мы успели на поезд",
              context: "A train whistle sounds from the station.", nudge: "Благодаря + dative.", rephrase: "Благодаря вам мы успели на поезд.", example: "Благодаря вам мы успели на поезд")
          ]),

        t("ru-gram-compare", "Better than: comparing", "⚖️",
          "Katya asks you to compare trains, books and cities",
          "Поезд быстрее, чем автобус. Эта книга лучше, чем фильм. Зимой в Сибири холоднее, чем в Москве. Это самый красивый город в стране.",
          [
            p("ru-gram-compare-train", "The train is faster than the bus", "Поезд быстрее, чем автобус", ["поезд", "быстрее", "автобус"],
              tip: "Быстрее is the comparative of быстро. Чем is followed by the nominative: чем автобус.", cue: "Как вы думаете: на чём ехать быстрее?", cueEnglish: "What do you think is the faster way to travel?",
              nudge: "Поезд быстрее, чем…", example: "Самолёт быстрее, чем поезд"),
            p("ru-gram-compare-book", "This book is better than the movie", "Эта книга лучше, чем фильм", ["книга", "лучше", "фильм"],
              tip: "Лучше is the comparative of хороший and хорошо. Хуже is worse.", cue: "Что вам больше нравится: книга или фильм?", cueEnglish: "Which do you like more: the book or the movie?",
              nudge: "Эта книга лучше, чем…", example: "Эта еда хуже, чем вчера"),
            p("ru-gram-compare-cold", "In winter it's colder in Siberia than in Moscow", "Зимой в Сибири холоднее, чем в Москве", ["зимой", "холоднее"],
              tip: "Холоднее is the comparative of холодно. Both places take в + prepositional.", cue: "Где зимой холоднее: в Сибири или в Москве?", cueEnglish: "Where is it colder in winter: Siberia or Moscow?",
              nudge: "Зимой в Сибири холоднее, чем…", example: "Летом в Сочи теплее, чем в Москве"),
            p("ru-gram-compare-best", "This is the most beautiful city in the country", "Это самый красивый город в стране", ["самый", "красивый", "город"],
              tip: "Самый + adjective makes the superlative and agrees with the noun: самая красивая улица.", cue: "Что вы скажете об этом городе?", cueEnglish: "What can you say about this city?",
              nudge: "Это самый красивый…", example: "Это самая длинная река в мире")
          ],
          [
            b("ru-gram-compare-q1", "Как вы думаете: на чём ехать быстрее?", "What do you think is the faster way to travel?", ["быстрее+чем"], "Поезд быстрее, чем автобус",
              context: "Katya checks the departure board.", nudge: "Поезд быстрее, чем…", rephrase: "Поезд быстрее, чем автобус.", example: "Поезд быстрее, чем автобус"),
            b("ru-gram-compare-q2", "Что вам больше нравится: книга или фильм?", "Which do you like more: the book or the movie?", ["лучше"], "Эта книга лучше, чем фильм",
              context: "She holds a paperback and a cinema ticket.", nudge: "Эта книга лучше, чем…", rephrase: "Эта книга лучше, чем фильм.", example: "Эта книга лучше, чем фильм"),
            b("ru-gram-compare-q3", "Что вы скажете об этом городе?", "What can you say about this city?", ["самый"], "Это самый красивый город в стране",
              context: "The old town glows in the evening light.", nudge: "Это самый красивый…", rephrase: "Это самый красивый город в стране.", example: "Это самый красивый город в стране")
          ]),

        t("ru-gram-cond", "Would: conditional with бы", "🔀",
          "Katya asks what you would do and how you would ask politely",
          "Если бы у нас было время, мы бы поехали в Сибирь. Мне бы хотелось жить у моря. Вы не могли бы мне помочь? Было бы здорово поехать на море.",
          [
            p("ru-gram-cond-time", "If we had time, we would go to Siberia", "Если бы у нас было время, мы бы поехали в Сибирь", ["если", "было", "поехали"],
              tip: "Если бы + past form, … бы + past form. Бы never changes. The verb stays in the past for both clauses.", cue: "Что бы вы сделали, если бы у вас было время?", cueEnglish: "What would you do if you had time?",
              nudge: "Если бы у нас было время, мы бы…", example: "Если бы шёл дождь, мы бы остались дома"),
            p("ru-gram-cond-sea", "I would like to live by the sea", "Мне бы хотелось жить у моря", ["хотелось", "моря"],
              tip: "Мне бы хотелось + infinitive is a soft, neutral way to say I would like. It is the same for everyone.", cue: "Где вам хотелось бы жить?", cueEnglish: "Where would you like to live?",
              nudge: "Мне бы хотелось жить у…", example: "Мне бы хотелось поехать в горы"),
            p("ru-gram-cond-help", "Could you help me?", "Вы не могли бы мне помочь?", ["могли", "помочь"],
              tip: "Вы не могли бы…? is the polite request. The бы softens it.", cue: "Как вы вежливо попросите о помощи?", cueEnglish: "How would you politely ask for help?",
              nudge: "Вы не могли бы…", example: "Вы не могли бы повторить?"),
            p("ru-gram-cond-great", "It would be great to go to the seaside", "Было бы здорово поехать на море", ["было", "здорово", "море"],
              tip: "Было бы здорово + infinitive: it would be great to…", cue: "Что бы вы хотели в отпуске?", cueEnglish: "What would you want on vacation?",
              nudge: "Было бы здорово…", example: "Было бы здорово жить рядом с парком")
          ],
          [
            b("ru-gram-cond-q1", "Что бы вы сделали, если бы у вас было время?", "What would you do if you had time?", ["поехали", "сибирь"], "Если бы у нас было время, мы бы поехали в Сибирь",
              context: "Katya spreads a map of Russia on the table.", nudge: "Если бы у нас было время, мы бы…", rephrase: "Если бы у нас было время, мы бы поехали в Сибирь.", example: "Если бы у нас было время, мы бы поехали в Сибирь"),
            b("ru-gram-cond-q2", "Где вам хотелось бы жить?", "Where would you like to live?", ["моря"], "Мне бы хотелось жить у моря",
              context: "Gulls cry over the harbor.", nudge: "Мне бы хотелось жить у…", rephrase: "Мне бы хотелось жить у моря.", example: "Мне бы хотелось жить у моря"),
            b("ru-gram-cond-q3", "Как вы вежливо попросите о помощи?", "How would you politely ask for help?", ["могли+помочь"], "Вы не могли бы мне помочь?",
              context: "A stranger carries two heavy bags nearby.", nudge: "Вы не могли бы…", rephrase: "Вы не могли бы мне помочь?", example: "Вы не могли бы мне помочь?")
          ]),

        t("ru-gram-perfect", "Done: result and perfective future", "📝",
          "Katya asks what is done and what you will finish",
          "Мы уже всё сделали. Завтра я прочитаю эту статью. Я позвоню вам, когда приеду. Поезд уже ушёл.",
          [
            p("ru-gram-perfect-done", "We have already done everything", "Мы уже всё сделали", ["уже", "сделали"],
              tip: "Perfective past (сделали) with уже shows a result that holds now. Imperfective делали only names the activity.", cue: "Как дела с проектом?", cueEnglish: "How is the project going?",
              nudge: "Мы уже всё…", example: "Мы уже поужинали"),
            p("ru-gram-perfect-tomorrow", "Tomorrow I will read this article", "Завтра я прочитаю эту статью", ["завтра", "прочитаю", "статью"],
              tip: "A perfective verb has no буду. Прочитаю is already future and means I will finish reading it. Буду читать would mean I will be reading.", cue: "Когда вы прочитаете эту статью?", cueEnglish: "When will you read this article?",
              nudge: "Завтра я про-читаю…", example: "Завтра я напишу вам письмо"),
            p("ru-gram-perfect-call", "I will call you when I arrive", "Я позвоню вам, когда приеду", ["позвоню", "приеду"],
              tip: "After когда about the future, Russian uses the perfective future in both clauses: позвоню, приеду.", cue: "Когда вы мне позвоните?", cueEnglish: "When will you call me?",
              nudge: "Я позвоню вам, когда…", example: "Я скажу вам, когда решу"),
            p("ru-gram-perfect-train", "The train has already left", "Поезд уже ушёл", ["поезд", "уже", "ушел"],
              tip: "Ушёл is a perfective past: the result is that the train is gone. Compare шёл, which is imperfective.", cue: "Вы успели на поезд?", cueEnglish: "Did you make the train?",
              nudge: "Поезд уже…", example: "Автобус уже пришёл")
          ],
          [
            b("ru-gram-perfect-q1", "Как дела с проектом?", "How is the project going?", ["сделали"], "Мы уже всё сделали",
              context: "Katya looks over a stack of papers.", nudge: "Мы уже всё…", rephrase: "Мы уже всё сделали.", example: "Мы уже всё сделали"),
            b("ru-gram-perfect-q2", "Когда вы прочитаете эту статью?", "When will you read this article?", ["завтра"], "Завтра я прочитаю эту статью",
              context: "She slides a printed article across the table.", nudge: "Завтра я про-читаю…", rephrase: "Завтра я прочитаю эту статью.", example: "Завтра я прочитаю эту статью"),
            b("ru-gram-perfect-q3", "Когда вы мне позвоните?", "When will you call me?", ["позвоню"], "Я позвоню вам, когда приеду",
              context: "You are about to catch a train.", nudge: "Я позвоню вам, когда…", rephrase: "Я позвоню вам, когда приеду.", example: "Я позвоню вам, когда приеду")
          ]),

        t("ru-gram-relative", "Relative clauses with который", "🔗",
          "Katya asks about the people and things you mention",
          "Это девушка, которая живёт рядом. Вот книга, которую я читаю. Это дом, в котором мы жили. Люди, с которыми мы работаем, очень добрые.",
          [
            p("ru-gram-relative-girl", "This is the girl who lives nearby", "Это девушка, которая живёт рядом", ["девушка", "которая", "живет"],
              tip: "Который agrees with the noun it replaces in gender and number: девушка is feminine, so которая. The case follows its role in the clause: here it is the subject, so nominative.", cue: "Кто эта девушка?", cueEnglish: "Who is this girl?",
              nudge: "Это девушка, которая…", example: "Это человек, который работает здесь"),
            p("ru-gram-relative-book", "Here is the book I am reading", "Вот книга, которую я читаю", ["книга", "которую", "читаю"],
              tip: "Книга is feminine, and the book is what I read, so it is the object: accusative которую.", cue: "Какую книгу вы читаете?", cueEnglish: "Which book are you reading?",
              nudge: "Вот книга, которую…", example: "Вот фильм, который я люблю"),
            p("ru-gram-relative-house", "This is the house where we lived", "Это дом, в котором мы жили", ["дом", "котором", "жили"],
              tip: "В котором: masculine prepositional, because the preposition в goes with the place. В котором = in which, so where.", cue: "Что это за дом?", cueEnglish: "What house is this?",
              nudge: "Это дом, в котором…", example: "Это школа, в которой учится мой брат"),
            p("ru-gram-relative-people", "The people we work with are very kind", "Люди, с которыми мы работаем, очень добрые", ["люди", "которыми", "работаем"],
              tip: "С + instrumental plural: с которыми. The clause goes between commas.", cue: "Какие у вас коллеги?", cueEnglish: "What are your colleagues like?",
              nudge: "Люди, с которыми…", example: "Друзья, с которыми я езжу отдыхать, живут рядом")
          ],
          [
            b("ru-gram-relative-q1", "Кто эта девушка?", "Who is this girl?", ["которая"], "Это девушка, которая живёт рядом",
              context: "Katya nods at a neighbor passing on the street.", nudge: "Это девушка, которая…", rephrase: "Это девушка, которая живёт рядом.", example: "Это девушка, которая живёт рядом"),
            b("ru-gram-relative-q2", "Какую книгу вы читаете?", "Which book are you reading?", ["которую"], "Вот книга, которую я читаю",
              context: "She picks up a bookmark from the table.", nudge: "Вот книга, которую…", rephrase: "Вот книга, которую я читаю.", example: "Вот книга, которую я читаю"),
            b("ru-gram-relative-q3", "Какие у вас коллеги?", "What are your colleagues like?", ["которыми"], "Люди, с которыми мы работаем, очень добрые",
              context: "Katya asks about your workday.", nudge: "Люди, с которыми…", rephrase: "Люди, с которыми мы работаем, очень добрые.", example: "Люди, с которыми мы работаем, очень добрые")
          ]),

        t("ru-gram-subj", "Wishes: чтобы and бы", "💭",
          "Katya asks what you want other people to do",
          "Я хочу, чтобы вы пришли. Мама просит, чтобы мы звонили чаще. Важно, чтобы все были здоровы. Хорошо бы, чтобы завтра было тепло.",
          [
            p("ru-gram-subj-want", "I want you to come", "Я хочу, чтобы вы пришли", ["хочу", "чтобы", "пришли"],
              tip: "Хотеть, чтобы + past form: the subject changes, so the verb after чтобы looks like the past tense but means a wish.", cue: "Вы хотите, чтобы мы пришли?", cueEnglish: "Do you want us to come?",
              nudge: "Я хочу, чтобы вы…", example: "Я хочу, чтобы вы остались"),
            p("ru-gram-subj-ask", "Mom asks that we call more often", "Мама просит, чтобы мы звонили чаще", ["мама", "просит", "звонили", "чаще"],
              tip: "Просить, чтобы + past form: звонили here means call, not called.", cue: "Что просит ваша мама?", cueEnglish: "What does your mom ask?",
              nudge: "Мама просит, чтобы мы…", example: "Врач советует, чтобы мы больше спали"),
            p("ru-gram-subj-important", "It is important that everyone is healthy", "Важно, чтобы все были здоровы", ["важно", "чтобы", "здоровы"],
              tip: "Важно, чтобы…: it is important that… Здоровы is the short plural adjective.", cue: "Что для вас важно?", cueEnglish: "What is important to you?",
              nudge: "Важно, чтобы все…", example: "Важно, чтобы дети были счастливы"),
            p("ru-gram-subj-nice", "It would be nice if it were warm tomorrow", "Хорошо бы, чтобы завтра было тепло", ["хорошо", "завтра", "тепло"],
              tip: "Хорошо бы, чтобы… says it would be nice if… Бы softens the wish.", cue: "Какую погоду вы бы хотели завтра?", cueEnglish: "What weather would you like tomorrow?",
              nudge: "Хорошо бы, чтобы завтра…", example: "Хорошо бы, чтобы все пришли")
          ],
          [
            b("ru-gram-subj-q1", "Вы хотите, чтобы мы пришли?", "Do you want us to come?", ["хочу"], "Я хочу, чтобы вы пришли",
              context: "Katya is planning a small party.", nudge: "Я хочу, чтобы вы…", rephrase: "Я хочу, чтобы вы пришли.", example: "Я хочу, чтобы вы пришли"),
            b("ru-gram-subj-q2", "Что просит ваша мама?", "What does your mom ask?", ["звонили"], "Мама просит, чтобы мы звонили чаще",
              context: "Your phone shows three missed calls.", nudge: "Мама просит, чтобы мы…", rephrase: "Мама просит, чтобы мы звонили чаще.", example: "Мама просит, чтобы мы звонили чаще"),
            b("ru-gram-subj-q3", "Что для вас важно?", "What is important to you?", ["здоровы"], "Важно, чтобы все были здоровы",
              context: "Katya raises her cup in a toast.", nudge: "Важно, чтобы все…", rephrase: "Важно, чтобы все были здоровы.", example: "Важно, чтобы все были здоровы")
          ]),

        t("ru-gram-passive", "Passive: закрыт and делается", "🪧",
          "Katya asks how things are closed, made and written",
          "Магазин закрыт по воскресеньям. Ужин уже приготовлен. Этот хлеб делается из ржаной муки. Эта книга написана в девятнадцатом веке.",
          [
            p("ru-gram-passive-closed", "The store is closed on Sundays", "Магазин закрыт по воскресеньям", ["магазин", "закрыт"],
              tip: "Закрыт is a short passive participle (-т). It agrees: закрыт, закрыта, закрыто, закрыты.", cue: "Что с магазином по воскресеньям?", cueEnglish: "What about the store on Sundays?",
              nudge: "Магазин… по воскресеньям.", example: "Банк открыт до шести"),
            p("ru-gram-passive-dinner", "Dinner is already prepared", "Ужин уже приготовлен", ["ужин", "приготовлен"],
              tip: "Приготовлен is the passive participle in -н, from приготовить. The result is ready now.", cue: "Ужин готов?", cueEnglish: "Is dinner ready?",
              nudge: "Ужин уже…", example: "Стол уже накрыт"),
            p("ru-gram-passive-bread", "This bread is made from rye flour", "Этот хлеб делается из ржаной муки", ["хлеб", "делается", "муки"],
              tip: "Reflexive -ся makes a passive for things: делается, готовится, продаётся. Из + genitive says what it is made of.", cue: "Из чего делается этот хлеб?", cueEnglish: "What is this bread made from?",
              nudge: "Этот хлеб делается из…", example: "Здесь продаются свежие овощи"),
            p("ru-gram-passive-book", "This book was written in the nineteenth century", "Эта книга написана в девятнадцатом веке", ["книга", "написана", "веке"],
              tip: "Написана agrees with книга (feminine). В веке: prepositional of век, ending in stressed -е.", cue: "Когда написана эта книга?", cueEnglish: "When was this book written?",
              nudge: "Эта книга написана в…", example: "Этот мост построен в прошлом веке")
          ],
          [
            b("ru-gram-passive-q1", "Что с магазином по воскресеньям?", "What about the store on Sundays?", ["закрыт"], "Магазин закрыт по воскресеньям",
              context: "Katya stops in front of a dark shop window.", nudge: "Магазин… по воскресеньям.", rephrase: "Магазин закрыт по воскресеньям.", example: "Магазин закрыт по воскресеньям"),
            b("ru-gram-passive-q2", "Из чего делается этот хлеб?", "What is this bread made from?", ["муки"], "Этот хлеб делается из ржаной муки",
              context: "A warm loaf sits on the counter.", nudge: "Этот хлеб делается из…", rephrase: "Этот хлеб делается из ржаной муки.", example: "Этот хлеб делается из ржаной муки"),
            b("ru-gram-passive-q3", "Когда написана эта книга?", "When was this book written?", ["веке"], "Эта книга написана в девятнадцатом веке",
              context: "She opens an old edition with yellowed pages.", nudge: "Эта книга написана в…", rephrase: "Эта книга написана в девятнадцатом веке.", example: "Эта книга написана в девятнадцатом веке")
          ]),

        // MARK: Language and culture (lang)

        t("ru-lang-world", "Russian in the world", "🌍",
          "Katya asks where Russian is spoken and where its words come from",
          "На русском языке говорят во многих странах. Многие слова пришли из французского и немецкого языков. У каждого региона свой акцент. Русский язык пишется кириллицей.",
          [
            p("ru-lang-world-countries", "Russian is spoken in many countries", "На русском языке говорят во многих странах", ["русском", "говорят", "странах"],
              tip: "На русском языке: in Russian. Говорят (they speak) is used without a subject, like English they say.", cue: "Где говорят по-русски?", cueEnglish: "Where do people speak Russian?",
              nudge: "На русском языке говорят во…", example: "На английском говорят по всему миру"),
            p("ru-lang-world-french", "Many words came from French and German", "Многие слова пришли из французского и немецкого языков", ["слова", "пришли", "французского"],
              tip: "Пришли из + genitive: came from. Слова is the plural of слово.", cue: "Откуда пришли многие слова?", cueEnglish: "Where did many words come from?",
              nudge: "Многие слова пришли из…", example: "Слово «шоколад» пришло из другого языка"),
            p("ru-lang-world-accent", "Every region has its own accent", "У каждого региона свой акцент", ["региона", "акцент"],
              tip: "У + genitive says who has something: у каждого региона. Свой agrees with акцент.", cue: "Все говорят одинаково?", cueEnglish: "Does everyone speak the same?",
              nudge: "У каждого региона свой…", example: "У каждого города свой характер"),
            p("ru-lang-world-script", "Russian is written in Cyrillic", "Русский язык пишется кириллицей", ["русский", "кириллицей"],
              tip: "Пишется is a reflexive passive. Кириллицей is instrumental: with Cyrillic.", cue: "Каким алфавитом пишут по-русски?", cueEnglish: "What alphabet is Russian written in?",
              nudge: "Русский язык пишется…", example: "Китайский язык пишется иероглифами")
          ],
          [
            b("ru-lang-world-q1", "Где говорят по-русски?", "Where do people speak Russian?", ["странах"], "На русском языке говорят во многих странах",
              context: "Katya points to a globe on the shelf.", nudge: "На русском языке говорят во…", rephrase: "На русском языке говорят во многих странах.", example: "На русском языке говорят во многих странах"),
            b("ru-lang-world-q2", "Откуда пришли многие слова?", "Where did many words come from?", ["французского"], "Многие слова пришли из французского и немецкого языков",
              context: "She opens a dictionary on the table.", nudge: "Многие слова пришли из…", rephrase: "Многие слова пришли из французского и немецкого языков.", example: "Многие слова пришли из французского и немецкого языков"),
            b("ru-lang-world-q3", "Все говорят одинаково?", "Does everyone speak the same?", ["акцент"], "У каждого региона свой акцент",
              context: "A radio plays two different regional voices.", nudge: "У каждого региона свой…", rephrase: "У каждого региона свой акцент.", example: "У каждого региона свой акцент")
          ]),

        t("ru-lang-customs", "Customs and celebrations", "🎊",
          "Katya asks which holidays you celebrate",
          "Новый год отмечают тридцать первого декабря. На Новый год на столе всегда салат оливье. Мне больше всего нравится Масленица. Моя семья печёт блины.",
          [
            p("ru-lang-customs-newyear", "New Year is celebrated on the thirty-first of December", "Новый год отмечают тридцать первого декабря", ["новый", "отмечают", "декабря"],
              tip: "Dates use the neuter ordinal in the genitive plus the month in the genitive: тридцать первого декабря. Отмечают means they celebrate.", cue: "Когда отмечают Новый год?", cueEnglish: "When do people celebrate New Year?",
              nudge: "Новый год отмечают… декабря.", example: "Восьмого марта отмечают Женский день"),
            p("ru-lang-customs-table", "On New Year there is always olivier salad on the table", "На Новый год на столе всегда салат оливье", ["столе", "салат", "оливье"],
              tip: "На столе: on the table, prepositional of стол. The word оливье never changes.", cue: "Что едят на Новый год?", cueEnglish: "What do people eat at New Year?",
              nudge: "На Новый год на столе всегда…", example: "На Пасху на столе всегда кулич"),
            p("ru-lang-customs-maslenitsa", "I like Maslenitsa best of all", "Мне больше всего нравится Масленица", ["больше", "нравится", "масленица"],
              tip: "Больше всего means most of all. Масленица is the spring festival before Lent, with blini.", cue: "Какой ваш любимый праздник?", cueEnglish: "What is your favorite holiday?",
              nudge: "Мне больше всего нравится…", example: "Мне больше всего нравится зима"),
            p("ru-lang-customs-blini", "My family bakes blini", "Моя семья печёт блины", ["семья", "печет", "блины"],
              tip: "Печь is irregular: пеку, печёшь, печёт, печём, печёте, пекут.", cue: "Что готовит ваша семья на Масленицу?", cueEnglish: "What does your family make for Maslenitsa?",
              nudge: "Моя семья печёт…", example: "Моя мама печёт пирог")
          ],
          [
            b("ru-lang-customs-q1", "Когда отмечают Новый год?", "When do people celebrate New Year?", ["декабря"], "Новый год отмечают тридцать первого декабря",
              context: "A string of lights hangs across the window.", nudge: "Новый год отмечают… декабря.", rephrase: "Новый год отмечают тридцать первого декабря.", example: "Новый год отмечают тридцать первого декабря"),
            b("ru-lang-customs-q2", "Что едят на Новый год?", "What do people eat at New Year?", ["оливье"], "На Новый год на столе всегда салат оливье",
              context: "Katya sets out bowls and plates.", nudge: "На Новый год на столе всегда…", rephrase: "На Новый год на столе всегда салат оливье.", example: "На Новый год на столе всегда салат оливье"),
            b("ru-lang-customs-q3", "Какой ваш любимый праздник?", "What is your favorite holiday?", ["масленица"], "Мне больше всего нравится Масленица",
              context: "She flips a thin pancake in the pan.", nudge: "Мне больше всего нравится…", rephrase: "Мне больше всего нравится Масленица.", example: "Мне больше всего нравится Масленица")
          ]),

        t("ru-lang-register", "Formal or casual", "🗣️",
          "Katya asks you to switch from casual to polite and back",
          "Извините, вы не подскажете, как пройти к вокзалу? Добрый день, у вас есть свежий хлеб? Привет, как дела? Большое вам спасибо за помощь.",
          [
            p("ru-lang-reg-directions", "Excuse me, could you tell me how to get to the station?", "Извините, вы не подскажете, как пройти к вокзалу?", ["извините", "подскажете", "вокзалу"],
              tip: "Вы не подскажете…? is the polite way to ask a stranger. Идти к + dative: к вокзалу.", cue: "Как вы спросите дорогу у прохожего?", cueEnglish: "How do you ask a passer-by for directions?",
              nudge: "Извините, вы не…", example: "Извините, вы не знаете, где аптека?"),
            p("ru-lang-reg-shop", "Good afternoon, do you have fresh bread?", "Добрый день, у вас есть свежий хлеб?", ["добрый", "день", "хлеб"],
              tip: "With a shopkeeper use вы: у вас есть? Добрый день is the polite greeting for the daytime.", cue: "Здравствуйте, чем могу помочь?", cueEnglish: "Hello, how can I help?",
              nudge: "Добрый день, у вас есть…", example: "Добрый вечер, у вас есть столик?"),
            p("ru-lang-reg-friend", "Hi, how are you?", "Привет, как дела?", ["привет", "дела"],
              tip: "Привет and ты go with friends and peers. With strangers say Здравствуйте and вы.", cue: "Вот идёт ваш друг. Что вы ему скажете?", cueEnglish: "Your friend is coming. What do you say to him?",
              nudge: "Привет, как…", example: "Привет, как ты?"),
            p("ru-lang-reg-thanks", "Thank you very much for your help", "Большое вам спасибо за помощь", ["большое", "спасибо", "помощь"],
              tip: "Большое спасибо is warm. Adding вам makes it personal and polite. За + accusative: за помощь.", cue: "Продавец нашёл вам нужную вещь. Что вы скажете?", cueEnglish: "The seller found what you needed. What do you say?",
              nudge: "Большое вам… за помощь.", example: "Большое спасибо за совет")
          ],
          [
            b("ru-lang-reg-q1", "Как вы спросите дорогу у прохожего?", "How do you ask a passer-by for directions?", ["подскажете"], "Извините, вы не подскажете, как пройти к вокзалу?",
              context: "You are lost near a busy square.", nudge: "Извините, вы не…", rephrase: "Извините, вы не подскажете, как пройти к вокзалу?", example: "Извините, вы не подскажете, как пройти к вокзалу?"),
            b("ru-lang-reg-q2", "Здравствуйте, чем могу помочь?", "Hello, how can I help?", ["хлеб"], "Добрый день, у вас есть свежий хлеб?",
              context: "Katya plays the baker behind a counter.", nudge: "Добрый день, у вас есть…", rephrase: "Добрый день, у вас есть свежий хлеб?", example: "Добрый день, у вас есть свежий хлеб?"),
            b("ru-lang-reg-q3", "Привет! Как жизнь?", "Hi! How's life?", ["дела"], "Привет, как дела?",
              context: "Now Katya is your friend, so the tone is casual.", nudge: "Привет, как…", rephrase: "Привет, как дела?", example: "Привет, как дела?")
          ]),

        // MARK: Art and creativity (art)

        t("ru-art-visual", "Paintings and murals", "🎨",
          "Katya shows you a painting and asks what it means",
          "Эта картина рассказывает об истории города. Художник использует яркие цвета. Меня впечатляют детали. Искусство отражает жизнь людей.",
          [
            p("ru-art-visual-story", "This painting tells about the history of the city", "Эта картина рассказывает об истории города", ["картина", "рассказывает", "истории"],
              tip: "Рассказывать о/об + prepositional: об истории (об before a vowel).", cue: "О чём эта картина?", cueEnglish: "What is this painting about?",
              nudge: "Эта картина рассказывает об…", example: "Эта картина рассказывает о зиме"),
            p("ru-art-visual-colors", "The artist uses bright colors", "Художник использует яркие цвета", ["художник", "использует", "яркие"],
              tip: "Цвета is the plural of цвет. Яркие agrees with it.", cue: "Какие цвета использует художник?", cueEnglish: "What colors does the artist use?",
              nudge: "Художник использует яркие…", example: "Художник использует тёмные тона"),
            p("ru-art-visual-detail", "The details impress me", "Меня впечатляют детали", ["впечатляют", "детали"],
              tip: "Впечатлять works with the thing as subject and the person in the accusative: меня впечатляют детали. Plural subject, plural verb.", cue: "Что вы думаете об этой работе?", cueEnglish: "What do you think of this work?",
              nudge: "Меня впечатляют…", example: "Меня впечатляет цвет"),
            p("ru-art-visual-reflect", "Art reflects people's lives", "Искусство отражает жизнь людей", ["искусство", "отражает", "жизнь"],
              tip: "Отражать + accusative: to reflect. Жизнь людей: genitive says whose life.", cue: "Почему искусство важно?", cueEnglish: "Why is art important?",
              nudge: "Искусство отражает…", example: "Музыка отражает настроение")
          ],
          [
            b("ru-art-visual-q1", "О чём эта картина?", "What is this painting about?", ["истории"], "Эта картина рассказывает об истории города",
              context: "Katya stops in front of a large canvas in a gallery.", nudge: "Эта картина рассказывает об…", rephrase: "Эта картина рассказывает об истории города.", example: "Эта картина рассказывает об истории города"),
            b("ru-art-visual-q2", "Какие цвета использует художник?", "What colors does the artist use?", ["яркие"], "Художник использует яркие цвета",
              context: "She steps back to see the whole picture.", nudge: "Художник использует яркие…", rephrase: "Художник использует яркие цвета.", example: "Художник использует яркие цвета"),
            b("ru-art-visual-q3", "Почему искусство важно?", "Why is art important?", ["отражает"], "Искусство отражает жизнь людей",
              context: "Katya looks at a crowd of visitors.", nudge: "Искусство отражает…", rephrase: "Искусство отражает жизнь людей.", example: "Искусство отражает жизнь людей")
          ]),

        t("ru-art-music", "Music and concerts", "🎻",
          "Katya asks what music moves you",
          "Я люблю русскую классическую музыку. Чайковский написал балет «Лебединое озеро». По выходным я хожу на концерты. Я играю на гитаре с десяти лет.",
          [
            p("ru-art-music-like", "I love Russian classical music", "Я люблю русскую классическую музыку", ["люблю", "русскую", "музыку"],
              tip: "Любить + accusative. Feminine adjectives end in -ую in the accusative: русскую классическую музыку.", cue: "Какую музыку вы любите?", cueEnglish: "What music do you love?",
              nudge: "Я люблю русскую…", example: "Я люблю старую музыку"),
            p("ru-art-music-swan", "Tchaikovsky wrote the ballet Swan Lake", "Чайковский написал балет «Лебединое озеро»", ["чайковский", "написал", "лебединое"],
              tip: "Написал is perfective past, masculine, agreeing with Чайковский. Names of works go in quotation marks and stay in the nominative.", cue: "Кто написал знаменитый балет про лебедей?", cueEnglish: "Who wrote the famous ballet about swans?",
              nudge: "Чайковский написал балет…", example: "Пушкин написал «Евгения Онегина»"),
            p("ru-art-music-concerts", "On weekends I go to concerts", "По выходным я хожу на концерты", ["выходным", "хожу", "концерты"],
              tip: "По + dative plural means on, repeatedly: по выходным, по вечерам. Ходить на + accusative: на концерты.", cue: "Что вы делаете по выходным?", cueEnglish: "What do you do on weekends?",
              nudge: "По выходным я хожу на…", example: "По вечерам я хожу в парк"),
            p("ru-art-music-guitar", "I have played guitar since I was ten", "Я играю на гитаре с десяти лет", ["играю", "гитаре", "десяти"],
              tip: "Играть на + prepositional for instruments: на гитаре. С + genitive says since: с десяти лет.", cue: "С каких пор вы играете на гитаре?", cueEnglish: "Since when do you play guitar?",
              nudge: "Я играю на гитаре с…", example: "Я играю на пианино с шести лет")
          ],
          [
            b("ru-art-music-q1", "Какую музыку вы любите?", "What music do you love?", ["русскую"], "Я люблю русскую классическую музыку",
              context: "A violin plays softly in the café.", nudge: "Я люблю русскую…", rephrase: "Я люблю русскую классическую музыку.", example: "Я люблю русскую классическую музыку"),
            b("ru-art-music-q2", "Кто написал знаменитый балет «Лебединое озеро»?", "Who wrote the famous ballet Swan Lake?", ["чайковский"], "Чайковский написал балет «Лебединое озеро»",
              context: "She shows you a theater ticket.", nudge: "Чайковский написал…", rephrase: "Чайковский написал балет «Лебединое озеро».", example: "Чайковский написал балет «Лебединое озеро»"),
            b("ru-art-music-q3", "С каких пор вы играете на гитаре?", "Since when do you play guitar?", ["десяти"], "Я играю на гитаре с десяти лет",
              context: "A guitar leans against the wall.", nudge: "Я играю на гитаре с…", rephrase: "Я играю на гитаре с десяти лет.", example: "Я играю на гитаре с десяти лет")
          ]),

        t("ru-art-architecture", "Architecture", "🏛️",
          "Katya walks you past old buildings and asks what you notice",
          "Эта церковь старше, чем площадь. У здания железные балконы. Деревянная архитектура — самая красивая. Дома здесь такие же яркие, как цветы.",
          [
            p("ru-art-arch-older", "This church is older than the square", "Эта церковь старше, чем площадь", ["церковь", "старше", "площадь"],
              tip: "Старше is the comparative of старый. Чем is followed by the nominative.", cue: "Что вы скажете об этой церкви?", cueEnglish: "What can you say about this church?",
              nudge: "Эта церковь старше, чем…", example: "Этот мост старше, чем город"),
            p("ru-art-arch-balconies", "The building has iron balconies", "У здания железные балконы", ["здания", "железные", "балконы"],
              tip: "У + genitive says who or what has something: у здания. The things stay nominative.", cue: "Что есть у этого здания?", cueEnglish: "What does this building have?",
              nudge: "У здания железные…", example: "У дома красная крыша"),
            p("ru-art-arch-wood", "Wooden architecture is the most beautiful", "Деревянная архитектура — самая красивая", ["деревянная", "архитектура", "самая", "красивая"],
              tip: "Самая красивая agrees with архитектура (feminine): самый, самая, самое, самые.", cue: "Какой стиль вам нравится больше всего?", cueEnglish: "Which style do you like the most?",
              nudge: "Деревянная архитектура — самая…", example: "Эта улица — самая длинная"),
            p("ru-art-arch-colorful", "The houses here are as bright as flowers", "Дома здесь такие же яркие, как цветы", ["дома", "такие", "яркие", "цветы"],
              tip: "Такие же… как… = as… as…. Дома is the plural of дом, with stress on the last syllable.", cue: "Какие здесь дома?", cueEnglish: "What are the houses like here?",
              nudge: "Дома здесь такие же яркие, как…", example: "Эти улицы такие же узкие, как раньше")
          ],
          [
            b("ru-art-arch-q1", "Что вы скажете об этой церкви?", "What can you say about this church?", ["старше"], "Эта церковь старше, чем площадь",
              context: "An old white church stands at the end of the street.", nudge: "Эта церковь старше, чем…", rephrase: "Эта церковь старше, чем площадь.", example: "Эта церковь старше, чем площадь"),
            b("ru-art-arch-q2", "Что есть у этого здания?", "What does this building have?", ["балконы"], "У здания железные балконы",
              context: "Katya points up at the second floor.", nudge: "У здания железные…", rephrase: "У здания железные балконы.", example: "У здания железные балконы"),
            b("ru-art-arch-q3", "Какой стиль вам нравится больше всего?", "Which style do you like the most?", ["деревянная"], "Деревянная архитектура — самая красивая",
              context: "You pass carved wooden windows.", nudge: "Деревянная архитектура — самая…", rephrase: "Деревянная архитектура — самая красивая.", example: "Деревянная архитектура — самая красивая")
          ]),

        t("ru-art-fashion", "Fashion and style", "👗",
          "Katya compliments your outfit and asks what it says about you",
          "Одежда многое говорит о человеке. Я одеваюсь в тёмные цвета. Вам очень идёт это платье. Эту рубашку мне подарили на день рождения.",
          [
            p("ru-art-fash-clothes", "Clothes say a lot about a person", "Одежда многое говорит о человеке", ["одежда", "говорит", "человеке"],
              tip: "Говорить о + prepositional: о человеке. Одежда is singular in Russian.", cue: "Что говорит о вас ваша одежда?", cueEnglish: "What does your clothing say about you?",
              nudge: "Одежда многое говорит о…", example: "Походка многое говорит о человеке"),
            p("ru-art-fash-dark", "I dress in dark colors", "Я одеваюсь в тёмные цвета", ["одеваюсь", "темные"],
              tip: "Одеваться в + accusative: to dress in. Тёмные цвета means dark colors.", cue: "Какие цвета вы носите?", cueEnglish: "What colors do you wear?",
              nudge: "Я одеваюсь в…", example: "Я одеваюсь в светлые цвета"),
            p("ru-art-fash-suits", "That dress really suits you", "Вам очень идёт это платье", ["вам", "идет", "платье"],
              tip: "Идти + dative: идёт вам. It means that it looks good on someone.", cue: "Как вам моё новое платье?", cueEnglish: "How do you like my new dress?",
              nudge: "Вам очень идёт…", example: "Тебе очень идёт эта шапка"),
            p("ru-art-fash-gift", "I was given this shirt for my birthday", "Эту рубашку мне подарили на день рождения", ["рубашку", "подарили"],
              tip: "Подарили with no subject means they gave. The shirt is the accusative object: эту рубашку.", cue: "Откуда у вас эта рубашка?", cueEnglish: "Where did you get that shirt?",
              nudge: "Эту рубашку мне…", example: "Этот шарф мне подарила бабушка")
          ],
          [
            b("ru-art-fash-q1", "Что говорит о вас ваша одежда?", "What does your clothing say about you?", ["человеке"], "Одежда многое говорит о человеке",
              context: "Katya looks at your jacket.", nudge: "Одежда многое говорит о…", rephrase: "Одежда многое говорит о человеке.", example: "Одежда многое говорит о человеке"),
            b("ru-art-fash-q2", "Какие цвета вы носите?", "What colors do you wear?", ["темные"], "Я одеваюсь в тёмные цвета",
              context: "A rack of coats hangs behind you.", nudge: "Я одеваюсь в…", rephrase: "Я одеваюсь в тёмные цвета.", example: "Я одеваюсь в тёмные цвета"),
            b("ru-art-fash-q3", "Откуда у вас эта рубашка?", "Where did you get that shirt?", ["подарили"], "Эту рубашку мне подарили на день рождения",
              context: "She touches the sleeve with interest.", nudge: "Эту рубашку мне…", rephrase: "Эту рубашку мне подарили на день рождения.", example: "Эту рубашку мне подарили на день рождения")
          ]),

        // MARK: Science and technology (sci)

        t("ru-sci-phone", "My phone and me", "📱",
          "Katya asks how much you depend on your phone",
          "Я пользуюсь телефоном для всего. Я провожу много времени в соцсетях. Телефон помогает мне общаться с семьёй. Это очень полезный инструмент.",
          [
            p("ru-sci-phone-everything", "I use my phone for everything", "Я пользуюсь телефоном для всего", ["пользуюсь", "телефоном"],
              tip: "Пользоваться takes the instrumental: телефоном. Для всего: genitive of всё.", cue: "Для чего вам телефон?", cueEnglish: "What do you need your phone for?",
              nudge: "Я пользуюсь… для всего.", example: "Я пользуюсь картой в городе"),
            p("ru-sci-phone-time", "I spend a lot of time on social media", "Я провожу много времени в соцсетях", ["провожу", "времени", "соцсетях"],
              tip: "Проводить время: to spend time. Много takes the genitive: много времени.", cue: "Сколько времени вы проводите в телефоне?", cueEnglish: "How much time do you spend on your phone?",
              nudge: "Я провожу много… в соцсетях.", example: "Я провожу мало времени дома"),
            p("ru-sci-phone-family", "The phone helps me keep in touch with my family", "Телефон помогает мне общаться с семьёй", ["телефон", "помогает", "общаться", "семьей"],
              tip: "Помогать takes the dative: мне. Общаться с + instrumental: с семьёй.", cue: "Он вам помогает?", cueEnglish: "Does it help you?",
              nudge: "Телефон помогает мне…", example: "Интернет помогает нам учиться"),
            p("ru-sci-phone-useful", "It is a very useful tool", "Это очень полезный инструмент", ["полезный", "инструмент"],
              tip: "No verb needed: Это… полезный инструмент.", cue: "Телефон — это полезная вещь?", cueEnglish: "Is a phone a useful thing?",
              nudge: "Это очень полезный…", example: "Это очень удобное приложение")
          ],
          [
            b("ru-sci-phone-q1", "Для чего вам телефон?", "What do you need your phone for?", ["пользуюсь"], "Я пользуюсь телефоном для всего",
              context: "Katya's phone lights up on the table.", nudge: "Я пользуюсь… для всего.", rephrase: "Я пользуюсь телефоном для всего.", example: "Я пользуюсь телефоном для всего"),
            b("ru-sci-phone-q2", "Сколько времени вы проводите в телефоне?", "How much time do you spend on your phone?", ["соцсетях"], "Я провожу много времени в соцсетях",
              context: "She glances at her screen time report.", nudge: "Я провожу много… в соцсетях.", rephrase: "Я провожу много времени в соцсетях.", example: "Я провожу много времени в соцсетях"),
            b("ru-sci-phone-q3", "Он вам помогает?", "Does it help you?", ["семьей"], "Телефон помогает мне общаться с семьёй",
              context: "A video call chimes in the next room.", nudge: "Телефон помогает мне общаться с…", rephrase: "Телефон помогает мне общаться с семьёй.", example: "Телефон помогает мне общаться с семьёй")
          ]),

        t("ru-sci-innov", "New inventions", "🤖",
          "Katya asks which inventions change life the most",
          "Новые технологии меняют нашу жизнь. Роботы помогают врачам во время операций. Электромобили становятся всё популярнее. Не все новинки приносят пользу.",
          [
            p("ru-sci-innov-change", "New technologies are changing our life", "Новые технологии меняют нашу жизнь", ["технологии", "меняют", "жизнь"],
              tip: "Менять + accusative: to change something. Технологии is plural, so меняют.", cue: "Как технологии влияют на жизнь?", cueEnglish: "How do technologies affect life?",
              nudge: "Новые технологии меняют…", example: "Новые идеи меняют мир"),
            p("ru-sci-innov-robots", "Robots help doctors in operations", "Роботы помогают врачам во время операций", ["роботы", "помогают", "врачам"],
              tip: "Помогать takes the dative: врачам. Во время + genitive: during, so во время операций.", cue: "Как роботы помогают людям?", cueEnglish: "How do robots help people?",
              nudge: "Роботы помогают…", example: "Компьютеры помогают учёным"),
            p("ru-sci-innov-ev", "Electric cars are becoming more and more popular", "Электромобили становятся всё популярнее", ["электромобили", "становятся", "популярнее"],
              tip: "Всё + comparative means more and more: всё популярнее. Становиться + comparative: to become more…", cue: "Что происходит с электромобилями?", cueEnglish: "What is happening with electric cars?",
              nudge: "Электромобили становятся всё…", example: "Города становятся всё больше"),
            p("ru-sci-innov-use", "Not every novelty is useful", "Не все новинки приносят пользу", ["новинки", "приносят", "пользу"],
              tip: "Приносить пользу: to be of use. Не все means not all.", cue: "Все ли новинки полезны?", cueEnglish: "Are all novelties useful?",
              nudge: "Не все новинки…", example: "Не все советы приносят пользу")
          ],
          [
            b("ru-sci-innov-q1", "Как технологии влияют на жизнь?", "How do technologies affect life?", ["меняют"], "Новые технологии меняют нашу жизнь",
              context: "A drone hums over the square.", nudge: "Новые технологии меняют…", rephrase: "Новые технологии меняют нашу жизнь.", example: "Новые технологии меняют нашу жизнь"),
            b("ru-sci-innov-q2", "Как роботы помогают людям?", "How do robots help people?", ["врачам"], "Роботы помогают врачам во время операций",
              context: "Katya shows a news clip about a hospital.", nudge: "Роботы помогают…", rephrase: "Роботы помогают врачам во время операций.", example: "Роботы помогают врачам во время операций"),
            b("ru-sci-innov-q3", "Что происходит с электромобилями?", "What is happening with electric cars?", ["популярнее"], "Электромобили становятся всё популярнее",
              context: "A silent electric car glides past.", nudge: "Электромобили становятся всё…", rephrase: "Электромобили становятся всё популярнее.", example: "Электромобили становятся всё популярнее")
          ]),

        t("ru-sci-everyday", "Technology in daily life", "🛒",
          "Katya asks how technology helps with everyday tasks",
          "Я заказываю продукты через интернет. Платить можно картой или телефоном. Карта показывает, где находится автобус. Умные часы считают мои шаги.",
          [
            p("ru-sci-everyday-order", "I order groceries over the internet", "Я заказываю продукты через интернет", ["заказываю", "продукты", "интернет"],
              tip: "Через + accusative: through, via. Продукты is plural: groceries.", cue: "Как вы покупаете продукты?", cueEnglish: "How do you buy groceries?",
              nudge: "Я заказываю продукты через…", example: "Я покупаю билеты через интернет"),
            p("ru-sci-everyday-pay", "You can pay by card or by phone", "Платить можно картой или телефоном", ["платить", "картой", "телефоном"],
              tip: "The instrumental shows the means: картой, телефоном. Можно + infinitive: it is possible to.", cue: "Чем можно заплатить в магазине?", cueEnglish: "How can you pay in a shop?",
              nudge: "Платить можно…", example: "Писать можно ручкой или карандашом"),
            p("ru-sci-everyday-map", "The map shows where the bus is", "Карта показывает, где находится автобус", ["карта", "показывает", "автобус"],
              tip: "Где находится: where it is. The clause after показывает needs no extra word.", cue: "Как узнать, где сейчас автобус?", cueEnglish: "How can you find out where the bus is?",
              nudge: "Карта показывает, где…", example: "Приложение показывает, когда придёт поезд"),
            p("ru-sci-everyday-watch", "The smart watch counts my steps", "Умные часы считают мои шаги", ["часы", "считают", "шаги"],
              tip: "Часы (watch, clock) is always plural, so the verb is plural: часы считают.", cue: "Что делают умные часы?", cueEnglish: "What do smart watches do?",
              nudge: "Умные часы считают…", example: "Умные часы показывают время")
          ],
          [
            b("ru-sci-everyday-q1", "Как вы покупаете продукты?", "How do you buy groceries?", ["интернет"], "Я заказываю продукты через интернет",
              context: "A courier carries a grocery bag past the window.", nudge: "Я заказываю продукты через…", rephrase: "Я заказываю продукты через интернет.", example: "Я заказываю продукты через интернет"),
            b("ru-sci-everyday-q2", "Чем можно заплатить в магазине?", "How can you pay in a shop?", ["картой"], "Платить можно картой или телефоном",
              context: "Katya stands at the checkout.", nudge: "Платить можно…", rephrase: "Платить можно картой или телефоном.", example: "Платить можно картой или телефоном"),
            b("ru-sci-everyday-q3", "Что делают умные часы?", "What do smart watches do?", ["шаги"], "Умные часы считают мои шаги",
              context: "She taps the face of her watch.", nudge: "Умные часы считают…", rephrase: "Умные часы считают мои шаги.", example: "Умные часы считают мои шаги")
          ]),

        t("ru-sci-impact", "Technology and society", "🌐",
          "Katya asks what technology does to people",
          "Телефоны отвлекают людей от разговора. Интернет сближает людей, но иногда мешает общению. Детям нужно меньше сидеть в телефоне. Технологии должны служить людям.",
          [
            p("ru-sci-impact-distract", "Phones distract people from conversation", "Телефоны отвлекают людей от разговора", ["телефоны", "отвлекают", "разговора"],
              tip: "Отвлекать от + genitive: to distract from. Людей is accusative plural of человек.", cue: "Чем плохи телефоны?", cueEnglish: "What is bad about phones?",
              nudge: "Телефоны отвлекают людей от…", example: "Шум отвлекает от работы"),
            p("ru-sci-impact-internet", "The internet brings people closer but sometimes gets in the way of talking", "Интернет сближает людей, но иногда мешает общению", ["интернет", "сближает", "общению"],
              tip: "Мешать takes the dative: мешает общению. Сближать людей: to bring people closer.", cue: "Что даёт интернет?", cueEnglish: "What does the internet give us?",
              nudge: "Интернет сближает людей, но иногда мешает…", example: "Шум мешает работе"),
            p("ru-sci-impact-kids", "Children need to sit on the phone less", "Детям нужно меньше сидеть в телефоне", ["детям", "меньше", "телефоне"],
              tip: "Детям нужно + infinitive: the dative says who needs to. Меньше is the comparative of мало.", cue: "Что вы советуете детям?", cueEnglish: "What do you advise children?",
              nudge: "Детям нужно меньше…", example: "Нам нужно больше спать"),
            p("ru-sci-impact-serve", "Technology should serve people", "Технологии должны служить людям", ["технологии", "должны", "служить", "людям"],
              tip: "Служить takes the dative: людям. Должны is the plural of должен.", cue: "Кому должны служить технологии?", cueEnglish: "Whom should technology serve?",
              nudge: "Технологии должны служить…", example: "Власть должна служить народу")
          ],
          [
            b("ru-sci-impact-q1", "Чем плохи телефоны?", "What is bad about phones?", ["отвлекают"], "Телефоны отвлекают людей от разговора",
              context: "Two friends at the next table are staring at their screens.", nudge: "Телефоны отвлекают людей от…", rephrase: "Телефоны отвлекают людей от разговора.", example: "Телефоны отвлекают людей от разговора"),
            b("ru-sci-impact-q2", "Что вы советуете детям?", "What do you advise children?", ["меньше"], "Детям нужно меньше сидеть в телефоне",
              context: "Children are playing on their tablets on a bench.", nudge: "Детям нужно меньше…", rephrase: "Детям нужно меньше сидеть в телефоне.", example: "Детям нужно меньше сидеть в телефоне"),
            b("ru-sci-impact-q3", "Кому должны служить технологии?", "Whom should technology serve?", ["людям"], "Технологии должны служить людям",
              context: "Katya closes her laptop and looks at you.", nudge: "Технологии должны служить…", rephrase: "Технологии должны служить людям.", example: "Технологии должны служить людям")
          ]),

        // MARK: Contemporary life (cont)

        t("ru-cont-career", "Career plans", "🎯",
          "Katya asks what you do and what you want to do",
          "Я хочу стать инженером. Я работаю в офисе уже два года. Когда-нибудь у меня будет своё дело. Я собираюсь отправить резюме на эту вакансию.",
          [
            p("ru-cont-career-want", "I want to become an engineer", "Я хочу стать инженером", ["хочу", "стать", "инженером"],
              tip: "Стать + instrumental: to become something. The profession goes in the instrumental: инженером, врачом, учителем.", cue: "Кем вы хотите стать?", cueEnglish: "What do you want to become?",
              nudge: "Я хочу стать…", example: "Я хочу стать врачом"),
            p("ru-cont-career-office", "I have worked in an office for two years already", "Я работаю в офисе уже два года", ["работаю", "офисе", "года"],
              tip: "Russian uses the present for something still going on: работаю уже два года. Два, три, четыре take the genitive singular: года.", cue: "Сколько вы уже работаете?", cueEnglish: "How long have you been working?",
              nudge: "Я работаю в офисе уже…", example: "Я учусь здесь уже три года"),
            p("ru-cont-career-business", "Someday I will have my own business", "Когда-нибудь у меня будет своё дело", ["когда", "будет", "дело"],
              tip: "У меня будет + nominative: I will have. Своё дело is a common phrase for one's own business.", cue: "Какие у вас планы на будущее?", cueEnglish: "What are your plans for the future?",
              nudge: "Когда-нибудь у меня будет…", example: "У меня будет больше времени"),
            p("ru-cont-career-apply", "I am going to send my résumé for this job opening", "Я собираюсь отправить резюме на эту вакансию", ["собираюсь", "резюме", "вакансию"],
              tip: "Собираться + infinitive: to be about to. Отправить резюме на + accusative: to send a résumé for a vacancy.", cue: "Что вы собираетесь делать дальше?", cueEnglish: "What are you planning to do next?",
              nudge: "Я собираюсь отправить… на эту вакансию.", example: "Я собираюсь поехать в Москву")
          ],
          [
            b("ru-cont-career-q1", "Кем вы хотите стать?", "What do you want to become?", ["инженером"], "Я хочу стать инженером",
              context: "Katya lays a CV on the table between you.", nudge: "Я хочу стать…", rephrase: "Я хочу стать инженером.", example: "Я хочу стать инженером"),
            b("ru-cont-career-q2", "Сколько вы уже работаете?", "How long have you been working?", ["года"], "Я работаю в офисе уже два года",
              context: "She glances at the clock on the wall.", nudge: "Я работаю в офисе уже…", rephrase: "Я работаю в офисе уже два года.", example: "Я работаю в офисе уже два года"),
            b("ru-cont-career-q3", "Какие у вас планы на будущее?", "What are your plans for the future?", ["дело"], "Когда-нибудь у меня будет своё дело",
              context: "Katya smiles and leans forward.", nudge: "Когда-нибудь у меня будет…", rephrase: "Когда-нибудь у меня будет своё дело.", example: "Когда-нибудь у меня будет своё дело")
          ]),

        t("ru-cont-health", "Food and health", "🥗",
          "Katya asks about your routine and what you eat",
          "Я ем больше овощей, чем раньше. Нужно спать восемь часов. У меня болит голова. Важно заниматься спортом.",
          [
            p("ru-cont-health-veg", "I eat more vegetables than before", "Я ем больше овощей, чем раньше", ["ем", "овощей", "раньше"],
              tip: "Больше takes the genitive plural: больше овощей. Ем is the я form of есть, to eat.", cue: "Что изменилось в вашем питании?", cueEnglish: "What has changed in your diet?",
              nudge: "Я ем больше… чем раньше.", example: "Я пью больше воды, чем раньше"),
            p("ru-cont-health-sleep", "You need to sleep eight hours", "Нужно спать восемь часов", ["нужно", "спать", "часов"],
              tip: "Нужно + infinitive has no subject. Numbers from five up take the genitive plural: восемь часов.", cue: "Сколько нужно спать?", cueEnglish: "How long do you need to sleep?",
              nudge: "Нужно спать… часов.", example: "Нужно пить много воды"),
            p("ru-cont-health-head", "My head hurts", "У меня болит голова", ["меня", "болит", "голова"],
              tip: "У меня болит + the sore part as subject: голова болит. For plural parts: болят ноги.", cue: "Что с вами?", cueEnglish: "What is the matter?",
              nudge: "У меня болит…", example: "У меня болит спина"),
            p("ru-cont-health-sport", "It is important to do sports", "Важно заниматься спортом", ["важно", "заниматься", "спортом"],
              tip: "Заниматься takes the instrumental: заниматься спортом.", cue: "Что важно для здоровья?", cueEnglish: "What is important for health?",
              nudge: "Важно заниматься…", example: "Мне нравится заниматься музыкой")
          ],
          [
            b("ru-cont-health-q1", "Что изменилось в вашем питании?", "What has changed in your diet?", ["овощей"], "Я ем больше овощей, чем раньше",
              context: "Katya serves a plate of fresh salad.", nudge: "Я ем больше… чем раньше.", rephrase: "Я ем больше овощей, чем раньше.", example: "Я ем больше овощей, чем раньше"),
            b("ru-cont-health-q2", "Что с вами?", "What is the matter?", ["болит"], "У меня болит голова",
              context: "You rub your temple at the table.", nudge: "У меня болит…", rephrase: "У меня болит голова.", example: "У меня болит голова"),
            b("ru-cont-health-q3", "Что важно для здоровья?", "What is important for health?", ["спортом"], "Важно заниматься спортом",
              context: "She points to a poster of a park run.", nudge: "Важно заниматься…", rephrase: "Важно заниматься спортом.", example: "Важно заниматься спортом")
          ]),

        t("ru-cont-leisure", "Sports and free time", "⚽",
          "Katya asks what you do on your day off",
          "По вторникам я бегаю в парке. Я играю в теннис. Наша команда выиграла в воскресенье. Матч очень интересный.",
          [
            p("ru-cont-leisure-run", "On Tuesdays I run in the park", "По вторникам я бегаю в парке", ["вторникам", "бегаю", "парке"],
              tip: "По + dative plural: on Tuesdays, regularly. В парке: prepositional with stressed -е.", cue: "Что вы делаете по вторникам?", cueEnglish: "What do you do on Tuesdays?",
              nudge: "По вторникам я бегаю в…", example: "По субботам я хожу на рынок"),
            p("ru-cont-leisure-tennis", "I play tennis", "Я играю в теннис", ["играю", "теннис"],
              tip: "Games take в + accusative: играть в теннис, в футбол, в шахматы. Instruments take на + prepositional.", cue: "Во что вы играете?", cueEnglish: "What sport or game do you play?",
              nudge: "Я играю в…", example: "Я играю в шахматы"),
            p("ru-cont-leisure-team", "Our team won on Sunday", "Наша команда выиграла в воскресенье", ["команда", "выиграла", "воскресенье"],
              tip: "Выиграла agrees with команда (feminine). В + accusative for days: в воскресенье.", cue: "Как сыграла ваша команда?", cueEnglish: "How did your team do?",
              nudge: "Наша команда…", example: "Наша команда проиграла в субботу"),
            p("ru-cont-leisure-match", "The match is very interesting", "Матч очень интересный", ["матч", "интересный"],
              tip: "Очень интересный agrees with матч (masculine). No verb is needed in the present.", cue: "Как вам матч?", cueEnglish: "How do you like the match?",
              nudge: "Матч очень…", example: "Фильм очень интересный")
          ],
          [
            b("ru-cont-leisure-q1", "Что вы делаете по вторникам?", "What do you do on Tuesdays?", ["бегаю"], "По вторникам я бегаю в парке",
              context: "Katya laces up her running shoes.", nudge: "По вторникам я бегаю в…", rephrase: "По вторникам я бегаю в парке.", example: "По вторникам я бегаю в парке"),
            b("ru-cont-leisure-q2", "Во что вы играете?", "What sport or game do you play?", ["теннис"], "Я играю в теннис",
              context: "She holds a tennis ball in her hand.", nudge: "Я играю в…", rephrase: "Я играю в теннис.", example: "Я играю в теннис"),
            b("ru-cont-leisure-q3", "Как сыграла ваша команда в воскресенье?", "How did your team do on Sunday?", ["выиграла"], "Наша команда выиграла в воскресенье",
              context: "A cheering crowd leaves the stadium.", nudge: "Наша команда…", rephrase: "Наша команда выиграла в воскресенье.", example: "Наша команда выиграла в воскресенье")
          ]),

        t("ru-cont-media", "Shows and podcasts", "📺",
          "Katya asks what you watch and listen to",
          "Вчера вечером мы смотрели очень хороший фильм. Русские сериалы сейчас очень популярны. Я слушаю подкасты в метро. Десять лет назад их ещё не было.",
          [
            p("ru-cont-media-film", "Last night we watched a very good movie", "Вчера вечером мы смотрели очень хороший фильм", ["вчера", "смотрели", "фильм"],
              tip: "Вчера вечером: yesterday evening, with no preposition. Смотрели is imperfective: we were watching.", cue: "Что вы смотрели вчера вечером?", cueEnglish: "What did you watch last night?",
              nudge: "Вчера вечером мы смотрели…", example: "Вчера мы смотрели сериал"),
            p("ru-cont-media-series", "Russian series are very popular now", "Русские сериалы сейчас очень популярны", ["русские", "сериалы", "популярны"],
              tip: "Популярны is the short plural adjective: сериалы популярны.", cue: "Какие сериалы сейчас популярны?", cueEnglish: "Which series are popular now?",
              nudge: "Русские сериалы сейчас…", example: "Эти фильмы очень популярны"),
            p("ru-cont-media-podcast", "I listen to podcasts on the metro", "Я слушаю подкасты в метро", ["слушаю", "подкасты", "метро"],
              tip: "Метро never changes: в метро.", cue: "Что вы слушаете по дороге на работу?", cueEnglish: "What do you listen to on the way to work?",
              nudge: "Я слушаю… в метро.", example: "Я слушаю музыку в автобусе"),
            p("ru-cont-media-before", "Ten years ago they didn't exist yet", "Десять лет назад их ещё не было", ["лет", "назад", "было"],
              tip: "Не было + genitive: их не было (them), интернета не было. Назад goes after the time: десять лет назад.", cue: "А десять лет назад были подкасты?", cueEnglish: "Were there podcasts ten years ago?",
              nudge: "Десять лет назад их ещё…", example: "Пять лет назад этого не было")
          ],
          [
            b("ru-cont-media-q1", "Что вы смотрели вчера вечером?", "What did you watch last night?", ["фильм"], "Вчера вечером мы смотрели очень хороший фильм",
              context: "Katya scrolls through a list of films.", nudge: "Вчера вечером мы смотрели…", rephrase: "Вчера вечером мы смотрели очень хороший фильм.", example: "Вчера вечером мы смотрели очень хороший фильм"),
            b("ru-cont-media-q2", "Какие сериалы сейчас популярны?", "Which series are popular now?", ["русские"], "Русские сериалы сейчас очень популярны",
              context: "A poster for a new series hangs by the door.", nudge: "Русские сериалы сейчас…", rephrase: "Русские сериалы сейчас очень популярны.", example: "Русские сериалы сейчас очень популярны"),
            b("ru-cont-media-q3", "Что вы слушаете по дороге на работу?", "What do you listen to on the way to work?", ["подкасты"], "Я слушаю подкасты в метро",
              context: "She puts in her earbuds on the platform.", nudge: "Я слушаю… в метро.", rephrase: "Я слушаю подкасты в метро.", example: "Я слушаю подкасты в метро")
          ]),

        t("ru-cont-changed", "How life has changed", "⏳",
          "Katya asks how life was before smartphones",
          "Двадцать лет назад интернета не было. Раньше люди писали письма. Жизнь очень сильно изменилась. Теперь всё происходит быстрее.",
          [
            p("ru-cont-changed-internet", "Twenty years ago there was no internet", "Двадцать лет назад интернета не было", ["лет", "назад", "интернета"],
              tip: "Не было + genitive says there was not: интернета не было. Двадцать takes the genitive plural: лет.", cue: "Был ли интернет двадцать лет назад?", cueEnglish: "Was there an internet twenty years ago?",
              nudge: "Двадцать лет назад… не было.", example: "Тогда телефонов не было"),
            p("ru-cont-changed-letters", "Before, people wrote letters", "Раньше люди писали письма", ["раньше", "писали", "письма"],
              tip: "Imperfective писали for what people regularly did. Письма is the plural of письмо.", cue: "Как люди общались раньше?", cueEnglish: "How did people communicate before?",
              nudge: "Раньше люди писали…", example: "Раньше люди ходили на почту"),
            p("ru-cont-changed-life", "Life has changed a lot", "Жизнь очень сильно изменилась", ["жизнь", "изменилась"],
              tip: "Изменилась: reflexive past, agreeing with жизнь. Perfective: the result is that things are different now.", cue: "Что изменилось за эти годы?", cueEnglish: "What has changed over the years?",
              nudge: "Жизнь очень сильно…", example: "Город очень сильно изменился"),
            p("ru-cont-changed-now", "Now everything happens faster", "Теперь всё происходит быстрее", ["теперь", "быстрее"],
              tip: "Быстрее is the comparative. Происходить means to happen, take place.", cue: "А как сейчас?", cueEnglish: "And how is it now?",
              nudge: "Теперь всё происходит…", example: "Теперь всё стало проще")
          ],
          [
            b("ru-cont-changed-q1", "Был ли интернет двадцать лет назад?", "Was there an internet twenty years ago?", ["интернета"], "Двадцать лет назад интернета не было",
              context: "Katya shows a photo of an old computer.", nudge: "Двадцать лет назад… не было.", rephrase: "Двадцать лет назад интернета не было.", example: "Двадцать лет назад интернета не было"),
            b("ru-cont-changed-q2", "Как люди общались раньше?", "How did people communicate before?", ["письма"], "Раньше люди писали письма",
              context: "She holds a faded envelope.", nudge: "Раньше люди писали…", rephrase: "Раньше люди писали письма.", example: "Раньше люди писали письма"),
            b("ru-cont-changed-q3", "Что изменилось за эти годы?", "What has changed over the years?", ["жизнь"], "Жизнь очень сильно изменилась",
              context: "Katya looks out at the busy street.", nudge: "Жизнь очень сильно…", rephrase: "Жизнь очень сильно изменилась.", example: "Жизнь очень сильно изменилась")
          ]),

        t("ru-cont-travel", "Travel and tourism", "🗺️",
          "Katya asks where you have been and where you would love to go",
          "Мы ездили в Петербург прошлым летом. Мне бы очень хотелось увидеть Байкал. Поезд дешёвый и удобный. В России много красивых озёр.",
          [
            p("ru-cont-travel-trip", "We went to Petersburg last summer", "Мы ездили в Петербург прошлым летом", ["ездили", "петербург", "летом"],
              tip: "Ездили is imperfective: a round trip, there and back. Прошлым летом is instrumental, as летом is.", cue: "Куда вы ездили прошлым летом?", cueEnglish: "Where did you go last summer?",
              nudge: "Мы ездили в…", example: "Мы ездили в Москву зимой"),
            p("ru-cont-travel-baikal", "I would really like to see Lake Baikal", "Мне бы очень хотелось увидеть Байкал", ["хотелось", "увидеть", "байкал"],
              tip: "Мне бы хотелось + infinitive: a soft wish that sounds the same for everyone.", cue: "Куда вам хотелось бы поехать?", cueEnglish: "Where would you like to go?",
              nudge: "Мне бы очень хотелось…", example: "Мне бы очень хотелось посмотреть Алтай"),
            p("ru-cont-travel-train", "The train is cheap and comfortable", "Поезд дешёвый и удобный", ["поезд", "дешевый", "удобный"],
              tip: "The adjectives agree with поезд (masculine): дешёвый и удобный.", cue: "Как вы любите путешествовать по стране?", cueEnglish: "How do you like to travel around the country?",
              nudge: "Поезд дешёвый и…", example: "Автобус дешёвый и быстрый"),
            p("ru-cont-travel-lakes", "There are many beautiful lakes in Russia", "В России много красивых озёр", ["россии", "красивых", "озер"],
              tip: "Много + genitive plural: красивых озёр. Озёр is the genitive plural of озеро, with ё and no ending.", cue: "Что можно посмотреть в России?", cueEnglish: "What can you see in Russia?",
              nudge: "В России много красивых…", example: "В городе много красивых парков")
          ],
          [
            b("ru-cont-travel-q1", "Куда вы ездили прошлым летом?", "Where did you go last summer?", ["петербург"], "Мы ездили в Петербург прошлым летом",
              context: "Katya shows a postcard of white nights.", nudge: "Мы ездили в…", rephrase: "Мы ездили в Петербург прошлым летом.", example: "Мы ездили в Петербург прошлым летом"),
            b("ru-cont-travel-q2", "Куда вам хотелось бы поехать?", "Where would you like to go?", ["байкал"], "Мне бы очень хотелось увидеть Байкал",
              context: "She traces a blue lake on the map.", nudge: "Мне бы очень хотелось увидеть…", rephrase: "Мне бы очень хотелось увидеть Байкал.", example: "Мне бы очень хотелось увидеть Байкал"),
            b("ru-cont-travel-q3", "Что можно посмотреть в России?", "What can you see in Russia?", ["озер"], "В России много красивых озёр",
              context: "A travel brochure lies open on the table.", nudge: "В России много красивых…", rephrase: "В России много красивых озёр.", example: "В России много красивых озёр")
          ]),

        // MARK: Global challenges (glob)

        t("ru-glob-global", "Global communication", "🌐",
          "Katya asks how you stay in touch with the world",
          "Новости приходят за несколько секунд. Я общаюсь с людьми из разных стран. Важно знать иностранный язык. Мы общаемся по видеосвязи.",
          [
            p("ru-glob-global-news", "News arrives within a few seconds", "Новости приходят за несколько секунд", ["новости", "приходят", "секунд"],
              tip: "За + accusative says within what time. Несколько takes the genitive plural: секунд.", cue: "Как быстро приходят новости?", cueEnglish: "How fast does the news arrive?",
              nudge: "Новости приходят за несколько…", example: "Письмо приходит за несколько минут"),
            p("ru-glob-global-people", "I talk with people from different countries", "Я общаюсь с людьми из разных стран", ["общаюсь", "людьми", "стран"],
              tip: "Общаться с + instrumental: с людьми. Из + genitive plural: из разных стран.", cue: "С кем вы общаетесь?", cueEnglish: "Who do you talk with?",
              nudge: "Я общаюсь с людьми из…", example: "Я работаю с людьми из разных городов"),
            p("ru-glob-global-language", "It is important to know a foreign language", "Важно знать иностранный язык", ["важно", "иностранный"],
              tip: "Важно + infinitive: it is important to… Иностранный язык is a foreign language.", cue: "Что важно в современном мире?", cueEnglish: "What is important in the modern world?",
              nudge: "Важно знать…", example: "Важно уметь слушать"),
            p("ru-glob-global-video", "We talk by video call", "Мы общаемся по видеосвязи", ["общаемся", "видеосвязи"],
              tip: "По + dative: by means of, such as по телефону, по почте, по видеосвязи.", cue: "Как вы связываетесь с семьёй?", cueEnglish: "How do you keep in touch with your family?",
              nudge: "Мы общаемся по…", example: "Мы разговариваем по телефону")
          ],
          [
            b("ru-glob-global-q1", "Как быстро приходят новости?", "How fast does the news arrive?", ["секунд"], "Новости приходят за несколько секунд",
              context: "Katya's phone buzzes with a headline.", nudge: "Новости приходят за несколько…", rephrase: "Новости приходят за несколько секунд.", example: "Новости приходят за несколько секунд"),
            b("ru-glob-global-q2", "С кем вы общаетесь?", "Who do you talk with?", ["людьми", "стран"], "Я общаюсь с людьми из разных стран",
              context: "She shows a map covered with pins.", nudge: "Я общаюсь с людьми из…", rephrase: "Я общаюсь с людьми из разных стран.", example: "Я общаюсь с людьми из разных стран"),
            b("ru-glob-global-q3", "Как вы связываетесь с семьёй?", "How do you keep in touch with your family?", ["видеосвязи"], "Мы общаемся по видеосвязи",
              context: "A laptop shows a family on screen.", nudge: "Мы общаемся по…", rephrase: "Мы общаемся по видеосвязи.", example: "Мы общаемся по видеосвязи")
          ]),

        t("ru-glob-climate", "Climate and nature", "🌍",
          "Katya asks what should change for the planet",
          "Изменение климата влияет на всех. Засух стало больше, чем раньше. Нужно беречь леса. Необходимо перерабатывать мусор.",
          [
            p("ru-glob-climate-all", "Climate change affects everyone", "Изменение климата влияет на всех", ["изменение", "климата", "влияет"],
              tip: "Влиять на + accusative: на всех. Изменение климата: genitive says of what.", cue: "Кого затрагивает изменение климата?", cueEnglish: "Who does climate change affect?",
              nudge: "Изменение климата влияет на…", example: "Погода влияет на настроение"),
            p("ru-glob-climate-drought", "There are more droughts than before", "Засух стало больше, чем раньше", ["засух", "больше", "раньше"],
              tip: "Стало больше + genitive plural: there is more of something now. Засух is the genitive plural of засуха.", cue: "Что происходит с погодой?", cueEnglish: "What is happening with the weather?",
              nudge: "Засух стало больше, чем…", example: "Дождей стало меньше, чем раньше"),
            p("ru-glob-climate-forest", "We need to protect forests", "Нужно беречь леса", ["нужно", "беречь", "леса"],
              tip: "Беречь + accusative. Леса is the plural of лес, with stress on the last syllable.", cue: "Что нужно защищать?", cueEnglish: "What needs protecting?",
              nudge: "Нужно беречь…", example: "Нужно беречь воду"),
            p("ru-glob-climate-recycle", "It is necessary to recycle waste", "Необходимо перерабатывать мусор", ["необходимо", "перерабатывать", "мусор"],
              tip: "Необходимо + infinitive is stronger than нужно. Перерабатывать is imperfective: do it regularly.", cue: "Что вы можете сделать для природы?", cueEnglish: "What can you do for nature?",
              nudge: "Необходимо перерабатывать…", example: "Необходимо экономить энергию")
          ],
          [
            b("ru-glob-climate-q1", "Кого затрагивает изменение климата?", "Who does climate change affect?", ["всех"], "Изменение климата влияет на всех",
              context: "A weather map glows on a screen.", nudge: "Изменение климата влияет на…", rephrase: "Изменение климата влияет на всех.", example: "Изменение климата влияет на всех"),
            b("ru-glob-climate-q2", "Что происходит с погодой?", "What is happening with the weather?", ["засух"], "Засух стало больше, чем раньше",
              context: "Dry fields stretch out in a news photo.", nudge: "Засух стало больше…", rephrase: "Засух стало больше, чем раньше.", example: "Засух стало больше, чем раньше"),
            b("ru-glob-climate-q3", "Что вы можете сделать для природы?", "What can you do for nature?", ["мусор"], "Необходимо перерабатывать мусор",
              context: "Katya points to the recycling bins.", nudge: "Необходимо перерабатывать…", rephrase: "Необходимо перерабатывать мусор.", example: "Необходимо перерабатывать мусор")
          ]),

        t("ru-glob-history", "History and identity", "📜",
          "Katya asks about the history behind a place and a family",
          "Революция изменила страну. Санкт-Петербург основан в тысяча семьсот третьем году. Мой прадедушка приехал из деревни в город. В старину в каждом селе была церковь.",
          [
            p("ru-glob-history-revolution", "The revolution changed the country", "Революция изменила страну", ["революция", "изменила", "страну"],
              tip: "Изменила is perfective past, feminine, agreeing with революция. Perfective: the change happened and is complete.", cue: "Что изменило жизнь страны в начале двадцатого века?", cueEnglish: "What changed the life of the country in the early twentieth century?",
              nudge: "Революция изменила…", example: "Война изменила город"),
            p("ru-glob-history-spb", "Saint Petersburg was founded in seventeen oh-three", "Санкт-Петербург основан в тысяча семьсот третьем году", ["петербург", "основан", "третьем"],
              tip: "Years: в + ordinal in the prepositional + году: в тысяча семьсот третьем году. Основан is a passive participle.", cue: "Когда основан Санкт-Петербург?", cueEnglish: "When was Saint Petersburg founded?",
              nudge: "Санкт-Петербург основан в… году.", example: "Москва основана в двенадцатом веке"),
            p("ru-glob-history-greatgrandpa", "My great-grandfather came from a village to the city", "Мой прадедушка приехал из деревни в город", ["прадедушка", "приехал", "деревни"],
              tip: "Из + genitive: from. В + accusative: into the city. Приехал is perfective: he arrived.", cue: "Откуда приехала ваша семья?", cueEnglish: "Where did your family come from?",
              nudge: "Мой прадедушка приехал из…", example: "Моя бабушка приехала из Сибири"),
            p("ru-glob-history-church", "In olden days every village had a church", "В старину в каждом селе была церковь", ["старину", "селе", "церковь"],
              tip: "В старину: in olden days. Была + nominative: there was. Была agrees with церковь (feminine).", cue: "Что раньше было в каждом селе?", cueEnglish: "What used to be in every village?",
              nudge: "В старину в каждом селе была…", example: "В каждом доме была печь")
          ],
          [
            b("ru-glob-history-q1", "Что изменило жизнь страны в начале двадцатого века?", "What changed the life of the country in the early twentieth century?", ["революция"], "Революция изменила страну",
              context: "Katya looks at an old photograph of a city street.", nudge: "Революция изменила…", rephrase: "Революция изменила страну.", example: "Революция изменила страну"),
            b("ru-glob-history-q2", "Когда основан Санкт-Петербург?", "When was Saint Petersburg founded?", ["третьем"], "Санкт-Петербург основан в тысяча семьсот третьем году",
              context: "She traces the river on a city map.", nudge: "Санкт-Петербург основан в… году.", rephrase: "Санкт-Петербург основан в тысяча семьсот третьем году.", example: "Санкт-Петербург основан в тысяча семьсот третьем году"),
            b("ru-glob-history-q3", "Откуда приехала ваша семья?", "Where did your family come from?", ["прадедушка", "деревни"], "Мой прадедушка приехал из деревни в город",
              context: "Katya opens a family album.", nudge: "Мой прадедушка приехал из…", rephrase: "Мой прадедушка приехал из деревни в город.", example: "Мой прадедушка приехал из деревни в город")
          ]),

        t("ru-glob-policy", "Policy and planning", "🏙️",
          "Katya asks what the city should do and what you would do as mayor",
          "Правительству следует вкладывать деньги в транспорт. Если бы это решали мы, мы бы построили больше парков. Чем больше велосипедов, тем меньше машин. Согласно статье, город быстро растёт.",
          [
            p("ru-glob-policy-transport", "The government should invest money in transport", "Правительству следует вкладывать деньги в транспорт", ["правительству", "следует", "транспорт"],
              tip: "Следует + dative + infinitive: someone should. Вкладывать деньги в + accusative: invest in.", cue: "Что следует делать правительству?", cueEnglish: "What should the government do?",
              nudge: "Правительству следует вкладывать деньги в…", example: "Городу следует строить больше парков"),
            p("ru-glob-policy-parks", "If we were deciding, we would build more parks", "Если бы это решали мы, мы бы построили больше парков", ["если", "решали", "построили", "парков"],
              tip: "Если бы + past form, … бы + past form. Больше takes the genitive plural: больше парков.", cue: "Что бы вы сделали на месте мэра?", cueEnglish: "What would you do in the mayor's place?",
              nudge: "Если бы это решали мы, мы бы…", example: "Если бы это решали мы, мы бы закрыли центр для машин"),
            p("ru-glob-policy-bikes", "The more bikes, the fewer cars", "Чем больше велосипедов, тем меньше машин", ["больше", "велосипедов", "меньше", "машин"],
              tip: "Чем… тем… means the more… the more. Both take comparatives and a genitive plural.", cue: "Как велосипеды влияют на движение?", cueEnglish: "How do bikes affect traffic?",
              nudge: "Чем больше велосипедов, тем…", example: "Чем больше людей, тем шумнее"),
            p("ru-glob-policy-article", "According to the article the city is growing fast", "Согласно статье, город быстро растёт", ["согласно", "статье", "растет"],
              tip: "Согласно + dative: according to. Статье is dative of статья.", cue: "Что говорится в статье о городе?", cueEnglish: "What does the article say about the city?",
              nudge: "Согласно статье, город…", example: "Согласно данным, цены растут")
          ],
          [
            b("ru-glob-policy-q1", "Что следует делать правительству?", "What should the government do?", ["транспорт"], "Правительству следует вкладывать деньги в транспорт",
              context: "A crowded bus pulls away from the stop.", nudge: "Правительству следует вкладывать деньги в…", rephrase: "Правительству следует вкладывать деньги в транспорт.", example: "Правительству следует вкладывать деньги в транспорт"),
            b("ru-glob-policy-q2", "Что бы вы сделали на месте мэра?", "What would you do in the mayor's place?", ["парков"], "Если бы это решали мы, мы бы построили больше парков",
              context: "Katya hands you a city plan.", nudge: "Если бы это решали мы, мы бы…", rephrase: "Если бы это решали мы, мы бы построили больше парков.", example: "Если бы это решали мы, мы бы построили больше парков"),
            b("ru-glob-policy-q3", "Что говорится в статье о городе?", "What does the article say about the city?", ["растет"], "Согласно статье, город быстро растёт",
              context: "She taps a newspaper article.", nudge: "Согласно статье, город…", rephrase: "Согласно статье, город быстро растёт.", example: "Согласно статье, город быстро растёт")
          ]),

        t("ru-glob-argue", "Making your argument", "🧠",
          "Katya asks you to take a side and defend it",
          "Во-первых, это дешевле. С одной стороны, это быстро, а с другой — дорого. Например, автобус приходит каждые десять минут. В заключение скажу, что это того стоит.",
          [
            p("ru-glob-argue-first", "First, it is cheaper", "Во-первых, это дешевле", ["первых", "дешевле"],
              tip: "Во-первых, во-вторых, в-третьих list your arguments. Дешевле is the comparative of дёшево.", cue: "Почему вы так думаете?", cueEnglish: "Why do you think so?",
              nudge: "Во-первых, это…", example: "Во-вторых, это удобнее"),
            p("ru-glob-argue-sides", "On the one hand it is fast, on the other expensive", "С одной стороны, это быстро, а с другой — дорого", ["одной", "стороны", "другой", "дорого"],
              tip: "С одной стороны… с другой (стороны)… weighs two points. Стороны is the genitive of сторона.", cue: "Какие у этого плюсы и минусы?", cueEnglish: "What are the pros and cons?",
              nudge: "С одной стороны… а с другой…", example: "С одной стороны, это просто, а с другой — долго"),
            p("ru-glob-argue-example", "For example, the bus comes every ten minutes", "Например, автобус приходит каждые десять минут", ["например", "автобус", "каждые", "минут"],
              tip: "Каждые + number + genitive plural: каждые десять минут.", cue: "Можете привести пример?", cueEnglish: "Can you give an example?",
              nudge: "Например, автобус приходит…", example: "Например, поезд идёт каждый час"),
            p("ru-glob-argue-conclusion", "In conclusion I will say that it is worth it", "В заключение скажу, что это того стоит", ["заключение", "того", "стоит"],
              tip: "Это того стоит means it is worth it. В заключение opens your closing remark.", cue: "Каков ваш вывод?", cueEnglish: "What is your conclusion?",
              nudge: "В заключение скажу, что это…", example: "В итоге это того стоит")
          ],
          [
            b("ru-glob-argue-q1", "Почему вы так думаете?", "Why do you think so?", ["первых", "вопервых"], "Во-первых, это дешевле",
              context: "Katya crosses her arms and waits for your reason.", nudge: "Начните с «Во-первых…»", rephrase: "Во-первых, это дешевле.", example: "Во-первых, это дешевле"),
            b("ru-glob-argue-q2", "Какие у этого плюсы и минусы?", "What are the pros and cons?", ["одной", "другой"], "С одной стороны, это быстро, а с другой — дорого",
              context: "She weighs two cups on her palms like a scale.", nudge: "С одной стороны… а с другой…", rephrase: "С одной стороны, это быстро, а с другой — дорого.", example: "С одной стороны, это быстро, а с другой — дорого"),
            b("ru-glob-argue-q3", "Каков ваш вывод?", "What is your conclusion?", ["заключение"], "В заключение скажу, что это того стоит",
              context: "Everyone at the table nods attentively.", nudge: "Закончите словами «В заключение…»", rephrase: "В заключение скажу, что это того стоит.", example: "В заключение скажу, что это того стоит")
          ]),

        // MARK: Skills (skill)

        t("ru-skill-cultural", "Products, practices, perspectives", "🔍",
          "Katya asks how a custom in one place compares to yours",
          "В России люди часто приходят в гости с тортом. В нашей семье это традиция. Это показывает, как важна семья. В Америке люди обычно едят быстрее.",
          [
            p("ru-skill-cultural-guests", "In Russia people often visit with a cake", "В России люди часто приходят в гости с тортом", ["россии", "гости", "тортом"],
              tip: "Приходить в гости: to come as a guest. С + instrumental: с тортом.", cue: "Что принято приносить в гости в России?", cueEnglish: "What do people usually bring when visiting in Russia?",
              nudge: "В России люди часто приходят в гости с…", example: "В Грузии гостей встречают вином"),
            p("ru-skill-cultural-family", "In our family it is a tradition", "В нашей семье это традиция", ["семье", "традиция"],
              tip: "В нашей семье: prepositional feminine -ой/-ей ending. No verb is needed: это традиция.", cue: "А в вашей семье?", cueEnglish: "And in your family?",
              nudge: "В нашей семье это…", example: "В нашей семье это обычай"),
            p("ru-skill-cultural-values", "This shows how important family is", "Это показывает, как важна семья", ["показывает", "важна", "семья"],
              tip: "Как важна…: how important…. Важна agrees with семья (feminine).", cue: "Что это показывает?", cueEnglish: "What does this show?",
              nudge: "Это показывает, как важна…", example: "Это показывает, как важен труд"),
            p("ru-skill-cultural-compare", "In America people usually eat faster", "В Америке люди обычно едят быстрее", ["америке", "едят", "быстрее"],
              tip: "Едят is the они form of есть. Быстрее is the comparative.", cue: "А как это в вашей стране?", cueEnglish: "And how is it in your country?",
              nudge: "В Америке люди обычно…", example: "В Италии люди обычно едят дольше")
          ],
          [
            b("ru-skill-cultural-q1", "Что принято приносить в гости в России?", "What do people usually bring when visiting in Russia?", ["тортом"], "В России люди часто приходят в гости с тортом",
              context: "Katya sets out a cake on the table.", nudge: "В России люди часто приходят в гости с…", rephrase: "В России люди часто приходят в гости с тортом.", example: "В России люди часто приходят в гости с тортом"),
            b("ru-skill-cultural-q2", "А в вашей семье?", "And in your family?", ["традиция"], "В нашей семье это традиция",
              context: "She asks you to compare customs.", nudge: "В нашей семье это…", rephrase: "В нашей семье это традиция.", example: "В нашей семье это традиция"),
            b("ru-skill-cultural-q3", "Что это показывает?", "What does this show?", ["важна"], "Это показывает, как важна семья",
              context: "Katya looks around the full table.", nudge: "Это показывает, как важна…", rephrase: "Это показывает, как важна семья.", example: "Это показывает, как важна семья")
          ]),

        t("ru-skill-qa", "Answering follow-up questions", "🎙️",
          "Katya asks follow-up questions about your research",
          "Эти данные есть в одной статье. Меня удивило, что цифра такая высокая. Мой источник — интервью с учёным. Мне кажется, что культура меняется со временем.",
          [
            p("ru-skill-qa-data", "These data are in one article", "Эти данные есть в одной статье", ["данные", "статье"],
              tip: "Данные is plural. В статье: prepositional of статья.", cue: "Откуда у вас эти данные?", cueEnglish: "Where did you get these data?",
              nudge: "Эти данные есть в одной…", example: "Эти цифры есть в отчёте"),
            p("ru-skill-qa-surprise", "It surprised me that the figure is so high", "Меня удивило, что цифра такая высокая", ["удивило", "цифра", "высокая"],
              tip: "Меня удивило, что… The thing that surprises is the subject, so the verb is neuter: удивило.", cue: "Что вас удивило?", cueEnglish: "What surprised you?",
              nudge: "Меня удивило, что…", example: "Меня удивило, что цена такая низкая"),
            p("ru-skill-qa-source", "My source is an interview with a scientist", "Мой источник — интервью с учёным", ["источник", "интервью", "ученым"],
              tip: "С + instrumental: с учёным. Интервью is a neuter noun that never changes.", cue: "Какой у вас источник?", cueEnglish: "What is your source?",
              nudge: "Мой источник — интервью с…", example: "Мой источник — разговор с врачом"),
            p("ru-skill-qa-culture", "I think that culture changes over time", "Мне кажется, что культура меняется со временем", ["кажется", "культура", "временем"],
              tip: "Мне кажется, что… is a softer way to give an opinion. Со временем: over time, instrumental of время.", cue: "Как вы думаете, что происходит с культурой?", cueEnglish: "What do you think happens to culture?",
              nudge: "Мне кажется, что культура…", example: "Мне кажется, что язык тоже меняется")
          ],
          [
            b("ru-skill-qa-q1", "Откуда у вас эти данные?", "Where did you get these data?", ["статье"], "Эти данные есть в одной статье",
              context: "Katya taps the printed article.", nudge: "Эти данные есть в одной…", rephrase: "Эти данные есть в одной статье.", example: "Эти данные есть в одной статье"),
            b("ru-skill-qa-q2", "Что вас удивило?", "What surprised you?", ["цифра"], "Меня удивило, что цифра такая высокая",
              context: "She points at a number in the chart.", nudge: "Меня удивило, что…", rephrase: "Меня удивило, что цифра такая высокая.", example: "Меня удивило, что цифра такая высокая"),
            b("ru-skill-qa-q3", "Какой у вас источник?", "What is your source?", ["интервью"], "Мой источник — интервью с учёным",
              context: "Katya makes a note on her pad.", nudge: "Мой источник — интервью с…", rephrase: "Мой источник — интервью с учёным.", example: "Мой источник — интервью с учёным")
          ]),

        t("ru-skill-talk", "A one-minute talk", "🎤",
          "Katya asks you to present on a topic you researched",
          "Сегодня я хочу рассказать вам об одной важной теме. По моему мнению, еда объединяет семьи. В конце я хочу дать вам совет. Большое спасибо за внимание.",
          [
            p("ru-skill-talk-open", "Today I want to tell you about one important topic", "Сегодня я хочу рассказать вам об одной важной теме", ["сегодня", "рассказать", "теме"],
              tip: "Рассказать вам о/об + prepositional: об одной теме. Об before a vowel sound. Вам is the polite or plural you.", cue: "С чего вы начнёте выступление?", cueEnglish: "How will you open your talk?",
              nudge: "Сегодня я хочу рассказать вам об…", example: "Сегодня я хочу рассказать вам о своём городе"),
            p("ru-skill-talk-opinion", "In my opinion food unites families", "По моему мнению, еда объединяет семьи", ["мнению", "еда", "объединяет"],
              tip: "По моему мнению: in my opinion. По + dative. Объединять + accusative: to unite.", cue: "Каково ваше мнение?", cueEnglish: "What is your opinion?",
              nudge: "По моему мнению, еда…", example: "По моему мнению, это важно"),
            p("ru-skill-talk-advice", "At the end I want to give you some advice", "В конце я хочу дать вам совет", ["конце", "совет"],
              tip: "В конце: at the end, prepositional of конец. Дать вам совет: to give you advice.", cue: "Что вы скажете в конце выступления?", cueEnglish: "What will you say at the end of your talk?",
              nudge: "В конце я хочу дать вам…", example: "В конце я хочу дать вам пример"),
            p("ru-skill-talk-thanks", "Thank you very much for your attention", "Большое спасибо за внимание", ["спасибо", "внимание"],
              tip: "За + accusative: за внимание. It is the standard way to end a talk.", cue: "Выступление закончено. Что вы скажете?", cueEnglish: "Your talk is over. What do you say?",
              nudge: "Большое спасибо за…", example: "Большое спасибо за помощь")
          ],
          [
            b("ru-skill-talk-q1", "С чего вы начнёте выступление?", "How will you open your talk?", ["сегодня"], "Сегодня я хочу рассказать вам об одной важной теме",
              context: "Katya sits in the front row and nods.", nudge: "Сегодня я хочу рассказать вам об…", rephrase: "Сегодня я хочу рассказать вам об одной важной теме.", example: "Сегодня я хочу рассказать вам об одной важной теме"),
            b("ru-skill-talk-q2", "Каково ваше мнение?", "What is your opinion?", ["еда"], "По моему мнению, еда объединяет семьи",
              context: "She jots down a note while you speak.", nudge: "По моему мнению, еда…", rephrase: "По моему мнению, еда объединяет семьи.", example: "По моему мнению, еда объединяет семьи"),
            b("ru-skill-talk-q3", "Выступление закончено. Что вы скажете?", "Your talk is over. What do you say?", ["внимание"], "Большое спасибо за внимание",
              context: "Your last slide is on the screen.", nudge: "Большое спасибо за…", rephrase: "Большое спасибо за внимание.", example: "Большое спасибо за внимание")
          ])
    ]

    /// Grammar lessons that sit in the later culture stage. The rest of the grammar lessons are community stage.
    static let lateGrammar: Set<String> = [
        "ru-gram-compare", "ru-gram-cond", "ru-gram-perfect",
        "ru-gram-relative", "ru-gram-subj", "ru-gram-passive"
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
