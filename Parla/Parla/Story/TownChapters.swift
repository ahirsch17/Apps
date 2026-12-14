import Foundation

/// Each town's own chapter titles and story lines, keyed by lesson kind (see StoryKind). The lessons underneath are
/// built the same way in every language, so the story is what makes a second town feel new.
enum TownChapters {
    struct Beat {
        let title: String
        let story: String
    }

    static func beat(language: Language, kind: String) -> Beat? {
        guard let beats = table[language] else { return nil }
        if let beat = beats[kind] { return beat }
        guard let dash = kind.firstIndex(of: "-") else { return nil }
        let area = String(kind[..<dash])
        let slug = String(kind[kind.index(after: dash)...])
        if let beat = beats[slug] { return beat }
        if let mapped = remap[slug], let beat = beats[mapped] { return beat }
        if let mapped = remap[area], let beat = beats[mapped] { return beat }
        return beats[area]
    }

    /// Why this chapter matters, rotated through the course.
    static func stake(language: Language, index: Int) -> String {
        let lines = stakes[language] ?? []
        return lines.isEmpty ? "Say it out loud until it sounds like you." : lines[index % lines.count]
    }

    private static func b(_ title: String, _ story: String) -> Beat { Beat(title: title, story: story) }

    /// Maps advanced lesson slugs (and a few area names) onto existing base chapter keys.
    private static let remap: [String: String] = [
        "social": "friends",
        "world": "roots",
        "customs": "holidays",
        "visual": "art",
        "music": "art",
        "fashion": "art",
        "architecture": "design",
        "phone": "tech",
        "innov": "tech",
        "everyday": "tech",
        "impact": "tech",
        "career": "change",
        "health": "change",
        "leisure": "change",
        "media": "change",
        "changed": "change",
        "travel": "change",
        "global": "planet",
        "climate": "planet",
        "history": "planet",
        "policy": "planet",
        "argue": "argue",
        "cultural": "argue",
        "qa": "argue",
        "talk": "argue",
        "identity": "gram",
        "past": "gram",
        "pron": "gram",
        "pofor": "gram",
        "compare": "gram",
        "cond": "gram",
        "perfect": "gram",
        "relative": "gram",
        "subj": "gram",
        "passive": "gram"
    ]

    private static let stakes: [Language: [String]] = [
        .portuguese: [
            "Every line you say is one less smile-and-nod.",
            "Bahia talks fast and forgives slow. Answer back.",
            "This is how a stranger at the padaria becomes a regular."
        ],
        .italian: [
            "In a town this small, everyone hears you try. That's the point.",
            "Say it with your hands if you must, but say it.",
            "This is how the bar stops calling you the foreigner."
        ],
        .german: [
            "Clear and on time. Say it, and the town makes room for you.",
            "Nobody here minds mistakes. They mind silence.",
            "This is how a new face at the bakery becomes a regular."
        ],
        .tagalog: [
            "Answer in Tagalog, even halfway. People light up when you try.",
            "Every line is one less switch back to English.",
            "This is how the carinderia starts saving you a seat."
        ],
        .korean: [
            "Say it out loud. Busan is kind to people who try.",
            "Every line is one less nod and smile.",
            "This is how the snack bar learns your usual."
        ],
        .hindi: [
            "Say it out loud. The old city warms to anyone who tries.",
            "Every line is one less answer in English.",
            "This is how the chai stall learns your name."
        ],
        .mandarin: [
            "Say it out loud. Tones get easier the more you use them.",
            "Every line is one less silent smile.",
            "This is how the teahouse starts pouring your usual."
        ],
        .russian: [
            "Say it out loud. People here warm up slowly, and for good.",
            "Every line is one less nod at the counter.",
            "This is how the bakery starts setting your loaf aside."
        ]
    ]

