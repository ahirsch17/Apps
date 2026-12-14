import Foundation

/// Mandarin curriculum: 22 scenes across 5 college stages (101–401) and all 7 AP thematic units.
/// Guide: Lin (林). Uses Apple NLTokenizer(.simplifiedChinese) inside SpeechGrade & WarmupBank.
enum MandarinPath {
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
        // Cold-start Mandarin: three short lines only. Age / “nice to meet you” wait until the next chapter.
        t("zh-you", "Introducing yourself", "👋", unit: .foundation, stage: .survive, scene: "scene_cafe",
          situation: "Lin greets you at the tea shop. Just hello, your name, and where you're from",
          tensePlain: "你好。我叫… 我从国外来。",
          phrases: [
            p("zh-you-hello", "Hello", "你好", ["你好"],
              tip: "Nǐ hǎo — two syllables, third tone then third (often sounds like rising). Say it back when she greets you.",
              cue: "你好！", cueEnglish: "Hello!"),
            p("zh-you-name", "My name is…", "我叫…", ["我", "叫"],
              tip: "我 = I. 叫 = am called. Runs together: 我叫 + your name.",
              cue: "你叫什么名字？", cueEnglish: "What is your name?",
              nudge: "Start with 我叫…", example: "我叫艾利克斯"),
            p("zh-you-from", "I come from abroad", "我从国外来", ["国外", "来"],
              tip: "从 = from. 国外 = abroad. 来 = come. 我从国外来 — no extra spaces in speech.",
              cue: "你从哪里来？", cueEnglish: "Where do you come from?",
              nudge: "从 + place + 来.")
          ],
          beats: [
            PathBeat(id: "zh-you-q0", ask: "你好！", askEnglish: "Hello!", accept: ["你好"], coach: "你好",
                     storyContext: "", confirmsBack: true, sceneOverlay: "kw_cafe"),
            b("zh-you-q1", "你叫什么名字？", "What is your name?", ["我+叫", "叫"], "我叫…",
              nudge: "我叫 + your name.",
              rephrase: "我叫 + your name.",
              example: "我叫山姆"),
            b("zh-you-q2", "你从哪里来？", "Where are you from?", ["国外", "来"], "我从国外来",
              nudge: "我从国外来。",
              rephrase: "我从国外来。")
          ]),

        t("zh-feel", "How are you", "💬", unit: .foundation, stage: .survive, scene: "scene_terrace",
          situation: "Second morning — how you feel, then age if she asks",
          tensePlain: "我很好。我有点累。我有点紧张。我今年二十岁。",
          phrases: [
            p("zh-feel-ok", "I am doing great", "我今天很好", ["今天", "很好"],
              cue: "你好吗？", cueEnglish: "How are you?",
              nudge: "Use 很好."),
            p("zh-feel-tired", "I'm a little tired", "我今天有点累", ["有点", "累"],
              cue: "你累吗？", cueEnglish: "Are you tired?",
              nudge: "有点累 = a little tired."),
            p("zh-feel-nerv", "I feel a bit nervous", "我心里有点紧张", ["有点", "紧张"],
              cue: "你紧张吗？", cueEnglish: "Are you nervous?",
              nudge: "紧张 = nervous."),
            p("zh-feel-you", "And how about you?", "那你今天怎么样？", ["你", "怎么样"],
              cue: "我很好。", cueEnglish: "She said she's well.",
              nudge: "Ask how she is doing."),
            p("zh-feel-age", "I'm twenty years old", "我今年二十岁", ["二十", "岁"],
              tip: "二十 = 20 (二 + 十). 岁 = years old. 今年 = this year. Swap 二十 for your number (use 两 for 2).",
              cue: "你今年多大？", cueEnglish: "How old are you?",
              nudge: "Number + 岁.",
              gloss: "我 = I · 今年 = this year · 二十 = 20 · 岁 = years old"),
            p("zh-feel-meet", "Nice to meet you", "很高兴认识你", ["高兴", "认识"],
              tip: "很高兴 = very happy. 认识 = know/meet. Warm reply when she says her name.",
              cue: "我叫林。", cueEnglish: "She told you her name.",
              nudge: "Literally: very happy to know you.")
          ],
          beats: [
            b("zh-feel-q1", "你今天感觉怎么样？", "How are you feeling today?", ["很好", "累", "紧张"], "我今天很好",
              context: "Morning sun hits the bamboo terrace.",
              nudge: "Say how you feel today.",
              rephrase: "我很好, 我有点累, or 我有点紧张。"),
            b("zh-feel-q2", "昨晚坐车累不累？", "Tired from the ride last night?", ["累", "很好"], "我今天有点累",
              context: "The train arrived late.",
              nudge: "Answer with 累 or 很好.",
              rephrase: "我有点累。"),
            b("zh-feel-q3", "第一天说话紧张吗？", "Nervous speaking on day one?", ["紧张", "很好"], "我心里有点紧张",
              context: "Signs outside are all in characters.",
              nudge: "Share if you feel nervous or good.",
              rephrase: "我有点紧张。"),
            b("zh-feel-q4", "你今年多大？", "How old are you?", ["岁"], "我今年二十岁",
              nudge: "Your age — 今年 + number + 岁.",
              rephrase: "我今年二十岁。"),
            b("zh-feel-q5", "我叫林。", "I'm Lin.", ["高兴", "认识"], "很高兴认识你",
              nudge: "Nice to meet you.",
              rephrase: "很高兴认识你。")
          ]),

