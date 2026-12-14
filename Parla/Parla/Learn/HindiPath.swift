import Foundation

/// Hindi curriculum: 22 scenes across 5 college stages (101–401) and all 7 AP thematic units.
/// Guide: Priya (प्रिया). Adapts first-person gender agreement via `LanguageRules.speakerRewrite`.
enum HindiPath {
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
        // Cold-start Hindi: three short lines only. Age / “nice to meet you” wait until the next chapter.
        t("hi-you", "Introducing yourself", "👋", unit: .foundation, stage: .survive, scene: "scene_cafe",
          situation: "Priya greets you at the chai shop. Just hello, your name, and where you're from",
          tensePlain: "नमस्ते। मेरा नाम… है। मैं दूसरे देश से हूँ।",
          phrases: [
            p("hi-you-hello", "Hello", "नमस्ते", ["नमस्ते"],
              tip: "Nam-as-te. Hands together optional — the everyday polite hello. Say it back when she greets you.",
              cue: "नमस्ते!", cueEnglish: "Hello!"),
            p("hi-you-name", "My name is…", "मेरा नाम… है", ["नाम"],
              tip: "मेरा = my. नाम = name. है = is. मेरा नाम [name] है.",
              cue: "आपका नाम क्या है?", cueEnglish: "What is your name?",
              nudge: "Start with मेरा नाम…", example: "मेरा नाम अलेक्स है"),
            p("hi-you-from", "I'm from another country", "मैं दूसरे देश से हूँ", ["दूसरे", "देश"],
              tip: "दूसरे देश = another country. से = from. हूँ = am. मैं … से हूँ.",
              cue: "आप कहाँ से हैं?", cueEnglish: "Where are you from?",
              nudge: "Place + से हूँ.")
          ],
          beats: [
            PathBeat(id: "hi-you-q0", ask: "नमस्ते!", askEnglish: "Hello!", accept: ["नमस्ते"], coach: "नमस्ते",
                     storyContext: "", confirmsBack: true, sceneOverlay: "kw_cafe"),
            b("hi-you-q1", "आपका नाम क्या है?", "What is your name?", ["नाम"], "मेरा नाम… है",
              nudge: "मेरा नाम + your name + है.",
              rephrase: "मेरा नाम [name] है।",
              example: "मेरा नाम सैम है"),
            b("hi-you-q2", "आप कहाँ से आए हैं?", "Where are you from?", ["दूसरे+देश", "देश"], "मैं दूसरे देश से हूँ",
              nudge: "मैं … से हूँ.",
              rephrase: "मैं दूसरे देश से हूँ।")
          ]),

        t("hi-feel", "How are you", "💬", unit: .foundation, stage: .survive, scene: "scene_terrace",
          situation: "Second morning — how you feel, then age if she asks",
          tensePlain: "मैं ठीक हूँ। मैं थका हूँ। मैं थोड़ा घबराया हूँ। मैं बीस साल का हूँ।",
          phrases: [
            p("hi-feel-ok", "I'm doing well", "मैं बिल्कुल ठीक हूँ", ["ठीक", "हूँ"],
              cue: "आप कैसे हैं?", cueEnglish: "How are you?",
              nudge: "मैं ठीक हूँ।"),
            p("hi-feel-tired", "I'm tired", "मैं बहुत थका हूँ", ["थक"],
              cue: "क्या आप थके हैं?", cueEnglish: "Are you tired?",
              nudge: "थका (m) / थकी (f)."),
            p("hi-feel-nerv", "I'm a bit nervous", "मैं थोड़ा घबराया हूँ", ["घबरा"],
              cue: "क्या आप घबराए हैं?", cueEnglish: "Are you nervous?",
              nudge: "घबराया (m) / घबराई (f)."),
            p("hi-feel-you", "And how are you?", "और आप कैसी हैं?", ["और", "आप"],
              cue: "मैं ठीक हूँ।", cueEnglish: "She said she's fine.",
              nudge: "Ask back politely with और आप…"),
            p("hi-feel-age", "I'm twenty years old", "मैं बीस साल का हूँ", ["बीस", "साल"],
              tip: "बीस = 20. साल = years. का हूँ (masc) / की हूँ (fem). Swap बीस for your number.",
              cue: "आपकी उम्र क्या है?", cueEnglish: "How old are you?",
              nudge: "Number + साल का/की हूँ.",
              gloss: "मैं = I · बीस = 20 · साल = years · का हूँ = am (masculine)"),
            p("hi-feel-meet", "Nice to meet you", "आपसे मिलकर खुशी हुई", ["मिलकर", "खुशी"],
              tip: "आपसे = with you. मिलकर = meeting. खुशी हुई = happiness happened — glad to meet you.",
              cue: "मेरा नाम प्रिया है।", cueEnglish: "She told you her name.",
              nudge: "Say आपसे मिलकर खुशी हुई.")
          ],
          beats: [
            b("hi-feel-q1", "आज आप कैसे हैं?", "How are you today?", ["ठीक", "थक", "घबराय"], "मैं बिल्कुल ठीक हूँ",
              context: "Morning sunlight hits the balcony railing.",
              nudge: "Say how you feel today.",
              rephrase: "मैं ठीक हूँ or मैं बहुत थका/थकी हूँ।"),
            b("hi-feel-q2", "क्या आप अभी थके हैं?", "Are you tired right now?", ["थक", "ठीक"], "मैं बहुत थका हूँ",
              context: "The train journey was long.",
              nudge: "Answer with थका/थकी or ठीक.",
              rephrase: "हाँ, मैं थका/थकी हूँ।"),
            b("hi-feel-q3", "क्या आप थोड़े घबराए हैं?", "Are you a little nervous?", ["घबराय", "ठीक"], "मैं थोड़ा घबराया हूँ",
              context: "Everyone outside is speaking fast Hindi.",
              nudge: "Share if you're nervous or fine.",
              rephrase: "मैं थोड़ा घबराया/घबराई हूँ।"),
            b("hi-feel-q4", "आप कितने साल के हैं?", "How old are you?", ["साल"], "मैं बीस साल का हूँ",
              nudge: "Your age — number + साल का/की हूँ.",
              rephrase: "मैं बीस साल का/की हूँ।"),
            b("hi-feel-q5", "मेरा नाम प्रिया है।", "My name is Priya.", ["मिलकर", "खुशी"], "आपसे मिलकर खुशी हुई",
              nudge: "Nice to meet you.",
              rephrase: "आपसे मिलकर खुशी हुई.")
          ]),

        t("hi-weather", "Weather", "🌤", unit: .foundation, stage: .survive, scene: "scene_plaza",
          situation: "Looking out over the market sky",
          tensePlain: "आज धूप है। ठंड है। गर्मी है। बारिश हो रही है।",
          phrases: [
            p("hi-wx-sun", "It's sunny today", "आज तेज धूप निकली है", ["धूप"],
              cue: "आज मौसम कैसा है?", cueEnglish: "How's the weather today?"),
            p("hi-wx-cold", "It's quite cold", "आज बहुत ठंड है", ["ठंड"],
              cue: "क्या ठंड है?", cueEnglish: "Is it cold?"),
            p("hi-wx-hot", "It's very hot", "आज बहुत गर्मी है", ["गर्मी"],
              cue: "क्या गर्मी है?", cueEnglish: "Is it hot?"),
            p("hi-wx-rain", "It's raining outside", "बाहर बारिश हो रही है", ["बारिश", "रही"],
              cue: "क्या बारिश हो रही है?", cueEnglish: "Is it raining?")
          ],
          beats: [
            b("hi-wx-q1", "आज मौसम कैसा है?", "How's the weather today?", ["धूप", "ठंड", "गर्मी", "बारिश"], "आज तेज धूप निकली है",
              context: "Stepping out onto the bustling street.",
              nudge: "Describe today's weather.",
              rephrase: "आज धूप है, ठंड है, या बारिश हो रही है।"),
            b("hi-wx-q2", "बाहर ठंड है या गर्मी?", "Is it cold or hot outside?", ["ठंड", "गर्मी"], "आज बहुत गर्मी है",
              context: "Priya fans herself with a folded map.",
              nudge: "Pick ठंड (cold) or गर्मी (hot).",
              rephrase: "आज बहुत गर्मी है।"),
            b("hi-wx-q3", "क्या बारिश हो रही है?", "Is it raining?", ["बारिश", "धूप"], "बाहर बारिश हो रही है",
              context: "Warm drops touch the awning.",
              nudge: "Say whether it's raining or sunny.",
              rephrase: "हाँ, बारिश हो रही है।")
          ]),

