import Foundation

/// Advanced lessons for Tagalog, the same 39 lessons the Spanish AP path has, written in Tagalog.
/// Each lesson is one area: fam, gram, lang, art, sci, cont, glob or skill. The area decides its unit and stage.
enum TagalogAdvanced {
    static let topics: [PathTopic] = [
        // MARK: Families and communities (fam)

        t("fil-fam-city", "Town or city", "🏘️",
          "Maya asks where you live and what you prefer",
          "Nakatira ako sa malaking lungsod. Mas gusto ko ang tahimik na bayan. Mabigat ang trapiko sa lungsod. Sa probinsya, magkakakilala ang lahat.",
          [
            p("fil-fam-city-live", "I live in a big city", "Nakatira ako sa malaking lungsod", ["nakatira", "lungsod"],
              tip: "Nakatira means living somewhere. Malaking is malaki plus the linker ng.", cue: "Saan ka nakatira?", cueEnglish: "Where do you live?",
              nudge: "Start with Nakatira ako sa…", example: "Nakatira ako sa malaking lungsod."),
            p("fil-fam-city-prefer", "I prefer a quiet town", "Mas gusto ko ang tahimik na bayan", ["gusto", "bayan"],
              tip: "Mas gusto ko means I prefer. Bayan is a town.", cue: "Mas gusto mo ba ang lungsod o ang probinsya?", cueEnglish: "Do you prefer the city or the province?",
              nudge: "Start with Mas gusto ko…", example: "Mas gusto ko ang tahimik na bayan."),
            p("fil-fam-city-traffic", "Traffic is heavy in the city", "Mabigat ang trapiko sa lungsod", ["mabigat", "trapiko"],
              tip: "Mabigat means heavy. Filipinos say heavy traffic, not a lot of traffic.", cue: "Ano ang masama sa lungsod?", cueEnglish: "What's bad about the city?",
              nudge: "Say the traffic is heavy.", example: "Mabigat ang trapiko sa lungsod."),
            p("fil-fam-city-know", "In the province everyone knows each other", "Sa probinsya, magkakakilala ang lahat", ["probinsya", "magkakakilala"],
              tip: "Magkakakilala means everyone knows one another.", cue: "Paano naman sa probinsya?", cueEnglish: "And what about the province?",
              nudge: "Start with Sa probinsya…", example: "Sa probinsya, magkakakilala ang lahat.")
          ],
          [
            b("fil-fam-city-q1", "Saan ka nakatira?", "Where do you live?", ["lungsod"], "Nakatira ako sa malaking lungsod",
              context: "Maya pours you coffee on the terrace.", nudge: "Say you live in a big city.", rephrase: "Nakatira ako sa malaking lungsod.", example: "Nakatira ako sa malaking lungsod."),
            b("fil-fam-city-q2", "Mas gusto mo ba ang lungsod o ang probinsya?", "Do you prefer the city or the province?", ["tahimik", "bayan"], "Mas gusto ko ang tahimik na bayan",
              context: "She waves at the busy street below.", nudge: "Say you prefer a quiet town.", rephrase: "Mas gusto ko ang tahimik na bayan.", example: "Mas gusto ko ang tahimik na bayan."),
            b("fil-fam-city-q3", "Ano ang masama sa lungsod?", "What's bad about the city?", ["trapiko"], "Mabigat ang trapiko sa lungsod",
              context: "Horns blare from the avenue.", nudge: "Mention the traffic.", rephrase: "Mabigat ang trapiko sa lungsod.", example: "Mabigat ang trapiko sa lungsod.")
          ]),

        t("fil-fam-childhood", "Growing up", "🧒",
          "Maya asks what your childhood was like",
          "Noong bata ako, nakatira kami sa probinsya. Naglalaro kami sa kalye tuwing hapon. Nagluluto si Lola tuwing Linggo. Masaya ang pagkabata ko.",
          [
            p("fil-fam-childhood-young", "When I was a kid, we lived in the province", "Noong bata ako, nakatira kami sa probinsya", ["bata", "probinsya"],
              tip: "Noong + past time means back when. Bata is child.", cue: "Saan kayo nakatira noong bata ka pa?", cueEnglish: "Where did you live when you were little?",
              nudge: "Start with Noong bata ako…", example: "Noong bata ako, nakatira kami sa probinsya."),
            p("fil-fam-childhood-play", "We played in the street every afternoon", "Naglalaro kami sa kalye tuwing hapon", ["naglalaro", "kalye"],
              tip: "Naglalaro describes a habit. Noong sets the past, so it reads as used to play.", cue: "Ano ang ginagawa ninyo tuwing hapon?", cueEnglish: "What did you do every afternoon?",
              nudge: "Say what you played and where.", example: "Naglalaro kami sa kalye tuwing hapon."),
            p("fil-fam-childhood-lola", "Grandma cooked every Sunday", "Nagluluto si Lola tuwing Linggo", ["nagluluto", "lola"],
              tip: "Si goes before a person's name or title. Tuwing means every.", cue: "Sino ang nagluluto sa bahay ninyo noon?", cueEnglish: "Who cooked at your house back then?",
              nudge: "Start with Nagluluto si Lola…", example: "Nagluluto si Lola tuwing Linggo."),
            p("fil-fam-childhood-happy", "My childhood was happy", "Masaya ang pagkabata ko", ["masaya", "pagkabata"],
              tip: "Pagkabata is childhood, from bata.", cue: "Kumusta ang pagkabata mo?", cueEnglish: "How was your childhood?",
              nudge: "Say it was happy.", example: "Masaya ang pagkabata ko.")
          ],
          [
            b("fil-fam-childhood-q1", "Saan kayo nakatira noong bata ka pa?", "Where did you live when you were little?", ["probinsya"], "Noong bata ako, nakatira kami sa probinsya",
              context: "Maya looks at an old photo.", nudge: "Start with Noong bata ako…", rephrase: "Noong bata ako, nakatira kami sa probinsya.", example: "Noong bata ako, nakatira kami sa probinsya."),
            b("fil-fam-childhood-q2", "Ano ang ginagawa ninyo tuwing hapon?", "What did you do every afternoon?", ["naglalaro", "kalye"], "Naglalaro kami sa kalye tuwing hapon",
              context: "She laughs at the kids outside.", nudge: "Say you played in the street.", rephrase: "Naglalaro kami sa kalye tuwing hapon.", example: "Naglalaro kami sa kalye tuwing hapon."),
            b("fil-fam-childhood-q3", "Kumusta ang pagkabata mo?", "How was your childhood?", ["masaya"], "Masaya ang pagkabata ko",
              context: "The photo shows you with your cousins.", nudge: "Say it was happy.", rephrase: "Masaya ang pagkabata ko.", example: "Masaya ang pagkabata ko.")
          ]),

        t("fil-fam-community", "Community", "🤝",
          "Maya asks how you help where you live",
          "Sumasali ako sa samahan ng barangay. Tumutulong ako sa pamamahagi ng pagkain. Nagtutulungan ang mga kapitbahay namin. Gusto kong magbigay ng oras sa komunidad.",
          [
            p("fil-fam-community-join", "I join the barangay association", "Sumasali ako sa samahan ng barangay", ["sumasali", "barangay"],
              tip: "Sumasali means joins. Samahan is an association or group.", cue: "Anong grupo ang sinasalihan mo sa inyo?", cueEnglish: "What group do you take part in where you live?",
              nudge: "Start with Sumasali ako sa…", example: "Sumasali ako sa samahan ng barangay."),
            p("fil-fam-community-food", "I help hand out food", "Tumutulong ako sa pamamahagi ng pagkain", ["tumutulong", "pagkain"],
              tip: "Tumutulong means helping. Pamamahagi is handing out.", cue: "Paano ka tumutulong sa komunidad?", cueEnglish: "How do you help the community?",
              nudge: "Say you help hand out food.", example: "Tumutulong ako sa pamamahagi ng pagkain."),
            p("fil-fam-community-neighbors", "Our neighbors help one another", "Nagtutulungan ang mga kapitbahay namin", ["nagtutulungan", "kapitbahay"],
              tip: "Nagtutulungan means help one another. The old word for this spirit is bayanihan.", cue: "Ano ang ginagawa ng mga kapitbahay ninyo?", cueEnglish: "What do your neighbors do?",
              nudge: "Start with Nagtutulungan…", example: "Nagtutulungan ang mga kapitbahay namin."),
            p("fil-fam-community-time", "I want to give time to the community", "Gusto kong magbigay ng oras sa komunidad", ["gusto", "oras", "komunidad"],
              tip: "Gusto kong means I want to. Kong is ko plus the linker ng.", cue: "Ano ang gusto mong gawin para sa komunidad?", cueEnglish: "What do you want to do for the community?",
              nudge: "Start with Gusto kong…", example: "Gusto kong magbigay ng oras sa komunidad.")
          ],
          [
            b("fil-fam-community-q1", "Anong grupo ang sinasalihan mo sa inyo?", "What group do you take part in where you live?", ["samahan", "sumasali"], "Sumasali ako sa samahan ng barangay",
              context: "A barangay hall bulletin board hangs behind Maya.", nudge: "Say you join the barangay association.", rephrase: "Sumasali ako sa samahan ng barangay.", example: "Sumasali ako sa samahan ng barangay."),
            b("fil-fam-community-q2", "Paano ka tumutulong sa komunidad?", "How do you help the community?", ["pagkain"], "Tumutulong ako sa pamamahagi ng pagkain",
              context: "Volunteers are packing boxes nearby.", nudge: "Say you help hand out food.", rephrase: "Tumutulong ako sa pamamahagi ng pagkain.", example: "Tumutulong ako sa pamamahagi ng pagkain."),
            b("fil-fam-community-q3", "Ano ang ginagawa ng mga kapitbahay ninyo?", "What do your neighbors do?", ["nagtutulungan"], "Nagtutulungan ang mga kapitbahay namin",
              context: "Neighbors carry a table across the lane.", nudge: "Say they help one another.", rephrase: "Nagtutulungan ang mga kapitbahay namin.", example: "Nagtutulungan ang mga kapitbahay namin.")
          ]),

        t("fil-fam-social", "Social life", "👥",
          "Maya asks how people treat each other where you are",
          "Nagmamano kami sa mga nakatatanda. Mahalaga ang pakikisama. Magkasundo kami ng mga kapitbahay ko. Kumakain kami nang sama-sama tuwing Linggo.",
          [
            p("fil-fam-social-mano", "We bless the hand of our elders", "Nagmamano kami sa mga nakatatanda", ["nagmamano", "nakatatanda"],
              tip: "Mano is pressing an elder's hand to your forehead. Nakatatanda means elders.", cue: "Paano ninyo binabati ang mga nakatatanda?", cueEnglish: "How do you greet your elders?",
              nudge: "Start with Nagmamano kami…", example: "Nagmamano kami sa mga nakatatanda."),
            p("fil-fam-social-pakikisama", "Getting along is important", "Mahalaga ang pakikisama", ["mahalaga", "pakikisama"],
              tip: "Pakikisama is getting along with others, a core Filipino value.", cue: "Ano ang mahalaga sa pakikitungo sa kapwa?", cueEnglish: "What matters in how you treat others?",
              nudge: "Start with Mahalaga ang…", example: "Mahalaga ang pakikisama."),
            p("fil-fam-social-neighbors", "I get along with my neighbors", "Magkasundo kami ng mga kapitbahay ko", ["magkasundo", "kapitbahay"],
              tip: "Magkasundo means to get along. Kami ng… means we and….", cue: "Kumusta ang relasyon mo sa mga kapitbahay?", cueEnglish: "How are things with your neighbors?",
              nudge: "Start with Magkasundo kami…", example: "Magkasundo kami ng mga kapitbahay ko."),
            p("fil-fam-social-eat", "We eat together every Sunday", "Kumakain kami nang sama-sama tuwing Linggo", ["kumakain", "sama"],
              tip: "Nang sama-sama means all together. Say sama twice.", cue: "Ano ang ginagawa ninyo tuwing Linggo?", cueEnglish: "What do you do every Sunday?",
              nudge: "Say you eat together.", example: "Kumakain kami nang sama-sama tuwing Linggo.")
          ],
          [
            b("fil-fam-social-q1", "Paano ninyo binabati ang mga nakatatanda?", "How do you greet your elders?", ["nagmamano"], "Nagmamano kami sa mga nakatatanda",
              context: "Maya watches a child greet a grandmother.", nudge: "Say you do mano with elders.", rephrase: "Nagmamano kami sa mga nakatatanda.", example: "Nagmamano kami sa mga nakatatanda."),
            b("fil-fam-social-q2", "Kumusta ang relasyon mo sa mga kapitbahay?", "How are things with your neighbors?", ["magkasundo"], "Magkasundo kami ng mga kapitbahay ko",
              context: "A neighbor waves from across the road.", nudge: "Say you get along.", rephrase: "Magkasundo kami ng mga kapitbahay ko.", example: "Magkasundo kami ng mga kapitbahay ko."),
            b("fil-fam-social-q3", "Ano ang ginagawa ninyo tuwing Linggo?", "What do you do every Sunday?", ["kumakain", "sama"], "Kumakain kami nang sama-sama tuwing Linggo",
              context: "Church bells ring in the distance.", nudge: "Say you eat together.", rephrase: "Kumakain kami nang sama-sama tuwing Linggo.", example: "Kumakain kami nang sama-sama tuwing Linggo.")
          ]),

        // MARK: Grammar (gram)

        t("fil-gram-identity", "Ang, ng and sa", "🏷️",
          "Maya asks who does what, whose it is, and where",
          "Ang guro ay nasa paaralan. Bumili ng isda ang nanay sa palengke. Ang bahay ng lola ko ay malapit sa dagat. Sa Maynila nagtatrabaho ang tatay ko.",
          [
            p("fil-gram-identity-teacher", "The teacher is at school", "Ang guro ay nasa paaralan", ["guro", "paaralan"],
              tip: "Ang marks the topic. Ay links the topic to what is said about it: Ang guro ay nasa paaralan means Nasa paaralan ang guro.", cue: "Nasaan ang guro?", cueEnglish: "Where is the teacher?",
              nudge: "Start with Ang guro ay…", example: "Ang guro ay nasa paaralan."),
            p("fil-gram-identity-fish", "Mother bought fish at the market", "Bumili ng isda ang nanay sa palengke", ["isda", "nanay", "palengke"],
              tip: "Ng marks a general object (ng isda). Ang marks the topic (ang nanay). Sa marks the place (sa palengke).", cue: "Ano ang ginawa ng nanay mo kanina?", cueEnglish: "What did your mother do earlier?",
              nudge: "Bumili ng isda ang nanay…", example: "Bumili ng isda ang nanay sa palengke."),
            p("fil-gram-identity-house", "My grandmother's house is near the sea", "Ang bahay ng lola ko ay malapit sa dagat", ["bahay", "lola", "dagat"],
              tip: "Ng also shows who owns something: ang bahay ng lola ko.", cue: "Nasaan ang bahay ng lola mo?", cueEnglish: "Where is your grandmother's house?",
              nudge: "Start with Ang bahay ng lola ko…", example: "Ang bahay ng lola ko ay malapit sa dagat."),
            p("fil-gram-identity-manila", "My father works in Manila", "Sa Maynila nagtatrabaho ang tatay ko", ["maynila", "nagtatrabaho"],
              tip: "Sa marks a place. Putting it first stresses the place.", cue: "Saan nagtatrabaho ang tatay mo?", cueEnglish: "Where does your father work?",
              nudge: "Start with Sa Maynila…", example: "Sa Maynila nagtatrabaho ang tatay ko.")
          ],
          [
            b("fil-gram-identity-q1", "Nasaan ang guro?", "Where is the teacher?", ["paaralan"], "Ang guro ay nasa paaralan",
              context: "Maya points to the schoolyard.", nudge: "Use Ang guro ay…", rephrase: "Ang guro ay nasa paaralan.", example: "Ang guro ay nasa paaralan."),
            b("fil-gram-identity-q2", "Ano ang ginawa ng nanay mo kanina?", "What did your mother do earlier?", ["isda", "palengke"], "Bumili ng isda ang nanay sa palengke",
              context: "A bag of fish sits on the table.", nudge: "Say mother bought fish at the market.", rephrase: "Bumili ng isda ang nanay sa palengke.", example: "Bumili ng isda ang nanay sa palengke."),
            b("fil-gram-identity-q3", "Saan nagtatrabaho ang tatay mo?", "Where does your father work?", ["maynila"], "Sa Maynila nagtatrabaho ang tatay ko",
              context: "Maya asks about your family.", nudge: "Start with Sa Maynila…", rephrase: "Sa Maynila nagtatrabaho ang tatay ko.", example: "Sa Maynila nagtatrabaho ang tatay ko.")
          ]),

        t("fil-gram-past", "Aspect: did, doing, will do", "🕰️",
          "Maya asks what you did, what you are doing, and what you will do",
          "Nagluto ako ng adobo kahapon. Nagluluto ako ng sinigang ngayon. Magluluto ako ng pansit bukas. Kumain kami sa labas kanina.",
          [
            p("fil-gram-past-did", "I cooked adobo yesterday", "Nagluto ako ng adobo kahapon", ["nagluto", "adobo", "kahapon"],
              tip: "Completed aspect: nag- plus the root. Nagluto means cooked.", cue: "Ano ang ginawa mo kahapon?", cueEnglish: "What did you do yesterday?",
              nudge: "Start with Nagluto ako…", example: "Nagluto ako ng adobo kahapon."),
            p("fil-gram-past-doing", "I'm cooking sinigang now", "Nagluluto ako ng sinigang ngayon", ["nagluluto", "sinigang", "ngayon"],
              tip: "Ongoing aspect repeats the first syllable of the root: lu-luto. Nagluluto means cooking.", cue: "Ano ang ginagawa mo ngayon?", cueEnglish: "What are you doing now?",
              nudge: "Say Nagluluto ako…", example: "Nagluluto ako ng sinigang ngayon."),
            p("fil-gram-past-will", "I'll cook pansit tomorrow", "Magluluto ako ng pansit bukas", ["magluluto", "pansit", "bukas"],
              tip: "Contemplated aspect: mag- plus the repeated syllable. Magluluto means will cook.", cue: "Ano ang gagawin mo bukas?", cueEnglish: "What will you do tomorrow?",
              nudge: "Say Magluluto ako…", example: "Magluluto ako ng pansit bukas."),
            p("fil-gram-past-ate", "We ate out earlier", "Kumain kami sa labas kanina", ["kumain", "labas", "kanina"],
              tip: "Verbs with -um- work the same way: kumain (ate), kumakain (eating), kakain (will eat).", cue: "Saan kayo kumain kanina?", cueEnglish: "Where did you eat earlier?",
              nudge: "Start with Kumain kami…", example: "Kumain kami sa labas kanina.")
          ],
          [
            b("fil-gram-past-q1", "Ano ang ginawa mo kahapon?", "What did you do yesterday?", ["nagluto"], "Nagluto ako ng adobo kahapon",
              context: "Maya asks about your week.", nudge: "Use the completed form: Nagluto ako…", rephrase: "Nagluto ako ng adobo kahapon.", example: "Nagluto ako ng adobo kahapon."),
            b("fil-gram-past-q2", "Ano ang ginagawa mo ngayon?", "What are you doing now?", ["nagluluto"], "Nagluluto ako ng sinigang ngayon",
              context: "Steam rises from the kitchen.", nudge: "Use the ongoing form: Nagluluto ako…", rephrase: "Nagluluto ako ng sinigang ngayon.", example: "Nagluluto ako ng sinigang ngayon."),
            b("fil-gram-past-q3", "Ano ang gagawin mo bukas?", "What will you do tomorrow?", ["magluluto"], "Magluluto ako ng pansit bukas",
              context: "Maya plans the weekend.", nudge: "Use the future form: Magluluto ako…", rephrase: "Magluluto ako ng pansit bukas.", example: "Magluluto ako ng pansit bukas.")
          ]),

        t("fil-gram-pron", "Pronouns: ako, ko, akin", "👉",
          "Maya asks who gave what to whom",
          "Kilala kita. Binigyan niya ako ng regalo. Ibinigay ko sa kaniya ang libro. Sa akin ang bag na ito.",
          [
            p("fil-gram-pron-know", "I know you", "Kilala kita", ["kilala", "kita"],
              tip: "Kita is ko and ikaw in one word: I… you. Use it when I act on you.", cue: "Kilala mo ba ako?", cueEnglish: "Do you know me?",
              nudge: "Two words: Kilala kita.", example: "Kilala kita."),
            p("fil-gram-pron-gift", "He or she gave me a gift", "Binigyan niya ako ng regalo", ["binigyan", "regalo"],
              tip: "Niya is the giver, ng regalo is the gift, and ako is the topic: the one who got it. Niya works for he or she.", cue: "Ano ang ginawa ng kaibigan mo noong kaarawan mo?", cueEnglish: "What did your friend do on your birthday?",
              nudge: "Start with Binigyan niya ako…", example: "Binigyan niya ako ng regalo."),
            p("fil-gram-pron-gave", "I gave the book to him or her", "Ibinigay ko sa kaniya ang libro", ["ibinigay", "libro"],
              tip: "Ko is I as the doer. Sa kaniya means to him or to her.", cue: "Kanino mo ibinigay ang libro?", cueEnglish: "Who did you give the book to?",
              nudge: "Start with Ibinigay ko…", example: "Ibinigay ko sa kaniya ang libro."),
            p("fil-gram-pron-mine", "This bag is mine", "Sa akin ang bag na ito", ["akin", "bag"],
              tip: "Sa akin means mine. Sa iyo is yours and sa kaniya is his or hers.", cue: "Kanino ang bag na ito?", cueEnglish: "Whose bag is this?",
              nudge: "Start with Sa akin…", example: "Sa akin ang bag na ito.")
          ],
          [
            b("fil-gram-pron-q1", "Kilala mo ba ako?", "Do you know me?", ["kita"], "Kilala kita",
              context: "Maya squints at you playfully.", nudge: "Use the one word kita.", rephrase: "Kilala kita.", example: "Kilala kita."),
            b("fil-gram-pron-q2", "Ano ang ginawa ng kaibigan mo noong kaarawan mo?", "What did your friend do on your birthday?", ["binigyan", "regalo"], "Binigyan niya ako ng regalo",
              context: "A wrapped box sits on the shelf.", nudge: "Say they gave you a gift.", rephrase: "Binigyan niya ako ng regalo.", example: "Binigyan niya ako ng regalo."),
            b("fil-gram-pron-q3", "Kanino ang bag na ito?", "Whose bag is this?", ["akin"], "Sa akin ang bag na ito",
              context: "A bag is left on the chair.", nudge: "Start with Sa akin…", rephrase: "Sa akin ang bag na ito.", example: "Sa akin ang bag na ito.")
          ]),

        t("fil-gram-pofor", "Para sa and dahil sa", "🎁",
          "Maya asks who things are for and why things happen",
          "Ang regalo ay para sa nanay ko. Nagsisikap ako para sa kinabukasan ko. Nahuli ako dahil sa trapiko. Dahil sa ulan, nanatili kami sa bahay.",
          [
            p("fil-gram-pofor-gift", "The gift is for my mother", "Ang regalo ay para sa nanay ko", ["regalo", "nanay"],
              tip: "Para sa means for. Before a name use para kay: para kay Ana.", cue: "Para kanino ang regalo?", cueEnglish: "Who is the gift for?",
              nudge: "Start with Ang regalo ay para sa…", example: "Ang regalo ay para sa nanay ko."),
            p("fil-gram-pofor-future", "I work hard for my future", "Nagsisikap ako para sa kinabukasan ko", ["nagsisikap", "kinabukasan"],
              tip: "Para sa also gives a purpose. Nagsisikap means striving.", cue: "Para saan ka nagsisikap sa trabaho?", cueEnglish: "What are you working hard for?",
              nudge: "Say Nagsisikap ako para sa…", example: "Nagsisikap ako para sa kinabukasan ko."),
            p("fil-gram-pofor-late", "I was late because of the traffic", "Nahuli ako dahil sa trapiko", ["nahuli", "trapiko"],
              tip: "Dahil sa plus a noun means because of. Before a full clause use dahil alone.", cue: "Bakit ka nahuli?", cueEnglish: "Why were you late?",
              nudge: "Say Nahuli ako dahil sa…", example: "Nahuli ako dahil sa trapiko."),
            p("fil-gram-pofor-rain", "Because of the rain, we stayed home", "Dahil sa ulan, nanatili kami sa bahay", ["ulan", "nanatili"],
              tip: "Start with the reason: Dahil sa ulan, then the result.", cue: "Bakit kayo nasa bahay buong araw?", cueEnglish: "Why were you home all day?",
              nudge: "Start with Dahil sa ulan…", example: "Dahil sa ulan, nanatili kami sa bahay.")
          ],
          [
            b("fil-gram-pofor-q1", "Para kanino ang regalo?", "Who is the gift for?", ["nanay"], "Ang regalo ay para sa nanay ko",
              context: "Maya holds up a wrapped box.", nudge: "Say it's for your mother.", rephrase: "Ang regalo ay para sa nanay ko.", example: "Ang regalo ay para sa nanay ko."),
            b("fil-gram-pofor-q2", "Bakit ka nahuli?", "Why were you late?", ["trapiko"], "Nahuli ako dahil sa trapiko",
              context: "You arrive out of breath.", nudge: "Blame the traffic with dahil sa.", rephrase: "Nahuli ako dahil sa trapiko.", example: "Nahuli ako dahil sa trapiko."),
            b("fil-gram-pofor-q3", "Bakit kayo nasa bahay buong araw?", "Why were you home all day?", ["ulan"], "Dahil sa ulan, nanatili kami sa bahay",
              context: "Rain taps on the window.", nudge: "Start with Dahil sa ulan…", rephrase: "Dahil sa ulan, nanatili kami sa bahay.", example: "Dahil sa ulan, nanatili kami sa bahay.")
          ]),

        t("fil-gram-compare", "Mas, pinaka- and kasing-", "📊",
          "Maya asks you to compare two places",
          "Mas malaki ang Maynila kaysa sa bayan ko. Kasingganda ng Cebu ang Davao. Mas kaunti ang trapiko dito kaysa sa Maynila. Ang Palawan ang pinakamagandang lugar para sa akin.",
          [
            p("fil-gram-compare-more", "Manila is bigger than my town", "Mas malaki ang Maynila kaysa sa bayan ko", ["mas", "malaki", "kaysa"],
              tip: "Mas plus an adjective plus kaysa sa means more… than.", cue: "Alin ang mas malaki, ang Maynila o ang bayan mo?", cueEnglish: "Which is bigger, Manila or your town?",
              nudge: "Use Mas… kaysa sa…", example: "Mas malaki ang Maynila kaysa sa bayan ko."),
            p("fil-gram-compare-as", "Davao is as beautiful as Cebu", "Kasingganda ng Cebu ang Davao", ["kasingganda", "cebu"],
              tip: "Kasing- plus an adjective means as… as. Kasing joins ganda: kasingganda.", cue: "Maganda ba ang Davao kumpara sa Cebu?", cueEnglish: "Is Davao nice compared with Cebu?",
              nudge: "Start with Kasingganda ng…", example: "Kasingganda ng Cebu ang Davao."),
            p("fil-gram-compare-less", "There's less traffic here than in Manila", "Mas kaunti ang trapiko dito kaysa sa Maynila", ["kaunti", "trapiko"],
              tip: "Mas kaunti means less or fewer.", cue: "Mabigat din ba ang trapiko dito?", cueEnglish: "Is traffic heavy here too?",
              nudge: "Use Mas kaunti…", example: "Mas kaunti ang trapiko dito kaysa sa Maynila."),
            p("fil-gram-compare-most", "Palawan is the most beautiful place for me", "Ang Palawan ang pinakamagandang lugar para sa akin", ["palawan", "pinakamagandang"],
              tip: "Pinaka- plus an adjective means the most. The linker ng joins it to lugar: pinakamagandang lugar.", cue: "Alin ang paborito mong lugar sa Pilipinas?", cueEnglish: "What's your favorite place in the Philippines?",
              nudge: "Start with Ang… ang pinaka…", example: "Ang Palawan ang pinakamagandang lugar para sa akin.")
          ],
          [
            b("fil-gram-compare-q1", "Alin ang mas malaki, ang Maynila o ang bayan mo?", "Which is bigger, Manila or your town?", ["kaysa"], "Mas malaki ang Maynila kaysa sa bayan ko",
              context: "Maya unfolds a map of the islands.", nudge: "Use Mas… kaysa sa…", rephrase: "Mas malaki ang Maynila kaysa sa bayan ko.", example: "Mas malaki ang Maynila kaysa sa bayan ko."),
            b("fil-gram-compare-q2", "Maganda ba ang Davao kumpara sa Cebu?", "Is Davao nice compared with Cebu?", ["kasingganda"], "Kasingganda ng Cebu ang Davao",
              context: "She flips to a photo of Davao.", nudge: "Say they are equally beautiful.", rephrase: "Kasingganda ng Cebu ang Davao.", example: "Kasingganda ng Cebu ang Davao."),
            b("fil-gram-compare-q3", "Alin ang paborito mong lugar sa Pilipinas?", "What's your favorite place in the Philippines?", ["palawan", "pinakamagandang"], "Ang Palawan ang pinakamagandang lugar para sa akin",
              context: "She taps a beach on the map.", nudge: "Use pinaka- for the most.", rephrase: "Ang Palawan ang pinakamagandang lugar para sa akin.", example: "Ang Palawan ang pinakamagandang lugar para sa akin.")
          ]),

        t("fil-gram-cond", "Kung and kapag", "🔀",
          "Maya asks what you would do if, and what you do when",
          "Kung may pera ako, maglalakbay ako sa Japan. Kapag umuulan, nasa bahay lang ako. Kung hindi umulan bukas, pupunta kami sa dagat. Kapag pagod ako, natutulog ako nang maaga.",
          [
            p("fil-gram-cond-money", "If I had money, I'd travel to Japan", "Kung may pera ako, maglalakbay ako sa Japan", ["pera", "maglalakbay"],
              tip: "Kung means if, for something possible or imagined.", cue: "Saan ka pupunta kung may pera ka?", cueEnglish: "Where would you go if you had money?",
              nudge: "Start with Kung may pera ako…", example: "Kung may pera ako, maglalakbay ako sa Japan."),
            p("fil-gram-cond-rain", "When it rains, I stay home", "Kapag umuulan, nasa bahay lang ako", ["umuulan", "bahay"],
              tip: "Kapag means when or whenever, for something that happens regularly. Pag is the short spoken form.", cue: "Ano ang ginagawa mo kapag masama ang panahon?", cueEnglish: "What do you do when the weather is bad?",
              nudge: "Start with Kapag umuulan…", example: "Kapag umuulan, nasa bahay lang ako."),
            p("fil-gram-cond-plan", "If it doesn't rain tomorrow, we'll go to the sea", "Kung hindi umulan bukas, pupunta kami sa dagat", ["umulan", "pupunta", "dagat"],
              tip: "Kung hindi means if not. Umulan is the plain verb after kung.", cue: "Ano ang plano ninyo bukas?", cueEnglish: "What's your plan tomorrow?",
              nudge: "Start with Kung hindi umulan…", example: "Kung hindi umulan bukas, pupunta kami sa dagat."),
            p("fil-gram-cond-tired", "When I'm tired, I sleep early", "Kapag pagod ako, natutulog ako nang maaga", ["pagod", "natutulog"],
              tip: "Kapag with a present habit: whenever this happens, I do that.", cue: "Ano ang ginagawa mo kapag pagod ka?", cueEnglish: "What do you do when you're tired?",
              nudge: "Start with Kapag pagod ako…", example: "Kapag pagod ako, natutulog ako nang maaga.")
          ],
          [
            b("fil-gram-cond-q1", "Saan ka pupunta kung may pera ka?", "Where would you go if you had money?", ["maglalakbay", "japan"], "Kung may pera ako, maglalakbay ako sa Japan",
              context: "Maya daydreams over a travel magazine.", nudge: "Start with Kung may pera ako…", rephrase: "Kung may pera ako, maglalakbay ako sa Japan.", example: "Kung may pera ako, maglalakbay ako sa Japan."),
            b("fil-gram-cond-q2", "Ano ang ginagawa mo kapag masama ang panahon?", "What do you do when the weather is bad?", ["umuulan", "bahay"], "Kapag umuulan, nasa bahay lang ako",
              context: "Grey clouds roll in.", nudge: "Use Kapag umuulan…", rephrase: "Kapag umuulan, nasa bahay lang ako.", example: "Kapag umuulan, nasa bahay lang ako."),
            b("fil-gram-cond-q3", "Ano ang plano ninyo bukas?", "What's your plan tomorrow?", ["pupunta", "dagat"], "Kung hindi umulan bukas, pupunta kami sa dagat",
              context: "The forecast looks uncertain.", nudge: "Use Kung hindi umulan…", rephrase: "Kung hindi umulan bukas, pupunta kami sa dagat.", example: "Kung hindi umulan bukas, pupunta kami sa dagat.")
          ]),

        t("fil-gram-perfect", "Already: na and tapos na", "📝",
          "Maya asks what you have already done and not yet tried",
          "Kumain na ako ng almusal. Tapos na ako sa trabaho. Nakapunta na ako sa Baguio. Hindi pa ako nakakatikim ng durian.",
          [
            p("fil-gram-perfect-ate", "I've already eaten breakfast", "Kumain na ako ng almusal", ["kumain", "almusal"],
              tip: "Na after the verb means already. Kumain na ako means I've eaten.", cue: "Gusto mo ba ng almusal?", cueEnglish: "Would you like some breakfast?",
              nudge: "Start with Kumain na ako…", example: "Kumain na ako ng almusal."),
            p("fil-gram-perfect-done", "I'm already done with work", "Tapos na ako sa trabaho", ["tapos", "trabaho"],
              tip: "Tapos na means finished. Say it about yourself with ako.", cue: "Puwede na ba tayong umalis?", cueEnglish: "Can we leave now?",
              nudge: "Start with Tapos na ako…", example: "Tapos na ako sa trabaho."),
            p("fil-gram-perfect-baguio", "I've been to Baguio", "Nakapunta na ako sa Baguio", ["nakapunta", "baguio"],
              tip: "Naka- plus na says you have managed to do it before. Nakapunta means has been.", cue: "Saan ka na nakapunta sa Pilipinas?", cueEnglish: "Where have you been in the Philippines?",
              nudge: "Start with Nakapunta na ako…", example: "Nakapunta na ako sa Baguio."),
            p("fil-gram-perfect-durian", "I haven't tasted durian yet", "Hindi pa ako nakakatikim ng durian", ["nakakatikim", "durian"],
              tip: "Hindi pa means not yet. Pa pairs with the ongoing form: nakakatikim.", cue: "Ano ang hindi mo pa natitikman?", cueEnglish: "What haven't you tasted yet?",
              nudge: "Start with Hindi pa ako…", example: "Hindi pa ako nakakatikim ng durian.")
          ],
          [
            b("fil-gram-perfect-q1", "Gusto mo ba ng almusal?", "Would you like some breakfast?", ["kumain"], "Kumain na ako ng almusal",
              context: "Maya offers you toast and eggs.", nudge: "Say you've already eaten.", rephrase: "Kumain na ako ng almusal.", example: "Kumain na ako ng almusal."),
            b("fil-gram-perfect-q2", "Puwede na ba tayong umalis?", "Can we leave now?", ["tapos"], "Tapos na ako sa trabaho",
              context: "She grabs her bag by the door.", nudge: "Start with Tapos na ako…", rephrase: "Tapos na ako sa trabaho.", example: "Tapos na ako sa trabaho."),
            b("fil-gram-perfect-q3", "Ano ang hindi mo pa natitikman?", "What haven't you tasted yet?", ["durian"], "Hindi pa ako nakakatikim ng durian",
              context: "A fruit stand glows with mangoes and durian.", nudge: "Start with Hindi pa ako…", rephrase: "Hindi pa ako nakakatikim ng durian.", example: "Hindi pa ako nakakatikim ng durian.")
          ]),

        t("fil-gram-relative", "The linker na and -ng", "🔗",
          "Maya asks about the people and things you point out",
          "Ang taong nakilala ko ay guro ko. Ito ang librong binili ko kahapon. Gusto ko ang pagkaing niluto ni Lola. Maganda ang bahay na malapit sa dagat.",
          [
            p("fil-gram-relative-person", "The person I met is my teacher", "Ang taong nakilala ko ay guro ko", ["taong", "nakilala", "guro"],
              tip: "The linker ng joins tao to the clause that describes it: taong nakilala ko.", cue: "Sino ang kausap mo kanina?", cueEnglish: "Who were you talking to earlier?",
              nudge: "Start with Ang taong…", example: "Ang taong nakilala ko ay guro ko."),
            p("fil-gram-relative-book", "This is the book I bought yesterday", "Ito ang librong binili ko kahapon", ["librong", "binili"],
              tip: "Libro plus ng is librong. The clause binili ko kahapon describes the book.", cue: "Ano ang hawak mo?", cueEnglish: "What are you holding?",
              nudge: "Start with Ito ang librong…", example: "Ito ang librong binili ko kahapon."),
            p("fil-gram-relative-food", "I like the food Grandma cooked", "Gusto ko ang pagkaing niluto ni Lola", ["pagkaing", "niluto"],
              tip: "Ni replaces ng before a person's name or title: niluto ni Lola.", cue: "Ano ang paborito mong pagkain?", cueEnglish: "What's your favorite food?",
              nudge: "Start with Gusto ko ang pagkaing…", example: "Gusto ko ang pagkaing niluto ni Lola."),
            p("fil-gram-relative-house", "The house near the sea is beautiful", "Maganda ang bahay na malapit sa dagat", ["bahay", "malapit", "dagat"],
              tip: "After a consonant use the word na instead of -ng: bahay na malapit.", cue: "Aling bahay ang gusto mo?", cueEnglish: "Which house do you like?",
              nudge: "Start with Maganda ang bahay na…", example: "Maganda ang bahay na malapit sa dagat.")
          ],
          [
            b("fil-gram-relative-q1", "Sino ang kausap mo kanina?", "Who were you talking to earlier?", ["nakilala", "guro"], "Ang taong nakilala ko ay guro ko",
              context: "Maya saw you chatting at the gate.", nudge: "Start with Ang taong…", rephrase: "Ang taong nakilala ko ay guro ko.", example: "Ang taong nakilala ko ay guro ko."),
            b("fil-gram-relative-q2", "Ano ang hawak mo?", "What are you holding?", ["librong", "binili"], "Ito ang librong binili ko kahapon",
              context: "You walk in from the bookstore.", nudge: "Start with Ito ang librong…", rephrase: "Ito ang librong binili ko kahapon.", example: "Ito ang librong binili ko kahapon."),
            b("fil-gram-relative-q3", "Ano ang paborito mong pagkain?", "What's your favorite food?", ["pagkaing", "niluto"], "Gusto ko ang pagkaing niluto ni Lola",
              context: "Maya smells something good from the kitchen.", nudge: "Use pagkaing… niluto ni Lola.", rephrase: "Gusto ko ang pagkaing niluto ni Lola.", example: "Gusto ko ang pagkaing niluto ni Lola.")
          ]),

        t("fil-gram-subj", "Sana and kung … sana", "💭",
          "Maya asks about your wishes and regrets",
          "Sana makapunta ako sa Pilipinas balang araw. Sana maganda ang panahon bukas. Kung may pera ako, bibili sana ako ng bahay. Kung nagising ako nang maaga, hindi sana ako nahuli.",
          [
            p("fil-gram-subj-wish", "I hope I can go to the Philippines someday", "Sana makapunta ako sa Pilipinas balang araw", ["sana", "makapunta", "pilipinas"],
              tip: "Sana means I hope or if only. It goes before the wish.", cue: "Ano ang pangarap mo sa paglalakbay?", cueEnglish: "What's your travel dream?",
              nudge: "Start with Sana makapunta ako…", example: "Sana makapunta ako sa Pilipinas balang araw."),
            p("fil-gram-subj-weather", "I hope the weather is nice tomorrow", "Sana maganda ang panahon bukas", ["sana", "maganda", "panahon"],
              tip: "Sana plus a clause is a hope about something that hasn't happened.", cue: "May piknik tayo bukas. Ano ang inaasahan mo?", cueEnglish: "We have a picnic tomorrow. What are you hoping for?",
              nudge: "Start with Sana maganda…", example: "Sana maganda ang panahon bukas."),
            p("fil-gram-subj-house", "If I had money, I'd buy a house", "Kung may pera ako, bibili sana ako ng bahay", ["pera", "bibili", "sana"],
              tip: "In kung… sana, sana sits after the first word of the result: bibili sana ako.", cue: "Ano ang gagawin mo kung mayaman ka?", cueEnglish: "What would you do if you were rich?",
              nudge: "Start with Kung may pera ako…", example: "Kung may pera ako, bibili sana ako ng bahay."),
            p("fil-gram-subj-regret", "If I had woken up early, I wouldn't have been late", "Kung nagising ako nang maaga, hindi sana ako nahuli", ["nagising", "nahuli", "sana"],
              tip: "Kung plus a past form, then hindi sana, talks about something that didn't happen.", cue: "May pinagsisisihan ka ba?", cueEnglish: "Do you have a regret?",
              nudge: "Start with Kung nagising ako…", example: "Kung nagising ako nang maaga, hindi sana ako nahuli.")
          ],
          [
            b("fil-gram-subj-q1", "Ano ang pangarap mo sa paglalakbay?", "What's your travel dream?", ["makapunta", "pilipinas"], "Sana makapunta ako sa Pilipinas balang araw",
              context: "Maya points at a map of the islands.", nudge: "Start with Sana…", rephrase: "Sana makapunta ako sa Pilipinas balang araw.", example: "Sana makapunta ako sa Pilipinas balang araw."),
            b("fil-gram-subj-q2", "Ano ang gagawin mo kung mayaman ka?", "What would you do if you were rich?", ["bibili", "bahay"], "Kung may pera ako, bibili sana ako ng bahay",
              context: "A real-estate flyer lies on the table.", nudge: "Use Kung may pera ako… bibili sana ako…", rephrase: "Kung may pera ako, bibili sana ako ng bahay.", example: "Kung may pera ako, bibili sana ako ng bahay."),
            b("fil-gram-subj-q3", "May pinagsisisihan ka ba?", "Do you have a regret?", ["nagising", "nahuli"], "Kung nagising ako nang maaga, hindi sana ako nahuli",
              context: "You missed the first bus today.", nudge: "Start with Kung nagising ako…", rephrase: "Kung nagising ako nang maaga, hindi sana ako nahuli.", example: "Kung nagising ako nang maaga, hindi sana ako nahuli.")
          ]),

        t("fil-gram-passive", "Focus: -in, i- and -an", "🪧",
          "Maya asks what was cooked, thrown away, visited and arranged",
          "Niluto ni Nanay ang adobo. Itinapon ko ang basura sa tamang lalagyan. Pinuntahan namin si Lola noong Linggo. Ipinaluto ko ang isda kay Lola.",
          [
            p("fil-gram-passive-cooked", "Mother cooked the adobo", "Niluto ni Nanay ang adobo", ["niluto", "adobo"],
              tip: "Verb ending -in puts the thing cooked in focus: ang adobo. The cook takes ni: niluto ni Nanay.", cue: "Ano ang handa sa hapunan?", cueEnglish: "What's ready for dinner?",
              nudge: "Start with Niluto ni Nanay…", example: "Niluto ni Nanay ang adobo."),
            p("fil-gram-passive-trash", "I threw the trash in the right bin", "Itinapon ko ang basura sa tamang lalagyan", ["itinapon", "basura"],
              tip: "I- focus puts the thing moved in focus. Itapon becomes itinapon.", cue: "Ano ang ginawa mo sa basura?", cueEnglish: "What did you do with the trash?",
              nudge: "Start with Itinapon ko…", example: "Itinapon ko ang basura sa tamang lalagyan."),
            p("fil-gram-passive-visit", "We visited Grandma on Sunday", "Pinuntahan namin si Lola noong Linggo", ["pinuntahan", "lola"],
              tip: "-an focus puts the place or person you go to in focus. Puntahan becomes pinuntahan.", cue: "Sino ang dinalaw ninyo noong Linggo?", cueEnglish: "Who did you visit on Sunday?",
              nudge: "Start with Pinuntahan namin…", example: "Pinuntahan namin si Lola noong Linggo."),
            p("fil-gram-passive-ask", "I had Grandma cook the fish", "Ipinaluto ko ang isda kay Lola", ["ipinaluto", "isda"],
              tip: "Ipa- means to have it done by someone. Ipinaluto means had it cooked.", cue: "Ikaw ba ang nagluto ng isda?", cueEnglish: "Did you cook the fish yourself?",
              nudge: "Start with Ipinaluto ko…", example: "Ipinaluto ko ang isda kay Lola.")
          ],
          [
            b("fil-gram-passive-q1", "Ano ang handa sa hapunan?", "What's ready for dinner?", ["niluto", "adobo"], "Niluto ni Nanay ang adobo",
              context: "A savory smell fills the house.", nudge: "Start with Niluto ni Nanay…", rephrase: "Niluto ni Nanay ang adobo.", example: "Niluto ni Nanay ang adobo."),
            b("fil-gram-passive-q2", "Ano ang ginawa mo sa basura?", "What did you do with the trash?", ["itinapon"], "Itinapon ko ang basura sa tamang lalagyan",
              context: "Maya points to the recycling bins.", nudge: "Use itinapon.", rephrase: "Itinapon ko ang basura sa tamang lalagyan.", example: "Itinapon ko ang basura sa tamang lalagyan."),
            b("fil-gram-passive-q3", "Sino ang dinalaw ninyo noong Linggo?", "Who did you visit on Sunday?", ["pinuntahan", "lola"], "Pinuntahan namin si Lola noong Linggo",
              context: "Maya asks about your weekend.", nudge: "Start with Pinuntahan namin…", rephrase: "Pinuntahan namin si Lola noong Linggo.", example: "Pinuntahan namin si Lola noong Linggo.")
          ]),

        // MARK: Language and identity (lang)

        t("fil-lang-world", "Filipino in the world", "🌏",
          "Maya asks how many languages are spoken in the Philippines and where words come from",
          "Mahigit isandaang wika ang sinasalita sa Pilipinas. Maraming salitang Tagalog ang galing sa Espanyol. Iba ang punto sa bawat rehiyon. Ang Taglish ay halo ng Tagalog at Ingles.",
          [
            p("fil-lang-world-many", "More than a hundred languages are spoken in the Philippines", "Mahigit isandaang wika ang sinasalita sa Pilipinas", ["mahigit", "wika"],
              tip: "Filipino is the national language and is based on Tagalog. English is also official.", cue: "Ilang wika ang mayroon sa Pilipinas?", cueEnglish: "How many languages are there in the Philippines?",
              nudge: "Start with Mahigit…", example: "Mahigit isandaang wika ang sinasalita sa Pilipinas."),
            p("fil-lang-world-spanish", "Many Tagalog words come from Spanish", "Maraming salitang Tagalog ang galing sa Espanyol", ["salitang", "espanyol"],
              tip: "Mesa, silya and kutsara come from Spanish. Salitang is salita plus the linker ng.", cue: "Saan nanggaling ang mga salitang tulad ng mesa at silya?", cueEnglish: "Where do words like mesa and silya come from?",
              nudge: "Say they come from Spanish.", example: "Maraming salitang Tagalog ang galing sa Espanyol."),
            p("fil-lang-world-accent", "The accent is different in each region", "Iba ang punto sa bawat rehiyon", ["punto", "rehiyon"],
              tip: "Punto is accent. Bawat means each or every.", cue: "Pareho ba ang punto ng lahat ng Pilipino?", cueEnglish: "Do all Filipinos have the same accent?",
              nudge: "Start with Iba ang punto…", example: "Iba ang punto sa bawat rehiyon."),
            p("fil-lang-world-taglish", "Taglish is a mix of Tagalog and English", "Ang Taglish ay halo ng Tagalog at Ingles", ["taglish", "halo"],
              tip: "Halo means mix. Many people switch between the two in one sentence.", cue: "Ano ang Taglish?", cueEnglish: "What is Taglish?",
              nudge: "Start with Ang Taglish ay…", example: "Ang Taglish ay halo ng Tagalog at Ingles.")
          ],
          [
            b("fil-lang-world-q1", "Ilang wika ang mayroon sa Pilipinas?", "How many languages are there in the Philippines?", ["mahigit"], "Mahigit isandaang wika ang sinasalita sa Pilipinas",
              context: "Maya spreads a map of the islands on the table.", nudge: "Start with Mahigit…", rephrase: "Mahigit isandaang wika ang sinasalita sa Pilipinas.", example: "Mahigit isandaang wika ang sinasalita sa Pilipinas."),
            b("fil-lang-world-q2", "Saan nanggaling ang mga salitang tulad ng mesa at silya?", "Where do words like mesa and silya come from?", ["espanyol"], "Maraming salitang Tagalog ang galing sa Espanyol",
              context: "She points at the furniture around you.", nudge: "Say they come from Spanish.", rephrase: "Maraming salitang Tagalog ang galing sa Espanyol.", example: "Maraming salitang Tagalog ang galing sa Espanyol."),
            b("fil-lang-world-q3", "Ano ang Taglish?", "What is Taglish?", ["halo"], "Ang Taglish ay halo ng Tagalog at Ingles",
              context: "Maya switches languages mid-sentence and grins.", nudge: "Say it's a mix.", rephrase: "Ang Taglish ay halo ng Tagalog at Ingles.", example: "Ang Taglish ay halo ng Tagalog at Ingles.")
          ]),

        t("fil-lang-customs", "Customs and celebrations", "🎊",
          "Maya asks which holidays you celebrate",
          "Nagsisimula ang Pasko sa buwan ng Setyembre. Kumakain ang pamilya ko ng noche buena sa hatinggabi. Ang piyesta ay pagdiriwang para sa santo ng bayan. Pumupunta kami sa Simbang Gabi tuwing Disyembre.",
          [
            p("fil-lang-customs-pasko", "Christmas begins in September", "Nagsisimula ang Pasko sa buwan ng Setyembre", ["pasko", "setyembre"],
              tip: "Filipinos start Christmas in the first of the months ending in -ber.", cue: "Kailan nagsisimula ang Pasko sa Pilipinas?", cueEnglish: "When does Christmas begin in the Philippines?",
              nudge: "Say it begins in September.", example: "Nagsisimula ang Pasko sa buwan ng Setyembre."),
            p("fil-lang-customs-noche", "My family eats noche buena at midnight", "Kumakain ang pamilya ko ng noche buena sa hatinggabi", ["noche", "buena", "hatinggabi"],
              tip: "Noche buena is the big feast on Christmas Eve. Hatinggabi is midnight.", cue: "Ano ang ginagawa ninyo sa Bisperas ng Pasko?", cueEnglish: "What do you do on Christmas Eve?",
              nudge: "Start with Kumakain ang pamilya ko…", example: "Kumakain ang pamilya ko ng noche buena sa hatinggabi."),
            p("fil-lang-customs-piyesta", "A fiesta is a celebration for a town's patron saint", "Ang piyesta ay pagdiriwang para sa santo ng bayan", ["piyesta", "santo"],
              tip: "Piyesta is a town fiesta. Each town honors its patron saint.", cue: "Ano ang piyesta?", cueEnglish: "What is a fiesta?",
              nudge: "Start with Ang piyesta ay…", example: "Ang piyesta ay pagdiriwang para sa santo ng bayan."),
            p("fil-lang-customs-simbang", "We go to Simbang Gabi every December", "Pumupunta kami sa Simbang Gabi tuwing Disyembre", ["simbang", "gabi", "disyembre"],
              tip: "Simbang Gabi is a series of nine dawn Masses before Christmas.", cue: "Ano ang ginagawa ninyo tuwing Disyembre?", cueEnglish: "What do you do every December?",
              nudge: "Start with Pumupunta kami sa…", example: "Pumupunta kami sa Simbang Gabi tuwing Disyembre.")
          ],
          [
            b("fil-lang-customs-q1", "Kailan nagsisimula ang Pasko sa Pilipinas?", "When does Christmas begin in the Philippines?", ["setyembre"], "Nagsisimula ang Pasko sa buwan ng Setyembre",
              context: "Maya hangs a paper star lantern in the window.", nudge: "Name the month.", rephrase: "Nagsisimula ang Pasko sa buwan ng Setyembre.", example: "Nagsisimula ang Pasko sa buwan ng Setyembre."),
            b("fil-lang-customs-q2", "Ano ang ginagawa ninyo sa Bisperas ng Pasko?", "What do you do on Christmas Eve?", ["noche", "hatinggabi"], "Kumakain ang pamilya ko ng noche buena sa hatinggabi",
              context: "Maya describes a table full of ham and sweets.", nudge: "Mention noche buena.", rephrase: "Kumakain ang pamilya ko ng noche buena sa hatinggabi.", example: "Kumakain ang pamilya ko ng noche buena sa hatinggabi."),
            b("fil-lang-customs-q3", "Ano ang piyesta?", "What is a fiesta?", ["santo"], "Ang piyesta ay pagdiriwang para sa santo ng bayan",
              context: "Colorful banderitas hang above the street.", nudge: "Say it honors the town's saint.", rephrase: "Ang piyesta ay pagdiriwang para sa santo ng bayan.", example: "Ang piyesta ay pagdiriwang para sa santo ng bayan.")
          ]),

        t("fil-lang-register", "Po and opo, or casual", "🗣️",
          "Maya asks you to switch between polite and casual speech",
          "Magandang hapon po, puwede po ba akong magtanong? Opo, salamat po sa tulong ninyo. Uy, kumusta ka na? Salamat po sa oras ninyo.",
          [
            p("fil-lang-register-ask", "Good afternoon, may I ask something?", "Magandang hapon po, puwede po ba akong magtanong", ["magandang", "hapon", "magtanong"],
              tip: "Po shows respect to elders and strangers. It goes right after the word it softens.", cue: "Paano ka lalapit sa isang matanda sa kalye?", cueEnglish: "How do you approach an older person on the street?",
              nudge: "Say Magandang hapon po…", example: "Magandang hapon po, puwede po ba akong magtanong?"),
            p("fil-lang-register-thanks", "Yes, thank you for your help", "Opo, salamat po sa tulong ninyo", ["opo", "salamat", "tulong", "ninyo"],
              tip: "Opo is a respectful yes. Ninyo is the respectful you.", cue: "Diretso lang po kayo, tapos kumanan.", cueEnglish: "Go straight, then turn right.",
              nudge: "Start with Opo, salamat po…", example: "Opo, salamat po sa tulong ninyo."),
            p("fil-lang-register-casual", "Hey, how are you? We haven't seen each other in so long", "Uy, kumusta ka na? Ang tagal nating hindi nagkita", ["kumusta", "tagal", "nagkita"],
              tip: "With friends drop po. Use ka and mo, and add casual words like uy.", cue: "Uy, ikaw pala!", cueEnglish: "Hey, it's you!",
              nudge: "Start with Uy, kumusta ka na…", example: "Uy, kumusta ka na? Ang tagal nating hindi nagkita."),
            p("fil-lang-register-time", "Thank you for your time", "Salamat po sa oras ninyo", ["salamat", "oras", "ninyo"],
              tip: "Ninyo is also the polite you for one person. Use it with elders and in interviews.", cue: "Natapos na ang interbyu. Ano ang sasabihin mo?", cueEnglish: "The interview is over. What do you say?",
              nudge: "Start with Salamat po…", example: "Salamat po sa oras ninyo.")
          ],
          [
            b("fil-lang-register-q1", "Paano ka lalapit sa isang matandang tindera?", "How do you approach an older shopkeeper?", ["magandang", "magtanong"], "Magandang hapon po, puwede po ba akong magtanong",
              context: "An elderly woman sells fruit at the corner.", nudge: "Use po to be polite.", rephrase: "Magandang hapon po, puwede po ba akong magtanong?", example: "Magandang hapon po, puwede po ba akong magtanong?"),
            b("fil-lang-register-q2", "Uy, ikaw pala!", "Hey, it's you!", ["tagal", "nagkita"], "Uy, kumusta ka na? Ang tagal nating hindi nagkita",
              context: "An old friend appears at the door.", nudge: "Greet a friend, no po needed.", rephrase: "Uy, kumusta ka na? Ang tagal nating hindi nagkita.", example: "Uy, kumusta ka na? Ang tagal nating hindi nagkita."),
            b("fil-lang-register-q3", "Natapos na ang interbyu. Ano ang sasabihin mo?", "The interview is over. What do you say?", ["oras"], "Salamat po sa oras ninyo",
              context: "The interviewer closes her notebook.", nudge: "Thank her politely.", rephrase: "Salamat po sa oras ninyo.", example: "Salamat po sa oras ninyo.")
          ]),

        // MARK: Art and creativity (art)

        t("fil-art-visual", "Murals and painting", "🎨",
          "Maya shows you a mural and asks what it means",
          "Ikinukuwento ng mural ang kasaysayan ng bayan. Makukulay ang ginamit ng pintor. Bumilib ako sa detalye. Sumasalamin ang sining sa komunidad.",
          [
            p("fil-art-visual-story", "The mural tells the town's history", "Ikinukuwento ng mural ang kasaysayan ng bayan", ["mural", "kasaysayan"],
              tip: "Ikinukuwento means is telling the story of. Kasaysayan is history.", cue: "Ano ang nakikita mo sa mural na ito?", cueEnglish: "What do you see in this mural?",
              nudge: "Start with Ikinukuwento ng mural…", example: "Ikinukuwento ng mural ang kasaysayan ng bayan."),
            p("fil-art-visual-colors", "The painter used bright colors", "Makukulay ang ginamit ng pintor", ["makukulay", "pintor"],
              tip: "Makulay means colorful. Makukulay is the plural.", cue: "Nagustuhan mo ba ang estilo?", cueEnglish: "Did you like the style?",
              nudge: "Start with Makukulay ang…", example: "Makukulay ang ginamit ng pintor."),
            p("fil-art-visual-detail", "I was impressed by the detail", "Bumilib ako sa detalye", ["bumilib", "detalye"],
              tip: "Bumilib sa means was impressed by. Humanga sa works too.", cue: "Ano ang masasabi mo?", cueEnglish: "What do you think?",
              nudge: "Start with Bumilib ako sa…", example: "Bumilib ako sa detalye."),
            p("fil-art-visual-reflect", "Art reflects the community", "Sumasalamin ang sining sa komunidad", ["sumasalamin", "sining"],
              tip: "Sumasalamin sa means mirrors or reflects. Salamin is a mirror.", cue: "Bakit mahalaga ang sining?", cueEnglish: "Why is art important?",
              nudge: "Start with Sumasalamin ang…", example: "Sumasalamin ang sining sa komunidad.")
          ],
          [
            b("fil-art-visual-q1", "Ano ang nakikita mo sa mural na ito?", "What do you see in this mural?", ["kasaysayan"], "Ikinukuwento ng mural ang kasaysayan ng bayan",
              context: "A wall painting covers the old market.", nudge: "Say it tells the town's history.", rephrase: "Ikinukuwento ng mural ang kasaysayan ng bayan.", example: "Ikinukuwento ng mural ang kasaysayan ng bayan."),
            b("fil-art-visual-q2", "Nagustuhan mo ba ang estilo?", "Did you like the style?", ["makukulay"], "Makukulay ang ginamit ng pintor",
              context: "Reds and yellows glow in the afternoon light.", nudge: "Mention the colors.", rephrase: "Makukulay ang ginamit ng pintor.", example: "Makukulay ang ginamit ng pintor."),
            b("fil-art-visual-q3", "Bakit mahalaga ang sining?", "Why is art important?", ["sumasalamin"], "Sumasalamin ang sining sa komunidad",
              context: "Maya steps back to look at the whole wall.", nudge: "Say art reflects the community.", rephrase: "Sumasalamin ang sining sa komunidad.", example: "Sumasalamin ang sining sa komunidad.")
          ]),

        t("fil-art-music", "Music and dance", "💃",
          "Maya asks what music moves you",
          "Gusto ko ang musikang Pilipino. Ang kundiman ay awit ng pag-ibig. Sumasayaw ako ng tinikling tuwing may piyesta. Tumutugtog ako ng gitara mula pa noong sampung taong gulang ako.",
          [
            p("fil-art-music-like", "I like Filipino music", "Gusto ko ang musikang Pilipino", ["gusto", "musikang"],
              tip: "Musikang is musika plus the linker ng.", cue: "Anong musika ang pinakikinggan mo?", cueEnglish: "What music do you listen to?",
              nudge: "Start with Gusto ko ang musikang…", example: "Gusto ko ang musikang Pilipino."),
            p("fil-art-music-kundiman", "The kundiman is a love song", "Ang kundiman ay awit ng pag-ibig", ["kundiman", "awit"],
              tip: "Kundiman is a traditional love song. Awit means song.", cue: "Ano ang kundiman?", cueEnglish: "What is a kundiman?",
              nudge: "Start with Ang kundiman ay…", example: "Ang kundiman ay awit ng pag-ibig."),
            p("fil-art-music-dance", "I dance tinikling at fiestas", "Sumasayaw ako ng tinikling tuwing may piyesta", ["sumasayaw", "tinikling"],
              tip: "Tinikling is a dance with bamboo poles. Tuwing means every time.", cue: "Mahilig ka bang sumayaw?", cueEnglish: "Do you love to dance?",
              nudge: "Start with Sumasayaw ako ng…", example: "Sumasayaw ako ng tinikling tuwing may piyesta."),
            p("fil-art-music-guitar", "I've played guitar since I was ten", "Tumutugtog ako ng gitara mula pa noong sampung taong gulang ako", ["tumutugtog", "gitara"],
              tip: "Mula pa noong means ever since. Tumutugtog is for playing an instrument.", cue: "Mula kailan mo natutuhan ang gitara?", cueEnglish: "Since when have you known how to play the guitar?",
              nudge: "Start with Tumutugtog ako ng…", example: "Tumutugtog ako ng gitara mula pa noong sampung taong gulang ako.")
          ],
          [
            b("fil-art-music-q1", "Anong musika ang pinakikinggan mo?", "What music do you listen to?", ["musikang"], "Gusto ko ang musikang Pilipino",
              context: "Radio music drifts through the room.", nudge: "Say Filipino music.", rephrase: "Gusto ko ang musikang Pilipino.", example: "Gusto ko ang musikang Pilipino."),
            b("fil-art-music-q2", "Ano ang kundiman?", "What is a kundiman?", ["awit"], "Ang kundiman ay awit ng pag-ibig",
              context: "Maya hums an old tune.", nudge: "Say it's a love song.", rephrase: "Ang kundiman ay awit ng pag-ibig.", example: "Ang kundiman ay awit ng pag-ibig."),
            b("fil-art-music-q3", "Mula kailan mo natutuhan ang gitara?", "Since when have you known how to play the guitar?", ["tumutugtog"], "Tumutugtog ako ng gitara mula pa noong sampung taong gulang ako",
              context: "A guitar leans against the wall.", nudge: "Start with Tumutugtog ako ng gitara…", rephrase: "Tumutugtog ako ng gitara mula pa noong sampung taong gulang ako.", example: "Tumutugtog ako ng gitara mula pa noong sampung taong gulang ako.")
          ]),

        t("fil-art-architecture", "Architecture", "🏛️",
          "Maya walks you past old buildings and asks what you notice",
          "Mas luma ang simbahan kaysa sa plasa. May balkonahe at kahoy na bintana ang lumang bahay. Ang bahay na bato ang pinakamagandang istilo para sa akin. Kasingkulay ng mga bulaklak ang mga bahay.",
          [
            p("fil-art-architecture-older", "The church is older than the plaza", "Mas luma ang simbahan kaysa sa plasa", ["luma", "simbahan"],
              tip: "Luma is old, for things. Matanda is for people.", cue: "Alin ang mas matagal nang nakatayo?", cueEnglish: "Which has stood longer?",
              nudge: "Start with Mas luma ang…", example: "Mas luma ang simbahan kaysa sa plasa."),
            p("fil-art-architecture-balcony", "The old house has a balcony and wooden windows", "May balkonahe at kahoy na bintana ang lumang bahay", ["balkonahe", "bintana"],
              tip: "May means has. Lumang is luma plus the linker ng.", cue: "Ano ang napansin mo sa bahay?", cueEnglish: "What did you notice about the house?",
              nudge: "Start with May balkonahe…", example: "May balkonahe at kahoy na bintana ang lumang bahay."),
            p("fil-art-architecture-style", "The bahay na bato is the most beautiful style for me", "Ang bahay na bato ang pinakamagandang istilo para sa akin", ["bahay", "bato", "pinakamagandang"],
              tip: "Bahay na bato means stone house, a Spanish-era style with a stone base and wooden upper floor.", cue: "Ano ang paborito mong istilo?", cueEnglish: "What's your favorite style?",
              nudge: "Start with Ang bahay na bato…", example: "Ang bahay na bato ang pinakamagandang istilo para sa akin."),
            p("fil-art-architecture-color", "The houses are as colorful as flowers", "Kasingkulay ng mga bulaklak ang mga bahay", ["kasingkulay", "bulaklak"],
              tip: "Kasing- plus a word means as… as. Kasing joins kulay: kasingkulay.", cue: "Ano ang itsura ng mga bahay dito?", cueEnglish: "What do the houses here look like?",
              nudge: "Start with Kasingkulay ng…", example: "Kasingkulay ng mga bulaklak ang mga bahay.")
          ],
          [
            b("fil-art-architecture-q1", "Alin ang mas matagal nang nakatayo, ang simbahan o ang plasa?", "Which has stood longer, the church or the plaza?", ["luma"], "Mas luma ang simbahan kaysa sa plasa",
              context: "You stand between the church and the plaza.", nudge: "Use Mas luma…", rephrase: "Mas luma ang simbahan kaysa sa plasa.", example: "Mas luma ang simbahan kaysa sa plasa."),
            b("fil-art-architecture-q2", "Ano ang napansin mo sa bahay?", "What did you notice about the house?", ["balkonahe", "bintana"], "May balkonahe at kahoy na bintana ang lumang bahay",
              context: "Maya points at a carved window.", nudge: "Mention the balcony and the windows.", rephrase: "May balkonahe at kahoy na bintana ang lumang bahay.", example: "May balkonahe at kahoy na bintana ang lumang bahay."),
            b("fil-art-architecture-q3", "Ano ang paborito mong istilo?", "What's your favorite style?", ["bato"], "Ang bahay na bato ang pinakamagandang istilo para sa akin",
              context: "A row of heritage houses lines the street.", nudge: "Say bahay na bato.", rephrase: "Ang bahay na bato ang pinakamagandang istilo para sa akin.", example: "Ang bahay na bato ang pinakamagandang istilo para sa akin.")
          ]),

        t("fil-art-fashion", "Fashion and style", "👗",
          "Maya compliments your outfit and asks what clothes say about people",
          "Maraming sinasabi ang damit tungkol sa tao. Madilim na kulay ang madalas kong isuot. Isinusuot ang barong sa kasal. Binili ko ang kamisetang ito sa palengke.",
          [
            p("fil-art-fashion-clothes", "Clothes say a lot about a person", "Maraming sinasabi ang damit tungkol sa tao", ["damit", "sinasabi"],
              tip: "Maraming sinasabi means says a lot. Tungkol sa means about.", cue: "Mahalaga ba ang pananamit?", cueEnglish: "Does dressing matter?",
              nudge: "Start with Maraming sinasabi…", example: "Maraming sinasabi ang damit tungkol sa tao."),
            p("fil-art-fashion-dark", "I often wear dark colors", "Madilim na kulay ang madalas kong isuot", ["madilim", "isuot"],
              tip: "Madalas kong isuot means what I often wear. Kong is ko plus the linker ng.", cue: "Anong kulay ng damit ang pinipili mo?", cueEnglish: "What color of clothes do you choose?",
              nudge: "Start with Madilim na kulay…", example: "Madilim na kulay ang madalas kong isuot."),
            p("fil-art-fashion-barong", "The barong is worn at weddings", "Isinusuot ang barong sa kasal", ["isinusuot", "barong", "kasal"],
              tip: "Barong is the embroidered formal shirt, also called barong Tagalog.", cue: "Kailan isinusuot ang barong?", cueEnglish: "When is the barong worn?",
              nudge: "Start with Isinusuot ang barong…", example: "Isinusuot ang barong sa kasal."),
            p("fil-art-fashion-bought", "I bought this shirt at the market", "Binili ko ang kamisetang ito sa palengke", ["binili", "kamiseta", "palengke"],
              tip: "Binili ko means I bought. Kamisetang ito means this shirt: kamiseta plus the linker ng.", cue: "Saan mo binili ang kamiseta mo?", cueEnglish: "Where did you buy your shirt?",
              nudge: "Start with Binili ko ang kamiseta…", example: "Binili ko ang kamisetang ito sa palengke.")
          ],
          [
            b("fil-art-fashion-q1", "Mahalaga ba ang pananamit?", "Does dressing matter?", ["sinasabi"], "Maraming sinasabi ang damit tungkol sa tao",
              context: "Maya admires your outfit.", nudge: "Say clothes say a lot.", rephrase: "Maraming sinasabi ang damit tungkol sa tao.", example: "Maraming sinasabi ang damit tungkol sa tao."),
            b("fil-art-fashion-q2", "Kailan isinusuot ang barong?", "When is the barong worn?", ["kasal"], "Isinusuot ang barong sa kasal",
              context: "A barong hangs in a shop window.", nudge: "Say at weddings.", rephrase: "Isinusuot ang barong sa kasal.", example: "Isinusuot ang barong sa kasal."),
            b("fil-art-fashion-q3", "Saan mo binili ang kamiseta mo?", "Where did you buy your shirt?", ["palengke"], "Binili ko ang kamisetang ito sa palengke",
              context: "Maya likes the print on your shirt.", nudge: "Say where you bought it.", rephrase: "Binili ko ang kamisetang ito sa palengke.", example: "Binili ko ang kamisetang ito sa palengke.")
          ]),

        // MARK: Science and technology (sci)

        t("fil-sci-phone", "My phone and me", "📱",
          "Maya asks how much you depend on your phone",
          "Ginagamit ko ang cellphone sa lahat ng bagay. Maraming oras ang ginugugol ko sa social media. Tinutulungan ako nitong makausap ang pamilya ko. Mahalagang gamit ito sa buhay ko.",
          [
            p("fil-sci-phone-everything", "I use my cellphone for everything", "Ginagamit ko ang cellphone sa lahat ng bagay", ["ginagamit", "cellphone"],
              tip: "Ginagamit ko means I use. Lahat ng bagay means everything.", cue: "Para saan ang telepono mo?", cueEnglish: "What's your phone for?",
              nudge: "Start with Ginagamit ko ang…", example: "Ginagamit ko ang cellphone sa lahat ng bagay."),
            p("fil-sci-phone-time", "I spend a lot of time on social media", "Maraming oras ang ginugugol ko sa social media", ["oras", "ginugugol"],
              tip: "Ginugugol ko means I spend, for time or money.", cue: "Gaano katagal ka sa social media?", cueEnglish: "How long are you on social media?",
              nudge: "Start with Maraming oras…", example: "Maraming oras ang ginugugol ko sa social media."),
            p("fil-sci-phone-family", "It helps me talk with my family", "Tinutulungan ako nitong makausap ang pamilya ko", ["tinutulungan", "pamilya"],
              tip: "Nitong is nito plus the linker ng. Makausap means to be able to talk with.", cue: "Nakakatulong ba ito?", cueEnglish: "Is it helpful?",
              nudge: "Start with Tinutulungan ako…", example: "Tinutulungan ako nitong makausap ang pamilya ko."),
            p("fil-sci-phone-useful", "It's an important tool in my life", "Mahalagang gamit ito sa buhay ko", ["mahalagang", "gamit"],
              tip: "Mahalagang is mahalaga plus the linker ng.", cue: "Gaano kahalaga ang telepono sa buhay mo?", cueEnglish: "How important is your phone in your life?",
              nudge: "Start with Mahalagang gamit…", example: "Mahalagang gamit ito sa buhay ko.")
          ],
          [
            b("fil-sci-phone-q1", "Para saan ang telepono mo?", "What's your phone for?", ["cellphone", "ginagamit"], "Ginagamit ko ang cellphone sa lahat ng bagay",
              context: "Your phone buzzes on the table.", nudge: "Say you use it for everything.", rephrase: "Ginagamit ko ang cellphone sa lahat ng bagay.", example: "Ginagamit ko ang cellphone sa lahat ng bagay."),
            b("fil-sci-phone-q2", "Gaano katagal ka sa social media?", "How long are you on social media?", ["oras"], "Maraming oras ang ginugugol ko sa social media",
              context: "Maya raises an eyebrow at the screen.", nudge: "Say you spend a lot of time.", rephrase: "Maraming oras ang ginugugol ko sa social media.", example: "Maraming oras ang ginugugol ko sa social media."),
            b("fil-sci-phone-q3", "Gaano kahalaga ang telepono sa buhay mo?", "How important is your phone in your life?", ["mahalagang"], "Mahalagang gamit ito sa buhay ko",
              context: "She asks if you could go a day without it.", nudge: "Say it's an important tool.", rephrase: "Mahalagang gamit ito sa buhay ko.", example: "Mahalagang gamit ito sa buhay ko.")
          ]),

        t("fil-sci-innov", "Innovation", "🔬",
          "Maya tells you about a discovery in the news",
          "Gumawa ang mga siyentipiko ng bagong bakuna. Binabago ng teknolohiya ang trabaho. Malaking tagumpay ito para sa kalusugan. Sa tingin ko, magiging mas mabilis ang hinaharap.",
          [
            p("fil-sci-innov-vaccine", "Scientists made a new vaccine", "Gumawa ang mga siyentipiko ng bagong bakuna", ["siyentipiko", "bakuna"],
              tip: "Gumawa means made. Bakuna is vaccine.", cue: "Ano ang balita ngayon?", cueEnglish: "What's the news today?",
              nudge: "Start with Gumawa ang mga siyentipiko…", example: "Gumawa ang mga siyentipiko ng bagong bakuna."),
            p("fil-sci-innov-work", "Technology is changing work", "Binabago ng teknolohiya ang trabaho", ["binabago", "teknolohiya"],
              tip: "Binabago means is changing. The thing changed takes ang.", cue: "Ano ang nangyayari sa mga trabaho ngayon?", cueEnglish: "What's happening to jobs now?",
              nudge: "Start with Binabago ng teknolohiya…", example: "Binabago ng teknolohiya ang trabaho."),
            p("fil-sci-innov-success", "This is a big success for health", "Malaking tagumpay ito para sa kalusugan", ["malaking", "tagumpay", "kalusugan"],
              tip: "Malaking is malaki plus the linker ng. Tagumpay is success.", cue: "Mahalaga ba ang balitang ito?", cueEnglish: "Is this news important?",
              nudge: "Start with Malaking tagumpay…", example: "Malaking tagumpay ito para sa kalusugan."),
            p("fil-sci-innov-future", "I think the future will be faster", "Sa tingin ko, magiging mas mabilis ang hinaharap", ["tingin", "hinaharap"],
              tip: "Sa tingin ko means I think. Magiging means will be.", cue: "Paano mo naiisip ang hinaharap?", cueEnglish: "How do you picture the future?",
              nudge: "Start with Sa tingin ko…", example: "Sa tingin ko, magiging mas mabilis ang hinaharap.")
          ],
          [
            b("fil-sci-innov-q1", "Ano ang balita ngayon?", "What's the news today?", ["bakuna"], "Gumawa ang mga siyentipiko ng bagong bakuna",
              context: "A news bulletin plays on the radio.", nudge: "Say scientists made a new vaccine.", rephrase: "Gumawa ang mga siyentipiko ng bagong bakuna.", example: "Gumawa ang mga siyentipiko ng bagong bakuna."),
            b("fil-sci-innov-q2", "Ano ang nangyayari sa mga trabaho ngayon?", "What's happening to jobs now?", ["binabago", "teknolohiya"], "Binabago ng teknolohiya ang trabaho",
              context: "Maya reads an article about automation.", nudge: "Say technology is changing work.", rephrase: "Binabago ng teknolohiya ang trabaho.", example: "Binabago ng teknolohiya ang trabaho."),
            b("fil-sci-innov-q3", "Paano mo naiisip ang hinaharap?", "How do you picture the future?", ["tingin", "mabilis"], "Sa tingin ko, magiging mas mabilis ang hinaharap",
              context: "She looks out at the skyline.", nudge: "Start with Sa tingin ko…", rephrase: "Sa tingin ko, magiging mas mabilis ang hinaharap.", example: "Sa tingin ko, magiging mas mabilis ang hinaharap.")
          ]),

        t("fil-sci-everyday", "Science in daily life", "🧪",
          "Maya asks what science you notice at home",
          "Makikita ang agham sa kusina. Kapag mainit, sumisingaw ang tubig. Nakakatipid ng pera ang solar panel. Gumagamit ako ng app para matuto ng wika.",
          [
            p("fil-sci-everyday-kitchen", "You can see science in the kitchen", "Makikita ang agham sa kusina", ["agham", "kusina"],
              tip: "Makikita means can be seen. Agham is science.", cue: "Saan mo nakikita ang agham sa bahay?", cueEnglish: "Where do you see science at home?",
              nudge: "Start with Makikita ang agham…", example: "Makikita ang agham sa kusina."),
            p("fil-sci-everyday-steam", "When it's hot, water evaporates", "Kapag mainit, sumisingaw ang tubig", ["mainit", "sumisingaw"],
              tip: "Sumisingaw means is evaporating or giving off steam. Singaw is vapor.", cue: "Ano ang nangyayari sa tubig kapag mainit?", cueEnglish: "What happens to water when it's hot?",
              nudge: "Start with Kapag mainit…", example: "Kapag mainit, sumisingaw ang tubig."),
            p("fil-sci-everyday-solar", "Solar panels save money", "Nakakatipid ng pera ang solar panel", ["nakakatipid", "solar"],
              tip: "Nakakatipid means saves, or is able to save.", cue: "Bakit gumagamit ng solar panel ang iba?", cueEnglish: "Why do some people use solar panels?",
              nudge: "Start with Nakakatipid ng pera…", example: "Nakakatipid ng pera ang solar panel."),
            p("fil-sci-everyday-app", "I use an app to learn a language", "Gumagamit ako ng app para matuto ng wika", ["gumagamit", "matuto"],
              tip: "Para plus a verb gives a purpose: para matuto means in order to learn.", cue: "Paano ka natututo ng wika?", cueEnglish: "How do you learn a language?",
              nudge: "Start with Gumagamit ako ng app…", example: "Gumagamit ako ng app para matuto ng wika.")
          ],
          [
            b("fil-sci-everyday-q1", "Saan mo nakikita ang agham sa bahay?", "Where do you see science at home?", ["kusina"], "Makikita ang agham sa kusina",
              context: "A kettle starts to whistle.", nudge: "Say in the kitchen.", rephrase: "Makikita ang agham sa kusina.", example: "Makikita ang agham sa kusina."),
            b("fil-sci-everyday-q2", "Ano ang nangyayari sa tubig kapag mainit?", "What happens to water when it's hot?", ["sumisingaw"], "Kapag mainit, sumisingaw ang tubig",
              context: "Steam curls up from the pot.", nudge: "Start with Kapag mainit…", rephrase: "Kapag mainit, sumisingaw ang tubig.", example: "Kapag mainit, sumisingaw ang tubig."),
            b("fil-sci-everyday-q3", "Bakit gumagamit ng solar panel ang iba?", "Why do some people use solar panels?", ["nakakatipid"], "Nakakatipid ng pera ang solar panel",
              context: "Panels shine on a neighbor's roof.", nudge: "Say they save money.", rephrase: "Nakakatipid ng pera ang solar panel.", example: "Nakakatipid ng pera ang solar panel.")
          ]),

        t("fil-sci-impact", "Impact on society", "⚖️",
          "Maya asks whether technology helps or hurts",
          "Lumilikha ng trabaho ang teknolohiya, ngunit nawawala rin ang ilan. Sa tingin ko, mabuti ito pero may panganib. Matagal na nakatingin sa screen ang maraming kabataan. Kailangan ng patakaran sa social media.",
          [
            p("fil-sci-impact-jobs", "Technology creates jobs, but some also disappear", "Lumilikha ng trabaho ang teknolohiya, ngunit nawawala rin ang ilan", ["lumilikha", "nawawala"],
              tip: "Ngunit means but, in a more formal tone. Ilan means some.", cue: "Ano ang epekto ng teknolohiya sa trabaho?", cueEnglish: "What's technology's effect on jobs?",
              nudge: "Start with Lumilikha ng trabaho…", example: "Lumilikha ng trabaho ang teknolohiya, ngunit nawawala rin ang ilan."),
            p("fil-sci-impact-risk", "I think it's good, but there are risks", "Sa tingin ko, mabuti ito pero may panganib", ["mabuti", "panganib"],
              tip: "Pero is the everyday word for but. Panganib is risk or danger.", cue: "Mabuti ba o masama ang teknolohiya?", cueEnglish: "Is technology good or bad?",
              nudge: "Start with Sa tingin ko, mabuti ito…", example: "Sa tingin ko, mabuti ito pero may panganib."),
            p("fil-sci-impact-youth", "Many young people stare at screens for a long time", "Matagal na nakatingin sa screen ang maraming kabataan", ["kabataan", "screen"],
              tip: "Kabataan means young people as a group. Matagal means for a long time.", cue: "Ano ang napapansin mo sa mga kabataan?", cueEnglish: "What do you notice about young people?",
              nudge: "Start with Matagal na nakatingin…", example: "Matagal na nakatingin sa screen ang maraming kabataan."),
            p("fil-sci-impact-rules", "There needs to be a policy for social media", "Kailangan ng patakaran sa social media", ["kailangan", "patakaran"],
              tip: "Kailangan ng means needs. Patakaran is a rule or policy.", cue: "Ano ang dapat gawin ng pamahalaan?", cueEnglish: "What should the government do?",
              nudge: "Start with Kailangan ng…", example: "Kailangan ng patakaran sa social media.")
          ],
          [
            b("fil-sci-impact-q1", "Ano ang epekto ng teknolohiya sa trabaho?", "What's technology's effect on jobs?", ["lumilikha"], "Lumilikha ng trabaho ang teknolohiya, ngunit nawawala rin ang ilan",
              context: "Maya reads an article on automation.", nudge: "Say it creates jobs but some disappear.", rephrase: "Lumilikha ng trabaho ang teknolohiya, ngunit nawawala rin ang ilan.", example: "Lumilikha ng trabaho ang teknolohiya, ngunit nawawala rin ang ilan."),
            b("fil-sci-impact-q2", "Mabuti ba o masama ang teknolohiya?", "Is technology good or bad?", ["panganib"], "Sa tingin ko, mabuti ito pero may panganib",
              context: "She asks for your honest opinion.", nudge: "Say good, but with risks.", rephrase: "Sa tingin ko, mabuti ito pero may panganib.", example: "Sa tingin ko, mabuti ito pero may panganib."),
            b("fil-sci-impact-q3", "Ano ang dapat gawin ng pamahalaan?", "What should the government do?", ["patakaran"], "Kailangan ng patakaran sa social media",
              context: "The debate turns to rules.", nudge: "Say it needs a policy.", rephrase: "Kailangan ng patakaran sa social media.", example: "Kailangan ng patakaran sa social media.")
          ]),

        // MARK: Contemporary life (cont)

        t("fil-cont-career", "Career plans", "🎯",
          "Maya asks what you studied, what you did, and what you want to do",
          "Gusto kong kumuha ng kursong inhinyeriya. Nagtrabaho ako sa opisina nang dalawang taon. Balang araw, magkakaroon ako ng sariling negosyo. Magpapasa ako ng aplikasyon dito ngayong linggo.",
          [
            p("fil-cont-career-study", "I want to take an engineering course", "Gusto kong kumuha ng kursong inhinyeriya", ["kursong", "inhinyeriya"],
              tip: "Kumuha ng kurso means to take a degree program. Kursong is kurso plus the linker ng.", cue: "Anong kurso ang gusto mo?", cueEnglish: "What course do you want?",
              nudge: "Start with Gusto kong kumuha…", example: "Gusto kong kumuha ng kursong inhinyeriya."),
            p("fil-cont-career-worked", "I worked in an office for two years", "Nagtrabaho ako sa opisina nang dalawang taon", ["nagtrabaho", "opisina"],
              tip: "Nagtrabaho is the completed form. Nang plus a length of time says for how long.", cue: "Ano ang naging trabaho mo dati?", cueEnglish: "What was your job before?",
              nudge: "Start with Nagtrabaho ako…", example: "Nagtrabaho ako sa opisina nang dalawang taon."),
            p("fil-cont-career-business", "One day I'll have my own business", "Balang araw, magkakaroon ako ng sariling negosyo", ["balang", "negosyo"],
              tip: "Balang araw means someday. Magkakaroon is will have.", cue: "Ano ang plano mo sa susunod na sampung taon?", cueEnglish: "What's your plan for the next ten years?",
              nudge: "Start with Balang araw…", example: "Balang araw, magkakaroon ako ng sariling negosyo."),
            p("fil-cont-career-apply", "I'll submit an application here this week", "Magpapasa ako ng aplikasyon dito ngayong linggo", ["magpapasa", "aplikasyon"],
              tip: "Magpasa ng aplikasyon means to submit an application. Ngayong linggo means this week.", cue: "Ano ang gagawin mo ngayong linggo?", cueEnglish: "What will you do this week?",
              nudge: "Start with Magpapasa ako…", example: "Magpapasa ako ng aplikasyon dito ngayong linggo.")
          ],
          [
            b("fil-cont-career-q1", "Anong kurso ang gusto mo?", "What course do you want?", ["inhinyeriya"], "Gusto kong kumuha ng kursong inhinyeriya",
              context: "Maya flips through a university brochure.", nudge: "Say engineering.", rephrase: "Gusto kong kumuha ng kursong inhinyeriya.", example: "Gusto kong kumuha ng kursong inhinyeriya."),
            b("fil-cont-career-q2", "Ano ang naging trabaho mo dati?", "What was your job before?", ["nagtrabaho", "opisina"], "Nagtrabaho ako sa opisina nang dalawang taon",
              context: "She looks over your resume.", nudge: "Say you worked in an office.", rephrase: "Nagtrabaho ako sa opisina nang dalawang taon.", example: "Nagtrabaho ako sa opisina nang dalawang taon."),
            b("fil-cont-career-q3", "Ano ang plano mo sa susunod na sampung taon?", "What's your plan for the next ten years?", ["negosyo"], "Balang araw, magkakaroon ako ng sariling negosyo",
              context: "The interview turns to the future.", nudge: "Start with Balang araw…", rephrase: "Balang araw, magkakaroon ako ng sariling negosyo.", example: "Balang araw, magkakaroon ako ng sariling negosyo.")
          ]),

        t("fil-cont-health", "Food and health", "🥗",
          "Maya asks about your routine and what you eat",
          "Mas maraming gulay ang kinakain ko ngayon. Dapat akong matulog nang walong oras. Masakit ang ulo ko. Mahalaga ang regular na ehersisyo.",
          [
            p("fil-cont-health-veg", "I eat more vegetables now", "Mas maraming gulay ang kinakain ko ngayon", ["gulay", "kinakain"],
              tip: "Mas maraming means more. Kinakain ko means what I eat.", cue: "Ano ang nagbago sa pagkain mo?", cueEnglish: "What changed in your diet?",
              nudge: "Start with Mas maraming gulay…", example: "Mas maraming gulay ang kinakain ko ngayon."),
            p("fil-cont-health-sleep", "I should sleep eight hours", "Dapat akong matulog nang walong oras", ["dapat", "matulog", "walong"],
              tip: "Dapat means should. Akong is ako plus the linker ng.", cue: "Gaano karaming tulog ang kailangan mo?", cueEnglish: "How much sleep do you need?",
              nudge: "Start with Dapat akong…", example: "Dapat akong matulog nang walong oras."),
            p("fil-cont-health-head", "My head hurts", "Masakit ang ulo ko", ["masakit", "ulo"],
              tip: "Masakit means painful. Name the body part, then ko.", cue: "Ano ang nararamdaman mo?", cueEnglish: "How do you feel?",
              nudge: "Start with Masakit ang…", example: "Masakit ang ulo ko."),
            p("fil-cont-health-exercise", "Regular exercise is important", "Mahalaga ang regular na ehersisyo", ["mahalaga", "ehersisyo"],
              tip: "Ehersisyo is exercise, the Filipino spelling of the Spanish word.", cue: "Ano ang mabuti sa kalusugan?", cueEnglish: "What's good for health?",
              nudge: "Start with Mahalaga ang…", example: "Mahalaga ang regular na ehersisyo.")
          ],
          [
            b("fil-cont-health-q1", "Ano ang nagbago sa pagkain mo?", "What changed in your diet?", ["gulay"], "Mas maraming gulay ang kinakain ko ngayon",
              context: "Maya opens the fridge and sees salad.", nudge: "Say you eat more vegetables.", rephrase: "Mas maraming gulay ang kinakain ko ngayon.", example: "Mas maraming gulay ang kinakain ko ngayon."),
            b("fil-cont-health-q2", "Gaano karaming tulog ang kailangan mo?", "How much sleep do you need?", ["walong", "matulog"], "Dapat akong matulog nang walong oras",
              context: "You yawn at the table.", nudge: "Say eight hours.", rephrase: "Dapat akong matulog nang walong oras.", example: "Dapat akong matulog nang walong oras."),
            b("fil-cont-health-q3", "Ano ang mabuti sa kalusugan?", "What's good for health?", ["ehersisyo"], "Mahalaga ang regular na ehersisyo",
              context: "Maya laces up her running shoes.", nudge: "Say regular exercise.", rephrase: "Mahalaga ang regular na ehersisyo.", example: "Mahalaga ang regular na ehersisyo.")
          ]),

        t("fil-cont-leisure", "Sports and free time", "⚽",
          "Maya asks what you do on your day off",
          "Tumatakbo ako sa parke tuwing Martes. Naglalaro ako ng basketbol kasama ang mga kaibigan ko. Nanalo ang koponan namin noong Linggo. Mahigpit ang laban pero masaya.",
          [
            p("fil-cont-leisure-run", "I run in the park every Tuesday", "Tumatakbo ako sa parke tuwing Martes", ["tumatakbo", "parke"],
              tip: "Tumatakbo means running, or runs as a habit.", cue: "Ano ang ginagawa mo sa libreng oras?", cueEnglish: "What do you do in your free time?",
              nudge: "Start with Tumatakbo ako…", example: "Tumatakbo ako sa parke tuwing Martes."),
            p("fil-cont-leisure-basketball", "I play basketball with my friends", "Naglalaro ako ng basketbol kasama ang mga kaibigan ko", ["basketbol", "kaibigan"],
              tip: "Basketbol is the most popular sport in the Philippines. Kasama means together with.", cue: "Anong palakasan ang gusto mo?", cueEnglish: "What sport do you like?",
              nudge: "Start with Naglalaro ako ng…", example: "Naglalaro ako ng basketbol kasama ang mga kaibigan ko."),
            p("fil-cont-leisure-won", "Our team won on Sunday", "Nanalo ang koponan namin noong Linggo", ["nanalo", "koponan"],
              tip: "Nanalo means won. Koponan is team.", cue: "Ano ang resulta ng laro noong Linggo?", cueEnglish: "What was the result of Sunday's game?",
              nudge: "Start with Nanalo ang koponan…", example: "Nanalo ang koponan namin noong Linggo."),
            p("fil-cont-leisure-game", "It was a tight match but fun", "Mahigpit ang laban pero masaya", ["mahigpit", "laban"],
              tip: "Mahigpit means tight or strict. Laban is a match or fight.", cue: "Maganda ba ang laro?", cueEnglish: "Was it a good game?",
              nudge: "Start with Mahigpit ang laban…", example: "Mahigpit ang laban pero masaya.")
          ],
          [
            b("fil-cont-leisure-q1", "Ano ang ginagawa mo sa libreng oras?", "What do you do in your free time?", ["tumatakbo", "parke"], "Tumatakbo ako sa parke tuwing Martes",
              context: "Maya asks about your day off.", nudge: "Say you run in the park.", rephrase: "Tumatakbo ako sa parke tuwing Martes.", example: "Tumatakbo ako sa parke tuwing Martes."),
            b("fil-cont-leisure-q2", "Ano ang resulta ng laro noong Linggo?", "What was the result of Sunday's game?", ["nanalo"], "Nanalo ang koponan namin noong Linggo",
              context: "A scoreboard is on the TV.", nudge: "Say your team won.", rephrase: "Nanalo ang koponan namin noong Linggo.", example: "Nanalo ang koponan namin noong Linggo."),
            b("fil-cont-leisure-q3", "Anong palakasan ang gusto mo?", "What sport do you like?", ["basketbol"], "Naglalaro ako ng basketbol kasama ang mga kaibigan ko",
              context: "A ball bounces in the court outside.", nudge: "Say basketball.", rephrase: "Naglalaro ako ng basketbol kasama ang mga kaibigan ko.", example: "Naglalaro ako ng basketbol kasama ang mga kaibigan ko.")
          ]),

        t("fil-cont-media", "Shows and podcasts", "📺",
          "Maya asks what you watch and listen to",
          "Nanood ako ng magandang pelikula kagabi. Sikat ang mga teleserye sa Pilipinas. Nakikinig ako ng podcast sa dyip. Sampung taon na ang nakalipas, wala pang podcast.",
          [
            p("fil-cont-media-movie", "I watched a good movie last night", "Nanood ako ng magandang pelikula kagabi", ["nanood", "pelikula"],
              tip: "Nanood means watched. Kagabi means last night.", cue: "Ano ang ginawa mo kagabi?", cueEnglish: "What did you do last night?",
              nudge: "Start with Nanood ako ng…", example: "Nanood ako ng magandang pelikula kagabi."),
            p("fil-cont-media-teleserye", "Teleseryes are popular in the Philippines", "Sikat ang mga teleserye sa Pilipinas", ["sikat", "teleserye"],
              tip: "Teleserye is a TV drama series, from tele plus serye.", cue: "Ano ang pinapanood ng mga tao sa gabi?", cueEnglish: "What do people watch at night?",
              nudge: "Start with Sikat ang mga…", example: "Sikat ang mga teleserye sa Pilipinas."),
            p("fil-cont-media-podcast", "I listen to podcasts on the jeepney", "Nakikinig ako ng podcast sa dyip", ["nakikinig", "podcast"],
              tip: "Nakikinig means listening. Dyip is the spelling of jeep in Filipino.", cue: "Anong pinakikinggan mo habang bumabiyahe?", cueEnglish: "What do you listen to while traveling?",
              nudge: "Start with Nakikinig ako ng…", example: "Nakikinig ako ng podcast sa dyip."),
            p("fil-cont-media-before", "Ten years ago, there were no podcasts yet", "Sampung taon na ang nakalipas, wala pang podcast", ["sampung", "nakalipas"],
              tip: "Na ang nakalipas means ago. Wala pa means not yet.", cue: "Mayroon na bang podcast noon?", cueEnglish: "Were there podcasts back then?",
              nudge: "Start with Sampung taon na…", example: "Sampung taon na ang nakalipas, wala pang podcast.")
          ],
          [
            b("fil-cont-media-q1", "Ano ang ginawa mo kagabi?", "What did you do last night?", ["nanood", "pelikula"], "Nanood ako ng magandang pelikula kagabi",
              context: "Maya spots a movie ticket in your bag.", nudge: "Say you watched a movie.", rephrase: "Nanood ako ng magandang pelikula kagabi.", example: "Nanood ako ng magandang pelikula kagabi."),
            b("fil-cont-media-q2", "Ano ang pinapanood ng mga tao sa gabi?", "What do people watch at night?", ["teleserye"], "Sikat ang mga teleserye sa Pilipinas",
              context: "A drama plays on the TV in the shop.", nudge: "Say teleseryes.", rephrase: "Sikat ang mga teleserye sa Pilipinas.", example: "Sikat ang mga teleserye sa Pilipinas."),
            b("fil-cont-media-q3", "Anong pinakikinggan mo habang bumabiyahe?", "What do you listen to while traveling?", ["podcast"], "Nakikinig ako ng podcast sa dyip",
              context: "You put in your earphones on the ride.", nudge: "Say podcasts.", rephrase: "Nakikinig ako ng podcast sa dyip.", example: "Nakikinig ako ng podcast sa dyip.")
          ]),

        t("fil-cont-changed", "How life has changed", "⏳",
          "Maya asks how life was before smartphones",
          "Dalawampung taon na ang nakalipas, wala pang internet. Dati, sumusulat ng liham ang mga tao. Malaki ang ipinagbago ng buhay. Mas mabilis na ang lahat ngayon.",
          [
            p("fil-cont-changed-internet", "Twenty years ago, there was no internet yet", "Dalawampung taon na ang nakalipas, wala pang internet", ["dalawampung", "internet"],
              tip: "Dalawampung is dalawampu plus the linker ng.", cue: "Paano ang buhay bago dumating ang internet?", cueEnglish: "What was life like before the internet?",
              nudge: "Start with Dalawampung taon…", example: "Dalawampung taon na ang nakalipas, wala pang internet."),
            p("fil-cont-changed-letters", "People used to write letters", "Dati, sumusulat ng liham ang mga tao", ["dati", "liham"],
              tip: "Dati means used to, or before. Liham is a letter.", cue: "Paano nagkakausap ang mga tao noon?", cueEnglish: "How did people talk to each other back then?",
              nudge: "Start with Dati, sumusulat…", example: "Dati, sumusulat ng liham ang mga tao."),
            p("fil-cont-changed-lot", "Life has changed a lot", "Malaki ang ipinagbago ng buhay", ["malaki", "ipinagbago"],
              tip: "Malaki ang ipinagbago means a lot has changed.", cue: "Ano ang masasabi mo sa buhay ngayon?", cueEnglish: "What can you say about life today?",
              nudge: "Start with Malaki ang…", example: "Malaki ang ipinagbago ng buhay."),
            p("fil-cont-changed-fast", "Everything is faster now", "Mas mabilis na ang lahat ngayon", ["mabilis", "lahat"],
              tip: "Na here shows a change: it's already faster.", cue: "Paano ang takbo ng buhay ngayon?", cueEnglish: "How is the pace of life now?",
              nudge: "Start with Mas mabilis na…", example: "Mas mabilis na ang lahat ngayon.")
          ],
          [
            b("fil-cont-changed-q1", "Paano ang buhay bago dumating ang internet?", "What was life like before the internet?", ["dalawampung"], "Dalawampung taon na ang nakalipas, wala pang internet",
              context: "Maya holds up an old phone.", nudge: "Start with Dalawampung taon…", rephrase: "Dalawampung taon na ang nakalipas, wala pang internet.", example: "Dalawampung taon na ang nakalipas, wala pang internet."),
            b("fil-cont-changed-q2", "Paano nagkakausap ang mga tao noon?", "How did people talk to each other back then?", ["liham"], "Dati, sumusulat ng liham ang mga tao",
              context: "She shows you a stack of old letters.", nudge: "Say they wrote letters.", rephrase: "Dati, sumusulat ng liham ang mga tao.", example: "Dati, sumusulat ng liham ang mga tao."),
            b("fil-cont-changed-q3", "Paano ang takbo ng buhay ngayon?", "How is the pace of life now?", ["mabilis"], "Mas mabilis na ang lahat ngayon",
              context: "Notifications ping on every phone.", nudge: "Say everything is faster.", rephrase: "Mas mabilis na ang lahat ngayon.", example: "Mas mabilis na ang lahat ngayon.")
          ]),

        t("fil-cont-travel", "Travel and tourism", "🗺️",
          "Maya asks where you have been and where you would love to go",
          "Nakapunta na ako sa Cebu at Bohol. Gusto kong bisitahin ang mga palayan sa Banaue. Mura ang bus papunta sa Baguio. Maraming magagandang dalampasigan sa Pilipinas.",
          [
            p("fil-cont-travel-been", "I've been to Cebu and Bohol", "Nakapunta na ako sa Cebu at Bohol", ["nakapunta", "bohol"],
              tip: "Nakapunta na ako means I have been. Use naka- for something you have managed to do.", cue: "Saan ka na nakarating?", cueEnglish: "Where have you been?",
              nudge: "Start with Nakapunta na ako…", example: "Nakapunta na ako sa Cebu at Bohol."),
            p("fil-cont-travel-banaue", "I want to visit the rice fields in Banaue", "Gusto kong bisitahin ang mga palayan sa Banaue", ["bisitahin", "palayan", "banaue"],
              tip: "Palayan is a rice field. The Banaue rice terraces are a famous sight.", cue: "Saan mo gustong pumunta sa susunod?", cueEnglish: "Where do you want to go next?",
              nudge: "Start with Gusto kong bisitahin…", example: "Gusto kong bisitahin ang mga palayan sa Banaue."),
            p("fil-cont-travel-bus", "The bus to Baguio is cheap", "Mura ang bus papunta sa Baguio", ["mura", "bus", "baguio"],
              tip: "Mura is cheap. Papunta sa means going to.", cue: "Mahal ba ang biyahe papunta sa Baguio?", cueEnglish: "Is the trip to Baguio expensive?",
              nudge: "Start with Mura ang bus…", example: "Mura ang bus papunta sa Baguio."),
            p("fil-cont-travel-beaches", "There are many beautiful beaches in the Philippines", "Maraming magagandang dalampasigan sa Pilipinas", ["magagandang", "dalampasigan"],
              tip: "Dalampasigan is a beach. Magagandang is the plural of maganda plus the linker ng.", cue: "Ano ang maganda sa Pilipinas?", cueEnglish: "What's nice about the Philippines?",
              nudge: "Start with Maraming magagandang…", example: "Maraming magagandang dalampasigan sa Pilipinas.")
          ],
          [
            b("fil-cont-travel-q1", "Saan ka na nakarating?", "Where have you been?", ["nakapunta", "bohol"], "Nakapunta na ako sa Cebu at Bohol",
              context: "Maya spreads out a map.", nudge: "Start with Nakapunta na ako…", rephrase: "Nakapunta na ako sa Cebu at Bohol.", example: "Nakapunta na ako sa Cebu at Bohol."),
            b("fil-cont-travel-q2", "Saan mo gustong pumunta sa susunod?", "Where do you want to go next?", ["banaue", "palayan"], "Gusto kong bisitahin ang mga palayan sa Banaue",
              context: "She points to the mountains in the north.", nudge: "Say you want to visit Banaue.", rephrase: "Gusto kong bisitahin ang mga palayan sa Banaue.", example: "Gusto kong bisitahin ang mga palayan sa Banaue."),
            b("fil-cont-travel-q3", "Mahal ba ang biyahe papunta sa Baguio?", "Is the trip to Baguio expensive?", ["mura"], "Mura ang bus papunta sa Baguio",
              context: "You check the bus fares together.", nudge: "Say it's cheap.", rephrase: "Mura ang bus papunta sa Baguio.", example: "Mura ang bus papunta sa Baguio.")
          ]),

        // MARK: Global challenges (glob)

        t("fil-glob-global", "Global communication", "🌐",
          "Maya asks how you stay in touch with the world",
          "Dumarating ang balita sa loob ng ilang segundo. Maraming pamilyang Pilipino ang may kapamilya sa ibang bansa. Mahalagang matuto ng ibang wika. Nagkakausap kami ng pamilya ko sa video call.",
          [
            p("fil-glob-global-news", "News arrives within seconds", "Dumarating ang balita sa loob ng ilang segundo", ["balita", "segundo"],
              tip: "Sa loob ng means within. Ilang means a few.", cue: "Gaano kabilis dumating ang balita ngayon?", cueEnglish: "How fast does news arrive now?",
              nudge: "Start with Dumarating ang balita…", example: "Dumarating ang balita sa loob ng ilang segundo."),
            p("fil-glob-global-abroad", "Many Filipino families have a relative abroad", "Maraming pamilyang Pilipino ang may kapamilya sa ibang bansa", ["pamilyang", "kapamilya"],
              tip: "Kapamilya is a family member. Ibang bansa means abroad.", cue: "Bakit mahalaga ang video call sa maraming pamilya?", cueEnglish: "Why do video calls matter to many families?",
              nudge: "Start with Maraming pamilyang…", example: "Maraming pamilyang Pilipino ang may kapamilya sa ibang bansa."),
            p("fil-glob-global-language", "It's important to learn another language", "Mahalagang matuto ng ibang wika", ["mahalagang", "wika"],
              tip: "Mahalagang plus a verb: it's important to…", cue: "Bakit ka natututo ng ibang wika?", cueEnglish: "Why are you learning another language?",
              nudge: "Start with Mahalagang matuto…", example: "Mahalagang matuto ng ibang wika."),
            p("fil-glob-global-video", "My family and I talk on video call", "Nagkakausap kami ng pamilya ko sa video call", ["nagkakausap", "video"],
              tip: "Nagkakausap means talk with each other.", cue: "Paano kayo nagkakausap ng pamilya mo?", cueEnglish: "How do you and your family talk?",
              nudge: "Start with Nagkakausap kami…", example: "Nagkakausap kami ng pamilya ko sa video call.")
          ],
          [
            b("fil-glob-global-q1", "Gaano kabilis dumating ang balita ngayon?", "How fast does news arrive now?", ["segundo"], "Dumarating ang balita sa loob ng ilang segundo",
              context: "Phones light up with an alert.", nudge: "Say within seconds.", rephrase: "Dumarating ang balita sa loob ng ilang segundo.", example: "Dumarating ang balita sa loob ng ilang segundo."),
            b("fil-glob-global-q2", "Bakit mahalaga ang video call sa maraming pamilya?", "Why do video calls matter to many families?", ["kapamilya"], "Maraming pamilyang Pilipino ang may kapamilya sa ibang bansa",
              context: "Maya waves to her sister on a screen.", nudge: "Say many families have a relative abroad.", rephrase: "Maraming pamilyang Pilipino ang may kapamilya sa ibang bansa.", example: "Maraming pamilyang Pilipino ang may kapamilya sa ibang bansa."),
            b("fil-glob-global-q3", "Bakit ka natututo ng ibang wika?", "Why are you learning another language?", ["mahalagang"], "Mahalagang matuto ng ibang wika",
              context: "You're on a language-exchange call.", nudge: "Start with Mahalagang…", rephrase: "Mahalagang matuto ng ibang wika.", example: "Mahalagang matuto ng ibang wika.")
          ]),

        t("fil-glob-climate", "Climate and nature", "🌍",
          "Maya asks what should change for the planet",
          "Nakakaapekto sa lahat ang pagbabago ng klima. Mas malalakas ang bagyo kaysa dati. Dapat nating protektahan ang kagubatan. Kailangan nating magtanim ng mga puno.",
          [
            p("fil-glob-climate-all", "Climate change affects everyone", "Nakakaapekto sa lahat ang pagbabago ng klima", ["nakakaapekto", "klima"],
              tip: "Nakakaapekto sa means affects. Pagbabago is change.", cue: "Sino ang apektado ng init at bagyo?", cueEnglish: "Who is affected by heat and storms?",
              nudge: "Start with Nakakaapekto sa lahat…", example: "Nakakaapekto sa lahat ang pagbabago ng klima."),
            p("fil-glob-climate-storms", "Storms are stronger than before", "Mas malalakas ang bagyo kaysa dati", ["malalakas", "bagyo"],
              tip: "Malalakas is the plural of malakas, strong. Kaysa dati means than before.", cue: "Ano ang nagbago sa mga bagyo?", cueEnglish: "What changed about storms?",
              nudge: "Start with Mas malalakas…", example: "Mas malalakas ang bagyo kaysa dati."),
            p("fil-glob-climate-forest", "We must protect the forests", "Dapat nating protektahan ang kagubatan", ["protektahan", "kagubatan"],
              tip: "Nating means we, as the doer. Kagubatan is forest land.", cue: "Ano ang dapat nating pangalagaan?", cueEnglish: "What should we look after?",
              nudge: "Start with Dapat nating…", example: "Dapat nating protektahan ang kagubatan."),
            p("fil-glob-climate-trees", "We need to plant trees", "Kailangan nating magtanim ng mga puno", ["kailangan", "magtanim"],
              tip: "Kailangan nating plus a verb means we need to.", cue: "Ano ang puwede nating gawin?", cueEnglish: "What can we do?",
              nudge: "Start with Kailangan nating…", example: "Kailangan nating magtanim ng mga puno.")
          ],
          [
            b("fil-glob-climate-q1", "Sino ang apektado ng init at bagyo?", "Who is affected by heat and storms?", ["nakakaapekto", "lahat"], "Nakakaapekto sa lahat ang pagbabago ng klima",
              context: "A typhoon warning flashes on the TV.", nudge: "Say it affects everyone.", rephrase: "Nakakaapekto sa lahat ang pagbabago ng klima.", example: "Nakakaapekto sa lahat ang pagbabago ng klima."),
            b("fil-glob-climate-q2", "Ano ang nagbago sa mga bagyo?", "What changed about storms?", ["malalakas"], "Mas malalakas ang bagyo kaysa dati",
              context: "Maya looks at rain on the window.", nudge: "Say they are stronger.", rephrase: "Mas malalakas ang bagyo kaysa dati.", example: "Mas malalakas ang bagyo kaysa dati."),
            b("fil-glob-climate-q3", "Ano ang dapat nating pangalagaan?", "What should we look after?", ["kagubatan"], "Dapat nating protektahan ang kagubatan",
              context: "A green hillside rises behind the town.", nudge: "Say the forests.", rephrase: "Dapat nating protektahan ang kagubatan.", example: "Dapat nating protektahan ang kagubatan.")
          ]),

        t("fil-glob-history", "History and identity", "📜",
          "Maya asks about the history behind a place",
          "Mahigit tatlong daang taong sinakop ng Espanya ang Pilipinas. Ipinagdiriwang natin ang Araw ng Kalayaan tuwing Hunyo. Naniniwala akong hinubog ng kasaysayan ang pagkakakilanlan natin. Dumating sa isla sakay ng bangka ang mga ninuno ko.",
          [
            p("fil-glob-history-spain", "Spain ruled the Philippines for over three hundred years", "Mahigit tatlong daang taong sinakop ng Espanya ang Pilipinas", ["tatlong", "sinakop", "espanya"],
              tip: "Sinakop means conquered or ruled. Mahigit means more than.", cue: "Ano ang naging kasaysayan ng Pilipinas bago ang kalayaan?", cueEnglish: "What was the Philippines' history before independence?",
              nudge: "Start with Mahigit tatlong daang taong…", example: "Mahigit tatlong daang taong sinakop ng Espanya ang Pilipinas."),
            p("fil-glob-history-independence", "We celebrate Independence Day every June", "Ipinagdiriwang natin ang Araw ng Kalayaan tuwing Hunyo", ["kalayaan", "hunyo"],
              tip: "Ipinagdiriwang means is celebrated. Natin includes the listener: we all.", cue: "Ano ang ipinagdiriwang tuwing Hunyo?", cueEnglish: "What is celebrated every June?",
              nudge: "Start with Ipinagdiriwang natin…", example: "Ipinagdiriwang natin ang Araw ng Kalayaan tuwing Hunyo."),
            p("fil-glob-history-identity", "I believe history shaped our identity", "Naniniwala akong hinubog ng kasaysayan ang pagkakakilanlan natin", ["hinubog", "pagkakakilanlan"],
              tip: "Hinubog means shaped. Pagkakakilanlan is identity.", cue: "Bakit mahalaga ang kasaysayan sa pagkatao natin?", cueEnglish: "Why does history matter to who we are?",
              nudge: "Start with Naniniwala akong…", example: "Naniniwala akong hinubog ng kasaysayan ang pagkakakilanlan natin."),
            p("fil-glob-history-boat", "My ancestors arrived on the island by boat", "Dumating sa isla sakay ng bangka ang mga ninuno ko", ["ninuno", "bangka"],
              tip: "Sakay ng means riding on. Ninuno means ancestors.", cue: "Paano dumating ang pamilya mo sa lugar na ito?", cueEnglish: "How did your family arrive in this place?",
              nudge: "Start with Dumating sa isla…", example: "Dumating sa isla sakay ng bangka ang mga ninuno ko.")
          ],
          [
            b("fil-glob-history-q1", "Ano ang naging kasaysayan ng Pilipinas bago ang kalayaan?", "What was the Philippines' history before independence?", ["espanya", "sinakop"], "Mahigit tatlong daang taong sinakop ng Espanya ang Pilipinas",
              context: "Maya stands before an old fort wall.", nudge: "Say Spain ruled the islands.", rephrase: "Mahigit tatlong daang taong sinakop ng Espanya ang Pilipinas.", example: "Mahigit tatlong daang taong sinakop ng Espanya ang Pilipinas."),
            b("fil-glob-history-q2", "Ano ang ipinagdiriwang tuwing Hunyo?", "What is celebrated every June?", ["kalayaan"], "Ipinagdiriwang natin ang Araw ng Kalayaan tuwing Hunyo",
              context: "Flags hang along the road.", nudge: "Say Independence Day.", rephrase: "Ipinagdiriwang natin ang Araw ng Kalayaan tuwing Hunyo.", example: "Ipinagdiriwang natin ang Araw ng Kalayaan tuwing Hunyo."),
            b("fil-glob-history-q3", "Paano dumating ang pamilya mo sa lugar na ito?", "How did your family arrive in this place?", ["bangka"], "Dumating sa isla sakay ng bangka ang mga ninuno ko",
              context: "Maya asks about your family's story.", nudge: "Say your ancestors came by boat.", rephrase: "Dumating sa isla sakay ng bangka ang mga ninuno ko.", example: "Dumating sa isla sakay ng bangka ang mga ninuno ko.")
          ]),

        t("fil-glob-policy", "Policy and planning", "🏙️",
          "Maya asks what the city should do, and what you would do as mayor",
          "Dapat mamuhunan ang pamahalaan sa pampublikong transportasyon. Kung ako ang alkalde, magtatayo ako ng mas maraming parke. Kapag maraming nagbibisikleta, bumabawas ang trapiko. Ayon sa balita, mabilis na lumalaki ang lungsod.",
          [
            p("fil-glob-policy-transit", "The government should invest in public transport", "Dapat mamuhunan ang pamahalaan sa pampublikong transportasyon", ["mamuhunan", "transportasyon"],
              tip: "Mamuhunan sa means to invest in. Pamahalaan is the government.", cue: "Ano ang dapat unahin ng pamahalaan?", cueEnglish: "What should the government prioritize?",
              nudge: "Start with Dapat mamuhunan…", example: "Dapat mamuhunan ang pamahalaan sa pampublikong transportasyon."),
            p("fil-glob-policy-mayor", "If I were mayor, I'd build more parks", "Kung ako ang alkalde, magtatayo ako ng mas maraming parke", ["alkalde", "parke"],
              tip: "Kung ako ang alkalde means if I were the mayor. Magtatayo is will build.", cue: "Ano ang gagawin mo kung ikaw ang alkalde?", cueEnglish: "What would you do if you were mayor?",
              nudge: "Start with Kung ako ang alkalde…", example: "Kung ako ang alkalde, magtatayo ako ng mas maraming parke."),
            p("fil-glob-policy-bikes", "When more people bike, traffic goes down", "Kapag maraming nagbibisikleta, bumabawas ang trapiko", ["nagbibisikleta", "bumabawas"],
              tip: "Kapag gives a cause and effect. Bumabawas means decreases.", cue: "Paano mababawasan ang trapiko?", cueEnglish: "How can traffic be reduced?",
              nudge: "Start with Kapag maraming…", example: "Kapag maraming nagbibisikleta, bumabawas ang trapiko."),
            p("fil-glob-policy-news", "According to the news, the city is growing fast", "Ayon sa balita, mabilis na lumalaki ang lungsod", ["ayon", "lumalaki"],
              tip: "Ayon sa means according to.", cue: "Ano ang sinasabi ng balita tungkol sa lungsod?", cueEnglish: "What does the news say about the city?",
              nudge: "Start with Ayon sa balita…", example: "Ayon sa balita, mabilis na lumalaki ang lungsod.")
          ],
          [
            b("fil-glob-policy-q1", "Ano ang dapat unahin ng pamahalaan?", "What should the government prioritize?", ["mamuhunan"], "Dapat mamuhunan ang pamahalaan sa pampublikong transportasyon",
              context: "Maya points at a crowded bus stop.", nudge: "Say invest in public transport.", rephrase: "Dapat mamuhunan ang pamahalaan sa pampublikong transportasyon.", example: "Dapat mamuhunan ang pamahalaan sa pampublikong transportasyon."),
            b("fil-glob-policy-q2", "Ano ang gagawin mo kung ikaw ang alkalde?", "What would you do if you were mayor?", ["parke"], "Kung ako ang alkalde, magtatayo ako ng mas maraming parke",
              context: "A bare lot sits beside city hall.", nudge: "Start with Kung ako ang alkalde…", rephrase: "Kung ako ang alkalde, magtatayo ako ng mas maraming parke.", example: "Kung ako ang alkalde, magtatayo ako ng mas maraming parke."),
            b("fil-glob-policy-q3", "Paano mababawasan ang trapiko?", "How can traffic be reduced?", ["nagbibisikleta"], "Kapag maraming nagbibisikleta, bumabawas ang trapiko",
              context: "Cars crawl along the avenue.", nudge: "Start with Kapag maraming…", rephrase: "Kapag maraming nagbibisikleta, bumabawas ang trapiko.", example: "Kapag maraming nagbibisikleta, bumabawas ang trapiko.")
          ]),

        t("fil-glob-argue", "Making your argument", "🧠",
          "Maya asks you to take a side and defend it",
          "Una sa lahat, mas mura ito. Sa isang banda, mabilis ito; sa kabilang banda, mahal. Halimbawa, dumadaan ang bus tuwing sampung minuto. Sa kabuuan, naniniwala akong sulit ito.",
          [
            p("fil-glob-argue-first", "First of all, it's cheaper", "Una sa lahat, mas mura ito", ["una", "mura"],
              tip: "Una sa lahat opens your first point.", cue: "Bakit mo ito pinipili?", cueEnglish: "Why do you choose this?",
              nudge: "Start with Una sa lahat…", example: "Una sa lahat, mas mura ito."),
            p("fil-glob-argue-sides", "On one hand it's fast, on the other it's costly", "Sa isang banda, mabilis ito; sa kabilang banda, mahal", ["banda", "kabilang"],
              tip: "Sa isang banda… sa kabilang banda… gives both sides.", cue: "May dalawang panig ba ito?", cueEnglish: "Does it have two sides?",
              nudge: "Start with Sa isang banda…", example: "Sa isang banda, mabilis ito; sa kabilang banda, mahal."),
            p("fil-glob-argue-example", "For example, the bus comes every ten minutes", "Halimbawa, dumadaan ang bus tuwing sampung minuto", ["halimbawa", "dumadaan"],
              tip: "Halimbawa introduces an example. Dumadaan means passes by.", cue: "Mayroon ka bang halimbawa?", cueEnglish: "Do you have an example?",
              nudge: "Start with Halimbawa…", example: "Halimbawa, dumadaan ang bus tuwing sampung minuto."),
            p("fil-glob-argue-end", "Overall, I believe it's worth it", "Sa kabuuan, naniniwala akong sulit ito", ["kabuuan", "sulit"],
              tip: "Sa kabuuan means overall. Sulit means worth it.", cue: "Ano ang konklusyon mo?", cueEnglish: "What's your conclusion?",
              nudge: "Start with Sa kabuuan…", example: "Sa kabuuan, naniniwala akong sulit ito.")
          ],
          [
            b("fil-glob-argue-q1", "Bakit mo ito pinipili?", "Why do you choose this?", ["mura"], "Una sa lahat, mas mura ito",
              context: "Maya challenges your pick.", nudge: "Start with Una sa lahat…", rephrase: "Una sa lahat, mas mura ito.", example: "Una sa lahat, mas mura ito."),
            b("fil-glob-argue-q2", "Mayroon ka bang halimbawa?", "Do you have an example?", ["dumadaan"], "Halimbawa, dumadaan ang bus tuwing sampung minuto",
              context: "She waits for your evidence.", nudge: "Start with Halimbawa…", rephrase: "Halimbawa, dumadaan ang bus tuwing sampung minuto.", example: "Halimbawa, dumadaan ang bus tuwing sampung minuto."),
            b("fil-glob-argue-q3", "Ano ang konklusyon mo?", "What's your conclusion?", ["kabuuan", "sulit"], "Sa kabuuan, naniniwala akong sulit ito",
              context: "Everyone at the table nods.", nudge: "Start with Sa kabuuan…", rephrase: "Sa kabuuan, naniniwala akong sulit ito.", example: "Sa kabuuan, naniniwala akong sulit ito.")
          ]),

        // MARK: Skills (skill)

        t("fil-skill-cultural", "Products, practices, perspectives", "🔍",
          "Maya asks how a custom in one place compares to yours",
          "Sa Pilipinas, nagbabahagi ng pagkain ang mga tao. Sa pamilya ko, tradisyon ang pagsasalo tuwing Linggo. Sumasalamin ito sa pagpapahalaga sa pamilya. Sa Amerika, mas mabilis kumain ang mga tao.",
          [
            p("fil-skill-cultural-share", "In the Philippines, people share food", "Sa Pilipinas, nagbabahagi ng pagkain ang mga tao", ["nagbabahagi", "pagkain"],
              tip: "Nagbabahagi means shares. This is a practice: something people do.", cue: "Ano ang kaugalian sa pagkain sa Pilipinas?", cueEnglish: "What's the custom around food in the Philippines?",
              nudge: "Start with Sa Pilipinas…", example: "Sa Pilipinas, nagbabahagi ng pagkain ang mga tao."),
            p("fil-skill-cultural-family", "In my family, a Sunday meal together is a tradition", "Sa pamilya ko, tradisyon ang pagsasalo tuwing Linggo", ["tradisyon", "pagsasalo"],
              tip: "Pagsasalo is sharing a meal together.", cue: "Paano ito sa pamilya mo?", cueEnglish: "How is it in your family?",
              nudge: "Start with Sa pamilya ko…", example: "Sa pamilya ko, tradisyon ang pagsasalo tuwing Linggo."),
            p("fil-skill-cultural-value", "It reflects the value placed on family", "Sumasalamin ito sa pagpapahalaga sa pamilya", ["sumasalamin", "pagpapahalaga"],
              tip: "Pagpapahalaga is valuing something. This is the perspective behind the practice.", cue: "Ano ang sinasabi nito tungkol sa kultura?", cueEnglish: "What does it say about the culture?",
              nudge: "Start with Sumasalamin ito…", example: "Sumasalamin ito sa pagpapahalaga sa pamilya."),
            p("fil-skill-cultural-america", "In America, people eat faster", "Sa Amerika, mas mabilis kumain ang mga tao", ["amerika", "mabilis"],
              tip: "Mas mabilis means faster. Use it to compare with your own culture.", cue: "Paano ito sa Amerika?", cueEnglish: "How is it in America?",
              nudge: "Start with Sa Amerika…", example: "Sa Amerika, mas mabilis kumain ang mga tao.")
          ],
          [
            b("fil-skill-cultural-q1", "Ano ang kaugalian sa pagkain sa Pilipinas?", "What's the custom around food in the Philippines?", ["nagbabahagi"], "Sa Pilipinas, nagbabahagi ng pagkain ang mga tao",
              context: "A big shared table is laid out.", nudge: "Say people share food.", rephrase: "Sa Pilipinas, nagbabahagi ng pagkain ang mga tao.", example: "Sa Pilipinas, nagbabahagi ng pagkain ang mga tao."),
            b("fil-skill-cultural-q2", "Paano ito sa pamilya mo?", "How is it in your family?", ["tradisyon"], "Sa pamilya ko, tradisyon ang pagsasalo tuwing Linggo",
              context: "Maya asks about your own home.", nudge: "Say it's a tradition.", rephrase: "Sa pamilya ko, tradisyon ang pagsasalo tuwing Linggo.", example: "Sa pamilya ko, tradisyon ang pagsasalo tuwing Linggo."),
            b("fil-skill-cultural-q3", "Paano ito sa Amerika?", "How is it in America?", ["mabilis"], "Sa Amerika, mas mabilis kumain ang mga tao",
              context: "She asks you to compare.", nudge: "Say people eat faster.", rephrase: "Sa Amerika, mas mabilis kumain ang mga tao.", example: "Sa Amerika, mas mabilis kumain ang mga tao.")
          ]),

        t("fil-skill-qa", "Answering follow-up questions", "🎙️",
          "Maya asks follow-up questions about your research",
          "Nakita ko ang datos sa isang artikulo. Nagulat ako na ganoon kataas ang bilang. Ang pinagmulan ng impormasyon ko ay isang panayam. Sa tingin ko, nagbabago ang kultura sa paglipas ng panahon.",
          [
            p("fil-skill-qa-source", "I saw the data in an article", "Nakita ko ang datos sa isang artikulo", ["datos", "artikulo"],
              tip: "Nakita ko means I saw. Datos is data.", cue: "Saan mo nakuha ang impormasyon?", cueEnglish: "Where did you get the information?",
              nudge: "Start with Nakita ko ang datos…", example: "Nakita ko ang datos sa isang artikulo."),
            p("fil-skill-qa-surprised", "I was surprised the number was so high", "Nagulat ako na ganoon kataas ang bilang", ["nagulat", "kataas"],
              tip: "Nagulat means was surprised. Ganoon kataas means that high.", cue: "Ano ang naramdaman mo sa resulta?", cueEnglish: "How did you feel about the result?",
              nudge: "Start with Nagulat ako…", example: "Nagulat ako na ganoon kataas ang bilang."),
            p("fil-skill-qa-interview", "The source of my information is an interview", "Ang pinagmulan ng impormasyon ko ay isang panayam", ["pinagmulan", "panayam"],
              tip: "Pinagmulan is where something comes from. Panayam is an interview.", cue: "Anong uri ng mapagkukunan ang ginamit mo?", cueEnglish: "What kind of source did you use?",
              nudge: "Start with Ang pinagmulan…", example: "Ang pinagmulan ng impormasyon ko ay isang panayam."),
            p("fil-skill-qa-culture", "I think culture changes over time", "Sa tingin ko, nagbabago ang kultura sa paglipas ng panahon", ["kultura", "paglipas"],
              tip: "Sa paglipas ng panahon means as time passes.", cue: "Ano ang natutuhan mo sa pananaliksik mo?", cueEnglish: "What did you learn from your research?",
              nudge: "Start with Sa tingin ko…", example: "Sa tingin ko, nagbabago ang kultura sa paglipas ng panahon.")
          ],
          [
            b("fil-skill-qa-q1", "Saan mo nakuha ang impormasyon?", "Where did you get the information?", ["artikulo"], "Nakita ko ang datos sa isang artikulo",
              context: "Maya reviews your project notes.", nudge: "Say you saw it in an article.", rephrase: "Nakita ko ang datos sa isang artikulo.", example: "Nakita ko ang datos sa isang artikulo."),
            b("fil-skill-qa-q2", "Ano ang naramdaman mo sa resulta?", "How did you feel about the result?", ["nagulat"], "Nagulat ako na ganoon kataas ang bilang",
              context: "She points to a big number on the chart.", nudge: "Say you were surprised.", rephrase: "Nagulat ako na ganoon kataas ang bilang.", example: "Nagulat ako na ganoon kataas ang bilang."),
            b("fil-skill-qa-q3", "Ano ang natutuhan mo sa pananaliksik mo?", "What did you learn from your research?", ["kultura"], "Sa tingin ko, nagbabago ang kultura sa paglipas ng panahon",
              context: "The follow-up questions wrap up.", nudge: "Start with Sa tingin ko…", rephrase: "Sa tingin ko, nagbabago ang kultura sa paglipas ng panahon.", example: "Sa tingin ko, nagbabago ang kultura sa paglipas ng panahon.")
          ]),

        t("fil-skill-talk", "A one-minute talk", "🎤",
          "Maya asks you to present on a topic you researched",
          "Magandang araw po sa inyong lahat, gusto kong magsalita tungkol sa isang mahalagang paksa. Sa palagay ko, pinagbubuklod ng pagkain ang mga pamilya. Bilang pagtatapos, may payo ako sa inyo. Maraming salamat po sa pakikinig ninyo.",
          [
            p("fil-skill-talk-open", "Good day everyone, I'd like to talk about an important topic", "Magandang araw po sa inyong lahat, gusto kong magsalita tungkol sa isang mahalagang paksa", ["magandang", "magsalita", "paksa"],
              tip: "Inyong lahat means all of you. Po keeps a talk respectful.", cue: "Handa ka na ba? Simulan mo ang talumpati mo.", cueEnglish: "Ready? Start your speech.",
              nudge: "Start with Magandang araw po…", example: "Magandang araw po sa inyong lahat, gusto kong magsalita tungkol sa isang mahalagang paksa."),
            p("fil-skill-talk-opinion", "In my opinion, food unites families", "Sa palagay ko, pinagbubuklod ng pagkain ang mga pamilya", ["palagay", "pinagbubuklod"],
              tip: "Sa palagay ko means in my opinion. Pinagbubuklod means unites, from buklod, bond.", cue: "Ano ang pangunahing punto mo?", cueEnglish: "What's your main point?",
              nudge: "Start with Sa palagay ko…", example: "Sa palagay ko, pinagbubuklod ng pagkain ang mga pamilya."),
            p("fil-skill-talk-end", "To close, I have some advice for you", "Bilang pagtatapos, may payo ako sa inyo", ["pagtatapos", "payo"],
              tip: "Bilang pagtatapos means to conclude. Payo is advice.", cue: "Paano mo tatapusin ang talumpati?", cueEnglish: "How will you end the speech?",
              nudge: "Start with Bilang pagtatapos…", example: "Bilang pagtatapos, may payo ako sa inyo."),
            p("fil-skill-talk-thanks", "Thank you very much for listening", "Maraming salamat po sa pakikinig ninyo", ["salamat", "pakikinig"],
              tip: "Pakikinig is listening. Ninyo and po are polite toward an audience.", cue: "Tapos na ang talumpati mo. Ano ang sasabihin mo?", cueEnglish: "Your speech is over. What do you say?",
              nudge: "Start with Maraming salamat po…", example: "Maraming salamat po sa pakikinig ninyo.")
          ],
          [
            b("fil-skill-talk-q1", "Handa ka na ba? Simulan mo ang talumpati mo.", "Ready? Start your speech.", ["magandang", "paksa"], "Magandang araw po sa inyong lahat, gusto kong magsalita tungkol sa isang mahalagang paksa",
              context: "Maya sits in the front row.", nudge: "Greet the audience politely.", rephrase: "Magandang araw po sa inyong lahat, gusto kong magsalita tungkol sa isang mahalagang paksa.", example: "Magandang araw po sa inyong lahat, gusto kong magsalita tungkol sa isang mahalagang paksa."),
            b("fil-skill-talk-q2", "Ano ang pangunahing punto mo?", "What's your main point?", ["pinagbubuklod"], "Sa palagay ko, pinagbubuklod ng pagkain ang mga pamilya",
              context: "The audience leans in.", nudge: "Start with Sa palagay ko…", rephrase: "Sa palagay ko, pinagbubuklod ng pagkain ang mga pamilya.", example: "Sa palagay ko, pinagbubuklod ng pagkain ang mga pamilya."),
            b("fil-skill-talk-q3", "Paano mo tatapusin ang talumpati?", "How will you end the speech?", ["pagtatapos"], "Bilang pagtatapos, may payo ako sa inyo",
              context: "You glance at the clock.", nudge: "Start with Bilang pagtatapos…", rephrase: "Bilang pagtatapos, may payo ako sa inyo.", example: "Bilang pagtatapos, may payo ako sa inyo.")
          ])
    ]

    /// Grammar lessons that sit in the later culture stage. The rest of the grammar lessons are community stage.
    static let lateGrammar: Set<String> = [
        "fil-gram-compare", "fil-gram-cond", "fil-gram-perfect",
        "fil-gram-relative", "fil-gram-subj", "fil-gram-passive"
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