        t("zh-weather", "Weather", "🌤", unit: .foundation, stage: .survive, scene: "scene_plaza",
          situation: "Checking the sky outside the teahouse",
          tensePlain: "今天是晴天。外面很冷。今天很暖和。外面正在下雨。",
          phrases: [
            p("zh-wx-sun", "Today is sunny", "今天是个大晴天", ["今天", "晴天"],
              cue: "今天天气怎么样？", cueEnglish: "How's the weather today?"),
            p("zh-wx-cold", "Outside it is cold", "今天外面很冷", ["外面", "冷"],
              cue: "外面冷吗？", cueEnglish: "Is it cold outside?"),
            p("zh-wx-warm", "Today feels very warm", "今天天气很暖和", ["天气", "暖和"],
              cue: "暖和吗？", cueEnglish: "Is it warm?"),
            p("zh-wx-rain", "It is raining outside", "外面现在正在下雨", ["正在", "下雨"],
              cue: "下雨了吗？", cueEnglish: "Is it raining?")
          ],
          beats: [
            b("zh-wx-q1", "今天天气怎么样？", "How's the weather today?", ["晴天", "冷", "暖和", "下雨"], "今天是个大晴天",
              context: "You step out onto the stone street.",
              nudge: "Describe today's weather.",
              rephrase: "今天晴天, 很冷, or 正在下雨。"),
            b("zh-wx-q2", "外面冷还是暖和？", "Is it cold or warm outside?", ["冷", "暖和"], "今天外面很冷",
              context: "Lin pulls her scarf closer.",
              nudge: "Pick 冷 (cold) or 暖和 (warm).",
              rephrase: "外面很冷。"),
            b("zh-wx-q3", "外面在下雨吗？", "Is it raining outside?", ["下雨", "晴天"], "外面现在正在下雨",
              context: "Raindrops tap the awning.",
              nudge: "Say if it's raining or sunny.",
              rephrase: "正在下雨。")
          ]),

        t("zh-way", "Directions", "🧭", unit: .foundation, stage: .survive, scene: "scene_road",
          situation: "Asking the way to the subway station",
          tensePlain: "地铁站在哪里？一直往前走。在右边。我坐公共汽车。",
          phrases: [
            p("zh-way-where", "Where is the subway station?", "请问地铁站在哪里？", ["地铁站", "哪里"],
              cue: "你在找什么地方？", cueEnglish: "What place are you looking for?"),
            p("zh-way-straight", "Walk straight ahead", "请一直往前走", ["一直", "往前"],
              cue: "怎么去那里？", cueEnglish: "How do I get there?"),
            p("zh-way-right", "Right on the right side", "就在马路右边", ["马路", "右边"],
              cue: "在左边还是右边？", cueEnglish: "On the left or right?"),
            p("zh-way-bus", "I take the bus home", "我每天坐公交车回家", ["公交车", "回家"],
              cue: "你怎么回去？", cueEnglish: "How do you get back?")
          ],
          beats: [
            b("zh-way-q1", "你在找什么地方？", "What place are you looking for?", ["地铁站", "哪里"], "请问地铁站在哪里？",
              context: "Two wide avenues cross ahead.",
              nudge: "Ask where the subway station is.",
              rephrase: "请问地铁站在哪里？"),
            b("zh-way-q2", "在左边还是右边？", "Left or right?", ["右边", "往前"], "就在马路右边",
              context: "Lin points past the flower shop.",
              nudge: "Say on the right or straight ahead.",
              rephrase: "在右边 or 一直往前走。"),
            b("zh-way-q3", "今天坐公交车回家吗？", "Taking the bus home today?", ["公交车", "回家"], "我每天坐公交车回家",
              context: "A bus pulls into the bay.",
              nudge: "Say you take the bus home.",
              rephrase: "我坐公交车回家。")
          ]),

        // MARK: - Stage 2 · 102 Daily life
        t("zh-home", "Home & shelter", "🏠", unit: .foundation, stage: .dailyLife, scene: "home_room",
          situation: "Settling into a sunlit small room",
          tensePlain: "这是我的房间。我需要安静的地方。窗户开着。这里很舒服。",
          phrases: [
            p("zh-home-room", "This is my small room", "这是我的小房间", ["我的", "房间"],
              cue: "你现在住在哪里？", cueEnglish: "Where do you live now?"),
            p("zh-home-need", "I need a quiet place", "我需要一个安静的地方", ["需要", "安静"],
              cue: "你需要什么？", cueEnglish: "What do you need?"),
            p("zh-home-win", "The window is open", "房间窗户一直开着", ["窗户", "开着"],
              cue: "房间里闷不闷？", cueEnglish: "Is it stuffy inside?"),
            p("zh-home-peace", "I feel calm and cozy here", "住在这里我很舒服", ["这里", "舒服"],
              cue: "这里住得习惯吗？", cueEnglish: "Does it feel cozy here?")
          ],
          beats: [
            b("zh-home-q1", "你的新房间怎么样？", "How is your new room?", ["房间", "舒服"], "这是我的小房间",
              context: "Lin visits with fresh oranges.",
              nudge: "Show your room or say it's cozy.",
              rephrase: "这是我的小房间。"),
            b("zh-home-q2", "你还缺什么吗？", "Are you missing anything?", ["需要", "安静"], "我需要一个安静的地方",
              context: "Unpacked bags sit by the desk.",
              nudge: "Use 我需要…",
              rephrase: "我需要一个安静的地方。"),
            b("zh-home-q3", "住在这里觉得舒服吗？", "Do you feel comfortable living here?", ["舒服", "窗户"], "住在这里我很舒服",
              context: "Fresh air floats through the open window.",
              nudge: "Say you feel comfortable here.",
              rephrase: "住在这里很舒服。")
          ]),

        t("zh-work", "Work and study", "💼", unit: .foundation, stage: .dailyLife, scene: "scene_cafe",
          situation: "Talking about weekday work and study",
          tensePlain: "我在公司工作。我学习中文。我一边工作一边学习。你做什么工作？",
          phrases: [
            p("zh-work-work", "I work at a company", "我在一家公司工作", ["公司", "工作"],
              cue: "你平时忙什么？", cueEnglish: "What keep you busy?"),
            p("zh-work-study", "I study Chinese every day", "我每天都在学习中文", ["学习", "中文"],
              cue: "你在学什么？", cueEnglish: "What are you studying?"),
            p("zh-work-both", "I both work and study", "我一边工作一边学习", ["工作", "学习"],
              cue: "工作还是读书？", cueEnglish: "Work or study?"),
            p("zh-work-what", "What work do you do?", "林，你平时做什么工作？", ["什么", "工作"],
              cueEnglish: "Ask what Lin does.")
          ],
          beats: [
            b("zh-work-q1", "你平时在忙什么？", "What do you stay busy with?", ["工作", "学习"], "我在一家公司工作",
              context: "Lin refills both teacups.",
              nudge: "Say you work, study, or both.",
              rephrase: "我在公司工作 or 我学习中文。"),
            b("zh-work-q2", "你是上班还是上学？", "Do you work or attend school?", ["工作", "学习"], "我一边工作一边学习",
              context: "Your notebook sits beside your laptop.",
              nudge: "Say you both work and study.",
              rephrase: "我一边工作一边学习。"),
            b("zh-work-q3", "你不问问我做什么吗？", "Won't you ask what I do?", ["什么", "工作"], "林，你平时做什么工作？",
              context: "She leans forward teasingly.",
              nudge: "Ask what work she does.",
              rephrase: "你做什么工作？")
          ]),