        t("hi-way", "Directions", "🧭", unit: .foundation, stage: .survive, scene: "scene_road",
          situation: "Finding the railway station and catching a bus",
          tensePlain: "स्टेशन कहाँ है? सीधे जाइए। दाईं तरफ। मैं बस से जाता हूँ।",
          phrases: [
            p("hi-way-where", "Where is the station?", "रेलवे स्टेशन कहाँ है?", ["स्टेशन", "कहाँ"],
              cue: "आप क्या ढूँढ रहे हैं?", cueEnglish: "What are you looking for?"),
            p("hi-way-straight", "Go straight ahead", "यहाँ से सीधे आगे जाइए", ["सीधे", "जाइए"],
              cue: "वहाँ कैसे जाएँ?", cueEnglish: "How do I get there?"),
            p("hi-way-right", "Turn to the right", "आगे से दाईं तरफ मुड़िए", ["दाईं", "तरफ"],
              cue: "बाईं तरफ या दाईं तरफ?", cueEnglish: "Left or right?"),
            p("hi-way-bus", "I go by bus", "मैं रोज़ बस से जाता हूँ", ["बस", "जात"],
              cue: "आप कैसे जाते हैं?", cueEnglish: "How do you go?")
          ],
          beats: [
            b("hi-way-q1", "आप क्या ढूँढ रहे हैं?", "What are you looking for?", ["स्टेशन", "कहाँ"], "रेलवे स्टेशन कहाँ है?",
              context: "Two market lanes cross by a banyan tree.",
              nudge: "Ask where the railway station is.",
              rephrase: "रेलवे स्टेशन कहाँ है?"),
            b("hi-way-q2", "बाईं तरफ या दाईं तरफ जाना है?", "Left or right?", ["दाईं", "सीधे"], "आगे से दाईं तरफ मुड़िए",
              context: "Priya points down the street.",
              nudge: "Say right or straight ahead.",
              rephrase: "दाईं तरफ or सीधे जाइए।"),
            b("hi-way-q3", "आप घर बस से जाते हैं?", "Do you take the bus home?", ["बस", "जात"], "मैं रोज़ बस से जाता हूँ",
              context: "A yellow city bus pulls up.",
              nudge: "Say you go by bus.",
              rephrase: "हाँ, मैं बस से जाता/जाती हूँ।")
          ]),

        // MARK: - Stage 2 · 102 Daily life
        t("hi-home", "Home & shelter", "🏠", unit: .foundation, stage: .dailyLife, scene: "home_room",
          situation: "Setting up your quiet rented room",
          tensePlain: "यह मेरा कमरा है। मुझे शांत जगह चाहिए। खिड़की खुली है। यहाँ मन लगता है।",
          phrases: [
            p("hi-home-room", "This is my room", "यह मेरा छोटा कमरा है", ["मेरा", "कमरा"],
              cue: "आप कहाँ रहते हैं?", cueEnglish: "Where do you stay?"),
            p("hi-home-need", "I need a quiet place", "मुझे एक शांत जगह चाहिए", ["शांत", "चाहिए"],
              cue: "आपको क्या चाहिए?", cueEnglish: "What do you need?"),
            p("hi-home-win", "The window is open", "कमरे की खिड़की खुली है", ["खिड़की", "खुली"],
              cue: "क्या अंदर हवा आती है?", cueEnglish: "Does air come inside?"),
            p("hi-home-peace", "I feel peaceful here", "मुझे यहाँ बहुत सुकून मिलता है", ["सुकून", "मिलता"],
              cue: "आपको यहाँ कैसा लगता है?", cueEnglish: "How does it feel here?")
          ],
          beats: [
            b("hi-home-q1", "आपका नया कमरा कैसा है?", "How is your new room?", ["कमरा", "सुकून"], "यह मेरा छोटा कमरा है",
              context: "Priya stops by upstairs with sweet mango.",
              nudge: "Show your room or say it feels peaceful.",
              rephrase: "यह मेरा छोटा कमरा है।"),
            b("hi-home-q2", "आपको अभी क्या चाहिए?", "What do you still need?", ["शांत", "चाहिए"], "मुझे एक शांत जगह चाहिए",
              context: "Traffic hums far below.",
              nudge: "Use मुझे… चाहिए.",
              rephrase: "मुझे एक शांत जगह चाहिए।"),
            b("hi-home-q3", "अब यहाँ रहकर कैसा लग रहा है?", "How does living here feel now?", ["सुकून", "खिड़की"], "मुझे यहाँ बहुत सुकून मिलता है",
              context: "Cool air drifts through the curtains.",
              nudge: "Say you find peace here.",
              rephrase: "मुझे यहाँ सुकून मिलता है।")
          ]),

        t("hi-work", "Work and study", "💼", unit: .foundation, stage: .dailyLife, scene: "scene_cafe",
          situation: "Talking about work, study, and weekdays",
          tensePlain: "मैं काम करता हूँ। मैं पढ़ता हूँ। मैं दोनों करता हूँ। आप क्या करती हैं?",
          phrases: [
            p("hi-work-work", "I work every day", "मैं एक दफ्तर में काम करता हूँ", ["काम", "करत"],
              cue: "आप क्या काम करते हैं?", cueEnglish: "What work do you do?"),
            p("hi-work-study", "I study Hindi", "मैं रोज़ हिंदी पढ़ता हूँ", ["हिंदी", "पढ़त"],
              cue: "आप क्या पढ़ते हैं?", cueEnglish: "What do you study?"),
            p("hi-work-both", "I work and study", "मैं काम और पढ़ाई दोनों करता हूँ", ["काम", "पढ़ाई"],
              cue: "काम करते हैं या पढ़ाई?", cueEnglish: "Do you work or study?"),
            p("hi-work-what", "What do you do?", "प्रिया जी, आप क्या करती हैं?", ["क्या", "करती"],
              cueEnglish: "Ask what Priya does.")
          ],
          beats: [
            b("hi-work-q1", "आप पूरे हफ्ते क्या करते हैं?", "What do you do all week?", ["काम", "पढ़त", "पढ़ाई"], "मैं एक दफ्तर में काम करता हूँ",
              context: "Sharing samosas and tea at dusk.",
              nudge: "Say if you work, study, or both.",
              rephrase: "मैं काम करता/करती हूँ।"),
            b("hi-work-q2", "आप काम करते हैं या पढ़ाई भी?", "Do you work or study too?", ["काम", "पढ़ाई"], "मैं काम और पढ़ाई दोनों करता हूँ",
              context: "Books peek out of your backpack.",
              nudge: "Say you do both.",
              rephrase: "मैं काम और पढ़ाई दोनों करता/करती हूँ।"),
            b("hi-work-q3", "मेरे बारे में नहीं पूछेंगे?", "Won't you ask about me?", ["क्या", "करती"], "प्रिया जी, आप क्या करती हैं?",
              context: "Priya smiles across the table.",
              nudge: "Ask what she does.",
              rephrase: "आप क्या करती हैं?")
          ]),

