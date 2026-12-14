import Foundation

/// Advanced lessons for Brazilian Portuguese, the same 39 lessons the Spanish AP path has, written in Portuguese.
/// Each lesson is one area: fam, gram, lang, art, sci, cont, glob or skill. The area decides its unit and stage.
enum PortugueseAdvanced {
    static let topics: [PathTopic] = [
        // MARK: Families and communities (fam)

        t("pt-fam-city", "Town or city", "🏘️",
          "Júlia asks where you live and what you prefer",
          "Moro numa cidade grande. Prefiro uma cidade pequena e tranquila. Na cidade grande tem muito trânsito. Numa cidade pequena todo mundo se conhece.",
          [
            p("pt-fam-city-live", "I live in a big city", "Moro numa cidade grande", ["moro", "cidade"],
              tip: "Moro is I live. Numa is em + uma, so in a.", cue: "Onde você mora?", cueEnglish: "Where do you live?",
              nudge: "Start with Moro, then in a big city.", example: "Moro numa cidade perto do mar"),
            p("pt-fam-city-prefer", "I prefer a quiet small town", "Prefiro uma cidade pequena e tranquila", ["prefiro", "pequena", "tranquila"],
              tip: "Prefiro + noun. Adjectives follow the noun and agree with it: cidade pequena.", cue: "Você prefere a cidade grande ou a pequena?", cueEnglish: "Do you prefer a big city or a small one?",
              nudge: "Say you prefer a small, quiet city.", example: "Prefiro uma cidade tranquila perto da natureza"),
            p("pt-fam-city-traffic", "The big city has a lot of traffic", "Na cidade grande tem muito trânsito", ["cidade", "tem", "transito"],
              tip: "Brazilians say tem for there is: tem muito trânsito. Na is em + a.", cue: "O que é ruim na cidade grande?", cueEnglish: "What's bad about a big city?",
              nudge: "Say what the big city has too much of.", example: "Na cidade grande também tem muito barulho"),
            p("pt-fam-city-know", "In a small town everyone knows everyone", "Numa cidade pequena todo mundo se conhece", ["pequena", "mundo", "conhece"],
              tip: "Todo mundo is everyone and takes a singular verb. Se conhece means they know each other.", cue: "E numa cidade pequena?", cueEnglish: "And in a small town?",
              nudge: "Say everyone knows each other.", example: "No interior todo mundo se cumprimenta na rua")
          ],
          [
            b("pt-fam-city-q1", "Onde você mora?", "Where do you live?", ["moro", "cidade"], "Moro numa cidade grande",
              context: "Júlia sets down two coffees on a sunny terrace.", nudge: "Say Moro and where.", rephrase: "Eu moro numa cidade grande.", example: "Moro numa cidade grande perto da praia"),
            b("pt-fam-city-q2", "Você prefere a cidade grande ou a pequena?", "Do you prefer a big city or a small one?", ["prefiro"], "Prefiro uma cidade pequena e tranquila",
              context: "She waves at the traffic noise below.", nudge: "Start with Prefiro.", rephrase: "Eu prefiro uma cidade pequena e tranquila.", example: "Prefiro uma cidade pequena porque é mais calma"),
            b("pt-fam-city-q3", "O que é ruim na cidade grande?", "What's bad about a big city?", ["transito"], "Na cidade grande tem muito trânsito",
              context: "A bus honks as it goes by.", nudge: "Say the big city has a lot of traffic.", rephrase: "Tem muito trânsito na cidade grande.", example: "Na cidade grande tem muito trânsito de manhã")
          ]),

        t("pt-fam-childhood", "Growing up", "🧒",
          "Júlia asks what your childhood was like",
          "Quando eu era criança, a gente morava numa cidade pequena. Eu brincava na rua depois da escola. Minha avó fazia feijão todo domingo. Antigamente a vida era mais simples.",
          [
            p("pt-fam-childhood-town", "When I was a kid, we lived in a small town", "Quando eu era criança, a gente morava numa cidade pequena", ["era", "crianca", "morava"],
              tip: "The imperfect (era, morava) is the ongoing past. A gente is the everyday we and takes a singular verb.", cue: "Onde você morava quando era criança?", cueEnglish: "Where did you live when you were a kid?",
              nudge: "Start with Quando eu era criança.", example: "Quando eu era criança, a gente morava perto do rio"),
            p("pt-fam-childhood-play", "I played in the street after school", "Eu brincava na rua depois da escola", ["brincava", "rua", "escola"],
              tip: "Brincava is used to play, a past habit. Brincar is kids' play; jogar is for games and sports.", cue: "O que você fazia depois da escola?", cueEnglish: "What did you do after school?",
              nudge: "Say you used to play in the street.", example: "Eu brincava de bola na rua com os vizinhos"),
            p("pt-fam-childhood-grandma", "My grandma made beans every Sunday", "Minha avó fazia feijão todo domingo", ["avo", "fazia", "feijao", "domingo"],
              tip: "Fazia is used to make. Todo domingo, with no preposition, is every Sunday.", cue: "Quem cozinhava na sua casa?", cueEnglish: "Who cooked at your house?",
              nudge: "Say who made beans on Sundays.", example: "Minha avó fazia bolo todo sábado"),
            p("pt-fam-childhood-simple", "In the old days life was simpler", "Antigamente a vida era mais simples", ["antigamente", "vida", "simples"],
              tip: "Antigamente is in the old days. Era is the imperfect of ser, for how things used to be.", cue: "Como era a vida naquele tempo?", cueEnglish: "What was life like back then?",
              nudge: "Say life used to be simpler.", example: "Antigamente a gente tinha menos pressa")
          ],
          [
            b("pt-fam-childhood-q1", "Onde você morava quando era criança?", "Where did you live when you were a kid?", ["gente", "pequena"], "Quando eu era criança, a gente morava numa cidade pequena",
              context: "Júlia leans back and smiles at an old photo.", nudge: "Start with Quando eu era criança.", rephrase: "A gente morava numa cidade pequena quando eu era criança.", example: "Quando eu era criança, a gente morava numa cidade pequena"),
            b("pt-fam-childhood-q2", "O que você fazia depois da escola?", "What did you do after school?", ["brincava"], "Eu brincava na rua depois da escola",
              context: "Kids run past on the sidewalk.", nudge: "Say you used to play outside.", rephrase: "Depois da escola eu brincava na rua.", example: "Eu brincava na rua depois da escola"),
            b("pt-fam-childhood-q3", "Quem cozinhava na sua casa?", "Who cooked at your house?", ["avo"], "Minha avó fazia feijão todo domingo",
              context: "A smell of beans drifts from a kitchen window.", nudge: "Say your grandma made beans on Sundays.", rephrase: "Era a minha avó que fazia feijão no domingo.", example: "Minha avó fazia feijão todo domingo")
          ]),

        t("pt-fam-community", "Community", "🤝",
          "Júlia asks how you help where you live",
          "Participo de um grupo do bairro. Ajudo numa cozinha comunitária. Os vizinhos fazem uma festa todo ano. Gosto de ajudar quem precisa.",
          [
            p("pt-fam-community-club", "I take part in a neighborhood group", "Participo de um grupo do bairro", ["participo", "grupo", "bairro"],
              tip: "Participar de is to take part in. Do is de + o.", cue: "Você faz alguma coisa pela sua comunidade?", cueEnglish: "Do you do anything for your community?",
              nudge: "Say you take part in a neighborhood group.", example: "Participo de um grupo de leitura no bairro"),
            p("pt-fam-community-kitchen", "I help at a community kitchen", "Ajudo numa cozinha comunitária", ["ajudo", "cozinha", "comunitaria"],
              tip: "Ajudar em is to help at. Comunitária agrees with cozinha, which is feminine.", cue: "Onde você ajuda?", cueEnglish: "Where do you help?",
              nudge: "Say where you help out.", example: "Ajudo numa cozinha comunitária aos sábados"),
            p("pt-fam-community-party", "The neighbors throw a party every year", "Os vizinhos fazem uma festa todo ano", ["vizinhos", "festa", "ano"],
              tip: "Fazer uma festa is the everyday way to throw a party. Todo ano is every year.", cue: "Tem festa no seu bairro?", cueEnglish: "Is there a party in your neighborhood?",
              nudge: "Say the neighbors throw a party each year.", example: "Os vizinhos fazem uma festa junina todo ano"),
            p("pt-fam-community-help", "I like helping people who need it", "Gosto de ajudar quem precisa", ["gosto", "ajudar", "precisa"],
              tip: "Gosto de + infinitive. Quem precisa is whoever needs it.", cue: "Por que você ajuda?", cueEnglish: "Why do you help?",
              nudge: "Say you like to help whoever needs it.", example: "Gosto de ajudar os vizinhos mais velhos")
          ],
          [
            b("pt-fam-community-q1", "Você faz alguma coisa pela sua comunidade?", "Do you do anything for your community?", ["participo", "ajudo"], "Participo de um grupo do bairro, or Ajudo numa cozinha comunitária",
              context: "Júlia points at a poster on the wall.", nudge: "Say what you take part in or help with.", rephrase: "Eu ajudo numa cozinha comunitária.", example: "Participo de um grupo do bairro"),
            b("pt-fam-community-q2", "Tem festa no seu bairro?", "Is there a party in your neighborhood?", ["vizinhos"], "Os vizinhos fazem uma festa todo ano",
              context: "Colored flags hang between the houses.", nudge: "Say who throws the party and when.", rephrase: "Todo ano os vizinhos fazem uma festa.", example: "Os vizinhos fazem uma festa todo ano"),
            b("pt-fam-community-q3", "Por que você ajuda?", "Why do you help?", ["gosto"], "Gosto de ajudar quem precisa",
              context: "She passes you a bag of groceries.", nudge: "Start with Gosto de ajudar.", rephrase: "Eu gosto de ajudar quem precisa.", example: "Gosto de ajudar quem precisa")
          ]),

        t("pt-fam-social", "Social life", "👥",
          "Júlia asks how you treat people and what matters socially",
          "A gente se cumprimenta com um beijo no rosto. É importante tratar bem todo mundo. Eu me dou bem com os vizinhos. Converso com as pessoas na rua.",
          [
            p("pt-fam-social-greet", "We greet each other with a kiss on the cheek", "A gente se cumprimenta com um beijo no rosto", ["gente", "cumprimenta", "beijo"],
              tip: "Se cumprimenta means they greet each other. Many Brazilians do one or two cheek kisses, depending on the region.", cue: "Como vocês se cumprimentam?", cueEnglish: "How do you greet each other?",
              nudge: "Say how you greet with a kiss.", example: "Entre amigos a gente se cumprimenta com um abraço"),
            p("pt-fam-social-kind", "It's important to treat everyone well", "É importante tratar bem todo mundo", ["importante", "tratar", "mundo"],
              tip: "Tratar bem is to treat well. É importante + infinitive is a general truth.", cue: "O que é importante para você?", cueEnglish: "What's important to you?",
              nudge: "Say it's important to treat everyone well.", example: "É importante tratar bem os mais velhos"),
            p("pt-fam-social-neighbors", "I get along well with my neighbors", "Eu me dou bem com os vizinhos", ["dou", "bem", "vizinhos"],
              tip: "Dar-se bem com is to get along with. Everyday speech puts me before the verb.", cue: "Você conhece os seus vizinhos?", cueEnglish: "Do you know your neighbors?",
              nudge: "Say you get along well with them.", example: "Eu me dou bem com todo mundo do prédio"),
            p("pt-fam-social-talk", "I talk to people on the street", "Converso com as pessoas na rua", ["converso", "pessoas", "rua"],
              tip: "Conversar com is to chat with. Na rua is em + a rua.", cue: "Você fala com desconhecidos?", cueEnglish: "Do you talk to strangers?",
              nudge: "Say you chat with people outside.", example: "Converso com as pessoas na fila do mercado")
          ],
          [
            b("pt-fam-social-q1", "Como vocês se cumprimentam?", "How do you greet each other?", ["beijo"], "A gente se cumprimenta com um beijo no rosto",
              context: "Two friends greet each other across the plaza.", nudge: "Say what you do when you meet.", rephrase: "A gente dá um beijo no rosto para se cumprimentar.", example: "A gente se cumprimenta com um beijo no rosto"),
            b("pt-fam-social-q2", "O que é importante para você?", "What's important to you?", ["tratar"], "É importante tratar bem todo mundo",
              context: "Júlia thinks about her own neighbors.", nudge: "Say it's important to treat people well.", rephrase: "Para mim, é importante tratar bem todo mundo.", example: "É importante tratar bem todo mundo"),
            b("pt-fam-social-q3", "Você conhece os seus vizinhos?", "Do you know your neighbors?", ["dou"], "Eu me dou bem com os vizinhos",
              context: "A neighbor waves from a balcony.", nudge: "Say you get along well with them.", rephrase: "Me dou bem com os meus vizinhos.", example: "Eu me dou bem com os vizinhos")
          ]),

        // MARK: Grammar (gram)

        t("pt-gram-identity", "Ser or estar", "🔁",
          "Júlia asks who you are and how things are right now",
          "Eu sou de uma cidade pequena. Hoje eu estou em casa. Meu vizinho é muito simpático. Eu estou estudando português agora.",
          [
            p("pt-gram-identity-from", "I'm from a small town", "Eu sou de uma cidade pequena", ["sou", "cidade", "pequena"],
              tip: "Ser is for identity and origin: sou de. The basic order is subject, verb, then the rest.", cue: "De onde você é?", cueEnglish: "Where are you from?",
              nudge: "Say Eu sou de, then your town.", example: "Eu sou de uma cidade perto do mar"),
            p("pt-gram-identity-home", "Today I'm at home", "Hoje eu estou em casa", ["hoje", "estou", "casa"],
              tip: "Estar is for location and states that change. A time word like hoje can open the sentence.", cue: "Onde você está hoje?", cueEnglish: "Where are you today?",
              nudge: "Start with Hoje, then estou.", example: "Hoje eu estou no trabalho"),
            p("pt-gram-identity-neighbor", "My neighbor is very friendly", "Meu vizinho é muito simpático", ["vizinho", "muito", "simpatico"],
              tip: "Ser + adjective is a lasting trait. The adjective follows the noun and agrees: vizinha simpática.", cue: "Como é o seu vizinho?", cueEnglish: "What's your neighbor like?",
              nudge: "Say your neighbor is very friendly.", example: "Minha vizinha é muito simpática"),
            p("pt-gram-identity-studying", "I'm studying Portuguese right now", "Eu estou estudando português agora", ["estou", "estudando", "portugues"],
              tip: "Estar + a verb ending in -ndo says what is happening now. Portugal says estou a estudar.", cue: "O que você está fazendo agora?", cueEnglish: "What are you doing right now?",
              nudge: "Say Estou estudando and what.", example: "Eu estou estudando português todo dia")
          ],
          [
            b("pt-gram-identity-q1", "De onde você é?", "Where are you from?", ["sou", "pequena"], "Eu sou de uma cidade pequena",
              context: "Júlia asks while she stirs her coffee.", nudge: "Use sou for where you are from.", rephrase: "Sou de uma cidade pequena.", example: "Eu sou de uma cidade pequena"),
            b("pt-gram-identity-q2", "Onde você está hoje?", "Where are you today?", ["casa"], "Hoje eu estou em casa",
              context: "It is raining outside.", nudge: "Use estou for where you are now.", rephrase: "Estou em casa hoje.", example: "Hoje eu estou em casa"),
            b("pt-gram-identity-q3", "O que você está fazendo agora?", "What are you doing right now?", ["estudando"], "Eu estou estudando português agora",
              context: "Your notebook lies open on the table.", nudge: "Estou + a verb ending in -ndo.", rephrase: "Agora eu estou estudando português.", example: "Eu estou estudando português agora")
          ]),

        t("pt-gram-past", "Past: perfeito and imperfeito", "🕰️",
          "Júlia asks what happened and what it used to be like",
          "Ontem eu fui ao mercado. Antigamente eu morava no interior. Estava chovendo quando eu cheguei. Foi um dia muito bonito.",
          [
            p("pt-gram-past-yesterday", "Yesterday I went to the market", "Ontem eu fui ao mercado", ["ontem", "fui", "mercado"],
              tip: "The pretérito perfeito is a finished action at a clear time. Fui is I went, and also I was.", cue: "O que você fez ontem?", cueEnglish: "What did you do yesterday?",
              nudge: "Start with Ontem, then fui.", example: "Ontem eu fui ao cinema"),
            p("pt-gram-past-lived", "I used to live in the countryside", "Antigamente eu morava no interior", ["antigamente", "morava", "interior"],
              tip: "The imperfeito (morava) is for background and habits: used to live. No interior is the countryside.", cue: "Onde você morava antes?", cueEnglish: "Where did you live before?",
              nudge: "Say where you used to live.", example: "Antigamente eu morava perto da praia"),
            p("pt-gram-past-raining", "It was raining when I arrived", "Estava chovendo quando eu cheguei", ["estava", "chovendo", "cheguei"],
              tip: "Imperfeito for the background (estava chovendo), perfeito for the event that interrupted it (cheguei).", cue: "O que estava acontecendo quando você chegou?", cueEnglish: "What was happening when you arrived?",
              nudge: "Say what the weather was doing when you arrived.", example: "Estava tocando música quando eu cheguei"),
            p("pt-gram-past-day", "It was a really nice day", "Foi um dia muito bonito", ["foi", "dia", "bonito"],
              tip: "Foi is the perfeito of ser, and it sums up a finished day. Dia is masculine, so bonito.", cue: "Como foi o passeio no domingo?", cueEnglish: "How was the outing on Sunday?",
              nudge: "Say it was a really nice day.", example: "Foi um dia muito agradável")
          ],
          [
            b("pt-gram-past-q1", "O que você fez ontem?", "What did you do yesterday?", ["fui"], "Ontem eu fui ao mercado",
              context: "Júlia sees your shopping bag.", nudge: "Say Ontem eu fui.", rephrase: "Fui ao mercado ontem.", example: "Ontem eu fui ao mercado"),
            b("pt-gram-past-q2", "Onde você morava antes?", "Where did you live before?", ["antigamente", "interior"], "Antigamente eu morava no interior",
              context: "She looks at an old map on the wall.", nudge: "Use morava for where you used to live.", rephrase: "Eu morava no interior.", example: "Antigamente eu morava no interior"),
            b("pt-gram-past-q3", "O que estava acontecendo quando você chegou?", "What was happening when you arrived?", ["chovendo"], "Estava chovendo quando eu cheguei",
              context: "You shake out a wet umbrella.", nudge: "Say it was raining when you arrived.", rephrase: "Quando eu cheguei, estava chovendo.", example: "Estava chovendo quando eu cheguei")
          ]),

        t("pt-gram-pron", "Object pronouns", "👉",
          "Júlia asks who you know, who you call and who you thank",
          "Eu a conheço bem. Eu te ligo amanhã. Ele me deu o livro ontem. Eu lhe agradeço pela ajuda.",
          [
            p("pt-gram-pron-know", "I know her well", "Eu a conheço bem", ["conheco", "bem"],
              tip: "A is her, o is him, as a direct object. It goes before the verb. In casual speech many say eu conheço ela.", cue: "Você conhece a Marina?", cueEnglish: "Do you know Marina?",
              nudge: "Say you know her well, with a before the verb.", example: "Eu o conheço desde criança"),
            p("pt-gram-pron-call", "I'll call you tomorrow", "Eu te ligo amanhã", ["te", "ligo", "amanha"],
              tip: "Te is you, as an object, with você in everyday speech. It sits before the verb.", cue: "Quando você vai me ligar?", cueEnglish: "When are you going to call me?",
              nudge: "Say Eu te ligo and when.", example: "Eu te ligo depois do almoço"),
            p("pt-gram-pron-gave", "He gave me the book yesterday", "Ele me deu o livro ontem", ["deu", "livro", "ontem"],
              tip: "Me is to me. The plural is nos: ele nos deu o livro.", cue: "Quem te deu esse livro?", cueEnglish: "Who gave you that book?",
              nudge: "Say Ele me deu and what.", example: "Ela nos deu um presente"),
            p("pt-gram-pron-thank", "I thank you for the help", "Eu lhe agradeço pela ajuda", ["agradeco", "ajuda"],
              tip: "Lhe is to you, to him or to her, and it sounds formal and polite. Agradecer takes an indirect object. Pela is por + a.", cue: "Uma senhora gentil acabou de te ajudar. O que você diz a ela?", cueEnglish: "A kind older woman just helped you. What do you say to her?",
              nudge: "Say Eu lhe agradeço and for what.", example: "Eu lhe agradeço pela atenção")
          ],
          [
            b("pt-gram-pron-q1", "Você conhece a Marina?", "Do you know Marina?", ["conheco"], "Eu a conheço bem",
              context: "A woman waves from the other side of the street.", nudge: "Say you know her well.", rephrase: "Conheço ela bem.", example: "Eu a conheço bem"),
            b("pt-gram-pron-q2", "Quando você vai me ligar?", "When are you going to call me?", ["ligo", "amanha"], "Eu te ligo amanhã",
              context: "Júlia puts her phone into her bag.", nudge: "Say you will call her tomorrow.", rephrase: "Amanhã eu te ligo.", example: "Eu te ligo amanhã"),
            b("pt-gram-pron-q3", "Uma senhora gentil acabou de te ajudar. O que você diz a ela?", "A kind older woman just helped you. What do you say to her?", ["agradeco"], "Eu lhe agradeço pela ajuda",
              context: "The woman has carried your bag up the steps.", nudge: "Thank her formally with lhe.", rephrase: "Agradeço muito a sua ajuda.", example: "Eu lhe agradeço pela ajuda")
          ]),

        t("pt-gram-pofor", "Por or para", "🎁",
          "Júlia asks who a gift is for and how you get around",
          "Eu trabalho para uma empresa. Eu estudo pela manhã. Este presente é para você. Eu passo pelo parque todo dia.",
          [
            p("pt-gram-pofor-company", "I work for a company", "Eu trabalho para uma empresa", ["trabalho", "para", "empresa"],
              tip: "Para is for a recipient, a purpose or an employer. Trabalhar para is to work for.", cue: "Para quem você trabalha?", cueEnglish: "Who do you work for?",
              nudge: "Say Eu trabalho para and who.", example: "Eu trabalho para uma empresa pequena"),
            p("pt-gram-pofor-morning", "I study in the morning", "Eu estudo pela manhã", ["estudo", "pela", "manha"],
              tip: "Por means during or through. Pela is por + a. De manhã is just as common.", cue: "Quando você estuda?", cueEnglish: "When do you study?",
              nudge: "Say Eu estudo pela manhã.", example: "Eu estudo pela manhã e trabalho à tarde"),
            p("pt-gram-pofor-gift", "This gift is for you", "Este presente é para você", ["presente", "para", "voce"],
              tip: "Para marks the person who gets something. Este is this, near the speaker.", cue: "Esse presente é para mim?", cueEnglish: "Is this gift for me?",
              nudge: "Say the gift is for her, with para.", example: "Esse livro é para a minha mãe"),
            p("pt-gram-pofor-park", "I go through the park every day", "Eu passo pelo parque todo dia", ["passo", "pelo", "parque"],
              tip: "Passar por is to go through or by. Pelo is por + o. Por also gives a cause: por causa do trânsito.", cue: "Por onde você passa para ir ao trabalho?", cueEnglish: "Which way do you go to work?",
              nudge: "Say you pass through the park.", example: "Eu passo pela praça todo dia")
          ],
          [
            b("pt-gram-pofor-q1", "Para quem você trabalha?", "Who do you work for?", ["empresa"], "Eu trabalho para uma empresa",
              context: "Júlia glances at your work badge.", nudge: "Use para for an employer.", rephrase: "Trabalho para uma empresa.", example: "Eu trabalho para uma empresa"),
            b("pt-gram-pofor-q2", "Quando você estuda?", "When do you study?", ["pela", "manha"], "Eu estudo pela manhã",
              context: "She sees your notebooks on the table.", nudge: "Use pela for the morning.", rephrase: "De manhã eu estudo.", example: "Eu estudo pela manhã"),
            b("pt-gram-pofor-q3", "Esse presente é para mim?", "Is this gift for me?", ["voce"], "Este presente é para você",
              context: "You hold out a small wrapped box.", nudge: "Say it is for her with para.", rephrase: "Sim, esse presente é para você.", example: "Este presente é para você")
          ]),

        t("pt-gram-compare", "Comparing things", "📊",
          "Júlia asks you to compare places and ways to get around",
          "O metrô é mais rápido do que o ônibus. Aqui tem menos trânsito do que lá. Essa praia é tão bonita quanto a outra. Esta é a cidade mais bonita do país.",
          [
            p("pt-gram-compare-metro", "The subway is faster than the bus", "O metrô é mais rápido do que o ônibus", ["metro", "mais", "rapido", "onibus"],
              tip: "Mais + adjective + do que is more than. Que alone is also common in speech.", cue: "Para chegar ao centro, qual é a melhor opção?", cueEnglish: "To get downtown, what's the best option?",
              nudge: "Use mais rápido do que.", example: "A bicicleta é mais rápida do que o carro"),
            p("pt-gram-compare-traffic", "Here there is less traffic than there", "Aqui tem menos trânsito do que lá", ["aqui", "menos", "transito"],
              tip: "Menos + noun + do que is less than. Lá is there, far from the speaker.", cue: "Como é o trânsito aqui, comparado com a cidade grande?", cueEnglish: "How is the traffic here compared with the big city?",
              nudge: "Say there is less traffic here.", example: "Aqui tem menos barulho do que lá"),
            p("pt-gram-compare-beach", "This beach is as pretty as the other one", "Essa praia é tão bonita quanto a outra", ["praia", "tao", "bonita", "quanto"],
              tip: "Tão + adjective + quanto is as ... as. Como works too in speech.", cue: "Qual praia é mais bonita?", cueEnglish: "Which beach is prettier?",
              nudge: "Say they are equally pretty with tão ... quanto.", example: "Esse bairro é tão tranquilo quanto o outro"),
            p("pt-gram-compare-best", "This is the prettiest city in the country", "Esta é a cidade mais bonita do país", ["cidade", "mais", "bonita", "pais"],
              tip: "The superlative is the article + mais + adjective. Melhor is irregular: o melhor lugar do mundo.", cue: "Qual é a sua cidade favorita?", cueEnglish: "What's your favorite city?",
              nudge: "Use a cidade mais bonita.", example: "Essa é a melhor praia do Brasil")
          ],
          [
            b("pt-gram-compare-q1", "Para chegar ao centro, qual é a melhor opção?", "To get downtown, what's the best option?", ["rapido"], "O metrô é mais rápido do que o ônibus",
              context: "A crowded bus is stuck at a red light.", nudge: "Use mais rápido do que.", rephrase: "O metrô é mais rápido que o ônibus.", example: "O metrô é mais rápido do que o ônibus"),
            b("pt-gram-compare-q2", "Como é o trânsito aqui, comparado com a cidade grande?", "How is the traffic here compared with the big city?", ["menos"], "Aqui tem menos trânsito do que lá",
              context: "Júlia counts the few cars on the street.", nudge: "Use menos ... do que.", rephrase: "Aqui o trânsito é menor do que lá.", example: "Aqui tem menos trânsito do que lá"),
            b("pt-gram-compare-q3", "Qual é a sua cidade favorita?", "What's your favorite city?", ["pais"], "Esta é a cidade mais bonita do país",
              context: "She spreads a map out on the table.", nudge: "Use a cidade mais bonita.", rephrase: "Para mim, é a cidade mais bonita do país.", example: "Esta é a cidade mais bonita do país")
          ]),

        t("pt-gram-cond", "Would: futuro do pretérito", "🔀",
          "Júlia asks what you would do if you had the chance",
          "Se eu pudesse, viajaria para o Japão. Eu teria mais tempo livre. Eu faria uma viagem longa. Você poderia me ajudar?",
          [
            p("pt-gram-cond-travel", "If I could, I would travel to Japan", "Se eu pudesse, viajaria para o Japão", ["pudesse", "viajaria", "japao"],
              tip: "The futuro do pretérito (-ia endings) means would. After se, the imperfect subjunctive: se eu pudesse.", cue: "Qual seria a viagem dos seus sonhos?", cueEnglish: "What would your dream trip be?",
              nudge: "Say Se eu pudesse, then viajaria.", example: "Se eu pudesse, moraria perto do mar"),
            p("pt-gram-cond-time", "I would have more free time", "Eu teria mais tempo livre", ["teria", "tempo", "livre"],
              tip: "Teria is would have: the infinitive plus -ia. Only fazer, dizer and trazer are irregular: faria, diria, traria.", cue: "O que mudaria na sua vida com menos trabalho?", cueEnglish: "What would change in your life with less work?",
              nudge: "Say Eu teria and what.", example: "Eu teria mais tempo para a família"),
            p("pt-gram-cond-do", "I would take a long trip", "Eu faria uma viagem longa", ["faria", "viagem", "longa"],
              tip: "Faria is would do or would make, from fazer. Longa agrees with viagem.", cue: "O que você faria numa semana de folga?", cueEnglish: "What would you do with a week off?",
              nudge: "Say Eu faria, then what.", example: "Eu faria um curso de culinária"),
            p("pt-gram-cond-ask", "Could you help me?", "Você poderia me ajudar?", ["poderia", "ajudar"],
              tip: "Poderia is a polite could. It softens a request. With an older person, say O senhor poderia or A senhora poderia.", cue: "Você precisa de ajuda com a mala. Como pede a um desconhecido?", cueEnglish: "You need help with your suitcase. How do you ask a stranger?",
              nudge: "Ask politely with poderia.", example: "O senhor poderia me dizer as horas?")
          ],
          [
            b("pt-gram-cond-q1", "Qual seria a viagem dos seus sonhos?", "What would your dream trip be?", ["viajaria", "japao"], "Se eu pudesse, viajaria para o Japão",
              context: "Júlia opens a travel magazine.", nudge: "Say Se eu pudesse, then viajaria.", rephrase: "Eu viajaria para o Japão se pudesse.", example: "Se eu pudesse, viajaria para o Japão"),
            b("pt-gram-cond-q2", "O que mudaria na sua vida com menos trabalho?", "What would change in your life with less work?", ["teria", "viagem"], "Eu teria mais tempo livre, or Eu faria uma viagem longa",
              context: "She sighs at her full calendar.", nudge: "Use teria or faria.", rephrase: "Eu teria mais tempo para mim.", example: "Eu faria uma viagem longa"),
            b("pt-gram-cond-q3", "Você precisa de ajuda com a mala. Como pede a um desconhecido?", "You need help with your suitcase. How do you ask a stranger?", ["poderia"], "Você poderia me ajudar?",
              context: "A stranger stands by the station steps.", nudge: "Ask politely with poderia.", rephrase: "Poderia me ajudar, por favor?", example: "Você poderia me ajudar?")
          ]),

        t("pt-gram-perfect", "Mais-que-perfeito: tinha feito", "📝",
          "Júlia asks what had already happened before something else",
          "Quando eu cheguei, a festa já tinha começado. Eu nunca tinha provado açaí antes. Ela já tinha saído quando eu liguei. A gente tinha terminado o trabalho antes do almoço.",
          [
            p("pt-gram-perfect-party", "When I arrived, the party had already started", "Quando eu cheguei, a festa já tinha começado", ["cheguei", "festa", "tinha", "comecado"],
              tip: "Tinha + participle is the mais-que-perfeito: an action done before another past action.", cue: "Você chegou cedo à festa?", cueEnglish: "Did you get to the party early?",
              nudge: "Say Quando eu cheguei, then tinha começado.", example: "Quando eu cheguei, o filme já tinha começado"),
            p("pt-gram-perfect-acai", "I had never tried açaí before", "Eu nunca tinha provado açaí antes", ["nunca", "tinha", "provado", "acai"],
              tip: "Nunca tinha + participle is had never done. The participle provado does not change after tinha.", cue: "Era a primeira vez que você provava açaí?", cueEnglish: "Was it your first time trying açaí?",
              nudge: "Say you had never tried it.", example: "Eu nunca tinha visto o mar antes"),
            p("pt-gram-perfect-left", "She had already left when I called", "Ela já tinha saído quando eu liguei", ["ela", "tinha", "saido", "liguei"],
              tip: "Já tinha saído is had already left. The perfeito liguei is the later event.", cue: "Você falou com a Ana?", cueEnglish: "Did you talk to Ana?",
              nudge: "Say she had already left when you called.", example: "Ele já tinha dormido quando eu cheguei"),
            p("pt-gram-perfect-work", "We had finished the work before lunch", "A gente tinha terminado o trabalho antes do almoço", ["gente", "tinha", "terminado", "almoco"],
              tip: "In speech Brazilians use tinha + participle. The one-word form (terminara) is mostly written.", cue: "Por que vocês estavam livres à tarde?", cueEnglish: "Why were you free in the afternoon?",
              nudge: "Say you had finished before lunch.", example: "A gente tinha comprado tudo antes da chuva")
          ],
          [
            b("pt-gram-perfect-q1", "Você chegou cedo à festa?", "Did you get to the party early?", ["tinha", "comecado"], "Quando eu cheguei, a festa já tinha começado",
              context: "Music drifts from a window down the street.", nudge: "Say the party had already started.", rephrase: "A festa já tinha começado quando eu cheguei.", example: "Quando eu cheguei, a festa já tinha começado"),
            b("pt-gram-perfect-q2", "Era a primeira vez que você provava açaí?", "Was it your first time trying açaí?", ["nunca"], "Eu nunca tinha provado açaí antes",
              context: "She sets a purple bowl in front of you.", nudge: "Say you had never tried it.", rephrase: "Nunca tinha provado açaí.", example: "Eu nunca tinha provado açaí antes"),
            b("pt-gram-perfect-q3", "Você falou com a Ana?", "Did you talk to Ana?", ["saido"], "Ela já tinha saído quando eu liguei",
              context: "Júlia checks her phone.", nudge: "Say she had already left.", rephrase: "Quando eu liguei, ela já tinha saído.", example: "Ela já tinha saído quando eu liguei")
          ]),

        t("pt-gram-relative", "Relative pronouns", "🔗",
          "Júlia asks about the people and places you mention",
          "A pessoa que eu conheci ontem é muito simpática. Esta é a cidade onde eu nasci. Conheço um escritor cujo livro é muito famoso. A comida de que eu mais gosto é a feijoada.",
          [
            p("pt-gram-relative-person", "The person I met yesterday is very friendly", "A pessoa que eu conheci ontem é muito simpática", ["pessoa", "conheci", "simpatica"],
              tip: "Que links a noun to the rest: a pessoa que eu conheci. It works for people and things.", cue: "Quem é aquela pessoa?", cueEnglish: "Who is that person?",
              nudge: "Say a pessoa que eu conheci.", example: "O livro que eu li é muito bom"),
            p("pt-gram-relative-city", "This is the city where I was born", "Esta é a cidade onde eu nasci", ["cidade", "onde", "nasci"],
              tip: "Onde is where, after a noun that names a place.", cue: "Que cidade é essa?", cueEnglish: "What city is this?",
              nudge: "Say Esta é a cidade onde.", example: "Essa é a rua onde eu moro"),
            p("pt-gram-relative-whose", "I know a writer whose book is very famous", "Conheço um escritor cujo livro é muito famoso", ["escritor", "cujo", "livro", "famoso"],
              tip: "Cujo is whose. It agrees with the thing owned, not the owner: cujo livro, cuja casa.", cue: "Você conhece algum escritor famoso?", cueEnglish: "Do you know any famous writers?",
              nudge: "Use cujo for whose.", example: "Tenho uma amiga cuja casa fica perto do mar"),
            p("pt-gram-relative-food", "The food I like most is feijoada", "A comida de que eu mais gosto é a feijoada", ["comida", "gosto", "feijoada"],
              tip: "Gostar takes de, so the relative is de que. Many people drop the de in speech, but de que is the standard form.", cue: "Qual é a sua comida favorita?", cueEnglish: "What's your favorite food?",
              nudge: "Say a comida de que eu mais gosto.", example: "A música de que eu mais gosto é o samba")
          ],
          [
            b("pt-gram-relative-q1", "Quem é aquela pessoa?", "Who is that person?", ["conheci"], "A pessoa que eu conheci ontem é muito simpática",
              context: "Júlia nods toward someone at the next table.", nudge: "Say the person you met yesterday.", rephrase: "É a pessoa que eu conheci ontem.", example: "A pessoa que eu conheci ontem é muito simpática"),
            b("pt-gram-relative-q2", "Que cidade é essa?", "What city is this?", ["nasci"], "Esta é a cidade onde eu nasci",
              context: "You show her a photo on your phone.", nudge: "Use onde for where you were born.", rephrase: "É a cidade onde eu nasci.", example: "Esta é a cidade onde eu nasci"),
            b("pt-gram-relative-q3", "Você conhece algum escritor famoso?", "Do you know any famous writers?", ["cujo"], "Conheço um escritor cujo livro é muito famoso",
              context: "A bookshop sits behind her.", nudge: "Use cujo for whose.", rephrase: "Conheço um escritor famoso, cujo livro é muito conhecido.", example: "Conheço um escritor cujo livro é muito famoso")
          ]),

        t("pt-gram-subj", "Subjunctive: wishes, feelings, doubt", "💭",
          "Júlia asks how you feel about what other people do",
          "Espero que você venha amanhã. Fico feliz que você esteja aqui. Duvido que seja difícil. É importante que todos participem.",
          [
            p("pt-gram-subj-hope", "I hope you come tomorrow", "Espero que você venha amanhã", ["espero", "venha", "amanha"],
              tip: "Esperar que takes the present subjunctive. Venha is vir in the subjunctive.", cue: "Eu não sei se posso ir amanhã.", cueEnglish: "She isn't sure she can come tomorrow.",
              nudge: "Say Espero que você venha.", example: "Espero que você chegue cedo"),
            p("pt-gram-subj-glad", "I'm glad you're here", "Fico feliz que você esteja aqui", ["fico", "feliz", "esteja"],
              tip: "A feeling about someone else's action takes the subjunctive. Esteja is estar in the subjunctive. Feliz is the same for every gender.", cue: "Vim te visitar sem avisar!", cueEnglish: "She says she came to visit you without warning!",
              nudge: "Say Fico feliz que você esteja aqui.", example: "Fico feliz que você goste da cidade"),
            p("pt-gram-subj-doubt", "I doubt it will be hard", "Duvido que seja difícil", ["duvido", "seja", "dificil"],
              tip: "Duvidar que takes the subjunctive. Seja is ser in the subjunctive.", cue: "O exame vai ser difícil?", cueEnglish: "Will the exam be hard?",
              nudge: "Say Duvido que seja.", example: "Duvido que chova hoje"),
            p("pt-gram-subj-important", "It's important that everyone take part", "É importante que todos participem", ["importante", "todos", "participem"],
              tip: "É importante que takes the subjunctive. For -ar verbs the endings turn to -e: participem.", cue: "O que é importante num projeto de equipe?", cueEnglish: "What's important in a team project?",
              nudge: "Say É importante que todos participem.", example: "É importante que você descanse")
          ],
          [
            b("pt-gram-subj-q1", "Eu não sei se posso ir amanhã.", "I don't know if I can go tomorrow.", ["venha"], "Espero que você venha amanhã",
              context: "Júlia scrolls through her calendar.", nudge: "Say you hope she comes.", rephrase: "Espero que você possa vir amanhã.", example: "Espero que você venha amanhã"),
            b("pt-gram-subj-q2", "Vim te visitar sem avisar!", "I came to visit you without warning!", ["esteja"], "Fico feliz que você esteja aqui",
              context: "She laughs at your door with a bag of bread.", nudge: "Say you are glad she is here.", rephrase: "Que bom que você veio.", example: "Fico feliz que você esteja aqui"),
            b("pt-gram-subj-q3", "O exame vai ser difícil?", "Will the exam be hard?", ["duvido"], "Duvido que seja difícil",
              context: "She sips her coffee, thinking about next week.", nudge: "Say Duvido que seja.", rephrase: "Eu duvido que seja muito difícil.", example: "Duvido que seja difícil")
          ]),

        t("pt-gram-passive", "Passive voice and passive se", "🪧",
          "Júlia asks how things are built, sold and said here",
          "A igreja foi construída no século dezoito. As frutas são vendidas na feira. Aqui se vende pão. No Brasil se fala português.",
          [
            p("pt-gram-passive-church", "The church was built in the eighteenth century", "A igreja foi construída no século dezoito", ["igreja", "construida", "seculo", "dezoito"],
              tip: "Ser + participle is the passive: foi construída. The participle agrees with the subject: a igreja, construída.", cue: "Que idade tem essa igreja?", cueEnglish: "How old is this church?",
              nudge: "Say foi construída, then when.", example: "A ponte foi construída há cem anos"),
            p("pt-gram-passive-fruit", "Fruit is sold at the street market", "As frutas são vendidas na feira", ["frutas", "vendidas", "feira"],
              tip: "São vendidas is the present passive, with a plural subject. Feira is the open-air market.", cue: "Onde dá para comprar frutas frescas?", cueEnglish: "Where can you buy fresh fruit?",
              nudge: "Say as frutas são vendidas, then where.", example: "Os pães são vendidos na padaria"),
            p("pt-gram-passive-bread", "Bread is sold here", "Aqui se vende pão", ["aqui", "vende", "pao"],
              tip: "Passive se: se + the verb in the third person. With a plural subject the verb is plural: aqui se vendem pães.", cue: "O que tem para comprar nessa padaria?", cueEnglish: "What is there to buy at this bakery?",
              nudge: "Say Aqui se vende, then what.", example: "Aqui se vendem frutas frescas"),
            p("pt-gram-passive-language", "Portuguese is spoken in Brazil", "No Brasil se fala português", ["brasil", "fala", "portugues"],
              tip: "Se fala português means Portuguese is spoken. The se goes before the verb after a place phrase like no Brasil.", cue: "Em que língua as pessoas conversam no Brasil?", cueEnglish: "What language do people speak in Brazil?",
              nudge: "Say No Brasil se fala, then the language.", example: "Aqui se fala devagar")
          ],
          [
            b("pt-gram-passive-q1", "Que idade tem essa igreja?", "How old is this church?", ["construida"], "A igreja foi construída no século dezoito",
              context: "You stand in front of an old stone church.", nudge: "Use foi construída.", rephrase: "Ela foi construída no século dezoito.", example: "A igreja foi construída no século dezoito"),
            b("pt-gram-passive-q2", "Onde dá para comprar frutas frescas?", "Where can you buy fresh fruit?", ["vendidas"], "As frutas são vendidas na feira",
              context: "Crates of mangos sit in the sun.", nudge: "Use são vendidas.", rephrase: "Na feira se vendem frutas frescas.", example: "As frutas são vendidas na feira"),
            b("pt-gram-passive-q3", "O que tem para comprar nessa padaria?", "What is there to buy at this bakery?", ["pao"], "Aqui se vende pão",
              context: "A sign hangs over the bakery door.", nudge: "Use se vende.", rephrase: "Se vende pão aqui.", example: "Aqui se vende pão")
          ]),

        // MARK: Language and culture (lang)

        t("pt-lang-world", "Portuguese in the world", "🌎",
          "Júlia asks where Portuguese is spoken and how it changes",
          "O português é falado em vários países. Muitas palavras vêm do árabe. O sotaque muda de uma região para outra. No Brasil se diz ônibus, em Portugal se diz autocarro.",
          [
            p("pt-lang-world-countries", "Portuguese is spoken in several countries", "O português é falado em vários países", ["portugues", "falado", "paises"],
              tip: "É falado is the passive: is spoken. Portuguese is official in nine countries on four continents.", cue: "Em quais países as pessoas falam português?", cueEnglish: "In which countries do people speak Portuguese?",
              nudge: "Say the language is spoken in several countries.", example: "O português é falado no Brasil e em Angola"),
            p("pt-lang-world-arabic", "Many words come from Arabic", "Muitas palavras vêm do árabe", ["palavras", "vem", "arabe"],
              tip: "Vêm, with a circumflex, is the plural of vem: they come. Words that start with al- often come from Arabic: almofada, algodão.", cue: "De onde vem a palavra almofada?", cueEnglish: "Where does the word almofada come from?",
              nudge: "Say many words come from Arabic.", example: "A palavra açúcar vem do árabe"),
            p("pt-lang-world-accent", "The accent changes from one region to another", "O sotaque muda de uma região para outra", ["sotaque", "muda", "regiao", "outra"],
              tip: "De uma região para outra is from one region to another. Sotaque is accent.", cue: "Todo mundo fala igual no Brasil?", cueEnglish: "Does everyone speak the same in Brazil?",
              nudge: "Say the accent changes by region.", example: "O sotaque do Rio é diferente do sotaque de São Paulo"),
            p("pt-lang-world-words", "In Brazil people say ônibus, in Portugal they say autocarro", "No Brasil se diz ônibus, em Portugal se diz autocarro", ["brasil", "onibus", "portugal", "autocarro"],
              tip: "Brazil says ônibus, trem and café da manhã. Portugal says autocarro, comboio and pequeno-almoço.", cue: "O que muda entre o português do Brasil e o de Portugal?", cueEnglish: "What's different between Brazilian and European Portuguese?",
              nudge: "Give one word that differs.", example: "No Brasil se diz trem, em Portugal se diz comboio")
          ],
          [
            b("pt-lang-world-q1", "Em quais países as pessoas falam português?", "In which countries do people speak Portuguese?", ["falado"], "O português é falado em vários países",
              context: "Júlia unrolls a world map on the table.", nudge: "Say it is spoken in several countries.", rephrase: "Falam português em vários países.", example: "O português é falado em vários países"),
            b("pt-lang-world-q2", "De onde vem a palavra almofada?", "Where does the word almofada come from?", ["arabe"], "Muitas palavras vêm do árabe",
              context: "She points at a cushion on the sofa.", nudge: "Say many words come from Arabic.", rephrase: "Muitas palavras portuguesas vêm do árabe.", example: "Muitas palavras vêm do árabe"),
            b("pt-lang-world-q3", "O que muda entre o português do Brasil e o de Portugal?", "What's different between Brazilian and European Portuguese?", ["autocarro"], "No Brasil se diz ônibus, em Portugal se diz autocarro",
              context: "A tourist from Lisbon waves from the next table.", nudge: "Give the bus example.", rephrase: "Em Portugal se diz autocarro.", example: "No Brasil se diz ônibus, em Portugal se diz autocarro")
          ]),

        t("pt-lang-customs", "Customs and celebrations", "🎊",
          "Júlia asks which holidays you celebrate",
          "O Carnaval é celebrado em fevereiro ou março. Tem muita comida, música e dança. Eu adoro o Natal. No Natal a gente come panetone e rabanada.",
          [
            p("pt-lang-customs-carnaval", "Carnival is celebrated in February or March", "O Carnaval é celebrado em fevereiro ou março", ["carnaval", "celebrado", "fevereiro"],
              tip: "É celebrado is the passive: is celebrated. Months are lowercase in Portuguese.", cue: "Qual é a maior festa do Brasil?", cueEnglish: "What's the biggest party in Brazil?",
              nudge: "Say Carnival is celebrated in February or March.", example: "A festa junina é celebrada em junho"),
            p("pt-lang-customs-food", "There is a lot of food, music and dance", "Tem muita comida, música e dança", ["comida", "musica", "danca"],
              tip: "Tem muita comida: muita agrees with comida, which is feminine.", cue: "Como são as festas?", cueEnglish: "What are the celebrations like?",
              nudge: "Say there is food, music and dance.", example: "Tem muita gente e muita alegria"),
            p("pt-lang-customs-christmas", "I love Christmas", "Eu adoro o Natal", ["adoro", "natal"],
              tip: "Adorar is to love, stronger than gostar de. Holidays take o: o Natal.", cue: "Qual é a sua festa favorita?", cueEnglish: "What's your favorite holiday?",
              nudge: "Say you love Christmas.", example: "Eu adoro a festa junina"),
            p("pt-lang-customs-eat", "At Christmas we eat panettone and rabanada", "No Natal a gente come panetone e rabanada", ["natal", "gente", "panetone", "rabanada"],
              tip: "A gente is the everyday we. Rabanada is Brazilian-style French toast, a Christmas treat.", cue: "O que vocês comem nessa época?", cueEnglish: "What do you eat at that time of year?",
              nudge: "Say what you eat at Christmas.", example: "Na festa junina a gente come canjica")
          ],
          [
            b("pt-lang-customs-q1", "Qual é a maior festa do Brasil?", "What's the biggest party in Brazil?", ["carnaval"], "O Carnaval é celebrado em fevereiro ou março",
              context: "Colorful streamers hang over the plaza.", nudge: "Say Carnival is celebrated in February or March.", rephrase: "O Carnaval acontece em fevereiro ou março.", example: "O Carnaval é celebrado em fevereiro ou março"),
            b("pt-lang-customs-q2", "Qual é a sua festa favorita?", "What's your favorite holiday?", ["adoro"], "Eu adoro o Natal",
              context: "She points at a string of lights.", nudge: "Say Eu adoro and the holiday.", rephrase: "Eu gosto muito do Natal.", example: "Eu adoro o Natal"),
            b("pt-lang-customs-q3", "O que vocês comem nessa época?", "What do you eat at that time of year?", ["panetone", "rabanada"], "No Natal a gente come panetone e rabanada",
              context: "A bakery window is full of sweet loaves.", nudge: "Say what you eat at Christmas.", rephrase: "Na ceia a gente come panetone e rabanada.", example: "No Natal a gente come panetone e rabanada")
          ]),

        t("pt-lang-register", "Formal or casual", "🗣️",
          "Júlia asks you to switch between polite and casual",
          "A senhora poderia me ajudar, por favor? Com licença, onde fica o banheiro? E aí, tudo bem? Agradeço pela sua atenção.",
          [
            p("pt-lang-register-polite", "Could you help me, please?", "A senhora poderia me ajudar, por favor?", ["senhora", "poderia", "ajudar"],
              tip: "A senhora is the polite you for a woman, o senhor for a man. Use them with elders and in formal settings instead of você.", cue: "Você precisa de ajuda e a pessoa ao lado é uma senhora mais velha. O que você diz?", cueEnglish: "You need help and the person next to you is an older woman. What do you say?",
              nudge: "Ask with a senhora and poderia.", example: "O senhor poderia me ajudar, por favor?"),
            p("pt-lang-register-excuse", "Excuse me, where is the bathroom?", "Com licença, onde fica o banheiro?", ["licenca", "onde", "fica", "banheiro"],
              tip: "Com licença is excuse me, when you interrupt or pass. Banheiro is the Brazilian word for the restroom.", cue: "Você precisa ir ao banheiro e o garçom está por perto. O que você diz?", cueEnglish: "You need the restroom and the waiter is nearby. What do you say?",
              nudge: "Start with Com licença.", example: "Com licença, onde fica o ponto de ônibus?"),
            p("pt-lang-register-casual", "Hey, how's it going?", "E aí, tudo bem?", ["tudo", "bem"],
              tip: "E aí is very casual, with friends. Tudo bem works everywhere.", cue: "Você encontra um amigo na rua. O que você diz?", cueEnglish: "You run into a friend on the street. What do you say?",
              nudge: "Greet your friend casually.", example: "E aí, beleza?"),
            p("pt-lang-register-thanks", "I thank you for your attention", "Agradeço pela sua atenção", ["agradeco", "atencao"],
              tip: "Agradeço is formal and stays the same for every speaker, unlike the thank-you word that changes with gender.", cue: "A reunião acabou. Como você agradece ao diretor?", cueEnglish: "The meeting is over. How do you thank the director?",
              nudge: "Say Agradeço and for what.", example: "Agradeço pelo seu tempo")
          ],
          [
            b("pt-lang-register-q1", "Você precisa de ajuda e a pessoa ao lado é uma senhora mais velha. O que você diz?", "You need help and the person next to you is an older woman. What do you say?", ["poderia"], "A senhora poderia me ajudar, por favor?",
              context: "An older woman waits at the bus stop with you.", nudge: "Use a senhora and poderia.", rephrase: "A senhora pode me ajudar, por favor?", example: "A senhora poderia me ajudar, por favor?"),
            b("pt-lang-register-q2", "Você encontra um amigo na rua. O que você diz?", "You run into a friend on the street. What do you say?", ["tudo"], "E aí, tudo bem?",
              context: "An old friend waves from across the street.", nudge: "Use a casual greeting.", rephrase: "Oi, tudo bem?", example: "E aí, tudo bem?"),
            b("pt-lang-register-q3", "A reunião acabou. Como você agradece ao diretor?", "The meeting is over. How do you thank the director?", ["agradeco"], "Agradeço pela sua atenção",
              context: "The director gathers his papers.", nudge: "Use a formal thanks.", rephrase: "Agradeço a atenção do senhor.", example: "Agradeço pela sua atenção")
          ]),

        // MARK: Art and creativity (art)

        t("pt-art-visual", "Murals and painting", "🎨",
          "Júlia shows you a mural and asks what it means",
          "Este mural conta a história do bairro. O artista usa cores vivas. O detalhe me impressiona. A arte reflete a comunidade.",
          [
            p("pt-art-visual-story", "This mural tells the story of the neighborhood", "Este mural conta a história do bairro", ["mural", "conta", "historia", "bairro"],
              tip: "Contar is to tell, as in a story. História is both story and history.", cue: "O que você vê neste mural?", cueEnglish: "What do you see in this mural?",
              nudge: "Say what story the mural tells.", example: "Este mural conta a história da cidade"),
            p("pt-art-visual-colors", "The artist uses bright colors", "O artista usa cores vivas", ["artista", "usa", "cores", "vivas"],
              tip: "Cores vivas is bright colors. Vivas agrees with cores, feminine plural.", cue: "O que você acha do estilo?", cueEnglish: "What do you think of the style?",
              nudge: "Say the artist uses bright colors.", example: "A artista usa cores quentes"),
            p("pt-art-visual-detail", "The detail impresses me", "O detalhe me impressiona", ["detalhe", "impressiona"],
              tip: "The thing that impresses is the subject; me is the object. Plural: os detalhes me impressionam.", cue: "O que você achou?", cueEnglish: "What did you think?",
              nudge: "Say the detail impresses you.", example: "As cores me impressionam"),
            p("pt-art-visual-reflect", "Art reflects the community", "A arte reflete a comunidade", ["arte", "reflete", "comunidade"],
              tip: "Refletir is to reflect or to show.", cue: "Por que a arte é importante?", cueEnglish: "Why is art important?",
              nudge: "Say what art reflects.", example: "A arte reflete a nossa cultura")
          ],
          [
            b("pt-art-visual-q1", "O que você vê neste mural?", "What do you see in this mural?", ["historia"], "Este mural conta a história do bairro",
              context: "A tall painted wall rises over a side street.", nudge: "Say what story it tells.", rephrase: "Ele conta a história do bairro.", example: "Este mural conta a história do bairro"),
            b("pt-art-visual-q2", "O que você acha do estilo?", "What do you think of the style?", ["cores", "impressiona"], "O artista usa cores vivas, or O detalhe me impressiona",
              context: "Júlia steps closer to the paint.", nudge: "Talk about the colors or the detail.", rephrase: "Eu gosto das cores vivas.", example: "O artista usa cores vivas"),
            b("pt-art-visual-q3", "Por que a arte é importante?", "Why is art important?", ["reflete"], "A arte reflete a comunidade",
              context: "She glances at the people walking past.", nudge: "Say what art reflects.", rephrase: "Porque ela reflete a comunidade.", example: "A arte reflete a comunidade")
          ]),

        t("pt-art-musicdance", "Music and dance", "💃",
          "Júlia asks what music moves you",
          "Eu gosto de samba e de bossa nova. O forró é do Nordeste. Eu danço no fim de semana. Toco violão desde os dez anos.",
          [
            p("pt-art-music-samba", "I like samba and bossa nova", "Eu gosto de samba e de bossa nova", ["gosto", "samba", "bossa", "nova"],
              tip: "Gostar de + noun. Bossa nova is a smooth style from the late fifties.", cue: "Que tipo de música você escuta?", cueEnglish: "What kind of music do you listen to?",
              nudge: "Say Eu gosto de and the styles.", example: "Eu gosto de música popular brasileira"),
            p("pt-art-music-forro", "Forró is from the Northeast", "O forró é do Nordeste", ["forro", "nordeste"],
              tip: "Forró is dance music with accordion, triangle and zabumba. Do is de + o.", cue: "De onde é o forró?", cueEnglish: "Where is forró from?",
              nudge: "Say where forró is from.", example: "O samba é do Rio de Janeiro"),
            p("pt-art-music-dance", "I dance on the weekend", "Eu danço no fim de semana", ["danco", "fim", "semana"],
              tip: "Dançar is to dance. No fim de semana is on the weekend.", cue: "Você dança?", cueEnglish: "Do you dance?",
              nudge: "Say you dance on the weekend.", example: "Eu danço forró com os amigos"),
            p("pt-art-music-guitar", "I've played guitar since I was ten", "Toco violão desde os dez anos", ["toco", "violao", "desde", "anos"],
              tip: "Tocar is to play an instrument. Desde is since. In Brazil violão is the acoustic guitar; guitarra is electric.", cue: "Desde quando você toca?", cueEnglish: "Since when do you play?",
              nudge: "Say Toco violão desde.", example: "Toco piano desde criança")
          ],
          [
            b("pt-art-music-q1", "Que tipo de música você escuta?", "What kind of music do you listen to?", ["samba"], "Eu gosto de samba e de bossa nova",
              context: "A radio plays softly in the corner.", nudge: "Say what you like to listen to.", rephrase: "Eu escuto samba e bossa nova.", example: "Eu gosto de samba e de bossa nova"),
            b("pt-art-music-q2", "Você dança?", "Do you dance?", ["danco"], "Eu danço no fim de semana",
              context: "Júlia taps her foot to the beat.", nudge: "Say you dance on weekends.", rephrase: "Sim, eu danço nos fins de semana.", example: "Eu danço no fim de semana"),
            b("pt-art-music-q3", "Desde quando você toca?", "Since when do you play?", ["violao"], "Toco violão desde os dez anos",
              context: "She nods at the guitar leaning on the wall.", nudge: "Say what you play and since when.", rephrase: "Eu toco violão há muito tempo.", example: "Toco violão desde os dez anos")
          ]),

        t("pt-art-architecture", "Architecture", "🏛️",
          "Júlia walks you past old buildings and asks what you notice",
          "Esta igreja é mais antiga do que a praça. O prédio tem varandas de ferro. A arquitetura colonial é a mais bonita. As casas são tão coloridas quanto as flores.",
          [
            p("pt-art-architecture-older", "This church is older than the square", "Esta igreja é mais antiga do que a praça", ["igreja", "mais", "antiga", "praca"],
              tip: "Mais + adjective + do que is more than. Antiga agrees with igreja.", cue: "Qual é a mais velha: a igreja ou a praça?", cueEnglish: "Which is older, the church or the square?",
              nudge: "Say the church is older than the square.", example: "Este prédio é mais antigo do que a igreja"),
            p("pt-art-architecture-balconies", "The building has iron balconies", "O prédio tem varandas de ferro", ["predio", "varandas", "ferro"],
              tip: "Tem is has. De ferro is made of iron.", cue: "O que o prédio tem?", cueEnglish: "What does the building have?",
              nudge: "Say the building has iron balconies.", example: "A casa tem portas de madeira"),
            p("pt-art-architecture-colonial", "Colonial architecture is the prettiest", "A arquitetura colonial é a mais bonita", ["arquitetura", "colonial", "mais", "bonita"],
              tip: "A mais bonita is the prettiest. Bonita agrees with a arquitetura.", cue: "Qual é o seu estilo favorito?", cueEnglish: "What's your favorite style?",
              nudge: "Use a mais bonita.", example: "A arquitetura moderna é a mais interessante"),
            p("pt-art-architecture-colorful", "The houses are as colorful as the flowers", "As casas são tão coloridas quanto as flores", ["casas", "tao", "coloridas", "flores"],
              tip: "Tão ... quanto is as ... as. Coloridas agrees with casas, feminine plural.", cue: "Como são as casas daqui?", cueEnglish: "What are the houses like here?",
              nudge: "Say the houses are as colorful as flowers.", example: "As ruas são tão estreitas quanto antigas")
          ],
          [
            b("pt-art-architecture-q1", "Qual é a mais velha: a igreja ou a praça?", "Which is older, the church or the square?", ["antiga"], "Esta igreja é mais antiga do que a praça",
              context: "You stand between a stone church and a wide square.", nudge: "Say the church is older.", rephrase: "A igreja é mais antiga que a praça.", example: "Esta igreja é mais antiga do que a praça"),
            b("pt-art-architecture-q2", "O que o prédio tem?", "What does the building have?", ["varandas"], "O prédio tem varandas de ferro",
              context: "Júlia points up at the façade.", nudge: "Say what the building has.", rephrase: "Tem varandas de ferro.", example: "O prédio tem varandas de ferro"),
            b("pt-art-architecture-q3", "Qual é o seu estilo favorito?", "What's your favorite style?", ["colonial"], "A arquitetura colonial é a mais bonita",
              context: "She runs her hand along an old wall.", nudge: "Say which style is prettiest.", rephrase: "Eu acho a arquitetura colonial a mais bonita.", example: "A arquitetura colonial é a mais bonita")
          ]),

        t("pt-art-fashion", "Fashion and style", "👗",
          "Júlia compliments your outfit and asks what style says about you",
          "A roupa diz muito sobre a pessoa. Eu me visto com roupas escuras. O que você está usando é elegante. Comprei esta camisa na feira.",
          [
            p("pt-art-fashion-clothes", "Clothes say a lot about a person", "A roupa diz muito sobre a pessoa", ["roupa", "diz", "sobre", "pessoa"],
              tip: "Dizer is to say; diz is it says. Sobre is about.", cue: "O que o jeito de se vestir revela?", cueEnglish: "What does the way you dress reveal?",
              nudge: "Say clothes say a lot about a person.", example: "A roupa diz muito sobre o estilo de vida"),
            p("pt-art-fashion-dark", "I dress in dark clothes", "Eu me visto com roupas escuras", ["visto", "roupas", "escuras"],
              tip: "Vestir-se is to get dressed: eu me visto. Escuras agrees with roupas.", cue: "Quais cores você prefere?", cueEnglish: "Which colors do you prefer?",
              nudge: "Say you dress in dark clothes.", example: "Eu me visto com roupas claras no verão"),
            p("pt-art-fashion-elegant", "What you're wearing is elegant", "O que você está usando é elegante", ["usando", "elegante"],
              tip: "O que is what, the thing that. Elegante is the same for masculine and feminine.", cue: "Olha o que eu estou usando hoje!", cueEnglish: "Look what I'm wearing today!",
              nudge: "Compliment what she is wearing.", example: "O que você está usando é lindo"),
            p("pt-art-fashion-bought", "I bought this shirt at the street market", "Comprei esta camisa na feira", ["comprei", "camisa", "feira"],
              tip: "Comprei is I bought, the perfeito. Na feira is em + a feira.", cue: "Onde você comprou essa camisa?", cueEnglish: "Where did you buy that shirt?",
              nudge: "Say you bought it at the market.", example: "Comprei este casaco numa loja pequena")
          ],
          [
            b("pt-art-fashion-q1", "Quais cores você prefere?", "Which colors do you prefer?", ["escuras"], "Eu me visto com roupas escuras",
              context: "Júlia looks at your jacket.", nudge: "Say you dress in dark clothes.", rephrase: "Eu uso roupas escuras.", example: "Eu me visto com roupas escuras"),
            b("pt-art-fashion-q2", "Olha o que eu estou usando hoje!", "Look what I'm wearing today!", ["elegante"], "O que você está usando é elegante",
              context: "She does a little twirl in a new dress.", nudge: "Compliment her outfit.", rephrase: "Você está elegante hoje.", example: "O que você está usando é elegante"),
            b("pt-art-fashion-q3", "Onde você comprou essa camisa?", "Where did you buy that shirt?", ["feira"], "Comprei esta camisa na feira",
              context: "She fingers the fabric of your sleeve.", nudge: "Say you bought it at the market.", rephrase: "Eu comprei na feira.", example: "Comprei esta camisa na feira")
          ]),

        // MARK: Science and technology (sci)

        t("pt-sci-phone", "My phone and me", "📱",
          "Júlia asks how much you depend on your phone",
          "Eu uso o celular para tudo. Passo muito tempo nas redes sociais. Ele me ajuda a falar com a minha família. É uma ferramenta útil.",
          [
            p("pt-sci-phone-everything", "I use my phone for everything", "Eu uso o celular para tudo", ["uso", "celular", "tudo"],
              tip: "Celular is the Brazilian word for cell phone. Para tudo is for everything.", cue: "Para que você usa o celular?", cueEnglish: "What do you use your phone for?",
              nudge: "Say you use it for everything.", example: "Eu uso o celular para trabalhar"),
            p("pt-sci-phone-time", "I spend a lot of time on social media", "Passo muito tempo nas redes sociais", ["passo", "tempo", "redes"],
              tip: "Passar tempo is to spend time. Nas is em + as.", cue: "Onde você passa mais tempo online?", cueEnglish: "Where do you spend the most time online?",
              nudge: "Say you spend a lot of time on social media.", example: "Passo muito tempo nos aplicativos de mensagem"),
            p("pt-sci-phone-family", "It helps me talk with my family", "Ele me ajuda a falar com a minha família", ["ajuda", "falar", "familia"],
              tip: "Ajudar a + infinitive is to help someone do something. Ele refers to o celular.", cue: "O celular ajuda você em alguma coisa?", cueEnglish: "Does your phone help you with anything?",
              nudge: "Say it helps you talk with your family.", example: "Ele me ajuda a estudar"),
            p("pt-sci-phone-useful", "It's a useful tool", "É uma ferramenta útil", ["ferramenta", "util"],
              tip: "Útil is the same for masculine and feminine. Ferramenta is feminine.", cue: "Então ele é mais útil do que perigoso?", cueEnglish: "So is it more useful than dangerous?",
              nudge: "Say it's a useful tool.", example: "É uma ferramenta muito prática")
          ],
          [
            b("pt-sci-phone-q1", "Para que você usa o celular?", "What do you use your phone for?", ["uso"], "Eu uso o celular para tudo",
              context: "Júlia sees you checking your screen.", nudge: "Say Eu uso and what for.", rephrase: "Uso o celular para tudo.", example: "Eu uso o celular para tudo"),
            b("pt-sci-phone-q2", "Onde você passa mais tempo online?", "Where do you spend the most time online?", ["redes"], "Passo muito tempo nas redes sociais",
              context: "A notification buzzes on the table.", nudge: "Say you spend time on social media.", rephrase: "Eu passo muito tempo nas redes sociais.", example: "Passo muito tempo nas redes sociais"),
            b("pt-sci-phone-q3", "Então ele é mais útil do que perigoso?", "So is it more useful than dangerous?", ["ferramenta"], "É uma ferramenta útil",
              context: "She puts her own phone face down.", nudge: "Say it's a useful tool.", rephrase: "Para mim, é uma ferramenta útil.", example: "É uma ferramenta útil")
          ]),

        t("pt-sci-innov", "Innovation", "🔬",
          "Júlia tells you about a discovery in the news",
          "Os cientistas descobriram uma vacina nova. A inteligência artificial está mudando o trabalho. É um grande avanço. Acredito que o futuro será mais rápido.",
          [
            p("pt-sci-innov-vaccine", "Scientists discovered a new vaccine", "Os cientistas descobriram uma vacina nova", ["cientistas", "descobriram", "vacina"],
              tip: "Descobriram is the perfeito, a finished event. Nova follows vacina and agrees with it.", cue: "Qual foi a grande notícia de ciência esta semana?", cueEnglish: "What was the big science news this week?",
              nudge: "Say scientists discovered a vaccine.", example: "Os cientistas descobriram um planeta novo"),
            p("pt-sci-innov-ai", "Artificial intelligence is changing work", "A inteligência artificial está mudando o trabalho", ["inteligencia", "artificial", "mudando", "trabalho"],
              tip: "Está mudando is estar + -ndo: what is happening now, over a period.", cue: "Como a tecnologia está afetando o trabalho?", cueEnglish: "How is technology affecting work?",
              nudge: "Say AI is changing work.", example: "A tecnologia está mudando a escola"),
            p("pt-sci-innov-advance", "It's a great breakthrough", "É um grande avanço", ["grande", "avanco"],
              tip: "Grande before the noun means great or important. After it, it means big.", cue: "O que você acha dessa descoberta?", cueEnglish: "What do you think about this discovery?",
              nudge: "Say it's a big breakthrough.", example: "É um avanço muito importante"),
            p("pt-sci-innov-future", "I believe the future will be faster", "Acredito que o futuro será mais rápido", ["acredito", "futuro", "sera", "rapido"],
              tip: "Acreditar que + indicative when you state a belief. Será is the future of ser.", cue: "Como você imagina o futuro?", cueEnglish: "How do you imagine the future?",
              nudge: "Say Acredito que o futuro.", example: "Acredito que o futuro será melhor")
          ],
          [
            b("pt-sci-innov-q1", "Qual foi a grande notícia de ciência esta semana?", "What was the big science news this week?", ["vacina"], "Os cientistas descobriram uma vacina nova",
              context: "Júlia holds up a newspaper.", nudge: "Say scientists discovered a vaccine.", rephrase: "Descobriram uma vacina nova.", example: "Os cientistas descobriram uma vacina nova"),
            b("pt-sci-innov-q2", "O que você acha dessa descoberta?", "What do you think about this discovery?", ["avanco"], "É um grande avanço",
              context: "She taps the headline.", nudge: "Say it is a big breakthrough.", rephrase: "Acho que é um grande avanço.", example: "É um grande avanço"),
            b("pt-sci-innov-q3", "Como você imagina o futuro?", "How do you imagine the future?", ["acredito"], "Acredito que o futuro será mais rápido",
              context: "She looks out at a city of glass towers.", nudge: "Start with Acredito que.", rephrase: "Eu acredito que tudo vai ficar mais rápido.", example: "Acredito que o futuro será mais rápido")
          ]),

        t("pt-sci-everyday", "Science in daily life", "🧪",
          "Júlia asks what science you notice at home",
          "A ciência está na cozinha. Quando a água ferve, ela vira vapor. Os painéis solares economizam dinheiro. Eu uso um aplicativo para aprender.",
          [
            p("pt-sci-everyday-kitchen", "Science is in the kitchen", "A ciência está na cozinha", ["ciencia", "cozinha"],
              tip: "Está is for where something is. Na is em + a.", cue: "Onde tem ciência no seu dia a dia?", cueEnglish: "Where is there science in your daily life?",
              nudge: "Say where science is at home.", example: "A ciência está em todo lugar"),
            p("pt-sci-everyday-water", "When water boils, it turns into steam", "Quando a água ferve, ela vira vapor", ["agua", "ferve", "vapor"],
              tip: "Quando + present is a general truth. Virar is to turn into. Ferve is from ferver.", cue: "O que acontece com a água na panela quente?", cueEnglish: "What happens to water in a hot pot?",
              nudge: "Say when water boils, it turns into steam.", example: "Quando a água esfria, ela vira gelo"),
            p("pt-sci-everyday-solar", "Solar panels save money", "Os painéis solares economizam dinheiro", ["paineis", "solares", "economizam", "dinheiro"],
              tip: "Painéis is the plural of painel. Solares is plural too. Economizar is to save.", cue: "Por que as pessoas instalam painéis solares?", cueEnglish: "Why do people install solar panels?",
              nudge: "Say solar panels save money.", example: "A luz solar economiza energia"),
            p("pt-sci-everyday-app", "I use an app to learn", "Eu uso um aplicativo para aprender", ["uso", "aplicativo", "aprender"],
              tip: "Para + infinitive is in order to. Aplicativo is the Brazilian word for app.", cue: "Como você estuda idiomas?", cueEnglish: "How do you study languages?",
              nudge: "Say you use an app to learn.", example: "Eu uso um aplicativo para treinar a pronúncia")
          ],
          [
            b("pt-sci-everyday-q1", "Onde tem ciência no seu dia a dia?", "Where is there science in your daily life?", ["cozinha"], "A ciência está na cozinha",
              context: "A kettle starts to whistle.", nudge: "Say where the science is.", rephrase: "Tem ciência na cozinha.", example: "A ciência está na cozinha"),
            b("pt-sci-everyday-q2", "O que acontece com a água na panela quente?", "What happens to water in a hot pot?", ["vapor"], "Quando a água ferve, ela vira vapor",
              context: "Steam rises from the stove.", nudge: "Say it turns into steam.", rephrase: "A água vira vapor quando ferve.", example: "Quando a água ferve, ela vira vapor"),
            b("pt-sci-everyday-q3", "Como você estuda idiomas?", "How do you study languages?", ["aplicativo"], "Eu uso um aplicativo para aprender",
              context: "Júlia glances at your phone screen.", nudge: "Say you use an app.", rephrase: "Eu aprendo com um aplicativo.", example: "Eu uso um aplicativo para aprender")
          ]),

        t("pt-sci-impact", "Impact on society", "⚖️",
          "Júlia asks whether technology helps or hurts",
          "A tecnologia cria empregos e também acaba com outros. Acho que é bom, mas existem riscos. Os jovens passam muito tempo diante da tela. É necessário regular as redes sociais.",
          [
            p("pt-sci-impact-jobs", "Technology creates jobs and also ends others", "A tecnologia cria empregos e também acaba com outros", ["tecnologia", "cria", "empregos", "outros"],
              tip: "Acabar com is to put an end to. Outros stands for other jobs.", cue: "Como a tecnologia afeta o mercado de trabalho?", cueEnglish: "How does technology affect the job market?",
              nudge: "Say it creates jobs and ends others.", example: "A tecnologia cria novas profissões"),
            p("pt-sci-impact-risks", "I think it's good, but there are risks", "Acho que é bom, mas existem riscos", ["acho", "bom", "riscos"],
              tip: "Acho que + indicative gives an opinion. Existem is there are, plural.", cue: "Você acha que a tecnologia é boa ou ruim?", cueEnglish: "Do you think technology is good or bad?",
              nudge: "Say it's good but has risks.", example: "Acho que é útil, mas existem perigos"),
            p("pt-sci-impact-screen", "Young people spend a lot of time in front of a screen", "Os jovens passam muito tempo diante da tela", ["jovens", "tempo", "tela"],
              tip: "Diante de is in front of. Jovens is the same for masculine and feminine.", cue: "E os jovens, como usam o tempo livre hoje?", cueEnglish: "And young people, how do they use their free time today?",
              nudge: "Say young people spend time in front of a screen.", example: "Os jovens passam muito tempo no celular"),
            p("pt-sci-impact-regulate", "It's necessary to regulate social media", "É necessário regular as redes sociais", ["necessario", "regular", "redes"],
              tip: "É necessário + infinitive is an impersonal need. Regular here is a verb, to regulate.", cue: "O governo deveria fazer alguma coisa?", cueEnglish: "Should the government do something?",
              nudge: "Say it's necessary to regulate social media.", example: "É necessário proteger as crianças online")
          ],
          [
            b("pt-sci-impact-q1", "Você acha que a tecnologia é boa ou ruim?", "Do you think technology is good or bad?", ["riscos"], "Acho que é bom, mas existem riscos",
              context: "Júlia puts down her phone and thinks.", nudge: "Say it's good, but there are risks.", rephrase: "Eu acho que é bom, mas tem riscos.", example: "Acho que é bom, mas existem riscos"),
            b("pt-sci-impact-q2", "E os jovens, como usam o tempo livre hoje?", "And young people, how do they use their free time today?", ["tela"], "Os jovens passam muito tempo diante da tela",
              context: "A group of teens sits silently on a bench.", nudge: "Say they spend time in front of a screen.", rephrase: "Os jovens ficam muito tempo diante da tela.", example: "Os jovens passam muito tempo diante da tela"),
            b("pt-sci-impact-q3", "O governo deveria fazer alguma coisa?", "Should the government do something?", ["regular"], "É necessário regular as redes sociais",
              context: "She folds her newspaper.", nudge: "Say it's necessary to regulate social media.", rephrase: "Eu acho necessário regular as redes sociais.", example: "É necessário regular as redes sociais")
          ]),

        // MARK: Contemporary life (cont)

        t("pt-cont-career", "Career plans", "🎯",
          "Júlia asks what you studied, did and want to do",
          "Quero estudar engenharia. Trabalhei num escritório por dois anos. Um dia vou ter o meu próprio negócio. Vou me candidatar a uma vaga aqui.",
          [
            p("pt-cont-career-study", "I want to study engineering", "Quero estudar engenharia", ["quero", "estudar", "engenharia"],
              tip: "Querer + infinitive is want to. Courses of study have no article: estudar engenharia.", cue: "Qual é o seu plano para a faculdade?", cueEnglish: "What's your plan for college?",
              nudge: "Say Quero estudar and what.", example: "Quero estudar medicina"),
            p("pt-cont-career-worked", "I worked in an office for two years", "Trabalhei num escritório por dois anos", ["trabalhei", "escritorio", "dois", "anos"],
              tip: "Trabalhei is the perfeito: a finished period. Por dois anos is for two years.", cue: "Você já trabalhou?", cueEnglish: "Have you worked before?",
              nudge: "Say where and for how long.", example: "Trabalhei numa loja por um ano"),
            p("pt-cont-career-business", "Someday I'm going to have my own business", "Um dia vou ter o meu próprio negócio", ["dia", "vou", "proprio", "negocio"],
              tip: "Vou + infinitive is going to. Um dia is someday. Próprio is own.", cue: "Qual é o seu sonho para o futuro?", cueEnglish: "What's your dream for the future?",
              nudge: "Say Um dia vou ter, then what.", example: "Um dia vou ter uma casa perto do mar"),
            p("pt-cont-career-apply", "I'm going to apply for a position here", "Vou me candidatar a uma vaga aqui", ["vou", "candidatar", "vaga"],
              tip: "Candidatar-se a is to apply for. Vaga is an opening.", cue: "Você quer trabalhar aqui?", cueEnglish: "Do you want to work here?",
              nudge: "Say Vou me candidatar a uma vaga.", example: "Vou me candidatar a uma bolsa de estudos")
          ],
          [
            b("pt-cont-career-q1", "Qual é o seu plano para a faculdade?", "What's your plan for college?", ["engenharia"], "Quero estudar engenharia",
              context: "Júlia flips through a college brochure.", nudge: "Say Quero estudar and the field.", rephrase: "Eu quero estudar engenharia.", example: "Quero estudar engenharia"),
            b("pt-cont-career-q2", "Você já trabalhou?", "Have you worked before?", ["escritorio"], "Trabalhei num escritório por dois anos",
              context: "She looks at your résumé on the table.", nudge: "Say where you worked and for how long.", rephrase: "Eu trabalhei dois anos num escritório.", example: "Trabalhei num escritório por dois anos"),
            b("pt-cont-career-q3", "Qual é o seu sonho para o futuro?", "What's your dream for the future?", ["negocio"], "Um dia vou ter o meu próprio negócio",
              context: "Júlia raises her coffee cup like a toast.", nudge: "Say what you will have someday.", rephrase: "Algum dia eu vou ter o meu próprio negócio.", example: "Um dia vou ter o meu próprio negócio")
          ]),

        t("pt-cont-health", "Food and health", "🥗",
          "Júlia asks about your routine and what you eat",
          "Eu como mais verduras do que antes. Eu preciso dormir oito horas. Minha cabeça está doendo. É importante fazer exercício.",
          [
            p("pt-cont-health-veg", "I eat more vegetables than before", "Eu como mais verduras do que antes", ["como", "verduras", "antes"],
              tip: "Mais ... do que is more than. Como is I eat, from comer.", cue: "Como está a sua alimentação?", cueEnglish: "How is your diet?",
              nudge: "Say you eat more vegetables than before.", example: "Eu como mais frutas do que antes"),
            p("pt-cont-health-sleep", "I need to sleep eight hours", "Eu preciso dormir oito horas", ["preciso", "dormir", "oito", "horas"],
              tip: "Preciso + infinitive is I need to. No de is needed before the verb.", cue: "Quanto tempo de sono é bom para você?", cueEnglish: "How much sleep is good for you?",
              nudge: "Say you need to sleep eight hours.", example: "Eu preciso descansar mais"),
            p("pt-cont-health-head", "My head hurts", "Minha cabeça está doendo", ["cabeca", "doendo"],
              tip: "The body part is the subject of the verb: minha cabeça está doendo. Estou com dor de cabeça means the same.", cue: "O que você está sentindo?", cueEnglish: "What are you feeling?",
              nudge: "Say your head hurts.", example: "Meu estômago está doendo"),
            p("pt-cont-health-exercise", "It's important to exercise", "É importante fazer exercício", ["importante", "fazer", "exercicio"],
              tip: "Fazer exercício is to exercise. Praticar esporte is to play a sport.", cue: "O que ajuda a ter saúde?", cueEnglish: "What helps you stay healthy?",
              nudge: "Say it's important to exercise.", example: "É importante beber água")
          ],
          [
            b("pt-cont-health-q1", "Como está a sua alimentação?", "How is your diet?", ["verduras"], "Eu como mais verduras do que antes",
              context: "Júlia peeks into your grocery bag.", nudge: "Say you eat more vegetables.", rephrase: "Hoje eu como mais verduras.", example: "Eu como mais verduras do que antes"),
            b("pt-cont-health-q2", "Quanto tempo de sono é bom para você?", "How much sleep is good for you?", ["oito"], "Eu preciso dormir oito horas",
              context: "She yawns over her coffee.", nudge: "Say you need eight hours.", rephrase: "Preciso de oito horas de sono.", example: "Eu preciso dormir oito horas"),
            b("pt-cont-health-q3", "O que você está sentindo?", "What are you feeling?", ["doendo"], "Minha cabeça está doendo",
              context: "You rub your forehead.", nudge: "Say your head hurts.", rephrase: "Estou com dor de cabeça.", example: "Minha cabeça está doendo")
          ]),

        t("pt-cont-leisure", "Sports and free time", "⚽",
          "Júlia asks what you do on your day off",
          "Eu corro no parque às terças. Jogo vôlei com os amigos. O meu time ganhou no domingo. O jogo foi muito bom.",
          [
            p("pt-cont-leisure-run", "I run in the park on Tuesdays", "Eu corro no parque às terças", ["corro", "parque", "tercas"],
              tip: "Às terças is on Tuesdays, as a habit. Feminine days take às; sábado and domingo take aos. Correr is to run.", cue: "O que você faz de exercício?", cueEnglish: "What do you do for exercise?",
              nudge: "Say Eu corro and where.", example: "Eu caminho na praia aos domingos"),
            p("pt-cont-leisure-volley", "I play volleyball with friends", "Jogo vôlei com os amigos", ["jogo", "volei", "amigos"],
              tip: "Jogar + sport takes no article in Brazil: jogar vôlei, jogar futebol.", cue: "Você pratica algum esporte?", cueEnglish: "Do you play any sport?",
              nudge: "Say you play volleyball with friends.", example: "Jogo futebol com os colegas"),
            p("pt-cont-leisure-team", "My team won on Sunday", "O meu time ganhou no domingo", ["time", "ganhou", "domingo"],
              tip: "Time is team in Brazil. Ganhou is the perfeito of ganhar: it won.", cue: "Como foi o fim de semana do seu time?", cueEnglish: "How was your team's weekend?",
              nudge: "Say your team won on Sunday.", example: "O meu time perdeu no sábado"),
            p("pt-cont-leisure-match", "The game was really good", "O jogo foi muito bom", ["jogo", "foi", "bom"],
              tip: "Foi is the perfeito of ser: the game was good. Bom agrees with jogo.", cue: "Como foi o jogo?", cueEnglish: "How was the game?",
              nudge: "Say the game was really good.", example: "A festa foi muito boa")
          ],
          [
            b("pt-cont-leisure-q1", "O que você faz de exercício?", "What do you do for exercise?", ["corro"], "Eu corro no parque às terças",
              context: "Júlia sees your running shoes.", nudge: "Say you run in the park.", rephrase: "Às terças eu corro no parque.", example: "Eu corro no parque às terças"),
            b("pt-cont-leisure-q2", "Você pratica algum esporte?", "Do you play any sport?", ["volei"], "Jogo vôlei com os amigos",
              context: "A ball bounces across the plaza.", nudge: "Say you play volleyball with friends.", rephrase: "Eu jogo vôlei com os meus amigos.", example: "Jogo vôlei com os amigos"),
            b("pt-cont-leisure-q3", "Como foi o fim de semana do seu time?", "How was your team's weekend?", ["ganhou"], "O meu time ganhou no domingo",
              context: "She points to a team scarf on a chair.", nudge: "Say your team won on Sunday.", rephrase: "No domingo o meu time ganhou.", example: "O meu time ganhou no domingo")
          ]),

        t("pt-cont-media", "Shows and podcasts", "📺",
          "Júlia asks what you watch and listen to",
          "Eu vi um filme muito bom ontem à noite. As séries brasileiras são populares. Escuto podcasts no ônibus. Há dez anos eles não existiam.",
          [
            p("pt-cont-media-film", "I saw a really good movie last night", "Eu vi um filme muito bom ontem à noite", ["vi", "filme", "bom", "noite"],
              tip: "Vi is I saw, the perfeito of ver. Ontem à noite is last night.", cue: "O que você assistiu ontem?", cueEnglish: "What did you watch yesterday?",
              nudge: "Say what you saw last night.", example: "Eu vi uma série muito boa ontem"),
            p("pt-cont-media-series", "Brazilian series are popular", "As séries brasileiras são populares", ["series", "brasileiras", "populares"],
              tip: "Séries is feminine plural, so brasileiras and populares follow it. Populares is the same for both genders.", cue: "Você gosta de séries?", cueEnglish: "Do you like series?",
              nudge: "Say Brazilian series are popular.", example: "As novelas brasileiras são conhecidas no mundo todo"),
            p("pt-cont-media-podcast", "I listen to podcasts on the bus", "Escuto podcasts no ônibus", ["escuto", "podcasts", "onibus"],
              tip: "Escutar is to listen. No is em + o. In Portugal the bus is autocarro.", cue: "Onde você escuta podcasts?", cueEnglish: "Where do you listen to podcasts?",
              nudge: "Say you listen to podcasts on the bus.", example: "Escuto música no metrô"),
            p("pt-cont-media-before", "Ten years ago they didn't exist", "Há dez anos eles não existiam", ["dez", "anos", "existiam"],
              tip: "Há + time is ago. Existiam is the imperfeito: they did not exist, as a state.", cue: "E os podcasts, sempre existiram?", cueEnglish: "And podcasts, have they always existed?",
              nudge: "Say that ten years ago they didn't exist.", example: "Há vinte anos eles não eram populares")
          ],
          [
            b("pt-cont-media-q1", "O que você assistiu ontem?", "What did you watch yesterday?", ["filme"], "Eu vi um filme muito bom ontem à noite",
              context: "Júlia scrolls through a streaming app.", nudge: "Say what you saw last night.", rephrase: "Ontem à noite eu vi um filme muito bom.", example: "Eu vi um filme muito bom ontem à noite"),
            b("pt-cont-media-q2", "Onde você escuta podcasts?", "Where do you listen to podcasts?", ["escuto"], "Escuto podcasts no ônibus",
              context: "She notices your earbuds.", nudge: "Say where you listen.", rephrase: "No ônibus eu escuto podcasts.", example: "Escuto podcasts no ônibus"),
            b("pt-cont-media-q3", "E os podcasts, sempre existiram?", "And podcasts, have they always existed?", ["dez"], "Há dez anos eles não existiam",
              context: "She laughs at how fast things change.", nudge: "Say that ten years ago they didn't exist.", rephrase: "Dez anos atrás eles não existiam.", example: "Há dez anos eles não existiam")
          ]),

        t("pt-cont-changed", "How life has changed", "⏳",
          "Júlia asks how life was before smartphones",
          "Há vinte anos não tinha internet em casa. Antes, as pessoas escreviam cartas. A tecnologia mudou os nossos hábitos. Agora tudo é mais rápido.",
          [
            p("pt-cont-changed-internet", "Twenty years ago there was no internet at home", "Há vinte anos não tinha internet em casa", ["vinte", "anos", "tinha", "internet"],
              tip: "Não tinha is there wasn't, the imperfeito. Spoken Brazilian says tinha where writing says havia.", cue: "Como era a vida há vinte anos?", cueEnglish: "What was life like twenty years ago?",
              nudge: "Say there was no internet at home.", example: "Há trinta anos não tinha celular"),
            p("pt-cont-changed-letters", "Before, people wrote letters", "Antes, as pessoas escreviam cartas", ["antes", "pessoas", "escreviam", "cartas"],
              tip: "Escreviam is the imperfeito of escrever: they used to write.", cue: "Como as pessoas se comunicavam antes?", cueEnglish: "How did people communicate before?",
              nudge: "Say people used to write letters.", example: "Antes, a gente ligava de um telefone fixo"),
            p("pt-cont-changed-habits", "Technology changed our habits", "A tecnologia mudou os nossos hábitos", ["tecnologia", "mudou", "habitos"],
              tip: "Mudou is the perfeito: a change that happened. Nossos agrees with hábitos.", cue: "O que mudou nos últimos anos?", cueEnglish: "What has changed in recent years?",
              nudge: "Say technology changed our habits.", example: "A internet mudou a nossa vida"),
            p("pt-cont-changed-fast", "Now everything is faster", "Agora tudo é mais rápido", ["agora", "tudo", "mais", "rapido"],
              tip: "Agora is now. Tudo is everything and takes é, singular.", cue: "E hoje, como é a vida?", cueEnglish: "And today, what is life like?",
              nudge: "Say everything is faster now.", example: "Agora tudo é mais fácil")
          ],
          [
            b("pt-cont-changed-q1", "Como era a vida há vinte anos?", "What was life like twenty years ago?", ["internet"], "Há vinte anos não tinha internet em casa",
              context: "Júlia holds up an old telephone card.", nudge: "Say there was no internet at home.", rephrase: "Não tinha internet em casa naquela época.", example: "Há vinte anos não tinha internet em casa"),
            b("pt-cont-changed-q2", "Como as pessoas se comunicavam antes?", "How did people communicate before?", ["cartas"], "Antes, as pessoas escreviam cartas",
              context: "She finds an old letter in a book.", nudge: "Say people used to write letters.", rephrase: "As pessoas escreviam cartas antigamente.", example: "Antes, as pessoas escreviam cartas"),
            b("pt-cont-changed-q3", "E hoje, como é a vida?", "And today, what is life like?", ["rapido"], "Agora tudo é mais rápido",
              context: "A crowd rushes by with phones in hand.", nudge: "Say everything is faster now.", rephrase: "Hoje tudo é mais rápido.", example: "Agora tudo é mais rápido")
          ]),

        t("pt-cont-travel", "Travel and tourism", "🗺️",
          "Júlia asks where you have been and where you would love to go",
          "Já viajei para o Peru. Eu adoraria conhecer Salvador. A passagem de ônibus é barata. Lá tem muitas praias lindas.",
          [
            p("pt-cont-travel-peru", "I've already traveled to Peru", "Já viajei para o Peru", ["ja", "viajei", "peru"],
              tip: "Já viajei is I have traveled. Portuguese uses the simple perfeito here; tenho viajado is for repeated travel up to now. Most countries take an article: o Peru.", cue: "Você já viajou para outro país?", cueEnglish: "Have you ever traveled to another country?",
              nudge: "Say Já viajei para, then where.", example: "Já viajei para o Chile"),
            p("pt-cont-travel-wish", "I would love to visit Salvador", "Eu adoraria conhecer Salvador", ["adoraria", "conhecer", "salvador"],
              tip: "Adoraria is would love, the futuro do pretérito. Conhecer is to visit a place for the first time.", cue: "Qual lugar você gostaria de conhecer?", cueEnglish: "Which place would you like to see?",
              nudge: "Say Eu adoraria conhecer, then where.", example: "Eu adoraria conhecer Florianópolis"),
            p("pt-cont-travel-ticket", "The bus ticket is cheap", "A passagem de ônibus é barata", ["passagem", "onibus", "barata"],
              tip: "Passagem is a ticket for a bus or a plane. Barata agrees with passagem.", cue: "Como é o preço do transporte?", cueEnglish: "How is the price of transport?",
              nudge: "Say the bus ticket is cheap.", example: "A passagem de avião é cara"),
            p("pt-cont-travel-beaches", "There are lots of beautiful beaches there", "Lá tem muitas praias lindas", ["tem", "praias", "lindas"],
              tip: "Muitas praias lindas: both words are feminine plural. Lindas is lovely.", cue: "O que tem de bonito no litoral?", cueEnglish: "What's beautiful on the coast?",
              nudge: "Say there are many beautiful beaches there.", example: "Lá tem muitas cachoeiras lindas")
          ],
          [
            b("pt-cont-travel-q1", "Você já viajou para outro país?", "Have you ever traveled to another country?", ["peru"], "Já viajei para o Peru",
              context: "Júlia unfolds a travel map.", nudge: "Say Já viajei para, then where.", rephrase: "Eu já viajei para o Peru.", example: "Já viajei para o Peru"),
            b("pt-cont-travel-q2", "Qual lugar você gostaria de conhecer?", "Which place would you like to see?", ["adoraria"], "Eu adoraria conhecer Salvador",
              context: "She points at a photo of a coast.", nudge: "Use adoraria for would love.", rephrase: "Eu gostaria de conhecer Salvador.", example: "Eu adoraria conhecer Salvador"),
            b("pt-cont-travel-q3", "Como é o preço do transporte?", "How is the price of transport?", ["barata"], "A passagem de ônibus é barata",
              context: "You wait together at a bus terminal.", nudge: "Say the bus ticket is cheap.", rephrase: "A passagem é barata.", example: "A passagem de ônibus é barata")
          ]),

        // MARK: Global challenges (glob)

        t("pt-glob-global", "Global communication", "🌐",
          "Júlia asks how you stay in touch with the world",
          "As notícias chegam em segundos. Converso com pessoas de outros países. É importante saber outro idioma. Eu me comunico por chamada de vídeo.",
          [
            p("pt-glob-global-news", "News arrives in seconds", "As notícias chegam em segundos", ["noticias", "chegam", "segundos"],
              tip: "Chegam is they arrive, to match as notícias. Em segundos is in seconds.", cue: "Hoje em dia, como a informação viaja?", cueEnglish: "These days, how does information travel?",
              nudge: "Say the news arrives in seconds.", example: "As mensagens chegam em segundos"),
            p("pt-glob-global-people", "I talk with people from other countries", "Converso com pessoas de outros países", ["converso", "pessoas", "outros", "paises"],
              tip: "Conversar com is to talk with. Outros países is other countries.", cue: "Você fala com gente de fora?", cueEnglish: "Do you talk with people from abroad?",
              nudge: "Say you talk with people from other countries.", example: "Converso com amigos de outros países"),
            p("pt-glob-global-language", "It's important to know another language", "É importante saber outro idioma", ["importante", "saber", "idioma"],
              tip: "Saber is to know a skill or a fact. Outro idioma is another language, and outro takes no article.", cue: "Por que vale a pena estudar línguas?", cueEnglish: "Why is it worth studying languages?",
              nudge: "Say it's important to know another language.", example: "É importante falar mais de um idioma"),
            p("pt-glob-global-video", "I keep in touch by video call", "Eu me comunico por chamada de vídeo", ["comunico", "chamada", "video"],
              tip: "Comunicar-se is to communicate: eu me comunico. Por is by means of.", cue: "Como você fala com a família distante?", cueEnglish: "How do you talk with distant family?",
              nudge: "Say you communicate by video call.", example: "Eu me comunico por mensagem")
          ],
          [
            b("pt-glob-global-q1", "Hoje em dia, como a informação viaja?", "These days, how does information travel?", ["segundos"], "As notícias chegam em segundos",
              context: "A phone lights up with a headline.", nudge: "Say the news arrives in seconds.", rephrase: "As notícias chegam muito rápido.", example: "As notícias chegam em segundos"),
            b("pt-glob-global-q2", "Por que vale a pena estudar línguas?", "Why is it worth studying languages?", ["idioma"], "É importante saber outro idioma",
              context: "She watches tourists ask for directions.", nudge: "Say it's important to know another language.", rephrase: "É importante falar outro idioma.", example: "É importante saber outro idioma"),
            b("pt-glob-global-q3", "Como você fala com a família distante?", "How do you talk with distant family?", ["video"], "Eu me comunico por chamada de vídeo",
              context: "Her screen shows a relative waving.", nudge: "Say you use video calls.", rephrase: "Falo com eles por chamada de vídeo.", example: "Eu me comunico por chamada de vídeo")
          ]),

        t("pt-glob-climate", "Climate and nature", "🌍",
          "Júlia asks what should change for the planet",
          "A mudança climática afeta todo mundo. Tem mais secas do que antes. Precisamos proteger as florestas. É necessário reciclar.",
          [
            p("pt-glob-climate-change", "Climate change affects everyone", "A mudança climática afeta todo mundo", ["mudanca", "climatica", "afeta"],
              tip: "Afetar is to affect. Todo mundo is everyone, with a singular verb.", cue: "Quem sofre com o aquecimento do planeta?", cueEnglish: "Who suffers from the warming of the planet?",
              nudge: "Say climate change affects everyone.", example: "A seca afeta toda a região"),
            p("pt-glob-climate-drought", "There are more droughts than before", "Tem mais secas do que antes", ["mais", "secas", "antes"],
              tip: "Tem mais ... do que is there are more than. Secas is plural, from seca.", cue: "O que aconteceu com as chuvas?", cueEnglish: "What happened to the rains?",
              nudge: "Say there are more droughts than before.", example: "Tem mais calor do que antes"),
            p("pt-glob-climate-forest", "We need to protect the forests", "Precisamos proteger as florestas", ["precisamos", "proteger", "florestas"],
              tip: "Precisamos is we need. Proteger is to protect.", cue: "O que a gente precisa fazer pela natureza?", cueEnglish: "What do we need to do for nature?",
              nudge: "Say Precisamos proteger, then what.", example: "Precisamos proteger os rios"),
            p("pt-glob-climate-recycle", "It's necessary to recycle", "É necessário reciclar", ["necessario", "reciclar"],
              tip: "É necessário + infinitive is an impersonal need. Reciclar is to recycle.", cue: "O que cada pessoa pode fazer em casa?", cueEnglish: "What can each person do at home?",
              nudge: "Say it's necessary to recycle.", example: "É necessário economizar água")
          ],
          [
            b("pt-glob-climate-q1", "Quem sofre com o aquecimento do planeta?", "Who suffers from the warming of the planet?", ["afeta"], "A mudança climática afeta todo mundo",
              context: "Júlia reads a headline about a heat wave.", nudge: "Say it affects everyone.", rephrase: "Todo mundo é afetado pela mudança climática.", example: "A mudança climática afeta todo mundo"),
            b("pt-glob-climate-q2", "O que a gente precisa fazer pela natureza?", "What do we need to do for nature?", ["florestas"], "Precisamos proteger as florestas",
              context: "A green hillside fills the view.", nudge: "Say we need to protect the forests.", rephrase: "A gente precisa proteger as florestas.", example: "Precisamos proteger as florestas"),
            b("pt-glob-climate-q3", "O que cada pessoa pode fazer em casa?", "What can each person do at home?", ["reciclar"], "É necessário reciclar",
              context: "She sorts bottles into a bin.", nudge: "Say it's necessary to recycle.", rephrase: "Cada pessoa pode reciclar.", example: "É necessário reciclar")
          ]),

        t("pt-glob-history", "History and identity", "📜",
          "Júlia asks about the history behind a place",
          "A chegada dos portugueses mudou a região. O Brasil se tornou independente no século dezenove. Durante o período colonial, muitas igrejas foram construídas. O meu bisavô chegou de navio.",
          [
            p("pt-glob-history-arrival", "The arrival of the Portuguese changed the region", "A chegada dos portugueses mudou a região", ["chegada", "portugueses", "mudou", "regiao"],
              tip: "Dos is de + os. Mudou is the perfeito: it changed, one event.", cue: "Qual evento marcou o início da história colonial?", cueEnglish: "What event marked the start of colonial history?",
              nudge: "Say the arrival of the Portuguese changed the region.", example: "A chegada dos imigrantes mudou a cidade"),
            p("pt-glob-history-independence", "Brazil became independent in the nineteenth century", "O Brasil se tornou independente no século dezenove", ["brasil", "tornou", "independente", "seculo", "dezenove"],
              tip: "Tornar-se is to become: se tornou. Século dezenove is the nineteenth century. Independente is the same for both genders.", cue: "E a independência, foi quando?", cueEnglish: "And independence, when was it?",
              nudge: "Say Brazil became independent in the nineteenth century.", example: "O país se tornou uma república no século dezenove"),
            p("pt-glob-history-colonial", "In the colonial period, many churches were built", "Durante o período colonial, muitas igrejas foram construídas", ["periodo", "colonial", "igrejas", "construidas"],
              tip: "Foram construídas is the passive, plural: muitas igrejas foram construídas. Durante is during.", cue: "Como era o Brasil na época colonial?", cueEnglish: "What was Brazil like in colonial times?",
              nudge: "Say many churches were built.", example: "Durante a guerra, muitas casas foram destruídas"),
            p("pt-glob-history-ship", "My great-grandfather arrived by ship", "O meu bisavô chegou de navio", ["bisavo", "chegou", "navio"],
              tip: "Bisavô is great-grandfather and bisavó great-grandmother. De navio is by ship.", cue: "Como a sua família veio para cá?", cueEnglish: "How did your family come here?",
              nudge: "Say your great-grandfather arrived by ship.", example: "A minha bisavó chegou de trem")
          ],
          [
            b("pt-glob-history-q1", "Qual evento marcou o início da história colonial?", "What event marked the start of colonial history?", ["chegada"], "A chegada dos portugueses mudou a região",
              context: "A museum map hangs on the wall.", nudge: "Say the arrival of the Portuguese changed the region.", rephrase: "Foi a chegada dos portugueses.", example: "A chegada dos portugueses mudou a região"),
            b("pt-glob-history-q2", "E a independência, foi quando?", "And independence, when was it?", ["dezenove"], "O Brasil se tornou independente no século dezenove",
              context: "Júlia stops in front of a monument.", nudge: "Say it happened in the nineteenth century.", rephrase: "A independência foi no século dezenove.", example: "O Brasil se tornou independente no século dezenove"),
            b("pt-glob-history-q3", "Como a sua família veio para cá?", "How did your family come here?", ["navio"], "O meu bisavô chegou de navio",
              context: "She looks at an old family photo.", nudge: "Say your great-grandfather arrived by ship.", rephrase: "O meu bisavô veio de navio.", example: "O meu bisavô chegou de navio")
          ]),

        t("pt-glob-policy", "Policy and planning", "🏙️",
          "Júlia asks what the city should do, and what you would do if it were up to you",
          "O governo deveria investir em transporte público. Se a decisão fosse minha, eu construiria mais parques. Quanto mais bicicletas, menos trânsito. Segundo o jornal, a cidade está crescendo.",
          [
            p("pt-glob-policy-invest", "The government should invest in public transport", "O governo deveria investir em transporte público", ["governo", "deveria", "investir", "transporte"],
              tip: "Deveria is should, softer than deve. Investir em is to invest in.", cue: "O que o governo deveria fazer?", cueEnglish: "What should the government do?",
              nudge: "Say the government should invest in public transport.", example: "O governo deveria investir em escolas"),
            p("pt-glob-policy-parks", "If the decision were mine, I would build more parks", "Se a decisão fosse minha, eu construiria mais parques", ["decisao", "fosse", "construiria", "parques"],
              tip: "Se + imperfect subjunctive (fosse) and the conditional (construiria) go together. Minha agrees with decisão.", cue: "O que você faria se pudesse decidir?", cueEnglish: "What would you do if you could decide?",
              nudge: "Say what you would build.", example: "Se a escolha fosse minha, eu plantaria mais árvores"),
            p("pt-glob-policy-bikes", "The more bikes, the less traffic", "Quanto mais bicicletas, menos trânsito", ["quanto", "mais", "bicicletas", "menos", "transito"],
              tip: "Quanto mais ..., menos ... is the more ..., the less ... The verb can be left out.", cue: "Como diminuir o trânsito?", cueEnglish: "How can we reduce traffic?",
              nudge: "Say quanto mais bicicletas, menos trânsito.", example: "Quanto mais árvores, mais sombra"),
            p("pt-glob-policy-news", "According to the newspaper, the city is growing", "Segundo o jornal, a cidade está crescendo", ["segundo", "jornal", "cidade", "crescendo"],
              tip: "Segundo is according to. Está crescendo is estar + -ndo: it is growing.", cue: "O que dizem as notícias sobre a cidade?", cueEnglish: "What does the news say about the city?",
              nudge: "Start with Segundo o jornal.", example: "Segundo a pesquisa, o trânsito está melhorando")
          ],
          [
            b("pt-glob-policy-q1", "O que o governo deveria fazer?", "What should the government do?", ["investir"], "O governo deveria investir em transporte público",
              context: "A crowded bus pulls away from the stop.", nudge: "Say it should invest in public transport.", rephrase: "O governo deveria melhorar o transporte público.", example: "O governo deveria investir em transporte público"),
            b("pt-glob-policy-q2", "O que você faria se pudesse decidir?", "What would you do if you could decide?", ["construiria"], "Se a decisão fosse minha, eu construiria mais parques",
              context: "Júlia unrolls a plan of the city.", nudge: "Start with Se a decisão fosse minha.", rephrase: "Eu construiria mais parques se a decisão fosse minha.", example: "Se a decisão fosse minha, eu construiria mais parques"),
            b("pt-glob-policy-q3", "Como diminuir o trânsito?", "How can we reduce traffic?", ["bicicletas"], "Quanto mais bicicletas, menos trânsito",
              context: "A line of cars waits at a red light.", nudge: "Say quanto mais, then menos.", rephrase: "Com mais bicicletas, tem menos trânsito.", example: "Quanto mais bicicletas, menos trânsito")
          ]),

        t("pt-glob-argue", "Making your argument", "🧠",
          "Júlia asks you to take a side and defend it",
          "Em primeiro lugar, é mais barato. Por um lado é rápido, mas por outro é caro. Por exemplo, o ônibus passa a cada dez minutos. Em conclusão, acho que vale a pena.",
          [
            p("pt-glob-argue-first", "First of all, it's cheaper", "Em primeiro lugar, é mais barato", ["primeiro", "lugar", "barato"],
              tip: "Em primeiro lugar opens your first point. Mais barato is cheaper.", cue: "Você é a favor do transporte público? Por quê?", cueEnglish: "Are you in favor of public transport? Why?",
              nudge: "Open with Em primeiro lugar.", example: "Em primeiro lugar, é mais seguro"),
            p("pt-glob-argue-sides", "On one hand it's fast, but on the other it's expensive", "Por um lado é rápido, mas por outro é caro", ["lado", "rapido", "outro", "caro"],
              tip: "Por um lado ... por outro weighs two sides. Por outro lado is the full form.", cue: "Tem desvantagens?", cueEnglish: "Are there downsides?",
              nudge: "Weigh both sides with por um lado.", example: "Por um lado é cômodo, mas por outro é cansativo"),
            p("pt-glob-argue-example", "For example, the bus runs every ten minutes", "Por exemplo, o ônibus passa a cada dez minutos", ["exemplo", "onibus", "passa", "dez", "minutos"],
              tip: "Por exemplo introduces proof. A cada dez minutos is every ten minutes.", cue: "Você pode dar um exemplo?", cueEnglish: "Can you give an example?",
              nudge: "Start with Por exemplo.", example: "Por exemplo, o metrô chega a cada cinco minutos"),
            p("pt-glob-argue-end", "In conclusion, I think it's worth it", "Em conclusão, acho que vale a pena", ["conclusao", "acho", "vale", "pena"],
              tip: "Valer a pena is to be worth it. Em conclusão closes your argument; Para concluir works too.", cue: "E qual é a sua conclusão?", cueEnglish: "And what's your conclusion?",
              nudge: "Close with Em conclusão.", example: "Em conclusão, acho que é a melhor opção")
          ],
          [
            b("pt-glob-argue-q1", "Você é a favor do transporte público? Por quê?", "Are you in favor of public transport? Why?", ["primeiro"], "Em primeiro lugar, é mais barato",
              context: "A debate starts at a lively dinner table.", nudge: "Open with Em primeiro lugar.", rephrase: "Primeiro, porque é mais barato.", example: "Em primeiro lugar, é mais barato"),
            b("pt-glob-argue-q2", "Você pode dar um exemplo?", "Can you give an example?", ["onibus"], "Por exemplo, o ônibus passa a cada dez minutos",
              context: "Júlia asks you to back up your point.", nudge: "Start with Por exemplo.", rephrase: "Por exemplo, o ônibus passa de dez em dez minutos.", example: "Por exemplo, o ônibus passa a cada dez minutos"),
            b("pt-glob-argue-q3", "E qual é a sua conclusão?", "And what's your conclusion?", ["vale"], "Em conclusão, acho que vale a pena",
              context: "Everyone at the table goes quiet.", nudge: "Close with Em conclusão.", rephrase: "No fim, acho que vale a pena.", example: "Em conclusão, acho que vale a pena")
          ]),

        // MARK: Exam-style skills (skill)

        t("pt-skill-cultural", "Products, practices, perspectives", "🔍",
          "Júlia asks how a custom in one place compares to yours",
          "No Brasil, as pessoas dividem a comida. Na minha família, isso é tradição. Isso mostra como a família é importante. Nos Estados Unidos, as pessoas comem mais rápido.",
          [
            p("pt-skill-cultural-share", "In Brazil, people share their food", "No Brasil, as pessoas dividem a comida", ["brasil", "pessoas", "dividem", "comida"],
              tip: "Dividir is to share, to split. Pessoas takes dividem, plural.", cue: "Como as pessoas comem no Brasil?", cueEnglish: "How do people eat in Brazil?",
              nudge: "Say people share food.", example: "No Brasil, as pessoas almoçam em família no domingo"),
            p("pt-skill-cultural-tradition", "In my family, that's a tradition", "Na minha família, isso é tradição", ["minha", "familia", "isso", "tradicao"],
              tip: "Na minha família is in my family. Isso is that, pointing back to what you just said.", cue: "E na sua família?", cueEnglish: "And in your family?",
              nudge: "Say it's a tradition in your family.", example: "Na minha casa, isso é um hábito"),
            p("pt-skill-cultural-shows", "That shows how important family is", "Isso mostra como a família é importante", ["mostra", "familia", "importante"],
              tip: "Isso mostra como ... links a custom to a value. Como is how.", cue: "O que isso mostra sobre a cultura?", cueEnglish: "What does that show about the culture?",
              nudge: "Say it shows how important family is.", example: "Isso mostra como a amizade é valorizada"),
            p("pt-skill-cultural-us", "In the United States, people eat faster", "Nos Estados Unidos, as pessoas comem mais rápido", ["estados", "unidos", "comem", "rapido"],
              tip: "Nos is em + os, because Estados Unidos is plural. Comem is they eat. Mais rápido is faster.", cue: "Como é diferente de onde você vem?", cueEnglish: "How is it different from where you come from?",
              nudge: "Compare with the United States.", example: "Na Europa, as pessoas jantam mais tarde")
          ],
          [
            b("pt-skill-cultural-q1", "Como as pessoas comem no Brasil?", "How do people eat in Brazil?", ["dividem"], "No Brasil, as pessoas dividem a comida",
              context: "A big table is set with shared dishes.", nudge: "Say people share their food.", rephrase: "As pessoas dividem a comida no Brasil.", example: "No Brasil, as pessoas dividem a comida"),
            b("pt-skill-cultural-q2", "E na sua família?", "And in your family?", ["tradicao"], "Na minha família, isso é tradição",
              context: "Júlia leans in, curious.", nudge: "Say it's a tradition in your family.", rephrase: "Na minha casa, isso é tradição.", example: "Na minha família, isso é tradição"),
            b("pt-skill-cultural-q3", "Como é diferente de onde você vem?", "How is it different from where you come from?", ["rapido"], "Nos Estados Unidos, as pessoas comem mais rápido",
              context: "She sets her fork down and waits.", nudge: "Say what is different with mais rápido.", rephrase: "Lá as pessoas comem mais rápido.", example: "Nos Estados Unidos, as pessoas comem mais rápido")
          ]),

        t("pt-skill-qa", "Answering follow-up questions", "🎙️",
          "Júlia asks follow-up questions about your research",
          "Encontrei esse dado num artigo. Esse número me surpreendeu muito. A minha fonte é uma entrevista. Acredito que a cultura muda com o tempo.",
          [
            p("pt-skill-qa-source", "I found that data in an article", "Encontrei esse dado num artigo", ["encontrei", "dado", "artigo"],
              tip: "Encontrei is I found. Num is em + um. Dado is a piece of data.", cue: "Onde você achou essa informação?", cueEnglish: "Where did you find that information?",
              nudge: "Say Encontrei esse dado, then where.", example: "Encontrei esse dado num livro"),
            p("pt-skill-qa-surprise", "That number surprised me a lot", "Esse número me surpreendeu muito", ["numero", "surpreendeu", "muito"],
              tip: "Surpreender works like impressionar: the number is the subject and me is the object. It works for any speaker.", cue: "O que você achou do resultado?", cueEnglish: "What did you think of the result?",
              nudge: "Say the number surprised you.", example: "Essa notícia me surpreendeu"),
            p("pt-skill-qa-interview", "My source is an interview", "A minha fonte é uma entrevista", ["fonte", "entrevista"],
              tip: "Fonte is source. É is is, for what something is.", cue: "Qual é a sua fonte?", cueEnglish: "What's your source?",
              nudge: "Say your source is an interview.", example: "A minha fonte é um relatório"),
            p("pt-skill-qa-culture", "I believe culture changes with time", "Acredito que a cultura muda com o tempo", ["acredito", "cultura", "muda", "tempo"],
              tip: "Acreditar que + indicative states a belief. Com o tempo is over time.", cue: "Qual é a sua opinião sobre o tema?", cueEnglish: "What's your opinion on the topic?",
              nudge: "Start with Acredito que.", example: "Acredito que a língua muda com o tempo")
          ],
          [
            b("pt-skill-qa-q1", "Onde você achou essa informação?", "Where did you find that information?", ["encontrei"], "Encontrei esse dado num artigo",
              context: "Júlia taps the paper in front of you.", nudge: "Say where you found the data.", rephrase: "Esse dado eu encontrei num artigo.", example: "Encontrei esse dado num artigo"),
            b("pt-skill-qa-q2", "O que você achou do resultado?", "What did you think of the result?", ["surpreendeu"], "Esse número me surpreendeu muito",
              context: "She points at a chart.", nudge: "Say the number surprised you.", rephrase: "O resultado me surpreendeu muito.", example: "Esse número me surpreendeu muito"),
            b("pt-skill-qa-q3", "Qual é a sua opinião sobre o tema?", "What's your opinion on the topic?", ["acredito"], "Acredito que a cultura muda com o tempo",
              context: "She puts her pen down and listens.", nudge: "Start with Acredito que.", rephrase: "Eu acredito que a cultura muda com o tempo.", example: "Acredito que a cultura muda com o tempo")
          ]),

        t("pt-skill-talk", "A one-minute talk", "🎤",
          "Júlia asks you to present on a topic you researched",
          "Hoje quero falar sobre um tema importante. Na minha opinião, a comida une as famílias. Para terminar, deixo um conselho. Agradeço a atenção de todos.",
          [
            p("pt-skill-talk-open", "Today I want to talk about an important topic", "Hoje quero falar sobre um tema importante", ["hoje", "quero", "falar", "tema"],
              tip: "Falar sobre is to talk about. Tema is a masculine noun, so um tema importante.", cue: "Como você abre a sua apresentação?", cueEnglish: "How do you open your presentation?",
              nudge: "Open with Hoje quero falar sobre.", example: "Hoje quero falar sobre a cultura brasileira"),
            p("pt-skill-talk-opinion", "In my opinion, food brings families together", "Na minha opinião, a comida une as famílias", ["opiniao", "comida", "une", "familias"],
              tip: "Na minha opinião is in my opinion. Unir is to bring together; une is it unites.", cue: "Qual é o seu argumento principal?", cueEnglish: "What's your main argument?",
              nudge: "Start with Na minha opinião.", example: "Na minha opinião, a música une as pessoas"),
            p("pt-skill-talk-advice", "To finish, I leave one piece of advice", "Para terminar, deixo um conselho", ["terminar", "deixo", "conselho"],
              tip: "Para terminar signals the end. Deixar um conselho is to leave a piece of advice.", cue: "Como você encerra a apresentação?", cueEnglish: "How do you close your presentation?",
              nudge: "Say Para terminar, then what you leave.", example: "Para terminar, deixo uma pergunta"),
            p("pt-skill-talk-thanks", "I thank everyone for their attention", "Agradeço a atenção de todos", ["agradeco", "atencao", "todos"],
              tip: "Agradecer is to thank: agradeço a atenção, or agradeço a todos pela atenção. Agradeço is the same for every speaker. De todos is of everyone.", cue: "Como você agradece ao público no final?", cueEnglish: "How do you thank the audience at the end?",
              nudge: "Say Agradeço a atenção de todos.", example: "Agradeço a todos pela presença")
          ],
          [
            b("pt-skill-talk-q1", "Como você abre a sua apresentação?", "How do you open your presentation?", ["tema"], "Hoje quero falar sobre um tema importante",
              context: "A small audience settles into chairs.", nudge: "Open with Hoje quero falar sobre.", rephrase: "Hoje eu quero falar sobre um tema importante.", example: "Hoje quero falar sobre um tema importante"),
            b("pt-skill-talk-q2", "Qual é o seu argumento principal?", "What's your main argument?", ["opiniao"], "Na minha opinião, a comida une as famílias",
              context: "Júlia nods for you to continue.", nudge: "Start with Na minha opinião.", rephrase: "Eu acho que a comida une as famílias.", example: "Na minha opinião, a comida une as famílias"),
            b("pt-skill-talk-q3", "Como você agradece ao público no final?", "How do you thank the audience at the end?", ["agradeco"], "Agradeço a atenção de todos",
              context: "The room is quiet as you finish.", nudge: "Say Agradeço a atenção.", rephrase: "Agradeço a todos pela atenção.", example: "Agradeço a atenção de todos")
          ])
    ]

    /// Grammar lessons that sit in the later culture stage. The rest of the grammar lessons are community stage.
    static let lateGrammar: Set<String> = [
        "pt-gram-compare", "pt-gram-cond", "pt-gram-perfect",
        "pt-gram-relative", "pt-gram-subj", "pt-gram-passive"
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