        t("zh-past", "Yesterday", "📖", unit: .foundation, stage: .dailyLife, scene: "scene_terrace",
          situation: "Telling Lin what you did yesterday using 了",
          tensePlain: "昨天我工作了。我非常累。我去了公园。昨天过得很好。",
          phrases: [
            p("zh-past-work", "Yesterday I worked late", "昨天我工作到很晚", ["昨天", "工作"],
              tip: "Time words like 昨天 sit right at the start.", cue: "昨天你干什么了？", cueEnglish: "What did you do yesterday?"),
            p("zh-past-tired", "Last night I felt tired", "昨晚我感觉非常累", ["感觉", "累"],
              cue: "昨晚累吗？", cueEnglish: "Were you tired last night?"),
            p("zh-past-park", "I went to the park", "下午我去了公园散步", ["去", "公园"],
              cue: "你去了哪里？", cueEnglish: "Where did you go?"),
            p("zh-past-good", "It was a great day", "昨天真是愉快的一天", ["愉快", "一天"],
              cue: "昨天过得怎么样？", cueEnglish: "How did yesterday go?")
          ],
          beats: [
            b("zh-past-q1", "昨天你做了什么？", "What did you do yesterday?", ["工作", "公园"], "昨天我工作到很晚",
              context: "Morning pastries on the terrace.",
              nudge: "Tell Lin what you did yesterday.",
              rephrase: "昨天我工作了 or 我去了公园。"),
            b("zh-past-q2", "昨晚回去累坏了吧？", "Were you exhausted last night?", ["累"], "昨晚我感觉非常累",
              context: "You stayed out past sunset.",
              nudge: "Say you were tired.",
              rephrase: "昨晚非常累。"),
            b("zh-past-q3", "不过昨天开心吗？", "Still, was yesterday good?", ["愉快", "一天"], "昨天真是愉快的一天",
              context: "She listens warmly.",
              nudge: "Say it was a pleasant day.",
              rephrase: "真是愉快的一天。")
          ]),

        t("zh-family", "Family", "🏡", unit: .families, stage: .dailyLife, scene: "scene_cabin",
          situation: "Sharing family photos and missing home",
          tensePlain: "我有两个兄弟姐妹。父母住得很远。我常常想念家人。",
          phrases: [
            p("zh-fam-sib", "I have two siblings", "我有两个兄弟姐妹", ["两个", "兄弟"],
              cue: "你有兄弟姐妹吗？", cueEnglish: "Do you have siblings?"),
            p("zh-fam-par", "My parents live far away", "我父母住在很远的地方", ["父母", "很远"],
              cue: "父母住在哪里？", cueEnglish: "Where do your parents live?"),
            p("zh-fam-mom", "I call my mom often", "我经常给妈妈打电话", ["妈妈", "电话"],
              cue: "常给妈妈联系吗？", cueEnglish: "Do you call mom often?"),
            p("zh-fam-miss", "I really miss my family", "我常常非常想念家人", ["想念", "家人"],
              cue: "你想家吗？", cueEnglish: "Do you miss home?")
          ],
          beats: [
            b("zh-fam-q1", "家里有兄弟姐妹吗？", "Do you have brothers or sisters?", ["兄弟", "两个"], "我有两个兄弟姐妹",
              context: "Scrolling through photos from home.",
              nudge: "Say how many siblings you have.",
              rephrase: "我有两个兄弟姐妹。"),
            b("zh-fam-q2", "父母现在住在哪里？", "Where do your parents live?", ["父母", "很远"], "我父母住在很远的地方",
              context: "Lin looks at the yard in your photo.",
              nudge: "Say they live far away.",
              rephrase: "父母住得很远。"),
            b("zh-fam-q3", "在外面常想家吗？", "Do you miss home while away?", ["想念", "家人", "妈妈"], "我常常非常想念家人",
              context: "Evening settles over the quiet room.",
              nudge: "Say you miss your family.",
              rephrase: "我想念家人。")
          ]),

        t("zh-friends", "Friends and plans", "🎉", unit: .contemporary, stage: .dailyLife, scene: "scene_plaza",
          situation: "Making weekend plans with friends",
          tensePlain: "我在这里有好朋友。我喜欢看书和做饭。今晚一起出去玩。",
          phrases: [
            p("zh-fr-friends", "I have good friends here", "我在这里交了好朋友", ["这里", "好朋友"],
              cue: "你交到朋友了吗？", cueEnglish: "Made friends here yet?"),
            p("zh-fr-like", "I like reading and cooking", "我平时喜欢看书和做饭", ["看书", "做饭"],
              cue: "你有什么爱好？", cueEnglish: "What are your hobbies?"),
            p("zh-fr-wknd", "On weekends I rest at home", "周末我常在家好好休息", ["周末", "休息"],
              cue: "周末一般做什么？", cueEnglish: "What do you do weekends?"),
            p("zh-fr-tonight", "We are going out tonight", "今天晚上我们一起出去", ["晚上", "出去"],
              cue: "今晚出去走走吗？", cueEnglish: "Going out tonight?")
          ],
          beats: [
            b("zh-fr-q1", "在这边交到新朋友了吗？", "Have you made new friends here?", ["好朋友"], "我在这里交了好朋友",
              context: "Friday evening lights glow along the street.",
              nudge: "Mention making good friends here.",
              rephrase: "我交了好朋友。"),
            b("zh-fr-q2", "周末一般喜欢做什么？", "What do you usually like doing weekends?", ["看书", "做饭", "休息"], "我平时喜欢看书和做饭",
              context: "Lin asks how you unwind.",
              nudge: "Say you read, cook, or rest.",
              rephrase: "喜欢看书和做饭 or 周末休息。"),
            b("zh-fr-q3", "今天晚上要不要一起出去？", "Want to go out together tonight?", ["晚上", "出去"], "今天晚上我们一起出去",
              context: "Friends wave from across the lane.",
              nudge: "Confirm plans for tonight.",
              rephrase: "今天晚上一起出去。")
          ]),

