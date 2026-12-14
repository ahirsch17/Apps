import Foundation

/// Advanced lessons for Mandarin Chinese, the same 39 lessons the Spanish AP path has, written in Mandarin.
/// Each lesson is one area: fam, gram, lang, art, sci, cont, glob or skill. The area decides its unit and stage.
enum MandarinAdvanced {
    static let topics: [PathTopic] = [
        // MARK: Families and communities (fam)

        t("zh-fam-city", "Town or city", "🏘️",
          "Lin asks where you live and what you prefer",
          "我住在一座大城市。我更喜欢安静的小镇。城市里的交通很拥挤。在小镇上，大家都互相认识。",
          [
            p("zh-fam-city-live", "I live in a big city", "我住在一座大城市", ["住", "城市"],
              tip: "住在 + place means to live in. 座 is the measure word for a city.", cue: "你住在哪里？", cueEnglish: "Where do you live?",
              nudge: "Start with 我住在…", example: "我住在一座小城市"),
            p("zh-fam-city-prefer", "I prefer a quiet small town", "我更喜欢安静的小镇", ["更喜欢", "小镇"],
              tip: "更 + 喜欢 means to prefer, to like more.", cue: "你喜欢大城市还是小镇？", cueEnglish: "Do you like big cities or small towns?",
              nudge: "Say 我更喜欢… and name what you prefer.", example: "我更喜欢热闹的大城市"),
            p("zh-fam-city-traffic", "The traffic in the city is heavy", "城市里的交通很拥挤", ["交通", "拥挤"],
              tip: "拥挤 describes crowded streets and traffic.", cue: "城市有什么问题？", cueEnglish: "What is the problem with the city?",
              nudge: "Talk about 交通 in the city.", example: "城市里的房子很贵"),
            p("zh-fam-city-know", "In a small town everyone knows each other", "在小镇上，大家都互相认识", ["大家", "认识"],
              tip: "互相 means each other. 都 comes before the verb.", cue: "小镇上的人怎么样？", cueEnglish: "What are the people in a small town like?",
              nudge: "Say 大家都互相认识.", example: "在小镇上，邻居们都是朋友")
          ],
          [
            b("zh-fam-city-q1", "你住在哪里？", "Where do you live?", ["城市"], "我住在一座大城市",
              context: "Lin points across the rooftops from the terrace.", nudge: "Say you live in a big city.",
              rephrase: "我住在一座大城市。", example: "我住在一座大城市，离这里很远"),
            b("zh-fam-city-q2", "你喜欢大城市还是小镇？", "Do you like big cities or small towns?", ["更喜欢"], "我更喜欢安静的小镇",
              context: "She nods toward a quiet lane below.", nudge: "Use 更喜欢 to say what you prefer.",
              rephrase: "我更喜欢安静的小镇。", example: "我更喜欢安静的小镇，空气很好"),
            b("zh-fam-city-q3", "城市有什么问题？", "What is the problem with the city?", ["交通", "拥挤"], "城市里的交通很拥挤",
              context: "A horn sounds somewhere far away.", nudge: "Mention the traffic.",
              rephrase: "城市里的交通很拥挤。", example: "城市里的交通很拥挤，上班要一个小时")
          ]),

        t("zh-fam-childhood", "Growing up", "🧒",
          "Lin asks what your childhood was like",
          "小时候，我们住在一个小村子里。我常常在街上玩。奶奶每个星期天都做饭。那时候我们很快乐。",
          [
            p("zh-fam-child-town", "When I was little, we lived in a small village", "小时候，我们住在一个小村子里", ["小时候", "村子"],
              tip: "小时候 means when I was little. Mandarin has no past tense; the time word shows when.", cue: "你小时候住在哪里？", cueEnglish: "Where did you live when you were little?",
              nudge: "Begin with 小时候，我们住在…", example: "小时候，我们住在山边"),
            p("zh-fam-child-grandma", "Grandma cooked every Sunday", "奶奶每个星期天都做饭", ["奶奶", "星期天"],
              tip: "每 + measure word + 都 means every. 奶奶 is a father's mother.", cue: "小时候谁做饭？", cueEnglish: "Who cooked when you were little?",
              nudge: "Say who cooked and when.", example: "妈妈每天都做饭"),
            p("zh-fam-child-play", "I often played in the street", "我常常在街上玩", ["常常", "街上"],
              tip: "常常 goes before the verb. 在 + place comes before the verb too.", cue: "放学以后你做什么？", cueEnglish: "What did you do after school?",
              nudge: "Say 我常常在…玩.", example: "我常常在河边玩"),
            p("zh-fam-child-happy", "Back then we were happy", "那时候我们很快乐", ["那时候", "快乐"],
              tip: "那时候 means back then. 快乐 means happy.", cue: "那时候的生活怎么样？", cueEnglish: "What was life like back then?",
              nudge: "Say 那时候我们很…", example: "那时候我们很幸福")
          ],
          [
            b("zh-fam-child-q1", "你小时候住在哪里？", "Where did you live when you were little?", ["村子"], "小时候，我们住在一个小村子里",
              context: "Lin looks at an old family photo with you.", nudge: "Say you lived in a small village.",
              rephrase: "小时候，我们住在一个小村子里。", example: "小时候，我们住在一个小村子里，很安静"),
            b("zh-fam-child-q2", "小时候谁做饭？", "Who cooked when you were little?", ["奶奶"], "奶奶每个星期天都做饭",
              context: "The photo shows a long family table.", nudge: "Say who cooked every Sunday.",
              rephrase: "奶奶每个星期天都做饭。", example: "奶奶每个星期天都做很多菜"),
            b("zh-fam-child-q3", "放学以后你做什么？", "What did you do after school?", ["街上"], "我常常在街上玩",
              context: "She smiles at the kids in the picture.", nudge: "Say you often played in the street.",
              rephrase: "我常常在街上玩。", example: "放学以后，我常常在街上玩")
          ]),

        t("zh-fam-community", "Community", "🤝",
          "Lin asks how you help where you live",
          "我参加了社区的志愿活动。我每个周末都在爱心食堂帮忙。邻居们常常组织聚会。做志愿者让我觉得很充实。",
          [
            p("zh-fam-comm-club", "I have taken part in community volunteer activities", "我参加了社区的志愿活动", ["参加", "志愿"],
              tip: "参加 means to take part in. 社区 is community or neighborhood.", cue: "你在社区里做什么？", cueEnglish: "What do you do in your community?",
              nudge: "Say 我参加了…", example: "我参加了社区的清洁活动"),
            p("zh-fam-comm-kitchen", "Every weekend I help at the community kitchen", "我每个周末都在爱心食堂帮忙", ["食堂", "帮忙"],
              tip: "每个周末都 means every weekend. 帮忙 means to help out.", cue: "你在哪里帮忙？", cueEnglish: "Where do you help?",
              nudge: "Say where you help: 食堂.", example: "我每个周末都在图书馆帮忙"),
            p("zh-fam-comm-party", "The neighbors often organize get-togethers", "邻居们常常组织聚会", ["邻居", "聚会"],
              tip: "们 makes 邻居 plural. 组织 means to organize.", cue: "你们社区有活动吗？", cueEnglish: "Does your community have events?",
              nudge: "Say 邻居们常常组织…", example: "邻居们常常组织晚会"),
            p("zh-fam-comm-volunteer", "Volunteering makes me feel fulfilled", "做志愿者让我觉得很充实", ["志愿者", "充实"],
              tip: "让 + person + feeling means makes someone feel.", cue: "做志愿者是什么感觉？", cueEnglish: "How does it feel to volunteer?",
              nudge: "Say 做志愿者让我觉得…", example: "做志愿者让我觉得很开心")
          ],
          [
            b("zh-fam-comm-q1", "你在社区里做什么？", "What do you do in your community?", ["志愿"], "我参加了社区的志愿活动",
              context: "Lin walks with you past a notice board.", nudge: "Say you take part in volunteer activities.",
              rephrase: "我参加了社区的志愿活动。", example: "我参加了社区的志愿活动，认识了很多人"),
            b("zh-fam-comm-q2", "你在哪里帮忙？", "Where do you help?", ["食堂"], "我每个周末都在爱心食堂帮忙",
              context: "A queue forms outside a small canteen.", nudge: "Say you help at the community kitchen.",
              rephrase: "我每个周末都在爱心食堂帮忙。", example: "我每个周末都在食堂帮忙"),
            b("zh-fam-comm-q3", "你们社区有活动吗？", "Does your community have events?", ["聚会"], "邻居们常常组织聚会",
              context: "Lanterns hang over the courtyard.", nudge: "Say the neighbors organize get-togethers.",
              rephrase: "邻居们常常组织聚会。", example: "有，邻居们常常组织聚会")
          ]),

        t("zh-fam-social", "Social life", "👥",
          "Lin asks how you treat people and what matters socially",
          "见面的时候，我们握手问好。对人友善很重要。我和邻居相处得很好。我有时候会和陌生人聊天。",
          [
            p("zh-fam-social-greet", "When we meet, we shake hands and say hello", "见面的时候，我们握手问好", ["见面", "握手"],
              tip: "见面的时候 means when we meet. 问好 means to say hello.", cue: "你怎么跟朋友打招呼？", cueEnglish: "How do you greet your friends?",
              nudge: "Say 见面的时候，我们…", example: "见面的时候，我们点头问好"),
            p("zh-fam-social-kind", "Being kind to people is important", "对人友善很重要", ["友善", "重要"],
              tip: "对 + person + adjective means toward someone.", cue: "你觉得什么很重要？", cueEnglish: "What do you think is important?",
              nudge: "Say 对人…很重要.", example: "对人诚实很重要"),
            p("zh-fam-social-neighbors", "I get along well with my neighbors", "我和邻居相处得很好", ["邻居", "相处"],
              tip: "相处 means to get along. 得 links the verb to how well.", cue: "你认识你的邻居吗？", cueEnglish: "Do you know your neighbors?",
              nudge: "Say 我和邻居相处得…", example: "我和同事相处得很好"),
            p("zh-fam-social-people", "Sometimes I chat with strangers", "我有时候会和陌生人聊天", ["陌生人", "聊天"],
              tip: "有时候 means sometimes. 陌生人 means stranger.", cue: "你会跟不认识的人聊天吗？", cueEnglish: "Do you talk to people you don't know?",
              nudge: "Say 我有时候会和…聊天.", example: "我有时候会和邻座聊天")
          ],
          [
            b("zh-fam-social-q1", "你怎么跟朋友打招呼？", "How do you greet your friends?", ["握手"], "见面的时候，我们握手问好",
              context: "Lin greets a friend across the street.", nudge: "Say you shake hands and say hello.",
              rephrase: "见面的时候，我们握手问好。", example: "见面的时候，我们握手问好，很亲切"),
            b("zh-fam-social-q2", "你觉得什么很重要？", "What do you think is important?", ["友善"], "对人友善很重要",
              context: "She holds the door for an older neighbor.", nudge: "Say being kind to people.",
              rephrase: "对人友善很重要。", example: "我觉得对人友善很重要"),
            b("zh-fam-social-q3", "你认识你的邻居吗？", "Do you know your neighbors?", ["相处"], "我和邻居相处得很好",
              context: "A neighbor waves from a balcony.", nudge: "Say you get along well with them.",
              rephrase: "我和邻居相处得很好。", example: "认识，我和邻居相处得很好")
          ]),

        // MARK: Core grammar used across the units

        t("zh-gram-identity", "是 and 很 sentences", "🔁",
          "Lin asks who you are and how things are",
          "我是中文学习者。林是我的朋友。这座城市很大。茶很烫。",
          [
            p("zh-gram-id-learner", "I am a Mandarin learner", "我是中文学习者", ["是", "学习者"],
              tip: "是 links two nouns: A 是 B. It is the verb to be for identity.", cue: "你是中文老师吗？", cueEnglish: "Are you a Mandarin teacher?",
              nudge: "Say 我是… and name who you are.", example: "我是大学生"),
            p("zh-gram-id-friend", "Lin is my friend", "林是我的朋友", ["林", "朋友"],
              tip: "我的 + noun shows who it belongs to or is related to.", cue: "你和林是什么关系？", cueEnglish: "What is your relationship with Lin?",
              nudge: "Say 林是我的…", example: "林是我的老师"),
            p("zh-gram-id-city", "This city is very big", "这座城市很大", ["城市", "很大"],
              tip: "A plain adjective takes 很, not 是: 很大, not 是大.", cue: "这座城市怎么样？", cueEnglish: "What is this city like?",
              nudge: "Use 很 + adjective, with no 是.", example: "这座城市很安静"),
            p("zh-gram-id-tea", "The tea is very hot", "茶很烫", ["茶", "烫"],
              tip: "很 here is light, like the English is. It just links the subject and the adjective.", cue: "茶怎么样？", cueEnglish: "How is the tea?",
              nudge: "Say 茶很…", example: "茶很香")
          ],
          [
            b("zh-gram-id-q1", "你是中文老师吗？", "Are you a Mandarin teacher?", ["学习者"], "我是中文学习者",
              context: "Lin pours tea and smiles at you.", nudge: "Say you are a learner, not a teacher.",
              rephrase: "我是中文学习者。", example: "不是，我是中文学习者"),
            b("zh-gram-id-q2", "你和林是什么关系？", "What is your relationship with Lin?", ["朋友"], "林是我的朋友",
              context: "Someone at the next table asks about her.", nudge: "Say Lin is your friend.",
              rephrase: "林是我的朋友。", example: "林是我的朋友，也是我的向导"),
            b("zh-gram-id-q3", "这座城市怎么样？", "What is this city like?", ["很大"], "这座城市很大",
              context: "You look out over the skyline.", nudge: "Use 很 + adjective.",
              rephrase: "这座城市很大。", example: "这座城市很大，也很热闹")
          ]),

        t("zh-gram-past", "了 and 过", "🕰️",
          "Lin asks what you did and what you have experienced",
          "我昨天去了市场。我去过北京。我没吃过臭豆腐。我昨晚看了一部电影。",
          [
            p("zh-gram-past-market", "Yesterday I went to the market", "我昨天去了市场", ["昨天", "去了"],
              tip: "了 after the verb marks a completed action.", cue: "你昨天做了什么？", cueEnglish: "What did you do yesterday?",
              nudge: "Put 了 right after the verb: 去了.", example: "我昨天去了公园"),
            p("zh-gram-past-beijing", "I have been to Beijing", "我去过北京", ["去过", "北京"],
              tip: "过 after the verb marks an experience: it happened at some point in life.", cue: "你去过哪些城市？", cueEnglish: "Which cities have you been to?",
              nudge: "Use 去过 + place.", example: "我去过上海"),
            p("zh-gram-past-tofu", "I have never tried stinky tofu", "我没吃过臭豆腐", ["没吃过", "臭豆腐"],
              tip: "To say never, use 没 + verb + 过. Do not use 了.", cue: "你吃过臭豆腐吗？", cueEnglish: "Have you tried stinky tofu?",
              nudge: "Say 没吃过 for never tried.", example: "我没吃过火锅"),
            p("zh-gram-past-movie", "Last night I watched a movie", "我昨晚看了一部电影", ["看了", "电影"],
              tip: "一部 is the measure word for movies.", cue: "你昨晚做了什么？", cueEnglish: "What did you do last night?",
              nudge: "Say 我昨晚看了…", example: "我昨晚看了一本书")
          ],
          [
            b("zh-gram-past-q1", "你昨天做了什么？", "What did you do yesterday?", ["市场"], "我昨天去了市场",
              context: "Lin asks while folding a market bag.", nudge: "Say you went to the market, with 了.",
              rephrase: "我昨天去了市场。", example: "我昨天去了市场，买了水果"),
            b("zh-gram-past-q2", "你去过哪些城市？", "Which cities have you been to?", ["北京"], "我去过北京",
              context: "A map of China hangs on the wall.", nudge: "Say you have been to Beijing, with 过.",
              rephrase: "我去过北京。", example: "我去过北京，那里很大"),
            b("zh-gram-past-q3", "你吃过臭豆腐吗？", "Have you tried stinky tofu?", ["没吃过"], "我没吃过臭豆腐",
              context: "A strong smell drifts from a street stall.", nudge: "Say you have never tried it.",
              rephrase: "我没吃过臭豆腐。", example: "没有，我没吃过臭豆腐")
          ]),

        t("zh-gram-pron", "The 把 structure", "👉",
          "Lin asks what you did with things",
          "我把书放在桌子上。请把门关上。我把作业写完了。我把照片发给朋友了。",
          [
            p("zh-gram-pron-book", "I put the book on the table", "我把书放在桌子上", ["把书", "桌子"],
              tip: "把 + object + verb + result: you do something to the object and say where it ends up.", cue: "你把书放在哪里了？", cueEnglish: "Where did you put the book?",
              nudge: "Say 我把书放在…", example: "我把书放在包里"),
            p("zh-gram-pron-door", "Please close the door", "请把门关上", ["把门", "关上"],
              tip: "把 sentences are common in requests. 关上 is close, with a result.", cue: "外面太吵了。", cueEnglish: "It is so noisy outside.",
              nudge: "Ask politely with 请把门…", example: "请把窗户关上"),
            p("zh-gram-pron-homework", "I finished writing my homework", "我把作业写完了", ["把作业", "写完"],
              tip: "The verb needs a result after it, like 完 for finished.", cue: "你的作业呢？", cueEnglish: "What about your homework?",
              nudge: "Say 我把作业…完了.", example: "我把作业做完了"),
            p("zh-gram-pron-photo", "I sent the photos to a friend", "我把照片发给朋友了", ["把照片", "发给"],
              tip: "发给 means send to. The receiver comes after 给.", cue: "照片呢？", cueEnglish: "Where are the photos?",
              nudge: "Say 我把照片发给…", example: "我把照片发给妈妈了")
          ],
          [
            b("zh-gram-pron-q1", "你把书放在哪里了？", "Where did you put the book?", ["桌子"], "我把书放在桌子上",
              context: "Lin looks around the study for a missing book.", nudge: "Say you put it on the table.",
              rephrase: "我把书放在桌子上。", example: "我把书放在桌子上了"),
            b("zh-gram-pron-q2", "外面太吵了。", "It is so noisy outside.", ["关上"], "请把门关上",
              context: "A truck rumbles past the open doorway.", nudge: "Ask her to close the door.",
              rephrase: "请把门关上。", example: "请把门关上吧"),
            b("zh-gram-pron-q3", "你的作业呢？", "What about your homework?", ["写完"], "我把作业写完了",
              context: "Lin checks your notebook.", nudge: "Say you finished writing it.",
              rephrase: "我把作业写完了。", example: "我把作业写完了，在包里")
          ]),

        t("zh-gram-pofor", "为了 and 因为", "🎁",
          "Lin asks why you do things",
          "我为了学中文来到这里。因为天气很冷，所以我在家喝茶。为了健康，我每天走路上班。因为堵车，所以我迟到了。",
          [
            p("zh-gram-pofor-goal", "I came here in order to learn Chinese", "我为了学中文来到这里", ["为了", "学中文"],
              tip: "为了 gives a purpose: in order to, for the sake of.", cue: "你来这里做什么？", cueEnglish: "What are you here to do?",
              nudge: "Say 我为了… and give your goal.", example: "我为了工作来到这里"),
            p("zh-gram-pofor-cold", "Because it is cold, I drink tea at home", "因为天气很冷，所以我在家喝茶", ["因为", "所以"],
              tip: "因为…所以… gives a reason, then its result.", cue: "天气这么冷，你在做什么？", cueEnglish: "It is so cold. What are you doing?",
              nudge: "Say 因为…，所以…", example: "因为下雨，所以我在家看书"),
            p("zh-gram-pofor-health", "For my health, I walk to work every day", "为了健康，我每天走路上班", ["健康", "走路"],
              tip: "为了 + goal at the start, then the action that serves it.", cue: "你每天怎么去上班？", cueEnglish: "How do you get to work every day?",
              nudge: "Start with 为了健康，我…", example: "为了健康，我每天早上跑步"),
            p("zh-gram-pofor-traffic", "Because of a traffic jam, I was late", "因为堵车，所以我迟到了", ["堵车", "迟到"],
              tip: "迟到了 means ended up late.", cue: "你今天怎么迟到了？", cueEnglish: "Why were you late today?",
              nudge: "Say 因为堵车，所以…", example: "因为下雨，所以我迟到了")
          ],
          [
            b("zh-gram-pofor-q1", "你来这里做什么？", "What are you here to do?", ["学中文"], "我为了学中文来到这里",
              context: "Lin asks on your first day.", nudge: "Say you came to learn Chinese, with 为了.",
              rephrase: "我为了学中文来到这里。", example: "我为了学中文来到这里，也想认识朋友"),
            b("zh-gram-pofor-q2", "天气这么冷，你在做什么？", "It is so cold. What are you doing?", ["所以"], "因为天气很冷，所以我在家喝茶",
              context: "Snow dusts the windowsill.", nudge: "Give the reason with 因为…所以…",
              rephrase: "因为天气很冷，所以我在家喝茶。", example: "因为天气很冷，所以我在家喝热茶"),
            b("zh-gram-pofor-q3", "你每天怎么去上班？", "How do you get to work every day?", ["健康"], "为了健康，我每天走路上班",
              context: "Lin notices your walking shoes.", nudge: "Say you walk for your health.",
              rephrase: "为了健康，我每天走路上班。", example: "为了健康，我每天走路上班，很舒服")
          ]),

        t("zh-gram-compare", "比 and 没有…那么", "📊",
          "Lin asks you to compare two places",
          "这个城市比我的家乡大。坐地铁比开车快。我的家乡没有这里那么热闹。今天没有昨天那么冷。",
          [
            p("zh-gram-compare-bigger", "This city is bigger than my hometown", "这个城市比我的家乡大", ["比", "家乡"],
              tip: "A 比 B + adjective means A is more than B. Do not add 很 here.", cue: "这个城市大还是你的家乡大？", cueEnglish: "Is this city bigger, or your hometown?",
              nudge: "Say A 比 B + adjective.", example: "这个城市比我的家乡干净"),
            p("zh-gram-compare-faster", "Taking the subway is faster than driving", "坐地铁比开车快", ["比开车", "快"],
              tip: "The verb phrase can stand as the subject: 坐地铁 is taking the subway.", cue: "坐地铁和开车哪个快？", cueEnglish: "Which is faster, the subway or driving?",
              nudge: "Say 坐地铁比…快.", example: "骑车比走路快"),
            p("zh-gram-compare-lively", "My hometown is not as lively as here", "我的家乡没有这里那么热闹", ["家乡", "没有"],
              tip: "A 没有 B 那么 + adjective means A is not as adjective as B.", cue: "你的家乡热闹吗？", cueEnglish: "Is your hometown lively?",
              nudge: "Say 我的家乡没有…那么…", example: "我的家乡没有这里那么大"),
            p("zh-gram-compare-cold", "Today is not as cold as yesterday", "今天没有昨天那么冷", ["昨天", "没有"],
              tip: "Use 没有…那么 when the second thing is more.", cue: "今天比昨天冷吗？", cueEnglish: "Is today colder than yesterday?",
              nudge: "Say 今天没有昨天那么…", example: "今天没有昨天那么热")
          ],
          [
            b("zh-gram-compare-q1", "这个城市大还是你的家乡大？", "Is this city bigger, or your hometown?", ["比+家乡"], "这个城市比我的家乡大",
              context: "Lin spreads out a city map.", nudge: "Say this city is bigger, with 比.",
              rephrase: "这个城市比我的家乡大。", example: "这个城市比我的家乡大很多"),
            b("zh-gram-compare-q2", "坐地铁和开车哪个快？", "Which is faster, the subway or driving?", ["比+快"], "坐地铁比开车快",
              context: "You stand at the station entrance at rush hour.", nudge: "Say the subway is faster, with 比.",
              rephrase: "坐地铁比开车快。", example: "坐地铁比开车快，也很方便"),
            b("zh-gram-compare-q3", "今天比昨天冷吗？", "Is today colder than yesterday?", ["昨天+没有"], "今天没有昨天那么冷",
              context: "Lin pulls her scarf a little looser.", nudge: "Say it is not as cold as yesterday.",
              rephrase: "今天没有昨天那么冷。", example: "不冷，今天没有昨天那么冷")
          ]),

        t("zh-gram-cond", "如果…就", "🔀",
          "Lin asks what you would do under different conditions",
          "如果明天下雨，我就在家看书。如果有时间，我就去旅行。如果你想学好中文，就要多说。如果天气好，我们就去爬山。",
          [
            p("zh-gram-cond-rain", "If it rains tomorrow, I will stay home and read", "如果明天下雨，我就在家看书", ["如果", "就在家"],
              tip: "如果 starts the condition. 就 starts the result and goes before the verb.", cue: "明天下雨你怎么办？", cueEnglish: "What will you do if it rains tomorrow?",
              nudge: "Say 如果…，我就…", example: "如果明天下雨，我就在家休息"),
            p("zh-gram-cond-travel", "If I have time, I will go traveling", "如果有时间，我就去旅行", ["如果", "旅行"],
              tip: "The subject can be left out in the 如果 clause.", cue: "你有时间会做什么？", cueEnglish: "What will you do when you have time?",
              nudge: "Say 如果有时间，我就…", example: "如果有时间，我就去看朋友"),
            p("zh-gram-cond-speak", "If you want to learn Chinese well, you need to speak a lot", "如果你想学好中文，就要多说", ["想学好", "多说"],
              tip: "就要 means then you must. 多 + verb means do it more.", cue: "怎样才能学好中文？", cueEnglish: "How can I learn Chinese well?",
              nudge: "Say 就要多…", example: "如果你想学好中文，就要多听"),
            p("zh-gram-cond-hike", "If the weather is nice, we will go hiking", "如果天气好，我们就去爬山", ["天气好", "爬山"],
              tip: "爬山 means to go hiking, or climb a mountain.", cue: "如果周末天气好，你们去哪儿？", cueEnglish: "If the weekend is nice, where will you go?",
              nudge: "Say 如果天气好，我们就…", example: "如果天气好，我们就去海边")
          ],
          [
            b("zh-gram-cond-q1", "明天下雨你怎么办？", "What will you do if it rains tomorrow?", ["在家"], "如果明天下雨，我就在家看书",
              context: "Gray clouds gather over the tile roofs.", nudge: "Say if it rains, you stay home and read.",
              rephrase: "如果明天下雨，我就在家看书。", example: "如果明天下雨，我就在家看书，喝茶"),
            b("zh-gram-cond-q2", "你有时间会做什么？", "What will you do when you have time?", ["旅行"], "如果有时间，我就去旅行",
              context: "Lin looks at a travel poster.", nudge: "Say if you have time, you will travel.",
              rephrase: "如果有时间，我就去旅行。", example: "如果有时间，我就去旅行，看看新地方"),
            b("zh-gram-cond-q3", "怎样才能学好中文？", "How can I learn Chinese well?", ["多说"], "如果你想学好中文，就要多说",
              context: "A student asks Lin for a study tip, and she turns to you.", nudge: "Say you need to speak a lot.",
              rephrase: "如果你想学好中文，就要多说。", example: "想学好中文，就要多说")
          ]),

        t("zh-gram-perfect", "已经…了", "📝",
          "Lin asks what you have already done",
          "我已经吃过早饭了。我已经学了三年中文了。电影已经开始了。我已经决定去上海工作了。",
          [
            p("zh-gram-perfect-breakfast", "I have already eaten breakfast", "我已经吃过早饭了", ["已经", "早饭"],
              tip: "已经 goes before the verb, and 了 comes at the end: already done.", cue: "你吃早饭了吗？", cueEnglish: "Have you had breakfast?",
              nudge: "Say 我已经…了.", example: "我已经喝过茶了"),
            p("zh-gram-perfect-years", "I have already studied Chinese for three years", "我已经学了三年中文了", ["学了", "三年"],
              tip: "Two 了 show it started in the past and is still going.", cue: "你学中文学了多久？", cueEnglish: "How long have you studied Chinese?",
              nudge: "Say 我已经学了…年…了.", example: "我已经学了两年中文了"),
            p("zh-gram-perfect-movie", "The movie has already started", "电影已经开始了", ["电影", "开始"],
              tip: "已经…了 can describe any situation that has already begun.", cue: "我们是不是迟到了？", cueEnglish: "Are we late?",
              nudge: "Say 电影已经…了.", example: "电影已经结束了"),
            p("zh-gram-perfect-job", "I have already decided to work in Shanghai", "我已经决定去上海工作了", ["决定", "上海"],
              tip: "决定 + verb means decide to do something.", cue: "你对工作有什么打算？", cueEnglish: "What are your plans for work?",
              nudge: "Say 我已经决定…了.", example: "我已经决定去北京工作了")
          ],
          [
            b("zh-gram-perfect-q1", "你吃早饭了吗？", "Have you had breakfast?", ["已经+早饭"], "我已经吃过早饭了",
              context: "Lin steps out of the kitchen.", nudge: "Say you have already eaten.",
              rephrase: "我已经吃过早饭了。", example: "吃了，我已经吃过早饭了"),
            b("zh-gram-perfect-q2", "你学中文学了多久？", "How long have you studied Chinese?", ["三年"], "我已经学了三年中文了",
              context: "She admires your pronunciation.", nudge: "Say three years, with 已经…了.",
              rephrase: "我已经学了三年中文了。", example: "我已经学了三年中文了，还想学更多"),
            b("zh-gram-perfect-q3", "我们是不是迟到了？", "Are we late?", ["开始"], "电影已经开始了",
              context: "You hurry up the cinema steps.", nudge: "Say the movie has already started.",
              rephrase: "电影已经开始了。", example: "是的，电影已经开始了")
          ]),

        t("zh-gram-relative", "The 的 modifier", "🔗",
          "Lin asks about the people and things you describe",
          "这是我喜欢的书。我昨天买的衣服很漂亮。住在我楼上的人是老师。我最想去的地方是云南。",
          [
            p("zh-gram-rel-book", "This is the book I like", "这是我喜欢的书", ["喜欢的", "书"],
              tip: "Put the whole description before 的 and the noun: 我喜欢的书 means the book I like.", cue: "这本书你喜欢吗？", cueEnglish: "Do you like this book?",
              nudge: "Say 这是我…的书.", example: "这是我最喜欢的书"),
            p("zh-gram-rel-clothes", "The clothes I bought yesterday are pretty", "我昨天买的衣服很漂亮", ["买的", "衣服"],
              tip: "The time word stays inside the description: 我昨天买的.", cue: "你今天穿的是新衣服吗？", cueEnglish: "Are you wearing new clothes today?",
              nudge: "Say 我昨天买的…", example: "我上个月买的鞋很舒服"),
            p("zh-gram-rel-upstairs", "The person who lives above me is a teacher", "住在我楼上的人是老师", ["住在", "楼上"],
              tip: "The description can come before a person noun too: 住在我楼上的人.", cue: "你楼上住着谁？", cueEnglish: "Who lives upstairs from you?",
              nudge: "Say 住在我楼上的人是…", example: "住在我隔壁的人是医生"),
            p("zh-gram-rel-place", "The place I most want to go is Yunnan", "我最想去的地方是云南", ["最想去的", "云南"],
              tip: "最想去的地方 means the place I most want to go.", cue: "你最想去哪里旅行？", cueEnglish: "Where do you most want to travel?",
              nudge: "Say 我最想去的地方是…", example: "我最想去的地方是四川")
          ],
          [
            b("zh-gram-rel-q1", "这本书你喜欢吗？", "Do you like this book?", ["喜欢的"], "这是我喜欢的书",
              context: "Lin holds up a paperback in a bookshop.", nudge: "Say this is the book you like.",
              rephrase: "这是我喜欢的书。", example: "喜欢，这是我喜欢的书"),
            b("zh-gram-rel-q2", "你楼上住着谁？", "Who lives upstairs from you?", ["老师"], "住在我楼上的人是老师",
              context: "Footsteps sound above the stairwell.", nudge: "Say the person who lives above you is a teacher.",
              rephrase: "住在我楼上的人是老师。", example: "住在我楼上的人是老师，很友善"),
            b("zh-gram-rel-q3", "你最想去哪里旅行？", "Where do you most want to travel?", ["云南"], "我最想去的地方是云南",
              context: "She pins a postcard of mountains to the board.", nudge: "Say the place you most want to go is Yunnan.",
              rephrase: "我最想去的地方是云南。", example: "我最想去的地方是云南，那里很美")
          ]),

        t("zh-gram-subj", "应该 and 要是…的话", "💭",
          "Lin asks for advice and hopes about things that may happen",
          "你应该多休息。要是你有空的话，我们一起吃饭吧。我们应该早点出发。要是我有很多钱的话，我就去环游世界。",
          [
            p("zh-gram-subj-rest", "You should rest more", "你应该多休息", ["应该", "休息"],
              tip: "应该 means should. It goes before the verb.", cue: "我最近很累。", cueEnglish: "I have been so tired lately.",
              nudge: "Say 你应该多…", example: "你应该早点睡觉"),
            p("zh-gram-subj-free", "If you are free, let's eat together", "要是你有空的话，我们一起吃饭吧", ["要是", "有空"],
              tip: "要是…的话 is a spoken if. 的话 closes the if clause. 吧 makes it a suggestion.", cue: "我们什么时候见面？", cueEnglish: "When shall we meet?",
              nudge: "Say 要是你有空的话，…", example: "要是你有空的话，我们一起喝茶吧"),
            p("zh-gram-subj-leave", "We should leave early", "我们应该早点出发", ["应该", "出发"],
              tip: "早点 + verb means do it a bit earlier.", cue: "路上会堵车。", cueEnglish: "The roads will be jammed.",
              nudge: "Say 我们应该早点…", example: "我们应该早点起床"),
            p("zh-gram-subj-rich", "If I had a lot of money, I would travel the world", "要是我有很多钱的话，我就去环游世界", ["有很多钱", "环游"],
              tip: "要是…的话 also covers wishes that are unlikely.", cue: "如果你很有钱，你会做什么？", cueEnglish: "If you were rich, what would you do?",
              nudge: "Say 要是我有很多钱的话，我就…", example: "要是我有很多钱的话，我就买一座房子")
          ],
          [
            b("zh-gram-subj-q1", "我最近很累。", "I have been so tired lately.", ["休息"], "你应该多休息",
              context: "Lin rubs her eyes after a long week.", nudge: "Advise her to rest more, with 应该.",
              rephrase: "你应该多休息。", example: "你应该多休息，早点睡觉"),
            b("zh-gram-subj-q2", "我们什么时候见面？", "When shall we meet?", ["有空"], "要是你有空的话，我们一起吃饭吧",
              context: "She checks her calendar with you.", nudge: "Suggest eating together if she is free.",
              rephrase: "要是你有空的话，我们一起吃饭吧。", example: "要是你有空的话，我们一起吃饭吧，我请客"),
            b("zh-gram-subj-q3", "路上会堵车。", "The roads will be jammed.", ["出发"], "我们应该早点出发",
              context: "You both look at the clock by the door.", nudge: "Say you should leave earlier.",
              rephrase: "我们应该早点出发。", example: "那我们应该早点出发")
          ]),

        t("zh-gram-passive", "The 被 passive", "🪧",
          "Lin asks what happened to people and things",
          "我的自行车被偷了。这本书被翻译成了很多种语言。窗户被风吹开了。我被老师表扬了。",
          [
            p("zh-gram-pass-bike", "My bicycle was stolen", "我的自行车被偷了", ["被", "偷"],
              tip: "被 marks the thing that receives the action: A 被 + verb.", cue: "你为什么这么难过？", cueEnglish: "Why are you so upset?",
              nudge: "Say 我的…被…了.", example: "我的手机被偷了"),
            p("zh-gram-pass-book", "This book has been translated into many languages", "这本书被翻译成了很多种语言", ["翻译", "语言"],
              tip: "翻译成 means translate into. 种 is the measure word for kinds.", cue: "这本书有外语版吗？", cueEnglish: "Is there a foreign-language edition of this book?",
              nudge: "Say 这本书被翻译成了…", example: "这部电影被翻译成了很多种语言"),
            p("zh-gram-pass-window", "The window was blown open by the wind", "窗户被风吹开了", ["窗户", "吹开"],
              tip: "The agent goes after 被: 被风. 吹开 is blow plus the result open.", cue: "房间里怎么这么冷？", cueEnglish: "Why is it so cold in the room?",
              nudge: "Say 窗户被风…了.", example: "门被风吹开了"),
            p("zh-gram-pass-praise", "I was praised by the teacher", "我被老师表扬了", ["被老师", "表扬"],
              tip: "被 + person + verb: the person is the one who did it.", cue: "今天学校里有什么好事？", cueEnglish: "Was there any good news at school today?",
              nudge: "Say 我被老师…了.", example: "我被老师批评了")
          ],
          [
            b("zh-gram-pass-q1", "你为什么这么难过？", "Why are you so upset?", ["自行车"], "我的自行车被偷了",
              context: "Lin notices you walking in without your bike.", nudge: "Say your bicycle was stolen.",
              rephrase: "我的自行车被偷了。", example: "我的自行车被偷了，我只好走路"),
            b("zh-gram-pass-q2", "房间里怎么这么冷？", "Why is it so cold in the room?", ["窗户"], "窗户被风吹开了",
              context: "Papers flutter across the desk.", nudge: "Say the window was blown open by the wind.",
              rephrase: "窗户被风吹开了。", example: "窗户被风吹开了，我去关上"),
            b("zh-gram-pass-q3", "今天学校里有什么好事？", "Was there any good news at school today?", ["表扬"], "我被老师表扬了",
              context: "Lin sees you smiling as you come in.", nudge: "Say the teacher praised you.",
              rephrase: "我被老师表扬了。", example: "我被老师表扬了，很开心")
          ]),

        // MARK: Language and culture (lang)

        t("zh-lang-world", "Mandarin in the world", "🌏",
          "Lin asks where Chinese is spoken and how it varies",
          "全世界有很多人说中文。普通话是中国的通用语言。每个地方都有自己的方言和口音。很多外国人也在学中文。",
          [
            p("zh-lang-world-many", "Many people around the world speak Chinese", "全世界有很多人说中文", ["全世界", "说中文"],
              tip: "全世界 means the whole world. 有 + number + people + verb says how many speak it.", cue: "中文在哪些地方使用？", cueEnglish: "Where is Chinese used?",
              nudge: "Say 全世界有很多人…", example: "全世界有很多人学中文"),
            p("zh-lang-world-putonghua", "Putonghua is China's common language", "普通话是中国的通用语言", ["普通话", "通用"],
              tip: "普通话 is standard Mandarin. 通用语言 means a shared language.", cue: "中国人说什么话？", cueEnglish: "What language do people speak in China?",
              nudge: "Say 普通话是…", example: "普通话是学校里的通用语言"),
            p("zh-lang-world-dialect", "Every place has its own dialect and accent", "每个地方都有自己的方言和口音", ["方言", "口音"],
              tip: "每个地方都 means every place. 自己的 means its own.", cue: "各地的人说话一样吗？", cueEnglish: "Do people everywhere speak the same?",
              nudge: "Say 每个地方都有自己的…", example: "每个城市都有自己的口音"),
            p("zh-lang-world-foreign", "Many foreigners are also learning Chinese", "很多外国人也在学中文", ["外国人", "学中文"],
              tip: "也在 + verb means also doing it right now.", cue: "现在学中文的人多吗？", cueEnglish: "Are many people learning Chinese now?",
              nudge: "Say 很多外国人也在…", example: "很多外国人也在学汉字")
          ],
          [
            b("zh-lang-world-q1", "中文在哪些地方使用？", "Where is Chinese used?", ["全世界"], "全世界有很多人说中文",
              context: "Lin unrolls a world map on the market table.", nudge: "Say people all over the world speak it.",
              rephrase: "全世界有很多人说中文。", example: "全世界有很多人说中文，不只是在中国"),
            b("zh-lang-world-q2", "各地的人说话一样吗？", "Do people everywhere speak the same?", ["方言"], "每个地方都有自己的方言和口音",
              context: "Two vendors chat in different accents.", nudge: "Say every place has its own dialect and accent.",
              rephrase: "每个地方都有自己的方言和口音。", example: "不一样，每个地方都有自己的方言和口音"),
            b("zh-lang-world-q3", "现在学中文的人多吗？", "Are many people learning Chinese now?", ["外国人"], "很多外国人也在学中文",
              context: "She nods at a group of travelers by the stall.", nudge: "Say many foreigners are learning it too.",
              rephrase: "很多外国人也在学中文。", example: "很多外国人也在学中文，我也是")
          ]),

        t("zh-lang-customs", "Customs and celebrations", "🏮",
          "Lin asks which holidays you celebrate",
          "春节是中国最重要的节日。春节的时候，我们吃饺子。孩子们收到红包很开心。我最喜欢中秋节，大家一起吃月饼。",
          [
            p("zh-lang-customs-spring", "Spring Festival is China's most important holiday", "春节是中国最重要的节日", ["春节", "重要"],
              tip: "最 + adjective means the most. 节日 means holiday.", cue: "中国最大的节日是什么？", cueEnglish: "What is China's biggest holiday?",
              nudge: "Say 春节是…", example: "春节是一年中最热闹的节日"),
            p("zh-lang-customs-dumpling", "At Spring Festival we eat dumplings", "春节的时候，我们吃饺子", ["春节", "饺子"],
              tip: "…的时候 means when or during.", cue: "过年的时候你们吃什么？", cueEnglish: "What do you eat at New Year?",
              nudge: "Say 春节的时候，我们吃…", example: "春节的时候，我们吃年糕"),
            p("zh-lang-customs-envelope", "Children are happy to get red envelopes", "孩子们收到红包很开心", ["红包", "孩子"],
              tip: "红包 is a red envelope with gift money.", cue: "孩子们为什么喜欢过节？", cueEnglish: "Why do children like holidays?",
              nudge: "Say 孩子们收到…很开心.", example: "孩子们收到礼物很开心"),
            p("zh-lang-customs-mooncake", "I like Mid-Autumn most, when everyone eats mooncakes together", "我最喜欢中秋节，大家一起吃月饼", ["中秋节", "月饼"],
              tip: "最喜欢 means like the most. 一起 means together.", cue: "你最喜欢哪个节日？", cueEnglish: "Which holiday do you like best?",
              nudge: "Say 我最喜欢…", example: "我最喜欢元宵节，可以看灯笼")
          ],
          [
            b("zh-lang-customs-q1", "中国最大的节日是什么？", "What is China's biggest holiday?", ["春节"], "春节是中国最重要的节日",
              context: "Red lanterns sway above the market stalls.", nudge: "Say Spring Festival is the most important.",
              rephrase: "春节是中国最重要的节日。", example: "春节是中国最重要的节日，全家都回家"),
            b("zh-lang-customs-q2", "过年的时候你们吃什么？", "What do you eat at New Year?", ["饺子"], "春节的时候，我们吃饺子",
              context: "A vendor steams a basket of dumplings.", nudge: "Say you eat dumplings at Spring Festival.",
              rephrase: "春节的时候，我们吃饺子。", example: "春节的时候，我们吃饺子，很热闹"),
            b("zh-lang-customs-q3", "你最喜欢哪个节日？", "Which holiday do you like best?", ["中秋节"], "我最喜欢中秋节，大家一起吃月饼",
              context: "Lin points at a stack of mooncake boxes.", nudge: "Say you like Mid-Autumn the most.",
              rephrase: "我最喜欢中秋节，大家一起吃月饼。", example: "我最喜欢中秋节，月亮很圆")
          ]),

        t("zh-lang-register", "Formal or casual", "🎩",
          "Lin asks you to switch between polite and casual",
          "请问您可以帮我一下吗？打扰一下，请问洗手间在哪里？嗨，你最近怎么样？谢谢您抽出时间。",
          [
            p("zh-lang-reg-polite", "Excuse me, could you help me?", "请问您可以帮我一下吗", ["请问", "您"],
              tip: "您 is the respectful you, for elders and strangers. 请问 opens a polite question.", cue: "有什么可以帮您的吗？", cueEnglish: "How can I help you?",
              nudge: "Start with 请问您…", example: "请问您可以说慢一点吗"),
            p("zh-lang-reg-excuse", "Excuse me, where is the restroom?", "打扰一下，请问洗手间在哪里", ["打扰", "洗手间"],
              tip: "打扰一下 means sorry to bother you. Use it with a stranger before asking.", cue: "你想找什么地方？", cueEnglish: "What place are you looking for?",
              nudge: "Say 打扰一下，请问…在哪里.", example: "打扰一下，请问地铁站在哪里"),
            p("zh-lang-reg-casual", "Hi, how have you been lately?", "嗨，你最近怎么样", ["嗨", "最近"],
              tip: "With friends, use 你 and a casual hello.", cue: "遇到好朋友，你怎么打招呼？", cueEnglish: "How do you greet a good friend?",
              nudge: "Say 嗨，你最近…", example: "嗨，你最近忙吗"),
            p("zh-lang-reg-thanks", "Thank you for taking the time", "谢谢您抽出时间", ["谢谢您", "抽出时间"],
              tip: "抽出时间 means to find the time. 您 shows respect.", cue: "今天的讲解就到这里。", cueEnglish: "That is all for today's talk.",
              nudge: "Say 谢谢您…", example: "谢谢您今天抽出时间")
          ],
          [
            b("zh-lang-reg-q1", "有什么可以帮您的吗？", "How can I help you?", ["请问"], "请问您可以帮我一下吗",
              context: "A shop assistant steps toward you with a smile.", nudge: "Ask politely, with 请问 and 您.",
              rephrase: "请问您可以帮我一下吗？", example: "请问您可以帮我一下吗，我想找一本书"),
            b("zh-lang-reg-q2", "你想找什么地方？", "What place are you looking for?", ["洗手间"], "打扰一下，请问洗手间在哪里",
              context: "You stop a stranger in the market.", nudge: "Say 打扰一下 first, then ask.",
              rephrase: "打扰一下，请问洗手间在哪里？", example: "打扰一下，请问洗手间在哪里呀"),
            b("zh-lang-reg-q3", "遇到好朋友，你怎么打招呼？", "How do you greet a good friend?", ["最近"], "嗨，你最近怎么样",
              context: "Lin tests how you shift to a casual tone.", nudge: "Greet a friend with casual 你.",
              rephrase: "嗨，你最近怎么样？", example: "嗨，你最近怎么样，好久不见")
          ]),

        // MARK: Art and creativity (art)

        t("zh-art-visual", "Murals and painting", "🎨",
          "Lin shows you a mural and asks what it means",
          "这幅壁画讲的是这个街区的故事。画家用了很鲜艳的颜色。画里的细节让我印象深刻。艺术反映了社区的生活。",
          [
            p("zh-art-visual-story", "This mural tells the story of this neighborhood", "这幅壁画讲的是这个街区的故事", ["壁画", "故事"],
              tip: "幅 is the measure word for paintings. 讲 means to tell.", cue: "你在这幅壁画里看到了什么？", cueEnglish: "What do you see in this mural?",
              nudge: "Say 这幅壁画讲的是…", example: "这幅壁画讲的是一个老人的故事"),
            p("zh-art-visual-colors", "The painter used very bright colors", "画家用了很鲜艳的颜色", ["画家", "鲜艳"],
              tip: "用 + noun means to use. 鲜艳 means bright and vivid.", cue: "你喜欢这种风格吗？", cueEnglish: "Do you like this style?",
              nudge: "Say 画家用了…的颜色.", example: "画家用了很深的颜色"),
            p("zh-art-visual-detail", "The details in the painting impressed me deeply", "画里的细节让我印象深刻", ["细节", "印象深刻"],
              tip: "让我印象深刻 means left a deep impression on me.", cue: "你觉得怎么样？", cueEnglish: "What do you think of it?",
              nudge: "Say …让我印象深刻.", example: "这幅画的颜色让我印象深刻"),
            p("zh-art-visual-reflect", "Art reflects community life", "艺术反映了社区的生活", ["艺术", "反映"],
              tip: "反映 means to reflect or show.", cue: "艺术为什么重要？", cueEnglish: "Why is art important?",
              nudge: "Say 艺术反映了…", example: "艺术反映了一个时代")
          ],
          [
            b("zh-art-visual-q1", "你在这幅壁画里看到了什么？", "What do you see in this mural?", ["故事"], "这幅壁画讲的是这个街区的故事",
              context: "A painted wall glows in the afternoon sun.", nudge: "Say the mural tells the neighborhood's story.",
              rephrase: "这幅壁画讲的是这个街区的故事。", example: "这幅壁画讲的是这个街区的故事，很有意思"),
            b("zh-art-visual-q2", "你喜欢这种风格吗？", "Do you like this style?", ["鲜艳"], "画家用了很鲜艳的颜色",
              context: "Lin points to bold reds and blues.", nudge: "Mention the bright colors.",
              rephrase: "画家用了很鲜艳的颜色。", example: "喜欢，画家用了很鲜艳的颜色"),
            b("zh-art-visual-q3", "艺术为什么重要？", "Why is art important?", ["反映"], "艺术反映了社区的生活",
              context: "She steps back to take in the whole wall.", nudge: "Say art reflects community life.",
              rephrase: "艺术反映了社区的生活。", example: "因为艺术反映了社区的生活")
          ]),

        t("zh-art-music", "Music and dance", "🎻",
          "Lin asks what music moves you",
          "我喜欢听古典音乐。二胡的声音很动人。我周末常常去听音乐会。我从十岁起就学弹钢琴。",
          [
            p("zh-art-music-classic", "I like listening to classical music", "我喜欢听古典音乐", ["喜欢听", "古典"],
              tip: "喜欢听 means like to listen to.", cue: "你平时听什么音乐？", cueEnglish: "What music do you usually listen to?",
              nudge: "Say 我喜欢听…", example: "我喜欢听民族音乐"),
            p("zh-art-music-erhu", "The sound of the erhu is very moving", "二胡的声音很动人", ["二胡", "动人"],
              tip: "二胡 is a two-stringed Chinese fiddle. 动人 means touching.", cue: "你听过二胡吗？", cueEnglish: "Have you heard the erhu?",
              nudge: "Say 二胡的声音很…", example: "古筝的声音很好听"),
            p("zh-art-music-concert", "On weekends I often go to concerts", "我周末常常去听音乐会", ["周末", "音乐会"],
              tip: "Time words like 周末 come before the verb.", cue: "你喜欢做什么消遣？", cueEnglish: "What do you like to do for fun?",
              nudge: "Say 我周末常常去…", example: "我周末常常去听歌剧"),
            p("zh-art-music-piano", "I have played the piano since I was ten", "我从十岁起就学弹钢琴", ["十岁", "钢琴"],
              tip: "从…起 means since. 弹 is for playing piano and strings.", cue: "你从什么时候开始学乐器？", cueEnglish: "When did you start learning an instrument?",
              nudge: "Say 我从…起就学…", example: "我从八岁起就学弹吉他")
          ],
          [
            b("zh-art-music-q1", "你平时听什么音乐？", "What music do you usually listen to?", ["古典"], "我喜欢听古典音乐",
              context: "Soft strings drift from a nearby window.", nudge: "Say you like classical music.",
              rephrase: "我喜欢听古典音乐。", example: "我喜欢听古典音乐，让人很放松"),
            b("zh-art-music-q2", "你喜欢做什么消遣？", "What do you like to do for fun?", ["音乐会"], "我周末常常去听音乐会",
              context: "Lin hands you a concert flyer.", nudge: "Say you often go to concerts at the weekend.",
              rephrase: "我周末常常去听音乐会。", example: "我周末常常去听音乐会，和朋友一起"),
            b("zh-art-music-q3", "你从什么时候开始学乐器？", "When did you start learning an instrument?", ["钢琴"], "我从十岁起就学弹钢琴",
              context: "She eyes a piano by the wall.", nudge: "Say you started piano at ten.",
              rephrase: "我从十岁起就学弹钢琴。", example: "我从十岁起就学弹钢琴，现在还在练")
          ]),

        t("zh-art-architecture", "Architecture", "🏛️",
          "Lin walks you past old buildings and asks what you notice",
          "这座寺庙比旁边的广场古老得多。这座老房子有红色的柱子。我觉得传统建筑最有特色。这里的老房子和花园一样漂亮。",
          [
            p("zh-art-arch-older", "This temple is much older than the square next to it", "这座寺庙比旁边的广场古老得多", ["寺庙", "古老得多"],
              tip: "比 + adjective + 得多 means much more than. 座 is the measure word for buildings.", cue: "这座寺庙和旁边的广场，哪个更古老？", cueEnglish: "The temple or the square next to it, which is older?",
              nudge: "Say 这座寺庙比…古老得多.", example: "这座塔比那座楼高得多"),
            p("zh-art-arch-pillars", "This old house has red pillars", "这座老房子有红色的柱子", ["柱子", "红色"],
              tip: "有 + noun says what something has.", cue: "这座房子有什么特别的地方？", cueEnglish: "What is special about this house?",
              nudge: "Say 这座老房子有…", example: "这座老房子有一个大院子"),
            p("zh-art-arch-traditional", "I think traditional architecture has the most character", "我觉得传统建筑最有特色", ["传统建筑", "最有特色"],
              tip: "最有特色 means the most distinctive.", cue: "你最喜欢哪种建筑风格？", cueEnglish: "Which architectural style do you like most?",
              nudge: "Say 我觉得…最有特色.", example: "我觉得现代建筑最有特色"),
            p("zh-art-arch-garden", "The old houses here are as pretty as the garden", "这里的老房子和花园一样漂亮", ["房子", "一样漂亮"],
              tip: "A 和 B 一样 + adjective means A is as adjective as B.", cue: "这里的老房子怎么样？", cueEnglish: "What are the old houses here like?",
              nudge: "Say …和…一样漂亮.", example: "这里的老房子和画一样好看")
          ],
          [
            b("zh-art-arch-q1", "这座寺庙和旁边的广场，哪个更古老？", "The temple or the square next to it, which is older?", ["古老得多"], "这座寺庙比旁边的广场古老得多",
              context: "Lin stops beneath a curved temple roof.", nudge: "Say the temple is much older, with 比.",
              rephrase: "这座寺庙比旁边的广场古老得多。", example: "这座寺庙比旁边的广场古老得多，有几百年了"),
            b("zh-art-arch-q2", "这座房子有什么特别的地方？", "What is special about this house?", ["柱子"], "这座老房子有红色的柱子",
              context: "She runs a hand along a painted beam.", nudge: "Mention the red pillars.",
              rephrase: "这座老房子有红色的柱子。", example: "这座老房子有红色的柱子，很漂亮"),
            b("zh-art-arch-q3", "你最喜欢哪种建筑风格？", "Which architectural style do you like most?", ["传统建筑"], "我觉得传统建筑最有特色",
              context: "The street ahead mixes old tile roofs and glass towers.", nudge: "Say traditional architecture is the most distinctive.",
              rephrase: "我觉得传统建筑最有特色。", example: "我觉得传统建筑最有特色，也很有历史")
          ]),

        t("zh-art-fashion", "Fashion and style", "👗",
          "Lin compliments your outfit and asks what it says about you",
          "衣服能说明一个人的性格。我喜欢穿深色的衣服。你穿的这件外套很时尚。这件衬衫是我在市场买的。",
          [
            p("zh-art-fash-clothes", "Clothes can say something about a person's character", "衣服能说明一个人的性格", ["衣服", "性格"],
              tip: "说明 means to show or explain. 性格 means personality.", cue: "你的衣服说明了什么？", cueEnglish: "What do your clothes say about you?",
              nudge: "Say 衣服能说明…", example: "衣服能说明一个人的心情"),
            p("zh-art-fash-dark", "I like to wear dark-colored clothes", "我喜欢穿深色的衣服", ["喜欢穿", "深色"],
              tip: "喜欢穿 means like to wear. 深色 means dark colors.", cue: "你喜欢什么颜色的衣服？", cueEnglish: "What color of clothes do you like?",
              nudge: "Say 我喜欢穿…的衣服.", example: "我喜欢穿浅色的衣服"),
            p("zh-art-fash-stylish", "The jacket you are wearing is very stylish", "你穿的这件外套很时尚", ["外套", "时尚"],
              tip: "件 is the measure word for clothes. 你穿的 means the one you wear.", cue: "我今天穿了一件新外套。", cueEnglish: "I am wearing a new jacket today.",
              nudge: "Say 你穿的这件…很时尚.", example: "你穿的这条裙子很漂亮"),
            p("zh-art-fash-shirt", "I bought this shirt at the market", "这件衬衫是我在市场买的", ["衬衫", "市场"],
              tip: "是…的 stresses where or how it happened.", cue: "你的衬衫是在哪里买的？", cueEnglish: "Where did you buy your shirt?",
              nudge: "Say 这件衬衫是我在…买的.", example: "这件外套是我在网上买的")
          ],
          [
            b("zh-art-fash-q1", "你的衣服说明了什么？", "What do your clothes say about you?", ["性格"], "衣服能说明一个人的性格",
              context: "Lin looks you up and down, smiling.", nudge: "Say clothes can show a person's character.",
              rephrase: "衣服能说明一个人的性格。", example: "我觉得衣服能说明一个人的性格"),
            b("zh-art-fash-q2", "你喜欢什么颜色的衣服？", "What color of clothes do you like?", ["深色"], "我喜欢穿深色的衣服",
              context: "She holds up a gray scarf.", nudge: "Say you like dark colors.",
              rephrase: "我喜欢穿深色的衣服。", example: "我喜欢穿深色的衣服，很百搭"),
            b("zh-art-fash-q3", "你的衬衫是在哪里买的？", "Where did you buy your shirt?", ["市场"], "这件衬衫是我在市场买的",
              context: "A tailor's shop stands across the lane.", nudge: "Say you bought it at the market.",
              rephrase: "这件衬衫是我在市场买的。", example: "这件衬衫是我在市场买的，很便宜")
          ]),

        // MARK: Science and technology (sci)

        t("zh-sci-phone", "My phone and me", "📱",
          "Lin asks how much you depend on your phone",
          "我用手机做很多事。我每天花很多时间刷社交媒体。手机帮我和家人保持联系。手机是一个很有用的工具。",
          [
            p("zh-sci-phone-many", "I use my phone to do many things", "我用手机做很多事", ["手机", "很多事"],
              tip: "用 + tool + verb means to do something with a tool.", cue: "你用手机做什么？", cueEnglish: "What do you use your phone for?",
              nudge: "Say 我用手机做…", example: "我用手机看新闻"),
            p("zh-sci-phone-time", "I spend a lot of time on social media every day", "我每天花很多时间刷社交媒体", ["花很多时间", "社交媒体"],
              tip: "花 + time + verb means to spend time doing. 刷 is to scroll.", cue: "你每天花多长时间玩手机？", cueEnglish: "How long do you spend on your phone each day?",
              nudge: "Say 我每天花很多时间…", example: "我每天花两个小时看视频"),
            p("zh-sci-phone-family", "My phone helps me stay in touch with my family", "手机帮我和家人保持联系", ["家人", "联系"],
              tip: "帮 + person + verb means helps someone do it.", cue: "手机对你有帮助吗？", cueEnglish: "Does your phone help you?",
              nudge: "Say 手机帮我和…保持联系.", example: "手机帮我和朋友保持联系"),
            p("zh-sci-phone-tool", "A phone is a very useful tool", "手机是一个很有用的工具", ["工具", "有用"],
              tip: "工具 means tool.", cue: "手机有用吗？", cueEnglish: "Is a phone useful?",
              nudge: "Say 手机是一个…的工具.", example: "手机是一个很方便的工具")
          ],
          [
            b("zh-sci-phone-q1", "你用手机做什么？", "What do you use your phone for?", ["很多事"], "我用手机做很多事",
              context: "Lin's phone buzzes on the classroom desk.", nudge: "Say you do many things with it.",
              rephrase: "我用手机做很多事。", example: "我用手机做很多事，什么都离不开它"),
            b("zh-sci-phone-q2", "你每天花多长时间玩手机？", "How long do you spend on your phone each day?", ["社交媒体"], "我每天花很多时间刷社交媒体",
              context: "She puts her own phone face down.", nudge: "Say you spend a lot of time on social media.",
              rephrase: "我每天花很多时间刷社交媒体。", example: "我每天花很多时间刷社交媒体，有点太多了"),
            b("zh-sci-phone-q3", "手机对你有帮助吗？", "Does your phone help you?", ["联系"], "手机帮我和家人保持联系",
              context: "A video call from a relative lights up your screen.", nudge: "Say it helps you stay in touch with family.",
              rephrase: "手机帮我和家人保持联系。", example: "有，手机帮我和家人保持联系")
          ]),

        t("zh-sci-innov", "Innovation", "🔬",
          "Lin tells you about a discovery in the news",
          "科学家研发了一种新疫苗。人工智能正在改变我们的工作。这是一个重要的进步。我认为未来的生活节奏会更快。",
          [
            p("zh-sci-innov-vaccine", "Scientists developed a new vaccine", "科学家研发了一种新疫苗", ["科学家", "疫苗"],
              tip: "研发 means to research and develop. 了 marks it as done.", cue: "你看了昨天的新闻吗？", cueEnglish: "Did you read yesterday's news?",
              nudge: "Say 科学家研发了…", example: "科学家研发了一种新药"),
            p("zh-sci-innov-ai", "Artificial intelligence is changing our work", "人工智能正在改变我们的工作", ["人工智能", "改变"],
              tip: "正在 + verb means is in the middle of doing.", cue: "你怎么看人工智能？", cueEnglish: "What do you think about artificial intelligence?",
              nudge: "Say 人工智能正在改变…", example: "人工智能正在改变我们的生活"),
            p("zh-sci-innov-advance", "This is an important step forward", "这是一个重要的进步", ["重要", "进步"],
              tip: "进步 means progress.", cue: "你觉得这是好事吗？", cueEnglish: "Do you think it is a good thing?",
              nudge: "Say 这是一个…的进步.", example: "这是一个很大的进步"),
            p("zh-sci-innov-future", "I think the pace of life will be faster in the future", "我认为未来的生活节奏会更快", ["未来", "节奏"],
              tip: "会 + adjective predicts the future. 更 means even more.", cue: "未来会是什么样子？", cueEnglish: "What will the future be like?",
              nudge: "Say 我认为未来…会更…", example: "我认为未来的城市会更干净")
          ],
          [
            b("zh-sci-innov-q1", "你看了昨天的新闻吗？", "Did you read yesterday's news?", ["疫苗"], "科学家研发了一种新疫苗",
              context: "Lin shows you a headline on her tablet.", nudge: "Say scientists developed a new vaccine.",
              rephrase: "科学家研发了一种新疫苗。", example: "看了，科学家研发了一种新疫苗"),
            b("zh-sci-innov-q2", "你怎么看人工智能？", "What do you think about artificial intelligence?", ["改变"], "人工智能正在改变我们的工作",
              context: "A robot arm demo plays on a screen behind her.", nudge: "Say it is changing our work.",
              rephrase: "人工智能正在改变我们的工作。", example: "人工智能正在改变我们的工作，也改变学习"),
            b("zh-sci-innov-q3", "未来会是什么样子？", "What will the future be like?", ["节奏"], "我认为未来的生活节奏会更快",
              context: "She looks out the window at the traffic.", nudge: "Say you think the pace of life will be faster.",
              rephrase: "我认为未来的生活节奏会更快。", example: "我认为未来的生活节奏会更快，我们要适应")
          ]),

        t("zh-sci-everyday", "Science in daily life", "🧪",
          "Lin asks what science you notice at home",
          "科学就在我们的厨房里。水烧开的时候会变成蒸汽。太阳能板可以帮我们省电。我用软件学习外语。",
          [
            p("zh-sci-every-kitchen", "Science is right in our kitchen", "科学就在我们的厨房里", ["科学", "厨房"],
              tip: "就在 means right in, right at.", cue: "你在哪里能看到科学？", cueEnglish: "Where can you see science?",
              nudge: "Say 科学就在…", example: "科学就在我们身边"),
            p("zh-sci-every-steam", "When water boils, it turns into steam", "水烧开的时候会变成蒸汽", ["烧开", "蒸汽"],
              tip: "变成 means turns into. …的时候 means when.", cue: "水烧开了会怎么样？", cueEnglish: "What happens when the water boils?",
              nudge: "Say 水烧开的时候会变成…", example: "水结冰的时候会变成冰块"),
            p("zh-sci-every-solar", "Solar panels can help us save electricity", "太阳能板可以帮我们省电", ["太阳能", "省电"],
              tip: "可以 + verb means can. 省电 means save power.", cue: "你家有太阳能板吗？", cueEnglish: "Does your home have solar panels?",
              nudge: "Say 太阳能板可以帮我们…", example: "太阳能板可以帮我们省钱"),
            p("zh-sci-every-app", "I use an app to learn foreign languages", "我用软件学习外语", ["软件", "外语"],
              tip: "用 + tool + verb says how you do it.", cue: "你怎么学外语？", cueEnglish: "How do you learn foreign languages?",
              nudge: "Say 我用软件…", example: "我用视频学习外语")
          ],
          [
            b("zh-sci-every-q1", "你在哪里能看到科学？", "Where can you see science?", ["厨房"], "科学就在我们的厨房里",
              context: "Lin stirs a pot on a small stove.", nudge: "Say science is in the kitchen.",
              rephrase: "科学就在我们的厨房里。", example: "科学就在我们的厨房里，煮饭就是化学"),
            b("zh-sci-every-q2", "水烧开了会怎么样？", "What happens when the water boils?", ["蒸汽"], "水烧开的时候会变成蒸汽",
              context: "The kettle starts to whistle.", nudge: "Say it turns into steam.",
              rephrase: "水烧开的时候会变成蒸汽。", example: "水烧开的时候会变成蒸汽，很烫"),
            b("zh-sci-every-q3", "你怎么学外语？", "How do you learn foreign languages?", ["软件"], "我用软件学习外语",
              context: "She sees a language app open on your phone.", nudge: "Say you use an app.",
              rephrase: "我用软件学习外语。", example: "我用软件学习外语，每天二十分钟")
          ]),

        t("zh-sci-impact", "Impact on society", "⚖️",
          "Lin asks whether technology helps or hurts",
          "科技创造了新工作，也让一些工作消失了。我觉得科技有好处，但是也有风险。年轻人花太多时间看屏幕。有必要管理社交媒体。",
          [
            p("zh-sci-impact-jobs", "Technology created new jobs and made some jobs disappear", "科技创造了新工作，也让一些工作消失了", ["创造", "消失"],
              tip: "也 means also. 让 + noun + verb means causes it to happen.", cue: "科技是好还是坏？", cueEnglish: "Is technology good or bad?",
              nudge: "Say 科技创造了…，也让…消失了.", example: "科技创造了新机会"),
            p("zh-sci-impact-risks", "I think technology has benefits, but also risks", "我觉得科技有好处，但是也有风险", ["好处", "风险"],
              tip: "但是 means but. 好处 is benefit and 风险 is risk.", cue: "你怎么看科技的影响？", cueEnglish: "What do you think of technology's effects?",
              nudge: "Say 我觉得科技有好处，但是…", example: "我觉得科技有好处，但是也有问题"),
            p("zh-sci-impact-screens", "Young people spend too much time looking at screens", "年轻人花太多时间看屏幕", ["年轻人", "屏幕"],
              tip: "太多 means too much. 看屏幕 means to look at a screen.", cue: "年轻人呢？", cueEnglish: "And young people?",
              nudge: "Say 年轻人花太多时间…", example: "孩子花太多时间玩游戏"),
            p("zh-sci-impact-regulate", "It is necessary to regulate social media", "有必要管理社交媒体", ["必要", "管理"],
              tip: "有必要 + verb means it is necessary to.", cue: "应该怎么做？", cueEnglish: "What should be done?",
              nudge: "Say 有必要管理…", example: "有必要管理网络游戏")
          ],
          [
            b("zh-sci-impact-q1", "科技是好还是坏？", "Is technology good or bad?", ["创造"], "科技创造了新工作，也让一些工作消失了",
              context: "A factory robot hums across the classroom screen.", nudge: "Say it creates new jobs and removes some.",
              rephrase: "科技创造了新工作，也让一些工作消失了。", example: "科技创造了新工作，也让一些工作消失了，有好有坏"),
            b("zh-sci-impact-q2", "你怎么看科技的影响？", "What do you think of technology's effects?", ["风险"], "我觉得科技有好处，但是也有风险",
              context: "Lin writes two columns on the board: good and bad.", nudge: "Say there are benefits, but also risks.",
              rephrase: "我觉得科技有好处，但是也有风险。", example: "我觉得科技有好处，但是也有风险，要小心"),
            b("zh-sci-impact-q3", "应该怎么做？", "What should be done?", ["管理"], "有必要管理社交媒体",
              context: "The class turns to you for a final suggestion.", nudge: "Say it is necessary to regulate social media.",
              rephrase: "有必要管理社交媒体。", example: "我觉得有必要管理社交媒体")
          ]),

        // MARK: Contemporary life (cont)

        t("zh-cont-career", "Career plans", "🎯",
          "Lin asks what you studied, did, and want to do",
          "我想学工程。我在办公室工作过两年。有一天我要开一家自己的公司。我打算在这里申请一份工作。",
          [
            p("zh-cont-career-study", "I want to study engineering", "我想学工程", ["想学", "工程"],
              tip: "想 + verb means want to. 学 means to study.", cue: "你想学什么专业？", cueEnglish: "What do you want to study?",
              nudge: "Say 我想学…", example: "我想学医"),
            p("zh-cont-career-worked", "I worked in an office for two years", "我在办公室工作过两年", ["办公室", "两年"],
              tip: "过 shows it is a finished experience. The length comes after the verb.", cue: "你以前在哪里工作？", cueEnglish: "Where did you work before?",
              nudge: "Say 我在…工作过两年.", example: "我在商店工作过一年"),
            p("zh-cont-career-business", "One day I want to open a company of my own", "有一天我要开一家自己的公司", ["有一天", "公司"],
              tip: "有一天 means one day. 家 is the measure word for companies.", cue: "你将来想做什么？", cueEnglish: "What do you want to do in the future?",
              nudge: "Say 有一天我要…", example: "有一天我要开一家饭馆"),
            p("zh-cont-career-apply", "I plan to apply for a job here", "我打算在这里申请一份工作", ["打算", "申请"],
              tip: "打算 + verb means plan to. 份 is the measure word for jobs.", cue: "你现在有什么计划？", cueEnglish: "What are your plans now?",
              nudge: "Say 我打算…申请一份工作.", example: "我打算申请一所大学")
          ],
          [
            b("zh-cont-career-q1", "你想学什么专业？", "What do you want to study?", ["工程"], "我想学工程",
              context: "Lin looks over a campus brochure with you.", nudge: "Say you want to study engineering.",
              rephrase: "我想学工程。", example: "我想学工程，因为我喜欢设计"),
            b("zh-cont-career-q2", "你以前在哪里工作？", "Where did you work before?", ["办公室"], "我在办公室工作过两年",
              context: "She asks while reading your résumé.", nudge: "Say you worked in an office for two years.",
              rephrase: "我在办公室工作过两年。", example: "我在办公室工作过两年，做行政"),
            b("zh-cont-career-q3", "你将来想做什么？", "What do you want to do in the future?", ["有一天"], "有一天我要开一家自己的公司",
              context: "A small shop sign catches her eye as you walk.", nudge: "Say one day you want your own company.",
              rephrase: "有一天我要开一家自己的公司。", example: "有一天我要开一家自己的公司，做茶叶生意")
          ]),

        t("zh-cont-health", "Food and health", "🥗",
          "Lin asks about your routine and what you eat",
          "我比以前多吃蔬菜。我每天应该睡八个小时。我头有点疼。经常运动对身体很重要。",
          [
            p("zh-cont-health-veg", "I eat more vegetables than before", "我比以前多吃蔬菜", ["比以前", "蔬菜"],
              tip: "比以前 means than before. 多 + verb means do more of it.", cue: "你的饮食怎么样？", cueEnglish: "What is your diet like?",
              nudge: "Say 我比以前多吃…", example: "我比以前多喝水"),
            p("zh-cont-health-sleep", "I should sleep eight hours a day", "我每天应该睡八个小时", ["应该", "八个小时"],
              tip: "应该 means should. 个 comes between the number and 小时.", cue: "你每天应该睡几个小时？", cueEnglish: "How many hours should you sleep a day?",
              nudge: "Say 我每天应该睡…", example: "我每天应该喝八杯水"),
            p("zh-cont-health-head", "My head hurts a little", "我头有点疼", ["头", "有点疼"],
              tip: "有点 + adjective means a little, usually something unpleasant.", cue: "你今天感觉怎么样？", cueEnglish: "How do you feel today?",
              nudge: "Say 我头有点…", example: "我肚子有点疼"),
            p("zh-cont-health-exercise", "Exercising regularly is important for the body", "经常运动对身体很重要", ["运动", "身体"],
              tip: "对…很重要 means is important for.", cue: "你经常运动吗？", cueEnglish: "Do you exercise often?",
              nudge: "Say 经常运动对…很重要.", example: "多睡觉对身体很重要")
          ],
          [
            b("zh-cont-health-q1", "你的饮食怎么样？", "What is your diet like?", ["蔬菜"], "我比以前多吃蔬菜",
              context: "Lin sets a bowl of greens on the table.", nudge: "Say you eat more vegetables than before.",
              rephrase: "我比以前多吃蔬菜。", example: "我比以前多吃蔬菜，少吃肉"),
            b("zh-cont-health-q2", "你每天应该睡几个小时？", "How many hours should you sleep a day?", ["八个小时"], "我每天应该睡八个小时",
              context: "She yawns after a late night.", nudge: "Say you should sleep eight hours.",
              rephrase: "我每天应该睡八个小时。", example: "我每天应该睡八个小时，但有时候睡不够"),
            b("zh-cont-health-q3", "你经常运动吗？", "Do you exercise often?", ["身体"], "经常运动对身体很重要",
              context: "A group does morning tai chi in the park.", nudge: "Say regular exercise is important for the body.",
              rephrase: "经常运动对身体很重要。", example: "经常运动对身体很重要，我每天都走路")
          ]),

        t("zh-cont-leisure", "Sports and free time", "⚽",
          "Lin asks what you do on your day off",
          "我每周二在公园跑步。我喜欢打网球。我们队星期天赢了。那场比赛很精彩。",
          [
            p("zh-cont-leisure-run", "On Tuesdays I run in the park", "我每周二在公园跑步", ["周二", "跑步"],
              tip: "每周二 means every Tuesday. The time comes before the place and verb.", cue: "你空闲时间做什么？", cueEnglish: "What do you do in your free time?",
              nudge: "Say 我每周…在公园…", example: "我每周六在公园散步"),
            p("zh-cont-leisure-tennis", "I like playing tennis", "我喜欢打网球", ["喜欢", "网球"],
              tip: "打 is the verb for ball games played with hands or a racket.", cue: "你喜欢什么运动？", cueEnglish: "What sport do you like?",
              nudge: "Say 我喜欢打…", example: "我喜欢打篮球"),
            p("zh-cont-leisure-won", "Our team won on Sunday", "我们队星期天赢了", ["我们队", "赢了"],
              tip: "赢 means to win. 了 marks it as done.", cue: "你们队这个星期天怎么样？", cueEnglish: "How did your team do this Sunday?",
              nudge: "Say 我们队星期天…了.", example: "我们队星期六输了"),
            p("zh-cont-leisure-game", "That match was thrilling", "那场比赛很精彩", ["比赛", "精彩"],
              tip: "场 is the measure word for matches and shows. 精彩 means brilliant.", cue: "那场比赛怎么样？", cueEnglish: "How was that match?",
              nudge: "Say 那场比赛很…", example: "那场比赛很紧张")
          ],
          [
            b("zh-cont-leisure-q1", "你空闲时间做什么？", "What do you do in your free time?", ["跑步"], "我每周二在公园跑步",
              context: "Lin ties her sneakers by the park gate.", nudge: "Say you run in the park on Tuesdays.",
              rephrase: "我每周二在公园跑步。", example: "我每周二在公园跑步，很放松"),
            b("zh-cont-leisure-q2", "你喜欢什么运动？", "What sport do you like?", ["网球"], "我喜欢打网球",
              context: "Courts stretch out beside the path.", nudge: "Say you like playing tennis.",
              rephrase: "我喜欢打网球。", example: "我喜欢打网球，每个周末都打"),
            b("zh-cont-leisure-q3", "你们队这个星期天怎么样？", "How did your team do this Sunday?", ["赢了"], "我们队星期天赢了",
              context: "She sees your team jersey in your bag.", nudge: "Say your team won on Sunday.",
              rephrase: "我们队星期天赢了。", example: "我们队星期天赢了，大家都很高兴")
          ]),

        t("zh-cont-media", "Shows and podcasts", "📺",
          "Lin asks what you watch and listen to",
          "我昨晚看了一部很好看的电影。中文电视剧很受欢迎。我在地铁上听播客。十年前，这些节目还不存在。",
          [
            p("zh-cont-media-movie", "Last night I watched a really good movie", "我昨晚看了一部很好看的电影", ["昨晚", "电影"],
              tip: "部 is the measure word for movies. 好看 means good to watch.", cue: "你昨晚看了什么？", cueEnglish: "What did you watch last night?",
              nudge: "Say 我昨晚看了一部…", example: "我昨晚看了一部很有意思的纪录片"),
            p("zh-cont-media-series", "Chinese TV series are very popular", "中文电视剧很受欢迎", ["电视剧", "受欢迎"],
              tip: "受欢迎 means to be welcomed, popular.", cue: "你看中文电视剧吗？", cueEnglish: "Do you watch Chinese TV series?",
              nudge: "Say 中文电视剧很…", example: "这部电视剧很受欢迎"),
            p("zh-cont-media-podcast", "I listen to podcasts on the subway", "我在地铁上听播客", ["地铁", "播客"],
              tip: "在 + place + 上 means on a vehicle or a surface.", cue: "你怎么练习听力？", cueEnglish: "How do you practice listening?",
              nudge: "Say 我在地铁上听…", example: "我在路上听音乐"),
            p("zh-cont-media-ago", "Ten years ago, these programs did not exist yet", "十年前，这些节目还不存在", ["十年前", "不存在"],
              tip: "…前 means ago. 还不 means not yet.", cue: "十年前呢？", cueEnglish: "And ten years ago?",
              nudge: "Say 十年前，…还不存在.", example: "二十年前，这些软件还不存在")
          ],
          [
            b("zh-cont-media-q1", "你昨晚看了什么？", "What did you watch last night?", ["电影"], "我昨晚看了一部很好看的电影",
              context: "Lin asks while stirring her tea.", nudge: "Say you watched a good movie.",
              rephrase: "我昨晚看了一部很好看的电影。", example: "我昨晚看了一部很好看的电影，是一部喜剧"),
            b("zh-cont-media-q2", "你看中文电视剧吗？", "Do you watch Chinese TV series?", ["受欢迎"], "中文电视剧很受欢迎",
              context: "A drama plays on the café television.", nudge: "Say Chinese series are popular.",
              rephrase: "中文电视剧很受欢迎。", example: "看，中文电视剧很受欢迎"),
            b("zh-cont-media-q3", "你怎么练习听力？", "How do you practice listening?", ["播客"], "我在地铁上听播客",
              context: "She spots your earbuds on the table.", nudge: "Say you listen to podcasts on the subway.",
              rephrase: "我在地铁上听播客。", example: "我在地铁上听播客，一天听一集")
          ]),

        t("zh-cont-changed", "How life has changed", "⏳",
          "Lin asks how life was before smartphones",
          "二十年前，还没有互联网。以前，人们常常写信。生活已经变了很多。现在什么都更快了。",
          [
            p("zh-cont-changed-internet", "Twenty years ago, there was no internet yet", "二十年前，还没有互联网", ["二十年前", "互联网"],
              tip: "还没有 means there was not yet.", cue: "以前的生活是什么样的？", cueEnglish: "What was life like before?",
              nudge: "Say 二十年前，还没有…", example: "三十年前，还没有手机"),
            p("zh-cont-changed-letters", "In the past, people often wrote letters", "以前，人们常常写信", ["以前", "写信"],
              tip: "以前 sets the scene in the past. 写信 means to write letters.", cue: "以前你们怎么联系？", cueEnglish: "How did you keep in touch back then?",
              nudge: "Say 以前，人们常常…", example: "以前，人们常常打电话"),
            p("zh-cont-changed-has", "Life has changed a lot", "生活已经变了很多", ["生活", "变了"],
              tip: "变了 means has changed. 了 shows the change has happened.", cue: "这些年有什么变化？", cueEnglish: "What has changed over the years?",
              nudge: "Say 生活已经…了很多.", example: "城市已经变了很多"),
            p("zh-cont-changed-faster", "Now everything is faster", "现在什么都更快了", ["现在", "更快"],
              tip: "什么都 means everything. 了 shows a new situation.", cue: "你更喜欢现在吗？", cueEnglish: "Do you like it better now?",
              nudge: "Say 现在什么都…了.", example: "现在什么都更方便了")
          ],
          [
            b("zh-cont-changed-q1", "以前的生活是什么样的？", "What was life like before?", ["互联网"], "二十年前，还没有互联网",
              context: "Lin shows you a photo of an old street.", nudge: "Say there was no internet twenty years ago.",
              rephrase: "二十年前，还没有互联网。", example: "二十年前，还没有互联网，大家很少上网"),
            b("zh-cont-changed-q2", "以前你们怎么联系？", "How did you keep in touch back then?", ["写信"], "以前，人们常常写信",
              context: "She holds up an old envelope.", nudge: "Say people often wrote letters.",
              rephrase: "以前，人们常常写信。", example: "以前，人们常常写信，要等很久"),
            b("zh-cont-changed-q3", "这些年有什么变化？", "What has changed over the years?", ["变了"], "生活已经变了很多",
              context: "A tall tower stands where a market used to be.", nudge: "Say life has changed a lot.",
              rephrase: "生活已经变了很多。", example: "生活已经变了很多，变得更方便了")
          ]),

        t("zh-cont-travel", "Travel and tourism", "🗺️",
          "Lin asks where you have been and where you would love to go",
          "我去过日本。我很想去西藏旅游。坐高铁又快又方便。海南有很多漂亮的海滩。",
          [
            p("zh-cont-travel-japan", "I have been to Japan", "我去过日本", ["去过", "日本"],
              tip: "去过 + place means have been to.", cue: "你去过其他国家吗？", cueEnglish: "Have you been to other countries?",
              nudge: "Say 我去过…", example: "我去过韩国"),
            p("zh-cont-travel-tibet", "I would really like to travel to Tibet", "我很想去西藏旅游", ["很想", "西藏"],
              tip: "很想 + verb means would really like to.", cue: "你最想去哪里旅游？", cueEnglish: "Where would you most like to travel?",
              nudge: "Say 我很想去…旅游.", example: "我很想去新疆旅游"),
            p("zh-cont-travel-train", "Taking the high-speed train is fast and convenient", "坐高铁又快又方便", ["高铁", "又快又方便"],
              tip: "又…又… joins two good qualities: both… and….", cue: "在中国怎么出行？", cueEnglish: "How do you get around in China?",
              nudge: "Say 坐高铁又…又…", example: "坐地铁又便宜又方便"),
            p("zh-cont-travel-beach", "Hainan has many beautiful beaches", "海南有很多漂亮的海滩", ["海南", "海滩"],
              tip: "有很多 + noun means there are many.", cue: "海南有什么好玩的？", cueEnglish: "What is fun to do in Hainan?",
              nudge: "Say 海南有很多…", example: "云南有很多漂亮的山")
          ],
          [
            b("zh-cont-travel-q1", "你去过其他国家吗？", "Have you been to other countries?", ["日本"], "我去过日本",
              context: "Lin pins a small flag on a wall map.", nudge: "Say you have been to Japan.",
              rephrase: "我去过日本。", example: "去过，我去过日本"),
            b("zh-cont-travel-q2", "你最想去哪里旅游？", "Where would you most like to travel?", ["西藏"], "我很想去西藏旅游",
              context: "She points to the mountains on the map.", nudge: "Say you would really like to go to Tibet.",
              rephrase: "我很想去西藏旅游。", example: "我很想去西藏旅游，看看雪山"),
            b("zh-cont-travel-q3", "在中国怎么出行？", "How do you get around in China?", ["高铁"], "坐高铁又快又方便",
              context: "You stand in a bright station hall full of trains.", nudge: "Say the high-speed train is fast and convenient.",
              rephrase: "坐高铁又快又方便。", example: "我觉得坐高铁又快又方便")
          ]),

        // MARK: Global contexts (glob)

        t("zh-glob-global", "Global communication", "🌐",
          "Lin asks how you stay in touch with the world",
          "新闻几秒钟就能传遍世界。我常常和外国朋友聊天。会说另一种语言很重要。我通过视频通话和家人联系。",
          [
            p("zh-glob-global-news", "News can spread around the world in seconds", "新闻几秒钟就能传遍世界", ["几秒钟", "传遍"],
              tip: "就 stresses how quick it is. 传遍 means spread all over.", cue: "新闻传得有多快？", cueEnglish: "How fast does news travel?",
              nudge: "Say 新闻几秒钟就能…", example: "新闻几分钟就能传遍世界"),
            p("zh-glob-global-friends", "I often chat with friends from other countries", "我常常和外国朋友聊天", ["外国朋友", "聊天"],
              tip: "和 + person + verb means do it with someone.", cue: "你和世界各地的人联系吗？", cueEnglish: "Are you in touch with people around the world?",
              nudge: "Say 我常常和…聊天.", example: "我常常和外国同学聊天"),
            p("zh-glob-global-language", "It is important to be able to speak another language", "会说另一种语言很重要", ["另一种", "语言"],
              tip: "会 + verb means know how to. 另一种 means another kind.", cue: "你为什么学中文？", cueEnglish: "Why do you study Chinese?",
              nudge: "Say 会说另一种语言…", example: "会说外语很有用"),
            p("zh-glob-global-video", "I stay in touch with my family through video calls", "我通过视频通话和家人联系", ["视频通话", "家人"],
              tip: "通过 means by means of.", cue: "你怎么和家人说话？", cueEnglish: "How do you talk with your family?",
              nudge: "Say 我通过…和家人联系.", example: "我通过电话和朋友联系")
          ],
          [
            b("zh-glob-global-q1", "新闻传得有多快？", "How fast does news travel?", ["几秒钟"], "新闻几秒钟就能传遍世界",
              context: "Alerts pop up on every phone in the harbor café.", nudge: "Say news spreads in seconds.",
              rephrase: "新闻几秒钟就能传遍世界。", example: "新闻几秒钟就能传遍世界，真快"),
            b("zh-glob-global-q2", "你和世界各地的人联系吗？", "Are you in touch with people around the world?", ["外国朋友"], "我常常和外国朋友聊天",
              context: "Lin watches ships from many countries dock.", nudge: "Say you often chat with friends abroad.",
              rephrase: "我常常和外国朋友聊天。", example: "联系，我常常和外国朋友聊天"),
            b("zh-glob-global-q3", "你怎么和家人说话？", "How do you talk with your family?", ["视频通话"], "我通过视频通话和家人联系",
              context: "She sees a call notification light up your phone.", nudge: "Say you use video calls.",
              rephrase: "我通过视频通话和家人联系。", example: "我通过视频通话和家人联系，每个周末一次")
          ]),

        t("zh-glob-climate", "Climate and nature", "🌍",
          "Lin asks what should change for the planet",
          "气候变化影响着每一个人。现在干旱比以前多。我们必须保护森林。垃圾分类很有必要。",
          [
            p("zh-glob-climate-affects", "Climate change affects everyone", "气候变化影响着每一个人", ["气候变化", "影响"],
              tip: "着 shows an ongoing effect. 每一个人 means every person.", cue: "哪个问题最紧迫？", cueEnglish: "Which problem is most urgent?",
              nudge: "Say 气候变化影响着…", example: "空气污染影响着每一个人"),
            p("zh-glob-climate-drought", "There are more droughts now than before", "现在干旱比以前多", ["干旱", "以前"],
              tip: "比以前多 means more than before, with 比.", cue: "你发现天气有什么变化吗？", cueEnglish: "Have you noticed any change in the weather?",
              nudge: "Say 现在干旱比以前…", example: "现在洪水比以前多"),
            p("zh-glob-climate-forest", "We must protect the forests", "我们必须保护森林", ["必须", "森林"],
              tip: "必须 means must. It comes before the verb.", cue: "我们应该做什么？", cueEnglish: "What should we do?",
              nudge: "Say 我们必须保护…", example: "我们必须保护海洋"),
            p("zh-glob-climate-recycle", "Sorting waste is very necessary", "垃圾分类很有必要", ["垃圾分类", "必要"],
              tip: "垃圾分类 means sorting trash for recycling. 有必要 means necessary.", cue: "你会做垃圾分类吗？", cueEnglish: "Do you sort your trash?",
              nudge: "Say 垃圾分类很…", example: "节约用水很有必要")
          ],
          [
            b("zh-glob-climate-q1", "哪个问题最紧迫？", "Which problem is most urgent?", ["气候变化"], "气候变化影响着每一个人",
              context: "Lin points at gray clouds over the harbor.", nudge: "Say climate change affects everyone.",
              rephrase: "气候变化影响着每一个人。", example: "我觉得气候变化影响着每一个人"),
            b("zh-glob-climate-q2", "你发现天气有什么变化吗？", "Have you noticed any change in the weather?", ["干旱"], "现在干旱比以前多",
              context: "A dry riverbed shows in a photo on her wall.", nudge: "Say there are more droughts than before.",
              rephrase: "现在干旱比以前多。", example: "有，现在干旱比以前多"),
            b("zh-glob-climate-q3", "我们应该做什么？", "What should we do?", ["森林"], "我们必须保护森林",
              context: "She lifts a small potted sapling.", nudge: "Say we must protect the forests.",
              rephrase: "我们必须保护森林。", example: "我们必须保护森林，也要少用塑料")
          ]),

        t("zh-glob-history", "History and identity", "📜",
          "Lin asks about the history behind a place",
          "这座城市有悠久的历史。清朝结束以后，社会发生了很大的变化。在古代，这里有很多寺庙。我的曾祖父是坐船来的。",
          [
            p("zh-glob-hist-long", "This city has a long history", "这座城市有悠久的历史", ["悠久", "历史"],
              tip: "悠久 means long-standing, and is used for history and culture.", cue: "这座城市的历史长吗？", cueEnglish: "Does this city have a long history?",
              nudge: "Say 这座城市有悠久的…", example: "这个国家有悠久的文化"),
            p("zh-glob-hist-qing", "After the Qing dynasty ended, society changed greatly", "清朝结束以后，社会发生了很大的变化", ["清朝", "变化"],
              tip: "…以后 means after. 发生 means to take place.", cue: "清朝以后发生了什么？", cueEnglish: "What happened after the Qing dynasty?",
              nudge: "Say 清朝结束以后，…", example: "战争结束以后，生活发生了很大的变化"),
            p("zh-glob-hist-temples", "In ancient times, there were many temples here", "在古代，这里有很多寺庙", ["古代", "寺庙"],
              tip: "在古代 means in ancient times. 这里有 means there is here.", cue: "古代的这座城市是什么样的？", cueEnglish: "What was this city like in ancient times?",
              nudge: "Say 在古代，这里有…", example: "在古代，这里有一条大河"),
            p("zh-glob-hist-great", "My great-grandfather came here by boat", "我的曾祖父是坐船来的", ["曾祖父", "坐船"],
              tip: "是…的 stresses how he came. 曾祖父 is a father's father's father.", cue: "你的家人是从哪里来的？", cueEnglish: "Where did your family come from?",
              nudge: "Say 我的曾祖父是…来的.", example: "我的外婆是坐火车来的")
          ],
          [
            b("zh-glob-hist-q1", "这座城市的历史长吗？", "Does this city have a long history?", ["悠久"], "这座城市有悠久的历史",
              context: "Lin stands before a weathered stone gate.", nudge: "Say it has a long history.",
              rephrase: "这座城市有悠久的历史。", example: "长，这座城市有悠久的历史"),
            b("zh-glob-hist-q2", "古代的这座城市是什么样的？", "What was this city like in ancient times?", ["寺庙"], "在古代，这里有很多寺庙",
              context: "She traces an old map with a finger.", nudge: "Say there were many temples here.",
              rephrase: "在古代，这里有很多寺庙。", example: "在古代，这里有很多寺庙，也有集市"),
            b("zh-glob-hist-q3", "你的家人是从哪里来的？", "Where did your family come from?", ["曾祖父"], "我的曾祖父是坐船来的",
              context: "Harbor boats rock beside the old pier.", nudge: "Say your great-grandfather came by boat.",
              rephrase: "我的曾祖父是坐船来的。", example: "我的曾祖父是坐船来的，那是很久以前的事")
          ]),

        t("zh-glob-policy", "Policy and planning", "🏙️",
          "Lin asks what the city should do, and what you would do as mayor",
          "政府应该投资公共交通。如果我是市长，我就多建公园。骑自行车的人多了，交通就会更好。根据这篇文章，这座城市正在发展。",
          [
            p("zh-glob-policy-invest", "The government should invest in public transport", "政府应该投资公共交通", ["政府", "投资"],
              tip: "应该 + verb gives a recommendation. 公共交通 means public transport.", cue: "城市应该做什么？", cueEnglish: "What should the city do?",
              nudge: "Say 政府应该投资…", example: "政府应该投资学校"),
            p("zh-glob-policy-mayor", "If I were mayor, I would build more parks", "如果我是市长，我就多建公园", ["市长", "公园"],
              tip: "如果…就… works for imagined situations too. 多 + verb means do more.", cue: "如果你是市长呢？", cueEnglish: "And if you were mayor?",
              nudge: "Say 如果我是市长，我就…", example: "如果我是市长，我就多建图书馆"),
            p("zh-glob-policy-bikes", "If more people ride bicycles, traffic will get better", "骑自行车的人多了，交通就会更好", ["自行车", "交通"],
              tip: "Without 如果, the first clause can still be a condition: …多了，…就会….", cue: "怎么改善交通？", cueEnglish: "How can we improve traffic?",
              nudge: "Say 骑自行车的人多了，…就会…", example: "坐地铁的人多了，路上就会更畅通"),
            p("zh-glob-policy-article", "According to this article, the city is developing", "根据这篇文章，这座城市正在发展", ["根据", "文章"],
              tip: "根据 means according to. 篇 is the measure word for articles.", cue: "新闻是怎么说的？", cueEnglish: "What does the news say?",
              nudge: "Say 根据这篇文章，…", example: "根据这篇报道，价格正在上涨")
          ],
          [
            b("zh-glob-policy-q1", "城市应该做什么？", "What should the city do?", ["投资"], "政府应该投资公共交通",
              context: "Lin points to a crowded bus stop.", nudge: "Say the government should invest in public transport.",
              rephrase: "政府应该投资公共交通。", example: "我觉得政府应该投资公共交通"),
            b("zh-glob-policy-q2", "如果你是市长呢？", "And if you were mayor?", ["公园"], "如果我是市长，我就多建公园",
              context: "She hands you a toy mayor's sash and laughs.", nudge: "Say if you were mayor, you would build more parks.",
              rephrase: "如果我是市长，我就多建公园。", example: "如果我是市长，我就多建公园，也多种树"),
            b("zh-glob-policy-q3", "新闻是怎么说的？", "What does the news say?", ["文章"], "根据这篇文章，这座城市正在发展",
              context: "Lin taps an article on her tablet.", nudge: "Say according to the article, the city is developing.",
              rephrase: "根据这篇文章，这座城市正在发展。", example: "根据这篇文章，这座城市正在发展，人口也在增加")
          ]),

        t("zh-glob-argue", "Making your argument", "🧠",
          "Lin asks you to take a side and defend it",
          "首先，这样更便宜。一方面很快，另一方面很贵。比如，公共汽车每隔几分钟就来一趟。总之，我觉得值得。",
          [
            p("zh-glob-argue-first", "First of all, it is cheaper", "首先，这样更便宜", ["首先", "便宜"],
              tip: "首先 opens a list of reasons. 更 + adjective means even more.", cue: "你为什么这么认为？", cueEnglish: "Why do you think so?",
              nudge: "Say 首先，…", example: "首先，这样更快"),
            p("zh-glob-argue-sides", "On the one hand it is fast, on the other hand it is expensive", "一方面很快，另一方面很贵", ["一方面", "另一方面"],
              tip: "一方面…，另一方面… weighs two sides of a question.", cue: "有优点也有缺点吗？", cueEnglish: "Does it have both advantages and disadvantages?",
              nudge: "Say 一方面…，另一方面…", example: "一方面很方便，另一方面很吵"),
            p("zh-glob-argue-example", "For example, a bus comes every few minutes", "比如，公共汽车每隔几分钟就来一趟", ["比如", "公共汽车"],
              tip: "比如 introduces an example. 每隔 means at every interval.", cue: "你能举个例子吗？", cueEnglish: "Can you give an example?",
              nudge: "Say 比如，…", example: "比如，地铁每隔几分钟就有一班"),
            p("zh-glob-argue-conclude", "In short, I think it is worth it", "总之，我觉得值得", ["总之", "值得"],
              tip: "总之 opens a conclusion. 值得 means worth it.", cue: "那么，你怎么想？", cueEnglish: "So, what do you think?",
              nudge: "Say 总之，我觉得…", example: "总之，我觉得不值得")
          ],
          [
            b("zh-glob-argue-q1", "你为什么这么认为？", "Why do you think so?", ["首先"], "首先，这样更便宜",
              context: "Lin asks you to defend your view at the harbor.", nudge: "Start your reasons with 首先.",
              rephrase: "首先，这样更便宜。", example: "首先，这样更便宜，也更方便"),
            b("zh-glob-argue-q2", "有优点也有缺点吗？", "Does it have both advantages and disadvantages?", ["另一方面"], "一方面很快，另一方面很贵",
              context: "She draws two columns on a notepad.", nudge: "Weigh both sides with 一方面…另一方面….",
              rephrase: "一方面很快，另一方面很贵。", example: "有，一方面很快，另一方面很贵"),
            b("zh-glob-argue-q3", "那么，你怎么想？", "So, what do you think?", ["总之"], "总之，我觉得值得",
              context: "Lin waits for your final word.", nudge: "Close with 总之.",
              rephrase: "总之，我觉得值得。", example: "总之，我觉得值得试一试")
          ]),

        // MARK: Skills for the presentation, follow-up questions, and cultural comparison (skill)

        t("zh-skill-cultural", "Products, practices, perspectives", "🔍",
          "Lin asks how a custom in one place compares to yours",
          "在中国，大家喜欢分享饭菜。在我的家里，这是一种传统。这反映了家庭有多重要。在有些地方，人们吃饭吃得更快。",
          [
            p("zh-skill-cult-share", "In China, people like to share dishes", "在中国，大家喜欢分享饭菜", ["中国", "分享"],
              tip: "分享 means to share. 饭菜 means the dishes of a meal.", cue: "在中国，吃饭是什么样的？", cueEnglish: "What are meals like in China?",
              nudge: "Say 在…，大家喜欢分享…", example: "在我家，大家喜欢一起做饭"),
            p("zh-skill-cult-tradition", "In my family, this is a tradition", "在我的家里，这是一种传统", ["家里", "传统"],
              tip: "一种 + noun means a kind of. 传统 means tradition.", cue: "这是一种习惯吗？", cueEnglish: "Is it a habit?",
              nudge: "Say 在我的家里，这是…", example: "在我的家里，这是一种习惯"),
            p("zh-skill-cult-reflect", "This reflects how important family is", "这反映了家庭有多重要", ["反映", "家庭"],
              tip: "有多 + adjective means how + adjective.", cue: "这说明了什么？", cueEnglish: "What does this show?",
              nudge: "Say 这反映了…有多重要.", example: "这反映了朋友有多重要"),
            p("zh-skill-cult-faster", "In some places, people eat faster", "在有些地方，人们吃饭吃得更快", ["有些地方", "更快"],
              tip: "吃饭吃得更快: repeat the verb, then 得 + how.", cue: "别的地方呢？", cueEnglish: "And other places?",
              nudge: "Say 在有些地方，人们…", example: "在有些地方，人们吃饭吃得更慢")
          ],
          [
            b("zh-skill-cult-q1", "在中国，吃饭是什么样的？", "What are meals like in China?", ["分享"], "在中国，大家喜欢分享饭菜",
              context: "Lin sets a few shared dishes between you.", nudge: "Say people like to share the dishes.",
              rephrase: "在中国，大家喜欢分享饭菜。", example: "在中国，大家喜欢分享饭菜，吃得很热闹"),
            b("zh-skill-cult-q2", "这说明了什么？", "What does this show?", ["反映"], "这反映了家庭有多重要",
              context: "She nods thoughtfully at your point.", nudge: "Say it reflects how important family is.",
              rephrase: "这反映了家庭有多重要。", example: "我觉得这反映了家庭有多重要"),
            b("zh-skill-cult-q3", "别的地方呢？", "And other places?", ["有些地方"], "在有些地方，人们吃饭吃得更快",
              context: "Lin asks you to compare with elsewhere.", nudge: "Say in some places people eat faster.",
              rephrase: "在有些地方，人们吃饭吃得更快。", example: "在有些地方，人们吃饭吃得更快，也更安静")
          ]),

        t("zh-skill-qa", "Answering follow-up questions", "🎙️",
          "Lin asks follow-up questions about your research",
          "我是在一篇文章里找到这个数据的。这个数字这么高，让我很吃惊。我的资料来源是一次采访。我认为文化会随着时间改变。",
          [
            p("zh-skill-qa-source", "I found this data in an article", "我是在一篇文章里找到这个数据的", ["文章", "数据"],
              tip: "是…的 stresses where you found it.", cue: "你是在哪里找到这些信息的？", cueEnglish: "Where did you find this information?",
              nudge: "Say 我是在…里找到…的.", example: "我是在一本书里找到这个故事的"),
            p("zh-skill-qa-surprise", "The number is so high that it surprised me", "这个数字这么高，让我很吃惊", ["数字", "吃惊"],
              tip: "让我很吃惊 means it made me very surprised.", cue: "什么让你吃惊？", cueEnglish: "What surprised you?",
              nudge: "Say 这个数字…，让我很吃惊.", example: "这个结果这么好，让我很吃惊"),
            p("zh-skill-qa-interview", "My source is an interview", "我的资料来源是一次采访", ["资料来源", "采访"],
              tip: "次 is the measure word for events. 采访 means interview.", cue: "你的资料来源是什么？", cueEnglish: "What is your source?",
              nudge: "Say 我的资料来源是…", example: "我的资料来源是一份调查"),
            p("zh-skill-qa-culture", "I think culture changes over time", "我认为文化会随着时间改变", ["文化", "随着"],
              tip: "随着 + noun means along with. 认为 means to think or hold the view.", cue: "文化呢？", cueEnglish: "And culture?",
              nudge: "Say 我认为文化会随着…", example: "我认为语言会随着时间改变")
          ],
          [
            b("zh-skill-qa-q1", "你是在哪里找到这些信息的？", "Where did you find this information?", ["数据"], "我是在一篇文章里找到这个数据的",
              context: "Lin leans in to ask about your project.", nudge: "Say you found the data in an article.",
              rephrase: "我是在一篇文章里找到这个数据的。", example: "我是在一篇文章里找到这个数据的，很新"),
            b("zh-skill-qa-q2", "什么让你吃惊？", "What surprised you?", ["数字"], "这个数字这么高，让我很吃惊",
              context: "She points at a chart in your notes.", nudge: "Say the number was so high it surprised you.",
              rephrase: "这个数字这么高，让我很吃惊。", example: "这个数字这么高，让我很吃惊，我没想到"),
            b("zh-skill-qa-q3", "你的资料来源是什么？", "What is your source?", ["采访"], "我的资料来源是一次采访",
              context: "A panel of listeners waits for your answer.", nudge: "Say your source is an interview.",
              rephrase: "我的资料来源是一次采访。", example: "我的资料来源是一次采访，对象是一位老师")
          ]),

        t("zh-skill-talk", "A one-minute talk", "🎤",
          "Lin asks you to present on a topic you researched",
          "今天我想和大家谈谈一个重要的话题。在我看来，饮食能把家人联系在一起。最后，我想给大家一个建议。非常感谢大家的聆听。",
          [
            p("zh-skill-talk-open", "Today I would like to talk with everyone about an important topic", "今天我想和大家谈谈一个重要的话题", ["谈谈", "话题"],
              tip: "和大家谈谈 opens a talk. Repeating the verb (谈谈) makes it softer.", cue: "请开始你的演讲。", cueEnglish: "Please begin your talk.",
              nudge: "Say 今天我想和大家谈谈…", example: "今天我想和大家谈谈一个有趣的话题"),
            p("zh-skill-talk-opinion", "In my view, food can bring families together", "在我看来，饮食能把家人联系在一起", ["在我看来", "饮食"],
              tip: "在我看来 means in my view. 把 + object + 联系在一起 means brings together.", cue: "你怎么看？", cueEnglish: "What is your view?",
              nudge: "Say 在我看来，…", example: "在我看来，音乐能让人们更亲近"),
            p("zh-skill-talk-advice", "Finally, I would like to give everyone some advice", "最后，我想给大家一个建议", ["最后", "建议"],
              tip: "最后 signals the end. 给大家一个建议 means give everyone a suggestion.", cue: "结束之前，你有什么要对大家说的？", cueEnglish: "Before you finish, what do you want to say to everyone?",
              nudge: "Say 最后，我想给大家…", example: "最后，我想给大家一个提醒"),
            p("zh-skill-talk-thanks", "Thank you very much for listening, everyone", "非常感谢大家的聆听", ["感谢", "聆听"],
              tip: "聆听 is a formal word for listening. It suits a closing line.", cue: "你讲得真好。", cueEnglish: "You spoke very well.",
              nudge: "Say 非常感谢大家的…", example: "非常感谢大家的支持")
          ],
          [
            b("zh-skill-talk-q1", "请开始你的演讲。", "Please begin your talk.", ["话题"], "今天我想和大家谈谈一个重要的话题",
              context: "Lin steps aside and the room goes quiet.", nudge: "Open by saying you want to talk about an important topic.",
              rephrase: "今天我想和大家谈谈一个重要的话题。", example: "今天我想和大家谈谈一个重要的话题，就是饮食"),
            b("zh-skill-talk-q2", "你怎么看？", "What is your view?", ["在我看来"], "在我看来，饮食能把家人联系在一起",
              context: "She nods for you to give your opinion.", nudge: "Start with 在我看来.",
              rephrase: "在我看来，饮食能把家人联系在一起。", example: "在我看来，饮食能把家人联系在一起，很重要"),
            b("zh-skill-talk-q3", "结束之前，你有什么要对大家说的？", "Before you finish, what do you want to say to everyone?", ["建议"], "最后，我想给大家一个建议",
              context: "The audience waits for your closing words.", nudge: "Say you would like to give everyone a suggestion.",
              rephrase: "最后，我想给大家一个建议。", example: "最后，我想给大家一个建议，多和家人吃饭")
          ])
    ]

    /// Grammar lessons that sit in the later culture stage. The rest of the grammar lessons are community stage.
    static let lateGrammar: Set<String> = [
        "zh-gram-compare", "zh-gram-cond", "zh-gram-perfect",
        "zh-gram-relative", "zh-gram-subj", "zh-gram-passive"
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