        t("hi-past", "Yesterday", "📖", unit: .foundation, stage: .dailyLife, scene: "scene_terrace",
          situation: "Telling Priya what happened yesterday",
          tensePlain: "कल मैंने काम किया। मैं थक गया था। मैं पार्क गया। दिन अच्छा था।",
          phrases: [
            p("hi-past-work", "Yesterday I worked", "कल मैंने देर तक काम किया", ["कल", "किया"],
              cue: "कल आपने क्या किया?", cueEnglish: "What did you do yesterday?"),
            p("hi-past-tired", "I got very tired", "शाम तक मैं बहुत थक गया था", ["थक", "था"],
              cue: "कल शाम कैसे थे?", cueEnglish: "How were you last evening?"),
            p("hi-past-park", "I went to the park", "सुबह मैं टहलने पार्क गया", ["पार्क", "गय"],
              cue: "कल कहाँ गए थे?", cueEnglish: "Where did you go yesterday?"),
            p("hi-past-good", "It was a good day", "कल का दिन बहुत अच्छा था", ["दिन", "अच्छा"],
              cue: "कल कैसा दिन था?", cueEnglish: "How was yesterday?")
          ],
          beats: [
            b("hi-past-q1", "कल आपने क्या किया?", "What did you do yesterday?", ["किया", "पार्क", "गय"], "कल मैंने देर तक काम किया",
              context: "Catching up over morning tea.",
              nudge: "Mention working or going to the park yesterday.",
              rephrase: "कल मैंने काम किया or मैं पार्क गया/गई।"),
            b("hi-past-q2", "शाम को बहुत थक गए थे?", "Were you very tired by evening?", ["थक"], "शाम तक मैं बहुत थक गया था",
              context: "You worked past sundown.",
              nudge: "Say you were tired.",
              rephrase: "हाँ, मैं बहुत थक गया था / थक गई थी।"),
            b("hi-past-q3", "कुल मिलाकर दिन कैसा रहा?", "Overall how was the day?", ["दिन", "अच्छा"], "कल का दिन बहुत अच्छा था",
              context: "She waits for your takeaway.",
              nudge: "Say the day was good.",
              rephrase: "दिन बहुत अच्छा था।")
          ]),

        t("hi-family", "Family", "🏡", unit: .families, stage: .dailyLife, scene: "scene_cabin",
          situation: "Talking about brothers, sisters, and parents",
          tensePlain: "मेरे दो भाई-बहन हैं। माता-पिता दूर रहते हैं। मुझे परिवार की याद आती है।",
          phrases: [
            p("hi-fam-sib", "I have two siblings", "मेरे दो छोटे भाई-बहन हैं", ["दो", "भाई"],
              cue: "आपके कितने भाई-बहन हैं?", cueEnglish: "How many siblings do you have?"),
            p("hi-fam-par", "My parents live far away", "मेरे माता-पिता बहुत दूर रहते हैं", ["माता", "दूर"],
              cue: "माता-पिता कहाँ रहते हैं?", cueEnglish: "Where do your parents live?"),
            p("hi-fam-mom", "I call my mother often", "मैं अपनी माँ से रोज़ बात करता हूँ", ["माँ", "बात"],
              cue: "माँ से बात होती है?", cueEnglish: "Do you talk to mom?"),
            p("hi-fam-miss", "I miss my family", "मुझे अपने परिवार की याद आती है", ["परिवार", "याद"],
              cue: "क्या परिवार की याद आती है?", cueEnglish: "Do you miss family?")
          ],
          beats: [
            b("hi-fam-q1", "आपके कितने भाई-बहन हैं?", "How many siblings do you have?", ["भाई"], "मेरे दो छोटे भाई-बहन हैं",
              context: "Looking at family photos on your phone.",
              nudge: "Mention your brothers or sisters.",
              rephrase: "मेरे दो भाई-बहन हैं।"),
            b("hi-fam-q2", "आपके माता-पिता कहाँ रहते हैं?", "Where do your parents live?", ["माता", "दूर"], "मेरे माता-पिता बहुत दूर रहते हैं",
              context: "Priya pours another cup of tea.",
              nudge: "Say they live far away.",
              rephrase: "मेरे माता-पिता दूर रहते हैं।"),
            b("hi-fam-q3", "क्या घर की याद आती है?", "Do you miss home?", ["परिवार", "याद", "माँ"], "मुझे अपने परिवार की याद आती है",
              context: "Evening bells chime from down the lane.",
              nudge: "Say you miss your family.",
              rephrase: "हाँ, मुझे परिवार की याद आती है।")
          ]),

        t("hi-friends", "Friends and plans", "🎉", unit: .contemporary, stage: .dailyLife, scene: "scene_plaza",
          situation: "Making weekend plans with friends in town",
          tensePlain: "यहाँ अच्छे दोस्त हैं। मुझे खाना बनाना पसंद है। आज शाम बाहर चलेंगे।",
          phrases: [
            p("hi-fr-friends", "I have good friends here", "यहाँ मेरे कुछ अच्छे दोस्त बन गए हैं", ["अच्छे", "दोस्त"],
              cue: "यहाँ दोस्त बने?", cueEnglish: "Made friends here yet?"),
            p("hi-fr-like", "I love reading and cooking", "मुझे पढ़ना और खाना बनाना पसंद है", ["बनाना", "पसंद"],
              cue: "आपको खाली समय में क्या पसंद है?", cueEnglish: "What do you enjoy in free time?"),
            p("hi-fr-wknd", "On weekends I rest peacefully", "रविवार को मैं आराम से घर में रहता हूँ", ["आराम", "रविवार"],
              cue: "वीकेंड पर क्या करते हैं?", cueEnglish: "What do you do weekends?"),
            p("hi-fr-tonight", "We'll go out tonight", "आज शाम हम सब बाहर घूमने चलेंगे", ["शाम", "चलेंगे"],
              cue: "आज शाम बाहर चलें?", cueEnglish: "Shall we go out tonight?")
          ],
          beats: [
            b("hi-fr-q1", "क्या यहाँ आपके अच्छे दोस्त बन गए हैं?", "Have you made good friends here?", ["दोस्त"], "यहाँ मेरे कुछ अच्छे दोस्त बन गए हैं",
              context: "Warm lights glow over the evening bazaar.",
              nudge: "Mention making good friends here.",
              rephrase: "हाँ, यहाँ मेरे अच्छे दोस्त हैं।"),
            b("hi-fr-q2", "छुट्टी के दिन आपको क्या करना पसंद है?", "What do you like doing on days off?", ["पसंद", "आराम", "बनाना"], "मुझे पढ़ना और खाना बनाना पसंद है",
              context: "Priya suggests cooking together.",
              nudge: "Say you like cooking/reading or resting.",
              rephrase: "मुझे पढ़ना और खाना बनाना पसंद है।"),
            b("hi-fr-q3", "आज शाम सब साथ बाहर चलें?", "Shall we all go out tonight?", ["शाम", "चलेंगे"], "आज शाम हम सब बाहर घूमने चलेंगे",
              context: "Friends call from the street corner.",
              nudge: "Confirm plans for this evening.",
              rephrase: "हाँ, आज शाम बाहर चलेंगे।")
          ]),

        // MARK: - Stage 3 · 201 Community & Identity
        t("hi-city", "Town or city", "🏙️", unit: .families, stage: .community, scene: "scene_plaza",
          situation: "Comparing fast cities with warm small neighborhoods",
          tensePlain: "बड़ा शहर तेज़ है। मेरा कस्बा शांत है। यहाँ सब एक-दूसरे को जानते हैं।",
          phrases: [
            p("hi-city-big", "Big cities move fast", "बड़े शहरों में जीवन बहुत तेज़ है", ["शहरों", "तेज़"],
              cue: "बड़ा शहर कैसा लगता है?", cueEnglish: "How do big cities feel?"),
            p("hi-city-quiet", "My hometown is calm", "मेरा छोटा शहर बहुत शांत है", ["छोटा", "शांत"],
              cue: "आपका शहर कैसा है?", cueEnglish: "What's your hometown like?"),
            p("hi-city-know", "Here neighbors all know each other", "यहाँ मोहल्ले में सब एक-दूसरे को जानते हैं", ["सब", "जानते"],
              cue: "यहाँ के लोग कैसे हैं?", cueEnglish: "What are neighbors like here?"),
            p("hi-city-traff", "Morning traffic gets crowded", "सुबह सड़क पर काफी भीड़ रहती है", ["सड़क", "भीड़"],
              cue: "रास्ते कैसे रहते हैं?", cueEnglish: "How are the roads?")
          ],
          beats: [
            b("hi-city-q1", "बड़े शहर और छोटे शहर में क्या फर्क है?", "What's the difference between big cities and small towns?", ["शांत", "तेज़", "छोट"], "मेरा छोटा शहर बहुत शांत है",
              context: "Auto-rickshaws weave down the market street.",
              nudge: "Compare quiet hometown and fast cities.",
              rephrase: "मेरा छोटा शहर शांत है।"),
            b("hi-city-q2", "क्या मोहल्ले में सब लोग मिलते-जुलते हैं?", "Do neighbors know one another here?", ["जानते", "सब"], "यहाँ मोहल्ले में सब एक-दूसरे को जानते हैं",
              context: "The grocer waves from across the lane.",
              nudge: "Say everyone knows each other here.",
              rephrase: "हाँ, यहाँ सब एक-दूसरे को जानते हैं।"),
            b("hi-city-q3", "सुबह ऑफिस जाते समय सड़क कैसी रहती है?", "How's the road during morning commute?", ["भीड़", "सड़क"], "सुबह सड़क पर काफी भीड़ रहती है",
              context: "Scooters honk softly by the crossing.",
              nudge: "Mention morning traffic crowd.",
              rephrase: "सुबह सड़क पर भीड़ रहती है।")
          ]),

