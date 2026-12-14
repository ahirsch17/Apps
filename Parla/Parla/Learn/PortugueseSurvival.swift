import Foundation

/// The things people actually say in a day out in Brazil: repair phrases, prices, shops, food, directions,
/// describing things, and when something goes wrong.
///
/// Conventions:
/// - Brazilian Portuguese. Você is the normal everyday "you", including with shop and restaurant staff.
///   O senhor / a senhora is for older people and shows respect. Where Portugal differs (ementa, autocarro,
///   telemóvel, tu), the tips say so.
/// - Lines that don't depend on the speaker's gender are preferred. Where gender matters (obrigado, perdido),
///   PortuguesePath's speaker rewrite adjusts it.
/// - What the other person says is written the way a real speaker says it: "Pois não?", "Dá cento e vinte reais",
///   "Pergunta pra minha colega", so the learner meets it here before the street does.
enum PortugueseSurvival {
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
        nudge: String = "",
        confirms: Bool = false
    ) -> PathBeat {
        PathBeat(id: id, ask: ask, askEnglish: askEnglish, accept: accept, coach: coach, nudge: nudge, confirmsBack: confirms)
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
        "pt-sv-repair", "Say it again, please", "🔁", stage: .survive, scene: "scene_cafe",
        situation: "Júlia talks fast. Stop her and get what you need",
        lines: "Não entendi. Mais devagar, por favor. Você pode repetir? Como se diz…?",
        phrases: [
            p("pt-sv-repair-nao-entendi", "I didn't understand", "Não entendi", ["nao", "entendi"],
              tip: "Say it right away, before they move on. Não entendi, I didn't get that, is what people really say. Não entendo works too.",
              cue: "Oi, você quer sentar na varanda ou lá dentro?", cueEnglish: "Hi, do you want to sit on the porch or inside?"),
            p("pt-sv-repair-slow", "Slower, please", "Mais devagar, por favor", ["mais", "devagar"],
              tip: "When speed is the problem, this works better than asking them to repeat.",
              cue: "Você quer um café com leite e um pão na chapa ou prefere alguma coisa doce?", cueEnglish: "Do you want a coffee with milk and a toasted roll, or something sweet?"),
            p("pt-sv-repair-again", "Can you repeat that, please?", "Você pode repetir, por favor?", ["voce", "pode", "repetir"],
              tip: "Você is the normal everyday you in most of Brazil, even with a stranger. Some friends in the south use tu, and in Portugal tu is for friends.",
              cue: "A gente se encontra às cinco na frente do museu, pode ser?", cueEnglish: "We'll meet at five in front of the museum, OK?"),
            p("pt-sv-repair-senhor", "Could you repeat that, please? (to an older person)", "O senhor pode repetir, por favor?", ["senhor", "pode", "repetir"],
              tip: "O senhor is for an older man, a senhora for an older woman. In Brazil it shows respect, not distance.",
              cue: "Boa tarde! Posso ajudar? O senhor procura alguma coisa em especial?", cueEnglish: "Good afternoon! Can I help? Are you looking for anything in particular?"),
            p("pt-sv-repair-mean", "What does this mean?", "O que isso significa?", ["que", "isso", "significa"],
              tip: "Point at the word or sign and say it.",
              cue: "Hoje o prato do dia é rabada.", cueEnglish: "Today's special is oxtail stew."),
            p("pt-sv-repair-dontknow", "I don't know how to say it in Portuguese", "Não sei como dizer isso em português", ["nao", "sei", "como", "dizer", "portugues"],
              tip: "Say this instead of going quiet. People will help you find the word.",
              cue: "O que você está procurando?", cueEnglish: "What are you looking for?"),
            p("pt-sv-repair-howsay", "How do you say this in Portuguese?", "Como se diz isso em português?", ["como", "diz", "isso", "portugues"],
              tip: "Point at the thing. You'll get the word and hear how it sounds.",
              cue: "Você sabe como se chama isso que eu estou segurando?", cueEnglish: "Do you know what this thing I'm holding is called?"),
            p("pt-sv-repair-spell", "How do you spell it?", "Como se escreve?", ["como", "escreve"],
              tip: "Good for names, streets and anything you only heard once.",
              cue: "Meu nome é Thaís.", cueEnglish: "My name is Thaís.", nudge: "Ask how to spell her name."),
            p("pt-sv-repair-moment", "One moment, please", "Um momento, por favor", ["momento"],
              tip: "Buys you a few seconds while you think. Better than silence.",
              cue: "Então, o que você vai pedir?", cueEnglish: "So, what are you going to order?"),
            p("pt-sv-repair-little", "I speak a little Portuguese", "Falo um pouco de português", ["falo", "pouco", "portugues"],
              tip: "People slow down and use simpler words when they know.",
              cue: "Você fala português?", cueEnglish: "Do you speak Portuguese?")
        ],
        beats: [
            b("pt-sv-repair-q1", "Oi, você quer sentar na varanda ou lá dentro?", "Do you want to sit on the porch or inside?",
              ["nao+entendi", "mais+devagar"], "Não entendi, or Mais devagar, por favor"),
            b("pt-sv-repair-q2", "A gente se encontra às cinco na frente do museu, pode ser?", "We'll meet at five in front of the museum, OK?",
              ["voce+repetir", "mais+devagar"], "Você pode repetir, por favor?, or Mais devagar, por favor"),
            b("pt-sv-repair-q3", "Boa tarde! Posso ajudar? O senhor procura alguma coisa em especial?", "Good afternoon! Can I help? Are you looking for anything in particular?",
              ["senhor+repetir", "mais+devagar", "nao+entendi"], "O senhor pode repetir, por favor?, or Mais devagar, por favor",
              nudge: "An older shopkeeper is talking too fast. Be respectful."),
            b("pt-sv-repair-q4", "O que você está procurando?", "What are you looking for?",
              ["dizer", "como+diz+isso"], "Não sei como dizer isso em português, or Como se diz isso em português?"),
            b("pt-sv-repair-q5", "Meu nome é Thaís.", "My name is Thaís.",
              ["como+escreve"], "Como se escreve?", nudge: "Ask how to spell her name."),
            b("pt-sv-repair-q6", "Então, o que você vai pedir?", "So, what are you going to order?",
              ["momento"], "Um momento, por favor"),
            b("pt-sv-repair-q7", "Você fala português?", "Do you speak Portuguese?",
              ["falo+pouco"], "Falo um pouco de português")
        ]
    )

    // MARK: - 2a. Prices (pattern: say any amount back — not one memorized price)

    static let prices = t(
        "pt-sv-prices", "Prices at the stall", "💶", stage: .survive, scene: "scene_stall",
        situation: "Learn how Brazilian prices are built. Cards show the pattern; the scene uses different amounts",
        lines: "Quanto custa? Trinta e dois reais? É muito caro. Tem algo mais barato?",
        phrases: [
            p("pt-sv-price-custa", "How much is it?", "Quanto custa?", ["quanto", "custa"],
              tip: "One thing: custa. Several: custam. At a till people also say Quanto é? or Quanto fica?",
              cue: "O pão é do dia, saiu agora do forno!", cueEnglish: "The bread is today's, it just came out of the oven!"),
            p("pt-sv-price-custam", "How much are they?", "Quanto custam?", ["quanto", "custam"],
              tip: "Custam for plural. In shops people also say Quanto são?",
              cue: "Essas maçãs estão ótimas.", cueEnglish: "Those apples are great."),
            p("pt-sv-price-pattern", "Thirty-two reais? (pattern)", "Trinta e dois reais?", ["trinta", "dois", "reais"],
              tip: "From 31–99: tens + e + ones. Quarenta e cinco, sessenta e oito — same shape. Brazil's money is the real, plural reais. Say the price back to check.",
              cue: "Custa trinta e dois reais.", cueEnglish: "It costs thirty-two reais.",
              gloss: "Trinta = 30 · e = and · dois = 2 · reais = reais"),
            p("pt-sv-price-cem", "A hundred reais? (pattern)", "Cem reais?", ["cem", "reais"],
              tip: "Cem is exactly 100. From 101–199 use cento: cento e vinte, cento e cinquenta.",
              cue: "Dá cem reais.", cueEnglish: "That comes to a hundred reais.",
              gloss: "Cem = 100 · reais = reais"),
            p("pt-sv-price-cento", "A hundred twenty reais? (pattern)", "Cento e vinte reais?", ["cento", "vinte", "reais"],
              tip: "Cento e + the rest. Same idea for cento e trinta, cento e quarenta…",
              cue: "Custa cento e vinte reais.", cueEnglish: "It costs a hundred twenty reais.",
              gloss: "Cento = 100 · e = and · vinte = 20 · reais = reais"),
            p("pt-sv-price-duzentos", "Two hundred reais? (pattern)", "Duzentos reais?", ["duzentos", "reais"],
              tip: "Duzentos, trezentos, quatrocentos… Before a feminine noun: duzentas camisas. Join bigger amounts with e: duzentos e cinquenta.",
              cue: "Custa duzentos reais.", cueEnglish: "It costs two hundred reais.",
              gloss: "Duzentos = 200 · reais = reais"),
            p("pt-sv-price-caro", "It's very expensive", "É muito caro", ["muito", "caro"],
              tip: "Caro / cara matches the thing. Opposite: barato / barata.",
              cue: "Custa trezentos reais.", cueEnglish: "It costs three hundred reais.",
              gloss: "É = it is · muito = very · caro = expensive"),
            p("pt-sv-price-barato", "Do you have anything cheaper?", "Tem algo mais barato?", ["tem", "algo", "mais", "barato"],
              tip: "Tem alguma coisa mais barata? is just as common. Tem is everyday “do you have.”",
              cue: "É de excelente qualidade.", cueEnglish: "It's excellent quality.",
              gloss: "Tem = do you have · algo = something · mais barato = cheaper")
        ],
        beats: [
            b("pt-sv-price-q1", "Olha, o pão está fresquinho.", "Look, the bread is fresh.",
              ["quanto+custa"], "Quanto custa?", nudge: "Ask the price."),
            b("pt-sv-price-q2", "Custa quarenta e cinco reais.", "It costs forty-five reais.",
              ["quarenta+cinco"], "Quarenta e cinco reais?",
              nudge: "Same pattern as trinta e dois — say this price back.", confirms: true),
            b("pt-sv-price-q3", "Dá cento e cinquenta reais.", "That comes to a hundred fifty reais.",
              ["cento+cinquenta"], "Cento e cinquenta reais?",
              nudge: "Cento e + the rest — say it back.", confirms: true),
            b("pt-sv-price-q4", "Custa trezentos reais.", "It costs three hundred reais.",
              ["trezentos", "muito+caro"], "Trezentos reais?, or É muito caro", confirms: true),
            b("pt-sv-price-q5", "É de excelente qualidade.", "It's excellent quality.",
              ["tem+barato"], "Tem algo mais barato?", nudge: "Ask if they have something cheaper.")
        ]
    )

    // MARK: - 2b. Clock (pattern: any hour — not one memorized time)

    static let clock = t(
        "pt-sv-clock", "Telling the time", "🕐", stage: .survive, scene: "scene_plaza",
        situation: "Learn the clock patterns, then use them when someone asks what time it is or when you finish",
        lines: "Que horas são? São cinco e meia. A que horas você sai? Eu saio às seis.",
        phrases: [
            p("pt-sv-clock-ask", "What time is it?", "Que horas são?", ["que", "horas", "sao"],
              tip: "In Brazil horas stays plural even for one o'clock: que horas são?",
              cueEnglish: "Ask what time it is.", nudge: "Ask what time it is.",
              gloss: "Que = what · horas = hours · são = are"),
            p("pt-sv-clock-hour", "It's two o'clock (pattern)", "São duas", ["sao", "duas"],
              tip: "São + hour for 2–12. One o'clock is É uma hora — only one uses é/uma.",
              cue: "Que horas são?", cueEnglish: "What time is it?",
              gloss: "São = it is · duas = 2"),
            p("pt-sv-clock-meia", "It's half past three (pattern)", "São três e meia", ["sao", "tres", "meia"],
              tip: "E meia = half past — any hour. Half past five is São cinco e meia. Don't lock onto three.",
              cue: "Que horas são?", cueEnglish: "What time is it?",
              gloss: "São = it is · três = 3 · e = and · meia = half"),
            p("pt-sv-clock-quinze", "It's quarter past four (pattern)", "São quatro e quinze", ["sao", "quatro", "quinze"],
              tip: "E quinze = quarter past. Quarter to is para: São cinco para as cinco (or faltam quinze para as cinco).",
              cue: "Que horas são?", cueEnglish: "What time is it?",
              gloss: "São = it is · quatro = 4 · e = and · quinze = 15"),
            p("pt-sv-clock-at", "At seven (pattern)", "Às sete", ["sete"],
              tip: "Às + hour answers A que horas…? One o'clock: à uma.",
              cue: "A que horas a gente se encontra?", cueEnglish: "What time shall we meet?",
              gloss: "Às = at · sete = 7"),
            p("pt-sv-clock-saio", "I get off at five (pattern)", "Eu saio às cinco", ["saio", "cinco"],
              tip: "Saio às… = I leave / get off work at… Swap the hour: saio às seis, às oito…",
              cue: "A que horas você sai do trabalho?", cueEnglish: "What time do you get off work?",
              gloss: "Eu = I · saio = leave · às = at · cinco = 5")
        ],
        beats: [
            b("pt-sv-clock-q1", "Nossa, estamos atrasados.", "Wow, we're running late.",
              ["que+horas"], "Que horas são?", nudge: "Ask what time it is."),
            b("pt-sv-clock-q2", "Que horas são?", "What time is it?",
              ["cinco+meia", "sao+meia"], "São cinco e meia",
              nudge: "Same pattern as três e meia — half past five."),
            b("pt-sv-clock-q3", "A que horas você sai do trabalho?", "What time do you get off work?",
              ["saio+seis", "as+seis"], "Eu saio às seis",
              nudge: "You get off at six — use Saio às…"),
            b("pt-sv-clock-q4", "Perfeito. A que horas a gente se encontra então?", "Perfect. What time shall we meet then?",
              ["oito"], "Às oito",
              nudge: "Pick eight — Às + hour.")
        ]
    )

    // MARK: - 3. Asking the way

    static let way = t(
        "pt-sv-way", "Asking the way", "📍", stage: .dailyLife, scene: "scene_road",
        situation: "You ask a stranger for directions, then give some yourself",
        lines: "Com licença, você sabe onde fica a estação? É longe daqui? Siga em frente e vire à esquerda.",
        phrases: [
            p("pt-sv-way-ask", "Excuse me, do you know where the station is?", "Com licença, você sabe onde fica a estação?", ["licenca", "sabe", "onde", "estacao"],
              tip: "Com licença plus você sabe: the polite way to stop a stranger. To an older person: o senhor sabe… or a senhora sabe…",
              cueEnglish: "Stop a stranger and ask where the station is.", nudge: "Get their attention, then ask where the station is."),
            p("pt-sv-way-far", "Is it far from here?", "É longe daqui?", ["longe", "daqui"],
              tip: "Daqui is de + aqui, from here. Fica longe? works too.",
              cue: "Sim, fica na Rua das Flores, depois do banco.", cueEnglish: "Yes, it's on Flower Street, after the bank."),
            p("pt-sv-way-confirm", "Straight, then left, right?", "Reto, depois à esquerda, certo?", ["reto", "depois", "esquerda", "certo"],
              tip: "Say the key parts back with certo? to check you got them. Reto and em frente both mean straight. Brazilians also say né?",
              cue: "Siga em frente por duas quadras e depois vire à esquerda.", cueEnglish: "Go straight for two blocks, then turn left."),
            p("pt-sv-way-bank", "Right at the bank?", "À direita no banco?", ["direita", "banco"],
              tip: "Vire is turn, and dobre is also used. A quadra is a block in Brazil. In Portugal it's um quarteirão.",
              cue: "E no banco, vire à direita.", cueEnglish: "And at the bank, turn right."),
            p("pt-sv-way-blocks", "How many blocks is it?", "Quantas quadras são?", ["quantas", "quadras"],
              tip: "Quadra is a city block in Brazil. In Portugal: quantos quarteirões?",
              cue: "Fica aqui pertinho.", cueEnglish: "It's right near here."),
            p("pt-sv-way-lost", "I'm lost", "Estou perdido", ["estou", "perdid"],
              tip: "Perdido for a man, perdida for a woman. Parla adjusts it for you.",
              cue: "Precisa de ajuda?", cueEnglish: "Do you need help?"),
            p("pt-sv-way-thanks", "Thank you very much for the help", "Muito obrigado pela ajuda", ["muito", "obrigad", "ajuda"],
              tip: "Obrigado for a man, obrigada for a woman. Pela is por + a.",
              cue: "Fica em frente ao parque. Tenha um bom dia!", cueEnglish: "It's across from the park. Have a good day!"),
            p("pt-sv-way-give", "Go straight and turn left", "Siga em frente e vire à esquerda", ["siga", "frente", "vire", "esquerda"],
              tip: "Giving directions to a stranger: siga and vire are the polite commands. To a friend: segue and vira.",
              cue: "Com licença, como eu chego à praça?", cueEnglish: "Excuse me, how do I get to the plaza?"),
            p("pt-sv-way-next", "It's next to the bank", "Fica ao lado do banco", ["fica", "lado", "banco"],
              tip: "Ao lado de is next to, em frente a is across from, perto de is near.",
              cue: "E onde fica a farmácia?", cueEnglish: "And where's the pharmacy?"),
            p("pt-sv-way-across", "It's across from the park", "Fica em frente ao parque", ["fica", "frente", "parque"],
              tip: "Ao is a + o. Em frente à praça keeps the a.",
              cue: "E o banco?", cueEnglish: "And the bank?")
        ],
        beats: [
            b("pt-sv-way-q1", "Boa tarde.", "Good afternoon.",
              ["licenca+estacao"], "Com licença, você sabe onde fica a estação?", nudge: "Stop them politely and ask where the station is."),
            b("pt-sv-way-q2", "Sim, fica na Rua das Flores, depois do banco.", "Yes, it's on Flower Street, after the bank.",
              ["longe"], "É longe daqui?"),
            b("pt-sv-way-q3", "Siga em frente por duas quadras e depois vire à esquerda.", "Go straight for two blocks, then turn left.",
              ["reto+esquerda"], "Reto, depois à esquerda, certo?", nudge: "Say the key parts back to check."),
            b("pt-sv-way-q4", "Isso. E no banco, vire à direita.", "Right. And at the bank, turn right.",
              ["direita+banco"], "À direita no banco?", nudge: "Say that part back to check."),
            b("pt-sv-way-q5", "Isso mesmo. Fica em frente ao parque. Tenha um bom dia!", "Exactly. It's across from the park. Have a good day!",
              ["obrigad+ajuda"], "Muito obrigado pela ajuda"),
            b("pt-sv-way-q6", "Com licença, como eu chego à praça?", "Excuse me, how do I get to the plaza?",
              ["siga+vire"], "Siga em frente e vire à esquerda", nudge: "Now you give directions."),
            b("pt-sv-way-q7", "E onde fica a farmácia?", "And where's the pharmacy?",
              ["lado+banco"], "Fica ao lado do banco")
        ]
    )

    // MARK: - 4. At the shop

    static let shop = t(
        "pt-sv-shop", "At the shop", "🛒", stage: .dailyLife, scene: "loc_market",
        situation: "You're shopping. Ask, find, and pay, even when they don't have it",
        lines: "Estou procurando pão. Vocês têm ovos? Os ovos acabaram. Meio quilo, por favor. Vocês aceitam Pix?",
        phrases: [
            p("pt-sv-shop-help", "Excuse me, can you help me?", "Com licença, você pode me ajudar?", ["licenca", "voce", "pode", "ajudar"],
              tip: "Com licença plus você pode: polite for any worker. Staff often answer Pois não?, which means yes, how can I help?",
              cueEnglish: "Get a worker's attention.", nudge: "Say excuse me, then ask for help."),
            p("pt-sv-shop-looking", "I'm just looking, thanks", "Só estou olhando, obrigado", ["so", "estou", "olhando", "obrigad"],
              tip: "The easy way to say no to a worker who offers help.",
              cue: "Boa tarde! Posso ajudar em alguma coisa?", cueEnglish: "Good afternoon! Can I help with anything?"),
            p("pt-sv-shop-bread", "I'm looking for bread", "Estou procurando pão", ["estou", "procurando", "pao"],
              tip: "Estou procurando plus the thing. Swap pão for leite, arroz, ovos.",
              cue: "Claro. O que você está procurando?", cueEnglish: "Of course. What are you looking for?"),
            p("pt-sv-shop-aisle", "Which aisle are the eggs in?", "Em que corredor estão os ovos?", ["corredor", "estao", "ovos"],
              tip: "Corredor is the aisle. Está for one thing, estão for several.",
              cue: "Os laticínios ficam no fundo, à direita.", cueEnglish: "Dairy is at the back, on the right."),
            p("pt-sv-shop-have", "Do you have eggs?", "Vocês têm ovos?", ["voces", "tem", "ovos"],
              tip: "Vocês têm is you all have, natural for a shop. To one person: você tem. Everyday speech just says Tem ovo?",
              cue: "Precisa de mais alguma coisa?", cueEnglish: "Do you need anything else?", nudge: "Ask if they have eggs."),
            p("pt-sv-shop-buywhere", "Do you know where I can buy some?", "Você sabe onde eu posso comprar?", ["sabe", "onde", "posso", "comprar"],
              tip: "When they don't have it, ask for a next step.",
              cue: "Sinto muito, os ovos acabaram.", cueEnglish: "Sorry, we've run out of eggs."),
            p("pt-sv-shop-halfkilo", "Half a kilo, please", "Meio quilo, por favor", ["meio", "quilo"],
              tip: "Um quilo, meio quilo, duzentos e cinquenta gramas. At a counter: Me vê… also works.",
              cue: "Quanto você quer?", cueEnglish: "How much do you want?"),
            p("pt-sv-shop-take", "I'll take this one", "Vou levar esse", ["vou", "levar", "esse"],
              tip: "Vou levar is how you decide out loud. Esse is this one in everyday speech, essa for a feminine thing. Este is the textbook form.",
              cue: "Temos este e este outro. Qual você vai levar?", cueEnglish: "We have this one and this other one. Which will you take?"),
            p("pt-sv-shop-thatsall", "That's all, thanks", "É só isso, obrigado", ["so", "isso", "obrigad"],
              tip: "The answer to Mais alguma coisa?",
              cue: "Mais alguma coisa?", cueEnglish: "Anything else?"),
            p("pt-sv-shop-card", "Do you accept cards?", "Vocês aceitam cartão?", ["aceitam", "cartao"],
              tip: "Small shops and markets sometimes don't. It's good to ask before they ring you up.",
              cue: "Dá cento e vinte reais.", cueEnglish: "That comes to a hundred twenty reais."),
            p("pt-sv-shop-pix", "Do you accept Pix?", "Vocês aceitam Pix?", ["aceitam", "pix"],
              tip: "Pix is Brazil's instant bank transfer, and almost everywhere takes it, even market stalls and street vendors.",
              cue: "Vai pagar no dinheiro, no cartão ou no Pix?", cueEnglish: "Are you paying cash, card or Pix?")
        ],
        beats: [
            b("pt-sv-shop-q1", "Boa tarde! Posso ajudar em alguma coisa?", "Good afternoon! Can I help with anything?",
              ["so+olhando", "procurando+pao"], "Estou procurando pão, or Só estou olhando, obrigado"),
            b("pt-sv-shop-q2", "Os laticínios ficam no fundo, à direita.", "Dairy is at the back, on the right.",
              ["corredor"], "Em que corredor estão os ovos?", nudge: "Ask which aisle the eggs are in."),
            b("pt-sv-shop-q3", "Precisa de mais alguma coisa?", "Do you need anything else?",
              ["tem+ovos"], "Vocês têm ovos?", nudge: "Ask if they have eggs."),
            b("pt-sv-shop-q4", "Sinto muito, os ovos acabaram.", "Sorry, we've run out of eggs.",
              ["sabe+onde"], "Você sabe onde eu posso comprar?", nudge: "Ask if they know where you can buy some."),
            b("pt-sv-shop-q5", "Temos este e este outro. Qual você vai levar?", "We have this one and this other one. Which will you take?",
              ["levar+esse"], "Vou levar esse"),
            b("pt-sv-shop-q6", "Quanto você quer?", "How much do you want?",
              ["meio+quilo"], "Meio quilo, por favor"),
            b("pt-sv-shop-q7", "Mais alguma coisa?", "Anything else?",
              ["so+isso"], "É só isso, obrigado"),
            b("pt-sv-shop-q8", "Dá cento e vinte reais.", "That comes to a hundred twenty reais.",
              ["aceitam+cartao", "aceitam+pix"], "Vocês aceitam cartão?, or Vocês aceitam Pix?", nudge: "Ask how you can pay.")
        ]
    )

    // MARK: - 5. Eating out

    static let eat = t(
        "pt-sv-eat", "Ordering food", "🍽️", stage: .dailyLife, scene: "scene_terrace",
        situation: "You sit down to eat. Order, ask what's in it, and pay",
        lines: "Uma mesa para dois, por favor. O que você recomenda? Tenho alergia a frutos do mar. A conta, por favor.",
        phrases: [
            p("pt-sv-eat-table", "A table for two, please", "Uma mesa para dois, por favor", ["mesa", "para", "dois"],
              tip: "Change dois to três, quatro and so on for a bigger group.",
              cue: "Boa noite! Quantas pessoas?", cueEnglish: "Good evening! How many people?"),
            p("pt-sv-eat-menu", "Could you bring me the menu, please?", "Você pode me trazer o cardápio, por favor?", ["voce", "pode", "trazer", "cardapio"],
              tip: "Cardápio in Brazil. In Portugal it's a ementa, or the menu.",
              cueEnglish: "Ask the server for the menu.", nudge: "Politely ask them to bring the menu."),
            p("pt-sv-eat-recommend", "What do you recommend?", "O que você recomenda?", ["que", "voce", "recomenda"],
              tip: "To an older waiter you could say O que o senhor recomenda?",
              cue: "Já sabe o que vai pedir?", cueEnglish: "Do you know what you'll order?"),
            p("pt-sv-eat-order", "I'd like the chicken, please", "Eu queria o frango, por favor", ["queria", "frango"],
              tip: "Eu queria is a soft, polite I'd like. Vou querer o frango is the very common everyday form. Quero is direct but fine.",
              cue: "O frango é o favorito da casa.", cueEnglish: "The chicken is the house favorite."),
            p("pt-sv-eat-inside", "What's in this dish?", "O que tem neste prato?", ["que", "tem", "prato"],
              tip: "Tem is there is in everyday speech. Neste is em + este: in this.",
              cue: "O prato do dia leva camarão.", cueEnglish: "Today's dish has shrimp in it."),
            p("pt-sv-eat-allergy", "I'm allergic to shellfish", "Tenho alergia a frutos do mar", ["tenho", "alergia", "frutos", "mar"],
              tip: "Same words for a man or a woman. Frutos do mar is seafood. Peanuts are amendoim.",
              cue: "Alguma alergia?", cueEnglish: "Any allergies?"),
            p("pt-sv-eat-drink", "To drink, water please", "Para beber, água, por favor", ["beber", "agua"],
              tip: "Água sem gás is still water, com gás is sparkling.",
              cue: "E para beber?", cueEnglish: "And to drink?"),
            p("pt-sv-eat-here", "To eat here", "Para comer aqui", ["para", "comer", "aqui"],
              tip: "The answer to: here or to go? Lanchonetes and cafés often ask it.",
              cue: "É para comer aqui ou para levar?", cueEnglish: "Is it to eat here or to go?"),
            p("pt-sv-eat-togo", "To go", "Para levar", ["para", "levar"],
              tip: "Always the same two words. Add por favor to be polite.",
              cue: "É para comer aqui ou para levar?", cueEnglish: "Is it to eat here or to go?"),
            p("pt-sv-eat-good", "It was delicious", "Estava uma delícia", ["estava", "delicia"],
              tip: "Estava is the past: a meal that's over. Uma delícia is a delight, the everyday compliment for food.",
              cue: "Como estava tudo?", cueEnglish: "How was everything?"),
            p("pt-sv-eat-bill", "The check, please", "A conta, por favor", ["conta"],
              tip: "In Brazil the server often waits for you to ask, so asking is normal.",
              cueEnglish: "You're done. Ask for the bill.", nudge: "Ask for the bill.")
        ],
        beats: [
            b("pt-sv-eat-q1", "Boa noite! Quantas pessoas?", "Good evening! How many people?",
              ["mesa+dois"], "Uma mesa para dois, por favor"),
            b("pt-sv-eat-q2", "Já sabe o que vai pedir?", "Do you know what you'll order?",
              ["recomenda", "queria+frango"], "O que você recomenda?, or Eu queria o frango, por favor"),
            b("pt-sv-eat-q3", "O prato do dia leva camarão. Alguma alergia?", "Today's dish has shrimp in it. Any allergies?",
              ["tenho+alergia", "que+prato"], "Tenho alergia a frutos do mar, or O que tem neste prato?"),
            b("pt-sv-eat-q4", "E para beber?", "And to drink?",
              ["beber+agua"], "Para beber, água, por favor"),
            b("pt-sv-eat-q5", "É para comer aqui ou para levar?", "Is it to eat here or to go?",
              ["comer+aqui", "para+levar"], "Para comer aqui, or Para levar"),
            b("pt-sv-eat-q6", "Como estava tudo?", "How was everything?",
              ["estava+delicia"], "Estava uma delícia"),
            b("pt-sv-eat-q7", "Vai querer sobremesa ou café?", "Would you like dessert or coffee?",
              ["conta"], "A conta, por favor", nudge: "You're done. Ask for the bill.")
        ]
    )

    // MARK: - 6. Describing things

    static let describe = t(
        "pt-sv-describe", "Describing things", "🎨", stage: .dailyLife, scene: "scene_stall",
        situation: "Tell someone what something looks like, what it's for, and where it is",
        lines: "É uma bolsa pequena e vermelha. É de couro. Serve para carregar livros. Parece um celular.",
        phrases: [
            p("pt-sv-desc-bag", "It's a small red bag", "É uma bolsa pequena e vermelha", ["bolsa", "pequena", "vermelha"],
              tip: "The describing word goes after the thing and matches it: uma bolsa vermelha, um boné vermelho.",
              cue: "Como é a sua bolsa?", cueEnglish: "What does your bag look like?"),
            p("pt-sv-desc-round", "It's big and round", "É grande e redondo", ["grande", "redondo"],
              tip: "Shapes: redondo (round), quadrado (square), comprido (long), largo (wide), estreito (narrow).",
              cue: "E como é o relógio?", cueEnglish: "And what does the watch look like?"),
            p("pt-sv-desc-leather", "It's made of leather", "É de couro", ["couro"],
              tip: "É de plus the material: madeira (wood), plástico, metal, tecido (cloth), vidro (glass).",
              cue: "É de quê?", cueEnglish: "What's it made of?"),
            p("pt-sv-desc-use", "It's for carrying books", "Serve para carregar livros", ["serve", "carregar", "livros"],
              tip: "Serve para plus a verb says what something is for.",
              cue: "Serve para quê?", cueEnglish: "What is it for?"),
            p("pt-sv-desc-pockets", "It has two pockets", "Tem dois bolsos", ["tem", "dois", "bolsos"],
              tip: "Tem plus a number: tem três botões, tem um zíper.",
              cue: "Tem alguma coisa especial?", cueEnglish: "Does it have anything special?"),
            p("pt-sv-desc-table", "It's on the table", "Está em cima da mesa", ["esta", "cima", "mesa"],
              tip: "Em cima de is on top of. Embaixo de is under, atrás de is behind, dentro de is inside.",
              cue: "Onde você deixou?", cueEnglish: "Where did you leave it?"),
            p("pt-sv-desc-bigger", "It's bigger than that one", "É maior que aquele", ["maior", "aquele"],
              tip: "Maior is bigger, menor is smaller, and they never change. Melhor and pior work the same way.",
              cue: "É maior que o outro?", cueEnglish: "Is it bigger than the other one?"),
            p("pt-sv-desc-looks", "It looks like a phone", "Parece um celular", ["parece", "celular"],
              tip: "Parece um or uma is for when you don't know the word. Describe what it resembles. Celular is a phone in Brazil, telemóvel in Portugal.",
              cue: "O que exatamente você está procurando?", cueEnglish: "What exactly are you looking for?"),
            p("pt-sv-desc-something", "It's something you use to cook", "É uma coisa que serve para cozinhar", ["coisa", "serve", "cozinhar"],
              tip: "When you can't find the word, describe it: é uma coisa que serve para… Brazilians also say é tipo um… (it's kind of a…).",
              cue: "E o que é?", cueEnglish: "And what is it?"),
            p("pt-sv-desc-black", "The black one, not the white one", "O preto, não o branco", ["preto", "branco"],
              tip: "For a feminine thing: a preta, não a branca.",
              cue: "Qual? O preto ou o branco?", cueEnglish: "Which? The black one or the white one?")
        ],
        beats: [
            b("pt-sv-desc-q1", "Como é a sua bolsa?", "What does your bag look like?",
              ["bolsa"], "É uma bolsa pequena e vermelha"),
            b("pt-sv-desc-q2", "É de quê?", "What's it made of?",
              ["couro"], "É de couro"),
            b("pt-sv-desc-q3", "Serve para quê?", "What is it for?",
              ["serve+livros"], "Serve para carregar livros"),
            b("pt-sv-desc-q4", "Tem alguma coisa especial?", "Does it have anything special?",
              ["dois+bolsos"], "Tem dois bolsos"),
            b("pt-sv-desc-q5", "Onde você deixou?", "Where did you leave it?",
              ["cima+mesa"], "Está em cima da mesa"),
            b("pt-sv-desc-q6", "E como é o relógio?", "And what does the watch look like?",
              ["grande+redondo"], "É grande e redondo"),
            b("pt-sv-desc-q7", "É maior que o outro?", "Is it bigger than the other one?",
              ["maior"], "É maior que aquele"),
            b("pt-sv-desc-q8", "O que exatamente você está procurando?", "What exactly are you looking for?",
              ["coisa+cozinhar", "parece"], "É uma coisa que serve para cozinhar, or Parece um celular"),
            b("pt-sv-desc-q9", "Qual? O preto ou o branco?", "Which? The black one or the white one?",
              ["preto"], "O preto, não o branco")
        ]
    )

    // MARK: - 7. When something goes wrong

    static let trouble = t(
        "pt-sv-trouble", "When something goes wrong", "😬", stage: .dailyLife, scene: "scene_plaza",
        situation: "A wrong order, a lost wallet, a worker who says it's not up to them",
        lines: "Não foi isso que eu pedi. Perdi a minha carteira. Com quem eu posso falar? Queria um reembolso.",
        phrases: [
            p("pt-sv-trouble-wrong", "That's not what I ordered", "Não foi isso que eu pedi", ["nao", "foi", "isso", "pedi"],
              tip: "Pedi is the past: one finished moment, the order you placed.",
              cue: "Aqui está o seu frango com arroz.", cueEnglish: "Here's your chicken with rice."),
            p("pt-sv-trouble-bill", "There's a mistake on the bill", "Tem um erro na conta", ["erro", "conta"],
              tip: "Tem is there is in everyday speech. Erro is a mistake.",
              cue: "Dá trezentos reais no total.", cueEnglish: "That comes to three hundred reais in total."),
            p("pt-sv-trouble-lost", "I lost my wallet", "Perdi a minha carteira", ["perdi", "carteira"],
              tip: "Carteira is a wallet. Perdi is I lost, one finished event.",
              cue: "O que aconteceu?", cueEnglish: "What happened?"),
            p("pt-sv-trouble-left", "I left my phone on the bus", "Deixei o meu celular no ônibus", ["deixei", "celular", "onibus"],
              tip: "Deixei is I left something behind. In Portugal the bus is autocarro and the phone is telemóvel.",
              cue: "E o seu celular?", cueEnglish: "And your phone?"),
            p("pt-sv-trouble-find", "Can you help me look for it?", "Você pode me ajudar a procurar?", ["pode", "ajudar", "procurar"],
              tip: "Procurar is to look for. Você pode is polite enough for any worker.",
              cue: "Não estou vendo aqui.", cueEnglish: "I don't see it here."),
            p("pt-sv-trouble-who", "Who can I talk to?", "Com quem eu posso falar?", ["com", "quem", "posso", "falar"],
              tip: "The question for when they say it's not their job. Real workers will often say they don't know. Pergunta is the everyday command: pergunta pra ela.",
              cue: "Eu não sei. Pergunta pra minha colega.", cueEnglish: "I don't know. Ask my coworker."),
            p("pt-sv-trouble-manager", "Can I talk to the manager?", "Posso falar com o gerente?", ["posso", "falar", "gerente"],
              tip: "O gerente or a gerente is the manager. O responsável is the person in charge.",
              cue: "Isso não depende de mim.", cueEnglish: "That's not up to me."),
            p("pt-sv-trouble-refund", "I'd like a refund", "Queria um reembolso", ["queria", "reembolso"],
              tip: "Reembolso is a refund. To return something: Queria devolver isto.",
              cue: "Em que posso ajudar?", cueEnglish: "How can I help?"),
            p("pt-sv-trouble-broken", "It doesn't work", "Não funciona", ["nao", "funciona"],
              tip: "Says what's wrong in two words. Add the thing: não funciona o celular.",
              cue: "Qual é o problema?", cueEnglish: "What's the problem?"),
            p("pt-sv-trouble-help", "I need help, please", "Preciso de ajuda, por favor", ["preciso", "ajuda"],
              tip: "For a real emergency say it louder and clearer, and use the word ajuda.",
              cue: "O que foi?", cueEnglish: "What's going on?")
        ],
        beats: [
            b("pt-sv-trouble-q1", "Aqui está o seu frango com arroz.", "Here's your chicken with rice.",
              ["nao+pedi"], "Não foi isso que eu pedi", nudge: "You ordered fish. Say it isn't what you ordered."),
            b("pt-sv-trouble-q2", "Dá trezentos reais no total.", "That comes to three hundred reais in total.",
              ["erro+conta"], "Tem um erro na conta", nudge: "Tell them there's a mistake on the bill."),
            b("pt-sv-trouble-q3", "O que aconteceu?", "What happened?",
              ["perdi+carteira"], "Perdi a minha carteira"),
            b("pt-sv-trouble-q4", "E o seu celular?", "And your phone?",
              ["deixei+celular"], "Deixei o meu celular no ônibus"),
            b("pt-sv-trouble-q5", "Eu não sei. Pergunta pra minha colega.", "I don't know. Ask my coworker.",
              ["com+quem"], "Com quem eu posso falar?"),
            b("pt-sv-trouble-q6", "Isso não depende de mim.", "That's not up to me.",
              ["falar+gerente"], "Posso falar com o gerente?"),
            b("pt-sv-trouble-q7", "Em que posso ajudar?", "How can I help?",
              ["queria+reembolso", "nao+funciona"], "Queria um reembolso, or Não funciona"),
            b("pt-sv-trouble-q8", "Não estou vendo aqui.", "I don't see it here.",
              ["ajudar+procurar"], "Você pode me ajudar a procurar?")
        ]
    )
}
