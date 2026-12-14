import Foundation

/// Advanced lessons for Korean, the same 39 lessons the Spanish AP path has, written in Korean.
/// Each lesson is one area: fam, gram, lang, art, sci, cont, glob or skill. The area decides its unit and stage.
enum KoreanAdvanced {
    static let topics: [PathTopic] = [
        // MARK: Families and communities (fam)

        t("ko-fam-city", "Town or city", "🏘️",
          "Jiyeon asks where you live and what you prefer",
          "저는 큰 도시에 살아요. 저는 조용한 시골이 더 좋아요. 도시는 교통이 정말 복잡해요. 시골에서는 이웃끼리 서로 잘 알아요.",
          [
            p("ko-fam-city-live", "I live in a big city", "저는 큰 도시에 살아요", ["도시", "살아요"],
              tip: "살다 is to live. 에 marks the place where you live.", cue: "어디에 살아요?", cueEnglish: "Where do you live?",
              nudge: "Say 큰 도시에 살아요.", example: "저는 작은 도시에 살아요"),
            p("ko-fam-city-prefer", "I prefer the quiet countryside", "저는 조용한 시골이 더 좋아요", ["조용한", "시골"],
              tip: "더 좋아요 means I like it more. 조용한 is the adjective quiet before a noun.", cue: "도시와 시골 중에 어디가 더 좋아요?", cueEnglish: "Which do you like more, the city or the countryside?",
              nudge: "Use 더 좋아요 to say which you prefer.", example: "저는 큰 도시가 더 좋아요"),
            p("ko-fam-city-traffic", "The city's traffic is really complicated", "도시는 교통이 정말 복잡해요", ["교통", "복잡해요"],
              tip: "은/는 sets the topic (도시는), and 이/가 marks what is being described (교통이).", cue: "도시에서 살면 뭐가 힘들어요?", cueEnglish: "What is hard about living in a city?",
              nudge: "Say 교통이 복잡해요.", example: "도시는 집값이 정말 비싸요"),
            p("ko-fam-city-know", "In the countryside, neighbors all know each other well", "시골에서는 이웃끼리 서로 잘 알아요", ["이웃끼리", "알아요"],
              tip: "끼리 means among themselves. 이웃끼리 is among neighbors.", cue: "시골은 어때요?", cueEnglish: "What is the countryside like?",
              nudge: "Say 이웃끼리 서로 잘 알아요.", example: "친구끼리 서로 잘 알아요")
          ],
          [
            b("ko-fam-city-q1", "어디에 살아요?", "Where do you live?", ["도시"], "저는 큰 도시에 살아요",
              context: "Jiyeon pours tea and asks about your neighborhood.", nudge: "Say you live in a big city.", rephrase: "큰 도시에 살아요.", example: "저는 서울 근처 도시에 살아요"),
            b("ko-fam-city-q2", "도시와 시골 중에 어디가 더 좋아요?", "Which do you like more, the city or the countryside?", ["조용한"], "저는 조용한 시골이 더 좋아요",
              context: "She looks out at the busy street.", nudge: "Say which one you like more.", rephrase: "조용한 시골이 더 좋아요.", example: "저는 활기찬 도시가 더 좋아요"),
            b("ko-fam-city-q3", "도시와 시골은 뭐가 달라요?", "How are the city and the countryside different?", ["교통", "이웃끼리"],
              "도시는 교통이 정말 복잡해요, or 시골에서는 이웃끼리 서로 잘 알아요",
              context: "Jiyeon wonders how life changes from place to place.", nudge: "Name one difference.", rephrase: "도시는 교통이 복잡해요.", example: "도시는 사람이 정말 많아요")
          ]),

        t("ko-fam-childhood", "Childhood memories", "🧒",
          "Jiyeon asks what your childhood was like",
          "어렸을 때 시골에서 자랐어요. 방학 때마다 할머니 댁에 갔어요. 친구들과 매일 밖에서 뛰어놀았어요. 그때가 정말 그리워요.",
          [
            p("ko-fam-child-grew", "I grew up in the countryside", "어렸을 때 시골에서 자랐어요", ["어렸을", "자랐어요"],
              tip: "어렸을 때 means when I was little. 자라다 means to grow up.", cue: "어디에서 자랐어요?", cueEnglish: "Where did you grow up?",
              nudge: "Start with 어렸을 때.", example: "어렸을 때 바닷가에서 자랐어요"),
            p("ko-fam-child-grandma", "Every vacation I went to my grandmother's house", "방학 때마다 할머니 댁에 갔어요", ["방학", "할머니"],
              tip: "댁 is the honorific word for house. Use it for elders, as in 할머니 댁.", cue: "방학 때는 보통 뭐 했어요?", cueEnglish: "What did you usually do during vacation?",
              nudge: "Say 할머니 댁에 갔어요.", example: "방학 때마다 외할머니 댁에 갔어요"),
            p("ko-fam-child-play", "I played outside with my friends every day", "친구들과 매일 밖에서 뛰어놀았어요", ["친구들과", "뛰어놀았어요"],
              tip: "과/와 means with. 뛰어놀다 means to run around and play.", cue: "어릴 때 친구들과 뭐 하고 놀았어요?", cueEnglish: "What did you play with your friends as a kid?",
              nudge: "Use 친구들과 and 뛰어놀았어요.", example: "동생과 매일 공원에서 뛰어놀았어요"),
            p("ko-fam-child-miss", "I really miss those days", "그때가 정말 그리워요", ["그때가", "그리워요"],
              tip: "그리워요 comes from 그립다. It is a warm, longing kind of miss.", cue: "지금도 그 시절 생각을 해요?", cueEnglish: "Do you still think about that time?",
              nudge: "Say 그때가 그리워요.", example: "그 시절이 정말 그리워요")
          ],
          [
            b("ko-fam-childhood-q1", "어디에서 자랐어요?", "Where did you grow up?", ["시골에서"], "어렸을 때 시골에서 자랐어요",
              context: "Jiyeon looks at an old photo on the wall.", nudge: "Say where you grew up.", rephrase: "시골에서 자랐어요.", example: "어렸을 때 부산에서 자랐어요"),
            b("ko-fam-childhood-q2", "방학 때는 보통 뭐 했어요?", "What did you usually do during vacation?", ["할머니"], "방학 때마다 할머니 댁에 갔어요",
              context: "She smiles and leans closer to listen.", nudge: "Say you visited your grandmother.", rephrase: "할머니 댁에 갔어요.", example: "방학 때마다 할아버지 댁에 갔어요"),
            b("ko-fam-childhood-q3", "지금도 그 시절 생각을 해요?", "Do you still think about that time?", ["그리워요"], "그때가 정말 그리워요",
              context: "The tea has gone quiet between you.", nudge: "Say you miss those days.", rephrase: "네, 그때가 그리워요.", example: "네, 가끔 그때가 그리워요")
          ]),

        t("ko-fam-community", "Neighbors and community", "🤝",
          "Jiyeon asks how you take part in your neighborhood",
          "이웃들과 사이가 아주 좋아요. 주말마다 동네 청소에 참여해요. 이 동네에서는 서로 도와주는 문화가 있어요. 새로 이사하면 이웃에게 떡을 돌려요.",
          [
            p("ko-fam-comm-neighbors", "I get along very well with my neighbors", "이웃들과 사이가 아주 좋아요", ["이웃들과", "사이가"],
              tip: "사이가 좋다 means to be on good terms.", cue: "이웃들과 잘 지내요?", cueEnglish: "Do you get along with your neighbors?",
              nudge: "Say 사이가 좋아요.", example: "옆집 가족과 사이가 아주 좋아요"),
            p("ko-fam-comm-clean", "I join the neighborhood cleanup every weekend", "주말마다 동네 청소에 참여해요", ["주말마다", "참여해요"],
              tip: "마다 means every. 에 참여하다 means to take part in.", cue: "주말에 동네 활동에 참여해요?", cueEnglish: "Do you take part in neighborhood activities on weekends?",
              nudge: "Use 청소에 참여해요.", example: "한 달에 한 번 동네 행사에 참여해요"),
            p("ko-fam-comm-help", "In this neighborhood, people help each other", "이 동네에서는 서로 도와주는 문화가 있어요", ["서로", "도와주는"],
              tip: "도와주는 is a verb that describes the noun 문화.", cue: "이 동네는 어떤 점이 좋아요?", cueEnglish: "What is good about this neighborhood?",
              nudge: "Say 서로 도와주는 문화가 있어요.", example: "이 동네에는 서로 인사하는 문화가 있어요"),
            p("ko-fam-comm-rice", "When someone moves in, they give rice cakes to the neighbors", "새로 이사하면 이웃에게 떡을 돌려요", ["이사하면", "떡을"],
              tip: "Giving 떡 (rice cake) to neighbors is a traditional way to say hello after moving.", cue: "한국에서는 이사를 가면 어떻게 해요?", cueEnglish: "In Korea, what do people do after moving?",
              nudge: "Say 이웃에게 떡을 돌려요.", example: "새로 이사하면 인사를 하러 가요")
          ],
          [
            b("ko-fam-community-q1", "이웃들과 잘 지내요?", "Do you get along with your neighbors?", ["사이가"], "이웃들과 사이가 아주 좋아요",
              context: "Jiyeon waves to a neighbor passing the window.", nudge: "Say you are on very good terms.", rephrase: "사이가 아주 좋아요.", example: "네, 모두와 사이가 좋아요"),
            b("ko-fam-community-q2", "주말에 동네 활동에 참여해요?", "Do you take part in neighborhood activities on weekends?", ["청소에"], "주말마다 동네 청소에 참여해요",
              context: "A poster for a neighborhood event hangs by the door.", nudge: "Say you join the cleanup.", rephrase: "청소에 참여해요.", example: "네, 주말마다 청소에 참여해요"),
            b("ko-fam-community-q3", "한국에서는 이사를 가면 어떻게 해요?", "In Korea, what do people do after moving?", ["떡을"], "새로 이사하면 이웃에게 떡을 돌려요",
              context: "She mentions a box of rice cakes on the counter.", nudge: "Mention 떡.", rephrase: "이웃에게 떡을 돌려요.", example: "이사하면 이웃에게 떡을 드려요")
          ]),

        t("ko-fam-social", "Friends and social life", "👯",
          "Jiyeon asks about your friends and how you keep in touch",
          "친구가 많지는 않지만 아주 친해요. 한 달에 한 번 친구들과 모여요. 멀리 사는 친구와는 영상 통화를 해요. 친한 친구끼리는 반말을 써요.",
          [
            p("ko-fam-social-few", "I don't have many friends, but we are very close", "친구가 많지는 않지만 아주 친해요", ["많지는", "친해요"],
              tip: "-지만 means but. 많지는 adds a gentle contrast: not many, but.", cue: "친구가 많아요?", cueEnglish: "Do you have many friends?",
              nudge: "Use 많지는 않지만.", example: "친구가 많지는 않지만 정말 편해요"),
            p("ko-fam-social-monthly", "I get together with friends once a month", "한 달에 한 번 친구들과 모여요", ["달에", "모여요"],
              tip: "한 달에 한 번 means once a month. 모이다 means to gather.", cue: "친구들은 얼마나 자주 만나요?", cueEnglish: "How often do you meet your friends?",
              nudge: "Say 한 달에 한 번.", example: "일주일에 한 번 친구들과 모여요"),
            p("ko-fam-social-video", "I video call friends who live far away", "멀리 사는 친구와는 영상 통화를 해요", ["멀리", "영상"],
              tip: "와/과는 adds the topic: as for a friend far away. 영상 통화 is a video call.", cue: "멀리 있는 친구와는 어떻게 연락해요?", cueEnglish: "How do you keep in touch with friends far away?",
              nudge: "Say 영상 통화를 해요.", example: "해외에 사는 친구와는 메시지를 자주 보내요"),
            p("ko-fam-social-banmal", "Close friends use casual speech with each other", "친한 친구끼리는 반말을 써요", ["친구끼리는", "반말을"],
              tip: "반말 is casual speech. Use it only with close friends. Use 해요체 with strangers and most adults.", cue: "한국에서는 친구끼리 어떻게 말해요?", cueEnglish: "How do friends speak to each other in Korea?",
              nudge: "Say 반말을 써요.", example: "처음 만난 사람에게는 존댓말을 써요")
          ],
          [
            b("ko-fam-social-q1", "친구가 많아요?", "Do you have many friends?", ["많지는"], "친구가 많지는 않지만 아주 친해요",
              context: "Jiyeon's phone buzzes with a message from a friend.", nudge: "Say not many, but close.", rephrase: "많지는 않지만 친해요.", example: "친구가 많지는 않지만 모두 소중해요"),
            b("ko-fam-social-q2", "친구들은 얼마나 자주 만나요?", "How often do you meet your friends?", ["달에"], "한 달에 한 번 친구들과 모여요",
              context: "She asks about your weekend plans.", nudge: "Say once a month.", rephrase: "한 달에 한 번 모여요.", example: "한 달에 두 번 친구들과 모여요"),
            b("ko-fam-social-q3", "멀리 있는 친구와는 어떻게 연락해요?", "How do you keep in touch with friends far away?", ["영상"], "멀리 사는 친구와는 영상 통화를 해요",
              context: "She shows you a photo from a friend overseas.", nudge: "Say video call.", rephrase: "영상 통화를 해요.", example: "멀리 사는 친구와는 영상 통화를 자주 해요")
          ]),

        // MARK: Grammar (gram)

        t("ko-gram-identity", "Who and what: 이에요/예요", "🪪",
          "Jiyeon asks who you are, what your friend does, and what this place is",
          "저는 대학생이에요. 제 친구는 의사예요. 이 사람이 제 동생이에요. 여기는 병원이 아니라 학교예요.",
          [
            p("ko-gram-id-student", "I'm a university student", "저는 대학생이에요", ["대학생이에요"],
              tip: "After a consonant use 이에요 (대학생이에요). After a vowel use 예요 (의사예요). 은/는 marks the topic.", cue: "직업이 뭐예요?", cueEnglish: "What do you do?",
              nudge: "Use 이에요 after 대학생.", example: "저는 회사원이에요"),
            p("ko-gram-id-doctor", "My friend is a doctor", "제 친구는 의사예요", ["친구는", "의사예요"],
              tip: "의사 ends in a vowel, so use 예요. 친구는 means as for my friend.", cue: "친구는 무슨 일을 해요?", cueEnglish: "What does your friend do?",
              nudge: "Use 예요 after 의사.", example: "제 동생은 학생이에요"),
            p("ko-gram-id-sibling", "This person is my younger sibling", "이 사람이 제 동생이에요", ["사람이", "동생이에요"],
              tip: "이/가 marks the answer to who. Use 은/는 for the topic you already talked about.", cue: "누가 동생이에요?", cueEnglish: "Which one is your younger sibling?",
              nudge: "Say 이 사람이 제 동생이에요.", example: "저 사람이 제 친구예요"),
            p("ko-gram-id-school", "This is not a hospital but a school", "여기는 병원이 아니라 학교예요", ["병원이", "학교예요"],
              tip: "이/가 아니라 means it is not X but Y. 아니에요 alone means it isn't.", cue: "여기가 병원이에요?", cueEnglish: "Is this a hospital?",
              nudge: "Say 병원이 아니라 학교예요.", example: "이건 소금이 아니라 설탕이에요")
          ],
          [
            b("ko-gram-identity-q1", "학생이에요, 직장인이에요?", "Are you a student or an office worker?", ["대학생이에요"], "저는 대학생이에요",
              context: "Jiyeon introduces you to a friend at the café.", nudge: "Say you are a university student.", rephrase: "대학생이에요.", example: "저는 대학원생이에요"),
            b("ko-gram-identity-q2", "친구는 무슨 일을 해요?", "What does your friend do?", ["의사예요"], "제 친구는 의사예요",
              context: "She asks about the friend who came with you.", nudge: "Say your friend is a doctor.", rephrase: "친구는 의사예요.", example: "제 친구는 선생님이에요"),
            b("ko-gram-identity-q3", "누가 동생이에요?", "Which one is your younger sibling?", ["동생이에요"], "이 사람이 제 동생이에요",
              context: "She points at a photo of a group.", nudge: "Point out your sibling with 이 사람이.", rephrase: "이 사람이 제 동생이에요.", example: "저 사람이 제 동생이에요")
          ]),

        t("ko-gram-past", "Past tense and -고 있어요", "⏪",
          "Jiyeon asks what you did, and what you are doing now",
          "어제 친구를 만났어요. 어렸을 때 시골에 살았어요. 지금 한국어를 공부하고 있어요. 어제는 친구 생일이었어요.",
          [
            p("ko-gram-past-met", "Yesterday I met a friend", "어제 친구를 만났어요", ["어제", "만났어요"],
              tip: "After ㅏ or ㅗ use 았어요 (만났어요). After other vowels use 었어요. After 하 use 했어요.", cue: "어제 뭐 했어요?", cueEnglish: "What did you do yesterday?",
              nudge: "Use the past 만났어요.", example: "어제 영화를 봤어요"),
            p("ko-gram-past-lived", "When I was little I lived in the countryside", "어렸을 때 시골에 살았어요", ["어렸을", "살았어요"],
              tip: "살다 becomes 살았어요 in the past.", cue: "어렸을 때 어디에 살았어요?", cueEnglish: "Where did you live when you were little?",
              nudge: "Use 살았어요.", example: "어렸을 때 외국에서 살았어요"),
            p("ko-gram-past-doing", "I'm studying Korean right now", "지금 한국어를 공부하고 있어요", ["한국어를", "공부하고"],
              tip: "-고 있어요 means in the middle of doing something. The -았/었 past says it is finished.", cue: "지금 뭐 하고 있어요?", cueEnglish: "What are you doing now?",
              nudge: "Use 공부하고 있어요.", example: "지금 음악을 듣고 있어요"),
            p("ko-gram-past-eating", "When the call came, I was eating", "전화가 왔을 때 저는 밥을 먹고 있었어요", ["전화가", "먹고"],
              tip: "-고 있었어요 means was doing. Noun + 이었어요/였어요 is was: 생일이었어요.", cue: "전화했을 때 뭐 하고 있었어요?", cueEnglish: "What were you doing when I called?",
              nudge: "Use 먹고 있었어요.", example: "전화가 왔을 때 저는 자고 있었어요")
          ],
          [
            b("ko-gram-past-q1", "어제 뭐 했어요?", "What did you do yesterday?", ["만났어요"], "어제 친구를 만났어요",
              context: "Jiyeon asks over a quiet breakfast.", nudge: "Say you met a friend.", rephrase: "친구를 만났어요.", example: "어제 친구를 만나서 영화를 봤어요"),
            b("ko-gram-past-q2", "어렸을 때 어디에 살았어요?", "Where did you live when you were little?", ["시골"], "어렸을 때 시골에 살았어요",
              context: "She asks about where you are from.", nudge: "Say you lived in the countryside.", rephrase: "시골에 살았어요.", example: "어렸을 때 큰 도시에 살았어요"),
            b("ko-gram-past-q3", "지금 뭐 하고 있어요?", "What are you doing now?", ["공부하고"], "지금 한국어를 공부하고 있어요",
              context: "She notices the notebook on your lap.", nudge: "Say you are studying Korean.", rephrase: "한국어를 공부하고 있어요.", example: "지금 책을 읽고 있어요")
          ]),

        t("ko-gram-pron", "Particles: 를/을, 에게/한테, 에/에서", "📍",
          "Jiyeon asks about your daily habits, gifts, calls, and places",
          "저는 매일 커피를 마셔요. 친구에게 선물을 줬어요. 어제 동생한테 전화했어요. 저는 학교에 가서 도서관에서 공부해요.",
          [
            p("ko-gram-pron-coffee", "I drink coffee every day", "저는 매일 커피를 마셔요", ["커피를", "마셔요"],
              tip: "를 follows a vowel (커피를). 을 follows a consonant (빵을). Both mark the object.", cue: "매일 아침에 뭘 마셔요?", cueEnglish: "What do you drink every morning?",
              nudge: "Say 커피를 마셔요.", example: "저는 매일 우유를 마셔요"),
            p("ko-gram-pron-gift", "I gave a present to a friend", "친구에게 선물을 줬어요", ["친구에게", "선물을"],
              tip: "에게 marks a person who receives. It is a little more formal than 한테. For elders use 께.", cue: "생일에 친구에게 뭘 줬어요?", cueEnglish: "What did you give your friend for their birthday?",
              nudge: "Say 친구에게 선물을 줬어요.", example: "동생에게 책을 줬어요"),
            p("ko-gram-pron-call", "Yesterday I called my younger sibling", "어제 동생한테 전화했어요", ["동생한테", "전화했어요"],
              tip: "한테 is the spoken form of 에게. Use it with friends and family in everyday speech.", cue: "어제 누구한테 전화했어요?", cueEnglish: "Who did you call yesterday?",
              nudge: "Use 동생한테.", example: "어제 친구한테 전화했어요"),
            p("ko-gram-pron-place", "I go to school and study at the library", "저는 학교에 가서 도서관에서 공부해요", ["학교에", "도서관에서"],
              tip: "에 marks a destination (학교에 가요). 에서 marks where an action happens (도서관에서 공부해요).", cue: "오늘 어디에 가서 뭐 해요?", cueEnglish: "Where do you go today and what do you do?",
              nudge: "Use 에 for where you go and 에서 for where you study.", example: "저는 공원에 가서 공원에서 운동해요")
          ],
          [
            b("ko-gram-pron-q1", "매일 아침에 뭘 마셔요?", "What do you drink every morning?", ["커피를"], "저는 매일 커피를 마셔요",
              context: "Jiyeon holds up her own coffee cup.", nudge: "Say you drink coffee.", rephrase: "커피를 마셔요.", example: "저는 매일 차를 마셔요"),
            b("ko-gram-pron-q2", "생일에 친구에게 뭘 줬어요?", "What did you give your friend for their birthday?", ["선물을"], "친구에게 선물을 줬어요",
              context: "A gift bag sits by the door.", nudge: "Say you gave a present.", rephrase: "선물을 줬어요.", example: "친구에게 꽃을 줬어요"),
            b("ko-gram-pron-q3", "어제 누구한테 전화했어요?", "Who did you call yesterday?", ["동생한테"], "어제 동생한테 전화했어요",
              context: "She asks about your evening.", nudge: "Use 한테 with the person.", rephrase: "동생한테 전화했어요.", example: "어제 친구한테 전화했어요")
          ]),

        t("ko-gram-pofor", "Because and in order to", "🎯",
          "Jiyeon asks why you do things and why you came",
          "비 때문에 약속을 취소했어요. 한국어를 좋아하기 때문에 열심히 공부해요. 한국어를 배우러 서울에 왔어요. 친구를 만나려고 일찍 일어났어요.",
          [
            p("ko-gram-pofor-rain", "Because of the rain, I canceled our plans", "비 때문에 약속을 취소했어요", ["때문에", "취소했어요"],
              tip: "Noun + 때문에 means because of. 비 때문에 is because of the rain.", cue: "왜 약속을 취소했어요?", cueEnglish: "Why did you cancel the plans?",
              nudge: "Say 비 때문에.", example: "일 때문에 약속을 취소했어요"),
            p("ko-gram-pofor-like", "Because I like Korean, I study hard", "한국어를 좋아하기 때문에 열심히 공부해요", ["좋아하기", "공부해요"],
              tip: "Verb stem + 기 때문에 gives a reason with a clause. It sounds firmer than -아서/어서.", cue: "왜 그렇게 열심히 공부해요?", cueEnglish: "Why do you study so hard?",
              nudge: "Say 좋아하기 때문에.", example: "음악을 좋아하기 때문에 매일 들어요"),
            p("ko-gram-pofor-learn", "I came to Seoul to learn Korean", "한국어를 배우러 서울에 왔어요", ["배우러", "왔어요"],
              tip: "Stem + (으)러 means in order to. It is used with movement verbs like 가요 and 와요.", cue: "왜 서울에 왔어요?", cueEnglish: "Why did you come to Seoul?",
              nudge: "Use 배우러 왔어요.", example: "친구를 만나러 부산에 갔어요"),
            p("ko-gram-pofor-early", "I woke up early in order to meet a friend", "친구를 만나려고 일찍 일어났어요", ["만나려고", "일찍"],
              tip: "Stem + (으)려고 also means in order to, and it works with any verb.", cue: "오늘 왜 이렇게 일찍 일어났어요?", cueEnglish: "Why did you get up so early today?",
              nudge: "Use 만나려고.", example: "표를 사려고 줄을 섰어요")
          ],
          [
            b("ko-gram-pofor-q1", "왜 약속을 취소했어요?", "Why did you cancel the plans?", ["비"], "비 때문에 약속을 취소했어요",
              context: "Rain taps on the café window.", nudge: "Blame the rain with 때문에.", rephrase: "비 때문에 취소했어요.", example: "비 때문에 길이 막혔어요"),
            b("ko-gram-pofor-q2", "왜 그렇게 열심히 공부해요?", "Why do you study so hard?", ["좋아하기"], "한국어를 좋아하기 때문에 열심히 공부해요",
              context: "She sees your full notebook.", nudge: "Give a reason with 기 때문에.", rephrase: "좋아하기 때문에 공부해요.", example: "한국이 좋기 때문에 열심히 공부해요"),
            b("ko-gram-pofor-q3", "왜 서울에 왔어요?", "Why did you come to Seoul?", ["배우러"], "한국어를 배우러 서울에 왔어요",
              context: "Jiyeon asks about your trip.", nudge: "Say you came to learn Korean.", rephrase: "배우러 왔어요.", example: "한국 음식을 먹으러 서울에 왔어요")
          ]),

        t("ko-gram-compare", "Comparing: 보다 and 제일", "⚖️",
          "Jiyeon compares cities and seasons and asks for your favorites",
          "서울이 부산보다 더 커요. 저는 여름보다 겨울이 더 좋아요. 한국 음식 중에서 비빔밥을 제일 좋아해요. 우리 반에서 지수가 키가 가장 커요.",
          [
            p("ko-gram-cmp-bigger", "Seoul is bigger than Busan", "서울이 부산보다 더 커요", ["부산보다", "커요"],
              tip: "A 보다 더 B means B more than A. Put 보다 right after the thing you compare against.", cue: "서울과 부산 중에 어디가 더 커요?", cueEnglish: "Which is bigger, Seoul or Busan?",
              nudge: "Say 부산보다 더 커요.", example: "이 가방이 저 가방보다 더 가벼워요"),
            p("ko-gram-cmp-season", "I like winter more than summer", "저는 여름보다 겨울이 더 좋아요", ["여름보다", "겨울이"],
              tip: "여름보다 겨울이 더 좋아요 puts the winner with 이/가.", cue: "여름과 겨울 중에 뭐가 더 좋아요?", cueEnglish: "Which do you like more, summer or winter?",
              nudge: "Use 보다 and 더 좋아요.", example: "저는 커피보다 차가 더 좋아요"),
            p("ko-gram-cmp-food", "Among Korean foods, I like bibimbap the most", "한국 음식 중에서 비빔밥을 제일 좋아해요", ["음식", "비빔밥을"],
              tip: "제일 and 가장 both mean most. 중에서 means among.", cue: "한국 음식 중에서 뭘 제일 좋아해요?", cueEnglish: "Which Korean food do you like most?",
              nudge: "Say 제일 좋아해요.", example: "과일 중에서 딸기를 제일 좋아해요"),
            p("ko-gram-cmp-tall", "In our class, Jisu is the tallest", "우리 반에서 지수가 키가 가장 커요", ["반에서", "가장"],
              tip: "에서 can mean within a group. 키가 크다 means to be tall.", cue: "우리 반에서 누가 키가 제일 커요?", cueEnglish: "Who is the tallest in our class?",
              nudge: "Use 가장 커요.", example: "우리 가족 중에서 아버지가 가장 키가 커요")
          ],
          [
            b("ko-gram-compare-q1", "서울과 부산 중에 어디가 더 커요?", "Which is bigger, Seoul or Busan?", ["부산보다"], "서울이 부산보다 더 커요",
              context: "Jiyeon spreads a map of Korea on the table.", nudge: "Say Seoul is bigger than Busan.", rephrase: "부산보다 더 커요.", example: "서울이 대구보다 더 커요"),
            b("ko-gram-compare-q2", "여름과 겨울 중에 뭐가 더 좋아요?", "Which do you like more, summer or winter?", ["여름보다"], "저는 여름보다 겨울이 더 좋아요",
              context: "She shivers by the open window.", nudge: "Say you like winter more than summer.", rephrase: "겨울이 더 좋아요.", example: "저는 겨울보다 여름이 더 좋아요"),
            b("ko-gram-compare-q3", "한국 음식 중에서 뭘 제일 좋아해요?", "Which Korean food do you like most?", ["비빔밥을"], "한국 음식 중에서 비빔밥을 제일 좋아해요",
              context: "She reads the menu out loud.", nudge: "Say bibimbap is your favorite.", rephrase: "비빔밥을 제일 좋아해요.", example: "한국 음식 중에서 불고기를 제일 좋아해요")
          ]),

        t("ko-gram-cond", "If: -(으)면", "☔",
          "Jiyeon asks what you will do under different conditions",
          "시간이 있으면 영화를 볼 거예요. 비가 오면 집에 있을 거예요. 피곤하면 일찍 자요. 내일 날씨가 좋으면 좋겠어요.",
          [
            p("ko-gram-cond-time", "If I have time, I'll watch a movie", "시간이 있으면 영화를 볼 거예요", ["있으면", "영화를"],
              tip: "Stem + 면 after a vowel, 으면 after a consonant. 있다 becomes 있으면.", cue: "주말에 시간이 있으면 뭐 할 거예요?", cueEnglish: "If you have time this weekend, what will you do?",
              nudge: "Say 시간이 있으면.", example: "돈이 있으면 여행을 갈 거예요"),
            p("ko-gram-cond-rain", "If it rains, I'll stay home", "비가 오면 집에 있을 거예요", ["오면", "집에"],
              tip: "오다 becomes 오면. The main clause can use -(으)ㄹ 거예요 for a plan.", cue: "내일 비가 오면 뭐 할 거예요?", cueEnglish: "If it rains tomorrow, what will you do?",
              nudge: "Say 비가 오면 집에 있을 거예요.", example: "눈이 오면 밖에 나갈 거예요"),
            p("ko-gram-cond-tired", "If I'm tired, I go to bed early", "피곤하면 일찍 자요", ["피곤하면", "일찍"],
              tip: "-(으)면 also states a habit: whenever this happens.", cue: "피곤할 때 어떻게 해요?", cueEnglish: "What do you do when you're tired?",
              nudge: "Say 피곤하면.", example: "배고프면 간식을 먹어요"),
            p("ko-gram-cond-hope", "I hope the weather is nice tomorrow", "내일 날씨가 좋으면 좋겠어요", ["날씨가", "좋으면"],
              tip: "-(으)면 좋겠어요 means I hope or I wish. 좋다 becomes 좋으면.", cue: "내일 소풍 가는데 날씨가 어땠으면 좋겠어요?", cueEnglish: "You're going on a picnic tomorrow. What weather do you hope for?",
              nudge: "Use 좋으면 좋겠어요.", example: "주말에 비가 안 오면 좋겠어요")
          ],
          [
            b("ko-gram-cond-q1", "주말에 시간이 있으면 뭐 할 거예요?", "If you have time this weekend, what will you do?", ["영화를"], "시간이 있으면 영화를 볼 거예요",
              context: "Jiyeon checks a calendar on the wall.", nudge: "Say you'll watch a movie if you have time.", rephrase: "영화를 볼 거예요.", example: "시간이 있으면 친구를 만날 거예요"),
            b("ko-gram-cond-q2", "내일 비가 오면 뭐 할 거예요?", "If it rains tomorrow, what will you do?", ["집에"], "비가 오면 집에 있을 거예요",
              context: "The forecast on her phone shows clouds.", nudge: "Say you'll stay home.", rephrase: "집에 있을 거예요.", example: "비가 오면 카페에 갈 거예요"),
            b("ko-gram-cond-q3", "피곤할 때 어떻게 해요?", "What do you do when you're tired?", ["피곤하면"], "피곤하면 일찍 자요",
              context: "She yawns behind her hand.", nudge: "Say if tired, you sleep early.", rephrase: "일찍 자요.", example: "피곤하면 차를 마셔요")
          ]),

        t("ko-gram-perfect", "After and finishing: -고 나서, -아/어 버리다", "✅",
          "Jiyeon asks what comes after what, and what ended up gone",
          "저는 밥을 먹고 나서 커피를 마셔요. 숙제를 끝내고 나서 친구를 만났어요. 너무 배고파서 케이크를 다 먹어 버렸어요. 실수로 중요한 파일을 지워 버렸어요.",
          [
            p("ko-gram-perf-after", "After I eat, I drink coffee", "저는 밥을 먹고 나서 커피를 마셔요", ["먹고", "나서"],
              tip: "-고 나서 means after finishing. The second action starts only when the first is done.", cue: "식사 후에 보통 뭐 해요?", cueEnglish: "What do you usually do after a meal?",
              nudge: "Use 먹고 나서.", example: "저는 샤워하고 나서 아침을 먹어요"),
            p("ko-gram-perf-homework", "After I finished homework, I met a friend", "숙제를 끝내고 나서 친구를 만났어요", ["끝내고", "만났어요"],
              tip: "끝내다 means to finish something. You can use -고 나서 with past tense in the last verb.", cue: "어제 숙제 끝나고 뭐 했어요?", cueEnglish: "What did you do after finishing homework yesterday?",
              nudge: "Say 끝내고 나서 만났어요.", example: "청소를 끝내고 나서 쉬었어요"),
            p("ko-gram-perf-cake", "I was so hungry that I ate the whole cake", "너무 배고파서 케이크를 다 먹어 버렸어요", ["먹어", "버렸어요"],
              tip: "-아/어 버리다 means to do something completely. It can sound relieved or regretful.", cue: "케이크가 어디 갔어요?", cueEnglish: "Where did the cake go?",
              nudge: "Use 먹어 버렸어요.", example: "숙제를 다 해 버렸어요"),
            p("ko-gram-perf-file", "I accidentally deleted an important file", "실수로 중요한 파일을 지워 버렸어요", ["파일을", "지워"],
              tip: "지우다 plus -어 버리다 becomes 지워 버렸어요. The 우 contracts to 워.", cue: "무슨 일이 있어요?", cueEnglish: "What happened?",
              nudge: "Say 지워 버렸어요.", example: "실수로 컵을 깨 버렸어요")
          ],
          [
            b("ko-gram-perfect-q1", "식사 후에 보통 뭐 해요?", "What do you usually do after a meal?", ["커피를"], "저는 밥을 먹고 나서 커피를 마셔요",
              context: "Jiyeon clears away the lunch plates.", nudge: "Say you drink coffee after eating.", rephrase: "밥을 먹고 나서 커피를 마셔요.", example: "저는 밥을 먹고 나서 산책해요"),
            b("ko-gram-perfect-q2", "어제 숙제 끝나고 뭐 했어요?", "What did you do after finishing homework yesterday?", ["만났어요"], "숙제를 끝내고 나서 친구를 만났어요",
              context: "She asks about your evening.", nudge: "Use 끝내고 나서.", rephrase: "끝내고 나서 친구를 만났어요.", example: "숙제를 끝내고 나서 영화를 봤어요"),
            b("ko-gram-perfect-q3", "케이크가 어디 갔어요?", "Where did the cake go?", ["버렸어요"], "너무 배고파서 케이크를 다 먹어 버렸어요",
              context: "She lifts an empty cake box.", nudge: "Say you ate it all.", rephrase: "다 먹어 버렸어요.", example: "제가 다 먹어 버렸어요")
          ]),

        t("ko-gram-relative", "Describing with verbs: -(으)ㄴ/는/(으)ㄹ", "🔗",
          "Jiyeon asks about movies, books, plans, and places you like",
          "어제 본 영화가 정말 재미있었어요. 요즘 읽는 책은 한국 소설이에요. 내일 만날 사람은 고등학교 친구예요. 저는 값이 싸고 맛있는 식당을 좋아해요.",
          [
            p("ko-gram-rel-past", "The movie I saw yesterday was really fun", "어제 본 영화가 정말 재미있었어요", ["본", "재미있었어요"],
              tip: "Past: verb stem + (으)ㄴ before a noun. 보다 becomes 본, so 본 영화 is the movie I saw.", cue: "어제 본 영화 어땠어요?", cueEnglish: "How was the movie you saw yesterday?",
              nudge: "Say 어제 본 영화.", example: "지난주에 먹은 음식이 정말 맛있었어요"),
            p("ko-gram-rel-present", "The book I read these days is Korean fiction", "요즘 읽는 책은 한국 소설이에요", ["읽는", "소설이에요"],
              tip: "Present: verb stem + 는 before a noun. 읽다 becomes 읽는.", cue: "요즘 무슨 책을 읽어요?", cueEnglish: "What book are you reading these days?",
              nudge: "Say 읽는 책.", example: "요즘 듣는 노래는 한국 노래예요"),
            p("ko-gram-rel-future", "The person I'll meet tomorrow is a high school friend", "내일 만날 사람은 고등학교 친구예요", ["만날", "친구예요"],
              tip: "Future or plan: verb stem + (으)ㄹ before a noun. 만나다 becomes 만날.", cue: "내일 누구 만나요?", cueEnglish: "Who are you meeting tomorrow?",
              nudge: "Say 내일 만날 사람.", example: "다음 주에 갈 곳은 제주도예요"),
            p("ko-gram-rel-adj", "I like restaurants that are cheap and delicious", "저는 값이 싸고 맛있는 식당을 좋아해요", ["싸고", "맛있는"],
              tip: "Adjectives use (으)ㄴ (조용한). 있다 and 없다 words use 는 (맛있는, 재미없는).", cue: "어떤 식당을 좋아해요?", cueEnglish: "What kind of restaurant do you like?",
              nudge: "Say 맛있는 식당.", example: "저는 조용하고 깨끗한 카페를 좋아해요")
          ],
          [
            b("ko-gram-relative-q1", "어제 본 영화 어땠어요?", "How was the movie you saw yesterday?", ["재미있었어요"], "어제 본 영화가 정말 재미있었어요",
              context: "Jiyeon saw the same poster in town.", nudge: "Say the movie was fun.", rephrase: "재미있었어요.", example: "어제 본 영화가 조금 슬펐어요"),
            b("ko-gram-relative-q2", "요즘 무슨 책을 읽어요?", "What book are you reading these days?", ["소설이에요"], "요즘 읽는 책은 한국 소설이에요",
              context: "She spots a book on your bag.", nudge: "Say 읽는 책은.", rephrase: "읽는 책은 한국 소설이에요.", example: "요즘 읽는 책은 역사책이에요"),
            b("ko-gram-relative-q3", "어떤 식당을 좋아해요?", "What kind of restaurant do you like?", ["맛있는"], "저는 값이 싸고 맛있는 식당을 좋아해요",
              context: "She is choosing somewhere for dinner.", nudge: "Describe the restaurant with 맛있는.", rephrase: "맛있는 식당을 좋아해요.", example: "저는 분위기가 좋은 식당을 좋아해요")
          ]),

        t("ko-gram-subj", "Guessing: -(으)ㄹ 것 같아요", "🔮",
          "Jiyeon asks what you think will happen and what things seem like",
          "내일은 비가 올 것 같아요. 지금은 식당에 사람이 많을 것 같아요. 이 시험은 어려울 것 같아요. 오늘 지연 씨가 좀 피곤한 것 같아요.",
          [
            p("ko-gram-subj-rain", "I think it will rain tomorrow", "내일은 비가 올 것 같아요", ["비가", "같아요"],
              tip: "Verb stem + (으)ㄹ 것 같아요 is I think it will. It is a soft guess about the future.", cue: "내일 날씨가 어떨 것 같아요?", cueEnglish: "What do you think the weather will be like tomorrow?",
              nudge: "Say 비가 올 것 같아요.", example: "내일은 눈이 올 것 같아요"),
            p("ko-gram-subj-busy", "I think the restaurant will be crowded now", "지금은 식당에 사람이 많을 것 같아요", ["식당에", "많을"],
              tip: "많다 becomes 많을 before 것 같아요.", cue: "지금 식당에 가면 자리가 있을까요?", cueEnglish: "If we go to the restaurant now, will there be seats?",
              nudge: "Say 사람이 많을 것 같아요.", example: "주말에는 공원에 사람이 많을 것 같아요"),
            p("ko-gram-subj-exam", "I think this exam will be hard", "이 시험은 어려울 것 같아요", ["시험은", "어려울"],
              tip: "어렵다 is irregular: ㅂ turns into 우 and becomes 어려울.", cue: "내일 시험이 어떨 것 같아요?", cueEnglish: "What do you think tomorrow's exam will be like?",
              nudge: "Say 어려울 것 같아요.", example: "이 문제는 쉬울 것 같아요"),
            p("ko-gram-subj-tired", "You seem a little tired today", "오늘 지연 씨가 좀 피곤한 것 같아요", ["지연", "피곤한"],
              tip: "For a present adjective use (으)ㄴ 것 같아요. 피곤하다 becomes 피곤한.", cue: "제가 오늘 어때 보여요?", cueEnglish: "How do I look today?",
              nudge: "Say 피곤한 것 같아요.", example: "오늘 기분이 좋은 것 같아요")
          ],
          [
            b("ko-gram-subj-q1", "내일 날씨가 어떨 것 같아요?", "What do you think the weather will be like tomorrow?", ["비가"], "내일은 비가 올 것 같아요",
              context: "Gray clouds gather outside.", nudge: "Guess that it will rain.", rephrase: "비가 올 것 같아요.", example: "내일은 맑을 것 같아요"),
            b("ko-gram-subj-q2", "지금 식당에 가면 자리가 있을까요?", "If we go to the restaurant now, will there be seats?", ["많을"], "지금은 식당에 사람이 많을 것 같아요",
              context: "It is nearly noon and the street is full.", nudge: "Guess that it is crowded.", rephrase: "사람이 많을 것 같아요.", example: "지금은 자리가 없을 것 같아요"),
            b("ko-gram-subj-q3", "내일 시험이 어떨 것 같아요?", "What do you think tomorrow's exam will be like?", ["어려울"], "이 시험은 어려울 것 같아요",
              context: "She sees your stack of study notes.", nudge: "Say it will be hard.", rephrase: "어려울 것 같아요.", example: "이번 시험은 쉬울 것 같아요")
          ]),

        t("ko-gram-passive", "Passive: 열리다, 읽히다, 건설되다", "🚪",
          "Jiyeon asks about things that happen or are seen on their own",
          "바람에 문이 열렸어요. 이 책은 전 세계에서 많이 읽혀요. 우리 집에서는 바다가 보여요. 이 다리는 십 년 전에 건설됐어요.",
          [
            p("ko-gram-pass-door", "The door opened because of the wind", "바람에 문이 열렸어요", ["문이", "열렸어요"],
              tip: "열다 (open something) becomes 열리다 (be opened). The -리- passive turns the object into the subject.", cue: "문이 왜 열려 있어요?", cueEnglish: "Why is the door open?",
              nudge: "Use 열렸어요.", example: "바람에 창문이 닫혔어요"),
            p("ko-gram-pass-read", "This book is widely read around the world", "이 책은 전 세계에서 많이 읽혀요", ["책은", "읽혀요"],
              tip: "읽다 becomes 읽히다 (be read) with -히-. The -이/히/리/기- endings mark the passive.", cue: "이 책은 유명해요?", cueEnglish: "Is this book famous?",
              nudge: "Say 읽혀요.", example: "이 노래는 전 세계에서 많이 불려요"),
            p("ko-gram-pass-sea", "You can see the sea from our house", "우리 집에서는 바다가 보여요", ["바다가", "보여요"],
              tip: "보다 becomes 보이다: something is visible. 들리다 means is audible.", cue: "방 창문에서 뭐가 보여요?", cueEnglish: "What can you see from your window?",
              nudge: "Say 바다가 보여요.", example: "방에서 산이 보여요"),
            p("ko-gram-pass-bridge", "This bridge was built ten years ago", "이 다리는 십 년 전에 건설됐어요", ["다리는", "건설됐어요"],
              tip: "Noun + 되다 is a passive for noun-하다 verbs: 건설하다 becomes 건설되다.", cue: "이 다리, 얼마나 오래됐어요?", cueEnglish: "How old is this bridge?",
              nudge: "Use 건설됐어요.", example: "이 건물은 오래전에 완공됐어요")
          ],
          [
            b("ko-gram-passive-q1", "문이 왜 열려 있어요?", "Why is the door open?", ["바람에"], "바람에 문이 열렸어요",
              context: "A breeze moves the curtains.", nudge: "Blame the wind.", rephrase: "문이 열렸어요.", example: "바람이 불어서 문이 열렸어요"),
            b("ko-gram-passive-q2", "이 책은 유명해요?", "Is this book famous?", ["읽혀요"], "이 책은 전 세계에서 많이 읽혀요",
              context: "Jiyeon holds a well-worn paperback.", nudge: "Say it is read around the world.", rephrase: "많이 읽혀요.", example: "네, 이 책은 많이 읽혀요"),
            b("ko-gram-passive-q3", "이 다리, 얼마나 오래됐어요?", "How old is this bridge?", ["건설됐어요"], "이 다리는 십 년 전에 건설됐어요",
              context: "You stop halfway across a river bridge.", nudge: "Say it was built ten years ago.", rephrase: "십 년 전에 건설됐어요.", example: "이 다리는 오래전에 건설됐어요")
          ]),

        // MARK: Language and identity (lang)

        t("ko-lang-world", "Korean in the world", "🌏",
          "Jiyeon asks how many people speak Korean and where its words come from",
          "한국어는 전 세계에서 약 팔천만 명이 사용해요. 한글은 세종대왕이 만들었어요. 한국어 단어의 많은 부분이 한자에서 왔어요. 지역마다 사투리가 달라요.",
          [
            p("ko-lang-world-speakers", "Korean is used by about eighty million people worldwide", "한국어는 전 세계에서 약 팔천만 명이 사용해요", ["한국어는", "사용해요"],
              tip: "약 means about. 명 counts people.", cue: "한국어는 몇 명이 쓰는 언어예요?", cueEnglish: "How many people speak Korean?",
              nudge: "Say about eighty million, 약 팔천만 명.", example: "한국어는 한국과 북한에서 사용해요"),
            p("ko-lang-world-hangul", "King Sejong created Hangul", "한글은 세종대왕이 만들었어요", ["한글은", "세종대왕이"],
              tip: "이/가 marks who did it. 세종대왕 is King Sejong. Hangul is the Korean alphabet.", cue: "한글은 누가 만들었어요?", cueEnglish: "Who created Hangul?",
              nudge: "Say 세종대왕이 만들었어요.", example: "한글날은 시월 구일이에요"),
            p("ko-lang-world-hanja", "Many Korean words come from Chinese characters", "한국어 단어의 많은 부분이 한자에서 왔어요", ["한자에서", "왔어요"],
              tip: "한자 are Chinese characters. 에서 means from here.", cue: "한국어 단어는 어디에서 왔어요?", cueEnglish: "Where do Korean words come from?",
              nudge: "Say 한자에서 왔어요.", example: "영어에서 온 단어도 많아요"),
            p("ko-lang-world-dialect", "Dialects differ by region", "지역마다 사투리가 달라요", ["지역마다", "사투리가"],
              tip: "사투리 means dialect. 마다 means every or each.", cue: "지역마다 말이 같아요?", cueEnglish: "Is the way of speaking the same in every region?",
              nudge: "Say 사투리가 달라요.", example: "제주도 사투리는 서울말과 많이 달라요")
          ],
          [
            b("ko-lang-world-q1", "한국어는 몇 명이 쓰는 언어예요?", "How many people speak Korean?", ["팔천만", "사용해요"], "한국어는 전 세계에서 약 팔천만 명이 사용해요",
              context: "Jiyeon spreads a world map on the table.", nudge: "Say about eighty million.", rephrase: "약 팔천만 명이 사용해요.", example: "약 팔천만 명이 한국어를 써요"),
            b("ko-lang-world-q2", "한글은 누가 만들었어요?", "Who created Hangul?", ["세종대왕이"], "한글은 세종대왕이 만들었어요",
              context: "She points to a Hangul poster on the wall.", nudge: "Name King Sejong.", rephrase: "세종대왕이 만들었어요.", example: "세종대왕이 한글을 만들었어요"),
            b("ko-lang-world-q3", "한국어 단어는 어디에서 왔어요?", "Where do Korean words come from?", ["한자에서"], "한국어 단어의 많은 부분이 한자에서 왔어요",
              context: "She writes a few characters on a napkin.", nudge: "Say many come from Chinese characters.", rephrase: "한자에서 왔어요.", example: "많은 단어가 한자에서 왔어요")
          ]),

        t("ko-lang-customs", "Holidays and customs", "🎎",
          "Jiyeon asks what people eat and do on Korean holidays",
          "설날에는 가족과 함께 떡국을 먹어요. 설날에는 어른들께 세배를 드려요. 추석에는 고향에 가서 송편을 만들어요. 생일에는 미역국을 먹어요.",
          [
            p("ko-lang-customs-seol", "On Lunar New Year, we eat rice cake soup with family", "설날에는 가족과 함께 떡국을 먹어요", ["설날에는", "떡국을"],
              tip: "설날 is Lunar New Year. 떡국 is rice cake soup. 가족과 함께 means together with family.", cue: "설날에는 보통 뭐 먹어요?", cueEnglish: "What do you usually eat on Lunar New Year?",
              nudge: "Say 떡국을 먹어요.", example: "설날에는 가족과 함께 만두를 먹어요"),
            p("ko-lang-customs-bow", "On Lunar New Year, we bow to the elders", "설날에는 어른들께 세배를 드려요", ["어른들께", "세배를"],
              tip: "께 is the honorific form of 에게. 드리다 is the honorific form of 주다. 세배 is the New Year bow.", cue: "설날에 어른들께 어떻게 인사해요?", cueEnglish: "How do you greet elders on Lunar New Year?",
              nudge: "Say 세배를 드려요.", example: "할아버지께 세배를 드렸어요"),
            p("ko-lang-customs-chuseok", "On Chuseok, we go to our hometown and make songpyeon", "추석에는 고향에 가서 송편을 만들어요", ["추석에는", "송편을"],
              tip: "추석 is the autumn harvest holiday. 송편 is a half-moon rice cake.", cue: "추석에는 뭐 해요?", cueEnglish: "What do people do on Chuseok?",
              nudge: "Say 송편을 만들어요.", example: "추석에는 가족과 보름달을 봐요"),
            p("ko-lang-customs-birthday", "On birthdays, we eat seaweed soup", "생일에는 미역국을 먹어요", ["생일에는", "미역국을"],
              tip: "미역국 is seaweed soup. Koreans traditionally eat it on their birthday.", cue: "생일에는 뭘 먹어요?", cueEnglish: "What do you eat on your birthday?",
              nudge: "Say 미역국을 먹어요.", example: "생일에는 케이크도 먹어요")
          ],
          [
            b("ko-lang-customs-q1", "설날에는 보통 뭐 먹어요?", "What do you usually eat on Lunar New Year?", ["떡국을"], "설날에는 가족과 함께 떡국을 먹어요",
              context: "A calendar on the wall marks a holiday.", nudge: "Say you eat rice cake soup.", rephrase: "떡국을 먹어요.", example: "설날에는 떡국을 먹어요"),
            b("ko-lang-customs-q2", "설날에 어른들께 어떻게 인사해요?", "How do you greet elders on Lunar New Year?", ["세배를"], "설날에는 어른들께 세배를 드려요",
              context: "She mimes a deep bow.", nudge: "Say you do a New Year bow.", rephrase: "세배를 드려요.", example: "어른들께 세배를 드려요"),
            b("ko-lang-customs-q3", "명절이나 생일에는 어떤 음식을 먹어요?", "What food do you eat on holidays or birthdays?", ["송편을", "미역국을"],
              "추석에는 고향에 가서 송편을 만들어요, or 생일에는 미역국을 먹어요",
              context: "Jiyeon is planning a menu.", nudge: "Name one holiday food.", rephrase: "생일에는 미역국을 먹어요.", example: "추석에는 송편을 먹어요")
          ]),

        t("ko-lang-register", "Polite and casual speech", "🗣️",
          "Jiyeon plays a shopkeeper, then asks how you speak to elders and friends",
          "죄송한데, 좀 도와주실 수 있어요? 할머니, 진지 드셨어요? 너 밥 먹었어? 부모님께 선물을 드렸어요.",
          [
            p("ko-lang-reg-polite", "Sorry to bother you, could you help me a little?", "죄송한데, 좀 도와주실 수 있어요?", ["죄송한데", "도와주실"],
              tip: "도와주시다 is the honorific of 도와주다. Use 해요체 with strangers, shopkeepers and most adults.", cue: "어서 오세요. 무엇을 도와드릴까요?", cueEnglish: "Welcome. How can I help you?",
              nudge: "Start with 죄송한데.", example: "실례지만, 길 좀 알려 주실 수 있어요?"),
            p("ko-lang-reg-elder", "Grandmother, have you eaten?", "할머니, 진지 드셨어요?", ["진지", "드셨어요"],
              tip: "For elders use special words: 진지 for 밥 and 드시다 for 먹다. -(으)시- honors the person.", cue: "저기 할머니가 오세요. 어떻게 인사할까요?", cueEnglish: "Your grandmother is coming. How will you greet her?",
              nudge: "Say 진지 드셨어요?", example: "할아버지, 진지 드셨어요?"),
            p("ko-lang-reg-casual", "Hey, have you eaten?", "너 밥 먹었어?", ["밥", "먹었어"],
              tip: "This is 반말. Use it only with close friends. With others, add 요.", cue: "친한 친구한테 밥 먹었냐고 어떻게 물어봐요?", cueEnglish: "How do you ask a close friend if they've eaten?",
              nudge: "Drop the 요: 먹었어?", example: "너 어디 가?"),
            p("ko-lang-reg-gift", "I gave a present to my parents", "부모님께 선물을 드렸어요", ["부모님께", "드렸어요"],
              tip: "께 replaces 에게 for elders, and 드리다 replaces 주다. Use them together.", cue: "어버이날에 부모님께 뭘 했어요?", cueEnglish: "What did you do for your parents on Parents' Day?",
              nudge: "Use 드렸어요.", example: "선생님께 편지를 드렸어요")
          ],
          [
            b("ko-lang-register-q1", "어서 오세요. 무엇을 도와드릴까요?", "Welcome. How can I help you?", ["도와주실"], "죄송한데, 좀 도와주실 수 있어요?",
              context: "Jiyeon steps behind a shop counter.", nudge: "Ask politely for help.", rephrase: "좀 도와주실 수 있어요?", example: "실례지만, 좀 도와주실 수 있어요?"),
            b("ko-lang-register-q2", "저기 할머니가 오세요. 어떻게 인사할까요?", "Your grandmother is coming. How will you greet her?", ["진지"], "할머니, 진지 드셨어요?",
              context: "An older woman walks toward you both.", nudge: "Use the honorific words for rice and eat.", rephrase: "진지 드셨어요?", example: "할머니, 안녕하세요. 진지 드셨어요?"),
            b("ko-lang-register-q3", "친한 친구한테 밥 먹었냐고 어떻게 물어봐요?", "How do you ask a close friend if they've eaten?", ["너"], "너 밥 먹었어?",
              context: "Now Jiyeon pretends to be your best friend.", nudge: "Use casual 반말, no 요.", rephrase: "밥 먹었어?", example: "야, 밥 먹었어?")
          ]),

        // MARK: Art and creativity (art)

        t("ko-art-visual", "Murals and painting", "🎨",
          "Jiyeon shows you a village mural and asks what it means",
          "이 벽화는 마을의 역사를 보여 줘요. 화가가 밝은 색을 많이 썼어요. 세밀한 표현이 정말 인상적이에요. 민화에는 사람들의 소망이 담겨 있어요.",
          [
            p("ko-art-visual-story", "This mural shows the history of the village", "이 벽화는 마을의 역사를 보여 줘요", ["벽화는", "역사를"],
              tip: "보여 주다 means to show. 의 links two nouns: 마을의 역사.", cue: "이 벽화는 뭘 보여 줘요?", cueEnglish: "What does this mural show?",
              nudge: "Say 역사를 보여 줘요.", example: "이 그림은 옛날 시장을 보여 줘요"),
            p("ko-art-visual-colors", "The painter used a lot of bright colors", "화가가 밝은 색을 많이 썼어요", ["화가가", "색을"],
              tip: "쓰다 means to use here, and it becomes 썼어요 in the past.", cue: "이 그림은 어떤 점이 특별해요?", cueEnglish: "What is special about this painting?",
              nudge: "Say 밝은 색을 많이 썼어요.", example: "화가가 파란색을 많이 썼어요"),
            p("ko-art-visual-detail", "The fine detail is really impressive", "세밀한 표현이 정말 인상적이에요", ["세밀한", "인상적이에요"],
              tip: "인상적이다 means to be impressive. 세밀한 means detailed.", cue: "이 그림 어때요?", cueEnglish: "What do you think of this painting?",
              nudge: "Say 인상적이에요.", example: "색의 표현이 정말 인상적이에요"),
            p("ko-art-visual-minhwa", "Folk paintings carry people's wishes", "민화에는 사람들의 소망이 담겨 있어요", ["민화에는", "소망이"],
              tip: "민화 is Korean folk painting. 담겨 있다 means to be contained in.", cue: "민화는 어떤 그림이에요?", cueEnglish: "What kind of painting is minhwa?",
              nudge: "Say 소망이 담겨 있어요.", example: "이 그림에는 가족의 행복이 담겨 있어요")
          ],
          [
            b("ko-art-visual-q1", "이 벽화는 뭘 보여 줘요?", "What does this mural show?", ["역사를"], "이 벽화는 마을의 역사를 보여 줘요",
              context: "You stand before a colorful wall painting.", nudge: "Say it shows the village's history.", rephrase: "마을의 역사를 보여 줘요.", example: "이 벽화는 마을의 옛 모습을 보여 줘요"),
            b("ko-art-visual-q2", "화가는 색을 어떻게 썼어요?", "How did the painter use color?", ["밝은"], "화가가 밝은 색을 많이 썼어요",
              context: "Jiyeon points at the bright corner of the wall.", nudge: "Say bright colors.", rephrase: "밝은 색을 많이 썼어요.", example: "화가가 노란색을 많이 썼어요"),
            b("ko-art-visual-q3", "민화는 어떤 그림이에요?", "What kind of painting is minhwa?", ["소망이"], "민화에는 사람들의 소망이 담겨 있어요",
              context: "A folk painting hangs in the museum corner.", nudge: "Say it carries people's wishes.", rephrase: "소망이 담겨 있어요.", example: "민화에는 행복을 바라는 마음이 담겨 있어요")
          ]),

        t("ko-art-music", "K-pop and traditional music", "🎶",
          "Jiyeon asks what music you listen to and play",
          "저는 케이팝을 자주 들어요. 판소리는 소리꾼과 고수가 함께 공연해요. 저는 열 살 때부터 기타를 치고 있어요. 노래방에서 친구들과 노래하는 걸 좋아해요.",
          [
            p("ko-art-music-kpop", "I often listen to K-pop", "저는 케이팝을 자주 들어요", ["케이팝을", "들어요"],
              tip: "듣다 is irregular: ㄷ becomes ㄹ before a vowel, so 들어요.", cue: "어떤 음악을 자주 들어요?", cueEnglish: "What music do you often listen to?",
              nudge: "Say 케이팝을 자주 들어요.", example: "저는 재즈를 자주 들어요"),
            p("ko-art-music-pansori", "In pansori, a singer and a drummer perform together", "판소리는 소리꾼과 고수가 함께 공연해요", ["판소리는", "소리꾼과"],
              tip: "판소리 is a traditional storytelling song. 소리꾼 is the singer. 고수 is the drummer.", cue: "판소리가 뭐예요?", cueEnglish: "What is pansori?",
              nudge: "Say 소리꾼과 고수가 함께.", example: "판소리는 노래와 이야기를 함께 들려줘요"),
            p("ko-art-music-guitar", "I've been playing guitar since I was ten", "저는 열 살 때부터 기타를 치고 있어요", ["때부터", "기타를"],
              tip: "부터 means since or from. 기타를 치다 means to play guitar.", cue: "악기를 연주해요?", cueEnglish: "Do you play an instrument?",
              nudge: "Say 때부터 기타를 치고 있어요.", example: "저는 어릴 때부터 피아노를 치고 있어요"),
            p("ko-art-music-karaoke", "I like singing with friends at karaoke", "노래방에서 친구들과 노래하는 걸 좋아해요", ["노래방에서", "노래하는"],
              tip: "노래방 is a karaoke room. 하는 걸 좋아해요 means I like doing.", cue: "주말에 뭐 하는 걸 좋아해요?", cueEnglish: "What do you like doing on weekends?",
              nudge: "Say 노래하는 걸 좋아해요.", example: "친구들과 춤추는 걸 좋아해요")
          ],
          [
            b("ko-art-music-q1", "어떤 음악을 자주 들어요?", "What music do you often listen to?", ["케이팝을"], "저는 케이팝을 자주 들어요",
              context: "A playlist hums quietly in the café.", nudge: "Say K-pop.", rephrase: "케이팝을 자주 들어요.", example: "저는 케이팝과 재즈를 자주 들어요"),
            b("ko-art-music-q2", "판소리가 뭐예요?", "What is pansori?", ["소리꾼과"], "판소리는 소리꾼과 고수가 함께 공연해요",
              context: "Jiyeon shows you a poster of a pansori show.", nudge: "Mention the singer and the drummer.", rephrase: "소리꾼과 고수가 함께 공연해요.", example: "판소리는 소리꾼과 고수가 해요"),
            b("ko-art-music-q3", "악기를 연주해요?", "Do you play an instrument?", ["기타를"], "저는 열 살 때부터 기타를 치고 있어요",
              context: "She sees a guitar case by your seat.", nudge: "Say you've played guitar since you were ten.", rephrase: "기타를 치고 있어요.", example: "저는 오래전부터 기타를 치고 있어요")
          ]),

        t("ko-art-architecture", "Hanok and palaces", "🏯",
          "Jiyeon walks you through an old palace and asks what you notice",
          "한옥은 온돌과 마루가 있는 전통 집이에요. 경복궁은 조선 시대의 궁궐이에요. 서울에는 전통 건물과 현대 건물이 함께 있어요. 한옥 지붕의 곡선이 정말 아름다워요.",
          [
            p("ko-art-arch-hanok", "A hanok is a traditional house with ondol and a wooden floor", "한옥은 온돌과 마루가 있는 전통 집이에요", ["한옥은", "온돌과"],
              tip: "온돌 is heated floor. 마루 is a wooden floor. 있는 describes the noun 집.", cue: "한옥이 뭐예요?", cueEnglish: "What is a hanok?",
              nudge: "Say 온돌과 마루가 있는 집.", example: "한옥은 나무로 지은 전통 집이에요"),
            p("ko-art-arch-palace", "Gyeongbokgung is a palace from the Joseon period", "경복궁은 조선 시대의 궁궐이에요", ["경복궁은", "궁궐이에요"],
              tip: "궁궐 ends in a consonant, so use 이에요. 조선 시대 is the Joseon era.", cue: "경복궁은 어떤 곳이에요?", cueEnglish: "What kind of place is Gyeongbokgung?",
              nudge: "Say 조선 시대의 궁궐이에요.", example: "창덕궁도 조선 시대의 궁궐이에요"),
            p("ko-art-arch-mix", "In Seoul, traditional and modern buildings sit side by side", "서울에는 전통 건물과 현대 건물이 함께 있어요", ["전통", "현대"],
              tip: "와/과 joins two nouns. 함께 있어요 means they exist together.", cue: "서울의 건물은 어때요?", cueEnglish: "What are the buildings in Seoul like?",
              nudge: "Say 전통 건물과 현대 건물.", example: "이 거리에는 옛날 집과 새 건물이 함께 있어요"),
            p("ko-art-arch-curve", "The curve of a hanok roof is really beautiful", "한옥 지붕의 곡선이 정말 아름다워요", ["지붕의", "곡선이"],
              tip: "아름답다 is irregular: ㅂ becomes 워, so 아름다워요.", cue: "한옥에서 뭐가 가장 아름다워요?", cueEnglish: "What is the most beautiful part of a hanok?",
              nudge: "Say 지붕의 곡선.", example: "궁궐의 색이 정말 아름다워요")
          ],
          [
            b("ko-art-architecture-q1", "한옥이 뭐예요?", "What is a hanok?", ["온돌과"], "한옥은 온돌과 마루가 있는 전통 집이에요",
              context: "You step into a courtyard of old wooden houses.", nudge: "Say a traditional house with ondol.", rephrase: "온돌과 마루가 있는 전통 집이에요.", example: "한옥은 온돌이 있는 전통 집이에요"),
            b("ko-art-architecture-q2", "경복궁은 어떤 곳이에요?", "What kind of place is Gyeongbokgung?", ["궁궐이에요"], "경복궁은 조선 시대의 궁궐이에요",
              context: "A tall gate rises in front of you.", nudge: "Say it is a Joseon palace.", rephrase: "조선 시대의 궁궐이에요.", example: "조선 시대의 큰 궁궐이에요"),
            b("ko-art-architecture-q3", "한옥에서 뭐가 가장 아름다워요?", "What is the most beautiful part of a hanok?", ["곡선이"], "한옥 지붕의 곡선이 정말 아름다워요",
              context: "Jiyeon tilts her head up at the roof.", nudge: "Say the roof curve.", rephrase: "지붕의 곡선이 아름다워요.", example: "처마의 곡선이 가장 아름다워요")
          ]),

        t("ko-art-fashion", "Fashion and hanbok", "👘",
          "Jiyeon compliments your outfit and asks about style",
          "한복은 한국의 전통 옷이에요. 명절에는 한복을 입는 사람이 많아요. 저는 편한 옷을 자주 입어요. 이 가방은 시장에서 샀는데 아주 마음에 들어요.",
          [
            p("ko-art-fash-hanbok", "Hanbok is traditional Korean clothing", "한복은 한국의 전통 옷이에요", ["한복은", "전통"],
              tip: "한복 is traditional Korean clothing. 옷 means clothes.", cue: "한복이 뭐예요?", cueEnglish: "What is hanbok?",
              nudge: "Say 전통 옷이에요.", example: "한복은 색이 정말 고와요"),
            p("ko-art-fash-holiday", "Many people wear hanbok on holidays", "명절에는 한복을 입는 사람이 많아요", ["명절에는", "한복을"],
              tip: "입다 means to wear clothes on the body. 입는 describes 사람.", cue: "한복은 언제 입어요?", cueEnglish: "When do people wear hanbok?",
              nudge: "Say 명절에는.", example: "결혼식에서 한복을 입는 사람도 있어요"),
            p("ko-art-fash-comfy", "I often wear comfortable clothes", "저는 편한 옷을 자주 입어요", ["편한", "옷을"],
              tip: "편하다 becomes 편한 before a noun.", cue: "평소에 어떤 옷을 입어요?", cueEnglish: "What do you usually wear?",
              nudge: "Say 편한 옷을 입어요.", example: "저는 단순한 옷을 자주 입어요"),
            p("ko-art-fash-bag", "I bought this bag at the market and I like it a lot", "이 가방은 시장에서 샀는데 아주 마음에 들어요", ["시장에서", "마음에"],
              tip: "마음에 들다 means to like something. -는데 links the two parts.", cue: "그 가방 어디에서 샀어요?", cueEnglish: "Where did you buy that bag?",
              nudge: "Say 마음에 들어요.", example: "이 신발은 온라인에서 샀는데 아주 편해요")
          ],
          [
            b("ko-art-fashion-q1", "한복이 뭐예요?", "What is hanbok?", ["전통"], "한복은 한국의 전통 옷이에요",
              context: "Jiyeon tries on a hanbok jacket at a rental shop.", nudge: "Say traditional Korean clothes.", rephrase: "한국의 전통 옷이에요.", example: "한복은 한국의 전통 옷이에요"),
            b("ko-art-fashion-q2", "한복은 언제 입어요?", "When do people wear hanbok?", ["명절에는"], "명절에는 한복을 입는 사람이 많아요",
              context: "She holds up a colorful skirt.", nudge: "Say on holidays.", rephrase: "명절에는 한복을 입어요.", example: "설날에는 한복을 입어요"),
            b("ko-art-fashion-q3", "평소에 어떤 옷을 입어요?", "What do you usually wear?", ["편한"], "저는 편한 옷을 자주 입어요",
              context: "She looks at your sneakers and jacket.", nudge: "Say comfortable clothes.", rephrase: "편한 옷을 자주 입어요.", example: "저는 편한 청바지를 자주 입어요")
          ]),

        // MARK: Science and technology (sci)

        t("ko-sci-phone", "My phone and me", "📱",
          "Jiyeon asks how much you depend on your phone",
          "저는 스마트폰으로 모든 걸 해요. 하루에 세 시간 정도 휴대폰을 봐요. 휴대폰 덕분에 가족과 자주 연락해요. 하지만 너무 많이 쓰면 눈이 피곤해요.",
          [
            p("ko-sci-phone-all", "I do everything with my smartphone", "저는 스마트폰으로 모든 걸 해요", ["스마트폰으로", "모든"],
              tip: "으로/로 marks a tool or means: 스마트폰으로.", cue: "스마트폰으로 뭘 해요?", cueEnglish: "What do you do with your smartphone?",
              nudge: "Say 모든 걸 해요.", example: "저는 휴대폰으로 길도 찾고 음악도 들어요"),
            p("ko-sci-phone-time", "I look at my phone about three hours a day", "하루에 세 시간 정도 휴대폰을 봐요", ["하루에", "휴대폰을"],
              tip: "정도 means about. 하루에 means per day.", cue: "하루에 얼마나 휴대폰을 봐요?", cueEnglish: "How long do you look at your phone each day?",
              nudge: "Say 세 시간 정도.", example: "하루에 한 시간 정도 영상을 봐요"),
            p("ko-sci-phone-thanks", "Thanks to my phone, I often contact my family", "휴대폰 덕분에 가족과 자주 연락해요", ["덕분에", "연락해요"],
              tip: "덕분에 means thanks to, and it gives a good reason. Use 때문에 for neutral or bad reasons.", cue: "휴대폰이 어떤 점에서 좋아요?", cueEnglish: "How is your phone good for you?",
              nudge: "Say 덕분에.", example: "번역 앱 덕분에 여행이 편해졌어요"),
            p("ko-sci-phone-eyes", "But if I use it too much, my eyes get tired", "하지만 너무 많이 쓰면 눈이 피곤해요", ["하지만", "눈이"],
              tip: "하지만 starts a contrast. 쓰면 means if I use it.", cue: "휴대폰의 단점도 있어요?", cueEnglish: "Does your phone have downsides too?",
              nudge: "Say 쓰면 눈이 피곤해요.", example: "하지만 밤에 보면 잠이 안 와요")
          ],
          [
            b("ko-sci-phone-q1", "스마트폰으로 뭘 해요?", "What do you do with your smartphone?", ["모든"], "저는 스마트폰으로 모든 걸 해요",
              context: "Jiyeon sees your phone buzz.", nudge: "Say you do everything.", rephrase: "모든 걸 해요.", example: "스마트폰으로 모든 걸 해요"),
            b("ko-sci-phone-q2", "하루에 얼마나 휴대폰을 봐요?", "How long do you look at your phone each day?", ["정도"], "하루에 세 시간 정도 휴대폰을 봐요",
              context: "She glances at your screen time.", nudge: "Give a number of hours with 정도.", rephrase: "세 시간 정도 봐요.", example: "하루에 두 시간 정도 봐요"),
            b("ko-sci-phone-q3", "휴대폰의 장점과 단점이 뭐예요?", "What are the pros and cons of your phone?", ["덕분에", "눈이"],
              "휴대폰 덕분에 가족과 자주 연락해요, or 하지만 너무 많이 쓰면 눈이 피곤해요",
              context: "She puts her own phone face down.", nudge: "Name one pro or one con.", rephrase: "덕분에 가족과 연락해요.", example: "휴대폰 덕분에 길을 쉽게 찾아요")
          ]),

        t("ko-sci-innov", "Innovation", "🔬",
          "Jiyeon asks about technology in Korea and where it is going",
          "한국은 인터넷 속도가 아주 빨라요. 새로운 기술이 우리 생활을 편리하게 만들어요. 한국은 반도체를 많이 수출하는 나라예요. 앞으로 인공지능이 더 발전할 것 같아요.",
          [
            p("ko-sci-innov-internet", "Internet speed in Korea is very fast", "한국은 인터넷 속도가 아주 빨라요", ["인터넷", "빨라요"],
              tip: "빠르다 becomes 빨라요. The 르 doubles the ㄹ.", cue: "한국의 인터넷은 어때요?", cueEnglish: "What is the internet like in Korea?",
              nudge: "Say 속도가 빨라요.", example: "지하철에서도 인터넷이 잘 돼요"),
            p("ko-sci-innov-life", "New technology makes our lives convenient", "새로운 기술이 우리 생활을 편리하게 만들어요", ["기술이", "편리하게"],
              tip: "Adjective + 게 만들다 means to make something that way.", cue: "기술은 우리 생활에 어떤 영향을 줘요?", cueEnglish: "How does technology affect our lives?",
              nudge: "Say 편리하게 만들어요.", example: "새로운 앱이 생활을 편리하게 만들어요"),
            p("ko-sci-innov-chips", "Korea is a country that exports many semiconductors", "한국은 반도체를 많이 수출하는 나라예요", ["반도체를", "수출하는"],
              tip: "수출하다 means to export. 수출하는 describes 나라.", cue: "한국은 어떤 산업이 유명해요?", cueEnglish: "Which industries is Korea known for?",
              nudge: "Say 반도체를 수출하는 나라.", example: "한국은 자동차도 수출하는 나라예요"),
            p("ko-sci-innov-ai", "I think AI will develop further", "앞으로 인공지능이 더 발전할 것 같아요", ["인공지능이", "발전할"],
              tip: "발전하다 becomes 발전할 before 것 같아요.", cue: "앞으로 기술이 어떻게 될 것 같아요?", cueEnglish: "How do you think technology will change?",
              nudge: "Say 발전할 것 같아요.", example: "앞으로 로봇이 더 많아질 것 같아요")
          ],
          [
            b("ko-sci-innov-q1", "한국의 인터넷은 어때요?", "What is the internet like in Korea?", ["속도가"], "한국은 인터넷 속도가 아주 빨라요",
              context: "Jiyeon's video call connects instantly.", nudge: "Say the speed is fast.", rephrase: "속도가 빨라요.", example: "한국은 와이파이 속도가 아주 빨라요"),
            b("ko-sci-innov-q2", "기술은 우리 생활에 어떤 영향을 줘요?", "How does technology affect our lives?", ["편리하게"], "새로운 기술이 우리 생활을 편리하게 만들어요",
              context: "She orders coffee through an app.", nudge: "Say it makes life convenient.", rephrase: "생활을 편리하게 만들어요.", example: "기술이 생활을 편리하게 만들어요"),
            b("ko-sci-innov-q3", "한국은 어떤 산업이 유명해요?", "Which industries is Korea known for?", ["반도체를"], "한국은 반도체를 많이 수출하는 나라예요",
              context: "She holds a phone made in Korea.", nudge: "Mention semiconductors.", rephrase: "반도체를 많이 수출해요.", example: "한국은 반도체로 유명해요")
          ]),

        t("ko-sci-everyday", "Science in daily life", "🧪",
          "Jiyeon asks how science shows up in your day",
          "저는 매일 아침 일기예보를 확인해요. 전자레인지는 음식을 빨리 데워 줘요. 운동하면 건강에 좋다고 과학자들이 말해요. 햇빛을 받으면 식물이 자라요.",
          [
            p("ko-sci-everyday-weather", "Every morning I check the weather forecast", "저는 매일 아침 일기예보를 확인해요", ["일기예보를", "확인해요"],
              tip: "일기예보 is the weather forecast. 확인하다 means to check.", cue: "아침에 제일 먼저 뭘 확인해요?", cueEnglish: "What do you check first in the morning?",
              nudge: "Say 일기예보를 확인해요.", example: "저는 매일 아침 뉴스를 확인해요"),
            p("ko-sci-everyday-microwave", "A microwave heats food quickly", "전자레인지는 음식을 빨리 데워 줘요", ["전자레인지는", "데워"],
              tip: "데우다 means to heat up. 데워 주다 means to heat it for someone.", cue: "전자레인지는 어떤 점이 좋아요?", cueEnglish: "What is good about a microwave?",
              nudge: "Say 빨리 데워 줘요.", example: "전기밥솥은 밥을 맛있게 지어 줘요"),
            p("ko-sci-everyday-exercise", "Scientists say exercise is good for your health", "운동하면 건강에 좋다고 과학자들이 말해요", ["운동하면", "과학자들이"],
              tip: "-다고 말하다 reports what someone says. 좋다 becomes 좋다고.", cue: "운동에 대해 과학자들은 뭐라고 해요?", cueEnglish: "What do scientists say about exercise?",
              nudge: "Say 건강에 좋다고 말해요.", example: "의사들이 물을 많이 마시라고 말해요"),
            p("ko-sci-everyday-plant", "If plants get sunlight, they grow", "햇빛을 받으면 식물이 자라요", ["햇빛을", "식물이"],
              tip: "받다 means to receive. 자라다 means to grow.", cue: "식물은 어떻게 자라요?", cueEnglish: "How do plants grow?",
              nudge: "Say 햇빛을 받으면.", example: "물을 주면 식물이 잘 자라요")
          ],
          [
            b("ko-sci-everyday-q1", "아침에 제일 먼저 뭘 확인해요?", "What do you check first in the morning?", ["일기예보를"], "저는 매일 아침 일기예보를 확인해요",
              context: "Jiyeon looks at the sky out the window.", nudge: "Say the weather forecast.", rephrase: "일기예보를 확인해요.", example: "아침마다 일기예보를 확인해요"),
            b("ko-sci-everyday-q2", "전자레인지는 어떤 점이 좋아요?", "What is good about a microwave?", ["데워"], "전자레인지는 음식을 빨리 데워 줘요",
              context: "She waits by the microwave in the café kitchen.", nudge: "Say it heats food fast.", rephrase: "음식을 빨리 데워 줘요.", example: "전자레인지는 음식을 금방 데워 줘요"),
            b("ko-sci-everyday-q3", "운동에 대해 과학자들은 뭐라고 해요?", "What do scientists say about exercise?", ["건강에"], "운동하면 건강에 좋다고 과학자들이 말해요",
              context: "She laces up her running shoes.", nudge: "Say it is good for your health.", rephrase: "건강에 좋다고 말해요.", example: "운동하면 건강에 좋다고 해요")
          ]),

        t("ko-sci-impact", "Impact on society", "⚖️",
          "Jiyeon asks how technology changes work, school, and privacy",
          "기술 때문에 일자리가 바뀌고 있어요. 온라인 수업은 편하지만 친구를 만나기 어려워요. 개인 정보를 지키는 것이 중요해요. 저는 기술이 사회에 도움이 된다고 생각해요.",
          [
            p("ko-sci-impact-jobs", "Because of technology, jobs are changing", "기술 때문에 일자리가 바뀌고 있어요", ["일자리가", "바뀌고"],
              tip: "바뀌다 means to change. -고 있어요 shows it is happening now.", cue: "기술은 일자리에 어떤 영향을 줘요?", cueEnglish: "How does technology affect jobs?",
              nudge: "Say 일자리가 바뀌고 있어요.", example: "로봇 때문에 일이 달라지고 있어요"),
            p("ko-sci-impact-online", "Online classes are convenient, but it's hard to meet friends", "온라인 수업은 편하지만 친구를 만나기 어려워요", ["온라인", "편하지만"],
              tip: "-기 어렵다 means to be hard to do. -지만 means but.", cue: "온라인 수업은 어때요?", cueEnglish: "What are online classes like?",
              nudge: "Say 편하지만.", example: "온라인 회의는 편하지만 분위기를 알기 어려워요"),
            p("ko-sci-impact-privacy", "It's important to protect personal information", "개인 정보를 지키는 것이 중요해요", ["정보를", "중요해요"],
              tip: "Verb stem + 는 것 turns a verb into a noun phrase: 지키는 것.", cue: "인터넷을 쓸 때 뭘 조심해야 해요?", cueEnglish: "What should you be careful about online?",
              nudge: "Say 개인 정보를 지키는 것.", example: "비밀번호를 지키는 것이 중요해요"),
            p("ko-sci-impact-opinion", "I think technology helps society", "저는 기술이 사회에 도움이 된다고 생각해요", ["기술이", "생각해요"],
              tip: "-ㄴ/는다고 생각해요 means I think that. 도움이 되다 means to be helpful.", cue: "기술이 사회에 도움이 된다고 생각해요?", cueEnglish: "Do you think technology helps society?",
              nudge: "Say 도움이 된다고 생각해요.", example: "저는 기술이 위험할 수도 있다고 생각해요")
          ],
          [
            b("ko-sci-impact-q1", "기술은 일자리에 어떤 영향을 줘요?", "How does technology affect jobs?", ["일자리가"], "기술 때문에 일자리가 바뀌고 있어요",
              context: "A delivery robot rolls past the window.", nudge: "Say jobs are changing.", rephrase: "일자리가 바뀌고 있어요.", example: "기술 때문에 일자리가 많이 바뀌고 있어요"),
            b("ko-sci-impact-q2", "온라인 수업은 어때요?", "What are online classes like?", ["편하지만"], "온라인 수업은 편하지만 친구를 만나기 어려워요",
              context: "She mentions her cousin studying from home.", nudge: "Give one good point and one bad point.", rephrase: "편하지만 친구를 만나기 어려워요.", example: "온라인 수업은 편하지만 집중하기 어려워요"),
            b("ko-sci-impact-q3", "인터넷을 쓸 때 뭘 조심해야 해요?", "What should you be careful about online?", ["정보를"], "개인 정보를 지키는 것이 중요해요",
              context: "A pop-up asks for your details.", nudge: "Say protecting personal information.", rephrase: "개인 정보를 지키는 것이 중요해요.", example: "개인 정보를 지키는 것이 가장 중요해요")
          ]),

        // MARK: Contemporary life (cont)

        t("ko-cont-career", "Career plans", "🎯",
          "Jiyeon asks what work you want to do and what it takes",
          "저는 앞으로 디자이너가 되고 싶어요. 이 일을 하려면 영어를 잘해야 해요. 면접에서 제 경험을 설명했어요. 월급보다 일이 재미있는 게 더 중요해요.",
          [
            p("ko-cont-career-goal", "I want to become a designer in the future", "저는 앞으로 디자이너가 되고 싶어요", ["디자이너가", "되고"],
              tip: "N이/가 되다 means to become N. -고 싶어요 means I want to.", cue: "앞으로 어떤 일을 하고 싶어요?", cueEnglish: "What work do you want to do in the future?",
              nudge: "Say 디자이너가 되고 싶어요.", example: "저는 앞으로 선생님이 되고 싶어요"),
            p("ko-cont-career-need", "To do this job, I have to be good at English", "이 일을 하려면 영어를 잘해야 해요", ["하려면", "잘해야"],
              tip: "-(으)려면 means if you want to. -아/어야 해요 means have to.", cue: "그 일을 하려면 뭐가 필요해요?", cueEnglish: "What do you need to do that job?",
              nudge: "Say 영어를 잘해야 해요.", example: "의사가 되려면 오래 공부해야 해요"),
            p("ko-cont-career-interview", "In the interview, I explained my experience", "면접에서 제 경험을 설명했어요", ["면접에서", "경험을"],
              tip: "면접 is a job interview. 설명하다 means to explain.", cue: "면접은 어땠어요?", cueEnglish: "How was the interview?",
              nudge: "Say 경험을 설명했어요.", example: "면접에서 제 장점을 이야기했어요"),
            p("ko-cont-career-salary", "Enjoying the work matters more than salary", "월급보다 일이 재미있는 게 더 중요해요", ["월급보다", "재미있는"],
              tip: "보다 compares. 재미있는 게 is a clause turned into a noun: the thing of being fun.", cue: "일을 고를 때 뭐가 제일 중요해요?", cueEnglish: "What matters most when you choose a job?",
              nudge: "Say 월급보다 더 중요해요.", example: "월급보다 시간이 더 중요해요")
          ],
          [
            b("ko-cont-career-q1", "앞으로 어떤 일을 하고 싶어요?", "What work do you want to do in the future?", ["디자이너가"], "저는 앞으로 디자이너가 되고 싶어요",
              context: "Jiyeon asks about your plans after graduation.", nudge: "Say you want to become a designer.", rephrase: "디자이너가 되고 싶어요.", example: "저는 앞으로 의사가 되고 싶어요"),
            b("ko-cont-career-q2", "그 일을 하려면 뭐가 필요해요?", "What do you need to do that job?", ["잘해야"], "이 일을 하려면 영어를 잘해야 해요",
              context: "She nods thoughtfully at your answer.", nudge: "Say you have to be good at English.", rephrase: "영어를 잘해야 해요.", example: "이 일을 하려면 컴퓨터를 잘해야 해요"),
            b("ko-cont-career-q3", "일을 고를 때 뭐가 제일 중요해요?", "What matters most when you choose a job?", ["월급보다"], "월급보다 일이 재미있는 게 더 중요해요",
              context: "She talks about a friend changing jobs.", nudge: "Compare salary with enjoying the work.", rephrase: "월급보다 재미가 더 중요해요.", example: "월급보다 분위기가 더 중요해요")
          ]),

        t("ko-cont-health", "Food and health", "🥗",
          "Jiyeon asks about Korean food and keeping healthy",
          "한국 음식은 채소가 많아서 건강에 좋아요. 김치는 발효 음식이라서 몸에 좋다고 해요. 저는 매일 삼십 분씩 걸어요. 단 음식을 너무 많이 먹으면 건강에 나빠요.",
          [
            p("ko-cont-health-veg", "Korean food has a lot of vegetables, so it's good for your health", "한국 음식은 채소가 많아서 건강에 좋아요", ["채소가", "건강에"],
              tip: "-아서/어서 gives a reason: 많아서 means because there are many.", cue: "한국 음식은 건강에 어때요?", cueEnglish: "Is Korean food healthy?",
              nudge: "Say 채소가 많아서.", example: "샐러드는 채소가 많아서 가벼워요"),
            p("ko-cont-health-kimchi", "Kimchi is a fermented food, so they say it's good for the body", "김치는 발효 음식이라서 몸에 좋다고 해요", ["김치는", "발효"],
              tip: "발효 means fermentation. 음식이라서 means because it is food. -다고 해요 reports what people say.", cue: "김치는 왜 몸에 좋다고 해요?", cueEnglish: "Why do people say kimchi is good for you?",
              nudge: "Say 발효 음식이라서.", example: "된장은 발효 음식이라서 건강에 좋다고 해요"),
            p("ko-cont-health-walk", "I walk thirty minutes every day", "저는 매일 삼십 분씩 걸어요", ["삼십", "걸어요"],
              tip: "씩 means each or every. 걷다 is irregular: ㄷ becomes ㄹ, so 걸어요.", cue: "건강을 위해 어떻게 운동해요?", cueEnglish: "How do you exercise for your health?",
              nudge: "Say 삼십 분씩 걸어요.", example: "저는 매일 한 시간씩 운동해요"),
            p("ko-cont-health-sweet", "If you eat too many sweet foods, it's bad for your health", "단 음식을 너무 많이 먹으면 건강에 나빠요", ["음식을", "나빠요"],
              tip: "단 음식 means sweet food. 나쁘다 becomes 나빠요.", cue: "단 음식을 많이 먹으면 어떻게 돼요?", cueEnglish: "What happens if you eat a lot of sweets?",
              nudge: "Say 먹으면 나빠요.", example: "밤에 너무 많이 먹으면 몸에 나빠요")
          ],
          [
            b("ko-cont-health-q1", "한국 음식은 건강에 어때요?", "Is Korean food healthy?", ["채소가"], "한국 음식은 채소가 많아서 건강에 좋아요",
              context: "Jiyeon lays out several small side dishes.", nudge: "Mention the vegetables.", rephrase: "채소가 많아서 좋아요.", example: "한국 음식은 채소가 많아서 건강에 좋아요"),
            b("ko-cont-health-q2", "김치는 왜 몸에 좋다고 해요?", "Why do people say kimchi is good for you?", ["발효"], "김치는 발효 음식이라서 몸에 좋다고 해요",
              context: "She picks up a piece of kimchi.", nudge: "Say it is a fermented food.", rephrase: "발효 음식이라서 좋아요.", example: "김치는 발효 음식이에요"),
            b("ko-cont-health-q3", "건강을 위해 어떻게 운동해요?", "How do you exercise for your health?", ["걸어요"], "저는 매일 삼십 분씩 걸어요",
              context: "She checks the step counter on her wrist.", nudge: "Say you walk thirty minutes.", rephrase: "삼십 분씩 걸어요.", example: "저는 매일 사십 분씩 걸어요")
          ]),

        t("ko-cont-leisure", "Sports and free time", "⚽",
          "Jiyeon asks what you do in your free time",
          "주말에는 친구들과 축구를 해요. 한국에서는 등산하는 사람이 정말 많아요. 시간이 있을 때는 책을 읽거나 영화를 봐요. 저는 운동을 좋아하지만 수영은 아직 배우는 중이에요.",
          [
            p("ko-cont-leisure-soccer", "On weekends I play soccer with friends", "주말에는 친구들과 축구를 해요", ["주말에는", "축구를"],
              tip: "운동 + 을/를 하다 means to play a sport.", cue: "주말에는 보통 뭐 해요?", cueEnglish: "What do you usually do on weekends?",
              nudge: "Say 축구를 해요.", example: "주말에는 가족과 자전거를 타요"),
            p("ko-cont-leisure-hiking", "In Korea, lots of people go hiking", "한국에서는 등산하는 사람이 정말 많아요", ["등산하는", "사람이"],
              tip: "등산하는 사람 means a person who hikes. 하는 describes the noun.", cue: "한국에서는 어떤 취미가 인기 있어요?", cueEnglish: "Which hobbies are popular in Korea?",
              nudge: "Say 등산하는 사람이 많아요.", example: "한국에서는 캠핑하는 사람도 많아요"),
            p("ko-cont-leisure-or", "When I have time, I read or watch movies", "시간이 있을 때는 책을 읽거나 영화를 봐요", ["읽거나", "영화를"],
              tip: "Verb stem + (거)나 means or, between two actions.", cue: "시간이 있을 때 뭐 해요?", cueEnglish: "What do you do when you have free time?",
              nudge: "Say 읽거나 영화를 봐요.", example: "쉬는 날에는 산책하거나 요리해요"),
            p("ko-cont-leisure-swim", "I like exercise, but I'm still learning to swim", "저는 운동을 좋아하지만 수영은 아직 배우는 중이에요", ["운동을", "배우는"],
              tip: "-는 중이에요 means in the middle of doing. 아직 means still.", cue: "수영도 잘해요?", cueEnglish: "Are you good at swimming too?",
              nudge: "Say 배우는 중이에요.", example: "저는 요리를 좋아하지만 아직 배우는 중이에요")
          ],
          [
            b("ko-cont-leisure-q1", "주말에는 보통 뭐 해요?", "What do you usually do on weekends?", ["축구를"], "주말에는 친구들과 축구를 해요",
              context: "Jiyeon sees a ball under your chair.", nudge: "Say you play soccer.", rephrase: "친구들과 축구를 해요.", example: "주말에는 친구들과 농구를 해요"),
            b("ko-cont-leisure-q2", "한국에서는 어떤 취미가 인기 있어요?", "Which hobbies are popular in Korea?", ["등산하는"], "한국에서는 등산하는 사람이 정말 많아요",
              context: "She points at hikers on the mountain trail.", nudge: "Say many people go hiking.", rephrase: "등산하는 사람이 많아요.", example: "한국에서는 등산하는 사람이 많아요"),
            b("ko-cont-leisure-q3", "시간이 있을 때 뭐 해요?", "What do you do when you have free time?", ["읽거나"], "시간이 있을 때는 책을 읽거나 영화를 봐요",
              context: "She flips through a book at the café.", nudge: "Give two options with 거나.", rephrase: "책을 읽거나 영화를 봐요.", example: "시간이 있을 때는 음악을 듣거나 산책해요")
          ]),

        t("ko-cont-media", "Shows and podcasts", "📺",
          "Jiyeon asks what you watch and listen to",
          "저는 한국 드라마를 보면서 한국어를 공부해요. 지하철에서 팟캐스트를 들어요. 그 영화는 줄거리가 흥미로워서 끝까지 봤어요. 뉴스는 믿을 수 있는 곳에서 확인해요.",
          [
            p("ko-cont-media-drama", "I study Korean while watching Korean dramas", "저는 한국 드라마를 보면서 한국어를 공부해요", ["드라마를", "보면서"],
              tip: "-(으)면서 means while. The same person does both actions.", cue: "한국어를 어떻게 공부해요?", cueEnglish: "How do you study Korean?",
              nudge: "Say 드라마를 보면서.", example: "저는 음악을 들으면서 청소해요"),
            p("ko-cont-media-podcast", "I listen to podcasts on the subway", "지하철에서 팟캐스트를 들어요", ["지하철에서", "팟캐스트를"],
              tip: "에서 marks where an action happens.", cue: "어디에서 팟캐스트를 들어요?", cueEnglish: "Where do you listen to podcasts?",
              nudge: "Say 지하철에서.", example: "버스에서 음악을 들어요"),
            p("ko-cont-media-movie", "The plot of that movie was interesting, so I watched until the end", "그 영화는 줄거리가 흥미로워서 끝까지 봤어요", ["줄거리가", "흥미로워서"],
              tip: "흥미롭다 is irregular: ㅂ becomes 워, so 흥미로워서. 끝까지 means until the end.", cue: "그 영화 어땠어요?", cueEnglish: "How was that movie?",
              nudge: "Say 줄거리가 흥미로워서.", example: "그 책은 내용이 재미있어서 금방 읽었어요"),
            p("ko-cont-media-news", "I check the news at places I can trust", "뉴스는 믿을 수 있는 곳에서 확인해요", ["뉴스는", "믿을"],
              tip: "-(으)ㄹ 수 있다 means can. 믿을 수 있는 곳 means a place you can trust.", cue: "뉴스는 어떻게 확인해요?", cueEnglish: "How do you check the news?",
              nudge: "Say 믿을 수 있는 곳에서.", example: "정보는 믿을 수 있는 사이트에서 찾아요")
          ],
          [
            b("ko-cont-media-q1", "한국어를 어떻게 공부해요?", "How do you study Korean?", ["드라마를"], "저는 한국 드라마를 보면서 한국어를 공부해요",
              context: "Jiyeon sees a drama paused on your tablet.", nudge: "Say you watch dramas while studying.", rephrase: "드라마를 보면서 공부해요.", example: "저는 노래를 들으면서 한국어를 공부해요"),
            b("ko-cont-media-q2", "그 영화 어땠어요?", "How was that movie?", ["줄거리가"], "그 영화는 줄거리가 흥미로워서 끝까지 봤어요",
              context: "She just heard you watched a new film.", nudge: "Say the plot was interesting.", rephrase: "줄거리가 흥미로웠어요.", example: "그 영화는 줄거리가 슬퍼서 눈물이 났어요"),
            b("ko-cont-media-q3", "뉴스는 어떻게 확인해요?", "How do you check the news?", ["믿을"], "뉴스는 믿을 수 있는 곳에서 확인해요",
              context: "She shows a doubtful headline on her phone.", nudge: "Say a place you can trust.", rephrase: "믿을 수 있는 곳에서 확인해요.", example: "뉴스는 믿을 수 있는 신문에서 봐요")
          ]),

        t("ko-cont-changed", "How life has changed", "⏳",
          "Jiyeon asks how things are different from the past",
          "예전에는 편지를 썼지만 지금은 메신저를 써요. 십 년 전보다 생활이 훨씬 편해졌어요. 어렸을 때는 걸어서 학교에 다녔어요. 요즘은 대부분 카드나 휴대폰으로 계산해요.",
          [
            p("ko-cont-changed-letters", "In the past I wrote letters, but now I use a messenger app", "예전에는 편지를 썼지만 지금은 메신저를 써요", ["예전에는", "메신저를"],
              tip: "예전에는 means in the past. -았/었지만 means did but.", cue: "예전과 지금은 연락 방법이 어떻게 달라요?", cueEnglish: "How is keeping in touch different from before?",
              nudge: "Say 예전에는 ... 지금은.", example: "예전에는 사진을 인화했지만 지금은 휴대폰에 저장해요"),
            p("ko-cont-changed-easier", "Life has become much easier than ten years ago", "십 년 전보다 생활이 훨씬 편해졌어요", ["전보다", "편해졌어요"],
              tip: "-아/어지다 means to become. 편하다 becomes 편해졌어요.", cue: "십 년 전과 비교하면 어때요?", cueEnglish: "How does it compare with ten years ago?",
              nudge: "Say 편해졌어요.", example: "도시가 예전보다 많이 깨끗해졌어요"),
            p("ko-cont-changed-walk", "When I was little, I walked to school", "어렸을 때는 걸어서 학교에 다녔어요", ["걸어서", "다녔어요"],
              tip: "-아/어서 can mean by doing: 걸어서 means on foot. 다니다 means to go regularly.", cue: "어렸을 때 학교에 어떻게 다녔어요?", cueEnglish: "How did you get to school when you were little?",
              nudge: "Say 걸어서 다녔어요.", example: "어렸을 때는 자전거로 학교에 다녔어요"),
            p("ko-cont-changed-pay", "These days most people pay by card or phone", "요즘은 대부분 카드나 휴대폰으로 계산해요", ["대부분", "계산해요"],
              tip: "대부분 means most. (이)나 means or between nouns.", cue: "요즘은 보통 어떻게 돈을 내요?", cueEnglish: "How do people usually pay these days?",
              nudge: "Say 카드나 휴대폰으로.", example: "요즘은 대부분 앱으로 주문해요")
          ],
          [
            b("ko-cont-changed-q1", "예전과 지금은 연락 방법이 어떻게 달라요?", "How is keeping in touch different from before?", ["메신저를"], "예전에는 편지를 썼지만 지금은 메신저를 써요",
              context: "Jiyeon finds an old letter in a drawer.", nudge: "Say letters before, messengers now.", rephrase: "지금은 메신저를 써요.", example: "예전에는 전화를 썼지만 지금은 메신저를 써요"),
            b("ko-cont-changed-q2", "십 년 전과 비교하면 어때요?", "How does it compare with ten years ago?", ["편해졌어요"], "십 년 전보다 생활이 훨씬 편해졌어요",
              context: "She looks at an old photo of the street.", nudge: "Say life became easier.", rephrase: "훨씬 편해졌어요.", example: "십 년 전보다 훨씬 편해졌어요"),
            b("ko-cont-changed-q3", "어렸을 때 학교에 어떻게 다녔어요?", "How did you get to school when you were little?", ["걸어서"], "어렸을 때는 걸어서 학교에 다녔어요",
              context: "A school bus passes the window.", nudge: "Say you walked.", rephrase: "걸어서 다녔어요.", example: "어렸을 때는 걸어서 다녔어요")
          ]),

        t("ko-cont-travel", "Travel and tourism", "🗺️",
          "Jiyeon asks about your trips and how you travel",
          "저는 다음 달에 제주도에 여행 갈 거예요. 숙소는 인터넷으로 미리 예약했어요. 관광지보다 현지 사람들이 가는 식당이 더 좋아요. 길을 잃어버려서 지도 앱을 썼어요.",
          [
            p("ko-cont-travel-plan", "Next month I'm going on a trip to Jeju Island", "저는 다음 달에 제주도에 여행 갈 거예요", ["달에", "제주도에"],
              tip: "다음 달에 means next month. -(으)ㄹ 거예요 is a plan. 여행 가다 means to go on a trip.", cue: "어디로 여행 갈 거예요?", cueEnglish: "Where will you travel?",
              nudge: "Say 제주도에 여행 갈 거예요.", example: "저는 내년에 부산에 여행 갈 거예요"),
            p("ko-cont-travel-book", "I booked the accommodation online in advance", "숙소는 인터넷으로 미리 예약했어요", ["숙소는", "예약했어요"],
              tip: "미리 means in advance. 예약하다 means to book.", cue: "숙소는 어떻게 구했어요?", cueEnglish: "How did you find a place to stay?",
              nudge: "Say 미리 예약했어요.", example: "비행기 표는 앱으로 예약했어요"),
            p("ko-cont-travel-local", "I prefer restaurants where locals go over tourist spots", "관광지보다 현지 사람들이 가는 식당이 더 좋아요", ["관광지보다", "식당이"],
              tip: "현지 means local. 가는 describes 식당: the restaurant where they go.", cue: "여행 가면 어디가 더 좋아요?", cueEnglish: "When you travel, which do you prefer?",
              nudge: "Say 관광지보다 ... 더 좋아요.", example: "비싼 호텔보다 작은 게스트하우스가 더 좋아요"),
            p("ko-cont-travel-lost", "I got lost, so I used a map app", "길을 잃어버려서 지도 앱을 썼어요", ["잃어버려서", "지도"],
              tip: "길을 잃어버리다 means to get lost. 쓰다 means to use.", cue: "여행 중에 어려운 일이 있었어요?", cueEnglish: "Did you have any trouble on your trip?",
              nudge: "Say 길을 잃어버려서.", example: "비가 와서 박물관에 갔어요")
          ],
          [
            b("ko-cont-travel-q1", "어디로 여행 갈 거예요?", "Where will you travel?", ["제주도에"], "저는 다음 달에 제주도에 여행 갈 거예요",
              context: "Jiyeon flips through a travel brochure.", nudge: "Say Jeju Island next month.", rephrase: "제주도에 갈 거예요.", example: "저는 다음 달에 부산에 여행 갈 거예요"),
            b("ko-cont-travel-q2", "숙소는 어떻게 구했어요?", "How did you find a place to stay?", ["예약했어요"], "숙소는 인터넷으로 미리 예약했어요",
              context: "She asks how you prepared.", nudge: "Say you booked in advance.", rephrase: "미리 예약했어요.", example: "숙소는 앱으로 미리 예약했어요"),
            b("ko-cont-travel-q3", "여행 가면 어디가 더 좋아요?", "When you travel, which do you prefer?", ["관광지보다"], "관광지보다 현지 사람들이 가는 식당이 더 좋아요",
              context: "She asks about your style of travel.", nudge: "Compare tourist spots and local restaurants.", rephrase: "관광지보다 현지 식당이 좋아요.", example: "관광지보다 조용한 마을이 더 좋아요")
          ]),

        // MARK: Global challenges (glob)

        t("ko-glob-global", "Global communication", "🌐",
          "Jiyeon asks how you talk with people around the world",
          "인터넷 덕분에 전 세계 사람들과 대화할 수 있어요. 번역 앱을 쓰면 외국어를 몰라도 이야기할 수 있어요. 소셜 미디어에서 외국 친구를 사귀었어요. 하지만 가짜 뉴스가 빨리 퍼지는 문제도 있어요.",
          [
            p("ko-glob-global-net", "Thanks to the internet, I can talk with people around the world", "인터넷 덕분에 전 세계 사람들과 대화할 수 있어요", ["세계", "대화할"],
              tip: "-(으)ㄹ 수 있어요 means can. 전 세계 means the whole world.", cue: "인터넷은 어떤 점이 좋아요?", cueEnglish: "What is good about the internet?",
              nudge: "Say 전 세계 사람들과 대화할 수 있어요.", example: "화상 회의 덕분에 먼 곳에서도 일할 수 있어요"),
            p("ko-glob-global-translate", "With a translation app, you can talk even if you don't know the language", "번역 앱을 쓰면 외국어를 몰라도 이야기할 수 있어요", ["번역", "몰라도"],
              tip: "-아/어도 means even if. 모르다 becomes 몰라도.", cue: "외국어를 모르면 어떻게 해요?", cueEnglish: "What do you do if you don't know the language?",
              nudge: "Say 번역 앱을 쓰면.", example: "사전을 보면 모르는 단어도 이해할 수 있어요"),
            p("ko-glob-global-friends", "I made a foreign friend on social media", "소셜 미디어에서 외국 친구를 사귀었어요", ["소셜", "사귀었어요"],
              tip: "사귀다 means to make friends with. 사귀었어요 is past.", cue: "외국 친구는 어떻게 만났어요?", cueEnglish: "How did you meet your foreign friend?",
              nudge: "Say 소셜 미디어에서.", example: "온라인 게임에서 외국 친구를 사귀었어요"),
            p("ko-glob-global-fake", "But there is also the problem of fake news spreading fast", "하지만 가짜 뉴스가 빨리 퍼지는 문제도 있어요", ["가짜", "퍼지는"],
              tip: "퍼지다 means to spread. 퍼지는 describes the noun 문제.", cue: "소셜 미디어에 문제는 없어요?", cueEnglish: "Are there problems with social media?",
              nudge: "Say 가짜 뉴스가 퍼지는 문제.", example: "하지만 개인 정보가 노출되는 문제도 있어요")
          ],
          [
            b("ko-glob-global-q1", "인터넷은 어떤 점이 좋아요?", "What is good about the internet?", ["대화할"], "인터넷 덕분에 전 세계 사람들과 대화할 수 있어요",
              context: "Jiyeon is on a video call with a friend abroad.", nudge: "Say you can talk with people worldwide.", rephrase: "전 세계 사람들과 대화할 수 있어요.", example: "인터넷 덕분에 멀리 있는 친구와 대화할 수 있어요"),
            b("ko-glob-global-q2", "외국 친구는 어떻게 만났어요?", "How did you meet your foreign friend?", ["소셜"], "소셜 미디어에서 외국 친구를 사귀었어요",
              context: "She sees a message in another language.", nudge: "Say on social media.", rephrase: "소셜 미디어에서 사귀었어요.", example: "소셜 미디어에서 외국 친구를 사귀었어요"),
            b("ko-glob-global-q3", "소셜 미디어에 문제는 없어요?", "Are there problems with social media?", ["가짜"], "하지만 가짜 뉴스가 빨리 퍼지는 문제도 있어요",
              context: "She puts her phone down with a frown.", nudge: "Mention fake news.", rephrase: "가짜 뉴스가 퍼지는 문제가 있어요.", example: "가짜 뉴스가 문제예요")
          ]),

        t("ko-glob-climate", "Climate and nature", "🌍",
          "Jiyeon asks what you think about the climate and the environment",
          "지구 온난화 때문에 여름이 점점 더워지고 있어요. 쓰레기를 줄이려면 일회용품을 덜 써야 해요. 가까운 곳은 대중교통을 이용하는 게 좋아요. 재생 에너지를 늘리면 공기가 깨끗해질 거예요.",
          [
            p("ko-glob-climate-warming", "Because of global warming, summers are getting hotter and hotter", "지구 온난화 때문에 여름이 점점 더워지고 있어요", ["온난화", "더워지고"],
              tip: "점점 means more and more. 더워지다 means to get hotter.", cue: "요즘 날씨가 왜 이렇게 더워요?", cueEnglish: "Why is the weather so hot these days?",
              nudge: "Say 지구 온난화 때문에.", example: "기후 변화 때문에 비가 많이 와요"),
            p("ko-glob-climate-waste", "To reduce trash, we should use fewer disposables", "쓰레기를 줄이려면 일회용품을 덜 써야 해요", ["쓰레기를", "일회용품을"],
              tip: "줄이다 means to reduce. 덜 means less.", cue: "환경을 지키려면 어떻게 해야 해요?", cueEnglish: "What should we do to protect the environment?",
              nudge: "Say 일회용품을 덜 써야 해요.", example: "에너지를 아끼려면 불을 꺼야 해요"),
            p("ko-glob-climate-transit", "It's better to use public transportation for short distances", "가까운 곳은 대중교통을 이용하는 게 좋아요", ["대중교통을", "이용하는"],
              tip: "-는 게 좋아요 means it is better to. 이용하다 means to use.", cue: "탄소를 줄이려면 어떻게 이동하는 게 좋아요?", cueEnglish: "How should we get around to cut carbon?",
              nudge: "Say 대중교통을 이용하는 게 좋아요.", example: "가까운 곳은 걸어가는 게 좋아요"),
            p("ko-glob-climate-energy", "If we expand renewable energy, the air will become cleaner", "재생 에너지를 늘리면 공기가 깨끗해질 거예요", ["에너지를", "깨끗해질"],
              tip: "깨끗해지다 means to become clean. -(으)ㄹ 거예요 is a prediction.", cue: "재생 에너지가 늘면 어떻게 될까요?", cueEnglish: "What will happen if renewable energy increases?",
              nudge: "Say 공기가 깨끗해질 거예요.", example: "나무를 많이 심으면 도시가 시원해질 거예요")
          ],
          [
            b("ko-glob-climate-q1", "요즘 날씨가 왜 이렇게 더워요?", "Why is the weather so hot these days?", ["온난화"], "지구 온난화 때문에 여름이 점점 더워지고 있어요",
              context: "Jiyeon fans herself in the summer heat.", nudge: "Blame global warming.", rephrase: "온난화 때문에 더워요.", example: "지구 온난화 때문에 더워요"),
            b("ko-glob-climate-q2", "환경을 지키려면 어떻게 해야 해요?", "What should we do to protect the environment?", ["일회용품을"], "쓰레기를 줄이려면 일회용품을 덜 써야 해요",
              context: "She holds a reusable cup.", nudge: "Say use fewer disposables.", rephrase: "일회용품을 덜 써야 해요.", example: "일회용품을 덜 쓰는 게 좋아요"),
            b("ko-glob-climate-q3", "탄소를 줄이려면 어떻게 이동하는 게 좋아요?", "How should we get around to cut carbon?", ["대중교통을"], "가까운 곳은 대중교통을 이용하는 게 좋아요",
              context: "A bus pulls up to the stop next to you.", nudge: "Say use public transportation.", rephrase: "대중교통을 이용하는 게 좋아요.", example: "대중교통을 이용하는 게 좋아요")
          ]),

        t("ko-glob-history", "History and identity", "📜",
          "Jiyeon asks how history shapes who people are",
          "한국에는 오래된 역사와 문화가 있어요. 광복절은 팔월 십오일이에요. 역사를 알면 지금의 문화를 더 잘 이해할 수 있어요. 저는 우리의 전통을 소중하게 생각해요.",
          [
            p("ko-glob-history-old", "Korea has a long history and culture", "한국에는 오래된 역사와 문화가 있어요", ["역사와", "문화가"],
              tip: "오래된 means old or long-standing. 와/과 joins two nouns.", cue: "한국은 어떤 나라예요?", cueEnglish: "What kind of country is Korea?",
              nudge: "Say 오래된 역사와 문화.", example: "이 도시에는 오래된 성과 절이 있어요"),
            p("ko-glob-history-liberation", "Liberation Day is August 15", "광복절은 팔월 십오일이에요", ["광복절은", "십오일이에요"],
              tip: "광복절 is the day Korea was liberated in 1945. Months use Sino-Korean numbers: 팔월.", cue: "광복절은 언제예요?", cueEnglish: "When is Liberation Day?",
              nudge: "Say 팔월 십오일.", example: "한글날은 시월 구일이에요"),
            p("ko-glob-history-understand", "If you know history, you can understand today's culture better", "역사를 알면 지금의 문화를 더 잘 이해할 수 있어요", ["역사를", "이해할"],
              tip: "알면 is if you know. 더 잘 means even better.", cue: "왜 역사를 배워야 해요?", cueEnglish: "Why should we learn history?",
              nudge: "Say 역사를 알면.", example: "옛날이야기를 들으면 사람들의 생각을 이해할 수 있어요"),
            p("ko-glob-history-tradition", "I value our traditions", "저는 우리의 전통을 소중하게 생각해요", ["전통을", "소중하게"],
              tip: "소중하게 생각하다 means to treasure. 우리의 means our.", cue: "전통은 어떤 의미가 있어요?", cueEnglish: "What does tradition mean to you?",
              nudge: "Say 소중하게 생각해요.", example: "저는 가족의 전통을 소중하게 생각해요")
          ],
          [
            b("ko-glob-history-q1", "한국은 어떤 나라예요?", "What kind of country is Korea?", ["역사와"], "한국에는 오래된 역사와 문화가 있어요",
              context: "Jiyeon shows you an old map.", nudge: "Mention history and culture.", rephrase: "오래된 역사와 문화가 있어요.", example: "한국에는 오래된 궁궐과 문화가 있어요"),
            b("ko-glob-history-q2", "광복절은 언제예요?", "When is Liberation Day?", ["십오일이에요"], "광복절은 팔월 십오일이에요",
              context: "A flag hangs on the street corner.", nudge: "Say August 15.", rephrase: "팔월 십오일이에요.", example: "팔월 십오일이에요"),
            b("ko-glob-history-q3", "왜 역사를 배워야 해요?", "Why should we learn history?", ["이해할"], "역사를 알면 지금의 문화를 더 잘 이해할 수 있어요",
              context: "She closes a history book.", nudge: "Say it helps us understand culture.", rephrase: "문화를 더 잘 이해할 수 있어요.", example: "역사를 알면 지금을 이해할 수 있어요")
          ]),

        t("ko-glob-policy", "Policy and planning", "🏙️",
          "Jiyeon asks what a city should do to improve life",
          "도시에는 대중교통이 더 많아야 해요. 정부가 집값을 낮추기 위해 노력해야 해요. 공원을 늘리면 시민들이 더 행복해질 거예요. 새로운 정책은 시민의 의견을 들어야 해요.",
          [
            p("ko-glob-policy-transit", "A city should have more public transportation", "도시에는 대중교통이 더 많아야 해요", ["대중교통이", "많아야"],
              tip: "-아/어야 해요 means must or should. 많다 becomes 많아야.", cue: "도시가 더 살기 좋아지려면 뭐가 필요해요?", cueEnglish: "What does a city need to be a better place to live?",
              nudge: "Say 대중교통이 더 많아야 해요.", example: "도시에는 자전거 도로가 더 많아야 해요"),
            p("ko-glob-policy-housing", "The government must work to lower housing prices", "정부가 집값을 낮추기 위해 노력해야 해요", ["정부가", "집값을"],
              tip: "-기 위해 means in order to. 노력하다 means to make an effort.", cue: "정부는 무엇을 해야 해요?", cueEnglish: "What should the government do?",
              nudge: "Say 집값을 낮추기 위해.", example: "정부가 일자리를 늘리기 위해 노력해야 해요"),
            p("ko-glob-policy-parks", "If we add more parks, citizens will be happier", "공원을 늘리면 시민들이 더 행복해질 거예요", ["공원을", "행복해질"],
              tip: "늘리다 means to increase something. 행복해지다 means to become happy.", cue: "공원이 많아지면 어떻게 될까요?", cueEnglish: "What would happen if there were more parks?",
              nudge: "Say 행복해질 거예요.", example: "나무를 심으면 도시가 더 시원해질 거예요"),
            p("ko-glob-policy-listen", "A new policy must listen to citizens' opinions", "새로운 정책은 시민의 의견을 들어야 해요", ["정책은", "의견을"],
              tip: "듣다 becomes 들어야: ㄷ turns into ㄹ before a vowel. 의견 means opinion.", cue: "새로운 정책을 만들 때 뭐가 중요해요?", cueEnglish: "What matters when making a new policy?",
              nudge: "Say 시민의 의견을 들어야 해요.", example: "정부는 전문가의 의견도 들어야 해요")
          ],
          [
            b("ko-glob-policy-q1", "도시가 더 살기 좋아지려면 뭐가 필요해요?", "What does a city need to be a better place to live?", ["대중교통이"], "도시에는 대중교통이 더 많아야 해요",
              context: "Jiyeon looks at a city planning poster.", nudge: "Say more public transportation.", rephrase: "대중교통이 더 많아야 해요.", example: "도시에는 버스가 더 많아야 해요"),
            b("ko-glob-policy-q2", "정부는 무엇을 해야 해요?", "What should the government do?", ["집값을"], "정부가 집값을 낮추기 위해 노력해야 해요",
              context: "She mentions the cost of rent.", nudge: "Say lower housing prices.", rephrase: "집값을 낮추기 위해 노력해야 해요.", example: "정부가 집값을 낮추기 위해 노력해야 해요"),
            b("ko-glob-policy-q3", "새로운 정책을 만들 때 뭐가 중요해요?", "What matters when making a new policy?", ["의견을"], "새로운 정책은 시민의 의견을 들어야 해요",
              context: "Citizens gather for a town meeting.", nudge: "Say listen to citizens' opinions.", rephrase: "시민의 의견을 들어야 해요.", example: "정책은 시민의 의견을 들어야 해요")
          ]),

        t("ko-glob-argue", "Making your argument", "🧠",
          "Jiyeon asks you to take a side and defend it step by step",
          "첫째, 값이 더 싸요. 한편으로는 빠르지만 다른 한편으로는 비싸요. 예를 들어, 버스는 십 분마다 와요. 결론적으로, 저는 그럴 만한 가치가 있다고 생각해요.",
          [
            p("ko-glob-argue-first", "First, it's cheaper", "첫째, 값이 더 싸요", ["첫째", "싸요"],
              tip: "첫째, 둘째, 셋째 list your reasons in order.", cue: "왜 그렇게 생각해요?", cueEnglish: "Why do you think so?",
              nudge: "Start with 첫째.", example: "첫째, 시간이 절약돼요"),
            p("ko-glob-argue-sides", "On the one hand it's fast, but on the other hand it's expensive", "한편으로는 빠르지만 다른 한편으로는 비싸요", ["한편으로는", "비싸요"],
              tip: "한편으로는 ... 다른 한편으로는 means on the one hand ... on the other hand.", cue: "장점과 단점이 있어요?", cueEnglish: "Does it have pros and cons?",
              nudge: "Say 한편으로는 ... 다른 한편으로는.", example: "한편으로는 편하지만 다른 한편으로는 위험해요"),
            p("ko-glob-argue-example", "For example, the bus comes every ten minutes", "예를 들어, 버스는 십 분마다 와요", ["예를", "버스는"],
              tip: "예를 들어 introduces an example. 마다 means every.", cue: "예를 하나 들어 주시겠어요?", cueEnglish: "Could you give an example?",
              nudge: "Start with 예를 들어.", example: "예를 들어, 지하철은 아침에 사람이 많아요"),
            p("ko-glob-argue-conclude", "In conclusion, I think it's worth it", "결론적으로, 저는 그럴 만한 가치가 있다고 생각해요", ["결론적으로", "가치가"],
              tip: "-(으)ㄹ 만한 가치가 있다 means to be worth doing. 결론적으로 opens a conclusion.", cue: "그래서 어떻게 생각해요?", cueEnglish: "So what do you think?",
              nudge: "Start with 결론적으로.", example: "결론적으로, 저는 이 계획에 찬성해요")
          ],
          [
            b("ko-glob-argue-q1", "왜 그렇게 생각해요?", "Why do you think so?", ["첫째"], "첫째, 값이 더 싸요",
              context: "Jiyeon sets up a friendly debate.", nudge: "Give your first reason.", rephrase: "첫째, 더 싸요.", example: "첫째, 값이 더 싸요"),
            b("ko-glob-argue-q2", "장점과 단점이 있어요?", "Does it have pros and cons?", ["한편으로는"], "한편으로는 빠르지만 다른 한편으로는 비싸요",
              context: "She asks you to weigh both sides.", nudge: "Use 한편으로는 ... 다른 한편으로는.", rephrase: "빠르지만 비싸요.", example: "한편으로는 빠르지만 다른 한편으로는 비싸요"),
            b("ko-glob-argue-q3", "그래서 어떻게 생각해요?", "So what do you think?", ["결론적으로"], "결론적으로, 저는 그럴 만한 가치가 있다고 생각해요",
              context: "She waits for your final answer.", nudge: "Close with 결론적으로.", rephrase: "가치가 있다고 생각해요.", example: "결론적으로, 저는 그럴 만한 가치가 있다고 생각해요")
          ]),

        // MARK: Skills for presenting and comparing cultures (skill)

        t("ko-skill-cultural", "Products, practices, perspectives", "🔍",
          "Jiyeon asks how a custom in one place compares with yours",
          "한국에서는 식사할 때 반찬을 함께 나눠 먹어요. 우리 가족에게는 명절에 모이는 게 전통이에요. 그건 한국 사회가 가족과 공동체를 중요하게 생각한다는 뜻이에요. 미국에서는 각자 접시에 담아 먹는 경우가 많아요.",
          [
            p("ko-skill-cult-banchan", "In Korea, people share side dishes at meals", "한국에서는 식사할 때 반찬을 함께 나눠 먹어요", ["반찬을", "나눠"],
              tip: "반찬 are side dishes. 나눠 먹다 means to share food.", cue: "한국 식사는 어떤 특징이 있어요?", cueEnglish: "What is special about a Korean meal?",
              nudge: "Say 반찬을 함께 나눠 먹어요.", example: "한국에서는 찌개를 함께 나눠 먹어요"),
            p("ko-skill-cult-family", "In my family, gathering on holidays is a tradition", "우리 가족에게는 명절에 모이는 게 전통이에요", ["명절에", "전통이에요"],
              tip: "N에게는 means for N. 모이는 게 turns the verb into a noun phrase.", cue: "집에서도 그렇게 해요?", cueEnglish: "Do you do that at home too?",
              nudge: "Say 전통이에요.", example: "우리 가족에게는 일요일에 같이 밥을 먹는 게 습관이에요"),
            p("ko-skill-cult-meaning", "That means Korean society values family and community", "그건 한국 사회가 가족과 공동체를 중요하게 생각한다는 뜻이에요", ["공동체를", "생각한다는"],
              tip: "-ㄴ/는다는 뜻이에요 means it means that. 중요하게 생각하다 means to value.", cue: "그게 무슨 뜻이에요?", cueEnglish: "What does that mean?",
              nudge: "Say 중요하게 생각한다는 뜻이에요.", example: "그건 사람들이 나눔을 중요하게 생각한다는 뜻이에요"),
            p("ko-skill-cult-us", "In the U.S., many people put food on their own plates", "미국에서는 각자 접시에 담아 먹는 경우가 많아요", ["미국에서는", "접시에"],
              tip: "-는 경우가 많아요 means it is often the case that. 각자 means each person.", cue: "다른 나라는 어때요?", cueEnglish: "What about other countries?",
              nudge: "Say 각자 접시에 담아 먹어요.", example: "일본에서는 각자 그릇에 담아 먹는 경우도 많아요")
          ],
          [
            b("ko-skill-cultural-q1", "한국 식사는 어떤 특징이 있어요?", "What is special about a Korean meal?", ["반찬을"], "한국에서는 식사할 때 반찬을 함께 나눠 먹어요",
              context: "Jiyeon sets several shared dishes on the table.", nudge: "Say people share side dishes.", rephrase: "반찬을 함께 나눠 먹어요.", example: "한국에서는 반찬을 함께 나눠 먹어요"),
            b("ko-skill-cultural-q2", "그게 무슨 뜻이에요?", "What does that mean?", ["공동체를"], "그건 한국 사회가 가족과 공동체를 중요하게 생각한다는 뜻이에요",
              context: "She asks you to interpret the custom.", nudge: "Say what it shows about values.", rephrase: "가족과 공동체를 중요하게 생각한다는 뜻이에요.", example: "그건 공동체를 중요하게 생각한다는 뜻이에요"),
            b("ko-skill-cultural-q3", "다른 나라는 어때요?", "What about other countries?", ["접시에"], "미국에서는 각자 접시에 담아 먹는 경우가 많아요",
              context: "She asks for a comparison.", nudge: "Compare with another country.", rephrase: "각자 접시에 담아 먹어요.", example: "미국에서는 각자 접시에 담아 먹는 경우가 많아요")
          ]),

        t("ko-skill-qa", "Answering follow-up questions", "🎙️",
          "Jiyeon asks follow-up questions about your research",
          "그 정보는 신문 기사에서 찾았어요. 숫자가 생각보다 높아서 놀랐어요. 출처는 전문가 인터뷰예요. 제 생각에는 문화도 시간이 지나면 변해요.",
          [
            p("ko-skill-qa-source", "I found that information in a newspaper article", "그 정보는 신문 기사에서 찾았어요", ["정보는", "기사에서"],
              tip: "에서 can mean from a source. 기사 is an article.", cue: "그 정보는 어디에서 찾았어요?", cueEnglish: "Where did you find that information?",
              nudge: "Say 신문 기사에서 찾았어요.", example: "그 자료는 인터넷 기사에서 찾았어요"),
            p("ko-skill-qa-surprise", "The number was higher than I thought, so I was surprised", "숫자가 생각보다 높아서 놀랐어요", ["숫자가", "놀랐어요"],
              tip: "생각보다 means than I thought. 높아서 gives the reason.", cue: "뭐가 가장 놀라웠어요?", cueEnglish: "What surprised you most?",
              nudge: "Say 생각보다 높아서.", example: "결과가 생각보다 낮아서 놀랐어요"),
            p("ko-skill-qa-interview", "The source is an expert interview", "출처는 전문가 인터뷰예요", ["출처는", "인터뷰예요"],
              tip: "출처 means source. 인터뷰 ends in a vowel, so use 예요.", cue: "출처가 뭐예요?", cueEnglish: "What is your source?",
              nudge: "Say 인터뷰예요.", example: "제 출처는 정부 보고서예요"),
            p("ko-skill-qa-culture", "I think culture also changes over time", "제 생각에는 문화도 시간이 지나면 변해요", ["생각에는", "변해요"],
              tip: "제 생각에는 means in my opinion. 시간이 지나면 means as time passes.", cue: "문화는 어떻다고 생각해요?", cueEnglish: "What do you think about culture?",
              nudge: "Say 제 생각에는.", example: "제 생각에는 언어도 시간이 지나면 변해요")
          ],
          [
            b("ko-skill-qa-q1", "그 정보는 어디에서 찾았어요?", "Where did you find that information?", ["기사에서"], "그 정보는 신문 기사에서 찾았어요",
              context: "Jiyeon taps the notes from your project.", nudge: "Say a newspaper article.", rephrase: "신문 기사에서 찾았어요.", example: "그 정보는 신문 기사에서 찾았어요"),
            b("ko-skill-qa-q2", "뭐가 가장 놀라웠어요?", "What surprised you most?", ["숫자가"], "숫자가 생각보다 높아서 놀랐어요",
              context: "She flips to a chart in your notes.", nudge: "Say the number was higher than you thought.", rephrase: "생각보다 높아서 놀랐어요.", example: "숫자가 생각보다 높아서 놀랐어요"),
            b("ko-skill-qa-q3", "출처가 뭐예요?", "What is your source?", ["인터뷰예요"], "출처는 전문가 인터뷰예요",
              context: "She wants to check your sources.", nudge: "Say an expert interview.", rephrase: "전문가 인터뷰예요.", example: "출처는 전문가 인터뷰예요")
          ]),

        t("ko-skill-talk", "A one-minute talk", "🎤",
          "Jiyeon asks you to present a topic you researched",
          "오늘은 중요한 주제에 대해 말씀드리려고 해요. 제 생각에는 음식이 가족을 하나로 만들어 줘요. 마지막으로, 한 가지 조언을 드리고 싶어요. 끝까지 들어 주셔서 감사합니다.",
          [
            p("ko-skill-talk-open", "Today I'd like to talk to you about an important topic", "오늘은 중요한 주제에 대해 말씀드리려고 해요", ["주제에", "말씀드리려고"],
              tip: "말씀드리다 is the humble form of 말하다, used toward an audience. -(으)려고 해요 means I plan to.", cue: "발표 주제가 뭐예요?", cueEnglish: "What is your presentation topic?",
              nudge: "Say 말씀드리려고 해요.", example: "오늘은 환경에 대해 말씀드리려고 해요"),
            p("ko-skill-talk-opinion", "I think food brings a family together", "제 생각에는 음식이 가족을 하나로 만들어 줘요", ["음식이", "하나로"],
              tip: "하나로 만들다 means to make into one, to unite.", cue: "그 주제에 대해 어떻게 생각해요?", cueEnglish: "What do you think about that topic?",
              nudge: "Say 제 생각에는.", example: "제 생각에는 음악이 사람들을 하나로 만들어 줘요"),
            p("ko-skill-talk-advice", "Lastly, I'd like to give you one piece of advice", "마지막으로, 한 가지 조언을 드리고 싶어요", ["마지막으로", "조언을"],
              tip: "드리고 싶어요 is the humble form of giving. 한 가지 means one thing.", cue: "마지막으로 하고 싶은 말이 있어요?", cueEnglish: "Is there anything you'd like to say at the end?",
              nudge: "Say 조언을 드리고 싶어요.", example: "마지막으로, 한 가지 부탁을 드리고 싶어요"),
            p("ko-skill-talk-thanks", "Thank you for listening to the end", "끝까지 들어 주셔서 감사합니다", ["끝까지", "감사합니다"],
              tip: "-아/어 주셔서 means thank you for doing something for me. 감사합니다 is formal thanks.", cue: "발표 잘 들었어요.", cueEnglish: "I enjoyed your presentation.",
              nudge: "Say 감사합니다.", example: "관심 가져 주셔서 감사합니다")
          ],
          [
            b("ko-skill-talk-q1", "발표 주제가 뭐예요?", "What is your presentation topic?", ["말씀드리려고"], "오늘은 중요한 주제에 대해 말씀드리려고 해요",
              context: "Jiyeon takes a seat as your audience.", nudge: "Open with 말씀드리려고 해요.", rephrase: "말씀드리려고 해요.", example: "오늘은 환경에 대해 말씀드리려고 해요"),
            b("ko-skill-talk-q2", "그 주제에 대해 어떻게 생각해요?", "What do you think about that topic?", ["하나로"], "제 생각에는 음식이 가족을 하나로 만들어 줘요",
              context: "She nods and asks for your view.", nudge: "Give your opinion with 제 생각에는.", rephrase: "음식이 가족을 하나로 만들어 줘요.", example: "제 생각에는 음식이 가족을 하나로 만들어 줘요"),
            b("ko-skill-talk-q3", "마지막으로 하고 싶은 말이 있어요?", "Is there anything you'd like to say at the end?", ["조언을"], "마지막으로, 한 가지 조언을 드리고 싶어요",
              context: "Your minute is almost up.", nudge: "Offer one piece of advice.", rephrase: "한 가지 조언을 드리고 싶어요.", example: "마지막으로, 한 가지 조언을 드리고 싶어요")
          ])
    ]

    /// Grammar lessons that sit in the later culture stage. The rest of the grammar lessons are community stage.
    static let lateGrammar: Set<String> = [
        "ko-gram-compare", "ko-gram-cond", "ko-gram-perfect",
        "ko-gram-relative", "ko-gram-subj", "ko-gram-passive"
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