        t("hi-childhood", "Growing up", "🧸", unit: .families, stage: .community, scene: "scene_cabin",
          situation: "Childhood memories, grandma's kitchen, and playing outdoors",
          tensePlain: "बचपन में हम बाहर खेलते थे। दादी हमेशा खाना बनाती थीं। हम खुश रहते थे।",
          phrases: [
            p("hi-ch-young", "In childhood I played outside", "बचपन में हम रोज़ बाहर खेलते थे", ["बचपन", "खेलते"],
              cue: "बचपन में आप क्या करते थे?", cueEnglish: "What did you do as a child?"),
            p("hi-ch-dadi", "Grandma always made warm bread", "दादी हमेशा ताज़ी रोटियाँ बनाती थीं", ["दादी", "रोटियाँ"],
              cue: "घर में कौन पकाता था?", cueEnglish: "Who cooked at home?"),
            p("hi-ch-sum", "Summer evenings lasted long", "गर्मियों की शाम आँगन में बीतती थी", ["गर्मियों", "आँगन"],
              cue: "गर्मियों में क्या करते थे?", cueEnglish: "What did you do in summer?"),
            p("hi-ch-happy", "We were happy with little", "कम चीज़ों में भी हम बहुत खुश थे", ["बहुत", "खुश"],
              cue: "बचपन कैसा था?", cueEnglish: "How was childhood?")
          ],
          beats: [
            b("hi-ch-q1", "बचपन में आप दोस्तों के साथ क्या करते थे?", "What did you do with friends growing up?", ["बचपन", "खेलते", "आँगन"], "बचपन में हम रोज़ बाहर खेलते थे",
              context: "Sharing tea in the cool evening breeze.",
              nudge: "Use past habitual खेलते थे.",
              rephrase: "बचपन में हम बाहर खेलते थे।"),
            b("hi-ch-q2", "आपके घर में सबसे अच्छा खाना कौन बनाता था?", "Who made the best food at home?", ["दादी", "रोटियाँ"], "दादी हमेशा ताज़ी रोटियाँ बनाती थीं",
              context: "Fresh cardamom tea steams in clay cups.",
              nudge: "Mention grandma cooking.",
              rephrase: "दादी हमेशा रोटियाँ बनाती थीं।"),
            b("hi-ch-q3", "वे दिन कैसे थे?", "How were those days?", ["खुश"], "कम चीज़ों में भी हम बहुत खुश थे",
              context: "Priya smiles remembering her childhood.",
              nudge: "Say you were happy.",
              rephrase: "हम बहुत खुश थे।")
          ]),

        t("hi-community", "Helping out", "🤝", unit: .families, stage: .community, scene: "scene_stall",
          situation: "Volunteering together in the neighborhood park",
          tensePlain: "हम मोहल्ले में मदद करते हैं। सब मिलकर पार्क साफ करते हैं। साथ काम आसान होता है।",
          phrases: [
            p("hi-com-help", "I help neighbors on weekends", "हम सप्ताहांत में पड़ोसियों की मदद करते हैं", ["पड़ोसियों", "मदद"],
              cue: "आप मोहल्ले में कैसे मदद करते हैं?", cueEnglish: "How do you help neighbors?"),
            p("hi-com-park", "We clean the park together", "सब मिलकर सुबह पार्क साफ करते हैं", ["पार्क", "साफ"],
              cue: "शनिवार को क्या करते हैं?", cueEnglish: "What do you do Saturday?"),
            p("hi-com-kids", "I teach kids to read stories", "मैं बच्चों को कहानियाँ पढ़कर सुनाता हूँ", ["बच्चों", "कहानियाँ"],
              cue: "स्कूल में क्या सिखाते हैं?", cueEnglish: "What do you teach at school?"),
            p("hi-com-tog", "Together any work gets lighter", "मिलकर काम करने से सब आसान होता है", ["मिलकर", "आसान"],
              cue: "सब साथ क्यों करते हैं?", cueEnglish: "Why do it together?")
          ],
          beats: [
            b("hi-com-q1", "इस शनिवार आप मोहल्ले में क्या मदद करेंगे?", "How will you help in the neighborhood Saturday?", ["मदद", "पार्क", "साफ"], "सब मिलकर सुबह पार्क साफ करते हैं",
              context: "Neighbors gather near the community garden.",
              nudge: "Mention helping neighbors or cleaning the park.",
              rephrase: "हम पार्क साफ करते हैं।"),
            b("hi-com-q2", "पुस्तकालय में बच्चों के साथ क्या करते हैं?", "What do you do with kids at the library?", ["बच्चों", "कहानियाँ"], "मैं बच्चों को कहानियाँ पढ़कर सुनाता हूँ",
              context: "Children sit on mats under the trees.",
              nudge: "Say you read stories to children.",
              rephrase: "मैं बच्चों को कहानियाँ सुनाता/सुनाती हूँ।"),
            b("hi-com-q3", "क्या सब मिलकर यह पूरा कर लेंगे?", "Will everyone finish it together?", ["मिलकर", "आसान"], "मिलकर काम करने से सब आसान होता है",
              context: "Baskets of leaves are almost cleared.",
              nudge: "Say working together makes it easy.",
              rephrase: "मिलकर काम आसान होता है।")
          ]),

        t("hi-roots", "Where you're from", "🕊️", unit: .identities, stage: .community, scene: "loc_church",
          situation: "Home languages, roots, and belonging across cultures",
          tensePlain: "घर में दो भाषाएँ बोली जाती हैं। मुझे अपनी जड़ों पर गर्व है। भाषा हमें जोड़ती है।",
          phrases: [
            p("hi-roots-lang", "At home we speak two languages", "हमारे घर में दो भाषाएँ बोली जाती हैं", ["दो", "भाषाएँ"],
              cue: "घर में कौन-सी भाषा बोलते हैं?", cueEnglish: "What language do you speak at home?"),
            p("hi-roots-proud", "I am proud of my roots", "मुझे अपनी जड़ों और परिवार पर गर्व है", ["जड़ों", "गर्व"],
              cue: "अपनी संस्कृति के बारे में क्या सोचते हैं?", cueEnglish: "How do you feel about your heritage?"),
            p("hi-roots-two", "Two cultures live inside me", "दो संस्कृतियाँ मेरे जीवन का हिस्सा हैं", ["संस्कृतियाँ", "हिस्सा"],
              cue: "दो दुनियाओं के बीच कैसा लगता है?", cueEnglish: "How is living with two cultures?"),
            p("hi-roots-link", "This language brings us together", "यह भाषा लोगों के दिलों को जोड़ती है", ["भाषा", "जोड़ती"],
              cue: "हिंदी क्यों सीख रहे हैं?", cueEnglish: "Why learn Hindi?")
          ],
          beats: [
            b("hi-roots-q1", "बचपन से घर में कौन-सी भाषा बोली जाती थी?", "What language was spoken at home growing up?", ["दो", "भाषाएँ"], "हमारे घर में दो भाषाएँ बोली जाती हैं",
              context: "Quiet stone steps at dusk.",
              nudge: "Say two languages are spoken at home.",
              rephrase: "घर में दो भाषाएँ बोली जाती हैं।"),
            b("hi-roots-q2", "अपनी जड़ों के बारे में क्या महसूस करते हैं?", "How do you feel about your roots?", ["जड़ों", "गर्व", "संस्कृतियाँ"], "मुझे अपनी जड़ों और परिवार पर गर्व है",
              context: "Priya listens thoughtfully.",
              nudge: "Say you are proud of your roots.",
              rephrase: "मुझे अपनी जड़ों पर गर्व है।"),
            b("hi-roots-q3", "यह भाषा आपकी कैसे मदद करती है?", "How does this language help you?", ["भाषा", "जोड़ती"], "यह भाषा लोगों के दिलों को जोड़ती है",
              context: "Tea cools gently between you.",
              nudge: "Say the language connects people.",
              rephrase: "यह भाषा लोगों को जोड़ती है।")
          ]),