    private static let table: [Language: [String: Beat]] = [
        .portuguese: [
            "you": b("Café com Leite at Six", "The padaria opens at six. Júlia pours you a café com leite before the first customers and asks who you are."),
            "sv-repair": b("Slow Down, Júlia", "Júlia talks the way Bahia does: fast, warm, words melting together. Stop her, ask again, and get what you need."),
            "feel": b("Day Two, Still Here", "Your second morning in town. Júlia asks how you're holding up, and she actually waits for the answer."),
            "weather": b("Rain on the Square", "A tropical shower rolls over the square and is gone in ten minutes. Everyone at the counter has an opinion about the sky."),
            "sv-prices": b("Change from the Till", "Júlia lets you work the till. Learn how reais are built, then say back amounts you haven't memorized."),
            "sv-clock": b("Before the Rush", "The padaria fills at opening. Ask the time, say when you get off, and pick a meet-up hour — not one fixed clock line."),
            "way": b("The Road to the Beach", "Seu Tonho needs an order taken to a kiosk on the beach. Ask how to get to the station and the sea."),
            "sv-way": b("Lost on the Ladeiras", "The old streets climb and twist. Ask a stranger the way, then help a tourist who is even more lost than you."),
            "home": b("A Room with Blue Shutters", "Your first small room, with blue shutters over the street. Make it yours, one word at a time."),
            "sv-shop": b("The Mercadinho", "You need soap, rice and a phone charger. The corner market has almost everything, except what you came for."),
            "sv-eat": b("Lunch by the Kilo", "A buffet where you pay by weight. Order, ask what's in it, and pay before Júlia's break ends."),
            "work": b("What Keeps You Busy", "Between customers, Júlia asks what you do all week. Seu Tonho pretends not to listen."),
            "past": b("How Yesterday Went", "Júlia wants yesterday from start to finish, including the part where you got on the wrong bus."),
            "family": b("Sunday Lunch", "Sunday lunch at Júlia's family's table goes on for hours, and everyone wants to hear about yours."),
            "sv-describe": b("The Thing Without a Name", "You need something and don't know the word for it. Describe what it looks like, what it's for, and where it goes."),
            "friends": b("Friday at the Barraca", "Bia's friends are heading to a beach bar on Friday night. Make the plan, and say yes like you mean it."),
            "sv-trouble": b("The Wrong Order", "A wrong order, a lost wallet, a clerk who says it's not up to him. Stay calm and fix it in Portuguese."),
            "city": b("Salvador or Here", "Júlia's cousin visits from Salvador and can't believe how slow life is here. Compare the city with the town."),
            "childhood": b("When You Were Small", "Dona Lourdes tells you about the town when she was a girl. She wants one of your stories back."),
            "community": b("Saturday at the Feira", "Dona Cida needs a hand at her stall. Offer help, take orders, and talk to everyone who stops."),
            "roots": b("Where Your People Are From", "At the feira, someone asks where your family is from. The answer is longer than you expected."),
            "holidays": b("São João Is Coming", "June means bonfires, forró and corn in every kitchen. Talk about the celebrations people wait all year for."),
            "register": b("Senhor, Senhora, Você", "Seu Tonho, an old neighbor, and Bia each need a different you. Choose how to speak to each."),
            "art": b("Drums in the Square", "A drum group practices in the square every Tuesday night. Talk about the music and art you love."),
            "design": b("Painted Walls", "The old houses around the square are painted every color. Describe them, and what they say about the town."),
            "tech": b("The Phone at the Counter", "Júlia has banned phones at the counter. Talk about how phones shape the day."),
            "science": b("What the Doctor Said", "You feel run down after a long week. Describe how you feel, and what the science says."),
            "change": b("Before the Road", "Seu Tonho remembers the padaria before the road was paved. Compare how life was with how it is now."),
            "planet": b("What the Town Should Do", "The town is arguing about the beach and the buses. Say what it should do, and what we owe the future."),
            "argue": b("Your Case, Your Words", "Júlia disagrees with you about something that matters. Make your case clearly, then hear hers."),
            "fam": b("Neighbors and Kin", "Júlia walks you deeper into family tables, childhood streets, and the neighbors who keep this town whole."),
            "gram": b("Grammar with Júlia", "Between pours, Júlia slows the language down and makes you say it clean: tense, person, and the little words that hold a sentence."),
            "lang": b("How Bahia Speaks", "Seu Tonho, Bia and the feira each have their own Portuguese. Learn the register, the roots, and the world inside the words."),
            "sci": b("Science at the Counter", "From phone chargers to what the doctor said, Júlia wants the everyday science of how you live."),
            "cont": b("Life as It Is Now", "Careers, health, leisure and the feed on everyone's phone: talk about contemporary life the way this town actually lives it."),
            "glob": b("Bigger Than the Square", "Climate, history and policy reach even this beach town. Júlia wants your take on the wider world."),
            "skill": b("Hold the Conversation", "Cultural sense, sharp questions, and the nerve to talk it through: practice the skills that keep a real talk going with Júlia.")
        ],
        .italian: [
            "you": b("Espresso at the Counter", "Here you drink coffee standing up. Giulia slides an espresso across the bar and asks who you are."),
            "feel": b("Day Two", "Your second morning. Giulia asks how you're holding up, and she already remembers your name."),
            "weather": b("Fog in the Valley", "Morning fog fills the valley below the walls. Everyone in the piazza has a forecast."),
            "way": b("The Bus Down the Hill", "You need the train station in the valley, then the coast. Ask the way before the last bus leaves."),
            "home": b("Green Shutters", "Your first small room has green shutters over a stone alley. Make it yours."),
            "work": b("What Keeps You Busy", "Between espressos, Giulia asks what you do all week. Signor Bruno listens from the register."),
            "past": b("How Yesterday Went", "Giulia wants the story of yesterday, start to finish, with all the detours."),
            "family": b("Sunday Calls", "Giulia's family calls every Sunday, all at once. She wants to know about yours."),
            "friends": b("Aperitivo at Seven", "Chiara and her friends meet for aperitivo at seven. Make the plan, and show up."),
            "city": b("Florence or Here", "Chiara works in Florence and comes home on weekends. Compare the city's rush with the town's slow evenings."),
            "childhood": b("When You Were Little", "Nonna Pia tells you about the town when she was a girl. She wants a story back."),
            "community": b("The Sagra", "The town food festival is this weekend. Help the neighbors set up the street fair."),
            "roots": b("Where You're From", "In a town where families go back centuries, everyone wants to know where yours comes from."),
            "holidays": b("Panettone or Pandoro", "Christmas is coming and the bar has strong opinions. Compare holiday tables, stories and traditions."),
            "register": b("Lei or Tu", "Signor Bruno is Lei. Chiara is tu. Nonna Pia is definitely Lei. Learn when to switch."),
            "art": b("Frescoes and Street Music", "There's a fresco inside the church and a guitarist on its steps. Talk about what you find beautiful."),
            "design": b("Old Stone, New Style", "Medieval walls, and a design shop inside them. Notice the old next to the new."),
            "tech": b("No Phones at Dinner", "Giulia's family has one rule at the table: no phones. Weigh convenience against distraction."),
            "science": b("Sleep, Coffee and Facts", "Signor Bruno swears espresso helps him sleep. Talk about health studies and what's reliable."),
            "change": b("Before the Cars", "Nonna Pia remembers the piazza before cars. Reflect on how daily rhythm has changed."),
            "planet": b("Trains, Water, Tomorrow", "The town council is arguing about the train line and the water supply. Say what you would do."),
            "argue": b("Make Your Case", "Giulia disagrees with you, loudly and happily. Build a balanced argument and hold your ground."),
            "fam": b("Family Tables", "Giulia draws you into childhood stories, Sunday calls, and the neighbors who still know everyone's name."),
            "gram": b("Grammar at the Bar", "Giulia corrects you kindly between espressos: endings, order, and the shapes that make Italian feel right."),
            "lang": b("The Town's Italian", "Signor Bruno, Chiara and Nonna Pia each speak a different layer of the language. Learn register, customs and where the words come from."),
            "sci": b("Science in Daily Life", "Phones at dinner, sleep, and what counts as a fact: Giulia wants the science of how you live."),
            "cont": b("Life Right Now", "Work, health, leisure and the news on Chiara's phone: talk about contemporary life as this hill town feels it."),
            "glob": b("Beyond the Walls", "Climate, history and policy climb even these medieval streets. Giulia wants your view of the wider world."),
            "skill": b("Keep Talking", "Cultural sense, good questions, and a real exchange: practice the skills that let you hold your own with Giulia.")
        ],
        .german: [
            "you": b("Brötchen by Seven", "The bakery opens at six and the regulars come at seven. Anna hands you a pretzel and asks who you are."),
            "feel": b("First Morning", "Your first real morning here. Anna asks how you are, and here that's a real question."),
            "weather": b("Rain Again", "Clouds over the hills, then sun, then rain. The bakery discusses the weather like it's the news."),
            "way": b("The Train Before Dusk", "You need the station and the right platform before it gets dark. Ask the way."),
            "home": b("A Room Above the Bakery", "Your first room is under a sloped roof above the ovens, and it smells like bread. Make it yours."),
            "work": b("What You Do All Week", "Between customers, Anna asks how you spend your weekdays. Herr Maier wants to know too."),
            "past": b("Yesterday, Verb Last", "Anna wants to hear what happened yesterday. The verb goes at the end, so hold your nerve."),
            "family": b("Photos from Home", "Over coffee and cake, Anna asks to see photos of the people back home."),
            "friends": b("Saturday Plans", "Anna and Lena are hiking on Saturday and grilling after. Make the plan."),
            "city": b("Munich or Here", "Lena moved here from Munich. Compare your hometown with a town where everything closes on Sunday."),
            "childhood": b("When You Were Small", "Frau Brandt remembers the town as a girl, and she wants one of your memories."),
            "community": b("The Saturday Market", "Frau Huber needs volunteers at the Saturday market. Pitch in and talk to everyone."),
            "roots": b("Where You Come From", "At the regulars' table, someone asks where your family comes from and what you spoke at home."),
            "holidays": b("The Christmas Market", "Mulled wine, carols and candles on the market square. Trade favorite family traditions."),
            "register": b("Sie or Du?", "Herr Maier is Sie. Lena is du. Getting it wrong is the fastest way to be noticed."),
            "art": b("Brass in the Square", "A brass band plays the square on Sunday, and someone painted a mural behind it. Talk about what moves you."),
            "design": b("Half-Timbered and Glass", "Old half-timbered houses stand beside a new glass town hall. Talk about what you notice."),
            "tech": b("Offline on Sunday", "Anna leaves her phone at home on Sundays. Do notifications help, or just distract?"),
            "science": b("Fresh Air and Facts", "Everyone here swears by fresh air. Talk about a study on sleep and daily habits."),
            "change": b("Ten Years On", "Herr Maier's grandfather baked in the same oven. Look back at how routines have changed."),
            "planet": b("If You Were Mayor", "The council is debating trains, water and wind turbines on the hill. Say what you'd do."),
            "argue": b("Make Your Case", "Lena loves a good debate. Weigh both sides and defend your conclusion."),
            "fam": b("Family and Neighbors", "Anna walks you through childhood memories, family photos, and the neighbors who still bake for each other."),
            "gram": b("Grammar with Anna", "Between customers, Anna slows German down: cases, word order, and the endings that make a sentence land."),
            "lang": b("How This Town Speaks", "Herr Maier, Lena and Frau Brandt each need a different German. Learn register, customs and the language's wider world."),
            "sci": b("Science in the Day", "Phones left at home, fresh air, and what a study actually says: Anna wants the science of everyday life."),
            "cont": b("How Life Runs Now", "Careers, health, leisure and media fill the bakery talk. Describe contemporary life as this town lives it."),
            "glob": b("Past the Hills", "Climate, history and policy reach the bakery line too. Anna wants your take on the bigger picture."),
            "skill": b("Talk It Through", "Cultural sense, clear answers, and a solid case: practice the skills that keep a real conversation with Anna going.")
        ],
        .tagalog: [
            "you": b("Kain Na!", "Maya sets down rice and adobo before you can order, and asks who you are."),
            "feel": b("Kumusta Ka?", "Your second morning by the sea. Maya asks how you are, and the whole carinderia waits for the answer."),
            "weather": b("Before the Rain", "Hot sun, then dark clouds over the bay. It's rainy season, and everyone has advice about the sky."),
            "way": b("Which Jeepney?", "You need to get to the port. Ask the way, and which jeepney goes there."),
            "home": b("A Room Near the Plaza", "Your first rented room has a fan and a window over the street. Make it feel like yours."),
            "work": b("What Keeps You Busy", "Between lunch rushes, Maya asks what you do all week. Mang Ramon listens from the kitchen."),
            "past": b("Kahapon", "Maya wants yesterday's story, morning to night."),
            "family": b("Missing Home", "Maya's whole family lives on one street. She asks about yours, and whether you miss them."),
            "friends": b("Videoke on Saturday", "Joy's friends are doing videoke on Saturday. Make the plan, and pick a song."),
            "city": b("Manila or Here", "Joy worked in Manila for years. Compare the traffic and rush with a town where everyone knows everyone."),
            "childhood": b("When You Were Small", "Lola Ising remembers the town before the highway. She wants one of your stories."),
            "community": b("Bayanihan", "The neighbors are helping a family move house. Pitch in and talk to everyone."),
            "roots": b("Taga-saan Ka?", "Everyone asks where you're from, and where your family is from. The answer is a story."),
            "holidays": b("The Town Fiesta", "The fiesta for the patron saint fills the plaza with food and music. Talk about keeping customs alive."),
            "register": b("Po and Opo", "With Lola Ising you say po and opo. With Joy you don't. Learn when to use them."),
            "art": b("Songs on the Seawall", "A mural is going up on the seawall, and someone is always singing. Talk about what moves you."),
            "design": b("Wood and Glass", "Old wooden houses with capiz windows stand beside a new glass resort. Talk about the buildings."),
            "tech": b("Phones at the Table", "Everyone's phone is out at dinner. Weigh convenience against talking face to face."),
            "science": b("Ginger Tea and Facts", "Mang Ramon swears by ginger tea. Talk about health habits and checking facts."),
            "change": b("Before the Screens", "Lola Ising remembers when the town had one road and no screens. Compare then and now."),
            "planet": b("After the Typhoon", "After the last typhoon, the town is debating the sea, transport and the next generation. Say what you'd do."),
            "argue": b("Make Your Case", "Maya disagrees with you. Build a clear argument, step by step."),
            "fam": b("Kapamilya", "Maya takes you deeper into childhood streets, family under one roof, and the neighbors who still show up for everyone."),
            "gram": b("Grammar with Maya", "Between lunch rushes, Maya slows Tagalog down: markers, aspect, and the lines that make a sentence feel natural."),
            "lang": b("How the Bay Speaks", "Mang Ramon, Joy and Lola Ising each need a different Tagalog. Learn po and opo, customs, and the wider world of the language."),
            "sci": b("Science by the Sea", "Phones at the table, ginger tea, and what the facts say: Maya wants the everyday science of how you live."),
            "cont": b("Life Today", "Work, health, leisure and the feed on Joy's phone: talk about contemporary life the way this bay town lives it."),
            "glob": b("Past the Plaza", "Climate, history and policy matter after every typhoon. Maya wants your view of the wider world."),
            "skill": b("Keep the Talk Going", "Cultural sense, good questions, and clear answers: practice the skills that let you hold a real conversation with Maya.")
        ],
        .korean: [
            "you": b("Two Cups of Barley Tea", "Jiyeon sets down two cups of barley tea at the snack bar and asks who you are."),
            "feel": b("Day Two", "Your second morning. Jiyeon asks how you're doing over a plate of kimbap."),
            "weather": b("Wind Off the Sea", "Clear sky, cold wind, or monsoon rain: Busan weather changes fast, and everyone comments."),
            "way": b("The Last Subway", "You need the subway station and the right exit to get across town. Ask before the last train."),
            "home": b("A Room with a Warm Floor", "Your first small room has a heated floor and a window on the hill. Make it yours."),
            "work": b("Work and Study", "Between orders, Jiyeon asks what you do all week. Mr. Park listens while he rolls kimbap."),
            "past": b("Yesterday", "Jiyeon wants to hear about yesterday. Tell it in the past tense, start to finish."),
            "family": b("Family Photos", "Jiyeon shows you photos from her grandmother's birthday and asks about your family."),
            "friends": b("Beach, Then Chicken", "Minji wants to hit the beach on Saturday, then fried chicken after. Make the plan."),
            "city": b("Seoul or Busan", "Minji moved down from Seoul. Compare the capital's rush with a quiet neighborhood by the sea."),
            "childhood": b("Grandma's Cooking", "Grandma Oh tells you about the hillside when she was young. Share a memory of your own."),
            "community": b("Sunday Volunteers", "The neighborhood is cleaning the beach on Sunday, and the kids need help with homework. Volunteer."),
            "roots": b("Where You're From", "People here ask your hometown early. Talk about roots, home languages, and the bridges between them."),
            "holidays": b("The Chuseok Table", "Chuseok means the whole family, rice cakes, and many questions. Talk about holiday gatherings."),
            "register": b("존댓말 at Dinner", "With Grandma Oh you use 존댓말. With Minji, 반말. Learn when to switch."),
            "art": b("Murals on the Stairs", "The hillside village is covered in murals, and buskers play by the beach. Talk about art in daily life."),
            "design": b("Hanok and Glass", "A hanok roof sits in the shadow of a glass tower. Talk about old and new buildings."),
            "tech": b("Everything on Your Phone", "Here everything runs on a phone. Weigh convenience against being really present."),
            "science": b("Check the Source", "Minji sends you a health article every morning. Read it critically and check where it came from."),
            "change": b("Before the Delivery Apps", "Mr. Park remembers the snack bar before delivery apps. Talk about how the pace has changed."),
            "planet": b("Transit and Tomorrow", "The city is debating subway lines, clean water and the future. Say what you'd choose."),
            "argue": b("Make Your Case", "Jiyeon wants your argument, structured and balanced."),
            "fam": b("Family on the Hill", "Jiyeon walks you into childhood stories, grandmother's cooking, and the neighbors who still watch out for each other."),
            "gram": b("Grammar with Jiyeon", "Between kimbap orders, Jiyeon slows Korean down: endings, honorifics, and the shapes that make a sentence land."),
            "lang": b("How Busan Speaks", "Mr. Park, Minji and Grandma Oh each need a different Korean. Learn 존댓말, customs, and the wider world of the language."),
            "sci": b("Science in the Day", "Everything on your phone, health tips, and what the source says: Jiyeon wants the everyday science of how you live."),
            "cont": b("Life Right Now", "Careers, health, leisure and media fill the snack-bar talk. Describe contemporary life as this hillside lives it."),
            "glob": b("Past the Harbor", "Climate, history and policy reach even this quiet street. Jiyeon wants your take on the bigger picture."),
            "skill": b("Hold Your Own", "Cultural sense, clear answers, and a real exchange: practice the skills that keep a conversation with Jiyeon going.")
        ],
        .hindi: [
            "you": b("Chai in a Clay Cup", "Priya pours chai into a clay cup at the stall and asks who you are."),
            "feel": b("Day Two", "Your second morning. Priya asks how you are, and Sharma-ji pours you a second cup."),
            "weather": b("Before the Monsoon", "Hot sun, dust, then the first monsoon clouds over the bazaar. Everyone at the stall watches the sky."),
            "way": b("The Railway Station", "You need the railway station, then a bus. Ask the way before the crowds."),
            "home": b("A Room Off the Lane", "Your first rented room is off a narrow lane, with a fan and a window on the rooftops. Make it yours."),
            "work": b("Work and Study", "Between customers, Priya asks what you do all week."),
            "past": b("Yesterday", "Priya wants to hear what happened yesterday, from morning chai to night."),
            "family": b("Brothers, Sisters, Parents", "Priya's whole family lives under one roof. She shows you photos and asks about yours."),
            "friends": b("Sunday at the Fort", "Neha wants to climb up to the fort on Sunday with her friends. Make the plan."),
            "city": b("Delhi or Here", "Neha grew up in Delhi. Compare the capital's traffic with the old city's lanes."),
            "childhood": b("Kites on the Roof", "Meera Aunty remembers flying kites from the rooftops as a girl. Share a memory of your own."),
            "community": b("Helping Out", "The neighbors are planting trees in the park on Sunday. Volunteer and talk to everyone."),
            "roots": b("Where You're From", "Everyone wants to know where your family is from, and which language they spoke at home."),
            "holidays": b("Diwali Lights", "Diwali means lamps on every roof, sweets and family. Talk about festivals and traditions."),
            "register": b("आप or तुम", "Sharma-ji is आप. Neha is तुम. Learn when to switch."),
            "art": b("Music in the Courtyard", "A classical singer performs in a courtyard at night. Talk about music, art and what moves you."),
            "design": b("Pink Stone, New Glass", "Carved sandstone arches stand beside new glass towers. Talk about the buildings."),
            "tech": b("Phones Everywhere", "Everyone pays by phone now, even at the chai stall. Balance convenience with real attention."),
            "science": b("Ginger, Tulsi and Facts", "Sharma-ji swears by ginger and tulsi in his chai. Talk about health studies and reliable sources."),
            "change": b("Then and Now", "Sharma-ji's father ran the same stall. Compare slower times with faster days."),
            "planet": b("Water and Tomorrow", "The city is debating water, buses and the heat. Say what we owe the next generation."),
            "argue": b("Make Your Case", "Priya disagrees with you. Weigh both sides and make a clear case."),
            "fam": b("Family in the Lane", "Priya draws you into childhood rooftops, brothers and sisters, and the neighbors who still share everything."),
            "gram": b("Grammar with Priya", "Between cups of chai, Priya slows Hindi down: verb forms, postpositions, and the lines that make a sentence feel right."),
            "lang": b("How the Old City Speaks", "Sharma-ji, Neha and Meera Aunty each need a different Hindi. Learn आप and तुम, customs, and the wider world of the language."),
            "sci": b("Science at the Stall", "Phones everywhere, ginger and tulsi, and what the studies say: Priya wants the everyday science of how you live."),
            "cont": b("Life as It Runs", "Work, health, leisure and media fill the stall talk. Describe contemporary life the way the bazaar feels it."),
            "glob": b("Past the Fort", "Climate, history and policy matter in the heat. Priya wants your view of the wider world."),
            "skill": b("Keep the Talk Alive", "Cultural sense, good questions, and a clear case: practice the skills that let you hold a real conversation with Priya.")
        ],
        .mandarin: [
            "you": b("Jasmine Tea", "Lin pours hot jasmine tea in the teahouse and asks who you are."),
            "feel": b("Day Two", "Your second morning by the canal. Lin asks how you feel, and refills your cup."),
            "weather": b("Mist on the Canal", "Mist over the water in the morning, sun by noon, rain by evening. Everyone checks the sky."),
            "way": b("The Subway to the City", "You're heading into Hangzhou for the day. Ask the way to the subway station."),
            "home": b("A Sunlit Room", "Your first small room gets the morning sun over the rooftops. Make it yours."),
            "work": b("Work and Study", "Between pots of tea, Lin asks what you do all week. Boss Wang listens from behind the counter."),
            "past": b("What You Did Yesterday", "Lin wants to hear about yesterday. 了 does a lot of work here."),
            "family": b("Family Photos", "Lin shows you photos from the last family reunion and asks about yours."),
            "friends": b("Weekend Plans", "Xiaoyu wants to rent bikes around the lake on Saturday. Make the plan."),
            "city": b("Shanghai or Here", "Xiaoyu commutes to Shanghai. Compare the big city's speed with the canal town's quiet."),
            "childhood": b("Summer Games", "Grandma Zhou remembers the canal before the tourists. Share a memory of your own."),
            "community": b("The Community Garden", "The neighbors need help in the community garden and the little library. Volunteer."),
            "roots": b("Where Your Family Is From", "Everyone asks where your family is from, and what dialect they spoke at home."),
            "holidays": b("Lanterns and Reunions", "Spring Festival means a reunion dinner and lanterns over the water. Talk about holiday dishes."),
            "register": b("您 or 你", "Boss Wang gets 您. Xiaoyu gets 你. Learn when to switch, warmly."),
            "art": b("Folk Songs on the Bridge", "An old man plays the erhu on the stone bridge every evening. Talk about art across generations."),
            "design": b("Tile Roofs and Glass", "Old courtyard roofs sit in front of a glass skyline. Talk about the buildings."),
            "tech": b("One App for Everything", "You pay, ride and order with one app. Weigh convenience against focus."),
            "science": b("Sleep and Sources", "Xiaoyu forwards you health tips every day. Talk about studies, sleep and checking sources."),
            "change": b("Old Pace, New Speed", "Boss Wang remembers the teahouse before the high-speed train. Compare the old pace with the new."),
            "planet": b("Transit and Tomorrow", "The city is debating transit and clean water. Say what we owe the next generation."),
            "argue": b("Make Your Case", "Lin wants a structured, balanced case. Make yours."),
            "fam": b("Family by the Canal", "Lin walks you into reunion photos, childhood summers, and the neighbors who still share the garden."),
            "gram": b("Grammar with Lin", "Between pots of tea, Lin slows Mandarin down: particles, 了, and the shapes that make a sentence land."),
            "lang": b("How the Canal Speaks", "Boss Wang, Xiaoyu and Grandma Zhou each need a different Mandarin. Learn 您 and 你, customs, and the wider world of the language."),
            "sci": b("Science in Daily Life", "One app for everything, sleep tips, and what the source says: Lin wants the everyday science of how you live."),
            "cont": b("Life Right Now", "Careers, health, leisure and media fill the teahouse talk. Describe contemporary life as this canal town lives it."),
            "glob": b("Past the Bridge", "Climate, history and policy reach even this quiet water. Lin wants your take on the bigger picture."),
            "skill": b("Hold the Exchange", "Cultural sense, clear answers, and a balanced case: practice the skills that keep a real conversation with Lin going.")
        ],
        .russian: [
            "you": b("Tea at the Counter", "Katya pours you hot tea at the bakery counter and asks who you are."),
            "feel": b("Day Two", "Your second morning. Katya asks how you feel, and she means it."),
            "weather": b("Northern Sky", "Snow, then sun, then a sky so clear it hurts. The bakery line talks about nothing else."),
            "way": b("Into Kazan", "You're heading into Kazan for the day. Find the metro, then the right bus home."),
            "home": b("A Quiet Room", "Your first rented room has a radiator, a samovar and a window on the river. Make it yours."),
            "work": b("Work and Study", "Between customers, Katya asks what you do all week. Viktor Petrovich listens from the back."),
            "past": b("Yesterday", "Katya wants to hear about yesterday. The endings change with who did it, so listen."),
            "family": b("Family Photos", "Katya shows you photos from her grandmother's dacha and asks about your family."),
            "friends": b("Weekend Plans", "Dasha and her friends are going skating on Saturday. Make the plan."),
            "city": b("Moscow or Here", "Dasha studied in Moscow. Compare the capital's speed with a town where neighbors still knock."),
            "childhood": b("Summers at the Dacha", "Baba Valya remembers summers by the river as a girl. Share a memory of your own."),
            "community": b("Spring Clean-Up", "The neighbors are cleaning up the park after the snow melts. Volunteer and talk to everyone."),
            "roots": b("Where You're From", "People here ask where your family is from, and what languages they spoke. Kazan has many."),
            "holidays": b("New Year's Table", "New Year's Eve means a full table, a tree and family stories. Talk about living traditions."),
            "register": b("Вы or Ты", "Viktor Petrovich is вы. Dasha is ты. Learn when to switch."),
            "art": b("Songs and Murals", "Someone painted a mural on the old water tower, and the choir rehearses next door. Talk about what moves you."),
            "design": b("Old Stone, New Glass", "White-stone churches stand beside new glass towers on the river. Talk about the buildings."),
            "tech": b("Phone at the Table", "Katya's grandmother hides everyone's phone at dinner. Weigh convenience against distraction."),
            "science": b("Sleep and Sources", "Dasha read that you need more sleep in winter. Talk about health research and checking sources."),
            "change": b("Before Smartphones", "Viktor Petrovich remembers the bakery before smartphones. Compare the slower years with today."),
            "planet": b("The Mayor's Priorities", "The town is debating trains, clean water and the river. Say what you'd choose."),
            "argue": b("Make Your Case", "Katya likes a real argument. Build yours, structured and balanced."),
            "fam": b("Family by the River", "Katya draws you into dacha summers, family photos, and the neighbors who still knock without calling first."),
            "gram": b("Grammar with Katya", "Between loaves, Katya slows Russian down: endings, aspect, and the forms that make a sentence feel right."),
            "lang": b("How Kazan Speaks", "Viktor Petrovich, Dasha and Baba Valya each need a different Russian. Learn вы and ты, customs, and the wider world of the language."),
            "sci": b("Science in the Day", "Phones at the table, winter sleep, and what the research says: Katya wants the everyday science of how you live."),
            "cont": b("Life as It Is", "Work, health, leisure and media fill the bakery talk. Describe contemporary life the way this river town lives it."),
            "glob": b("Past the River", "Climate, history and policy matter even here. Katya wants your view of the wider world."),
            "skill": b("Talk It Out", "Cultural sense, sharp questions, and a solid case: practice the skills that let you hold a real conversation with Katya.")
        ]
    ]
}