        // MARK: - Stage 3 · 201 Community & Identity
        t("zh-city", "Town or city", "🏙️", unit: .families, stage: .community, scene: "scene_plaza",
          situation: "Comparing fast cities and tight-knit neighborhoods",
          tensePlain: "大城市很热闹。我的家乡很安静。这里邻居都互相认识。",
          phrases: [
            p("zh-city-big", "Big cities move very fast", "大城市的节奏真的很快", ["大城市", "很快"],
              cue: "你觉得大城市怎么样？", cueEnglish: "How do big cities feel?"),
            p("zh-city-quiet", "My hometown is peaceful", "我的老家非常宁静舒服", ["老家", "宁静"],
              cue: "你老家是什么样的？", cueEnglish: "What's your hometown like?"),
            p("zh-city-know", "Here neighbors all know each other", "这条街的邻居互相都认识", ["邻居", "认识"],
              cue: "街坊关系怎么样？", cueEnglish: "How are neighbors here?"),
            p("zh-city-sub", "The subway runs fast and smoothly", "这里的地铁又快又准时", ["地铁", "准时"],
              cue: "交通方便吗？", cueEnglish: "Is transit convenient?")
          ],
          beats: [
            b("zh-city-q1", "大城市和你老家一样吗？", "Is a big city like your hometown?", ["老家", "宁静", "大城市"], "我的老家非常宁静舒服",
              context: "Neon signs blink above a crowded crossing.",
              nudge: "Contrast fast cities with your peaceful hometown.",
              rephrase: "我的老家非常宁静。"),
            b("zh-city-q2", "这附近的街坊都认识吗？", "Do neighbors around here know each other?", ["邻居", "认识"], "这条街的邻居互相都认识",
              context: "The tea vendor greets passersby by name.",
              nudge: "Say neighbors all know each other.",
              rephrase: "邻居互相都认识。"),
            b("zh-city-q3", "这边坐地铁方便吗？", "Is taking the subway convenient here?", ["地铁", "准时"], "这里的地铁又快又准时",
              context: "Passing a sunlit station entrance.",
              nudge: "Say the subway is fast and punctual.",
              rephrase: "地铁又快又准时。")
          ]),

        t("zh-childhood", "Growing up", "🧸", unit: .families, stage: .community, scene: "scene_cabin",
          situation: "Memories from growing up, grandma's cooking, and summer games",
          tensePlain: "小时候我常在外面玩。奶奶总是做面条。那时候我们很开心。",
          phrases: [
            p("zh-ch-young", "When young I played outside", "小时候我天天在外面玩", ["小时候", "外面"],
              cue: "小时候你爱干什么？", cueEnglish: "What did you love as a child?"),
            p("zh-ch-grandma", "Grandma always made warm noodles", "奶奶总是给我们做热面条", ["奶奶", "面条"],
              cue: "以前谁给你们做饭？", cueEnglish: "Who used to cook for you?"),
            p("zh-ch-summer", "Every summer we rode bicycles", "每年夏天我们都会骑自行车", ["夏天", "自行车"],
              cue: "暑假常做什么？", cueEnglish: "What did you do summers?"),
            p("zh-ch-happy", "Life was simple and joyful", "那段日子简单又快乐", ["简单", "快乐"],
              cue: "童年开心吗？", cueEnglish: "Was childhood happy?")
          ],
          beats: [
            b("zh-ch-q1", "你小时候常和朋友去哪儿玩？", "Where did you play as a kid?", ["小时候", "外面", "自行车"], "小时候我天天在外面玩",
              context: "Hot noodles steam on the kitchen table.",
              nudge: "Say you played outside when small.",
              rephrase: "小时候天天在外面玩。"),
            b("zh-ch-q2", "以前家里谁做的饭最好吃？", "Who made the best meals at home?", ["奶奶", "面条"], "奶奶总是给我们做热面条",
              context: "Lin sets out chopsticks.",
              nudge: "Mention grandma making warm noodles.",
              rephrase: "奶奶总是做热面条。"),
            b("zh-ch-q3", "现在想起来那时候快乐吗？", "Looking back, was that time joyful?", ["简单", "快乐"], "那段日子简单又快乐",
              context: "Evening light fills the room.",
              nudge: "Say those days were simple and joyful.",
              rephrase: "那段日子简单又快乐。")
          ]),

        t("zh-community", "Helping out", "🤝", unit: .families, stage: .community, scene: "scene_stall",
          situation: "Volunteering in the community garden and library",
          tensePlain: "我在社区做志愿。大家一起打扫公园。大家一起做更有力量。",
          phrases: [
            p("zh-com-help", "I volunteer in the neighborhood", "周末我在社区做志愿者", ["社区", "志愿者"],
              cue: "你在社区帮什么忙？", cueEnglish: "How do you help in the community?"),
            p("zh-com-park", "We clean the park together", "我们一起把公园打扫干净", ["公园", "打扫"],
              cue: "星期六大家做什么？", cueEnglish: "What does everyone do Saturday?"),
            p("zh-com-kids", "I read stories to local kids", "我给社区的小朋友讲故事", ["小朋友", "故事"],
              cue: "在图书馆帮什么？", cueEnglish: "How do you help at the library?"),
            p("zh-com-tog", "Together we build a warmer town", "大家齐心协力让街区更温暖", ["齐心", "温暖"],
              cue: "为什么一起做志愿？", cueEnglish: "Why volunteer together?")
          ],
          beats: [
            b("zh-com-q1", "这周末你在社区参加什么活动？", "What neighborhood event are you joining this weekend?", ["社区", "志愿者", "公园", "打扫"], "我们一起把公园打扫干净",
              context: "Neighbors gather with brooms by the courtyard.",
              nudge: "Mention volunteering or cleaning the park.",
              rephrase: "我在社区做志愿者 or 打扫公园。"),
            b("zh-com-q2", "图书馆那边需要帮什么？", "What help does the library need?", ["小朋友", "故事"], "我给社区的小朋友讲故事",
              context: "Children sit on stools under the trees.",
              nudge: "Say you read stories to children.",
              rephrase: "给小朋友讲故事。"),
            b("zh-com-q3", "这么忙值得吗？", "Is all that busy work worth it?", ["齐心", "温暖"], "大家齐心协力让街区更温暖",
              context: "Everyone shares cold tea after finishing.",
              nudge: "Say working together makes the neighborhood warmer.",
              rephrase: "大家齐心协力让街区更温暖。")
          ]),