        t("hi-holidays", "Holidays & customs", "🏮", unit: .identities, stage: .community, scene: "scene_sunset",
          situation: "Festivals of light, family feasts, and shared traditions",
          tensePlain: "त्योहार पर पूरा परिवार मिलता है। हम खास मिठाइयाँ बनाते हैं। परंपरा जीवित रहती है।",
          phrases: [
            p("hi-hol-gather", "The whole family comes together", "त्योहार पर पूरा परिवार एक साथ मिलता है", ["परिवार", "मिलता"],
              cue: "आप त्योहार कैसे मनाते हैं?", cueEnglish: "How do you celebrate festivals?"),
            p("hi-hol-food", "We prepare special festive dishes", "हम घर में खास पकवान और मिठाई बनाते हैं", ["खास", "मिठाई"],
              cue: "खाने में क्या बनता है?", cueEnglish: "What special food do you make?"),
            p("hi-hol-trad", "We keep family traditions alive", "हम अपनी पुरानी परंपराओं को जीवित रखते हैं", ["परंपरा", "जीवित"],
              cue: "परंपरा क्यों ज़रूरी है?", cueEnglish: "Why do traditions matter?"),
            p("hi-hol-lamps", "Oil lamps brighten every doorstep", "शाम को हर दरवाज़े पर दीये जलते हैं", ["दीये", "जलते"],
              cue: "शहर कैसा दिखता है?", cueEnglish: "How does town look?")
          ],
          beats: [
            b("hi-hol-q1", "बड़े त्योहारों पर घर में क्या होता है?", "What happens at home during big festivals?", ["परिवार", "मिलता", "दीये"], "त्योहार पर पूरा परिवार एक साथ मिलता है",
              context: "Warm lanterns twinkle along the rooftops.",
              nudge: "Say the whole family gathers.",
              rephrase: "पूरा परिवार एक साथ मिलता है।"),
            b("hi-hol-q2", "त्योहार में रसोई में क्या बनता है?", "What gets cooked in the kitchen?", ["खास", "मिठाई"], "हम घर में खास पकवान और मिठाई बनाते हैं",
              context: "Sweet cardamom fills the bazaar air.",
              nudge: "Mention special dishes and sweets.",
              rephrase: "हम खास पकवान और मिठाई बनाते हैं।"),
            b("hi-hol-q3", "इन रीति-रिवाजों को क्यों बचाकर रखते हैं?", "Why preserve these customs?", ["परंपरा", "जीवित"], "हम अपनी पुरानी परंपराओं को जीवित रखते हैं",
              context: "Lanterns reflect across the pond.",
              nudge: "Say you keep traditions alive.",
              rephrase: "हम परंपराओं को जीवित रखते हैं।")
          ]),

        t("hi-register", "Polite vs casual", "🎩", unit: .identities, stage: .community, scene: "scene_cafe",
          situation: "Choosing respectfully between आप (respectful) and तुम (friendly)",
          tensePlain: "माफ़ कीजिए, क्या आप मदद करेंगे? दोस्तों में तुम ठीक है। सम्मान दिल जीतता है।",
          phrases: [
            p("hi-reg-aap", "Excuse me, could you help me?", "माफ़ कीजिए, क्या आप मेरी मदद करेंगे?", ["माफ़", "मदद"],
              tip: "Use आप with elders, teachers, and strangers.", cue: "बड़ों से कैसे पूछें?", cueEnglish: "How do you ask an elder?"),
            p("hi-reg-wait", "Excuse me, just one moment please", "क्षमा कीजिए, एक मिनट रुकिए", ["एक", "मिनट"],
              cue: "विनम्रता से कैसे रोकें?", cueEnglish: "How to pause someone politely?"),
            p("hi-reg-tum", "With close friends we say tum", "पक्के दोस्तों के साथ हम तुम कहते हैं", ["दोस्तों", "तुम"],
              cue: "दोस्तों के बीच क्या बोलते हैं?", cueEnglish: "What do friends use?"),
            p("hi-reg-kind", "Polite words open every heart", "मीठे और विनम्र बोल सबका दिल जीतते हैं", ["विनम्र", "दिल"],
              cue: "लहज़ा क्यों मायने रखता है?", cueEnglish: "Why does tone matter?")
          ],
          beats: [
            b("hi-reg-q1", "किसी बुज़ुर्ग से रास्ता कैसे पूछेंगे?", "How will you ask an elder for directions?", ["माफ़", "मदद", "मिनट"], "माफ़ कीजिए, क्या आप मेरी मदद करेंगे?",
              context: "An older shopkeeper sorts spices out front.",
              nudge: "Use polite आप and माफ़ कीजिए.",
              rephrase: "माफ़ कीजिए, क्या आप मदद करेंगे?"),
            b("hi-reg-q2", "क्या दोस्तों से भी हमेशा आप कहना ज़रूरी है?", "Do you always need aap with close friends too?", ["दोस्तों", "तुम"], "पक्के दोस्तों के साथ हम तुम कहते हैं",
              context: "Priya grins at your extra-formal grammar.",
              nudge: "Say close friends use तुम.",
              rephrase: "दोस्तों के साथ तुम कहते हैं।"),
            b("hi-reg-q3", "विनम्र बोलने से क्या बदलता है?", "What changes when we speak politely?", ["विनम्र", "दिल"], "मीठे और विनम्र बोल सबका दिल जीतते हैं",
              context: "The shopkeeper hands you extra ginger.",
              nudge: "Say polite words win hearts.",
              rephrase: "विनम्र बोल सबका दिल जीतते हैं।")
          ]),

        // MARK: - Stage 4 · 301 Ideas & Culture
        t("hi-art", "Art & music", "🎨", unit: .beauty, stage: .culture, scene: "scene_plaza",
          situation: "Classical music, street art, and emotional expression",
          tensePlain: "यह गीत मन को छूता है। कला कहानी कहती है। संगीत पीढ़ियों को जोड़ता है।",
          phrases: [
            p("hi-art-song", "This song touches the heart", "यह गीत सीधे मन को छू जाता है", ["गीत", "मन"],
              cue: "यह गाना सुनकर कैसा लगा?", cueEnglish: "How did this song feel?"),
            p("hi-art-story", "Every painting tells a living story", "हर चित्र एक सच्ची कहानी कहता है", ["चित्र", "कहानी"],
              cue: "दीवार की कला क्या बताती है?", cueEnglish: "What does the wall art show?"),
            p("hi-art-gal", "I love quiet art spaces", "मुझे छोटी कला दीर्घाएँ देखना पसंद है", ["कला", "पसंद"],
              cue: "क्या आप प्रदर्शनी देखने जाते हैं?", cueEnglish: "Do you visit exhibits?"),
            p("hi-art-gen", "Music brings every age together", "संगीत हर पीढ़ी के लोगों को पास लाता है", ["संगीत", "पीढ़ी"],
              cue: "संगीत की ताकत क्या है?", cueEnglish: "What is music's strength?")
          ],
          beats: [
            b("hi-art-q1", "इस भित्ति चित्र में आपको क्या खास लगा?", "What stood out to you in this mural?", ["चित्र", "कहानी"], "हर चित्र एक सच्ची कहानी कहता है",
              context: "Bright folk motifs cover the square wall.",
              nudge: "Say art tells a true story.",
              rephrase: "हर चित्र एक कहानी कहता है।"),
            b("hi-art-q2", "बाँसुरी की धुन सुनकर कैसा लगा?", "How did hearing that flute melody feel?", ["गीत", "मन"], "यह गीत सीधे मन को छू जाता है",
              context: "Someone plays classical bamboo flute nearby.",
              nudge: "Say the music touches your heart.",
              rephrase: "यह गीत मन को छू जाता है।"),
            b("hi-art-q3", "संगीत समाज को कैसे जोड़ता है?", "How does music connect society?", ["संगीत", "पीढ़ी"], "संगीत हर पीढ़ी के लोगों को पास लाता है",
              context: "Elders and kids pause together to listen.",
              nudge: "Say music brings generations closer.",
              rephrase: "संगीत हर पीढ़ी को पास लाता है।")
          ]),

