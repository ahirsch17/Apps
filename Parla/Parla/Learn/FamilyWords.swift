import Foundation

/// Each language's wording for the family lessons, as a small table.
///
///     key  | line | words to hear | piece = meaning · … | tip
///     ?key | question | same question in other words | …
///
/// "Words to hear" joins needed words with "+" and separates other good answers with "/".
/// A question can carry its own English after " = " when it doesn't mean quite the same as the shared one.
enum FamilyWords {
    struct Line {
        let line: String
        let accept: [String]
        let gloss: String
        let tip: String
        /// The words of the line itself. The other groups in `accept` are different answers.
        var hear: [String] { (accept.first ?? "").split(separator: "+").map(String.init) }
    }

    struct Wording {
        let text: String
        let english: String?
    }

    struct Pack {
        var lines: [String: Line] = [:]
        var asks: [String: [Wording]] = [:]
    }

    private static var cache: [Language: Pack] = [:]

    static func pack(_ language: Language) -> Pack {
        if let hit = cache[language] { return hit }
        let parsed = parse(table(language))
        cache[language] = parsed
        return parsed
    }

    private static func parse(_ text: String) -> Pack {
        var pack = Pack()
        for row in text.split(separator: "\n") {
            let cells = row.split(separator: "|", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
            guard cells.count >= 2, let key = cells.first, !key.isEmpty else { continue }
            if key.hasPrefix("?") {
                pack.asks[String(key.dropFirst())] = cells.dropFirst().filter { !$0.isEmpty }.map { cell in
                    let halves = cell.components(separatedBy: " = ")
                    return Wording(text: halves[0], english: halves.count > 1 ? halves[1] : nil)
                }
            } else if cells.count >= 3 {
                pack.lines[key] = Line(
                    line: cells[1],
                    accept: cells[2].split(separator: "/").map { $0.trimmingCharacters(in: .whitespaces) },
                    gloss: cells.count > 3 ? cells[3] : "",
                    tip: cells.count > 4 ? cells[4] : ""
                )
            }
        }
        return pack
    }

    private static func table(_ language: Language) -> String {
        switch language {
        case .spanish: return spanish
        case .portuguese: return portuguese
        case .italian: return italian
        case .german: return german
        case .tagalog: return tagalog
        case .korean: return korean
        case .hindi: return hindi
        case .mandarin: return mandarin
        case .russian: return russian
        }
    }

    // MARK: - Spanish

    private static let spanish = """
    meet | Mucho gusto en conocerlos | gusto+conocerlos/mucho+gusto | mucho gusto = a pleasure · conocerlos = to meet you all
    thanks | Gracias por invitarme | gracias+invitarme/muchas+gracias | gracias por = thanks for · invitarme = inviting me
    gift | Esto es para ustedes | esto+ustedes/para+ustedes | esto = this · para ustedes = for you all
    home | Su casa es muy linda | casa+linda/casa+bonita | su casa = your home · linda = lovely | Su is the respectful "your". Use it with parents and grandparents.
    together | Sí, somos amigos | somos+amigos/amigos/somos+amigas | somos = we are · amigos = friends
    name | ¿Y tú, cómo te llamas? | como+llamas | cómo = what, how · te llamas = you are called | Tú is fine with cousins your age. Use usted with elders.
    call | ¿Cómo le digo? | como+digo/como+llamo/como+llamarla | cómo = how · le digo = I say to you | Le is respectful. She may answer "Dime abuela" (call me Grandma).
    sibs | Tengo un hermano y una hermana | tengo+hermano/tengo+hermana | tengo = I have · hermano = brother · hermana = sister | None? No tengo hermanos.
    met | Nos conocimos por amigos | conocimos+amigos/conocimos | nos conocimos = we met · por amigos = through friends
    years | Desde hace dos años | hace+anos/dos+anos/desde+hace | desde hace = for · dos años = two years | Change dos to your own number.
    happy | Nos llevamos muy bien | llevamos+bien/muy+bien | nos llevamos = we get along · muy bien = very well
    learning | Estoy aprendiendo para hablar con ustedes | aprendiendo+hablar/estoy+aprendiendo | estoy aprendiendo = I'm learning · para hablar = to talk · con ustedes = with you all
    good | Está delicioso | delicioso/me+gusta/me+encanta/rico/riquisimo/muy+bueno | está = it is · delicioso = delicious
    more | Un poco más, por favor | poco+mas/si+favor/si+gracias | un poco = a little · más = more
    full | No puedo más, gracias | no+puedo+mas/no+gracias/estoy+lleno/estoy+llena | no puedo más = I can't manage more | They will offer again. Smile and say it again.
    cheers | ¡Salud! | salud | salud = health
    nomeat | No como carne | no+como+carne/soy+vegetariano/soy+vegetariana | no como = I don't eat · carne = meat
    help | ¿Puedo ayudar? | puedo+ayudar/ayudo/ayudar | puedo = can I · ayudar = help
    where | ¿Dónde pongo esto? | donde+pongo | dónde = where · pongo = do I put · esto = this
    dishes | Yo lavo los platos | lavo+platos | lavo = I wash · los platos = the dishes
    bath | ¿Dónde está el baño? | donde+bano | dónde está = where is · el baño = the bathroom
    lost | Perdón, no entendí | no+entendi/no+entiendo | perdón = sorry · no entendí = I didn't understand
    again | ¿Me lo repite, por favor? | repite/repetir/otra+vez/de+nuevo | me lo repite = can you repeat it for me
    slow | Más despacio, por favor | despacio/lento | más = more · despacio = slowly
    still | Todavía estoy aprendiendo | todavia+aprendiendo/estoy+aprendiendo/un+poco | todavía = still · aprendiendo = learning
    mean | ¿Qué significa eso? | significa/quiere+decir | qué = what · significa = means · eso = that
    bye | Gracias por todo | gracias+todo/muchas+gracias | gracias por = thanks for · todo = everything
    fun | La pasé muy bien | pase+bien/me+diverti/si+mucho | la pasé = I had a time · muy bien = very good | In Spain it's lo pasé muy bien.
    soon | Nos vemos pronto | vemos+pronto/hasta+pronto | nos vemos = we'll see each other · pronto = soon
    night | Buenas noches | buenas+noches | buenas = good · noches = nights
    ?in | ¡Pasa, pasa! | ¡Adelante! ¡Qué bueno que viniste! | ¡Entra, estás en tu casa!
    ?glad | ¡Por fin te conocemos! | ¡Qué gusto conocerte! = How nice to meet you!
    ?what | ¿Y esto qué es? | ¿Qué trajiste? | ¿Qué es esto?
    ?house | Bueno, aquí vivimos. | Bienvenido a nuestro hogar.
    ?friends | ¿Ustedes son amigos? | ¿Son buenos amigos?
    ?cousin | ¡Hola! Yo soy el primo. | ¡Hola! Yo soy uno de los primos.
    ?granny | Ella es la abuela. | Te presento a la abuela.
    ?sibs | ¿Tienes hermanos? | ¿Cuántos hermanos tienes? = How many siblings do you have? | ¿Y tú, tienes hermanos o hermanas?
    ?how | ¿Cómo se conocieron? | ¿Y ustedes dónde se conocieron? = Where did you two meet?
    ?long | ¿Desde cuándo se conocen? | ¿Hace cuánto tiempo son amigos?
    ?content | ¿Se llevan bien? | ¿Se llevan bien ustedes dos?
    ?speak | ¡Hablas español! | ¡No sabía que hablabas español!
    ?like | ¿Te gusta? | ¿Qué tal está la comida? | ¿Cómo quedó?
    ?want | ¿Quieres más? | ¿Te sirvo otro poquito? | ¿Te pongo más?
    ?eat | ¡Come, come, que hay mucho! | ¡Pero si no has comido nada!
    ?toast | ¡Salud! | ¡Un brindis por la familia!
    ?meat | ¿Quieres carne? | ¿Te sirvo carne? | Prueba la carne, la hice yo.
    ?busy | ¡Ay, cuánto hay que hacer! | Uy, todavía me falta todo.
    ?plates | Toma, lleva estos platos. | ¿Me ayudas con estos platos?
    ?pile | ¡Mira cuántos platos sucios! | Uy, qué cantidad de platos.
    ?need | ¿Necesitas algo? | ¿Te hace falta algo? | ¿Buscas algo?
    ?fast | Bueno, resulta que ayer fuimos al mercado y no vas a creer a quién nos encontramos.
    ?mumble | Pásame eso que está ahí, al lado de lo otro.
    ?toofast | ¿Hablo muy rápido? | ¿Voy demasiado rápido?
    ?praise | ¡Hablas muy bien! | ¡Qué bien hablas!
    ?idiom | ¡Estás en las nubes! = You're up in the clouds! | ¡Eres pan comido! = You're a piece of cake!
    ?nice | Qué bueno que viniste. | Nos encantó tenerte aquí.
    ?goodtime | ¿La pasaste bien? | ¿Te divertiste?
    ?comeback | ¡Vuelve pronto! | ¡Esta es tu casa, vuelve cuando quieras!
    ?night | ¡Buenas noches! | ¡Que descanses!
    """

    // MARK: - Portuguese (Brazil)

    private static let portuguese = """
    meet | Prazer em conhecer vocês | prazer+conhecer/muito+prazer | prazer = pleasure · conhecer = to meet · vocês = you all
    thanks | Obrigado por me convidar | obrigad+convidar/muito+obrigad | obrigado = thank you · por me convidar = for inviting me
    gift | Isto é para vocês | isto+voces/isso+voces/para+voces/pra+voces | isto é = this is · para vocês = for you all
    home | Que casa linda | casa+linda/casa+bonita | que = what a · casa = home · linda = lovely
    together | Sim, somos amigos | somos+amigos/amigos/somos+amigas | sim = yes · somos = we are · amigos = friends
    name | E você, como se chama? | como+chama/qual+nome | como = how · se chama = are you called
    call | Como posso chamar a senhora? | como+chamar/como+chamo | como posso = how can I · chamar = call · a senhora = you, ma'am | A senhora is respectful for a woman, o senhor for a man.
    sibs | Tenho um irmão e uma irmã | tenho+irmao/tenho+irma | tenho = I have · irmão = brother · irmã = sister | None? Não tenho irmãos.
    met | A gente se conheceu por amigos | conheceu+amigos/conhecemos+amigos/se+conheceu | a gente se conheceu = we met · por amigos = through friends
    years | Faz dois anos | faz+anos/dois+anos/ha+anos | faz = it's been · dois anos = two years | Change dois to your own number.
    happy | A gente se dá muito bem | da+bem/muito+bem/damos+bem | a gente se dá = we get along · muito bem = very well
    learning | Estou aprendendo para falar com vocês | aprendendo+falar/estou+aprendendo | estou aprendendo = I'm learning · para falar = to talk · com vocês = with you all
    good | Está uma delícia | delicia/delicioso/muito+bom/gostei/adorei/gostoso | está = it is · uma delícia = a delight
    more | Só mais um pouco, por favor | mais+pouco/sim+favor/quero+sim | só = just · mais um pouco = a little more
    full | Já comi muito, obrigado | comi+muito/comi+bastante/nao+obrigad/estou+cheio/estou+cheia | já comi = I've eaten · muito = a lot | They will offer again. Smile and say it again.
    cheers | Saúde! | saude | saúde = health
    nomeat | Eu não como carne | nao+como+carne/sou+vegetariano/sou+vegetariana | não como = I don't eat · carne = meat
    help | Posso ajudar? | posso+ajudar/ajudar/ajudo | posso = can I · ajudar = help
    where | Onde eu coloco isto? | onde+coloco/onde+ponho | onde = where · eu coloco = do I put · isto = this
    dishes | Eu lavo a louça | lavo+louca/lavo+pratos | eu lavo = I wash · a louça = the dishes
    bath | Onde fica o banheiro? | onde+banheiro | onde fica = where is · o banheiro = the bathroom
    lost | Desculpa, não entendi | nao+entendi | desculpa = sorry · não entendi = I didn't understand
    again | Pode repetir, por favor? | repetir/repete/de+novo/outra+vez | pode = can you · repetir = repeat
    slow | Mais devagar, por favor | devagar | mais = more · devagar = slowly
    still | Ainda estou aprendendo | ainda+aprendendo/estou+aprendendo/um+pouco | ainda = still · aprendendo = learning
    mean | O que isso quer dizer? | quer+dizer/significa | o que = what · isso = that · quer dizer = means
    bye | Obrigado por tudo | obrigad+tudo/muito+obrigad | obrigado por = thanks for · tudo = everything
    fun | Eu me diverti muito | diverti+muito/me+diverti/adorei/foi+otimo | me diverti = I had fun · muito = a lot
    soon | A gente se vê em breve | ve+breve/ate+breve/ate+logo | a gente se vê = we'll see each other · em breve = soon
    night | Boa noite | boa+noite | boa = good · noite = night
    ?in | Entra, entra! | Pode entrar, fica à vontade! | Que bom que você veio! Entra!
    ?glad | Até que enfim a gente te conhece! | Que bom te conhecer! = How nice to meet you!
    ?what | O que é isso? | O que você trouxe?
    ?house | A nossa casa é esta. | Bom, é aqui que a gente mora.
    ?friends | Vocês são amigos? | Vocês são bons amigos?
    ?cousin | Oi! Eu sou o primo. | Oi! Eu sou um dos primos.
    ?granny | Esta é a vovó. | Deixa eu te apresentar a vovó.
    ?sibs | Você tem irmãos? | Quantos irmãos você tem? = How many siblings do you have?
    ?how | Como vocês se conheceram? | Onde foi que vocês se conheceram? = Where did you two meet?
    ?long | Há quanto tempo vocês se conhecem? | Faz tempo que vocês são amigos?
    ?content | Vocês se dão bem? | Vocês dois se dão bem?
    ?speak | Você fala português! | Eu não sabia que você falava português!
    ?like | Você gostou? | E aí, o que achou da comida? | Está bom?
    ?want | Quer mais? | Posso te servir mais?
    ?eat | Come mais, tem bastante! | Mas você não comeu nada!
    ?toast | Saúde! | Um brinde à família!
    ?meat | Quer carne? | Posso te servir carne? | Experimenta a carne!
    ?busy | Nossa, quanta coisa para fazer! | Ai, ainda falta tudo.
    ?plates | Toma, leva estes pratos. | Pega estes pratos para mim?
    ?pile | Olha quanta louça! | Nossa, que pilha de pratos!
    ?need | Precisa de alguma coisa? | Está procurando alguma coisa?
    ?fast | Então, ontem a gente foi na feira e você não vai acreditar em quem a gente encontrou.
    ?mumble | Me passa aquilo ali, do lado do outro.
    ?toofast | Estou falando muito rápido? | Eu falo rápido demais?
    ?praise | Você fala muito bem! | Nossa, como você fala bem!
    ?idiom | Você está viajando na maionese! = You're travelling in the mayonnaise! | Isso é mamão com açúcar! = That's papaya with sugar!
    ?nice | Foi muito bom ter você aqui. | A gente adorou a sua visita.
    ?goodtime | Você se divertiu? | Gostou da noite?
    ?comeback | Volta logo! | Volta quando quiser, a casa é sua!
    ?night | Boa noite! | Dorme bem!
    """

    // MARK: - Italian

    private static let italian = """
    meet | Piacere di conoscervi | piacere+conoscervi/piacere | piacere = pleasure · conoscervi = to meet you all
    thanks | Grazie per l'invito | grazie+linvito/grazie+invito/grazie+mille/molte+grazie | grazie per = thanks for · l'invito = the invitation
    gift | Questo è per voi | questo+voi/per+voi | questo è = this is · per voi = for you all
    home | Che bella casa | bella+casa/casa+bellissima | che = what a · bella = lovely · casa = home
    together | Sì, siamo amici | siamo+amici/amici/siamo+amiche | sì = yes · siamo = we are · amici = friends
    name | E tu, come ti chiami? | come+chiami | come = how · ti chiami = are you called | Tu is fine with cousins your age. Use Lei with elders.
    call | Come la posso chiamare? | come+chiamare/come+chiamo/come+chiamarla | come = how · la posso chiamare = can I call you | La is respectful. She may say "Chiamami nonna" (call me Grandma).
    sibs | Ho un fratello e una sorella | ho+fratello/ho+sorella/ho+fratelli/ho+sorelle | ho = I have · fratello = brother · sorella = sister | None? Non ho fratelli.
    met | Ci siamo conosciuti tramite amici | conosciuti+amici/siamo+conosciuti/siamo+conosciute | ci siamo conosciuti = we met · tramite amici = through friends
    years | Da due anni | due+anni/da+anni | da = for · due anni = two years | Change due to your own number.
    happy | Andiamo molto d'accordo | andiamo+accordo/molto+accordo/accordo | andiamo d'accordo = we get along · molto = very well
    learning | Sto imparando per parlare con voi | imparando+parlare/sto+imparando | sto imparando = I'm learning · per parlare = to talk · con voi = with you all
    good | È buonissimo | buonissimo/mi+piace/molto+buono/squisito/delizioso | è = it is · buonissimo = really good
    more | Ancora un po', per favore | ancora+po/ancora/si+grazie/si+favore | ancora = more · un po' = a little
    full | Basta così, grazie | basta/no+grazie/sono+pieno/sono+piena | basta così = that's enough | They will offer again. Smile and say it again.
    cheers | Salute! | salute/cin+cin | salute = health | You'll also hear cin cin. Look them in the eye.
    nomeat | Non mangio carne | non+mangio+carne/sono+vegetariano/sono+vegetariana | non mangio = I don't eat · carne = meat
    help | Posso aiutare? | posso+aiutare/aiutare/aiuto | posso = can I · aiutare = help
    where | Dove metto questo? | dove+metto | dove = where · metto = do I put · questo = this
    dishes | Lavo io i piatti | lavo+piatti | lavo io = I'll wash · i piatti = the dishes
    bath | Dov'è il bagno? | bagno | dov'è = where is · il bagno = the bathroom
    lost | Scusi, non ho capito | non+capito/non+capisco | scusi = sorry · non ho capito = I didn't understand | Scusi with elders, scusa with people your age.
    again | Può ripetere, per favore? | ripetere/ripeti/ripete/di+nuovo/unaltra+volta | può = can you · ripetere = repeat
    slow | Più piano, per favore | piano/lentamente | più = more · piano = slowly
    still | Sto ancora imparando | ancora+imparando/sto+imparando/un+po | sto imparando = I'm learning · ancora = still
    mean | Che cosa significa? | significa/vuol+dire | che cosa = what · significa = does it mean
    bye | Grazie di tutto | grazie+tutto/grazie+mille | grazie di = thanks for · tutto = everything
    fun | È stata una bellissima serata | bellissima+serata/bella+serata/mi+sono+divertito/mi+sono+divertita/molto+bene | è stata = it was · bellissima = beautiful · serata = evening
    soon | A presto | presto/ci+vediamo | a = until · presto = soon
    night | Buonanotte | buonanotte/buona+notte | buona = good · notte = night
    ?in | Vieni, vieni! | Entra, fai come a casa tua! | Accomodati!
    ?glad | Finalmente ti conosciamo! | Che bello conoscerti! = How nice to meet you!
    ?what | E questo cos'è? | Che cosa hai portato?
    ?house | Ecco, noi abitiamo qui. | Benvenuti a casa nostra.
    ?friends | Siete amici? | Siete buoni amici?
    ?cousin | Ciao! Io sono il cugino. | Ciao! Sono uno dei cugini.
    ?granny | Lei è la nonna. | Ti presento la nonna.
    ?sibs | Hai fratelli o sorelle? | Quanti fratelli hai? = How many siblings do you have?
    ?how | Come vi siete conosciuti? | Dove vi siete conosciuti? = Where did you two meet?
    ?long | Da quanto tempo vi conoscete? | Da quanto siete amici?
    ?content | Andate d'accordo? | Andate d'accordo voi due?
    ?speak | Ma tu parli italiano! | Non sapevo che parlassi italiano!
    ?like | Ti piace? | Com'è, è buono? | Allora, com'è venuto?
    ?want | Ne vuoi ancora? | Te ne do un altro po'? | Vuoi il bis?
    ?eat | Mangia, mangia! | Ma non hai mangiato niente!
    ?toast | Salute! | Un brindisi alla famiglia!
    ?meat | Vuoi un po' di carne? | Assaggia la carne, l'ho fatta io.
    ?busy | Mamma mia, quante cose da fare! | Uffa, c'è ancora tutto da fare.
    ?plates | Tieni, porta questi piatti. | Mi prendi questi piatti?
    ?pile | Guarda quanti piatti sporchi! | Mamma mia, che montagna di piatti!
    ?need | Ti serve qualcosa? | Hai bisogno di qualcosa? | Cerchi qualcosa?
    ?fast | Allora, ieri siamo andati al mercato e non puoi immaginare chi abbiamo incontrato.
    ?mumble | Passami quel coso lì, accanto all'altro.
    ?toofast | Parlo troppo veloce? | Vado troppo veloce?
    ?praise | Parli molto bene! | Ma come parli bene!
    ?idiom | In bocca al lupo! = Into the wolf's mouth! | Hai le mani in pasta! = You've got your hands in the dough!
    ?nice | È stato bello averti qui. | Siamo stati bene con te.
    ?goodtime | Ti sei divertito? | Ti è piaciuta la serata?
    ?comeback | Torna presto! = Come back soon! | Torna quando vuoi!
    ?night | Buonanotte! | Dormi bene!
    """

    // MARK: - German

    private static let german = """
    meet | Schön, euch kennenzulernen | kennenzulernen/freut+mich/kennen+zu+lernen | schön = nice · euch = you all · kennenzulernen = to get to know
    thanks | Danke für die Einladung | danke+einladung/vielen+dank/danke+schon/dankeschon | danke für = thanks for · die Einladung = the invitation
    gift | Das ist für euch | fur+euch | das ist = this is · für euch = for you all
    home | Ihr habt ein schönes Zuhause | zuhause/schones+haus/schone+wohnung/sehr+schon | ihr habt = you have · schönes = lovely · Zuhause = home
    together | Ja, wir sind Freunde | wir+freunde/freunde/befreundet | ja = yes · wir sind = we are · Freunde = friends
    name | Und wie heißt du? | wie+heisst/dein+name | wie = how · heißt du = are you called | Du is fine with cousins your age.
    call | Wie darf ich Sie nennen? | wie+nennen | wie = how · darf ich = may I · Sie nennen = call you | Start with Sie for elders. If they say "Sag du", switch to du.
    sibs | Ich habe einen Bruder und eine Schwester | habe+bruder/habe+schwester/habe+geschwister | ich habe = I have · Bruder = brother · Schwester = sister | None? Ich habe keine Geschwister.
    met | Wir haben uns über Freunde kennengelernt | freunde+kennengelernt/uber+freunde/kennengelernt | über Freunde = through friends · kennengelernt = met | The verb goes to the end: "met" comes last.
    years | Seit zwei Jahren | seit+jahren/zwei+jahre/zwei+jahren | seit = for, since · zwei Jahren = two years | Change zwei to your own number.
    happy | Wir verstehen uns sehr gut | verstehen+gut/verstehen+uns/sehr+gut | wir verstehen uns = we get along · sehr gut = very well
    learning | Ich lerne, um mit euch zu reden | lerne+reden/lerne+sprechen/ich+lerne | ich lerne = I'm learning · um … zu reden = in order to talk · mit euch = with you all
    good | Das schmeckt sehr gut | schmeckt+gut/schmeckt+lecker/lecker/sehr+gut/kostlich | das schmeckt = it tastes · sehr gut = very good
    more | Noch ein bisschen, bitte | bisschen/ja+bitte/ja+gerne/ja+gern | noch = more · ein bisschen = a little
    full | Ich bin satt, danke | satt/nein+danke | ich bin satt = I'm full | A plain "Danke" can mean no. Say ja, bitte if you want more.
    cheers | Prost! | prost/zum+wohl | prost = cheers | Look everyone in the eye when you clink. It matters.
    nomeat | Ich esse kein Fleisch | kein+fleisch/bin+vegetarier/bin+vegetarierin | ich esse = I eat · kein Fleisch = no meat
    help | Kann ich helfen? | kann+helfen/helfen/helfe | kann ich = can I · helfen = help
    where | Wo kommt das hin? | wo+hin/wohin | wo … hin = where to · kommt das = does this go
    dishes | Ich mache den Abwasch | abwasch/abwaschen/spule/spulen/geschirr | ich mache = I'll do · den Abwasch = the washing-up
    bath | Wo ist die Toilette? | wo+toilette/wo+bad/wo+klo | wo ist = where is · die Toilette = the toilet
    lost | Das habe ich nicht verstanden | nicht+verstanden/verstehe+nicht | das = that · nicht verstanden = not understood
    again | Noch einmal, bitte? | einmal/nochmal/wiederholen | noch einmal = one more time
    slow | Bitte etwas langsamer | langsamer/langsam | etwas = a bit · langsamer = slower
    still | Ich lerne noch | lerne+noch/ich+lerne/ein+bisschen | ich lerne = I'm learning · noch = still
    mean | Was bedeutet das? | bedeutet/was+heisst | was = what · bedeutet = means · das = that
    bye | Danke für alles | danke+alles/vielen+dank | danke für = thanks for · alles = everything
    fun | Es war ein schöner Abend | schoner+abend/war+schon/viel+spass/sehr+schon | es war = it was · schöner Abend = lovely evening
    soon | Bis bald | bis+bald/bald | bis = until · bald = soon
    night | Gute Nacht | gute+nacht | gute = good · Nacht = night
    ?in | Komm rein, komm rein! | Komm doch rein, fühl dich wie zu Hause! | Da bist du ja! Komm rein!
    ?glad | Endlich lernen wir dich kennen! | Schön, dass wir dich endlich treffen!
    ?what | Was ist das denn? | Was hast du da mitgebracht?
    ?house | So, hier wohnen wir. | Willkommen bei uns.
    ?friends | Seid ihr Freunde? | Seid ihr gute Freunde?
    ?cousin | Hallo! Ich bin der Cousin. | Hi! Ich bin einer von den Cousins.
    ?granny | Das ist unsere Oma. | Darf ich vorstellen? Unsere Oma.
    ?sibs | Hast du Geschwister? | Wie viele Geschwister hast du? = How many siblings do you have?
    ?how | Wie habt ihr euch kennengelernt? | Wo habt ihr euch denn getroffen? = Where did you two meet?
    ?long | Wie lange kennt ihr euch schon? | Seit wann seid ihr befreundet?
    ?content | Versteht ihr euch gut? | Kommt ihr gut miteinander aus?
    ?speak | Du sprichst ja Deutsch! | Ich wusste gar nicht, dass du Deutsch kannst!
    ?like | Schmeckt es dir? | Und, wie ist das Essen?
    ?want | Möchtest du noch etwas? | Willst du noch mehr? | Noch ein Stück?
    ?eat | Iss, iss, es ist genug da! | Du hast ja gar nichts gegessen!
    ?toast | Prost! | Auf die Familie!
    ?meat | Möchtest du Fleisch? | Nimm dir doch vom Braten!
    ?busy | Oh je, so viel zu tun! | Ach, ich muss noch alles machen.
    ?plates | Hier, nimm die Teller. | Kannst du die Teller mitnehmen?
    ?pile | Schau dir die vielen Teller an! | Oh je, was für ein Berg Geschirr!
    ?need | Brauchst du etwas? | Suchst du etwas?
    ?fast | Also, gestern waren wir auf dem Markt, und du glaubst nicht, wen wir da getroffen haben.
    ?mumble | Gib mir mal das Ding da, neben dem anderen.
    ?toofast | Rede ich zu schnell? | Bin ich zu schnell?
    ?praise | Du sprichst sehr gut! | Du kannst das aber gut!
    ?idiom | Das ist mir Wurst! = That's sausage to me! | Ich drücke dir die Daumen! = I'm pressing my thumbs for you!
    ?nice | Schön, dass du da warst. | Es war so nett mit dir.
    ?goodtime | Hat es dir gefallen? | Hattest du einen netten Abend?
    ?comeback | Komm bald wieder! | Du bist immer willkommen!
    ?night | Gute Nacht! | Schlaf gut!
    """

    // MARK: - Tagalog

    private static let tagalog = """
    meet | Ikinagagalak ko po kayong makilala | makilala/ikinagagalak | ikinagagalak ko = I'm glad · kayong makilala = to meet you | Po shows respect. Add it with anyone older.
    thanks | Salamat po sa pag-imbita | salamat+imbita/salamat | salamat = thanks · po = respect · pag-imbita = inviting
    gift | Para po sa inyo ito | para+inyo | para sa inyo = for you · ito = this
    home | Ang ganda po ng bahay ninyo | ganda+bahay | ang ganda = how lovely · bahay ninyo = your home
    together | Opo, magkaibigan po kami | magkaibigan/kaibigan | opo = yes · magkaibigan = friends · kami = we are
    name | Ano ang pangalan mo? | ano+pangalan | ano = what · pangalan mo = your name | No po needed with cousins your age.
    call | Ano po ang itatawag ko sa inyo? | ano+itatawag/itatawag | ano = what · itatawag ko = I'll call · sa inyo = you | Expect Lola (Grandma), Lolo (Grandpa), Tita (Aunt) or Tito (Uncle).
    sibs | May kapatid po akong lalaki at babae | kapatid | may = have · kapatid = sibling · lalaki = male · babae = female | None? Wala po akong kapatid.
    met | Nagkakilala po kami dahil sa mga kaibigan | nagkakilala+kaibigan/nagkakilala/kaibigan | nagkakilala kami = we met · dahil sa = because of · mga kaibigan = friends
    years | Dalawang taon na po | dalawang+taon/taon/taon+na | dalawang taon = two years · na = already | Change dalawang to your own number.
    happy | Magkasundo po kami | magkasundo/kasundo | magkasundo = get along · kami = we
    learning | Nag-aaral po ako para makausap kayo | aaral+makausap/aaral/nagaaral | nag-aaral ako = I'm studying · makausap = to talk with · kayo = you all
    good | Ang sarap po! | sarap/masarap/gusto+ko | ang sarap = how delicious
    more | Kaunti pa po, salamat | kaunti/konti/opo+salamat/sige+po | kaunti = a little · pa = more
    full | Busog na po ako | busog | busog = full · na = already · ako = I am | They will offer again. Smile and say it again.
    cheers | Tagay! | tagay/cheers/kampay | tagay = a shot, drink up
    nomeat | Hindi po ako kumakain ng karne | hindi+karne/hindi+kumakain/vegetarian | hindi ako kumakain = I don't eat · karne = meat
    help | Puwede po ba akong tumulong? | tumulong/tulungan/tulong | puwede ba = may · akong tumulong = I help
    where | Saan ko po ito ilalagay? | saan+ilalagay/saan+ito | saan = where · ito = this · ilalagay = put
    dishes | Ako na po ang maghuhugas | maghuhugas/hugas/huhugasan | ako na = let me · maghuhugas = do the washing
    bath | Nasaan po ang banyo? | nasaan+banyo/saan+banyo/nasaan+cr/saan+cr | nasaan = where is · banyo = bathroom | Everyone also says CR (comfort room).
    lost | Hindi ko po naintindihan | hindi+naintindihan/hindi+maintindihan | hindi = not · ko = I · naintindihan = understood
    again | Pakiulit po? | pakiulit/ulit/ulitin | paki = please · ulit = again
    slow | Dahan-dahan lang po | dahan/dahandahan/mabagal/bagalan/pakibagalan | dahan-dahan = slowly · lang = just
    still | Nag-aaral pa lang po ako | aaral/nagaaral/kaunti/konti | nag-aaral = studying · pa lang = still only · ako = I
    mean | Ano po ang ibig sabihin niyan? | ibig+sabihin | ano = what · ibig sabihin = meaning · niyan = of that
    bye | Salamat po sa lahat | salamat+lahat/maraming+salamat | salamat = thanks · sa lahat = for everything
    fun | Nag-enjoy po ako | enjoy/nagenjoy/masaya/saya | nag-enjoy ako = I enjoyed myself
    soon | Hanggang sa muli po | muli/kita+kits/babalik | hanggang = until · sa muli = next time
    night | Magandang gabi po | magandang+gabi/good+night/goodnight | maganda = beautiful · gabi = night
    ?in | Pasok, pasok! | Tuloy ka, tuloy! | Halika, pasok ka!
    ?glad | Sa wakas, nakilala ka na namin! | Ikaw pala! Matagal ka na naming gustong makilala.
    ?what | Ano ito? | Uy, ano'ng dala mo?
    ?house | Dito kami nakatira. | Ito ang munting tahanan namin.
    ?friends | Magkaibigan ba kayo? | Matalik ba kayong magkaibigan?
    ?cousin | Hi! Ako ang pinsan. | Uy! Pinsan ako.
    ?granny | Siya ang lola namin. | Ito si Lola.
    ?sibs | May kapatid ka ba? | Ilan kayong magkakapatid? = How many siblings are you?
    ?how | Paano kayo nagkakilala? | Saan kayo nagkakilala? = Where did you two meet?
    ?long | Gaano na kayo katagal magkakilala? | Ilang taon na kayong magkaibigan?
    ?content | Magkasundo ba kayo? | Ayos ba kayong dalawa?
    ?speak | Marunong ka palang mag-Tagalog! | Aba, nagta-Tagalog ka!
    ?like | Masarap ba? | Nagustuhan mo ba? | Kumusta ang pagkain?
    ?want | Gusto mo pa? | Dagdagan ko pa?
    ?eat | Kain pa, marami pa! | Ang konti ng kinain mo!
    ?toast | Tagay! | Para sa pamilya!
    ?meat | Gusto mo ng karne? | Tikman mo itong karne.
    ?busy | Naku, ang daming gagawin! | Hay, ang dami pang kailangan gawin.
    ?plates | Heto, dalhin mo itong mga plato. | Pakikuha itong mga plato.
    ?pile | Naku, ang daming hugasin! | Tingnan mo ang mga plato, ang dami!
    ?need | May kailangan ka ba? | May hinahanap ka ba?
    ?fast | Alam mo ba, kahapon pumunta kami sa palengke at hindi ka maniniwala kung sino ang nakita namin.
    ?mumble | Paabot nga niyang nandiyan, sa tabi noong isa.
    ?toofast | Mabilis ba akong magsalita? | Masyado ba akong mabilis?
    ?praise | Ang galing mong mag-Tagalog! | Aba, ang galing mo!
    ?idiom | Ang kapal ng mukha niya! = His face is so thick! | Suntok sa buwan iyan! = That's a punch at the moon!
    ?nice | Buti nakapunta ka. | Ang saya namin na nandito ka.
    ?goodtime | Nasiyahan ka ba? | Nag-enjoy ka ba?
    ?comeback | Balik ka ha! | Bumalik ka agad!
    ?night | Magandang gabi! | Matulog ka nang mahimbing!
    """

    // MARK: - Korean

    private static let korean = """
    meet | 만나서 반갑습니다 | 반갑습니다/반가워요 | 만나서 = meeting you · 반갑습니다 = I'm glad | Bow a little as you say it.
    thanks | 초대해 주셔서 감사합니다 | 초대해+감사합니다/감사합니다/고맙습니다 | 초대해 주셔서 = for inviting me · 감사합니다 = thank you
    gift | 이거 선물이에요 | 선물이에요/선물입니다/드리려고 | 이거 = this · 선물이에요 = is a gift | Hand it over with both hands.
    home | 집이 정말 예뻐요 | 집이+예뻐요/집이+좋아요/집이+좋네요/집이+예쁘네요 | 집이 = the home · 정말 = really · 예뻐요 = is pretty
    together | 네, 저희 친구예요 | 친구예요/친구에요/친구입니다/친구 | 네 = yes · 저희 = we, humbly · 친구예요 = are friends
    name | 이름이 뭐예요? | 이름이+뭐예요/이름이+뭐에요 | 이름이 = name · 뭐예요 = is what | Fine with cousins. With elders, ask how to address them instead.
    call | 제가 어떻게 부르면 될까요? | 어떻게+부르면/어떻게+불러야 | 제가 = I · 어떻게 = how · 부르면 될까요 = should call you | Don't use an elder's name. Expect 할머니 (Grandma) or 어머님 (Mother).
    sibs | 남동생하고 여동생이 있어요 | 여동생이+있어요/남동생이+있어요/동생이+있어요/형이+있어요/누나가+있어요/언니가+있어요/오빠가+있어요 | 남동생 = younger brother · 하고 = and · 여동생 = younger sister · 있어요 = I have | Older: a man says 형 and 누나, a woman says 오빠 and 언니.
    met | 친구 소개로 만났어요 | 소개로+만났어요/만났어요 | 친구 = friend · 소개로 = by introduction · 만났어요 = we met
    years | 이 년 됐어요 | 됐어요/되었어요/년+됐어요 | 이 년 = two years · 됐어요 = it's been | Change 이 to your own number.
    happy | 저희 정말 잘 지내요 | 잘+지내요/지내요/지냅니다 | 저희 = we · 정말 = really · 잘 지내요 = get along well
    learning | 같이 이야기하고 싶어서 배워요 | 싶어서+배워요/배워요/배우고+있어요 | 같이 = together · 이야기하고 싶어서 = because I want to talk · 배워요 = I'm learning
    good | 정말 맛있어요 | 맛있어요/맛있습니다/맛있네요 | 정말 = really · 맛있어요 = it's delicious
    more | 조금만 더 주세요 | 더+주세요/조금만/네+주세요 | 조금만 = just a little · 더 = more · 주세요 = please give
    full | 배불러요, 감사합니다 | 배불러요/배가+불러요/괜찮아요/괜찮습니다 | 배불러요 = I'm full · 감사합니다 = thank you | They will offer again. Smile and say it again.
    cheers | 건배! | 건배/짠/위하여 | 건배 = cheers | With elders, turn your head slightly away when you drink.
    nomeat | 저는 고기를 안 먹어요 | 고기를+안+먹어요/고기+안+먹어요/채식해요 | 저는 = I · 고기를 = meat · 안 먹어요 = don't eat
    help | 제가 도와드릴까요? | 도와드릴까요/도와드릴게요/도와+드릴까요/도와+드릴게요 | 제가 = I · 도와드릴까요 = shall help you
    where | 이거 어디에 놓을까요? | 어디에+놓을까요/어디에+둘까요/어디+놓을까요/어디에+놔요 | 이거 = this · 어디에 = where · 놓을까요 = shall I put
    dishes | 설거지는 제가 할게요 | 설거지는+할게요/설거지+할게요/설거지할게요/설거지는+제가 | 설거지는 = the dishes · 제가 = I · 할게요 = will do
    bath | 화장실이 어디예요? | 화장실이+어디예요/화장실+어디예요/화장실이+어디에요/화장실이+어디에 | 화장실이 = the bathroom · 어디예요 = is where
    lost | 죄송해요, 못 알아들었어요 | 못+알아들었어요/못알아들었어요/못+알아+들었어요/이해+못+했어요/모르겠어요 | 죄송해요 = sorry · 못 = couldn't · 알아들었어요 = catch it
    again | 다시 한번 말씀해 주세요 | 다시+말씀해/다시/한번+더 | 다시 한번 = once again · 말씀해 주세요 = please say
    slow | 천천히 말씀해 주세요 | 천천히 | 천천히 = slowly · 말씀해 주세요 = please say
    still | 아직 배우고 있어요 | 아직+배우고/배우고+있어요/아직+멀었어요/아니에요 | 아직 = still · 배우고 있어요 = I'm learning | Being modest is polite. 아니에요 (not at all) works too.
    mean | 그게 무슨 뜻이에요? | 무슨+뜻이에요/뜻이+뭐예요/무슨+말이에요 | 그게 = that · 무슨 = what · 뜻이에요 = does it mean
    bye | 오늘 정말 감사했습니다 | 감사했습니다/감사합니다/고맙습니다 | 오늘 = today · 정말 = really · 감사했습니다 = thank you
    fun | 정말 즐거웠어요 | 즐거웠어요/즐거웠습니다/재미있었어요/재밌었어요/좋았어요 | 정말 = really · 즐거웠어요 = it was enjoyable
    soon | 또 뵐게요 | 또+뵐게요/또+봬요/또+올게요/또+뵙겠습니다 | 또 = again · 뵐게요 = I'll see you, respectfully
    night | 안녕히 주무세요 | 주무세요 | 안녕히 = peacefully · 주무세요 = sleep, respectfully | Only for elders. With cousins say 잘 자요.
    ?in | 어서 와요, 들어와요! | 어서 와, 들어와! | 왔구나! 얼른 들어와요.
    ?glad | 드디어 만나네요! | 얘기 많이 들었어요, 정말 보고 싶었어요! = We've heard so much about you, we really wanted to meet you!
    ?what | 이게 뭐예요? | 어머, 뭘 이런 걸 다 가져왔어요? = Oh my, what's all this you've brought?
    ?house | 여기가 우리 집이에요. | 우리 집에 잘 왔어요. = Welcome to our home.
    ?friends | 둘이 친구예요? | 두 사람 친한 친구예요?
    ?cousin | 안녕하세요! 저는 사촌이에요. | 안녕! 나 사촌이야.
    ?granny | 이분이 우리 할머니세요. | 인사해요, 우리 할머니세요.
    ?sibs | 형제가 있어요? | 형제자매가 어떻게 돼요?
    ?how | 둘이 어떻게 만났어요? | 두 사람은 어디서 처음 만났어요? = Where did you two meet?
    ?long | 알고 지낸 지 얼마나 됐어요? | 친구 된 지 오래됐어요?
    ?content | 둘이 잘 지내요? | 두 사람 사이 좋아요?
    ?speak | 한국말 할 줄 아네요! | 어머, 한국어를 하네요!
    ?like | 입에 맞아요? | 음식 어때요? | 먹을 만해요?
    ?want | 더 먹을래요? | 좀 더 줄까요?
    ?eat | 많이 먹어요! | 왜 이렇게 조금 먹어요? = Why are you eating so little?
    ?toast | 건배! | 자, 우리 가족을 위하여! = To our family!
    ?meat | 고기 좀 줄까요? | 이 고기 한번 먹어 봐요.
    ?busy | 아이고, 할 일이 너무 많네! | 아이고, 언제 다 하지?
    ?plates | 이 접시 좀 받아요. | 여기, 이 접시들 좀 들어 줘요.
    ?pile | 아이고, 그릇이 산더미네! | 설거지거리가 정말 많네.
    ?need | 뭐 필요한 거 있어요? | 뭐 찾아요?
    ?fast | 아니 글쎄 어제 시장에 갔는데 거기서 누구를 만났는지 알아요?
    ?mumble | 저기 그것 좀 줘 봐요, 그 옆에 있는 거.
    ?toofast | 내 말이 너무 빨라요? | 제가 너무 빨리 말해요?
    ?praise | 한국말 정말 잘하네요! | 발음이 참 좋네요! = Your pronunciation is so good!
    ?idiom | 발이 참 넓네요! = Your feet are so wide! | 그건 식은 죽 먹기예요! = That's like eating cold porridge!
    ?nice | 와 줘서 고마워요. | 같이 있어서 참 좋았어요.
    ?goodtime | 오늘 재미있었어요? | 즐거운 시간 보냈어요?
    ?comeback | 또 놀러 와요! | 다음에 또 와요!
    ?night | 잘 자요! | 푹 쉬어요!
    """

    // MARK: - Hindi

    private static let hindi = """
    meet | आपसे मिलकर खुशी हुई | मिलकर+खुशी/मिलकर+अच्छा/नमस्ते | आपसे मिलकर = meeting you · खुशी हुई = made me happy | Say नमस्ते first, palms together. Many touch an elder's feet.
    thanks | बुलाने के लिए धन्यवाद | बुलाने+धन्यवाद/बुलाने+शुक्रिया/धन्यवाद/शुक्रिया | बुलाने के लिए = for inviting me · धन्यवाद = thank you
    gift | यह आपके लिए है | आपके+लिए | यह = this · आपके लिए = for you · है = is
    home | आपका घर बहुत सुंदर है | घर+सुंदर/घर+अच्छा/घर+प्यारा | आपका घर = your home · बहुत = very · सुंदर = beautiful
    together | जी हाँ, हम दोस्त हैं | हम+दोस्त/दोस्त+हैं/दोस्त | जी हाँ = yes · हम = we · दोस्त हैं = are friends
    name | आपका नाम क्या है? | नाम+क्या | आपका नाम = your name · क्या है = is what | आप is polite and never wrong.
    call | मैं आपको क्या कहकर बुलाऊँ? | क्या+बुलाऊँ/क्या+बुलाऊं/क्या+कहूँ/क्या+कहूं | आपको = you · क्या कहकर = saying what · बुलाऊँ = shall I call | Never an elder's name. Expect दादी जी (Grandma) or आंटी (Auntie).
    sibs | मेरा एक भाई और एक बहन है | भाई/बहन | मेरा = my · एक भाई = one brother · एक बहन = one sister | None? मेरा कोई भाई-बहन नहीं है।
    met | हम दोस्तों के ज़रिए मिले | दोस्तों+मिले/दोस्त+मिले/दोस्तों/मिले+थे | हम मिले = we met · दोस्तों के ज़रिए = through friends
    years | दो साल हो गए | साल+गए/दो+साल/साल+से | दो साल = two years · हो गए = have passed | Change दो to your own number.
    happy | हमारी बहुत अच्छी बनती है | अच्छी+बनती/बनती+है/हमारी+बनती | हमारी = ours · बहुत अच्छी = very well · बनती है = we get along
    learning | मैं आपसे बात करने के लिए सीख रहा हूँ | बात+सीख/सीख+रहा/सीख+रही | आपसे बात करने के लिए = to talk with you · सीख रहा हूँ = I'm learning
    good | खाना बहुत स्वादिष्ट है | स्वादिष्ट/बहुत+अच्छा/मज़ेदार/बढ़िया/पसंद+आया | खाना = the food · स्वादिष्ट = delicious
    more | थोड़ा और दीजिए | थोड़ा+और/और+दीजिए/जी+हाँ/थोड़ा+सा | थोड़ा = a little · और = more · दीजिए = please give
    full | बस, पेट भर गया | पेट+भर/बस/नहीं+धन्यवाद/नहीं+शुक्रिया | बस = enough · पेट भर गया = my stomach is full | They will offer again. Put a hand over your plate and smile.
    cheers | चीयर्स! | चीयर्स/cheers/चियर्स | चीयर्स = cheers | Some families don't drink. Follow what they do.
    nomeat | मैं शाकाहारी हूँ | शाकाहारी/नहीं+खाता/नहीं+खाती/वेजिटेरियन | मैं = I · शाकाहारी = vegetarian · हूँ = am
    help | क्या मैं मदद करूँ? | मदद | क्या = question · मैं मदद करूँ = shall I help
    where | यह कहाँ रखूँ? | कहाँ+रखूँ/कहां+रखूं/कहाँ+रखना | यह = this · कहाँ = where · रखूँ = shall I put
    dishes | मैं बर्तन धो दूँ? | बर्तन+धो/बर्तन | बर्तन = the dishes · धो दूँ = shall I wash
    bath | बाथरूम कहाँ है? | बाथरूम+कहाँ/बाथरूम+कहां/टॉयलेट+कहाँ/बाथरूम | बाथरूम = bathroom · कहाँ है = is where
    lost | माफ़ कीजिए, समझ नहीं आया | समझ+नहीं/नहीं+समझा/नहीं+समझी | माफ़ कीजिए = sorry · समझ नहीं आया = didn't understand
    again | फिर से बोलिए | फिर+बोलिए/फिर+से/दोबारा/एक+बार | फिर से = again · बोलिए = please say
    slow | ज़रा धीरे बोलिए | धीरे/आराम+से | ज़रा = a little · धीरे = slowly · बोलिए = please speak
    still | मैं अभी सीख रहा हूँ | अभी+सीख/सीख+रहा/सीख+रही/थोड़ी+थोड़ी | मैं = I · अभी = still · सीख रहा हूँ = am learning
    mean | इसका मतलब क्या है? | मतलब | इसका = its · मतलब = meaning · क्या है = is what
    bye | हर चीज़ के लिए धन्यवाद | चीज़+धन्यवाद/धन्यवाद/शुक्रिया | हर चीज़ के लिए = for everything · धन्यवाद = thank you
    fun | बहुत मज़ा आया | मज़ा/बहुत+अच्छा/अच्छा+लगा | बहुत = a lot · मज़ा आया = fun came
    soon | जल्दी मिलेंगे | मिलेंगे/जल्दी+आऊँगा/जल्दी+आऊँगी/ज़रूर | जल्दी = soon · मिलेंगे = we'll meet
    night | शुभ रात्रि | शुभ+रात्रि/गुड+नाइट/गुडनाइट | शुभ = good · रात्रि = night
    ?in | आओ, आओ, अंदर आओ! | आइए, अंदर आइए! | अरे, आ गए! अंदर आ जाओ।
    ?glad | आखिर तुमसे मिल ही लिए! | तुमसे मिलने का बहुत मन था!
    ?what | यह क्या है? | अरे, यह क्या ले आए?
    ?house | यही हमारा घर है। | तो, हम यहीं रहते हैं।
    ?friends | तुम दोनों दोस्त हो? | क्या तुम दोनों अच्छे दोस्त हो?
    ?cousin | हाय! मैं कज़िन हूँ। | नमस्ते! मैं इनका कज़िन हूँ।
    ?granny | ये हमारी दादी हैं। | इनसे मिलो, हमारी दादी।
    ?sibs | तुम कितने भाई-बहन हो? = How many siblings are you? | घर में और कौन-कौन है? = Who else is in your family?
    ?how | तुम दोनों कैसे मिले? | तुम दोनों कहाँ मिले? = Where did you two meet?
    ?long | तुम दोनों कब से एक-दूसरे को जानते हो? | कब से दोस्त हो?
    ?content | तुम दोनों की अच्छी बनती है? | क्या तुम दोनों साथ में खुश रहते हो?
    ?speak | अरे, तुम हिंदी बोलते हो! | वाह, तुम्हें हिंदी आती है!
    ?like | खाना कैसा लगा? | कैसा बना है? | पसंद आया?
    ?want | और लोगे? | थोड़ा और दूँ?
    ?eat | और खाओ, और खाओ! | अरे, तुमने तो कुछ खाया ही नहीं!
    ?toast | चीयर्स! | परिवार के नाम!
    ?meat | चिकन लोगे? = Will you have some chicken? | थोड़ा मटन दूँ? = Shall I give you some mutton?
    ?busy | अरे, कितना काम पड़ा है! | उफ़, अभी तो सब बाकी है।
    ?plates | लो, ये प्लेटें पकड़ो। | ज़रा ये प्लेटें ले जाओ।
    ?pile | देखो, कितनी सारी प्लेटें हैं! | उफ़, कितना सारा धोना है!
    ?need | कुछ चाहिए? | कुछ ढूँढ रहे हो?
    ?fast | अरे सुनो, कल हम बाज़ार गए थे और तुम सोच भी नहीं सकते कि वहाँ कौन मिल गया।
    ?mumble | वो वाला देना ज़रा, उसके बगल में जो रखा है।
    ?toofast | मैं बहुत तेज़ बोल रहा हूँ क्या? | मैं ज़्यादा तेज़ बोलता हूँ?
    ?praise | तुम बहुत अच्छी हिंदी बोलते हो! | वाह, कितनी अच्छी हिंदी है!
    ?idiom | तुमने तो चार चाँद लगा दिए! = You've put four moons on it! | यह तो बाएँ हाथ का खेल है! = That's a left-hand game!
    ?nice | तुम आए, बहुत अच्छा लगा। | तुम्हारे आने से रौनक आ गई।
    ?goodtime | मज़ा आया? | आज कैसा लगा?
    ?comeback | जल्दी वापस आना! | फिर आना, अपना ही घर है!
    ?night | शुभ रात्रि! | अच्छे से सोना!
    """

    // MARK: - Mandarin

    private static let mandarin = """
    meet | 很高兴认识你们 | 高兴+认识/高兴/叔叔阿姨好/你好/您好 | 很高兴 = very happy · 认识 = to meet · 你们 = you all | Greet elders first: 叔叔好 (Uncle), 阿姨好 (Auntie).
    thanks | 谢谢你们请我来 | 谢谢+请我/谢谢 | 谢谢 = thank you · 请我来 = for inviting me
    gift | 这是送给你们的 | 送给/给你们/给您 | 这是 = this is · 送给 = a gift for · 你们 = you all | Offer it with both hands. They may refuse once to be polite.
    home | 你们家真漂亮 | 家+漂亮/漂亮/真好 | 你们家 = your home · 真 = really · 漂亮 = pretty
    together | 对，我们是朋友 | 是朋友/朋友 | 对 = yes · 我们 = we · 是朋友 = are friends
    name | 你叫什么名字？ | 什么+名字/叫什么 | 你叫 = you're called · 什么名字 = what name
    call | 我应该怎么称呼您？ | 怎么+称呼/怎么叫 | 我应该 = should I · 怎么 = how · 称呼您 = address you | 您 is the respectful "you". Expect 奶奶 (Grandma) or 阿姨 (Auntie).
    sibs | 我有一个哥哥和一个妹妹 | 我有/没有 | 我有 = I have · 哥哥 = older brother · 妹妹 = younger sister | Younger brother is 弟弟, older sister 姐姐. None? 我没有兄弟姐妹。
    met | 我们是朋友介绍认识的 | 朋友+介绍/朋友/认识的 | 朋友 = friend · 介绍 = introduced · 认识的 = that's how we met
    years | 我们认识两年了 | 两年/认识/年了 | 认识 = have known each other · 两年 = two years · 了 = so far | Change 两 to your own number.
    happy | 我们关系很好 | 关系/很好/关系好 | 我们 = we · 关系 = relationship · 很好 = very good
    learning | 我在学中文，想和你们聊天 | 学+聊天/在学/学中文 | 我在学中文 = I'm learning Chinese · 想 = want · 聊天 = to chat
    good | 真好吃 | 好吃/喜欢/很香 | 真 = really · 好吃 = tasty
    more | 再来一点，谢谢 | 再来/一点/好的/好啊 | 再来 = some more · 一点 = a little
    full | 我吃饱了，谢谢 | 吃饱/饱了/不用了/够了 | 我 = I · 吃饱了 = have eaten my fill | They will offer again. Smile and say it again.
    cheers | 干杯！ | 干杯 | 干 = dry · 杯 = cup | Hold your glass lower than an elder's when you clink.
    nomeat | 我不吃肉 | 不吃+肉/吃素 | 我 = I · 不吃 = don't eat · 肉 = meat
    help | 我来帮忙吧 | 帮忙/帮您/帮你 | 我来 = let me · 帮忙 = help
    where | 这个放哪里？ | 放+哪 | 这个 = this · 放 = put · 哪里 = where
    dishes | 我来洗碗 | 洗碗 | 我来 = let me · 洗 = wash · 碗 = the bowls
    bath | 洗手间在哪里？ | 洗手间+哪/厕所+哪/卫生间+哪 | 洗手间 = bathroom · 在哪里 = is where
    lost | 不好意思，我没听懂 | 没听懂/听不懂/不懂/没懂 | 不好意思 = sorry · 没 = didn't · 听懂 = understand by ear
    again | 请再说一遍 | 再说/再讲 | 请 = please · 再说 = say again · 一遍 = one time
    slow | 请说慢一点 | 慢 | 请说 = please speak · 慢一点 = a bit slower
    still | 我还在学 | 还在学/在学/哪里哪里/一点点 | 我 = I · 还在 = still · 学 = learning | 哪里哪里 (not at all) is the modest classic.
    mean | 这是什么意思？ | 什么意思 | 这是 = this is · 什么 = what · 意思 = meaning
    bye | 谢谢你们的招待 | 谢谢+招待/谢谢 | 谢谢 = thank you · 招待 = hospitality
    fun | 今天很开心 | 开心/高兴/很好玩 | 今天 = today · 很开心 = very happy
    soon | 下次见 | 下次/再见/很快 | 下次 = next time · 见 = see you
    night | 晚安 | 晚安 | 晚 = evening · 安 = peace
    ?in | 快进来，快进来！ | 来啦！快请进！
    ?glad | 终于见到你了！ | 早就想见你了！
    ?what | 这是什么呀？ | 哎呀，带什么东西来了？
    ?house | 我们就住这儿。 | 欢迎来我们家。
    ?friends | 你们是朋友吗？ | 你们是好朋友吗？
    ?cousin | 嗨！我是表弟。 | 你好！我是他们的表弟。
    ?granny | 这是奶奶。 | 来，这是我们奶奶。
    ?sibs | 你有兄弟姐妹吗？ | 你家里有几个孩子？ = How many kids are in your family?
    ?how | 你们是怎么认识的？ | 你们在哪儿认识的？ = Where did you two meet?
    ?long | 你们认识多久了？ | 你们做朋友多长时间了？
    ?content | 你们关系好吗？ | 你们相处得好吗？
    ?speak | 你会说中文啊！ | 哇，你的中文是在哪儿学的？ = Wow, where did you learn Chinese?
    ?like | 合你口味吗？ | 味道怎么样？ | 菜怎么样？
    ?want | 还要吗？ | 要不要多吃点儿？
    ?eat | 多吃点儿，多吃点儿！ | 你怎么吃这么少！
    ?toast | 干杯！ | 来，为我们一家人！ = Come on, to our family!
    ?meat | 来块肉？ | 尝尝这个红烧肉。 = Try this braised pork.
    ?busy | 哎呀，事情真多！ | 哎呀，还有好多活儿没干。
    ?plates | 来，拿着这些盘子。 | 把这些盘子端走吧。
    ?pile | 你看，这么多盘子！ | 哎呀，厨房乱成这样！ = Oh dear, look at the state of the kitchen!
    ?need | 你需要什么吗？ | 你在找什么？
    ?fast | 哎，昨天我们去菜市场，你猜我们碰见谁了，你肯定想不到。
    ?mumble | 把那个递给我，就是旁边那个。
    ?toofast | 我说得太快了吗？ | 我是不是说得太快了？
    ?praise | 你说得真好！ | 你的中文真棒！
    ?idiom | 你真是马马虎虎！ = You're all horse-horse tiger-tiger! | 别画蛇添足！ = Don't draw feet on the snake!
    ?nice | 你能来真好。 | 有你在真热闹。
    ?goodtime | 今天玩得好吗？ | 今天怎么样？
    ?comeback | 有空常来！ | 以后常来玩啊！
    ?night | 晚安！ | 早点休息！
    """

    // MARK: - Russian

    private static let russian = """
    meet | Очень приятно познакомиться | приятно+познакомиться/приятно/рад+познакомиться/рада+познакомиться | очень приятно = very pleasant · познакомиться = to get acquainted
    thanks | Спасибо за приглашение | спасибо+приглашение/спасибо | спасибо за = thanks for · приглашение = the invitation | Take your shoes off at the door.
    gift | Это вам | это+вам/это+для+вас | это = this · вам = for you | Flowers: always an odd number.
    home | У вас очень красиво | вас+красиво/красивый+дом/уютно/красивая+квартира | у вас = at your place · красиво = it's beautiful
    together | Да, мы друзья | мы+друзья/друзья | да = yes · мы = we · друзья = are friends
    name | А как тебя зовут? | как+зовут | как = how · тебя зовут = are you called | Тебя is fine with cousins your age. Use вас with elders.
    call | Как мне к вам обращаться? | как+обращаться/как+вас+зовут/как+называть | как мне = how should I · к вам обращаться = address you | Elders go by first name and patronymic, like Анна Ивановна.
    sibs | У меня есть брат и сестра | есть+брат/есть+сестра/меня+брат/меня+сестра | у меня есть = I have · брат = brother · сестра = sister | None? У меня нет братьев и сестёр.
    met | Нас познакомили друзья | познакомили+друзья/друзья/через+друзей | нас познакомили = introduced us · друзья = friends
    years | Уже два года | два+года/уже+года | уже = already · два года = two years | Change два to your own number.
    happy | Мы очень хорошо ладим | хорошо+ладим/ладим/очень+хорошо | мы = we · очень хорошо = very well · ладим = get along
    learning | Я учу русский, чтобы говорить с вами | учу+говорить/учу+русский/я+учусь | я учу русский = I'm learning Russian · чтобы говорить = to talk · с вами = with you
    good | Очень вкусно | вкусно/нравится/объедение | очень = very · вкусно = tasty
    more | Ещё немного, пожалуйста | еще+немного/да+пожалуйста/да+спасибо/еще+чуть | ещё = more · немного = a little
    full | Спасибо, я больше не могу | больше+не+могу/нет+спасибо/наелся/наелась | больше = any more · не могу = I can't | They will offer again. Smile and say it again.
    cheers | За ваше здоровье! | здоровье/за+вас/за+семью | за = to · ваше здоровье = your health | Russians toast to something: за вас (to you), за семью (to the family).
    nomeat | Я не ем мясо | не+ем+мясо/не+ем+мяса/вегетарианец/вегетарианка | я не ем = I don't eat · мясо = meat
    help | Вам помочь? | помочь/помогу | вам = you · помочь = to help
    where | Куда это поставить? | куда+поставить/куда+положить/куда | куда = where to · это = this · поставить = to put
    dishes | Я помою посуду | помою+посуду/посуду | я помою = I'll wash · посуду = the dishes
    bath | Где у вас туалет? | где+туалет/где+ванная | где = where · у вас = at your place · туалет = toilet
    lost | Извините, я не понимаю | не+понимаю/не+понял/не+поняла | извините = sorry · не понимаю = I don't understand
    again | Повторите, пожалуйста | повторите/еще+раз/повтори | повторите = repeat · пожалуйста = please
    slow | Помедленнее, пожалуйста | помедленнее/медленнее/медленно | помедленнее = a bit slower · пожалуйста = please
    still | Я ещё учусь | еще+учусь/учусь/чуть+чуть/немного | я = I · ещё = still · учусь = am learning
    mean | Что это значит? | что+значит/значит | что = what · это = this · значит = means
    bye | Спасибо за всё | спасибо+все/большое+спасибо/спасибо | спасибо за = thanks for · всё = everything
    fun | Мне очень понравилось | понравилось/было+весело/было+здорово/хорошо | мне = to me · очень = very much · понравилось = it was pleasing
    soon | До скорой встречи | встречи/до+свидания/скоро+увидимся/обязательно | до = until · скорой = a soon · встречи = meeting
    night | Спокойной ночи | спокойной+ночи | спокойной = a peaceful · ночи = night
    ?in | Заходи, заходи! | Проходи, не стесняйся! | Ну наконец-то! Заходи!
    ?glad | Наконец-то мы познакомились! | Мы так хотели с тобой познакомиться!
    ?what | А что это? | Ой, а что ты принёс?
    ?house | Вот здесь мы и живём. | Добро пожаловать к нам домой.
    ?friends | Вы друзья? | Вы хорошие друзья?
    ?cousin | Привет! Я двоюродный брат. | Привет! А я кузен.
    ?granny | Это наша бабушка. | Знакомься, наша бабушка.
    ?sibs | У тебя есть братья или сёстры? | А ты один в семье? = Are you an only child?
    ?how | Как вы познакомились? | А где вы познакомились? = Where did you two meet?
    ?long | Как давно вы знакомы? | Сколько лет вы дружите?
    ?content | Вы хорошо ладите? | Вы хорошо друг друга понимаете?
    ?speak | Ты говоришь по-русски! | Ого, ты знаешь русский!
    ?like | Ну как, вкусно? | Тебе нравится? | Как тебе еда?
    ?want | Хочешь ещё? | Положить тебе добавки?
    ?eat | Ешь, ешь, не стесняйся! | Ты же ничего не съел!
    ?toast | Ну, за здоровье! | За семью!
    ?meat | Хочешь мяса? | Попробуй котлеты! = Try the meat patties!
    ?busy | Ой, сколько дел! | Ох, ещё столько всего делать!
    ?plates | Держи тарелки. | Возьми, пожалуйста, эти тарелки.
    ?pile | Смотри, сколько тарелок! | Ох, целая гора тарелок!
    ?need | Тебе что-нибудь нужно? | Ты что-то ищешь?
    ?fast | Слушай, вчера мы ходили на рынок, и ты не поверишь, кого мы там встретили.
    ?mumble | Передай мне вон ту штуку, рядом с той.
    ?toofast | Я слишком быстро говорю? | Я не слишком быстро?
    ?praise | Ты очень хорошо говоришь! | Как ты хорошо говоришь по-русски!
    ?idiom | Не вешай нос! = Don't hang your nose! | У тебя золотые руки! = You have golden hands!
    ?nice | Как хорошо, что ты к нам приехал. | Мы были так рады тебя видеть.
    ?goodtime | Тебе понравилось у нас? | Ну как, весело было?
    ?comeback | Приезжай ещё! | Приходи к нам почаще!
    ?night | Спокойной ночи! | Сладких снов!
    """
}