        t("zh-roots", "Where you're from", "🕊️", unit: .identities, stage: .community, scene: "loc_church",
          situation: "Home languages, heritage, and connection",
          tensePlain: "家里说两种语言。我为自己的根感到自豪。语言把我们连在一起。",
          phrases: [
            p("zh-roots-lang", "At home we speak two languages", "我们家里平时说两种语言", ["两种", "语言"],
              cue: "家里说什么话？", cueEnglish: "What language do you speak at home?"),
            p("zh-roots-proud", "I am proud of my roots", "我为自己的文化根源自豪", ["根源", "自豪"],
              cue: "你怎么看自己的背景？", cueEnglish: "How do you view your roots?"),
            p("zh-roots-two", "Two cultures shaped who I am", "两种文化一起塑造了现在的我", ["两种", "文化"],
              cue: "跨文化成长什么感受？", cueEnglish: "How does growing with two cultures feel?"),
            p("zh-roots-link", "This language connects people", "语言把不同地方的人连在一起", ["语言", "连在一起"],
              cue: "为什么坚持学中文？", cueEnglish: "Why keep learning Mandarin?")
          ],
          beats: [
            b("zh-roots-q1", "家里人平时说什么语言？", "What language does your family speak at home?", ["两种", "语言"], "我们家里平时说两种语言",
              context: "Quiet stone plaza at sunset.",
              nudge: "Say you speak two languages at home.",
              rephrase: "家里平时说两种语言。"),
            b("zh-roots-q2", "对自己的家庭背景有什么感受？", "How do you feel about your background?", ["根源", "自豪", "文化"], "我为自己的文化根源自豪",
              context: "Lin listens quietly.",
              nudge: "Say you're proud of your roots.",
              rephrase: "为自己的文化根源自豪。"),
            b("zh-roots-q3", "学中文给你带来了什么？", "What has learning Mandarin brought you?", ["语言", "连在一起"], "语言把不同地方的人连在一起",
              context: "Sharing tea under old trees.",
              nudge: "Say language connects people.",
              rephrase: "语言把大家连在一起。")
          ]),

        t("zh-holidays", "Holidays & customs", "🏮", unit: .identities, stage: .community, scene: "scene_sunset",
          situation: "Lanterns, family reunions, and holiday dishes",
          tensePlain: "全家都会团聚在一起。我们包饺子过节。我们把传统传下去。",
          phrases: [
            p("zh-hol-gather", "The whole family reunites", "过节的时候全家人都团聚", ["全家", "团聚"],
              cue: "你们怎么过重要节日？", cueEnglish: "How do you celebrate holidays?"),
            p("zh-hol-food", "We cook a special holiday meal", "大家一起做丰盛的节日饭菜", ["节日", "饭菜"],
              cue: "过节吃什么特别的？", cueEnglish: "What special food do you eat?"),
            p("zh-hol-trad", "We pass traditions onward", "我们把珍贵的传统继续传下去", ["传统", "传下去"],
              cue: "为什么保留老习惯？", cueEnglish: "Why keep old customs?"),
            p("zh-hol-lant", "Red lanterns light up the lane", "街道上挂满了红红的灯笼", ["红红", "灯笼"],
              cue: "街上看起来怎么样？", cueEnglish: "How does the street look?")
          ],
          beats: [
            b("zh-hol-q1", "过重要节日时家里热闹吗？", "Is home lively on major holidays?", ["全家", "团聚", "灯笼"], "过节的时候全家人都团聚",
              context: "Warm paper lanterns sway along the river.",
              nudge: "Say the whole family gathers.",
              rephrase: "过节全家人都团聚。"),
            b("zh-hol-q2", "过节桌上一定要做什么菜？", "What do you make for the holiday table?", ["节日", "饭菜"], "大家一起做丰盛的节日饭菜",
              context: "Savory smells drift from open kitchens.",
              nudge: "Mention making special holiday food.",
              rephrase: "一起做丰盛的节日饭菜。"),
            b("zh-hol-q3", "为什么大家都很珍惜这些习俗？", "Why treasure these customs?", ["传统", "传下去"], "我们把珍贵的传统继续传下去",
              context: "Reflections shimmer on the water.",
              nudge: "Say you pass traditions onward.",
              rephrase: "把传统继续传下去。")
          ]),

        t("zh-register", "Polite vs casual", "🎩", unit: .identities, stage: .community, scene: "scene_cafe",
          situation: "Switching warmly between 您 (respectful) and 你 (casual)",
          tensePlain: "请问您能帮我吗？朋友之间说你就好。礼貌让人感到尊重。",
          phrases: [
            p("zh-reg-nin", "Excuse me, could you help me?", "请问您能帮我一个忙吗？", ["请问", "您"],
              tip: "您 (nín) shows warmth and respect to elders or strangers.", cue: "怎么向长辈求助？", cueEnglish: "How to ask an elder for help?"),
            p("zh-reg-exc", "Excuse me, just one moment", "不好意思，请稍等一下", ["不好意思", "稍等"],
              cue: "有礼貌怎么打招呼？", cueEnglish: "How to interrupt politely?"),
            p("zh-reg-ni", "Between friends, just use ni", "好朋友之间直接说你更亲切", ["朋友", "亲切"],
              cue: "跟朋友还用您吗？", cueEnglish: "Use nin with friends?"),
            p("zh-reg-warm", "Polite words open every door", "礼貌的话语能拉近彼此的距离", ["礼貌", "距离"],
              cue: "为什么注意语气？", cueEnglish: "Why mind tone?")
          ],
          beats: [
            b("zh-reg-q1", "向一位老爷爷问路怎么开口？", "How do you ask an elderly man for directions?", ["请问", "您", "不好意思"], "请问您能帮我一个忙吗？",
              context: "An older tea master stands beside the counter.",
              nudge: "Use polite 您 and 请问.",
              rephrase: "请问您能帮我一个忙吗？"),
            b("zh-reg-q2", "跟我说话也要一直用您吗？", "Do you need nin with me too?", ["朋友", "亲切"], "好朋友之间直接说你更亲切",
              context: "Lin laughs gently at your formal posture.",
              nudge: "Say with friends 你 feels closer.",
              rephrase: "好朋友之间说你更亲切。"),
            b("zh-reg-q3", "为什么说话要分场合？", "Why adjust tone for the situation?", ["礼貌", "距离"], "礼貌的话语能拉近彼此的距离",
              context: "The tea master beams after your polite ask.",
              nudge: "Say politeness closes the distance.",
              rephrase: "礼貌能拉近彼此的距离。")
          ]),