        t("hi-design", "Buildings & style", "🏛️", unit: .beauty, stage: .culture, scene: "loc_church",
          situation: "Carved sandstone arches beside modern city glass",
          tensePlain: "पुरानी इमारतों में आत्मा है। नया डिज़ाइन ऊर्जा बचाता है। पहनावा पहचान दिखाता है।",
          phrases: [
            p("hi-des-old", "Old buildings hold deep soul", "पुरानी इमारतों में एक अलग रूह होती है", ["पुरानी", "इमारत"],
              cue: "पुरानी वास्तुकला कैसी लगती है?", cueEnglish: "How does old architecture feel?"),
            p("hi-des-mod", "Modern design saves light and power", "नया डिज़ाइन रोशनी और ऊर्जा बचाता है", ["डिज़ाइन", "ऊर्जा"],
              cue: "आधुनिक इमारतों का फायदा क्या है?", cueEnglish: "What helps in modern design?"),
            p("hi-des-style", "Our style reflects who we are", "हमारा पहनावा हमारे व्यक्तित्व को दिखाता है", ["पहनावा", "व्यक्तित्व"],
              cue: "कपड़ों से क्या पता चलता है?", cueEnglish: "What does clothing express?"),
            p("hi-des-mix", "Old and new work well together", "पुराने और नए का मेल सुंदर लगता है", ["मेल", "सुंदर"],
              cue: "क्या दोनों साथ जँचते हैं?", cueEnglish: "Do both look good together?")
          ],
          beats: [
            b("hi-des-q1", "ये पत्थर की पुरानी हवेलियाँ कैसी लगीं?", "How did you like these old stone mansions?", ["पुरानी", "इमारत"], "पुरानी इमारतों में एक अलग रूह होती है",
              context: "Carved balconies face a sleek metro station.",
              nudge: "Say old buildings have soul.",
              rephrase: "पुरानी इमारतों में अलग रूह होती है।"),
            b("hi-des-q2", "पुराने शहर के बीच नई इमारत कैसी लगती है?", "How does a new building look in the old quarter?", ["मेल", "सुंदर", "डिज़ाइन", "ऊर्जा"], "पुराने और नए का मेल सुंदर लगता है",
              context: "Priya points up at the sunlit glass.",
              nudge: "Mention the blend or saving energy.",
              rephrase: "पुराने और नए का मेल सुंदर लगता है।"),
            b("hi-des-q3", "पसंद के कपड़े हमारे बारे में क्या कहते हैं?", "What do clothes we choose say about us?", ["पहनावा", "व्यक्तित्व"], "हमारा पहनावा हमारे व्यक्तित्व को दिखाता है",
              context: "Walking past handloom fabric shops.",
              nudge: "Say style shows personality.",
              rephrase: "हमारा पहनावा व्यक्तित्व दिखाता है।")
          ]),

        t("hi-tech", "Phones & technology", "📱", unit: .science, stage: .culture, scene: "scene_cafe",
          situation: "Balancing digital convenience with real human attention",
          tensePlain: "फ़ोन उपयोगी है, पर ध्यान भटकाता है। आमने-सामने बात करना सबसे अच्छा है।",
          phrases: [
            p("hi-tech-use", "The phone helps every single day", "स्मार्टफ़ोन रोज़ के काम में बहुत उपयोगी है", ["स्मार्टफ़ोन", "उपयोगी"],
              cue: "क्या फ़ोन मददगार है?", cueEnglish: "Is the phone helpful?"),
            p("hi-tech-dist", "Constant alerts scatter our focus", "लगातार आने वाले संदेश ध्यान भटकाते हैं", ["ध्यान", "भटकाते"],
              cue: "स्क्रीन की समस्या क्या है?", cueEnglish: "What's the problem with screens?"),
            p("hi-tech-off", "I keep my phone away at dinner", "खाना खाते समय मैं फ़ोन दूर रखता हूँ", ["खाना", "दूर"],
              cue: "परिवार के साथ स्क्रीन कैसे रोकते हैं?", cueEnglish: "How do you pause screens with family?"),
            p("hi-tech-talk", "Nothing beats speaking in person", "आमने-सामने की बातचीत की जगह कोई नहीं ले सकता", ["आमने", "बातचीत"],
              cue: "मैसेज बेहतर है या मिलना?", cueEnglish: "Messages or meeting?")
          ],
          beats: [
            b("hi-tech-q1", "सफर में फ़ोन कितना काम आता है?", "How useful is a phone while traveling?", ["फ़ोन", "उपयोगी"], "स्मार्टफ़ोन रोज़ के काम में बहुत उपयोगी है",
              context: "Priya checks a bus map then locks her screen.",
              nudge: "Say the phone is very useful.",
              rephrase: "फ़ोन रोज़ के काम में उपयोगी है।"),
            b("hi-tech-q2", "फ़ोन कब परेशानी बन जाता है?", "When does the phone become a nuisance?", ["ध्यान", "भटकाते", "दूर"], "लगातार आने वाले संदेश ध्यान भटकाते हैं",
              context: "Notifications chime across nearby tables.",
              nudge: "Say alerts distract attention.",
              rephrase: "लगातार संदेश ध्यान भटकाते हैं।"),
            b("hi-tech-q3", "क्या सिर्फ़ चैट करना काफ़ी है?", "Is chatting online alone enough?", ["आमने", "बातचीत"], "आमने-सामने की बातचीत की जगह कोई नहीं ले सकता",
              context: "She pours fresh chai for both of you.",
              nudge: "Say nothing beats talking face to face.",
              rephrase: "आमने-सामने बातचीत सबसे अच्छी है।")
          ]),

        t("hi-science", "Science & health", "🔬", unit: .science, stage: .culture, scene: "loc_classroom",
          situation: "Health science, sleep habits, and verifying facts",
          tensePlain: "वैज्ञानिकों ने नई खोज की है। अच्छी नींद सेहत बचाती है। स्रोत की जाँच करें।",
          phrases: [
            p("hi-sci-found", "Scientists uncovered new evidence", "वैज्ञानिकों ने इस विषय पर नई खोज की है", ["वैज्ञानिक", "खोज"],
              cue: "लेख में क्या लिखा था?", cueEnglish: "What did the article say?"),
            p("hi-sci-sleep", "Good sleep protects our health", "पूरी नींद हमारे स्वास्थ्य की रक्षा करती है", ["नींद", "स्वास्थ्य"],
              cue: "सेहत कैसे अच्छी रखें?", cueEnglish: "How do we stay healthy?"),
            p("hi-sci-check", "Always check the source first", "खबर साझा करने से पहले स्रोत की जाँच करें", ["स्रोत", "जाँच"],
              cue: "क्या हर खबर सच होती है?", cueEnglish: "Is every headline true?"),
            p("hi-sci-tool", "Science guides wiser daily life", "विज्ञान समझदारी से जीवन आसान बनाता है", ["विज्ञान", "जीवन"],
              cue: "विज्ञान कैसे मदद करता है?", cueEnglish: "How does science help?")
          ],
          beats: [
            b("hi-sci-q1", "आज के विज्ञान लेख में क्या नया था?", "What was new in today's science piece?", ["वैज्ञानिक", "खोज"], "वैज्ञानिकों ने इस विषय पर नई खोज की है",
              context: "Morning paper lies folded next to chai.",
              nudge: "Say scientists made a new discovery.",
              rephrase: "वैज्ञानिकों ने नई खोज की है।"),
            b("hi-sci-q2", "डॉक्टर सबसे पहले किस आदत पर ज़ोर देते हैं?", "Which habit do doctors stress most?", ["नींद", "स्वास्थ्य"], "पूरी नींद हमारे स्वास्थ्य की रक्षा करती है",
              context: "Discussing busy work and study weeks.",
              nudge: "Mention full sleep protecting health.",
              rephrase: "पूरी नींद स्वास्थ्य की रक्षा करती है।"),
            b("hi-sci-q3", "क्या ऑनलाइन हर बात पर भरोसा कर लें?", "Should we trust everything online?", ["स्रोत", "जाँच"], "खबर साझा करने से पहले स्रोत की जाँच करें",
              context: "Priya glances skeptically at a forwarded clip.",
              nudge: "Say check the source first.",
              rephrase: "पहले स्रोत की जाँच करें।")
          ]),

