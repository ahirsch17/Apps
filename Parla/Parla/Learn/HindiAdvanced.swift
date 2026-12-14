import Foundation

/// Advanced lessons for Hindi, the same 39 lessons the Spanish AP path has, written in Hindi.
/// Each lesson is one area: fam, gram, lang, art, sci, cont, glob or skill. The area decides its unit and stage.
/// Register: आप with Priya, strangers and elders; तुम only with close friends.
enum HindiAdvanced {
    static let topics: [PathTopic] = [
        // MARK: Families and communities (fam)

        t("hi-fam-city", "Town or city", "🏘️",
          "Priya asks where you live and what you prefer",
          "मैं एक बड़े शहर में रहता हूँ। मुझे शांत कस्बा ज़्यादा पसंद है। शहर में बहुत ट्रैफ़िक होता है। कस्बे में सब एक-दूसरे को जानते हैं।",
          [
            p("hi-fam-city-live", "I live in a big city", "मैं एक बड़े शहर में रहता हूँ", ["बड़े", "शहर"],
              tip: "रहता हूँ is the present habitual. Say रहती हूँ if you are a woman.", cue: "आप कहाँ रहते हैं?", cueEnglish: "Where do you live?",
              nudge: "Say मैं एक बड़े शहर में रहता हूँ.", example: "मैं एक छोटे शहर में रहता हूँ"),
            p("hi-fam-city-prefer", "I prefer a quiet town", "मुझे शांत कस्बा ज़्यादा पसंद है", ["शांत", "कस्बा"],
              tip: "मुझे … पसंद है means I like. Add ज़्यादा to say you prefer it.", cue: "आपको शहर ज़्यादा पसंद है या कस्बा?", cueEnglish: "Do you prefer the city or a small town?",
              nudge: "Use मुझे … ज़्यादा पसंद है.", example: "मुझे बड़ा शहर ज़्यादा पसंद है"),
            p("hi-fam-city-traffic", "The city has a lot of traffic", "शहर में बहुत ट्रैफ़िक होता है", ["शहर", "ट्रैफ़िक"],
              tip: "होता है is the habitual present: this is generally so.", cue: "शहर की सबसे बुरी बात क्या है?", cueEnglish: "What is the worst thing about the city?",
              nudge: "Say शहर में बहुत ट्रैफ़िक होता है.", example: "शहर में बहुत शोर होता है"),
            p("hi-fam-city-know", "In a small town everyone knows each other", "कस्बे में सब एक-दूसरे को जानते हैं", ["कस्बे", "जानते"],
              tip: "एक-दूसरे को means each other.", cue: "और छोटे कस्बे में?", cueEnglish: "And in a small town?",
              nudge: "Say कस्बे में सब एक-दूसरे को जानते हैं.", example: "गाँव में सब एक-दूसरे को जानते हैं")
          ],
          [
            b("hi-fam-city-q1", "आप कहाँ रहते हैं?", "Where do you live?", ["बड़े", "शहर"], "मैं एक बड़े शहर में रहता हूँ",
              context: "Priya sets down two cups of chai on the terrace.", nudge: "Say where you live.",
              rephrase: "मैं एक शहर में रहता हूँ।", example: "मैं एक बड़े शहर में रहता हूँ।"),
            b("hi-fam-city-q2", "आपको शहर ज़्यादा पसंद है या कस्बा?", "Do you prefer the city or a small town?", ["शांत"], "मुझे शांत कस्बा ज़्यादा पसंद है",
              context: "She points at the busy road below.", nudge: "Say which one you prefer, with मुझे … पसंद है.",
              rephrase: "मुझे कस्बा पसंद है।", example: "मुझे शांत कस्बा ज़्यादा पसंद है।"),
            b("hi-fam-city-q3", "शहर की सबसे बुरी बात क्या है?", "What is the worst thing about the city?", ["ट्रैफ़िक"], "शहर में बहुत ट्रैफ़िक होता है",
              context: "A rickshaw horn blares in the lane.", nudge: "Name one problem of the city.",
              rephrase: "शहर में ट्रैफ़िक बहुत होता है।", example: "शहर में बहुत ट्रैफ़िक होता है।")
          ]),

        t("hi-fam-childhood", "Growing up", "🧒",
          "Priya asks what your childhood was like",
          "बचपन में मैं गाँव में रहता था। हमारी नानी हर रविवार को खीर बनाती थीं। स्कूल के बाद हम गली में क्रिकेट खेलते थे। उस ज़माने में ज़िंदगी बहुत सादी थी।",
          [
            p("hi-fam-child-village", "As a child I lived in a village", "बचपन में मैं गाँव में रहता था", ["बचपन", "गाँव"],
              tip: "रहता था is the past habitual: used to live. A woman says रहती थी.", cue: "आप बचपन में कहाँ रहते थे?", cueEnglish: "Where did you live as a child?",
              nudge: "Say बचपन में मैं … रहता था.", example: "बचपन में मैं शहर में रहता था"),
            p("hi-fam-child-nani", "Our maternal grandmother made kheer every Sunday", "हमारी नानी हर रविवार को खीर बनाती थीं", ["नानी", "खीर"],
              tip: "नानी is maternal grandmother. बनाती थीं is plural, which shows respect.", cue: "रविवार को घर में कौन ख़ास चीज़ बनाता था?", cueEnglish: "Who made something special at home on Sundays?",
              nudge: "Say हमारी नानी … बनाती थीं.", example: "हमारी दादी हर रविवार को हलवा बनाती थीं"),
            p("hi-fam-child-cricket", "After school we played cricket in the lane", "स्कूल के बाद हम गली में क्रिकेट खेलते थे", ["स्कूल", "क्रिकेट"],
              tip: "…ते थे is the plural past habitual.", cue: "स्कूल के बाद आप क्या करते थे?", cueEnglish: "What did you do after school?",
              nudge: "Say स्कूल के बाद हम … खेलते थे.", example: "स्कूल के बाद हम मैदान में फ़ुटबॉल खेलते थे"),
            p("hi-fam-child-simple", "Life was very simple back then", "उस ज़माने में ज़िंदगी बहुत सादी थी", ["ज़माने", "सादी"],
              tip: "सादी agrees with ज़िंदगी, which is feminine, and so does थी.", cue: "उस ज़माने में ज़िंदगी कैसी थी?", cueEnglish: "What was life like back then?",
              nudge: "Say उस ज़माने में ज़िंदगी … थी.", example: "उस ज़माने में ज़िंदगी बहुत शांत थी")
          ],
          [
            b("hi-fam-child-q1", "आपका बचपन कैसा था?", "What was your childhood like?", ["गाँव", "सादी"], "बचपन में मैं गाँव में रहता था, or उस ज़माने में ज़िंदगी बहुत सादी थी",
              context: "Priya looks at an old photograph of a village.", nudge: "Tell her where you lived or what life was like.",
              rephrase: "मैं गाँव में रहता था।", example: "बचपन में मैं गाँव में रहता था।"),
            b("hi-fam-child-q2", "रविवार को घर में कौन ख़ास चीज़ बनाता था?", "Who made something special at home on Sundays?", ["नानी", "खीर"], "हमारी नानी हर रविवार को खीर बनाती थीं",
              context: "Sweet cardamom drifts from the kitchen.", nudge: "Say who cooked, with बनाती थीं.",
              rephrase: "नानी खीर बनाती थीं।", example: "हमारी नानी हर रविवार को खीर बनाती थीं।"),
            b("hi-fam-child-q3", "स्कूल के बाद आप क्या करते थे?", "What did you do after school?", ["क्रिकेट"], "स्कूल के बाद हम गली में क्रिकेट खेलते थे",
              context: "Children shout from the lane below.", nudge: "Say what you played.",
              rephrase: "हम गली में क्रिकेट खेलते थे।", example: "स्कूल के बाद हम गली में क्रिकेट खेलते थे।")
          ]),

        t("hi-fam-community", "Community", "🤝",
          "Priya asks how you help where you live",
          "मैं मोहल्ले के एक क्लब का सदस्य हूँ। मैं सामुदायिक रसोई में लोगों की मदद करता हूँ। त्योहार पर पड़ोसी मिलकर मेला लगाते हैं। मुझे स्वयंसेवा करना अच्छा लगता है।",
          [
            p("hi-fam-comm-club", "I am a member of a neighborhood club", "मैं मोहल्ले के एक क्लब का सदस्य हूँ", ["मोहल्ले", "सदस्य"],
              tip: "मोहल्ला is a neighborhood. का सदस्य means a member of.", cue: "क्या आप अपने मोहल्ले के लिए कुछ करते हैं?", cueEnglish: "Do you do anything for your neighborhood?",
              nudge: "Say मैं मोहल्ले के एक क्लब का सदस्य हूँ.", example: "मैं पुस्तकालय का सदस्य हूँ"),
            p("hi-fam-comm-kitchen", "I help people at the community kitchen", "मैं सामुदायिक रसोई में लोगों की मदद करता हूँ", ["सामुदायिक", "रसोई"],
              tip: "की मदद करना means to help someone. Use करती हूँ if you are a woman.", cue: "आप मदद कहाँ करते हैं?", cueEnglish: "Where do you help?",
              nudge: "Say मैं सामुदायिक रसोई में … मदद करता हूँ.", example: "मैं स्कूल में बच्चों की मदद करता हूँ"),
            p("hi-fam-comm-fair", "At festivals the neighbors set up a fair together", "त्योहार पर पड़ोसी मिलकर मेला लगाते हैं", ["पड़ोसी", "मेला"],
              tip: "मेला लगाना means to set up a fair. मिलकर means together.", cue: "क्या आपके मोहल्ले में त्योहार पर कुछ होता है?", cueEnglish: "Does anything happen in your neighborhood at festivals?",
              nudge: "Say त्योहार पर पड़ोसी मिलकर … लगाते हैं.", example: "होली पर पड़ोसी मिलकर रंग खेलते हैं"),
            p("hi-fam-comm-volunteer", "I like doing volunteer work", "मुझे स्वयंसेवा करना अच्छा लगता है", ["स्वयंसेवा", "करना"],
              tip: "मुझे … करना अच्छा लगता है means I like doing. It is the same for any speaker.", cue: "क्या आपको स्वयंसेवा पसंद है?", cueEnglish: "Do you like volunteering?",
              nudge: "Say मुझे स्वयंसेवा करना अच्छा लगता है.", example: "मुझे दूसरों की मदद करना अच्छा लगता है")
          ],
          [
            b("hi-fam-comm-q1", "क्या आप अपने मोहल्ले के लिए कुछ करते हैं?", "Do you do anything for your neighborhood?", ["सदस्य", "सामुदायिक"], "मैं मोहल्ले के एक क्लब का सदस्य हूँ, or मैं सामुदायिक रसोई में लोगों की मदद करता हूँ",
              context: "Priya waves at a neighbor across the lane.", nudge: "Say what club or work you are part of.",
              rephrase: "मैं एक क्लब का सदस्य हूँ।", example: "मैं सामुदायिक रसोई में लोगों की मदद करता हूँ।"),
            b("hi-fam-comm-q2", "क्या आपके मोहल्ले में त्योहार पर कुछ होता है?", "Does anything happen in your neighborhood at festivals?", ["मेला"], "त्योहार पर पड़ोसी मिलकर मेला लगाते हैं",
              context: "Colorful flags hang between the balconies.", nudge: "Say the neighbors set up a fair.",
              rephrase: "पड़ोसी मेला लगाते हैं।", example: "हाँ, त्योहार पर पड़ोसी मिलकर मेला लगाते हैं।"),
            b("hi-fam-comm-q3", "क्या आपको स्वयंसेवा पसंद है?", "Do you like volunteering?", ["स्वयंसेवा"], "मुझे स्वयंसेवा करना अच्छा लगता है",
              context: "Priya hands you a flyer for a clean-up day.", nudge: "Say you like doing volunteer work.",
              rephrase: "मुझे स्वयंसेवा पसंद है।", example: "हाँ, मुझे स्वयंसेवा करना अच्छा लगता है।")
          ]),

        t("hi-fam-social", "Social life", "👥",
          "Priya asks how you treat people and what matters socially",
          "हम बड़ों को हाथ जोड़कर नमस्ते करते हैं। दूसरों से विनम्रता से बात करना ज़रूरी है। मेरी अपने पड़ोसियों से अच्छी बनती है। रेलगाड़ी में हम अजनबियों से भी बातें करने लगते हैं।",
          [
            p("hi-fam-social-greet", "We greet elders with folded hands", "हम बड़ों को हाथ जोड़कर नमस्ते करते हैं", ["बड़ों", "नमस्ते"],
              tip: "हाथ जोड़कर means with folded hands. बड़ों is the elders, in the oblique plural.", cue: "आप बड़ों का अभिवादन कैसे करते हैं?", cueEnglish: "How do you greet elders?",
              nudge: "Say हम बड़ों को … नमस्ते करते हैं.", example: "हम बड़ों के पैर छूते हैं"),
            p("hi-fam-social-polite", "It is important to speak politely to others", "दूसरों से विनम्रता से बात करना ज़रूरी है", ["विनम्रता", "ज़रूरी"],
              tip: "…करना ज़रूरी है means it is necessary to…", cue: "आपके लिए क्या ज़रूरी है?", cueEnglish: "What is important to you?",
              nudge: "Say दूसरों से … बात करना ज़रूरी है.", example: "सबका सम्मान करना ज़रूरी है"),
            p("hi-fam-social-neighbors", "I get along well with my neighbors", "मेरी अपने पड़ोसियों से अच्छी बनती है", ["पड़ोसियों", "बनती"],
              tip: "X की Y से बनती है means X gets along with Y. It is the same for any speaker.", cue: "क्या आप अपने पड़ोसियों को जानते हैं?", cueEnglish: "Do you know your neighbors?",
              nudge: "Say मेरी अपने पड़ोसियों से अच्छी बनती है.", example: "मेरी अपने दोस्तों से अच्छी बनती है"),
            p("hi-fam-social-train", "On the train we even start talking to strangers", "रेलगाड़ी में हम अजनबियों से भी बातें करने लगते हैं", ["रेलगाड़ी", "अजनबियों"],
              tip: "…करने लगना means to start doing.", cue: "क्या आप अजनबियों से बात करते हैं?", cueEnglish: "Do you talk to strangers?",
              nudge: "Say रेलगाड़ी में हम अजनबियों से भी … बातें करने लगते हैं.", example: "सफ़र में हम अजनबियों से भी बात करने लगते हैं")
          ],
          [
            b("hi-fam-social-q1", "आप बड़ों का अभिवादन कैसे करते हैं?", "How do you greet elders?", ["नमस्ते"], "हम बड़ों को हाथ जोड़कर नमस्ते करते हैं",
              context: "An elderly neighbor walks past the gate.", nudge: "Say how you greet elders.",
              rephrase: "हम हाथ जोड़कर नमस्ते करते हैं।", example: "हम बड़ों को हाथ जोड़कर नमस्ते करते हैं।"),
            b("hi-fam-social-q2", "आपके लिए क्या ज़रूरी है?", "What is important to you?", ["विनम्रता"], "दूसरों से विनम्रता से बात करना ज़रूरी है",
              context: "Priya thanks the shopkeeper warmly.", nudge: "Say what matters in how we treat people.",
              rephrase: "विनम्रता से बात करना ज़रूरी है।", example: "दूसरों से विनम्रता से बात करना ज़रूरी है।"),
            b("hi-fam-social-q3", "क्या आप अपने पड़ोसियों को जानते हैं?", "Do you know your neighbors?", ["बनती"], "मेरी अपने पड़ोसियों से अच्छी बनती है",
              context: "A neighbor smiles from the balcony.", nudge: "Say you get along well with them.",
              rephrase: "मेरी पड़ोसियों से अच्छी बनती है।", example: "हाँ, मेरी अपने पड़ोसियों से अच्छी बनती है।")
          ]),

        // MARK: Grammar used across the units (gram)

        t("hi-gram-identity", "है and हैं with का, की, के", "🔁",
          "Priya asks who people are and whose things they are",
          "यह मेरे दोस्त का घर है। यह मेरी बहन की किताब है। ये मेरे दादाजी के चश्मे हैं। ये मेरे पिताजी हैं, वे अध्यापक हैं।",
          [
            p("hi-gram-id-house", "This is my friend's house", "यह मेरे दोस्त का घर है", ["दोस्त", "घर"],
              tip: "का agrees with the thing owned. घर is masculine singular, so का.", cue: "यह किसका घर है?", cueEnglish: "Whose house is this?",
              nudge: "Say यह मेरे दोस्त का घर है.", example: "यह मेरे भाई का घर है"),
            p("hi-gram-id-book", "This is my sister's book", "यह मेरी बहन की किताब है", ["बहन", "किताब"],
              tip: "की agrees with a feminine thing owned. किताब is feminine, so की.", cue: "यह किताब किसकी है?", cueEnglish: "Whose book is this?",
              nudge: "Say यह मेरी बहन की किताब है.", example: "यह मेरी माँ की किताब है"),
            p("hi-gram-id-glasses", "These are my grandfather's glasses", "ये मेरे दादाजी के चश्मे हैं", ["दादाजी", "चश्मे"],
              tip: "के goes with masculine plural things owned. Use हैं with a plural subject.", cue: "ये चश्मे किसके हैं?", cueEnglish: "Whose glasses are these?",
              nudge: "Say ये मेरे दादाजी के चश्मे हैं.", example: "ये मेरे भाई के जूते हैं"),
            p("hi-gram-id-father", "This is my father, he is a teacher", "ये मेरे पिताजी हैं, वे अध्यापक हैं", ["पिताजी", "अध्यापक"],
              tip: "For one respected person, use हैं instead of है, and ये or वे instead of यह or वह.", cue: "तस्वीर में ये कौन हैं?", cueEnglish: "Who is this in the photo?",
              nudge: "Say ये मेरे पिताजी हैं, वे … हैं.", example: "ये मेरी माताजी हैं, वे डॉक्टर हैं")
          ],
          [
            b("hi-gram-id-q1", "यह घर किसका है?", "Whose house is this?", ["दोस्त"], "यह मेरे दोस्त का घर है",
              context: "Priya points at a blue house on the lane.", nudge: "Say whose house it is, with का.",
              rephrase: "यह मेरे दोस्त का घर है।", example: "यह मेरे दोस्त का घर है।"),
            b("hi-gram-id-q2", "यह किताब किसकी है?", "Whose book is this?", ["बहन"], "यह मेरी बहन की किताब है",
              context: "A book lies open on the table.", nudge: "Say whose book it is, with की.",
              rephrase: "यह मेरी बहन की किताब है।", example: "यह मेरी बहन की किताब है।"),
            b("hi-gram-id-q3", "ये चश्मे किसके हैं?", "Whose glasses are these?", ["दादाजी"], "ये मेरे दादाजी के चश्मे हैं",
              context: "She holds up a pair of old round glasses.", nudge: "Say whose glasses they are, with के.",
              rephrase: "ये मेरे दादाजी के हैं।", example: "ये मेरे दादाजी के चश्मे हैं।")
          ]),

        t("hi-gram-past", "Past: perfective and था, थी", "🕰️",
          "Priya asks what happened and what it was like",
          "कल मैंने बाज़ार से सब्ज़ियाँ खरीदीं। पिछले साल हम गोवा गए थे। कल का मौसम बहुत सुहावना था। माँ ने दरवाज़ा खोला और मेहमान अंदर आए।",
          [
            p("hi-gram-past-veg", "Yesterday I bought vegetables at the market", "कल मैंने बाज़ार से सब्ज़ियाँ खरीदीं", ["कल", "सब्ज़ियाँ"],
              tip: "With ने the verb agrees with the object, not the speaker. सब्ज़ियाँ is feminine plural, so खरीदीं.", cue: "कल आपने क्या किया?", cueEnglish: "What did you do yesterday?",
              nudge: "Say कल मैंने … खरीदीं.", example: "कल मैंने फल खरीदे"),
            p("hi-gram-past-goa", "Last year we went to Goa", "पिछले साल हम गोवा गए थे", ["पिछले", "गोवा"],
              tip: "गए थे is the remote past. गए is the perfective of जाना and थे is added.", cue: "आप पिछली छुट्टियों में कहाँ गए थे?", cueEnglish: "Where did you go on your last holiday?",
              nudge: "Say पिछले साल हम … गए थे.", example: "पिछले साल हम जयपुर गए थे"),
            p("hi-gram-past-weather", "Yesterday's weather was lovely", "कल का मौसम बहुत सुहावना था", ["मौसम", "सुहावना"],
              tip: "था goes with a masculine singular subject. मौसम is masculine.", cue: "कल मौसम कैसा था?", cueEnglish: "How was the weather yesterday?",
              nudge: "Say कल का मौसम … था.", example: "कल का दिन बहुत अच्छा था"),
            p("hi-gram-past-door", "Mother opened the door and the guests came in", "माँ ने दरवाज़ा खोला और मेहमान अंदर आए", ["दरवाज़ा", "मेहमान"],
              tip: "खोला agrees with दरवाज़ा, the object, because of ने. आए agrees with मेहमान, the subject.", cue: "जब मेहमान पहुँचे, तब माँ ने क्या किया?", cueEnglish: "What did Mother do when the guests arrived?",
              nudge: "Say माँ ने दरवाज़ा खोला और मेहमान अंदर आए.", example: "पिताजी ने खिड़की खोली और हवा अंदर आई")
          ],
          [
            b("hi-gram-past-q1", "कल आपने क्या किया?", "What did you do yesterday?", ["सब्ज़ियाँ"], "कल मैंने बाज़ार से सब्ज़ियाँ खरीदीं",
              context: "Priya sips her tea and looks at you.", nudge: "Say what you did yesterday, with मैंने.",
              rephrase: "मैंने सब्ज़ियाँ खरीदीं।", example: "कल मैंने बाज़ार से सब्ज़ियाँ खरीदीं।"),
            b("hi-gram-past-q2", "पिछली छुट्टियों में आप कहाँ गए थे?", "Where did you go on your last holiday?", ["गोवा"], "पिछले साल हम गोवा गए थे",
              context: "She flips through holiday photos.", nudge: "Say where you went, with गए थे.",
              rephrase: "हम गोवा गए थे।", example: "पिछले साल हम गोवा गए थे।"),
            b("hi-gram-past-q3", "कल मौसम कैसा था?", "How was the weather yesterday?", ["सुहावना"], "कल का मौसम बहुत सुहावना था",
              context: "Sunlight falls across the balcony.", nudge: "Say what the weather was like, with था.",
              rephrase: "कल मौसम सुहावना था।", example: "कल का मौसम बहुत सुहावना था।")
          ]),

        t("hi-gram-pron", "ने, को, से, में and मुझे", "👉",
          "Priya asks what you liked, who you called, and how people talk to you",
          "मुझे यह किताब बहुत पसंद आई। मैंने अपनी बहन को फ़ोन किया। दादी मुझसे हर रोज़ हिंदी में बात करती हैं। मुझको आज थोड़ा आराम चाहिए।",
          [
            p("hi-gram-pron-like", "I really liked this book", "मुझे यह किताब बहुत पसंद आई", ["मुझे", "पसंद"],
              tip: "मुझे means to me. पसंद आना means to be liked by, and it agrees with the book: आई.", cue: "आपको यह किताब कैसी लगी?", cueEnglish: "How did you like this book?",
              nudge: "Say मुझे यह किताब बहुत पसंद आई.", example: "मुझे यह फ़िल्म बहुत पसंद आई"),
            p("hi-gram-pron-call", "I called my sister", "मैंने अपनी बहन को फ़ोन किया", ["बहन", "फ़ोन"],
              tip: "को marks the person you call. मैंने is the subject with ने, and the verb stays किया.", cue: "आपने किसको फ़ोन किया?", cueEnglish: "Who did you call?",
              nudge: "Say मैंने अपनी बहन को फ़ोन किया.", example: "मैंने अपने दोस्त को फ़ोन किया"),
            p("hi-gram-pron-talk", "Grandma talks to me in Hindi every day", "दादी मुझसे हर रोज़ हिंदी में बात करती हैं", ["मुझसे", "हिंदी"],
              tip: "मुझसे is मुझ plus से: with me. में marks the language.", cue: "आपकी दादी आपसे किस भाषा में बात करती हैं?", cueEnglish: "What language does your grandmother speak with you?",
              nudge: "Say दादी मुझसे … हिंदी में बात करती हैं.", example: "नानी मुझसे हर रोज़ फ़ोन पर बात करती हैं"),
            p("hi-gram-pron-need", "I need some rest today", "मुझको आज थोड़ा आराम चाहिए", ["मुझको", "आराम"],
              tip: "मुझको is a fuller form of मुझे. Both mean to me. चाहिए means need or want.", cue: "आपको आज क्या चाहिए?", cueEnglish: "What do you need today?",
              nudge: "Say मुझको आज थोड़ा … चाहिए.", example: "मुझको एक कप चाय चाहिए")
          ],
          [
            b("hi-gram-pron-q1", "आपको यह किताब कैसी लगी?", "How did you like this book?", ["पसंद"], "मुझे यह किताब बहुत पसंद आई",
              context: "Priya hands you a novel she lent you.", nudge: "Say you liked it, with मुझे.",
              rephrase: "मुझे यह बहुत पसंद आई।", example: "मुझे यह किताब बहुत पसंद आई।"),
            b("hi-gram-pron-q2", "कल आपने किसको फ़ोन किया?", "Who did you call yesterday?", ["बहन"], "मैंने अपनी बहन को फ़ोन किया",
              context: "Your phone buzzes on the table.", nudge: "Say whom you called, with को.",
              rephrase: "मैंने बहन को फ़ोन किया।", example: "मैंने अपनी बहन को फ़ोन किया।"),
            b("hi-gram-pron-q3", "आपकी दादी आपसे किस भाषा में बात करती हैं?", "What language does your grandmother speak with you?", ["मुझसे"], "दादी मुझसे हर रोज़ हिंदी में बात करती हैं",
              context: "Priya asks about your family at home.", nudge: "Say she talks to you, with मुझसे.",
              rephrase: "दादी मुझसे हिंदी में बात करती हैं।", example: "दादी मुझसे हर रोज़ हिंदी में बात करती हैं।")
          ]),

        t("hi-gram-pofor", "के लिए and से (because of)", "🎁",
          "Priya asks who a gift is for and why things happened",
          "यह उपहार आपके लिए है। मैं परीक्षा के लिए रोज़ पढ़ता हूँ। भारी बारिश से कई सड़कें बंद हो गईं। थकान से मुझे तुरंत नींद आ गई।",
          [
            p("hi-gram-pofor-gift", "This gift is for you", "यह उपहार आपके लिए है", ["उपहार", "लिए"],
              tip: "के लिए means for. With a pronoun it becomes आपके लिए, मेरे लिए.", cue: "आप यह उपहार किसके लिए लाए हैं?", cueEnglish: "Who did you bring this gift for?",
              nudge: "Say यह उपहार … के लिए है.", example: "यह उपहार मेरी माँ के लिए है"),
            p("hi-gram-pofor-exam", "I study every day for the exam", "मैं परीक्षा के लिए रोज़ पढ़ता हूँ", ["परीक्षा", "लिए"],
              tip: "के लिए can also give a purpose: परीक्षा के लिए means for the exam. A woman says पढ़ती हूँ.", cue: "आप इतनी मेहनत किसलिए करते हैं?", cueEnglish: "What are you working so hard for?",
              nudge: "Say मैं … के लिए रोज़ पढ़ता हूँ.", example: "मैं नौकरी के लिए रोज़ पढ़ता हूँ"),
            p("hi-gram-pofor-rain", "Many roads were closed because of the heavy rain", "भारी बारिश से कई सड़कें बंद हो गईं", ["बारिश", "सड़कें"],
              tip: "से after a noun can mean because of. बारिश से is because of the rain.", cue: "आज शहर में क्या हुआ?", cueEnglish: "What happened in the city today?",
              nudge: "Say भारी बारिश से कई सड़कें … हो गईं.", example: "तूफ़ान से कई पेड़ गिर गए"),
            p("hi-gram-pofor-tired", "Because of tiredness I fell asleep at once", "थकान से मुझे तुरंत नींद आ गई", ["थकान", "नींद"],
              tip: "थकान से is because of tiredness. नींद आना means to feel sleepy or fall asleep.", cue: "कल आप जल्दी क्यों सो गए?", cueEnglish: "Why did you go to sleep early yesterday?",
              nudge: "Say थकान से मुझे तुरंत … आ गई.", example: "ठंड से मुझे बुखार आ गया")
          ],
          [
            b("hi-gram-pofor-q1", "आप यह उपहार किसके लिए लाए हैं?", "Who did you bring this gift for?", ["उपहार"], "यह उपहार आपके लिए है",
              context: "Priya notices the wrapped box in your hands.", nudge: "Say it is for her, with के लिए.",
              rephrase: "यह आपके लिए है।", example: "यह उपहार आपके लिए है।"),
            b("hi-gram-pofor-q2", "आप इतनी मेहनत किसलिए करते हैं?", "What are you working so hard for?", ["परीक्षा"], "मैं परीक्षा के लिए रोज़ पढ़ता हूँ",
              context: "Your desk is covered in notebooks.", nudge: "Say you study for the exam.",
              rephrase: "मैं परीक्षा के लिए पढ़ता हूँ।", example: "मैं परीक्षा के लिए रोज़ पढ़ता हूँ।"),
            b("hi-gram-pofor-q3", "आज शहर में क्या हुआ?", "What happened in the city today?", ["सड़कें"], "भारी बारिश से कई सड़कें बंद हो गईं",
              context: "Rain pours past the window.", nudge: "Give the cause, with से.",
              rephrase: "बारिश से सड़कें बंद हो गईं।", example: "भारी बारिश से कई सड़कें बंद हो गईं।")
          ]),

        t("hi-gram-compare", "Comparing: से ज़्यादा and सबसे", "📊",
          "Priya asks you to compare two places",
          "दिल्ली मेरे कस्बे से ज़्यादा बड़ी है। मुंबई में दिल्ली से कम ठंड पड़ती है। यह हमारे शहर की सबसे पुरानी इमारत है। मेरे लिए सबसे अच्छी जगह मेरा घर है।",
          [
            p("hi-gram-cmp-bigger", "Delhi is bigger than my town", "दिल्ली मेरे कस्बे से ज़्यादा बड़ी है", ["दिल्ली", "ज़्यादा"],
              tip: "X से ज़्यादा means more than X. बड़ी is feminine because दिल्ली is.", cue: "क्या दिल्ली आपके कस्बे से बड़ी है?", cueEnglish: "Is Delhi bigger than your town?",
              nudge: "Say दिल्ली मेरे कस्बे से … बड़ी है.", example: "मेरा शहर दिल्ली से ज़्यादा छोटा है"),
            p("hi-gram-cmp-less", "Mumbai gets less cold than Delhi", "मुंबई में दिल्ली से कम ठंड पड़ती है", ["मुंबई", "कम"],
              tip: "X से कम means less than X. ठंड पड़ना means it gets cold.", cue: "मुंबई में ठंड कैसी होती है?", cueEnglish: "What is the cold like in Mumbai?",
              nudge: "Say मुंबई में दिल्ली से … ठंड पड़ती है.", example: "शिमला में दिल्ली से ज़्यादा ठंड पड़ती है"),
            p("hi-gram-cmp-oldest", "This is the oldest building in our city", "यह हमारे शहर की सबसे पुरानी इमारत है", ["सबसे", "पुरानी"],
              tip: "सबसे plus an adjective makes the superlative: सबसे पुरानी is the oldest. पुरानी agrees with इमारत.", cue: "यह इमारत कैसी है?", cueEnglish: "What is this building like?",
              nudge: "Say यह हमारे शहर की सबसे … इमारत है.", example: "यह हमारे शहर की सबसे ऊँची इमारत है"),
            p("hi-gram-cmp-best", "The best place for me is my home", "मेरे लिए सबसे अच्छी जगह मेरा घर है", ["सबसे", "जगह"],
              tip: "अच्छी agrees with जगह, which is feminine. मेरे लिए means for me.", cue: "आपकी सबसे पसंदीदा जगह कौन-सी है?", cueEnglish: "What is your favorite place?",
              nudge: "Say मेरे लिए सबसे अच्छी जगह … है.", example: "मेरे लिए सबसे अच्छी जगह मेरा गाँव है")
          ],
          [
            b("hi-gram-cmp-q1", "क्या दिल्ली आपके कस्बे से बड़ी है?", "Is Delhi bigger than your town?", ["ज़्यादा"], "दिल्ली मेरे कस्बे से ज़्यादा बड़ी है",
              context: "Priya spreads a map of India on the table.", nudge: "Compare the two with से ज़्यादा.",
              rephrase: "दिल्ली ज़्यादा बड़ी है।", example: "दिल्ली मेरे कस्बे से ज़्यादा बड़ी है।"),
            b("hi-gram-cmp-q2", "मुंबई में ठंड कैसी होती है?", "What is the cold like in Mumbai?", ["कम"], "मुंबई में दिल्ली से कम ठंड पड़ती है",
              context: "She points at the coast on the map.", nudge: "Compare it with Delhi, using कम.",
              rephrase: "मुंबई में कम ठंड पड़ती है।", example: "मुंबई में दिल्ली से कम ठंड पड़ती है।"),
            b("hi-gram-cmp-q3", "आपकी सबसे पसंदीदा जगह कौन-सी है?", "What is your favorite place?", ["घर"], "मेरे लिए सबसे अच्छी जगह मेरा घर है",
              context: "Priya smiles and waits for your answer.", nudge: "Use सबसे to name your favorite place.",
              rephrase: "मेरी सबसे अच्छी जगह मेरा घर है।", example: "मेरे लिए सबसे अच्छी जगह मेरा घर है।")
          ]),

        t("hi-gram-cond", "अगर … तो and होता", "🔀",
          "Priya asks what you would do if things were different",
          "अगर बारिश हुई, तो हम घर पर ही रहेंगे। अगर छुट्टी होती, तो हम पहाड़ों पर जाते। अगर मैं आपके पड़ोस में रहता, तो रोज़ आपसे मिलने जाता। अगर आप रोज़ अभ्यास करेंगे, तो ज़रूर सीख जाएँगे।",
          [
            p("hi-gram-cond-rain", "If it rains, we will stay at home", "अगर बारिश हुई, तो हम घर पर ही रहेंगे", ["अगर", "रहेंगे"],
              tip: "अगर … तो … with a future verb is a real possibility. हुई is the past form used after अगर.", cue: "अगर कल बारिश हुई, तो आप क्या करेंगे?", cueEnglish: "If it rains tomorrow, what will you do?",
              nudge: "Say अगर बारिश हुई, तो हम … रहेंगे.", example: "अगर कल बारिश हुई, तो हम फ़िल्म देखेंगे"),
            p("hi-gram-cond-hills", "If it were a holiday, we would go to the hills", "अगर छुट्टी होती, तो हम पहाड़ों पर जाते", ["छुट्टी", "पहाड़ों"],
              tip: "For an unreal wish use होती or होता in the अगर part and …ते or …ता in the तो part.", cue: "आप छुट्टी में कहाँ जाना चाहेंगे?", cueEnglish: "Where would you like to go on holiday?",
              nudge: "Say अगर छुट्टी होती, तो हम … जाते.", example: "अगर समय होता, तो हम समुद्र पर जाते"),
            p("hi-gram-cond-neighbor", "If I lived in your neighborhood, I would visit you every day", "अगर मैं आपके पड़ोस में रहता, तो रोज़ आपसे मिलने जाता", ["पड़ोस", "मिलने"],
              tip: "Both verbs end in …ता for an unreal condition. A woman says रहती and जाती.", cue: "अगर आप मेरे पड़ोस में रहते, तो क्या करते?", cueEnglish: "If you lived in my neighborhood, what would you do?",
              nudge: "Say अगर मैं आपके पड़ोस में रहता, तो … जाता.", example: "अगर मैं आपके शहर में रहता, तो रोज़ आपसे मिलने जाता"),
            p("hi-gram-cond-practice", "If you practice every day, you will surely learn", "अगर आप रोज़ अभ्यास करेंगे, तो ज़रूर सीख जाएँगे", ["अभ्यास", "सीख"],
              tip: "Use आप and the polite future …एँगे when you advise someone you respect.", cue: "मैं हिंदी कैसे सीखूँ?", cueEnglish: "How can I learn Hindi?",
              nudge: "Say अगर आप रोज़ अभ्यास करेंगे, तो ज़रूर … जाएँगे.", example: "अगर आप रोज़ हिंदी बोलेंगे, तो जल्दी सीख जाएँगे")
          ],
          [
            b("hi-gram-cond-q1", "अगर कल बारिश हुई, तो आप क्या करेंगे?", "If it rains tomorrow, what will you do?", ["रहेंगे"], "अगर बारिश हुई, तो हम घर पर ही रहेंगे",
              context: "Dark clouds gather over the rooftops.", nudge: "Use अगर … तो with a future verb.",
              rephrase: "बारिश हुई, तो हम घर पर रहेंगे।", example: "अगर बारिश हुई, तो हम घर पर ही रहेंगे।"),
            b("hi-gram-cond-q2", "आप छुट्टी में कहाँ जाना चाहेंगे?", "Where would you like to go on holiday?", ["पहाड़ों"], "अगर छुट्टी होती, तो हम पहाड़ों पर जाते",
              context: "Priya looks dreamily at a poster of mountains.", nudge: "Use अगर … होती, तो … जाते.",
              rephrase: "हम पहाड़ों पर जाते।", example: "अगर छुट्टी होती, तो हम पहाड़ों पर जाते।"),
            b("hi-gram-cond-q3", "अगर आप मेरे पड़ोस में रहते, तो क्या करते?", "If you lived in my neighborhood, what would you do?", ["मिलने"], "अगर मैं आपके पड़ोस में रहता, तो रोज़ आपसे मिलने जाता",
              context: "Priya laughs and offers more chai.", nudge: "Use अगर मैं … रहता, तो … जाता.",
              rephrase: "मैं रोज़ आपसे मिलने जाता।", example: "अगर मैं आपके पड़ोस में रहता, तो रोज़ आपसे मिलने जाता।")
          ]),

        t("hi-gram-perfect", "रहा था and the perfect with है", "📝",
          "Priya asks what you were doing and what has happened",
          "जब बारिश शुरू हुई, तब हम बाहर टहल रहे थे। कल रात नौ बजे मैं किताब पढ़ रहा था। मैंने आज हिंदी की नई किताब खरीदी है। बारिश अब रुक गई है।",
          [
            p("hi-gram-perf-walk", "When the rain began, we were out walking", "जब बारिश शुरू हुई, तब हम बाहर टहल रहे थे", ["बारिश", "टहल"],
              tip: "…रहे थे is the past progressive: was or were doing. It agrees with हम.", cue: "जब बारिश शुरू हुई, तब आप क्या कर रहे थे?", cueEnglish: "What were you doing when the rain began?",
              nudge: "Say जब बारिश शुरू हुई, तब हम … रहे थे.", example: "जब बारिश शुरू हुई, तब हम खाना खा रहे थे"),
            p("hi-gram-perf-read", "Last night at nine I was reading a book", "कल रात नौ बजे मैं किताब पढ़ रहा था", ["नौ", "किताब"],
              tip: "…रहा था is for a man and …रही थी is for a woman.", cue: "कल रात नौ बजे आप क्या कर रहे थे?", cueEnglish: "What were you doing last night at nine?",
              nudge: "Say कल रात नौ बजे मैं … पढ़ रहा था.", example: "कल रात मैं टीवी देख रहा था"),
            p("hi-gram-perf-bought", "Today I have bought a new Hindi book", "मैंने आज हिंदी की नई किताब खरीदी है", ["किताब", "खरीदी"],
              tip: "The perfect is the perfective plus है. With ने the verb agrees with the object: किताब is feminine, so खरीदी है.", cue: "आज आपने क्या खरीदा है?", cueEnglish: "What have you bought today?",
              nudge: "Say मैंने आज … किताब खरीदी है.", example: "मैंने आज एक नया फ़ोन खरीदा है"),
            p("hi-gram-perf-stopped", "The rain has stopped now", "बारिश अब रुक गई है", ["बारिश", "रुक"],
              tip: "रुक गई है is the perfect of रुकना: it has stopped and it is still so. गई agrees with बारिश.", cue: "क्या बारिश अब भी हो रही है?", cueEnglish: "Is it still raining now?",
              nudge: "Say बारिश अब … गई है.", example: "ट्रेन अब आ गई है")
          ],
          [
            b("hi-gram-perf-q1", "जब बारिश शुरू हुई, तब आप कहाँ थे?", "Where were you when the rain began?", ["टहल"], "जब बारिश शुरू हुई, तब हम बाहर टहल रहे थे",
              context: "Priya remembers the sudden storm.", nudge: "Say what you were doing, with रहे थे.",
              rephrase: "हम बाहर टहल रहे थे।", example: "जब बारिश शुरू हुई, तब हम बाहर टहल रहे थे।"),
            b("hi-gram-perf-q2", "कल रात नौ बजे आप क्या कर रहे थे?", "What were you doing last night at nine?", ["किताब"], "कल रात नौ बजे मैं किताब पढ़ रहा था",
              context: "She asks about your quiet evening.", nudge: "Use रहा था for what was going on.",
              rephrase: "मैं किताब पढ़ रहा था।", example: "कल रात नौ बजे मैं किताब पढ़ रहा था।"),
            b("hi-gram-perf-q3", "क्या बारिश अब भी हो रही है?", "Is it still raining now?", ["रुक"], "बारिश अब रुक गई है",
              context: "Priya peeks out through the curtain.", nudge: "Say the rain has stopped.",
              rephrase: "अब बारिश रुक गई है।", example: "बारिश अब रुक गई है।")
          ]),

        t("hi-gram-relative", "जो … वह and जहाँ … वहाँ", "🔗",
          "Priya asks about the things and places you mention",
          "जो किताब आपने दी थी, वह मुझे बहुत पसंद आई। जहाँ हम रहते हैं, वहाँ सर्दियाँ बहुत लंबी होती हैं। जो लोग रोज़ मेहनत करते हैं, वे ज़रूर आगे बढ़ते हैं। जहाँ चाह, वहाँ राह।",
          [
            p("hi-gram-rel-book", "I really liked the book you gave me", "जो किताब आपने दी थी, वह मुझे बहुत पसंद आई", ["किताब", "वह"],
              tip: "जो … वह …: the जो clause comes first and वह points back to it.", cue: "वह किताब आपको कैसी लगी?", cueEnglish: "How did you like that book?",
              nudge: "Say जो किताब आपने दी थी, वह मुझे … पसंद आई.", example: "जो फ़िल्म आपने बताई थी, वह मुझे बहुत पसंद आई"),
            p("hi-gram-rel-place", "Where we live, the winters are very long", "जहाँ हम रहते हैं, वहाँ सर्दियाँ बहुत लंबी होती हैं", ["जहाँ", "सर्दियाँ"],
              tip: "जहाँ … वहाँ … means where … there …. It joins a place to a statement about it.", cue: "आप जहाँ रहते हैं, वहाँ का मौसम कैसा है?", cueEnglish: "What is the weather like where you live?",
              nudge: "Say जहाँ हम रहते हैं, वहाँ … होती हैं.", example: "जहाँ हम रहते हैं, वहाँ गर्मियाँ बहुत गर्म होती हैं"),
            p("hi-gram-rel-people", "People who work hard every day surely get ahead", "जो लोग रोज़ मेहनत करते हैं, वे ज़रूर आगे बढ़ते हैं", ["मेहनत", "आगे"],
              tip: "With plural people use वे, not वह: जो लोग … वे ….", cue: "सफलता किसे मिलती है?", cueEnglish: "Who finds success?",
              nudge: "Say जो लोग रोज़ मेहनत करते हैं, वे … आगे बढ़ते हैं.", example: "जो लोग सीखते रहते हैं, वे आगे बढ़ते हैं"),
            p("hi-gram-rel-proverb", "Where there is a will, there is a way", "जहाँ चाह, वहाँ राह", ["चाह", "राह"],
              tip: "A well-known saying. Short sayings drop the verb.", cue: "मुश्किल काम के लिए आप क्या कहते हैं?", cueEnglish: "What do you say about a hard task?",
              nudge: "Say जहाँ चाह, वहाँ राह.", example: "जहाँ चाह, वहाँ राह")
          ],
          [
            b("hi-gram-rel-q1", "वह किताब आपको कैसी लगी?", "How did you like that book?", ["किताब"], "जो किताब आपने दी थी, वह मुझे बहुत पसंद आई",
              context: "Priya asks about the novel she lent you.", nudge: "Use जो … वह.",
              rephrase: "वह किताब मुझे बहुत पसंद आई।", example: "जो किताब आपने दी थी, वह मुझे बहुत पसंद आई।"),
            b("hi-gram-rel-q2", "आप जहाँ रहते हैं, वहाँ का मौसम कैसा है?", "What is the weather like where you live?", ["सर्दियाँ"], "जहाँ हम रहते हैं, वहाँ सर्दियाँ बहुत लंबी होती हैं",
              context: "Priya wraps her shawl a little tighter.", nudge: "Use जहाँ … वहाँ.",
              rephrase: "वहाँ सर्दियाँ बहुत लंबी होती हैं।", example: "जहाँ हम रहते हैं, वहाँ सर्दियाँ बहुत लंबी होती हैं।"),
            b("hi-gram-rel-q3", "सफलता किसे मिलती है?", "Who finds success?", ["मेहनत"], "जो लोग रोज़ मेहनत करते हैं, वे ज़रूर आगे बढ़ते हैं",
              context: "Priya is thinking about her own exams.", nudge: "Say people who work hard, with जो … वे.",
              rephrase: "जो मेहनत करते हैं, वे आगे बढ़ते हैं।", example: "जो लोग रोज़ मेहनत करते हैं, वे ज़रूर आगे बढ़ते हैं।")
          ]),

        t("hi-gram-subj", "शायद and चाहिए", "💭",
          "Priya asks what you think might happen and what people should do",
          "शायद कल बारिश हो। मुझे अब घर जाना चाहिए। आपको रोज़ आठ घंटे सोना चाहिए। शायद वह अभी रास्ते में हो।",
          [
            p("hi-gram-subj-maybe", "Maybe it will rain tomorrow", "शायद कल बारिश हो", ["शायद", "बारिश"],
              tip: "शायद takes the subjunctive: हो, not होगी. It means maybe.", cue: "कल मौसम कैसा रहेगा?", cueEnglish: "What will the weather be like tomorrow?",
              nudge: "Say शायद कल … हो.", example: "शायद कल धूप निकले"),
            p("hi-gram-subj-home", "I should go home now", "मुझे अब घर जाना चाहिए", ["घर", "चाहिए"],
              tip: "मुझे … चाहिए with an infinitive means I should. It is the same for any speaker.", cue: "रात हो गई है। अब आपको क्या करना चाहिए?", cueEnglish: "It is night. What should you do now?",
              nudge: "Say मुझे अब घर … चाहिए.", example: "मुझे अब सो जाना चाहिए"),
            p("hi-gram-subj-sleep", "You should sleep eight hours every day", "आपको रोज़ आठ घंटे सोना चाहिए", ["आठ", "सोना"],
              tip: "आपको … चाहिए is the polite way to advise.", cue: "मुझे रात को नींद नहीं आती। मुझे क्या करना चाहिए?", cueEnglish: "I can't sleep at night. What should I do?",
              nudge: "Say आपको रोज़ आठ घंटे … चाहिए.", example: "आपको रोज़ जल्दी सोना चाहिए"),
            p("hi-gram-subj-road", "Maybe he is on the way now", "शायद वह अभी रास्ते में हो", ["शायद", "रास्ते"],
              tip: "शायद with हो shows you are not sure.", cue: "रोहन अब तक क्यों नहीं आया?", cueEnglish: "Why hasn't Rohan come yet?",
              nudge: "Say शायद वह अभी … में हो.", example: "शायद वह ट्रैफ़िक में फँसा हो")
          ],
          [
            b("hi-gram-subj-q1", "कल मौसम कैसा रहेगा?", "What will the weather be like tomorrow?", ["बारिश"], "शायद कल बारिश हो",
              context: "Priya studies the grey sky.", nudge: "Say maybe, with शायद.",
              rephrase: "शायद बारिश हो।", example: "शायद कल बारिश हो।"),
            b("hi-gram-subj-q2", "रात हो गई है। अब आपको क्या करना चाहिए?", "It is night. What should you do now?", ["घर"], "मुझे अब घर जाना चाहिए",
              context: "The streetlights come on.", nudge: "Say what you should do, with चाहिए.",
              rephrase: "मुझे घर जाना चाहिए।", example: "मुझे अब घर जाना चाहिए।"),
            b("hi-gram-subj-q3", "रोहन अब तक क्यों नहीं आया?", "Why hasn't Rohan come yet?", ["रास्ते"], "शायद वह अभी रास्ते में हो",
              context: "Priya checks her phone for a message.", nudge: "Guess, with शायद.",
              rephrase: "शायद वह रास्ते में हो।", example: "शायद वह अभी रास्ते में हो।")
          ]),

        t("hi-gram-passive", "The passive with जाना", "🪧",
          "Priya asks how things are said, made, and done here",
          "भारत में हिंदी और कई दूसरी भाषाएँ बोली जाती हैं। यह मिठाई दूध और चीनी से बनाई जाती है। ताजमहल सत्रहवीं सदी में बनाया गया था। यहाँ सारा काम हाथ से किया जाता है।",
          [
            p("hi-gram-pass-spoken", "Hindi and many other languages are spoken in India", "भारत में हिंदी और कई दूसरी भाषाएँ बोली जाती हैं", ["भाषाएँ", "बोली"],
              tip: "The passive is the perfective plus जाना: बोली जाती हैं. The verb agrees with भाषाएँ, feminine plural.", cue: "भारत में कौन-सी भाषाएँ बोली जाती हैं?", cueEnglish: "Which languages are spoken in India?",
              nudge: "Say भारत में हिंदी और कई दूसरी … बोली जाती हैं.", example: "यहाँ अंग्रेज़ी भी बोली जाती है"),
            p("hi-gram-pass-sweet", "This sweet is made from milk and sugar", "यह मिठाई दूध और चीनी से बनाई जाती है", ["मिठाई", "बनाई"],
              tip: "बनाई जाती है is the passive of बनाना. से marks what it is made from.", cue: "यह मिठाई किस चीज़ से बनती है?", cueEnglish: "What is this sweet made from?",
              nudge: "Say यह मिठाई … से बनाई जाती है.", example: "यह चाय दूध और अदरक से बनाई जाती है"),
            p("hi-gram-pass-taj", "The Taj Mahal was built in the seventeenth century", "ताजमहल सत्रहवीं सदी में बनाया गया था", ["सत्रहवीं", "बनाया"],
              tip: "बनाया गया था is the past passive: the perfective plus गया plus था. बनाया agrees with ताजमहल, which is masculine.", cue: "ताजमहल कितना पुराना है?", cueEnglish: "How old is the Taj Mahal?",
              nudge: "Say ताजमहल … सदी में बनाया गया था.", example: "लाल किला सत्रहवीं सदी में बनाया गया था"),
            p("hi-gram-pass-hand", "Here all the work is done by hand", "यहाँ सारा काम हाथ से किया जाता है", ["हाथ", "किया"],
              tip: "किया जाता है is the passive of करना. से marks the means: by hand.", cue: "क्या यहाँ मशीनों से काम होता है?", cueEnglish: "Is work done by machines here?",
              nudge: "Say यहाँ सारा काम … से किया जाता है.", example: "यहाँ सारा काम मशीनों से किया जाता है")
          ],
          [
            b("hi-gram-pass-q1", "भारत में कौन-सी भाषाएँ बोली जाती हैं?", "Which languages are spoken in India?", ["हिंदी"], "भारत में हिंदी और कई दूसरी भाषाएँ बोली जाती हैं",
              context: "Priya points at a map with many scripts on it.", nudge: "Say which languages are spoken, with बोली जाती हैं.",
              rephrase: "हिंदी और कई भाषाएँ बोली जाती हैं।", example: "भारत में हिंदी और कई दूसरी भाषाएँ बोली जाती हैं।"),
            b("hi-gram-pass-q2", "यह मिठाई किस चीज़ से बनती है?", "What is this sweet made from?", ["चीनी"], "यह मिठाई दूध और चीनी से बनाई जाती है",
              context: "A tray of sweets sits on the counter.", nudge: "Say what it is made from, with बनाई जाती है.",
              rephrase: "यह दूध और चीनी से बनाई जाती है।", example: "यह मिठाई दूध और चीनी से बनाई जाती है।"),
            b("hi-gram-pass-q3", "ताजमहल कितना पुराना है?", "How old is the Taj Mahal?", ["सत्रहवीं"], "ताजमहल सत्रहवीं सदी में बनाया गया था",
              context: "A postcard of the white marble dome lies on the table.", nudge: "Say when it was built, with बनाया गया था.",
              rephrase: "वह सत्रहवीं सदी में बनाया गया था।", example: "ताजमहल सत्रहवीं सदी में बनाया गया था।")
          ]),

        // MARK: Language and culture (lang)

        t("hi-lang-world", "Hindi in the world", "🌏",
          "Priya asks where Hindi is spoken and where its words come from",
          "हिंदी सिर्फ़ भारत में नहीं, दुनिया के कई देशों में बोली जाती है। हिंदी के बहुत से शब्द संस्कृत से आए हैं। हर इलाक़े में हिंदी का अपना लहजा है। हिंग्लिश हिंदी और अंग्रेज़ी का मिला-जुला रूप है।",
          [
            p("hi-lang-world-spoken", "Hindi is spoken not only in India but in many countries", "हिंदी सिर्फ़ भारत में नहीं, दुनिया के कई देशों में बोली जाती है", ["दुनिया", "देशों"],
              tip: "सिर्फ़ … नहीं, … भी means not only … but also. बोली जाती है is the passive.", cue: "हिंदी कहाँ-कहाँ बोली जाती है?", cueEnglish: "Where is Hindi spoken?",
              nudge: "Say हिंदी सिर्फ़ भारत में नहीं, दुनिया के कई … में बोली जाती है.", example: "हिंदी भारत और नेपाल में बोली जाती है"),
            p("hi-lang-world-sanskrit", "Many Hindi words have come from Sanskrit", "हिंदी के बहुत से शब्द संस्कृत से आए हैं", ["शब्द", "संस्कृत"],
              tip: "से आए हैं means have come from. आए agrees with शब्द, masculine plural.", cue: "हिंदी के शब्द कहाँ से आए हैं?", cueEnglish: "Where have Hindi words come from?",
              nudge: "Say हिंदी के बहुत से शब्द … से आए हैं.", example: "कई शब्द फ़ारसी से आए हैं"),
            p("hi-lang-world-accent", "Every region has its own accent of Hindi", "हर इलाक़े में हिंदी का अपना लहजा है", ["इलाक़े", "लहजा"],
              tip: "लहजा means accent or manner of speaking. अपना means one's own.", cue: "क्या हर जगह एक जैसी हिंदी बोली जाती है?", cueEnglish: "Is the same Hindi spoken everywhere?",
              nudge: "Say हर इलाक़े में हिंदी का अपना … है.", example: "हर शहर में लोगों का अपना लहजा है"),
            p("hi-lang-world-hinglish", "Hinglish is a mixed form of Hindi and English", "हिंग्लिश हिंदी और अंग्रेज़ी का मिला-जुला रूप है", ["हिंग्लिश", "अंग्रेज़ी"],
              tip: "मिला-जुला means mixed. रूप means form.", cue: "क्या आप हिंग्लिश बोलते हैं?", cueEnglish: "Do you speak Hinglish?",
              nudge: "Say हिंग्लिश हिंदी और … का मिला-जुला रूप है.", example: "आजकल बहुत लोग हिंग्लिश बोलते हैं")
          ],
          [
            b("hi-lang-world-q1", "हिंदी कहाँ-कहाँ बोली जाती है?", "Where is Hindi spoken?", ["दुनिया"], "हिंदी सिर्फ़ भारत में नहीं, दुनिया के कई देशों में बोली जाती है",
              context: "Priya spins a small globe on the table.", nudge: "Say it is spoken in many countries.",
              rephrase: "हिंदी दुनिया के कई देशों में बोली जाती है।", example: "हिंदी सिर्फ़ भारत में नहीं, दुनिया के कई देशों में बोली जाती है।"),
            b("hi-lang-world-q2", "हिंदी के शब्द कहाँ से आए हैं?", "Where have Hindi words come from?", ["संस्कृत"], "हिंदी के बहुत से शब्द संस्कृत से आए हैं",
              context: "She opens a thick dictionary.", nudge: "Say many words came from Sanskrit.",
              rephrase: "कई शब्द संस्कृत से आए हैं।", example: "हिंदी के बहुत से शब्द संस्कृत से आए हैं।"),
            b("hi-lang-world-q3", "क्या आप हिंग्लिश बोलते हैं?", "Do you speak Hinglish?", ["अंग्रेज़ी"], "हिंग्लिश हिंदी और अंग्रेज़ी का मिला-जुला रूप है",
              context: "Priya laughs at a message full of English words.", nudge: "Say what Hinglish is.",
              rephrase: "हिंग्लिश हिंदी और अंग्रेज़ी का मेल है।", example: "हिंग्लिश हिंदी और अंग्रेज़ी का मिला-जुला रूप है।")
          ]),

        t("hi-lang-customs", "Customs and festivals", "🎊",
          "Priya asks which festivals you celebrate",
          "दिवाली अक्टूबर या नवंबर में मनाई जाती है। हम सब मिलकर घर में दीये जलाते हैं और मिठाई बाँटते हैं। मुझे होली के रंग बहुत पसंद हैं। होली पर मेरी माँ गुझिया बनाती हैं।",
          [
            p("hi-lang-cust-diwali", "Diwali is celebrated in October or November", "दिवाली अक्टूबर या नवंबर में मनाई जाती है", ["दिवाली", "मनाई"],
              tip: "मनाई जाती है is the passive of मनाना: is celebrated. It agrees with दिवाली, which is feminine.", cue: "आपके यहाँ दिवाली कब मनाई जाती है?", cueEnglish: "When is Diwali celebrated where you are?",
              nudge: "Say दिवाली … में मनाई जाती है.", example: "होली मार्च में मनाई जाती है"),
            p("hi-lang-cust-lamps", "Together we light lamps at home and share sweets", "हम सब मिलकर घर में दीये जलाते हैं और मिठाई बाँटते हैं", ["दीये", "मिठाई"],
              tip: "दीये are small oil lamps. बाँटना means to share out.", cue: "दिवाली पर आप क्या करते हैं?", cueEnglish: "What do you do on Diwali?",
              nudge: "Say हम सब मिलकर घर में … जलाते हैं और … बाँटते हैं.", example: "हम घर को फूलों से सजाते हैं"),
            p("hi-lang-cust-holi", "I really like the colors of Holi", "मुझे होली के रंग बहुत पसंद हैं", ["होली", "रंग"],
              tip: "मुझे … पसंद हैं uses हैं because रंग is plural. It is the same for any speaker.", cue: "आपका पसंदीदा त्योहार कौन-सा है?", cueEnglish: "What is your favorite festival?",
              nudge: "Say मुझे होली के रंग बहुत … हैं.", example: "मुझे दिवाली की रोशनी बहुत पसंद है"),
            p("hi-lang-cust-gujiya", "On Holi my mother makes gujiya", "होली पर मेरी माँ गुझिया बनाती हैं", ["होली", "गुझिया"],
              tip: "गुझिया is a sweet filled pastry. बनाती हैं is plural for respect.", cue: "त्योहार पर घर में क्या बनता है?", cueEnglish: "What is made at home on festivals?",
              nudge: "Say होली पर मेरी माँ … बनाती हैं.", example: "ईद पर मेरी माँ सेवइयाँ बनाती हैं")
          ],
          [
            b("hi-lang-cust-q1", "दिवाली कब मनाई जाती है?", "When is Diwali celebrated?", ["अक्टूबर", "नवंबर"], "दिवाली अक्टूबर या नवंबर में मनाई जाती है",
              context: "A string of paper lanterns hangs over the market.", nudge: "Say which months, with मनाई जाती है.",
              rephrase: "अक्टूबर या नवंबर में।", example: "दिवाली अक्टूबर या नवंबर में मनाई जाती है।"),
            b("hi-lang-cust-q2", "दिवाली पर आप क्या करते हैं?", "What do you do on Diwali?", ["दीये"], "हम सब मिलकर घर में दीये जलाते हैं और मिठाई बाँटते हैं",
              context: "Priya arranges small clay lamps on a tray.", nudge: "Say what the family does together.",
              rephrase: "हम दीये जलाते हैं।", example: "हम सब मिलकर घर में दीये जलाते हैं और मिठाई बाँटते हैं।"),
            b("hi-lang-cust-q3", "आपका पसंदीदा त्योहार कौन-सा है?", "What is your favorite festival?", ["होली"], "मुझे होली के रंग बहुत पसंद हैं",
              context: "She shows you a photo of people covered in color.", nudge: "Say which festival and why, with मुझे … पसंद हैं.",
              rephrase: "मुझे होली बहुत पसंद है।", example: "मुझे होली के रंग बहुत पसंद हैं।")
          ]),

        t("hi-lang-register", "आप or तुम", "🗣️",
          "Priya asks you to switch between respectful and casual speech",
          "क्षमा कीजिए, क्या आप मुझे रास्ता बता सकते हैं? कृपया थोड़ा धीरे बोलिए। यार, तुम कल कहाँ थे? आपका बहुत-बहुत धन्यवाद, आपने मेरी बहुत मदद की।",
          [
            p("hi-lang-reg-excuse", "Excuse me, could you tell me the way?", "क्षमा कीजिए, क्या आप मुझे रास्ता बता सकते हैं?", ["क्षमा", "रास्ता"],
              tip: "Use आप with elders and strangers. कीजिए is the polite request form of करना.", cue: "आपको स्टेशन जाना है। एक बुज़ुर्ग से क्या कहेंगे?", cueEnglish: "You need the station. What will you say to an older person?",
              nudge: "Say क्षमा कीजिए, क्या आप मुझे … बता सकते हैं?", example: "माफ़ कीजिए, क्या आप मुझे स्टेशन का रास्ता बता सकते हैं?"),
            p("hi-lang-reg-slow", "Please speak a little slower", "कृपया थोड़ा धीरे बोलिए", ["कृपया", "धीरे"],
              tip: "The ending -इए makes a polite request: बोलिए, सुनिए, देखिए.", cue: "मैं बहुत तेज़ बोल रही हूँ, है न?", cueEnglish: "I'm speaking very fast, aren't I?",
              nudge: "Say कृपया थोड़ा … बोलिए.", example: "कृपया एक बार फिर कहिए"),
            p("hi-lang-reg-tum", "Hey, where were you yesterday?", "यार, तुम कल कहाँ थे?", ["यार", "तुम"],
              tip: "तुम is only for close friends and people younger than you. यार is casual.", cue: "आपका दोस्त कल पार्टी में नहीं आया। आप उससे क्या कहेंगे?", cueEnglish: "Your friend didn't come to the party. What will you say to him?",
              nudge: "Say यार, तुम कल … थे?", example: "यार, तुम कहाँ हो?"),
            p("hi-lang-reg-thanks", "Thank you very much, you helped me a lot", "आपका बहुत-बहुत धन्यवाद, आपने मेरी बहुत मदद की", ["धन्यवाद", "मदद"],
              tip: "आपने is आप plus ने. मदद is feminine, so the verb is की.", cue: "लीजिए, यह रहा स्टेशन का रास्ता।", cueEnglish: "Here you are, this is the way to the station.",
              nudge: "Say आपका बहुत-बहुत धन्यवाद, आपने मेरी बहुत … की.", example: "आपका बहुत धन्यवाद")
          ],
          [
            b("hi-lang-reg-q1", "आपको स्टेशन जाना है। एक बुज़ुर्ग से क्या कहेंगे?", "You need the station. What will you say to an older person?", ["क्षमा", "रास्ता"], "क्षमा कीजिए, क्या आप मुझे रास्ता बता सकते हैं?",
              context: "An older shopkeeper sorts spices in front of his shop.", nudge: "Be polite: use आप and कीजिए.",
              rephrase: "क्या आप रास्ता बता सकते हैं?", example: "माफ़ कीजिए, क्या आप मुझे रास्ता बता सकते हैं?"),
            b("hi-lang-reg-q2", "आपका दोस्त कल पार्टी में नहीं आया। आप उससे क्या कहेंगे?", "Your friend didn't come to the party. What will you say to him?", ["यार", "तुम"], "यार, तुम कल कहाँ थे?",
              context: "Priya grins: now speak like you would to a close friend.", nudge: "With a close friend use तुम.",
              rephrase: "तुम कल कहाँ थे?", example: "यार, तुम कल कहाँ थे?"),
            b("hi-lang-reg-q3", "लीजिए, यह रहा स्टेशन का रास्ता।", "Here you are, this is the way to the station.", ["धन्यवाद"], "आपका बहुत-बहुत धन्यवाद, आपने मेरी बहुत मदद की",
              context: "The shopkeeper points down the lane and smiles.", nudge: "Thank the person politely.",
              rephrase: "आपका बहुत धन्यवाद।", example: "आपका बहुत-बहुत धन्यवाद, आपने मेरी बहुत मदद की।")
          ]),

        // MARK: Art and creativity (art)

        t("hi-art-visual", "Murals and painting", "🎨",
          "Priya shows you a mural and asks what it means",
          "यह भित्ति चित्र हमारे शहर की कहानी बताता है। कलाकार ने चटक रंगों का इस्तेमाल किया है। इसकी बारीकियाँ मुझे बहुत प्रभावित करती हैं। कला हमारे समाज का आईना है।",
          [
            p("hi-art-vis-story", "This mural tells the story of our city", "यह भित्ति चित्र हमारे शहर की कहानी बताता है", ["भित्ति", "कहानी"],
              tip: "भित्ति चित्र is a mural. कहानी बताना means to tell a story.", cue: "इस दीवार पर क्या दिखता है?", cueEnglish: "What do you see on this wall?",
              nudge: "Say यह भित्ति चित्र हमारे शहर की … बताता है.", example: "यह चित्र हमारे गाँव की कहानी बताता है"),
            p("hi-art-vis-colors", "The artist has used bright colors", "कलाकार ने चटक रंगों का इस्तेमाल किया है", ["कलाकार", "चटक"],
              tip: "का इस्तेमाल करना means to use. चटक means bright or vivid.", cue: "इस चित्र में रंग कैसे हैं?", cueEnglish: "What are the colors in this painting like?",
              nudge: "Say कलाकार ने … रंगों का इस्तेमाल किया है.", example: "कलाकार ने गहरे रंगों का इस्तेमाल किया है"),
            p("hi-art-vis-detail", "Its fine details impress me a lot", "इसकी बारीकियाँ मुझे बहुत प्रभावित करती हैं", ["बारीकियाँ", "प्रभावित"],
              tip: "The subject comes first: बारीकियाँ plural, so करती हैं. मुझे is to me.", cue: "आपको यह चित्र कैसा लगा?", cueEnglish: "How did you like this painting?",
              nudge: "Say इसकी बारीकियाँ मुझे बहुत … करती हैं.", example: "इसके रंग मुझे बहुत प्रभावित करते हैं"),
            p("hi-art-vis-mirror", "Art is a mirror of our society", "कला हमारे समाज का आईना है", ["कला", "आईना"],
              tip: "का agrees with आईना, which is masculine. आईना है is a metaphor, like the saying about literature.", cue: "कला क्यों ज़रूरी है?", cueEnglish: "Why is art important?",
              nudge: "Say कला हमारे समाज का … है.", example: "कला हमारी संस्कृति का आईना है")
          ],
          [
            b("hi-art-vis-q1", "इस दीवार पर क्या दिखता है?", "What do you see on this wall?", ["भित्ति"], "यह भित्ति चित्र हमारे शहर की कहानी बताता है",
              context: "A huge painted wall rises above a busy lane.", nudge: "Say what the mural tells.",
              rephrase: "यह चित्र शहर की कहानी बताता है।", example: "यह भित्ति चित्र हमारे शहर की कहानी बताता है।"),
            b("hi-art-vis-q2", "इस चित्र में रंग कैसे हैं?", "What are the colors in this painting like?", ["चटक"], "कलाकार ने चटक रंगों का इस्तेमाल किया है",
              context: "Priya steps back to see the whole wall.", nudge: "Say the artist used bright colors.",
              rephrase: "इसमें चटक रंग हैं।", example: "कलाकार ने चटक रंगों का इस्तेमाल किया है।"),
            b("hi-art-vis-q3", "कला क्यों ज़रूरी है?", "Why is art important?", ["आईना"], "कला हमारे समाज का आईना है",
              context: "A group of schoolchildren sketches beside you.", nudge: "Say what art shows about society.",
              rephrase: "कला समाज का आईना है।", example: "कला हमारे समाज का आईना है।")
          ]),

        t("hi-art-music", "Music and dance", "💃",
          "Priya asks what music moves you",
          "मुझे पुराने फ़िल्मी गाने बहुत पसंद हैं। सितार उत्तर भारत का शास्त्रीय वाद्य है। शादियों में हम सब मिलकर ख़ूब नाचते हैं। सात साल से मैं हारमोनियम बजा रहा हूँ।",
          [
            p("hi-art-mus-songs", "I really like old film songs", "मुझे पुराने फ़िल्मी गाने बहुत पसंद हैं", ["पुराने", "गाने"],
              tip: "फ़िल्मी गाने are film songs. पसंद हैं is plural because गाने is.", cue: "आप कैसा संगीत सुनते हैं?", cueEnglish: "What kind of music do you listen to?",
              nudge: "Say मुझे पुराने … गाने बहुत पसंद हैं.", example: "मुझे शास्त्रीय संगीत बहुत पसंद है"),
            p("hi-art-mus-sitar", "The sitar is a classical instrument of north India", "सितार उत्तर भारत का शास्त्रीय वाद्य है", ["सितार", "शास्त्रीय"],
              tip: "वाद्य is a musical instrument. का agrees with वाद्य, masculine.", cue: "सितार कहाँ का वाद्य है?", cueEnglish: "Where is the sitar from?",
              nudge: "Say सितार उत्तर भारत का … वाद्य है.", example: "तबला भी एक भारतीय वाद्य है"),
            p("hi-art-mus-wedding", "At weddings we all dance together a lot", "शादियों में हम सब मिलकर ख़ूब नाचते हैं", ["शादियों", "नाचते"],
              tip: "ख़ूब means a lot, with energy. शादियों is the oblique plural before में.", cue: "क्या आप नाचते हैं?", cueEnglish: "Do you dance?",
              nudge: "Say शादियों में हम सब मिलकर ख़ूब … हैं.", example: "त्योहारों पर हम ख़ूब नाचते हैं"),
            p("hi-art-mus-harmonium", "I have been playing the harmonium for seven years", "सात साल से मैं हारमोनियम बजा रहा हूँ", ["साल", "हारमोनियम"],
              tip: "से with a time span plus a progressive means have been doing for. A woman says बजा रही हूँ.", cue: "क्या आप कोई वाद्य बजाते हैं?", cueEnglish: "Do you play an instrument?",
              nudge: "Say सात साल से मैं … बजा रहा हूँ.", example: "दो साल से मैं गिटार बजा रहा हूँ")
          ],
          [
            b("hi-art-mus-q1", "आप कैसा संगीत सुनते हैं?", "What kind of music do you listen to?", ["गाने"], "मुझे पुराने फ़िल्मी गाने बहुत पसंद हैं",
              context: "An old film song plays from a radio nearby.", nudge: "Say what kind of songs you like.",
              rephrase: "मुझे पुराने गाने पसंद हैं।", example: "मुझे पुराने फ़िल्मी गाने बहुत पसंद हैं।"),
            b("hi-art-mus-q2", "सितार कहाँ का वाद्य है?", "Where is the sitar from?", ["सितार", "शास्त्रीय"], "सितार उत्तर भारत का शास्त्रीय वाद्य है",
              context: "Priya points at a sitar in a shop window.", nudge: "Say what kind of instrument it is.",
              rephrase: "वह उत्तर भारत का वाद्य है।", example: "सितार उत्तर भारत का शास्त्रीय वाद्य है।"),
            b("hi-art-mus-q3", "क्या आप कोई वाद्य बजाते हैं?", "Do you play an instrument?", ["हारमोनियम"], "सात साल से मैं हारमोनियम बजा रहा हूँ",
              context: "She notices you tapping a rhythm on the table.", nudge: "Say which instrument and for how long.",
              rephrase: "मैं हारमोनियम बजा रहा हूँ।", example: "सात साल से मैं हारमोनियम बजा रहा हूँ।")
          ]),

        t("hi-art-architecture", "Architecture", "🏛️",
          "Priya walks you past old buildings and asks what you notice",
          "यह मंदिर उस किले से ज़्यादा पुराना है। महल की खिड़कियों पर पत्थर की सुंदर जालियाँ हैं। मुग़ल वास्तुकला मुझे सबसे सुंदर लगती है। जयपुर की इमारतें गुलाबी पत्थर की बनी हैं।",
          [
            p("hi-art-arch-older", "This temple is older than that fort", "यह मंदिर उस किले से ज़्यादा पुराना है", ["मंदिर", "पुराना"],
              tip: "से ज़्यादा compares. किला becomes किले before से.", cue: "कौन ज़्यादा पुराना है, मंदिर या किला?", cueEnglish: "Which is older, the temple or the fort?",
              nudge: "Say यह मंदिर उस किले से … पुराना है.", example: "यह पुल उस सड़क से ज़्यादा पुराना है"),
            p("hi-art-arch-windows", "The palace windows have beautiful stone lattices", "महल की खिड़कियों पर पत्थर की सुंदर जालियाँ हैं", ["खिड़कियों", "जालियाँ"],
              tip: "जाली is a carved stone lattice. की goes with the feminine खिड़कियों and जालियाँ.", cue: "महल की खिड़कियाँ कैसी हैं?", cueEnglish: "What are the palace windows like?",
              nudge: "Say महल की खिड़कियों पर पत्थर की सुंदर … हैं.", example: "किले की दीवारों पर सुंदर नक्काशी है"),
            p("hi-art-arch-mughal", "Mughal architecture seems the most beautiful to me", "मुग़ल वास्तुकला मुझे सबसे सुंदर लगती है", ["वास्तुकला", "सबसे"],
              tip: "मुझे … लगती है means seems to me. लगती agrees with वास्तुकला, feminine. It is the same for any speaker.", cue: "आपको कौन-सी वास्तुकला पसंद है?", cueEnglish: "Which architecture do you like?",
              nudge: "Say मुग़ल वास्तुकला मुझे … सुंदर लगती है.", example: "राजस्थानी वास्तुकला मुझे बहुत सुंदर लगती है"),
            p("hi-art-arch-jaipur", "The buildings of Jaipur are made of pink stone", "जयपुर की इमारतें गुलाबी पत्थर की बनी हैं", ["जयपुर", "गुलाबी"],
              tip: "की बनी हैं means are made of. बनी agrees with इमारतें, feminine plural.", cue: "जयपुर की इमारतें कैसी हैं?", cueEnglish: "What are the buildings of Jaipur like?",
              nudge: "Say जयपुर की इमारतें … पत्थर की बनी हैं.", example: "यह घर लकड़ी का बना है")
          ],
          [
            b("hi-art-arch-q1", "कौन ज़्यादा पुराना है, मंदिर या किला?", "Which is older, the temple or the fort?", ["किले"], "यह मंदिर उस किले से ज़्यादा पुराना है",
              context: "Priya stops between a temple and a fort wall.", nudge: "Compare them with से ज़्यादा.",
              rephrase: "मंदिर ज़्यादा पुराना है।", example: "यह मंदिर उस किले से ज़्यादा पुराना है।"),
            b("hi-art-arch-q2", "महल की खिड़कियाँ कैसी हैं?", "What are the palace windows like?", ["जालियाँ"], "महल की खिड़कियों पर पत्थर की सुंदर जालियाँ हैं",
              context: "Afternoon light streams through carved stone.", nudge: "Describe the windows.",
              rephrase: "खिड़कियों पर जालियाँ हैं।", example: "महल की खिड़कियों पर पत्थर की सुंदर जालियाँ हैं।"),
            b("hi-art-arch-q3", "आपको कौन-सी वास्तुकला पसंद है?", "Which architecture do you like?", ["मुग़ल"], "मुग़ल वास्तुकला मुझे सबसे सुंदर लगती है",
              context: "Priya looks up at a great arched gateway.", nudge: "Name your favorite style, with सबसे.",
              rephrase: "मुझे मुग़ल वास्तुकला पसंद है।", example: "मुग़ल वास्तुकला मुझे सबसे सुंदर लगती है।")
          ]),

        t("hi-art-fashion", "Fashion and style", "👗",
          "Priya compliments your outfit and asks what clothes say about people",
          "कपड़े हमारे बारे में बहुत कुछ बताते हैं। त्योहारों पर हम पारंपरिक कपड़े पहनते हैं। आपकी साड़ी बहुत सुंदर है। मैंने यह कुर्ता पुराने बाज़ार से खरीदा है।",
          [
            p("hi-art-fash-say", "Clothes tell a lot about us", "कपड़े हमारे बारे में बहुत कुछ बताते हैं", ["कपड़े", "बताते"],
              tip: "बहुत कुछ means a lot. के बारे में means about.", cue: "आपके कपड़े आपके बारे में क्या बताते हैं?", cueEnglish: "What do your clothes say about you?",
              nudge: "Say कपड़े हमारे … में बहुत कुछ बताते हैं.", example: "कपड़ों से हमारी पसंद पता चलती है"),
            p("hi-art-fash-festival", "On festivals we wear traditional clothes", "त्योहारों पर हम पारंपरिक कपड़े पहनते हैं", ["पारंपरिक", "पहनते"],
              tip: "पहनना means to wear. पारंपरिक means traditional.", cue: "त्योहार पर आप क्या पहनते हैं?", cueEnglish: "What do you wear on festivals?",
              nudge: "Say त्योहारों पर हम … कपड़े पहनते हैं.", example: "शादी में हम नए कपड़े पहनते हैं"),
            p("hi-art-fash-saree", "Your sari is very beautiful", "आपकी साड़ी बहुत सुंदर है", ["साड़ी", "सुंदर"],
              tip: "आपकी agrees with साड़ी, feminine. This is a polite compliment.", cue: "मैंने आज नई साड़ी पहनी है।", cueEnglish: "I'm wearing a new sari today.",
              nudge: "Say आपकी साड़ी बहुत … है.", example: "आपका दुपट्टा बहुत सुंदर है"),
            p("hi-art-fash-kurta", "I bought this kurta at the old market", "मैंने यह कुर्ता पुराने बाज़ार से खरीदा है", ["कुर्ता", "बाज़ार"],
              tip: "With ने the verb agrees with the object: कुर्ता is masculine, so खरीदा है. It is the same for any speaker.", cue: "यह कुर्ता आपने कहाँ से खरीदा?", cueEnglish: "Where did you buy this kurta?",
              nudge: "Say मैंने यह कुर्ता … बाज़ार से खरीदा है.", example: "मैंने यह कमीज़ दुकान से खरीदी है")
          ],
          [
            b("hi-art-fash-q1", "आपके कपड़े आपके बारे में क्या बताते हैं?", "What do your clothes say about you?", ["बताते"], "कपड़े हमारे बारे में बहुत कुछ बताते हैं",
              context: "Priya admires the fabric of your sleeve.", nudge: "Say clothes tell a lot about people.",
              rephrase: "कपड़े बहुत कुछ बताते हैं।", example: "कपड़े हमारे बारे में बहुत कुछ बताते हैं।"),
            b("hi-art-fash-q2", "त्योहार पर आप क्या पहनते हैं?", "What do you wear on festivals?", ["पारंपरिक"], "त्योहारों पर हम पारंपरिक कपड़े पहनते हैं",
              context: "She holds up a bright festival outfit.", nudge: "Say you wear traditional clothes.",
              rephrase: "हम पारंपरिक कपड़े पहनते हैं।", example: "त्योहारों पर हम पारंपरिक कपड़े पहनते हैं।"),
            b("hi-art-fash-q3", "यह कुर्ता आपने कहाँ से खरीदा?", "Where did you buy this kurta?", ["बाज़ार"], "मैंने यह कुर्ता पुराने बाज़ार से खरीदा है",
              context: "Priya touches the embroidery on your kurta.", nudge: "Say where you bought it, with मैंने.",
              rephrase: "मैंने इसे बाज़ार से खरीदा है।", example: "मैंने यह कुर्ता पुराने बाज़ार से खरीदा है।")
          ]),

        // MARK: Science and technology (sci)

        t("hi-sci-phone", "My phone and me", "📱",
          "Priya asks how much you depend on your phone",
          "मैं हर काम के लिए फ़ोन इस्तेमाल करता हूँ। मेरा बहुत समय सोशल मीडिया पर बीतता है। फ़ोन से मुझे परिवार से बात करने में आसानी होती है। यह एक बहुत उपयोगी साधन है।",
          [
            p("hi-sci-phone-all", "I use the phone for everything", "मैं हर काम के लिए फ़ोन इस्तेमाल करता हूँ", ["फ़ोन", "इस्तेमाल"],
              tip: "के लिए gives the purpose: हर काम के लिए is for every task. A woman says करती हूँ.", cue: "आप फ़ोन किसलिए इस्तेमाल करते हैं?", cueEnglish: "What do you use your phone for?",
              nudge: "Say मैं हर काम के लिए फ़ोन … करता हूँ.", example: "मैं पढ़ाई के लिए फ़ोन इस्तेमाल करता हूँ"),
            p("hi-sci-phone-time", "A lot of my time goes on social media", "मेरा बहुत समय सोशल मीडिया पर बीतता है", ["समय", "सोशल"],
              tip: "समय बीतना means time passes or is spent. The time is the subject, so it is the same for any speaker.", cue: "आप फ़ोन पर कितना समय बिताते हैं?", cueEnglish: "How much time do you spend on your phone?",
              nudge: "Say मेरा बहुत समय … पर बीतता है.", example: "मेरा काफ़ी समय वीडियो देखने में बीतता है"),
            p("hi-sci-phone-family", "The phone makes it easy for me to talk to my family", "फ़ोन से मुझे परिवार से बात करने में आसानी होती है", ["परिवार", "आसानी"],
              tip: "आसानी होना means to be easy. से after फ़ोन means by means of.", cue: "क्या फ़ोन से आपको मदद मिलती है?", cueEnglish: "Does the phone help you?",
              nudge: "Say फ़ोन से मुझे परिवार से बात करने में … होती है.", example: "फ़ोन से मुझे दोस्तों से मिलने में आसानी होती है"),
            p("hi-sci-phone-tool", "It is a very useful tool", "यह एक बहुत उपयोगी साधन है", ["उपयोगी", "साधन"],
              tip: "साधन means a means or tool. It is masculine, so है follows यह.", cue: "क्या आपके लिए फ़ोन ज़रूरी है?", cueEnglish: "Is the phone essential for you?",
              nudge: "Say यह एक बहुत … साधन है.", example: "यह एक बहुत ज़रूरी चीज़ है")
          ],
          [
            b("hi-sci-phone-q1", "आप फ़ोन किसलिए इस्तेमाल करते हैं?", "What do you use your phone for?", ["हर"], "मैं हर काम के लिए फ़ोन इस्तेमाल करता हूँ",
              context: "Priya's phone lights up with a message.", nudge: "Say you use it for every task.",
              rephrase: "मैं फ़ोन हर काम के लिए इस्तेमाल करता हूँ।", example: "मैं हर काम के लिए फ़ोन इस्तेमाल करता हूँ।"),
            b("hi-sci-phone-q2", "आप फ़ोन पर कितना समय बिताते हैं?", "How much time do you spend on your phone?", ["सोशल"], "मेरा बहुत समय सोशल मीडिया पर बीतता है",
              context: "She glances at the screen-time report.", nudge: "Say much of your time goes on social media.",
              rephrase: "बहुत समय सोशल मीडिया पर बीतता है।", example: "मेरा बहुत समय सोशल मीडिया पर बीतता है।"),
            b("hi-sci-phone-q3", "क्या फ़ोन से आपको मदद मिलती है?", "Does the phone help you?", ["आसानी"], "फ़ोन से मुझे परिवार से बात करने में आसानी होती है",
              context: "A video call with family rings on the table.", nudge: "Say how it helps you with family.",
              rephrase: "फ़ोन से बात करने में आसानी होती है।", example: "फ़ोन से मुझे परिवार से बात करने में आसानी होती है।")
          ]),

        t("hi-sci-innov", "Innovation", "🔬",
          "Priya tells you about a discovery in the news",
          "वैज्ञानिकों ने कैंसर की एक नई दवा खोजी है। कृत्रिम बुद्धिमत्ता हमारे काम करने का तरीक़ा बदल रही है। यह विज्ञान की एक बड़ी उपलब्धि है। मुझे लगता है कि भविष्य और भी तेज़ होगा।",
          [
            p("hi-sci-innov-drug", "Scientists have discovered a new cancer drug", "वैज्ञानिकों ने कैंसर की एक नई दवा खोजी है", ["वैज्ञानिकों", "दवा"],
              tip: "With ने the verb agrees with the object: दवा is feminine, so खोजी है.", cue: "क्या आपने कल की ख़बर पढ़ी?", cueEnglish: "Did you read yesterday's news?",
              nudge: "Say वैज्ञानिकों ने … की एक नई दवा खोजी है.", example: "वैज्ञानिकों ने एक नया ग्रह खोजा है"),
            p("hi-sci-innov-ai", "Artificial intelligence is changing the way we work", "कृत्रिम बुद्धिमत्ता हमारे काम करने का तरीक़ा बदल रही है", ["बुद्धिमत्ता", "बदल"],
              tip: "…रही है is the present progressive. It agrees with बुद्धिमत्ता, feminine.", cue: "कृत्रिम बुद्धिमत्ता के बारे में आप क्या सोचते हैं?", cueEnglish: "What do you think about artificial intelligence?",
              nudge: "Say कृत्रिम बुद्धिमत्ता हमारे काम करने का तरीक़ा … रही है.", example: "तकनीक हमारी ज़िंदगी बदल रही है"),
            p("hi-sci-innov-advance", "This is a big achievement of science", "यह विज्ञान की एक बड़ी उपलब्धि है", ["विज्ञान", "उपलब्धि"],
              tip: "उपलब्धि is feminine, so बड़ी and की.", cue: "क्या यह अच्छी बात है?", cueEnglish: "Is this a good thing?",
              nudge: "Say यह विज्ञान की एक बड़ी … है.", example: "यह देश की एक बड़ी उपलब्धि है"),
            p("hi-sci-innov-future", "I think the future will be even faster", "मुझे लगता है कि भविष्य और भी तेज़ होगा", ["भविष्य", "होगा"],
              tip: "मुझे लगता है कि means I think that. It is the same for any speaker.", cue: "भविष्य कैसा होगा?", cueEnglish: "What will the future be like?",
              nudge: "Say मुझे लगता है कि भविष्य और भी … होगा.", example: "मुझे लगता है कि भविष्य बहुत अलग होगा")
          ],
          [
            b("hi-sci-innov-q1", "क्या आपने कल की ख़बर पढ़ी?", "Did you read yesterday's news?", ["दवा"], "वैज्ञानिकों ने कैंसर की एक नई दवा खोजी है",
              context: "Priya taps a headline on her tablet.", nudge: "Say what scientists discovered.",
              rephrase: "वैज्ञानिकों ने नई दवा खोजी है।", example: "वैज्ञानिकों ने कैंसर की एक नई दवा खोजी है।"),
            b("hi-sci-innov-q2", "कृत्रिम बुद्धिमत्ता के बारे में आप क्या सोचते हैं?", "What do you think about artificial intelligence?", ["बदल"], "कृत्रिम बुद्धिमत्ता हमारे काम करने का तरीक़ा बदल रही है",
              context: "She shows you a chatbot on her screen.", nudge: "Say how it is changing work.",
              rephrase: "यह हमारा काम बदल रही है।", example: "कृत्रिम बुद्धिमत्ता हमारे काम करने का तरीक़ा बदल रही है।"),
            b("hi-sci-innov-q3", "भविष्य कैसा होगा?", "What will the future be like?", ["भविष्य"], "मुझे लगता है कि भविष्य और भी तेज़ होगा",
              context: "Priya looks out at the glowing city.", nudge: "Say what you think, with मुझे लगता है कि.",
              rephrase: "भविष्य तेज़ होगा।", example: "मुझे लगता है कि भविष्य और भी तेज़ होगा।")
          ]),

        t("hi-sci-everyday", "Science in daily life", "🧪",
          "Priya asks what science you notice at home",
          "विज्ञान हमारी रसोई में भी है। गर्मी से पानी भाप बनकर उड़ जाता है। सौर पैनल से बिजली का ख़र्च कम हो जाता है। मैं नई भाषाएँ सीखने के लिए एक ऐप इस्तेमाल करता हूँ।",
          [
            p("hi-sci-every-kitchen", "Science is in our kitchen too", "विज्ञान हमारी रसोई में भी है", ["विज्ञान", "रसोई"],
              tip: "हमारी agrees with रसोई, feminine. भी means also.", cue: "आपको विज्ञान कहाँ दिखता है?", cueEnglish: "Where do you see science?",
              nudge: "Say विज्ञान हमारी … में भी है.", example: "विज्ञान हमारे घर में भी है"),
            p("hi-sci-every-steam", "In the heat water turns to steam and rises", "गर्मी से पानी भाप बनकर उड़ जाता है", ["पानी", "भाप"],
              tip: "बनकर means having become. उड़ जाना means to fly off.", cue: "धूप में पानी का क्या होता है?", cueEnglish: "What happens to water in the sun?",
              nudge: "Say गर्मी से पानी … बनकर उड़ जाता है.", example: "ठंड से पानी बर्फ़ बन जाता है"),
            p("hi-sci-every-solar", "Solar panels reduce the electricity bill", "सौर पैनल से बिजली का ख़र्च कम हो जाता है", ["सौर", "बिजली"],
              tip: "कम हो जाना means to become less.", cue: "सौर पैनल का क्या फ़ायदा है?", cueEnglish: "What is the benefit of solar panels?",
              nudge: "Say सौर पैनल से … का ख़र्च कम हो जाता है.", example: "सौर पैनल से घर में रोशनी रहती है"),
            p("hi-sci-every-app", "I use an app to learn new languages", "मैं नई भाषाएँ सीखने के लिए एक ऐप इस्तेमाल करता हूँ", ["भाषाएँ", "ऐप"],
              tip: "…ने के लिए means in order to. A woman says इस्तेमाल करती हूँ.", cue: "आप भाषाएँ कैसे सीखते हैं?", cueEnglish: "How do you learn languages?",
              nudge: "Say मैं नई भाषाएँ सीखने के लिए एक … इस्तेमाल करता हूँ.", example: "मैं हिंदी सीखने के लिए रोज़ एक ऐप इस्तेमाल करता हूँ")
          ],
          [
            b("hi-sci-every-q1", "आपको विज्ञान कहाँ दिखता है?", "Where do you see science?", ["रसोई"], "विज्ञान हमारी रसोई में भी है",
              context: "Water bubbles on the stove behind you.", nudge: "Name a place at home.",
              rephrase: "विज्ञान रसोई में भी है।", example: "विज्ञान हमारी रसोई में भी है।"),
            b("hi-sci-every-q2", "धूप में पानी का क्या होता है?", "What happens to water in the sun?", ["भाप"], "गर्मी से पानी भाप बनकर उड़ जाता है",
              context: "A puddle shrinks on the hot pavement.", nudge: "Say what the heat does to water.",
              rephrase: "पानी भाप बन जाता है।", example: "गर्मी से पानी भाप बनकर उड़ जाता है।"),
            b("hi-sci-every-q3", "आप भाषाएँ कैसे सीखते हैं?", "How do you learn languages?", ["ऐप"], "मैं नई भाषाएँ सीखने के लिए एक ऐप इस्तेमाल करता हूँ",
              context: "Priya sees a language app open on your phone.", nudge: "Say what you use to learn.",
              rephrase: "मैं एक ऐप इस्तेमाल करता हूँ।", example: "मैं नई भाषाएँ सीखने के लिए एक ऐप इस्तेमाल करता हूँ।")
          ]),

        t("hi-sci-impact", "Impact on society", "⚖️",
          "Priya asks whether technology helps or harms",
          "तकनीक से नई नौकरियाँ भी बनती हैं और पुरानी नौकरियाँ ख़त्म भी होती हैं। मुझे लगता है कि तकनीक अच्छी है, पर इसके ख़तरे भी हैं। आजकल बच्चे बहुत समय स्क्रीन के सामने बिताते हैं। सोशल मीडिया पर कुछ नियम बनाना ज़रूरी है।",
          [
            p("hi-sci-impact-jobs", "Technology creates new jobs and ends old ones", "तकनीक से नई नौकरियाँ भी बनती हैं और पुरानी नौकरियाँ ख़त्म भी होती हैं", ["तकनीक", "नौकरियाँ"],
              tip: "भी … और … भी means both … and …. The verbs agree with नौकरियाँ, feminine plural.", cue: "क्या तकनीक अच्छी है या बुरी?", cueEnglish: "Is technology good or bad?",
              nudge: "Say तकनीक से नई नौकरियाँ भी … हैं और पुरानी नौकरियाँ ख़त्म भी होती हैं.", example: "तकनीक से काम आसान भी होता है और मुश्किल भी"),
            p("hi-sci-impact-risks", "I think technology is good, but it has risks too", "मुझे लगता है कि तकनीक अच्छी है, पर इसके ख़तरे भी हैं", ["तकनीक", "ख़तरे"],
              tip: "पर means but. अच्छी agrees with तकनीक. It is the same for any speaker.", cue: "आपको इससे क्या ख़तरे दिखते हैं?", cueEnglish: "What risks do you see in it?",
              nudge: "Say मुझे लगता है कि तकनीक अच्छी है, पर इसके … भी हैं.", example: "मुझे लगता है कि यह उपयोगी है, पर इसके नुकसान भी हैं"),
            p("hi-sci-impact-screens", "Nowadays children spend a lot of time in front of screens", "आजकल बच्चे बहुत समय स्क्रीन के सामने बिताते हैं", ["बच्चे", "स्क्रीन"],
              tip: "के सामने means in front of. आजकल means nowadays.", cue: "बच्चों के बारे में आप क्या कहेंगे?", cueEnglish: "What would you say about children?",
              nudge: "Say आजकल बच्चे बहुत समय … के सामने बिताते हैं.", example: "आजकल बच्चे बहुत समय फ़ोन पर बिताते हैं"),
            p("hi-sci-impact-rules", "It is necessary to make some rules for social media", "सोशल मीडिया पर कुछ नियम बनाना ज़रूरी है", ["सोशल", "नियम"],
              tip: "…ना ज़रूरी है means it is necessary to…. The doer is left out.", cue: "इसके लिए क्या किया जाना चाहिए?", cueEnglish: "What should be done about it?",
              nudge: "Say सोशल मीडिया पर कुछ … बनाना ज़रूरी है.", example: "बच्चों के लिए कुछ नियम बनाना ज़रूरी है")
          ],
          [
            b("hi-sci-impact-q1", "क्या तकनीक अच्छी है या बुरी?", "Is technology good or bad?", ["नौकरियाँ"], "तकनीक से नई नौकरियाँ भी बनती हैं और पुरानी नौकरियाँ ख़त्म भी होती हैं",
              context: "Priya watches a delivery robot roll past.", nudge: "Say it does both good and harm to jobs.",
              rephrase: "नई नौकरियाँ भी बनती हैं।", example: "तकनीक से नई नौकरियाँ भी बनती हैं और पुरानी नौकरियाँ ख़त्म भी होती हैं।"),
            b("hi-sci-impact-q2", "आपको इससे क्या ख़तरे दिखते हैं?", "What risks do you see in it?", ["तकनीक", "अच्छी"], "मुझे लगता है कि तकनीक अच्छी है, पर इसके ख़तरे भी हैं",
              context: "She puts her phone face down on the table.", nudge: "Say it is good but has risks, with पर.",
              rephrase: "तकनीक अच्छी है, पर ख़तरे भी हैं।", example: "मुझे लगता है कि तकनीक अच्छी है, पर इसके ख़तरे भी हैं।"),
            b("hi-sci-impact-q3", "इसके लिए क्या किया जाना चाहिए?", "What should be done about it?", ["नियम"], "सोशल मीडिया पर कुछ नियम बनाना ज़रूरी है",
              context: "Priya reads a news story about screen time.", nudge: "Say what is necessary to do.",
              rephrase: "कुछ नियम बनाना ज़रूरी है।", example: "सोशल मीडिया पर कुछ नियम बनाना ज़रूरी है।")
          ]),

        // MARK: Contemporary life (cont)

        t("hi-cont-career", "Career plans", "🎯",
          "Priya asks what you studied, what you did, and what you want to do",
          "मेरा सपना इंजीनियर बनने का है। मैंने दो साल एक दफ़्तर में काम किया। एक दिन मेरा अपना कारोबार होगा। मैंने इस नौकरी के लिए अर्ज़ी दी है।",
          [
            p("hi-cont-career-dream", "My dream is to become an engineer", "मेरा सपना इंजीनियर बनने का है", ["सपना", "इंजीनियर"],
              tip: "…ने का सपना means the dream of doing. It is the same for any speaker.", cue: "आप क्या बनना चाहते हैं?", cueEnglish: "What do you want to become?",
              nudge: "Say मेरा सपना … बनने का है.", example: "मेरा सपना डॉक्टर बनने का है"),
            p("hi-cont-career-worked", "I worked in an office for two years", "मैंने दो साल एक दफ़्तर में काम किया", ["दो", "दफ़्तर"],
              tip: "मैंने … किया is the perfective with ने. काम is masculine, so किया.", cue: "आपने पहले कहाँ काम किया?", cueEnglish: "Where did you work before?",
              nudge: "Say मैंने दो साल एक … में काम किया.", example: "मैंने एक साल दुकान में काम किया"),
            p("hi-cont-career-business", "One day I will have my own business", "एक दिन मेरा अपना कारोबार होगा", ["अपना", "कारोबार"],
              tip: "होगा is the future of होना. Here it means will have.", cue: "भविष्य में आप क्या करना चाहेंगे?", cueEnglish: "What would you like to do in the future?",
              nudge: "Say एक दिन मेरा अपना … होगा.", example: "एक दिन मेरा अपना घर होगा"),
            p("hi-cont-career-apply", "I have applied for this job", "मैंने इस नौकरी के लिए अर्ज़ी दी है", ["नौकरी", "अर्ज़ी"],
              tip: "अर्ज़ी देना means to apply. अर्ज़ी is feminine, so दी है.", cue: "इस नौकरी के लिए आपने क्या किया है?", cueEnglish: "What have you done for this job?",
              nudge: "Say मैंने इस नौकरी के लिए … दी है.", example: "मैंने इस कोर्स के लिए अर्ज़ी दी है")
          ],
          [
            b("hi-cont-career-q1", "आप क्या बनना चाहते हैं?", "What do you want to become?", ["सपना"], "मेरा सपना इंजीनियर बनने का है",
              context: "Priya looks at your college brochure.", nudge: "Say your dream job.",
              rephrase: "मेरा सपना इंजीनियर बनने का है।", example: "मेरा सपना इंजीनियर बनने का है।"),
            b("hi-cont-career-q2", "आपने पहले कहाँ काम किया?", "Where did you work before?", ["दफ़्तर"], "मैंने दो साल एक दफ़्तर में काम किया",
              context: "She reads through your résumé.", nudge: "Say where and for how long, with मैंने.",
              rephrase: "मैंने एक दफ़्तर में काम किया।", example: "मैंने दो साल एक दफ़्तर में काम किया।"),
            b("hi-cont-career-q3", "भविष्य में आप क्या करना चाहेंगे?", "What would you like to do in the future?", ["कारोबार"], "एक दिन मेरा अपना कारोबार होगा",
              context: "Priya asks about your five-year plan.", nudge: "Use होगा for the future.",
              rephrase: "मेरा अपना कारोबार होगा।", example: "एक दिन मेरा अपना कारोबार होगा।")
          ]),

        t("hi-cont-health", "Food and health", "🥗",
          "Priya asks about your routine and what you eat",
          "आजकल हम घर में पहले से ज़्यादा सब्ज़ियाँ खाते हैं। मुझे रोज़ सात घंटे की नींद चाहिए। मेरे सिर में दर्द है। रोज़ कसरत करना सेहत के लिए अच्छा है।",
          [
            p("hi-cont-health-veg", "These days we eat more vegetables at home than before", "आजकल हम घर में पहले से ज़्यादा सब्ज़ियाँ खाते हैं", ["पहले", "सब्ज़ियाँ"],
              tip: "पहले से ज़्यादा means more than before.", cue: "आपका खान-पान कैसा है?", cueEnglish: "What is your diet like?",
              nudge: "Say आजकल हम घर में पहले से ज़्यादा … खाते हैं.", example: "आजकल हम घर में कम तेल खाते हैं"),
            p("hi-cont-health-sleep", "I need seven hours of sleep every day", "मुझे रोज़ सात घंटे की नींद चाहिए", ["सात", "नींद"],
              tip: "मुझे … चाहिए means I need. It is the same for any speaker.", cue: "आप रात को कितनी देर सोते हैं?", cueEnglish: "How long do you sleep at night?",
              nudge: "Say मुझे रोज़ … घंटे की नींद चाहिए.", example: "मुझे रोज़ आठ घंटे की नींद चाहिए"),
            p("hi-cont-health-head", "I have a headache", "मेरे सिर में दर्द है", ["सिर", "दर्द"],
              tip: "In Hindi you say there is pain in my head: मेरे सिर में दर्द है.", cue: "आज आपकी तबीयत कैसी है?", cueEnglish: "How are you feeling today?",
              nudge: "Say मेरे सिर में … है.", example: "मेरे पेट में दर्द है"),
            p("hi-cont-health-exercise", "Exercising every day is good for health", "रोज़ कसरत करना सेहत के लिए अच्छा है", ["कसरत", "सेहत"],
              tip: "…करना … के लिए अच्छा है means doing … is good for ….", cue: "क्या आप कसरत करते हैं?", cueEnglish: "Do you exercise?",
              nudge: "Say रोज़ कसरत करना … के लिए अच्छा है.", example: "रोज़ टहलना सेहत के लिए अच्छा है")
          ],
          [
            b("hi-cont-health-q1", "आपका खान-पान कैसा है?", "What is your diet like?", ["सब्ज़ियाँ"], "आजकल हम घर में पहले से ज़्यादा सब्ज़ियाँ खाते हैं",
              context: "Priya looks at a basket of fresh vegetables.", nudge: "Say you eat more vegetables than before.",
              rephrase: "हम ज़्यादा सब्ज़ियाँ खाते हैं।", example: "आजकल हम घर में पहले से ज़्यादा सब्ज़ियाँ खाते हैं।"),
            b("hi-cont-health-q2", "आप रात को कितनी देर सोते हैं?", "How long do you sleep at night?", ["सात"], "मुझे रोज़ सात घंटे की नींद चाहिए",
              context: "Priya yawns over her tea.", nudge: "Say how much sleep you need.",
              rephrase: "मुझे सात घंटे की नींद चाहिए।", example: "मुझे रोज़ सात घंटे की नींद चाहिए।"),
            b("hi-cont-health-q3", "क्या आप कसरत करते हैं?", "Do you exercise?", ["सेहत"], "रोज़ कसरत करना सेहत के लिए अच्छा है",
              context: "A group does yoga in the park nearby.", nudge: "Say it is good for your health.",
              rephrase: "कसरत सेहत के लिए अच्छी है।", example: "रोज़ कसरत करना सेहत के लिए अच्छा है।")
          ]),

        t("hi-cont-leisure", "Sports and free time", "⚽",
          "Priya asks what you do on your day off",
          "मंगलवार को मैं पार्क में दौड़ने जाता हूँ। हम सब रविवार को बैडमिंटन खेलते हैं। हमारी टीम रविवार को मैच जीत गई। मैच बहुत रोमांचक था।",
          [
            p("hi-cont-leisure-run", "On Tuesdays I go running in the park", "मंगलवार को मैं पार्क में दौड़ने जाता हूँ", ["मंगलवार", "दौड़ने"],
              tip: "…ने जाना means to go to do something. A woman says जाती हूँ.", cue: "फ़ुर्सत में आप क्या करते हैं?", cueEnglish: "What do you do in your free time?",
              nudge: "Say मंगलवार को मैं पार्क में … जाता हूँ.", example: "शनिवार को मैं तैरने जाता हूँ"),
            p("hi-cont-leisure-badminton", "On Sundays we all play badminton", "हम सब रविवार को बैडमिंटन खेलते हैं", ["रविवार", "बैडमिंटन"],
              tip: "खेलना takes the sport directly: बैडमिंटन खेलना.", cue: "आप कौन-सा खेल खेलते हैं?", cueEnglish: "Which sport do you play?",
              nudge: "Say हम सब रविवार को … खेलते हैं.", example: "हम सब शाम को फ़ुटबॉल खेलते हैं"),
            p("hi-cont-leisure-won", "Our team won the match on Sunday", "हमारी टीम रविवार को मैच जीत गई", ["टीम", "जीत"],
              tip: "जीत गई agrees with टीम, which is feminine. जीत जाना means to win.", cue: "आपकी टीम ने कैसा खेला?", cueEnglish: "How did your team play?",
              nudge: "Say हमारी टीम रविवार को मैच … गई.", example: "हमारी टीम कल हार गई"),
            p("hi-cont-leisure-match", "The match was very exciting", "मैच बहुत रोमांचक था", ["मैच", "रोमांचक"],
              tip: "था agrees with मैच, masculine.", cue: "मैच कैसा रहा?", cueEnglish: "How was the match?",
              nudge: "Say मैच बहुत … था.", example: "खेल बहुत अच्छा था")
          ],
          [
            b("hi-cont-leisure-q1", "फ़ुर्सत में आप क्या करते हैं?", "What do you do in your free time?", ["दौड़ने"], "मंगलवार को मैं पार्क में दौड़ने जाता हूँ",
              context: "Priya wears running shoes today.", nudge: "Say what you do and when.",
              rephrase: "मैं पार्क में दौड़ने जाता हूँ।", example: "मंगलवार को मैं पार्क में दौड़ने जाता हूँ।"),
            b("hi-cont-leisure-q2", "आप कौन-सा खेल खेलते हैं?", "Which sport do you play?", ["बैडमिंटन"], "हम सब रविवार को बैडमिंटन खेलते हैं",
              context: "A shuttlecock flies over a wall nearby.", nudge: "Name the sport.",
              rephrase: "हम बैडमिंटन खेलते हैं।", example: "हम सब रविवार को बैडमिंटन खेलते हैं।"),
            b("hi-cont-leisure-q3", "आपकी टीम ने कैसा खेला?", "How did your team play?", ["जीत"], "हमारी टीम रविवार को मैच जीत गई",
              context: "Priya asks about last weekend's game.", nudge: "Say your team won.",
              rephrase: "हमारी टीम जीत गई।", example: "हमारी टीम रविवार को मैच जीत गई।")
          ]),

        t("hi-cont-media", "Shows and podcasts", "📺",
          "Priya asks what you watch and listen to",
          "कल रात मैंने एक बहुत अच्छी फ़िल्म देखी। हिंदी वेब सीरीज़ आजकल बहुत लोकप्रिय हैं। मुझे सफ़र में पॉडकास्ट सुनना पसंद है। दस साल पहले यह सब कुछ नहीं था।",
          [
            p("hi-cont-media-film", "Last night I watched a really good film", "कल रात मैंने एक बहुत अच्छी फ़िल्म देखी", ["फ़िल्म", "देखी"],
              tip: "With ने the verb agrees with the object. फ़िल्म is feminine, so देखी. It is the same for any speaker.", cue: "कल रात आपने क्या देखा?", cueEnglish: "What did you watch last night?",
              nudge: "Say कल रात मैंने एक बहुत अच्छी … देखी.", example: "कल रात मैंने एक नया शो देखा"),
            p("hi-cont-media-series", "Hindi web series are very popular these days", "हिंदी वेब सीरीज़ आजकल बहुत लोकप्रिय हैं", ["सीरीज़", "लोकप्रिय"],
              tip: "सीरीज़ is plural here, so हैं.", cue: "क्या आप हिंदी सीरीज़ देखते हैं?", cueEnglish: "Do you watch Hindi series?",
              nudge: "Say हिंदी वेब सीरीज़ आजकल बहुत … हैं.", example: "हिंदी फ़िल्में आजकल बहुत लोकप्रिय हैं"),
            p("hi-cont-media-podcast", "I like listening to podcasts while travelling", "मुझे सफ़र में पॉडकास्ट सुनना पसंद है", ["सफ़र", "पॉडकास्ट"],
              tip: "मुझे … सुनना पसंद है means I like listening. It is the same for any speaker.", cue: "आप हिंदी की प्रैक्टिस कैसे करते हैं?", cueEnglish: "How do you practice Hindi?",
              nudge: "Say मुझे सफ़र में … सुनना पसंद है.", example: "मुझे चलते हुए गाने सुनना पसंद है"),
            p("hi-cont-media-ago", "Ten years ago all this did not exist", "दस साल पहले यह सब कुछ नहीं था", ["दस", "पहले"],
              tip: "…साल पहले means … years ago. नहीं था means there was not.", cue: "और दस साल पहले?", cueEnglish: "And ten years ago?",
              nudge: "Say दस साल पहले यह सब कुछ … था.", example: "बीस साल पहले यह सब नहीं था")
          ],
          [
            b("hi-cont-media-q1", "कल रात आपने क्या देखा?", "What did you watch last night?", ["फ़िल्म"], "कल रात मैंने एक बहुत अच्छी फ़िल्म देखी",
              context: "Priya is scrolling through a streaming app.", nudge: "Say what you watched, with मैंने.",
              rephrase: "मैंने एक अच्छी फ़िल्म देखी।", example: "कल रात मैंने एक बहुत अच्छी फ़िल्म देखी।"),
            b("hi-cont-media-q2", "क्या आप हिंदी सीरीज़ देखते हैं?", "Do you watch Hindi series?", ["लोकप्रिय"], "हिंदी वेब सीरीज़ आजकल बहुत लोकप्रिय हैं",
              context: "She shows a poster for a new series.", nudge: "Say they are popular.",
              rephrase: "वे आजकल बहुत लोकप्रिय हैं।", example: "हिंदी वेब सीरीज़ आजकल बहुत लोकप्रिय हैं।"),
            b("hi-cont-media-q3", "आप हिंदी की प्रैक्टिस कैसे करते हैं?", "How do you practice Hindi?", ["पॉडकास्ट"], "मुझे सफ़र में पॉडकास्ट सुनना पसंद है",
              context: "Priya notices earphones around your neck.", nudge: "Say what you like listening to.",
              rephrase: "मुझे पॉडकास्ट सुनना पसंद है।", example: "मुझे सफ़र में पॉडकास्ट सुनना पसंद है।")
          ]),

        t("hi-cont-changed", "How life has changed", "⏳",
          "Priya asks how life was before smartphones",
          "बीस साल पहले इंटरनेट नहीं था। तब लोग एक-दूसरे को चिट्ठियाँ लिखते थे। ज़िंदगी बहुत बदल गई है। अब सब कुछ पहले से तेज़ है।",
          [
            p("hi-cont-changed-internet", "Twenty years ago there was no internet", "बीस साल पहले इंटरनेट नहीं था", ["बीस", "इंटरनेट"],
              tip: "नहीं था means there was not. It uses था because इंटरनेट is masculine.", cue: "पहले ज़िंदगी कैसी थी?", cueEnglish: "What was life like before?",
              nudge: "Say बीस साल पहले … नहीं था.", example: "तीस साल पहले मोबाइल फ़ोन नहीं थे"),
            p("hi-cont-changed-letters", "Back then people wrote letters to each other", "तब लोग एक-दूसरे को चिट्ठियाँ लिखते थे", ["चिट्ठियाँ", "लिखते"],
              tip: "…ते थे is the past habitual: used to write.", cue: "तब लोग संपर्क कैसे करते थे?", cueEnglish: "How did people keep in touch back then?",
              nudge: "Say तब लोग एक-दूसरे को … लिखते थे.", example: "तब लोग तार भेजते थे"),
            p("hi-cont-changed-has", "Life has changed a lot", "ज़िंदगी बहुत बदल गई है", ["ज़िंदगी", "बदल"],
              tip: "बदल गई है is the perfect: it has changed and is still so. गई agrees with ज़िंदगी.", cue: "क्या ज़िंदगी पहले जैसी ही है?", cueEnglish: "Is life still the way it was before?",
              nudge: "Say ज़िंदगी बहुत … गई है.", example: "शहर बहुत बदल गया है"),
            p("hi-cont-changed-faster", "Now everything is faster than before", "अब सब कुछ पहले से तेज़ है", ["अब", "तेज़"],
              tip: "पहले से तेज़ means faster than before.", cue: "क्या आपको आज की ज़िंदगी पसंद है?", cueEnglish: "Do you like life today?",
              nudge: "Say अब सब कुछ पहले से … है.", example: "अब सब कुछ आसान है")
          ],
          [
            b("hi-cont-changed-q1", "पहले ज़िंदगी कैसी थी?", "What was life like before?", ["इंटरनेट"], "बीस साल पहले इंटरनेट नहीं था",
              context: "Priya tells you about her mother's youth.", nudge: "Say what did not exist.",
              rephrase: "तब इंटरनेट नहीं था।", example: "बीस साल पहले इंटरनेट नहीं था।"),
            b("hi-cont-changed-q2", "तब लोग संपर्क कैसे करते थे?", "How did people keep in touch back then?", ["चिट्ठियाँ"], "तब लोग एक-दूसरे को चिट्ठियाँ लिखते थे",
              context: "She holds a faded handwritten letter.", nudge: "Say what people used to do, with ते थे.",
              rephrase: "लोग चिट्ठियाँ लिखते थे।", example: "तब लोग एक-दूसरे को चिट्ठियाँ लिखते थे।"),
            b("hi-cont-changed-q3", "क्या ज़िंदगी पहले जैसी ही है?", "Is life still the way it was before?", ["बदल"], "ज़िंदगी बहुत बदल गई है",
              context: "A glowing phone screen lights Priya's face.", nudge: "Say life has changed.",
              rephrase: "ज़िंदगी बदल गई है।", example: "ज़िंदगी बहुत बदल गई है।")
          ]),

        t("hi-cont-travel", "Travel and tourism", "🗺️",
          "Priya asks where you have been and where you would love to go",
          "मैं राजस्थान घूमकर आया हूँ। मुझे हिमाचल के पहाड़ देखने का बहुत मन है। भारत में रेल का सफ़र सस्ता है। गोवा में बहुत सुंदर समुद्र तट हैं।",
          [
            p("hi-cont-travel-rajasthan", "I have visited Rajasthan", "मैं राजस्थान घूमकर आया हूँ", ["राजस्थान", "घूमकर"],
              tip: "घूमकर आना means to have been on a trip. A woman says आई हूँ.", cue: "क्या आप भारत में कहीं घूमे हैं?", cueEnglish: "Have you travelled anywhere in India?",
              nudge: "Say मैं … घूमकर आया हूँ.", example: "मैं केरल घूमकर आया हूँ"),
            p("hi-cont-travel-himachal", "I badly want to see the mountains of Himachal", "मुझे हिमाचल के पहाड़ देखने का बहुत मन है", ["हिमाचल", "पहाड़"],
              tip: "…ने का मन है means feel like doing. It is the same for any speaker.", cue: "आप कहाँ जाना चाहेंगे?", cueEnglish: "Where would you like to go?",
              nudge: "Say मुझे हिमाचल के पहाड़ … का बहुत मन है.", example: "मुझे समुद्र देखने का बहुत मन है"),
            p("hi-cont-travel-train", "Train travel in India is cheap", "भारत में रेल का सफ़र सस्ता है", ["रेल", "सस्ता"],
              tip: "सस्ता agrees with सफ़र, masculine.", cue: "भारत में सफ़र कैसा रहता है?", cueEnglish: "What is travel like in India?",
              nudge: "Say भारत में रेल का सफ़र … है.", example: "बस का सफ़र भी सस्ता है"),
            p("hi-cont-travel-goa", "Goa has many beautiful beaches", "गोवा में बहुत सुंदर समुद्र तट हैं", ["गोवा", "समुद्र"],
              tip: "तट is masculine and plural here, so हैं.", cue: "गोवा में क्या है?", cueEnglish: "What is there in Goa?",
              nudge: "Say गोवा में बहुत सुंदर … तट हैं.", example: "केरल में बहुत सुंदर झीलें हैं")
          ],
          [
            b("hi-cont-travel-q1", "क्या आप भारत में कहीं घूमे हैं?", "Have you travelled anywhere in India?", ["राजस्थान"], "मैं राजस्थान घूमकर आया हूँ",
              context: "Priya spreads out a map of India.", nudge: "Say where you have been.",
              rephrase: "मैं राजस्थान गया हूँ।", example: "मैं राजस्थान घूमकर आया हूँ।"),
            b("hi-cont-travel-q2", "आप कहाँ जाना चाहेंगे?", "Where would you like to go?", ["हिमाचल"], "मुझे हिमाचल के पहाड़ देखने का बहुत मन है",
              context: "She points at the mountains on the map.", nudge: "Say what you feel like seeing.",
              rephrase: "मुझे हिमाचल जाने का मन है।", example: "मुझे हिमाचल के पहाड़ देखने का बहुत मन है।"),
            b("hi-cont-travel-q3", "गोवा में क्या है?", "What is there in Goa?", ["समुद्र"], "गोवा में बहुत सुंदर समुद्र तट हैं",
              context: "Priya shows a photo of a palm-lined beach.", nudge: "Say what Goa has.",
              rephrase: "गोवा में समुद्र तट हैं।", example: "गोवा में बहुत सुंदर समुद्र तट हैं।")
          ]),

        // MARK: Global contexts (glob)

        t("hi-glob-global", "Global communication", "🌐",
          "Priya asks how you stay in touch with the world",
          "ख़बरें कुछ ही सेकंड में पहुँच जाती हैं। मैं दूसरे देशों के लोगों से बात करता हूँ। आज दूसरी भाषा जानना बहुत ज़रूरी है। हम वीडियो कॉल से एक-दूसरे के संपर्क में रहते हैं।",
          [
            p("hi-glob-global-news", "News reaches us in just a few seconds", "ख़बरें कुछ ही सेकंड में पहुँच जाती हैं", ["ख़बरें", "सेकंड"],
              tip: "कुछ ही means just a few. पहुँच जाना means to reach.", cue: "ख़बरें कितनी जल्दी पहुँचती हैं?", cueEnglish: "How fast does news reach us?",
              nudge: "Say ख़बरें कुछ ही … में पहुँच जाती हैं.", example: "संदेश कुछ ही पल में पहुँच जाता है"),
            p("hi-glob-global-people", "I talk to people from other countries", "मैं दूसरे देशों के लोगों से बात करता हूँ", ["दूसरे", "लोगों"],
              tip: "देशों and लोगों are oblique plurals before के and से. A woman says करती हूँ.", cue: "आप दुनिया में किन लोगों से बात करते हैं?", cueEnglish: "Who do you talk to around the world?",
              nudge: "Say मैं दूसरे देशों के … से बात करता हूँ.", example: "मैं अलग-अलग देशों के दोस्तों से बात करता हूँ"),
            p("hi-glob-global-language", "Today it is very important to know another language", "आज दूसरी भाषा जानना बहुत ज़रूरी है", ["भाषा", "जानना"],
              tip: "दूसरी agrees with भाषा, feminine.", cue: "आप हिंदी क्यों सीख रहे हैं?", cueEnglish: "Why are you learning Hindi?",
              nudge: "Say आज दूसरी … जानना बहुत ज़रूरी है.", example: "आज कई भाषाएँ जानना ज़रूरी है"),
            p("hi-glob-global-video", "We keep in touch with each other by video call", "हम वीडियो कॉल से एक-दूसरे के संपर्क में रहते हैं", ["वीडियो", "संपर्क"],
              tip: "के संपर्क में रहना means to stay in touch with.", cue: "आप अपने परिवार से कैसे बात करते हैं?", cueEnglish: "How do you talk to your family?",
              nudge: "Say हम वीडियो … से एक-दूसरे के संपर्क में रहते हैं.", example: "हम फ़ोन से संपर्क में रहते हैं")
          ],
          [
            b("hi-glob-global-q1", "ख़बरें कितनी जल्दी पहुँचती हैं?", "How fast does news reach us?", ["सेकंड"], "ख़बरें कुछ ही सेकंड में पहुँच जाती हैं",
              context: "Priya's phone buzzes with a news alert.", nudge: "Say how quickly.",
              rephrase: "कुछ ही सेकंड में।", example: "ख़बरें कुछ ही सेकंड में पहुँच जाती हैं।"),
            b("hi-glob-global-q2", "आप दुनिया में किन लोगों से बात करते हैं?", "Who do you talk to around the world?", ["लोगों"], "मैं दूसरे देशों के लोगों से बात करता हूँ",
              context: "She sees a video chat open on your laptop.", nudge: "Say you talk to people from other countries.",
              rephrase: "मैं दूसरे देशों के लोगों से बात करता हूँ।", example: "मैं दूसरे देशों के लोगों से बात करता हूँ।"),
            b("hi-glob-global-q3", "आप अपने परिवार से कैसे बात करते हैं?", "How do you talk to your family?", ["वीडियो"], "हम वीडियो कॉल से एक-दूसरे के संपर्क में रहते हैं",
              context: "Priya smiles at a photo of your family.", nudge: "Say how you keep in touch.",
              rephrase: "हम वीडियो कॉल करते हैं।", example: "हम वीडियो कॉल से एक-दूसरे के संपर्क में रहते हैं।")
          ]),

        t("hi-glob-climate", "Climate and nature", "🌍",
          "Priya asks what should change for the planet",
          "जलवायु परिवर्तन सभी को प्रभावित करता है। अब गर्मी पहले से ज़्यादा पड़ती है। हमें जंगलों को बचाना होगा। हमें कचरे का दोबारा इस्तेमाल करना चाहिए।",
          [
            p("hi-glob-climate-affects", "Climate change affects everyone", "जलवायु परिवर्तन सभी को प्रभावित करता है", ["जलवायु", "प्रभावित"],
              tip: "जलवायु परिवर्तन is climate change. करता agrees with परिवर्तन, masculine.", cue: "कौन-सी समस्या सबसे गंभीर है?", cueEnglish: "Which problem is the most serious?",
              nudge: "Say जलवायु परिवर्तन सभी को … करता है.", example: "प्रदूषण सभी को प्रभावित करता है"),
            p("hi-glob-climate-heat", "It gets hotter now than before", "अब गर्मी पहले से ज़्यादा पड़ती है", ["गर्मी", "पहले"],
              tip: "गर्मी पड़ना means the heat sets in. पहले से ज़्यादा means more than before.", cue: "क्या आपको मौसम में बदलाव दिखता है?", cueEnglish: "Do you notice a change in the weather?",
              nudge: "Say अब गर्मी पहले से … पड़ती है.", example: "अब बारिश पहले से कम होती है"),
            p("hi-glob-climate-forests", "We will have to protect the forests", "हमें जंगलों को बचाना होगा", ["जंगलों", "बचाना"],
              tip: "…ना होगा means will have to. हमें is to us.", cue: "हमें क्या करना होगा?", cueEnglish: "What will we have to do?",
              nudge: "Say हमें … को बचाना होगा.", example: "हमें पेड़ों को बचाना होगा"),
            p("hi-glob-climate-reuse", "We should reuse waste", "हमें कचरे का दोबारा इस्तेमाल करना चाहिए", ["कचरे", "दोबारा"],
              tip: "दोबारा means again. का इस्तेमाल करना means to use.", cue: "क्या आप रीसाइकल करते हैं?", cueEnglish: "Do you recycle?",
              nudge: "Say हमें कचरे का … इस्तेमाल करना चाहिए.", example: "हमें प्लास्टिक का कम इस्तेमाल करना चाहिए")
          ],
          [
            b("hi-glob-climate-q1", "कौन-सी समस्या सबसे गंभीर है?", "Which problem is the most serious?", ["जलवायु"], "जलवायु परिवर्तन सभी को प्रभावित करता है",
              context: "Priya looks at a news photo of a dry riverbed.", nudge: "Name the problem.",
              rephrase: "जलवायु परिवर्तन सबसे गंभीर है।", example: "जलवायु परिवर्तन सभी को प्रभावित करता है।"),
            b("hi-glob-climate-q2", "क्या आपको मौसम में बदलाव दिखता है?", "Do you notice a change in the weather?", ["गर्मी"], "अब गर्मी पहले से ज़्यादा पड़ती है",
              context: "A hot wind blows across the harbor.", nudge: "Say what has changed.",
              rephrase: "हाँ, अब ज़्यादा गर्मी पड़ती है।", example: "अब गर्मी पहले से ज़्यादा पड़ती है।"),
            b("hi-glob-climate-q3", "हमें क्या करना होगा?", "What will we have to do?", ["जंगलों"], "हमें जंगलों को बचाना होगा",
              context: "Priya points at a green hillside in the distance.", nudge: "Say what we must protect.",
              rephrase: "हमें जंगल बचाने होंगे।", example: "हमें जंगलों को बचाना होगा।")
          ]),

        t("hi-glob-history", "History and identity", "📜",
          "Priya asks about the history behind a place",
          "अंग्रेज़ों के शासन ने भारत को बहुत बदल दिया। भारत उन्नीस सौ सैंतालीस में आज़ाद हुआ। मुग़ल काल में कई भव्य इमारतें बनाई गई थीं। मेरे परदादा नाव से दूसरे देश गए थे।",
          [
            p("hi-glob-hist-british", "British rule changed India a great deal", "अंग्रेज़ों के शासन ने भारत को बहुत बदल दिया", ["अंग्रेज़ों", "शासन"],
              tip: "बदल दिया is a compound verb: it gives a sense of a complete change. ने goes with शासन.", cue: "यहाँ अतीत में क्या हुआ था?", cueEnglish: "What happened here in the past?",
              nudge: "Say अंग्रेज़ों के शासन ने भारत को … बदल दिया.", example: "युद्ध ने देश को बहुत बदल दिया"),
            p("hi-glob-hist-1947", "India became independent in 1947", "भारत उन्नीस सौ सैंतालीस में आज़ाद हुआ", ["भारत", "आज़ाद"],
              tip: "आज़ाद हुआ means became free. उन्नीस सौ सैंतालीस is nineteen forty-seven.", cue: "भारत कब आज़ाद हुआ?", cueEnglish: "When did India become independent?",
              nudge: "Say भारत उन्नीस सौ … में आज़ाद हुआ.", example: "भारत उन्नीस सौ सैंतालीस में आज़ाद हुआ"),
            p("hi-glob-hist-mughal", "Many grand buildings were built in the Mughal period", "मुग़ल काल में कई भव्य इमारतें बनाई गई थीं", ["मुग़ल", "इमारतें"],
              tip: "बनाई गई थीं is the past passive. It agrees with इमारतें, feminine plural.", cue: "उस समय शहर कैसे थे?", cueEnglish: "What were the cities like then?",
              nudge: "Say मुग़ल काल में कई भव्य इमारतें … गई थीं.", example: "उस समय कई किले बनाए गए थे"),
            p("hi-glob-hist-greatgrandfather", "My great-grandfather went to another country by boat", "मेरे परदादा नाव से दूसरे देश गए थे", ["परदादा", "नाव"],
              tip: "गए थे is plural to show respect for an elder. नाव से means by boat.", cue: "आपका परिवार कहाँ से आया है?", cueEnglish: "Where does your family come from?",
              nudge: "Say मेरे परदादा … से दूसरे देश गए थे.", example: "मेरे दादाजी रेल से शहर आए थे")
          ],
          [
            b("hi-glob-hist-q1", "यहाँ अतीत में क्या हुआ था?", "What happened here in the past?", ["शासन"], "अंग्रेज़ों के शासन ने भारत को बहुत बदल दिया",
              context: "Priya stands before an old colonial building.", nudge: "Say what changed the country.",
              rephrase: "अंग्रेज़ों के शासन ने भारत को बदल दिया।", example: "अंग्रेज़ों के शासन ने भारत को बहुत बदल दिया।"),
            b("hi-glob-hist-q2", "भारत कब आज़ाद हुआ?", "When did India become independent?", ["सैंतालीस"], "भारत उन्नीस सौ सैंतालीस में आज़ाद हुआ",
              context: "A tricolor flag flutters above the harbor.", nudge: "Say the year in words.",
              rephrase: "उन्नीस सौ सैंतालीस में।", example: "भारत उन्नीस सौ सैंतालीस में आज़ाद हुआ।"),
            b("hi-glob-hist-q3", "आपका परिवार कहाँ से आया है?", "Where does your family come from?", ["परदादा"], "मेरे परदादा नाव से दूसरे देश गए थे",
              context: "Priya asks about your family's story.", nudge: "Say how your great-grandfather travelled.",
              rephrase: "मेरे परदादा नाव से आए थे।", example: "मेरे परदादा नाव से दूसरे देश गए थे।")
          ]),

        t("hi-glob-policy", "Policy and planning", "🏙️",
          "Priya asks what the city should do, and what you would do as mayor",
          "सरकार को सार्वजनिक परिवहन में ज़्यादा निवेश करना चाहिए। अगर मैं मेयर होता, तो पार्कों की संख्या बढ़ाता। अगर साइकिलें बढ़ेंगी, तो ट्रैफ़िक घटेगा। लेख के अनुसार शहर की आबादी तेज़ी से बढ़ रही है।",
          [
            p("hi-glob-policy-invest", "The government should invest more in public transport", "सरकार को सार्वजनिक परिवहन में ज़्यादा निवेश करना चाहिए", ["सरकार", "परिवहन"],
              tip: "…को … करना चाहिए means should do. सरकार को marks who should act.", cue: "शहर को क्या करना चाहिए?", cueEnglish: "What should the city do?",
              nudge: "Say सरकार को … परिवहन में ज़्यादा निवेश करना चाहिए.", example: "सरकार को स्कूलों में ज़्यादा निवेश करना चाहिए"),
            p("hi-glob-policy-mayor", "If I were mayor, I would increase the number of parks", "अगर मैं मेयर होता, तो पार्कों की संख्या बढ़ाता", ["मेयर", "पार्कों"],
              tip: "अगर … होता, तो … बढ़ाता is the unreal condition. A woman says होती and बढ़ाती.", cue: "अगर आप मेयर होते, तो क्या करते?", cueEnglish: "If you were mayor, what would you do?",
              nudge: "Say अगर मैं मेयर होता, तो … की संख्या बढ़ाता.", example: "अगर मैं मेयर होता, तो सड़कों की संख्या बढ़ाता"),
            p("hi-glob-policy-bikes", "If bicycles increase, traffic will go down", "अगर साइकिलें बढ़ेंगी, तो ट्रैफ़िक घटेगा", ["साइकिलें", "घटेगा"],
              tip: "अगर with a future verb in both parts is a real possibility.", cue: "ट्रैफ़िक कैसे कम होगा?", cueEnglish: "How will traffic go down?",
              nudge: "Say अगर साइकिलें बढ़ेंगी, तो ट्रैफ़िक … घटेगा.", example: "अगर बसें बढ़ेंगी, तो कारें घटेंगी"),
            p("hi-glob-policy-article", "According to the article, the city's population is growing fast", "लेख के अनुसार शहर की आबादी तेज़ी से बढ़ रही है", ["अनुसार", "आबादी"],
              tip: "के अनुसार means according to. आबादी is feminine, so बढ़ रही है.", cue: "ख़बर में क्या लिखा है?", cueEnglish: "What does the news say?",
              nudge: "Say लेख के अनुसार शहर की आबादी … बढ़ रही है.", example: "रिपोर्ट के अनुसार शहर तेज़ी से बढ़ रहा है")
          ],
          [
            b("hi-glob-policy-q1", "शहर को क्या करना चाहिए?", "What should the city do?", ["परिवहन"], "सरकार को सार्वजनिक परिवहन में ज़्यादा निवेश करना चाहिए",
              context: "Priya waits at a crowded bus stop.", nudge: "Say what the government should do.",
              rephrase: "सरकार को परिवहन में निवेश करना चाहिए।", example: "सरकार को सार्वजनिक परिवहन में ज़्यादा निवेश करना चाहिए।"),
            b("hi-glob-policy-q2", "अगर आप मेयर होते, तो क्या करते?", "If you were mayor, what would you do?", ["पार्कों"], "अगर मैं मेयर होता, तो पार्कों की संख्या बढ़ाता",
              context: "She laughs and hands you a pretend mayor's badge.", nudge: "Use अगर मैं मेयर होता, तो …",
              rephrase: "मैं पार्क बढ़ाता।", example: "अगर मैं मेयर होता, तो पार्कों की संख्या बढ़ाता।"),
            b("hi-glob-policy-q3", "ख़बर में क्या लिखा है?", "What does the news say?", ["आबादी"], "लेख के अनुसार शहर की आबादी तेज़ी से बढ़ रही है",
              context: "Priya unfolds a newspaper on the harbor wall.", nudge: "Report what the article says.",
              rephrase: "शहर की आबादी बढ़ रही है।", example: "लेख के अनुसार शहर की आबादी तेज़ी से बढ़ रही है।")
          ]),

        t("hi-glob-argue", "Making your argument", "🧠",
          "Priya asks you to take a side and defend it",
          "सबसे पहले, यह तरीक़ा सस्ता है। एक तरफ़ यह तेज़ है, तो दूसरी तरफ़ महँगा भी है। उदाहरण के लिए, बस हर दस मिनट में आती है। अंत में, मेरी राय में यह फ़ायदेमंद है।",
          [
            p("hi-glob-argue-first", "First of all, this method is cheap", "सबसे पहले, यह तरीक़ा सस्ता है", ["पहले", "सस्ता"],
              tip: "सबसे पहले opens an argument: first of all.", cue: "आप ऐसा क्यों मानते हैं?", cueEnglish: "Why do you think so?",
              nudge: "Say सबसे पहले, यह तरीक़ा … है.", example: "सबसे पहले, यह तरीक़ा आसान है"),
            p("hi-glob-argue-sides", "On one hand it is fast, on the other it is also expensive", "एक तरफ़ यह तेज़ है, तो दूसरी तरफ़ महँगा भी है", ["तरफ़", "महँगा"],
              tip: "एक तरफ़ … दूसरी तरफ़ … means on one hand … on the other hand ….", cue: "क्या इसके फ़ायदे और नुकसान दोनों हैं?", cueEnglish: "Does it have both advantages and disadvantages?",
              nudge: "Say एक तरफ़ यह तेज़ है, तो दूसरी तरफ़ … भी है.", example: "एक तरफ़ यह सस्ता है, तो दूसरी तरफ़ धीमा भी है"),
            p("hi-glob-argue-example", "For example, the bus comes every ten minutes", "उदाहरण के लिए, बस हर दस मिनट में आती है", ["उदाहरण", "बस"],
              tip: "उदाहरण के लिए introduces evidence: for example.", cue: "क्या आप कोई उदाहरण दे सकते हैं?", cueEnglish: "Can you give an example?",
              nudge: "Say उदाहरण के लिए, बस हर दस मिनट में … है.", example: "उदाहरण के लिए, मेट्रो हर पाँच मिनट में आती है"),
            p("hi-glob-argue-conclude", "In the end, in my opinion this is beneficial", "अंत में, मेरी राय में यह फ़ायदेमंद है", ["राय", "फ़ायदेमंद"],
              tip: "अंत में closes an argument. मेरी राय में means in my opinion.", cue: "तो आपकी राय क्या है?", cueEnglish: "So what is your opinion?",
              nudge: "Say अंत में, मेरी राय में यह … है.", example: "अंत में, मेरी राय में यह ठीक है")
          ],
          [
            b("hi-glob-argue-q1", "आप ऐसा क्यों मानते हैं?", "Why do you think so?", ["सस्ता"], "सबसे पहले, यह तरीक़ा सस्ता है",
              context: "Priya leans in to hear your reasons.", nudge: "Open with सबसे पहले.",
              rephrase: "सबसे पहले, यह सस्ता है।", example: "सबसे पहले, यह तरीक़ा सस्ता है।"),
            b("hi-glob-argue-q2", "क्या इसके फ़ायदे और नुकसान दोनों हैं?", "Does it have both advantages and disadvantages?", ["महँगा"], "एक तरफ़ यह तेज़ है, तो दूसरी तरफ़ महँगा भी है",
              context: "She holds up two fingers for two sides.", nudge: "Use एक तरफ़ … दूसरी तरफ़ ….",
              rephrase: "यह तेज़ है, पर महँगा भी है।", example: "एक तरफ़ यह तेज़ है, तो दूसरी तरफ़ महँगा भी है।"),
            b("hi-glob-argue-q3", "तो आपकी राय क्या है?", "So what is your opinion?", ["फ़ायदेमंद"], "अंत में, मेरी राय में यह फ़ायदेमंद है",
              context: "Everyone waits for your conclusion.", nudge: "Close with अंत में.",
              rephrase: "मेरी राय में यह फ़ायदेमंद है।", example: "अंत में, मेरी राय में यह फ़ायदेमंद है।")
          ]),

        // MARK: Skills for presentations, follow-up questions, and cultural comparison (skill)

        t("hi-skill-cultural", "Products, practices, perspectives", "🔍",
          "Priya asks how a custom in one place compares to yours",
          "भारत में लोग मेहमानों को पहले खाना खिलाते हैं। हमारे परिवार में यह एक पुरानी परंपरा है। इससे पता चलता है कि हमारे लिए परिवार कितना ज़रूरी है। अमेरिका में लोग खाना जल्दी खा लेते हैं।",
          [
            p("hi-skill-cult-guests", "In India people feed the guests first", "भारत में लोग मेहमानों को पहले खाना खिलाते हैं", ["मेहमानों", "खिलाते"],
              tip: "खिलाना means to feed. मेहमानों is the oblique plural before को.", cue: "आपके यहाँ मेहमानों का स्वागत कैसे होता है?", cueEnglish: "How are guests welcomed where you are?",
              nudge: "Say भारत में लोग मेहमानों को पहले खाना … हैं.", example: "भारत में लोग मेहमानों को चाय पिलाते हैं"),
            p("hi-skill-cult-tradition", "In our family this is an old tradition", "हमारे परिवार में यह एक पुरानी परंपरा है", ["परिवार", "परंपरा"],
              tip: "पुरानी agrees with परंपरा, feminine.", cue: "क्या यह आपके यहाँ रिवाज है?", cueEnglish: "Is this a custom where you are?",
              nudge: "Say हमारे परिवार में यह एक पुरानी … है.", example: "हमारे घर में यह एक पुरानी आदत है"),
            p("hi-skill-cult-shows", "This shows how important family is to us", "इससे पता चलता है कि हमारे लिए परिवार कितना ज़रूरी है", ["पता", "परिवार"],
              tip: "इससे पता चलता है कि means this shows that. कितना ज़रूरी means how important.", cue: "इसका क्या मतलब है?", cueEnglish: "What does that mean?",
              nudge: "Say इससे पता चलता है कि हमारे लिए … कितना ज़रूरी है.", example: "इससे पता चलता है कि हमारे लिए मेहमान कितने ज़रूरी हैं"),
            p("hi-skill-cult-faster", "In America people eat food quickly", "अमेरिका में लोग खाना जल्दी खा लेते हैं", ["अमेरिका", "जल्दी"],
              tip: "खा लेना is a compound verb: to eat up, to finish eating.", cue: "और आपके देश में?", cueEnglish: "And in your country?",
              nudge: "Say अमेरिका में लोग खाना … खा लेते हैं.", example: "मेरे देश में लोग खाना धीरे खाते हैं")
          ],
          [
            b("hi-skill-cult-q1", "क्या यह आपके यहाँ रिवाज है?", "Is this a custom where you are?", ["परंपरा"], "हमारे परिवार में यह एक पुरानी परंपरा है",
              context: "Priya has just put a plate in front of you.", nudge: "Say it is a family tradition.",
              rephrase: "यह हमारी परंपरा है।", example: "हमारे परिवार में यह एक पुरानी परंपरा है।"),
            b("hi-skill-cult-q2", "इसका क्या मतलब है?", "What does that mean?", ["पता"], "इससे पता चलता है कि हमारे लिए परिवार कितना ज़रूरी है",
              context: "She asks what lies behind the custom.", nudge: "Say what it shows.",
              rephrase: "इससे पता चलता है कि परिवार ज़रूरी है।", example: "इससे पता चलता है कि हमारे लिए परिवार कितना ज़रूरी है।"),
            b("hi-skill-cult-q3", "और आपके देश में?", "And in your country?", ["अमेरिका"], "अमेरिका में लोग खाना जल्दी खा लेते हैं",
              context: "Priya wants a comparison.", nudge: "Compare with another country.",
              rephrase: "अमेरिका में लोग जल्दी खाते हैं।", example: "अमेरिका में लोग खाना जल्दी खा लेते हैं।")
          ]),

        t("hi-skill-qa", "Answering follow-up questions", "🎙️",
          "Priya asks follow-up questions about your research",
          "मुझे यह जानकारी एक लेख में मिली। मुझे यह जानकर हैरानी हुई कि आँकड़ा इतना ज़्यादा था। मेरा स्रोत एक इंटरव्यू है। मेरे विचार से संस्कृति समय के साथ बदलती है।",
          [
            p("hi-skill-qa-source", "I found this information in an article", "मुझे यह जानकारी एक लेख में मिली", ["जानकारी", "लेख"],
              tip: "मुझे … मिली means I got. मिली agrees with जानकारी, feminine. It is the same for any speaker.", cue: "आपको यह जानकारी कहाँ मिली?", cueEnglish: "Where did you find this information?",
              nudge: "Say मुझे यह जानकारी एक … में मिली.", example: "मुझे यह ख़बर एक वेबसाइट पर मिली"),
            p("hi-skill-qa-surprise", "I was surprised to learn that the figure was so high", "मुझे यह जानकर हैरानी हुई कि आँकड़ा इतना ज़्यादा था", ["हैरानी", "आँकड़ा"],
              tip: "जानकर means on learning. हैरानी होना means to be surprised.", cue: "आपको किस बात ने चौंकाया?", cueEnglish: "What surprised you?",
              nudge: "Say मुझे यह जानकर … हुई कि आँकड़ा इतना ज़्यादा था.", example: "मुझे यह जानकर ख़ुशी हुई कि सब ठीक है"),
            p("hi-skill-qa-interview", "My source is an interview", "मेरा स्रोत एक इंटरव्यू है", ["स्रोत", "इंटरव्यू"],
              tip: "स्रोत means a source.", cue: "आपका स्रोत क्या है?", cueEnglish: "What is your source?",
              nudge: "Say मेरा स्रोत एक … है.", example: "मेरा स्रोत एक किताब है"),
            p("hi-skill-qa-culture", "In my view culture changes with time", "मेरे विचार से संस्कृति समय के साथ बदलती है", ["संस्कृति", "बदलती"],
              tip: "मेरे विचार से means in my view. बदलती agrees with संस्कृति, feminine.", cue: "और संस्कृति के बारे में आप क्या सोचते हैं?", cueEnglish: "And what do you think about culture?",
              nudge: "Say मेरे विचार से संस्कृति समय के साथ … है.", example: "मेरे विचार से भाषा भी समय के साथ बदलती है")
          ],
          [
            b("hi-skill-qa-q1", "आपको यह जानकारी कहाँ मिली?", "Where did you find this information?", ["लेख"], "मुझे यह जानकारी एक लेख में मिली",
              context: "Priya looks over the notes for your project.", nudge: "Say where you found it.",
              rephrase: "मुझे यह एक लेख में मिली।", example: "मुझे यह जानकारी एक लेख में मिली।"),
            b("hi-skill-qa-q2", "आपको किस बात ने चौंकाया?", "What surprised you?", ["आँकड़ा"], "मुझे यह जानकर हैरानी हुई कि आँकड़ा इतना ज़्यादा था",
              context: "She points at a number on your chart.", nudge: "Say what surprised you, with जानकर.",
              rephrase: "आँकड़ा बहुत ज़्यादा था।", example: "मुझे यह जानकर हैरानी हुई कि आँकड़ा इतना ज़्यादा था।"),
            b("hi-skill-qa-q3", "आपका स्रोत क्या है?", "What is your source?", ["इंटरव्यू"], "मेरा स्रोत एक इंटरव्यू है",
              context: "Priya wants to check your sources.", nudge: "Name your source.",
              rephrase: "मेरा स्रोत इंटरव्यू है।", example: "मेरा स्रोत एक इंटरव्यू है।")
          ]),

        t("hi-skill-talk", "A one-minute talk", "🎤",
          "Priya asks you to present on a topic you researched",
          "आज मैं आपसे एक ज़रूरी विषय पर बात कर रहा हूँ। मेरी राय में खाना परिवारों को जोड़ता है। अंत में, मेरी आपसे एक छोटी-सी सलाह है। मेरी बात सुनने के लिए आप सबका बहुत-बहुत धन्यवाद।",
          [
            p("hi-skill-talk-open", "Today I am talking to you about an important topic", "आज मैं आपसे एक ज़रूरी विषय पर बात कर रहा हूँ", ["ज़रूरी", "विषय"],
              tip: "…रहा हूँ is the present progressive. A woman says कर रही हूँ.", cue: "कृपया अपना विषय बताइए।", cueEnglish: "Please tell us your topic.",
              nudge: "Say आज मैं आपसे एक … विषय पर बात कर रहा हूँ.", example: "आज मैं आपसे अपने शहर के बारे में बात कर रहा हूँ"),
            p("hi-skill-talk-opinion", "In my opinion, food brings families together", "मेरी राय में खाना परिवारों को जोड़ता है", ["राय", "जोड़ता"],
              tip: "जोड़ता agrees with खाना, masculine. परिवारों is the oblique plural before को.", cue: "आपकी क्या राय है?", cueEnglish: "What is your opinion?",
              nudge: "Say मेरी राय में खाना परिवारों को … है.", example: "मेरी राय में संगीत लोगों को जोड़ता है"),
            p("hi-skill-talk-advice", "In closing, I have a small piece of advice for you", "अंत में, मेरी आपसे एक छोटी-सी सलाह है", ["अंत", "सलाह"],
              tip: "मेरी … सलाह है means I have some advice. It is the same for any speaker.", cue: "आप अपनी बात कैसे ख़त्म करेंगे?", cueEnglish: "How will you end your talk?",
              nudge: "Say अंत में, मेरी आपसे एक छोटी-सी … है.", example: "अंत में, मेरी आपसे एक छोटी-सी प्रार्थना है"),
            p("hi-skill-talk-thanks", "Thank you all very much for listening to me", "मेरी बात सुनने के लिए आप सबका बहुत-बहुत धन्यवाद", ["सुनने", "धन्यवाद"],
              tip: "…ने के लिए means for doing. आप सबका is the polite way to thank everyone.", cue: "आपने बहुत अच्छा भाषण दिया।", cueEnglish: "You gave a very good talk.",
              nudge: "Say मेरी बात … के लिए आप सबका बहुत-बहुत धन्यवाद.", example: "आप सबका बहुत धन्यवाद")
          ],
          [
            b("hi-skill-talk-q1", "कृपया अपना विषय बताइए।", "Please tell us your topic.", ["विषय"], "आज मैं आपसे एक ज़रूरी विषय पर बात कर रहा हूँ",
              context: "Priya invites you to the front of the room.", nudge: "Open your talk and name the topic.",
              rephrase: "आज मैं एक ज़रूरी विषय पर बात कर रहा हूँ।", example: "आज मैं आपसे एक ज़रूरी विषय पर बात कर रहा हूँ।"),
            b("hi-skill-talk-q2", "आपकी क्या राय है?", "What is your opinion?", ["जोड़ता"], "मेरी राय में खाना परिवारों को जोड़ता है",
              context: "The audience listens closely.", nudge: "Give your opinion, with मेरी राय में.",
              rephrase: "खाना परिवारों को जोड़ता है।", example: "मेरी राय में खाना परिवारों को जोड़ता है।"),
            b("hi-skill-talk-q3", "आप अपनी बात कैसे ख़त्म करेंगे?", "How will you end your talk?", ["सलाह"], "अंत में, मेरी आपसे एक छोटी-सी सलाह है",
              context: "Priya signals that you have thirty seconds left.", nudge: "Close with अंत में.",
              rephrase: "मेरी आपसे एक सलाह है।", example: "अंत में, मेरी आपसे एक छोटी-सी सलाह है।")
          ])
    ]

    /// Grammar lessons that sit in the later culture stage. The rest of the grammar lessons are community stage.
    static let lateGrammar: Set<String> = [
        "hi-gram-compare", "hi-gram-cond", "hi-gram-perfect",
        "hi-gram-relative", "hi-gram-subj", "hi-gram-passive"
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