        // MARK: - Stage 4 · 301 Ideas & Culture
        t("zh-art", "Art & music", "🎨", unit: .beauty, stage: .culture, scene: "scene_plaza",
          situation: "Street murals, folk melodies, and art across generations",
          tensePlain: "这首歌很打动我。艺术讲述真实的故事。音乐把两代人连在一起。",
          phrases: [
            p("zh-art-song", "This song really moves me", "这首老歌听起来特别打动我", ["老歌", "打动"],
              cue: "听这首歌什么感受？", cueEnglish: "How does this song feel?"),
            p("zh-art-story", "Art tells a living story", "好的作品都在讲真实的故事", ["作品", "故事"],
              cue: "这幅壁画表达什么？", cueEnglish: "What does this mural express?"),
            p("zh-art-gal", "I enjoy small local galleries", "我喜欢逛街角的小画廊", ["街角", "画廊"],
              cue: "常去博物馆吗？", cueEnglish: "Do you visit museums?"),
            p("zh-art-gen", "Music brings generations closer", "音乐常常让不同年龄的人产生共鸣", ["音乐", "共鸣"],
              cue: "音乐为什么重要？", cueEnglish: "Why does music matter?")
          ],
          beats: [
            b("zh-art-q1", "墙上这幅画最吸引你的是什么？", "What draws you most in this wall mural?", ["作品", "故事", "画廊"], "好的作品都在讲真实的故事",
              context: "Painted courtyard wall overlooking the canal.",
              nudge: "Say good art tells real stories.",
              rephrase: "好的作品都在讲真实的故事。"),
            b("zh-art-q2", "刚刚那段音乐你喜欢吗？", "Did you like that piece just now?", ["打动", "老歌"], "这首老歌听起来特别打动我",
              context: "Someone plays an erhu near the stone bridge.",
              nudge: "Say it really moves you.",
              rephrase: "这首歌特别打动我。"),
            b("zh-art-q3", "为什么大家都停下来听？", "Why did everyone stop to listen?", ["音乐", "共鸣"], "音乐常常让不同年龄的人产生共鸣",
              context: "Grandparents and students listen side by side.",
              nudge: "Say music creates shared feeling across ages.",
              rephrase: "音乐让大家产生共鸣。")
          ]),

        t("zh-design", "Buildings & style", "🏛️", unit: .beauty, stage: .culture, scene: "loc_church",
          situation: "Historic tile courtyards next to modern glass skylines",
          tensePlain: "老建筑很有味道。现代设计节省能源。新旧结合非常和谐。",
          phrases: [
            p("zh-des-old", "Old buildings carry real warmth", "老建筑总让人感到历史的温度", ["老建筑", "历史"],
              cue: "喜欢老街区吗？", cueEnglish: "Do you like old districts?"),
            p("zh-des-mod", "Modern design saves energy", "现代设计更注重采光和节能", ["现代", "节能"],
              cue: "新建筑有什么优点？", cueEnglish: "What helps in modern buildings?"),
            p("zh-des-style", "Clothes reflect our personality", "日常穿搭也反映了个人性格", ["穿搭", "性格"],
              cue: "衣服能看出性格吗？", cueEnglish: "Do clothes reflect character?"),
            p("zh-des-mix", "Old and new harmonize naturally", "传统与现代结合得很自然", ["传统", "结合"],
              cue: "它们放在一起好看吗？", cueEnglish: "Do they fit together?")
          ],
          beats: [
            b("zh-des-q1", "为什么大家爱散步看老房子？", "Why do people love walking past old houses?", ["老建筑", "历史"], "老建筑总让人感到历史的温度",
              context: "Grey brick lanes meet bright glass cafés.",
              nudge: "Say old buildings carry history's warmth.",
              rephrase: "老建筑有历史的温度。"),
            b("zh-des-q2", "老街旁边盖现代楼协调吗？", "Does building modern towers beside old lanes fit?", ["传统", "结合", "节能"], "传统与现代结合得很自然",
              context: "Lin glances up toward the skyline.",
              nudge: "Say tradition and modern design blend naturally.",
              rephrase: "传统与现代结合得很自然。"),
            b("zh-des-q3", "一个人的穿着风格重要吗？", "Does personal style matter?", ["穿搭", "性格"], "日常穿搭也反映了个人性格",
              context: "Passing quiet craft workshops.",
              nudge: "Say everyday style reflects personality.",
              rephrase: "穿搭反映了个人性格。")
          ]),