        t("hi-change", "Daily life & change", "⏳", unit: .contemporary, stage: .culture, scene: "loc_overlook",
          situation: "Reflecting on slower times, faster days, and balance",
          tensePlain: "पहले ज़िंदगी धीमी थी। आज सब कुछ तेज़ी से बदलता है। संतुलन ज़रूरी है।",
          phrases: [
            p("hi-chg-old", "Before screens life felt calmer", "पहले के समय में जीवन अधिक शांत था", ["पहले", "शांत"],
              cue: "पहले की दिनचर्या कैसी थी?", cueEnglish: "How was routine back then?"),
            p("hi-chg-fast", "Today everything changes fast", "आज के दौर में सब कुछ तेज़ी से बदलता है", ["तेज़ी", "बदलता"],
              cue: "आजकल क्या बदल गया है?", cueEnglish: "What changed nowadays?"),
            p("hi-chg-habit", "Daily habits build our year", "छोटी-छोटी आदतें पूरा साल गढ़ती हैं", ["आदत", "साल"],
              cue: "बदलाव कैसे आता है?", cueEnglish: "How does lasting change happen?"),
            p("hi-chg-bal", "Balance comes from steady choices", "संतुलन रोज़ के समझदार चुनाव से आता है", ["संतुलन", "चुनाव"],
              cue: "मन की शांति कैसे मिलती है?", cueEnglish: "How do you keep calm?")
          ],
          beats: [
            b("hi-chg-q1", "दस साल पहले रोज़ का जीवन कैसा था?", "How was everyday life ten years ago?", ["पहले", "शांत"], "पहले के समय में जीवन अधिक शांत था",
              context: "City lights shimmer from the hilltop overlook.",
              nudge: "Say life was calmer back then.",
              rephrase: "पहले के समय में जीवन शांत था।"),
            b("hi-chg-q2", "आज सब कुछ इतना तेज़ क्यों लगता है?", "Why does everything feel so fast today?", ["तेज़ी", "बदलता"], "आज के दौर में सब कुछ तेज़ी से बदलता है",
              context: "Trains cross the lit bridge below.",
              nudge: "Say everything changes fast today.",
              rephrase: "आज सब कुछ तेज़ी से बदलता है।"),
            b("hi-chg-q3", "भागदौड़ में संतुलन कैसे बनाएं?", "How do we keep balance in the rush?", ["संतुलन", "चुनाव", "आदत"], "संतुलन रोज़ के समझदार चुनाव से आता है",
              context: "Priya waits thoughtfully.",
              nudge: "Mention balanced daily choices.",
              rephrase: "संतुलन समझदार चुनाव से आता है।")
          ]),

        // MARK: - Stage 5 · 401 Nuance & Argument
        t("hi-planet", "City & planet", "🌍", unit: .global, stage: .debate, scene: "scene_road",
          situation: "Clean water, public transit, and responsibility to future generations",
          tensePlain: "अगर मैं मेयर होता, तो रेल में निवेश करता। हमें पानी बचाना होगा।",
          phrases: [
            p("hi-pl-mayor", "If I were mayor, I'd fund trains", "अगर मैं मेयर होता, तो रेल सेवा बढ़ाता", ["मेयर", "रेल"],
              tip: "अगर मैं… होता/होती तो… expresses counterfactual policy ideas.", cue: "मेयर होते तो क्या करते?", cueEnglish: "What would you do as mayor?"),
            p("hi-pl-water", "We must guard clean water", "हमें साफ पानी और नदियों को बचाना होगा", ["पानी", "बचाना"],
              cue: "सबसे बड़ी प्राथमिकता क्या है?", cueEnglish: "What is top priority?"),
            p("hi-pl-city", "Cities must act with residents", "जब शहर और लोग साथ चलेंगे तभी सुधार होगा", ["शहर", "सुधार"],
              cue: "क्या अकेले बदलाव संभव है?", cueEnglish: "Is individual action enough?"),
            p("hi-pl-kids", "Coming generations depend on us", "आने वाली पीढ़ियाँ हमारे आज पर निर्भर हैं", ["आने", "पीढ़"],
              cue: "हम यह क्यों कर रहे हैं?", cueEnglish: "Why do this now?")
          ],
          beats: [
            b("hi-pl-q1", "अगर आप शहर के मेयर होते, तो पहला कदम क्या होता?", "If you were mayor, what's step one?", ["मेयर", "रेल", "पानी"], "अगर मैं मेयर होता, तो रेल सेवा बढ़ाता",
              context: "Walking beside the busy metro station.",
              nudge: "Use अगर मैं मेयर होता/होती…",
              rephrase: "अगर मैं मेयर होता/होती, तो रेल सेवा बढ़ाता/बढ़ाती।"),
            b("hi-pl-q2", "पर्यावरण के लिए सबसे पहले क्या बचाएँ?", "What must we save first for the environment?", ["पानी", "बचाना"], "हमें साफ पानी और नदियों को बचाना होगा",
              context: "Looking out over the river bridge.",
              nudge: "Say we must save clean water.",
              rephrase: "हमें साफ पानी बचाना होगा।"),
            b("hi-pl-q3", "आज यह कदम उठाना क्यों ज़रूरी है?", "Why take this step today?", ["पीढ़", "आने"], "आने वाली पीढ़ियाँ हमारे आज पर निर्भर हैं",
              context: "Schoolchildren walk past along the path.",
              nudge: "Say coming generations depend on us.",
              rephrase: "आने वाली पीढ़ियाँ हम पर निर्भर हैं।")
          ]),