        t("zh-tech", "Phones & technology", "📱", unit: .science, stage: .culture, scene: "scene_cafe",
          situation: "Convenience vs focus in a connected city",
          tensePlain: "手机确实很方便，但消息让人分心。面对面聊天更好。",
          phrases: [
            p("zh-tech-use", "The phone is really handy daily", "手机在日常生活中确实很方便", ["手机", "方便"],
              cue: "觉得手机方便吗？", cueEnglish: "Is the phone convenient?"),
            p("zh-tech-dist", "Endless messages steal our focus", "不停弹出的消息容易让人分心", ["消息", "分心"],
              cue: "有什么缺点吗？", cueEnglish: "Any downsides?"),
            p("zh-tech-off", "I put my screen away at dinner", "吃饭时我把手机放在一边", ["吃饭", "手机"],
              cue: "吃饭时看屏幕吗？", cueEnglish: "Do you look at screens at meals?"),
            p("zh-tech-talk", "Talking face to face is warmest", "面对面好好聊天还是最温暖", ["面对面", "温暖"],
              cue: "发微信还是见面聊？", cueEnglish: "Text or meet in person?")
          ],
          beats: [
            b("zh-tech-q1", "出门带手机确实方便很多吧？", "A phone makes going out much easier, right?", ["手机", "方便"], "手机在日常生活中确实很方便",
              context: "Lin scans a QR code then sets her phone down.",
              nudge: "Admit it's really convenient.",
              rephrase: "手机日常生活中确实很方便。"),
            b("zh-tech-q2", "什么时候觉得手机太打扰了？", "When does the phone feel too distracting?", ["消息", "分心", "吃饭"], "不停弹出的消息容易让人分心",
              context: "Alerts chime at the next booth.",
              nudge: "Mention constant messages distracting you.",
              rephrase: "不停的消息让人分心。"),
            b("zh-tech-q3", "在网上聊能代替见面吗？", "Can chatting online replace meeting?", ["面对面", "温暖"], "面对面好好聊天还是最温暖",
              context: "She slides the teapot closer.",
              nudge: "Say talking face to face is warmest.",
              rephrase: "面对面聊天还是最温暖。")
          ]),

        t("zh-science", "Science & health", "🔬", unit: .science, stage: .culture, scene: "loc_classroom",
          situation: "Health studies, good sleep, and verifying sources",
          tensePlain: "科学家发现了新证据。充足睡眠保护健康。先核实信息来源。",
          phrases: [
            p("zh-sci-found", "Researchers found clear evidence", "科学家最近发现了新证据", ["科学家", "证据"],
              cue: "文章里讲了什么？", cueEnglish: "What did the article say?"),
            p("zh-sci-sleep", "Enough sleep protects our health", "充足的睡眠最能保护健康", ["睡眠", "健康"],
              cue: "怎样保护身体？", cueEnglish: "How to protect health?"),
            p("zh-sci-check", "Check sources before trusting news", "看新闻前要先核实来源", ["核实", "来源"],
              cue: "网上消息都可靠吗？", cueEnglish: "Is all online news reliable?"),
            p("zh-sci-tool", "Science helps when we stay curious", "科学方法帮我们看得更清楚", ["科学", "清楚"],
              cue: "科学有什么作用？", cueEnglish: "How does science help?")
          ],
          beats: [
            b("zh-sci-q1", "今天报纸上那篇研究说了什么？", "What did today's research article say?", ["科学家", "证据"], "科学家最近发现了新证据",
              context: "Morning news sits beside your tea.",
              nudge: "Say scientists found new evidence.",
              rephrase: "科学家发现了新证据。"),
            b("zh-sci-q2", "忙的时候怎么保持健康？", "How do you stay healthy when busy?", ["睡眠", "健康"], "充足的睡眠最能保护健康",
              context: "Discussing late work nights.",
              nudge: "Mention sufficient sleep protecting health.",
              rephrase: "充足的睡眠保护健康。"),
            b("zh-sci-q3", "看到夸张的标题可以直接转发吗？", "Can you share wild headlines right away?", ["核实", "来源"], "看新闻前要先核实来源",
              context: "Lin taps a suspicious headline.",
              nudge: "Say verify the source first.",
              rephrase: "要先核实来源。")
          ]),

        t("zh-change", "Daily life & change", "⏳", unit: .contemporary, stage: .culture, scene: "loc_overlook",
          situation: "Comparing life's old pace with modern speed and balance",
          tensePlain: "以前生活节奏更慢。现在一切变化很快。保持平衡需要选择。",
          phrases: [
            p("zh-chg-old", "Before screens life felt calmer", "以前的生活节奏慢得多", ["以前", "节奏"],
              cue: "以前的日子是什么样的？", cueEnglish: "What were earlier days like?"),
            p("zh-chg-fast", "Now everything changes quickly", "现在社会变化得非常快", ["变化", "快"],
              cue: "现在有什么变化？", cueEnglish: "What changed now?"),
            p("zh-chg-hab", "Small daily habits shape a year", "每天的小习惯决定一年", ["习惯", "决定"],
              cue: "习惯有什么影响？", cueEnglish: "What effect do habits have?"),
            p("zh-chg-bal", "Balance comes from daily choices", "生活平衡来自清醒的选择", ["平衡", "选择"],
              cue: "怎么找到平静？", cueEnglish: "How do you find calm?")
          ],
          beats: [
            b("zh-chg-q1", "十年前人们的一天是什么节奏？", "What pace was daily life ten years ago?", ["以前", "节奏"], "以前的生活节奏慢得多",
              context: "Looking out over evening city lights.",
              nudge: "Say life had a much slower pace before.",
              rephrase: "以前的生活节奏慢得多。"),
            b("zh-chg-q2", "为什么现在总觉得时间不够用？", "Why does time feel so short nowadays?", ["变化", "快"], "现在社会变化得非常快",
              context: "High-speed trains pass in the distance.",
              nudge: "Say everything changes very fast now.",
              rephrase: "现在变化得非常快。"),
            b("zh-chg-q3", "那你怎样守住自己的节奏？", "Then how do you protect your own pace?", ["平衡", "选择", "习惯"], "生活平衡来自清醒的选择",
              context: "Lin gazes across the calm river.",
              nudge: "Mention clear choices or small habits.",
              rephrase: "平衡来自清醒的选择。")
          ]),

        // MARK: - Stage 5 · 401 Nuance & Argument
        t("zh-planet", "City & planet", "🌍", unit: .global, stage: .debate, scene: "scene_road",
          situation: "Public transit, clean water, and responsibility to future generations",
          tensePlain: "如果我是市长，我会投资铁路。我们要保护干净的水源。下一代指望着我们。",
          phrases: [
            p("zh-pl-mayor", "If I were mayor, I'd fund trains", "如果我是市长，我会投资公共交通", ["市长", "公共交通"],
              tip: "如果我是… 我会… frames policy hypotheses.", cue: "如果你是市长会怎么做？", cueEnglish: "What would you do as mayor?"),
            p("zh-pl-water", "We must protect clean water", "我们必须保护干净的水源", ["保护", "水源"],
              cue: "环境最先保护什么？", cueEnglish: "What should be protected first?"),
            p("zh-pl-city", "Cities must act alongside people", "个人和城市一起行动才有效", ["城市", "行动"],
              cue: "光靠个人够吗？", cueEnglish: "Is individual effort enough?"),
            p("zh-pl-kids", "Future generations depend on us", "下一代的生活靠我们今天决定", ["下一代", "决定"],
              cue: "为什么要立刻开始？", cueEnglish: "Why start right now?")
          ],
          beats: [
            b("zh-pl-q1", "如果你当选市长，第一件事做什么？", "If elected mayor, what would you do first?", ["市长", "公共交通", "水源"], "如果我是市长，我会投资公共交通",
              context: "Standing near the busy bus and subway hub.",
              nudge: "Use 如果我是市长，我会…",
              rephrase: "如果我是市长，我会投资公共交通。"),
            b("zh-pl-q2", "城市发展时什么资源不能牺牲？", "What resource can't be sacrificed as cities grow?", ["保护", "水源"], "我们必须保护干净的水源",
              context: "Walking beside the city canal.",
              nudge: "Say we must protect clean water sources.",
              rephrase: "必须保护干净的水源。"),
            b("zh-pl-q3", "为什么大家现在就要改变？", "Why must everyone change right now?", ["下一代", "决定"], "下一代的生活靠我们今天决定",
              context: "Kids bike home along the bank.",
              nudge: "Say the next generation depends on our actions today.",
              rephrase: "下一代靠我们今天决定。")
          ]),

        t("zh-argue", "Making your case", "⚖️", unit: .global, stage: .debate, scene: "loc_harbor",
          situation: "Making a structured, balanced case cleanly",
          tensePlain: "首先… 一方面… 另一方面… 比如… 总而言之…",
          phrases: [
            p("zh-arg-first", "First of all, costs matter", "首先，现实成本非常关键", ["首先", "成本"],
              cue: "你怎么开始论证？", cueEnglish: "How do you open your argument?"),
            p("zh-arg-sides", "On one hand yes, on the other no", "一方面方便，另一方面也有代价", ["一方面", "另一方面"],
              cue: "这件事有两面吗？", cueEnglish: "Are there two sides?"),
            p("zh-arg-ex", "For example, look at public buses", "比如看看免费公交的例子", ["比如", "公交"],
              cue: "有具体例子吗？", cueEnglish: "Do you have a concrete example?"),
            p("zh-arg-end", "All in all, balance matters most", "总而言之，找到平衡最重要", ["总而言之", "平衡"],
              cue: "最后的结论是什么？", cueEnglish: "What is your conclusion?")
          ],
          beats: [
            b("zh-arg-q1", "讨论这个问题，你首先考虑什么？", "When debating this, what comes first?", ["首先", "成本"], "首先，现实成本非常关键",
              context: "A lively discussion over dinner by the harbor.",
              nudge: "Open with 首先…",
              rephrase: "首先，现实成本非常关键。"),
            b("zh-arg-q2", "能说说正反两面和具体例子吗？", "Can you weigh both sides and give an example?", ["一方面", "另一方面", "比如", "公交"], "比如看看免费公交的例子",
              context: "Lin asks for concrete support.",
              nudge: "Use 一方面/另一方面 or 比如…",
              rephrase: "比如看看公交的例子。"),
            b("zh-arg-q3", "最后你的总结结论是什么？", "What is your final takeaway?", ["总而言之", "平衡"], "总而言之，找到平衡最重要",
              context: "Everyone listens around the table.",
              nudge: "Wrap up with 总而言之…",
              rephrase: "总而言之，平衡最重要。")
          ])
    ]

    // MARK: - Mandarin Rules & Time Machine

    static let rules = LanguageRules(
        optionalWords: ["很", "太", "真", "也", "都", "的", "呢", "啊", "吧", "吗"],
        polarityWords: ["不", "没", "没有", "别"],
        polite: .init(
            hello: ["你好", "您好", "早上好", "晚上好"],
            please: ["请", "请问", "不好意思", "麻烦"],
            thanks: ["谢谢", "多谢", "感谢"],
            goodbye: ["再见", "拜拜", "明天见", "慢走"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "昨天我在办公室___到很晚。", cue: "Yesterday (completed)", options: ["工作了", "正在工作", "会工作", "常常工作"], answer: "工作了", tense: "completed aspect (了)"),
            TenseItem(id: 2, sentence: "外面现在___大雨。", cue: "Right now (progressive)", options: ["正在下", "下了", "要下", "下过"], answer: "正在下", tense: "ongoing aspect (正在)"),
            TenseItem(id: 3, sentence: "明天我们___北京看朋友。", cue: "Tomorrow (planned future)", options: ["要去", "去了", "去过", "正在去"], answer: "要去", tense: "future intention (要)"),
            TenseItem(id: 4, sentence: "我___这个地方一次。", cue: "Past experience (have been)", options: ["来过", "正在来", "要来", "常来"], answer: "来过", tense: "experiential aspect (过)"),
            TenseItem(id: 5, sentence: "昨天下午我___公园散步。", cue: "Yesterday afternoon", options: ["去了", "要去", "正在去", "会去"], answer: "去了", tense: "completed action (了)"),
            TenseItem(id: 6, sentence: "每天早上我都___热茶。", cue: "Every morning (habit)", options: ["喝", "喝了", "喝过", "要喝"], answer: "喝", tense: "habitual present"),
            TenseItem(id: 7, sentence: "如果我是市长，我___公共交通。", cue: "Hypothetical conditional", options: ["会投资", "投资了", "正在投资", "投资过"], answer: "会投资", tense: "conditional (会)"),
            TenseItem(id: 8, sentence: "下个月他们___新的城市。", cue: "Next month (future)", options: ["会搬到", "搬到了", "搬过", "正在搬"], answer: "会搬到", tense: "future (会)"),
            TenseItem(id: 9, sentence: "昨晚大家都___晚饭。", cue: "Last night (completed)", options: ["吃完了", "要吃", "正在吃", "常常吃"], answer: "吃完了", tense: "resultative past (完了)"),
            TenseItem(id: 10, sentence: "以前我从来没有___中文歌。", cue: "Never tried before", options: ["唱过", "正在唱", "要唱", "会唱"], answer: "唱过", tense: "experiential (过)")
        ]
    )
}