        t("hi-argue", "Making your case", "⚖️", unit: .global, stage: .debate, scene: "loc_harbor",
          situation: "Weighing perspectives cleanly with transition markers",
          tensePlain: "सबसे पहले… एक तरफ… दूसरी तरफ… उदाहरण के लिए… निष्कर्ष यह है कि…",
          phrases: [
            p("hi-arg-first", "First of all, costs matter", "सबसे पहले, सही लागत देखना ज़रूरी है", ["सबसे", "लागत"],
              cue: "अपना तर्क कैसे शुरू करेंगे?", cueEnglish: "How will you begin your case?"),
            p("hi-arg-sides", "On one hand yes, on the other no", "एक तरफ फायदा है, पर दूसरी तरफ चुनौती है", ["एक", "दूसरी"],
              cue: "क्या इसके दो पहलू हैं?", cueEnglish: "Are there two sides?"),
            p("hi-arg-ex", "For example, look at public buses", "उदाहरण के लिए, सरकारी बस सेवा देखिए", ["उदाहरण", "बस"],
              cue: "कोई ठोस उदाहरण दीजिए?", cueEnglish: "Give a concrete example?"),
            p("hi-arg-end", "In conclusion, balance wins", "निष्कर्ष यह है कि संतुलन सबसे ज़रूरी है", ["निष्कर्ष", "संतुलन"],
              cue: "अंतिम निष्कर्ष क्या है?", cueEnglish: "What is your conclusion?")
          ],
          beats: [
            b("hi-arg-q1", "अपनी बात की शुरुआत किस बिंदु से करेंगे?", "Which point opens your argument?", ["सबसे", "लागत"], "सबसे पहले, सही लागत देखना ज़रूरी है",
              context: "Debating city plans over evening dinner.",
              nudge: "Open with सबसे पहले…",
              rephrase: "सबसे पहले, लागत देखना ज़रूरी है।"),
            b("hi-arg-q2", "क्या दोनों पहलू और एक उदाहरण दे सकते हैं?", "Can you weigh both sides and give an example?", ["एक", "दूसरी", "उदाहरण", "बस"], "उदाहरण के लिए, सरकारी बस सेवा देखिए",
              context: "Priya leans in for your reasoning.",
              nudge: "Use एक तरफ / दूसरी तरफ or उदाहरण के लिए…",
              rephrase: "उदाहरण के लिए, बस सेवा देखिए।"),
            b("hi-arg-q3", "अंत में आपका मुख्य निष्कर्ष क्या है?", "What is your final conclusion?", ["निष्कर्ष", "संतुलन"], "निष्कर्ष यह है कि संतुलन सबसे ज़रूरी है",
              context: "Everyone listens for your summary.",
              nudge: "Finish with निष्कर्ष यह है कि…",
              rephrase: "निष्कर्ष यह है कि संतुलन ज़रूरी है।")
          ])
    ]

    // MARK: - Hindi Rules & Time Machine

    private static let speakerSwapMap: [(masc: String, fem: String)] = [
        ("थका", "थकी"),
        ("घबराया", "घबराई"),
        ("गया", "गई"),
        ("आया", "आई"),
        ("करता", "करती"),
        ("पढ़ता", "पढ़ती"),
        ("जाता", "जाती"),
        ("रहा", "रही"),
        ("रहता", "रहती"),
        ("रखता", "रखती"),
        ("सुनाता", "सुनाती"),
        ("होता", "होती"),
        ("बढ़ाता", "बढ़ाती"),
        ("अच्छा", "अच्छी"),
        ("था", "थी"),
        ("साल का", "साल की")
    ]

    static let rules = LanguageRules(
        optionalWords: ["मैं", "आप", "हम", "तुम", "हाँ", "नहीं", "जी", "भी", "बहुत", "थोड़ा", "आज", "अभी", "यहाँ", "रोज़"],
        polarityWords: ["नहीं", "मत", "कभी नहीं", "कोई नहीं"],
        polite: .init(
            hello: ["नमस्ते", "नमस्कार", "सुप्रभात"],
            please: ["कृपया", "माफ़ कीजिए", "क्षमा कीजिए", "जरा"],
            thanks: ["धन्यवाद", "शुक्रिया"],
            goodbye: ["अलविदा", "फिर मिलेंगे", "नमस्ते", "शुभ रात्रि"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "कल मैंने देर तक काम ___।", cue: "Yesterday (completed)", options: ["किया", "करता हूँ", "करूँगा", "कर रहा हूँ"], answer: "किया", tense: "simple past"),
            TenseItem(id: 2, sentence: "अभी मैं हिंदी किताब ___ हूँ।", cue: "Right now (habit/present)", options: ["पढ़ता", "पढ़ी", "पढूँगा", "पढ़ा था"], answer: "पढ़ता", tense: "present habitual"),
            TenseItem(id: 3, sentence: "कल हम सब मुंबई ___।", cue: "Tomorrow (future)", options: ["जाएँगे", "गए", "जाते हैं", "गए थे"], answer: "जाएँगे", tense: "future"),
            TenseItem(id: 4, sentence: "बचपन में हम रोज़ बाहर ___ थे।", cue: "When young (past habit)", options: ["खेलते", "खेलेंगे", "खेलते हैं", "खेले"], answer: "खेलते", tense: "past habitual"),
            TenseItem(id: 5, sentence: "बाहर अभी बारिश हो ___ है।", cue: "Right now (progressive)", options: ["रही", "रहा", "गई", "होती"], answer: "रही", tense: "present continuous"),
            TenseItem(id: 6, sentence: "शाम को मैं थोड़ा थक ___ था।", cue: "Last evening (past)", options: ["गया", "जाता", "जाऊँगा", "रहा"], answer: "गया", tense: "past compound"),
            TenseItem(id: 7, sentence: "अगर मैं मेयर होता, तो रेल सेवा ___।", cue: "Counterfactual (if I were...)", options: ["बढ़ाता", "बढ़ाया", "बढ़ाऊँगा", "बढ़ता"], answer: "बढ़ाता", tense: "contrafactual conditional"),
            TenseItem(id: 8, sentence: "रोज़ सुबह वह गर्म चाय ___ है।", cue: "Every morning", options: ["पीती", "पी", "पिएगी", "पीती थी"], answer: "पीती", tense: "present habitual"),
            TenseItem(id: 9, sentence: "अगले महीने हम नया घर ___।", cue: "Next month", options: ["देखेंगे", "देखा", "देखते हैं", "देख रहे थे"], answer: "देखेंगे", tense: "future"),
            TenseItem(id: 10, sentence: "दादी हमेशा ताज़ी रोटियाँ ___ थीं।", cue: "Past repeated action", options: ["बनाती", "बनाईं", "बनाएंगी", "बनाती हैं"], answer: "बनाती", tense: "past habitual")
        ],
        sttFold: { $0.replacingOccurrences(of: "\u{093C}", with: "") },
        isGenderSwap: { a, b in
            speakerSwapMap.contains { ($0.masc == a && $0.fem == b) || ($0.fem == a && $0.masc == b) }
        },
        wordSuffixAccepts: { word, token in
            // Compare at unicodeScalar level so Devanagari vowel signs (matras) split cleanly from consonant stems.
            let foldNukta: (String) -> String = { $0.replacingOccurrences(of: "\u{093C}", with: "") }
            let wStr = foldNukta(word)
            let tStr = foldNukta(token)
            if wStr == tStr { return true }
            if (wStr == "गया" || wStr == "गई" || wStr == "गयी" || wStr == "गए") && (tStr == "गय" || tStr == "गया" || tStr == "गई") {
                return true
            }
            let ws = Array(wStr.unicodeScalars)
            let ts = Array(tStr.unicodeScalars)
            if ts.count >= 2, ws.count > ts.count, Array(ws.prefix(ts.count)) == ts {
                let rest = String(String.UnicodeScalarView(ws.dropFirst(ts.count)))
                return [
                    "ा", "ी", "े", "ो", "ों", "ें", "ओं", "एं", "या", "यी", "ई", "ए",
                    "ता", "ती", "ते", "ियां", "ियाँ", "ियों", "ाया", "ायी"
                ].contains(rest)
            }
            if speakerSwapMap.contains(where: { ($0.masc == wStr && $0.fem == tStr) || ($0.fem == wStr && $0.masc == tStr) }) {
                return true
            }
            return false
        },
        speakerRewrite: { text, feminine in
            guard feminine else { return text }
            // Only sentences with मैं as the subject follow the speaker. "कल का दिन अच्छा था" stays masculine for anyone.
            var sentences: [String] = []
            var current = ""
            for char in text {
                current.append(char)
                if "।?!.".contains(char) {
                    sentences.append(current)
                    current = ""
                }
            }
            if !current.isEmpty { sentences.append(current) }
            let firstPerson = "(?<![\\p{L}\\p{M}])मैं(?![\\p{L}\\p{M}])"
            return sentences.map { sentence -> String in
                guard sentence.range(of: firstPerson, options: .regularExpression) != nil else { return sentence }
                var out = sentence
                for (masc, fem) in speakerSwapMap {
                    let pat = "(?<![\\p{L}\\p{M}])" + NSRegularExpression.escapedPattern(for: masc) + "(?![\\p{L}\\p{M}])"
                    guard let regex = try? NSRegularExpression(pattern: pat) else { continue }
                    out = regex.stringByReplacingMatches(in: out, range: NSRange(location: 0, length: (out as NSString).length), withTemplate: fem)
                }
                return out
            }.joined()
        }
    )
}
