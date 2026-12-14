import Foundation

/// Korean curriculum: 22 scenes across 5 college stages (101–401) and all 7 AP thematic units.
/// Guide: Jiyeon (지연).
enum KoreanPath {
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
        // Cold-start Korean: three short lines only. Age / “nice to meet you” wait until the next chapter.
        t("ko-you", "Introducing yourself", "👋", unit: .foundation, stage: .survive, scene: "scene_cafe",
          situation: "Jiyeon greets you at the snack bar. Just hello, your name, and where you're from",
          tensePlain: "안녕하세요. 제 이름은…이에요. 외국에서 왔어요.",
          phrases: [
            p("ko-you-hello", "Hello", "안녕하세요", ["안녕하세요"],
              tip: "An-nyeong-ha-se-yo. The polite everyday hello — say it back when she greets you.",
              cue: "안녕하세요!", cueEnglish: "Hello!"),
            p("ko-you-name", "My name is…", "제 이름은…이에요", ["이름"],
              tip: "제 = my (formal). 이름 = name. Put your name right before 이에요 or 예요.",
              cue: "이름이 뭐예요?", cueEnglish: "What is your name?",
              nudge: "Start with 제 이름은…", example: "제 이름은 알렉스예요"),
            p("ko-you-from", "I came from abroad", "저는 외국에서 왔어요", ["외국", "왔어요"],
              tip: "외국 = abroad. 에서 = from. 왔어요 = came. 저는 외국에서 왔어요.",
              cue: "어디에서 왔어요?", cueEnglish: "Where did you come from?",
              nudge: "외국 = abroad. Place + 에서 왔어요.")
          ],
          beats: [
            PathBeat(id: "ko-you-q0", ask: "안녕하세요!", askEnglish: "Hello!", accept: ["안녕하세요"], coach: "안녕하세요",
                     storyContext: "", confirmsBack: true, sceneOverlay: "kw_cafe"),
            b("ko-you-q1", "이름이 뭐예요?", "What's your name?", ["이름", "이에요", "예요"], "제 이름은…이에요",
              nudge: "제 이름은 + your name.",
              rephrase: "제 이름은 [name]이에요/예요.",
              example: "제 이름은 샘이에요"),
            b("ko-you-q2", "어디에서 왔어요?", "Where are you from?", ["왔어요", "외국"], "저는 외국에서 왔어요",
              nudge: "저는 외국에서 왔어요.",
              rephrase: "저는 외국에서 왔어요.")
          ]),

        t("ko-feel", "How are you", "💬", unit: .foundation, stage: .survive, scene: "scene_terrace",
          situation: "Second morning — how you feel, then age if she asks",
          tensePlain: "저는 잘 지내요. 조금 피곤해요. 긴장돼요. 저는 스무 살이에요.",
          phrases: [
            p("ko-feel-ok", "I'm fine", "저는 아주 잘 지내요", ["잘", "지내요"],
              cue: "요즘 어때요?", cueEnglish: "How have you been?",
              nudge: "Use 잘 지내요."),
            p("ko-feel-tired", "I'm a bit tired", "저는 조금 피곤해요", ["피곤해요"],
              cue: "피곤해요?", cueEnglish: "Are you tired?",
              nudge: "피곤해요 = tired."),
            p("ko-feel-nerv", "I'm nervous today", "오늘 조금 긴장돼요", ["긴장돼요"],
              cue: "긴장돼요?", cueEnglish: "Are you nervous?",
              nudge: "긴장돼요 = nervous."),
            p("ko-feel-you", "How about you?", "지연 씨는 어떻게 지내요?", ["어떻게", "지내요"],
              cue: "저는 괜찮아요.", cueEnglish: "She said she's okay.",
              nudge: "Ask how she is doing."),
            p("ko-feel-age", "I'm twenty years old", "저는 스무 살이에요", ["스무", "살"],
              tip: "Age uses native Korean numbers (스무 = 20), not Sino. 살이에요 = years old. Swap 스무 for your age.",
              cue: "몇 살이에요?", cueEnglish: "How old are you?",
              nudge: "Number + 살이에요.",
              gloss: "저는 = I · 스무 = 20 · 살이에요 = years old"),
            p("ko-feel-meet", "Nice to meet you", "만나서 반가워요", ["반가워요"],
              tip: "Man-na-seo ban-ga-wo-yo. Met + glad — the warm reply when she tells you her name.",
              cue: "저는 지연이에요.", cueEnglish: "She told you her name.",
              nudge: "Say 만나서 반가워요.")
          ],
          beats: [
            b("ko-feel-q1", "오늘 기분이 어때요?", "How do you feel today?", ["지내요", "피곤해요", "긴장돼요"], "저는 아주 잘 지내요",
              context: "Morning sunlight warms the patio.",
              nudge: "Say how you feel today.",
              rephrase: "잘 지내요, 조금 피곤해요, or 긴장돼요."),
            b("ko-feel-q2", "어젯밤에 피곤했어요?", "Were you tired last night?", ["피곤", "지내요"], "저는 조금 피곤해요",
              context: "The flight left you jet-lagged.",
              nudge: "Answer with 피곤해요 or 잘 지내요.",
              rephrase: "조금 피곤해요."),
            b("ko-feel-q3", "첫날이라 긴장돼요?", "Are you nervous since it's day one?", ["긴장", "지내요"], "오늘 조금 긴장돼요",
              context: "Street signs around you are all in Hangul.",
              nudge: "Say whether you're nervous or doing fine.",
              rephrase: "네, 조금 긴장돼요."),
            b("ko-feel-q4", "몇 살이에요?", "How old are you?", ["살"], "저는 스무 살이에요",
              nudge: "Your age — number + 살이에요.",
              rephrase: "저는 스무 살이에요."),
            b("ko-feel-q5", "저는 지연이에요.", "I'm Jiyeon.", ["반가워요"], "만나서 반가워요",
              nudge: "Nice to meet you.",
              rephrase: "만나서 반가워요.")
          ]),

        t("ko-weather", "Weather", "🌤", unit: .foundation, stage: .survive, scene: "scene_plaza",
          situation: "Talking about clear skies, chilly air, or rain",
          tensePlain: "날씨가 맑아요. 추워요. 따뜻해요. 비가 와요.",
          phrases: [
            p("ko-wx-sun", "The weather is sunny", "오늘 날씨가 아주 맑아요", ["날씨", "맑아요"],
              cue: "오늘 날씨가 어때요?", cueEnglish: "How's the weather today?"),
            p("ko-wx-cold", "It's pretty cold", "바람이 불어서 추워요", ["추워요"],
              cue: "추워요?", cueEnglish: "Is it cold?"),
            p("ko-wx-warm", "It's nice and warm", "날씨가 정말 따뜻해요", ["따뜻해요"],
              cue: "따뜻해요?", cueEnglish: "Is it warm?"),
            p("ko-wx-rain", "It's raining outside", "밖에 비가 많이 와요", ["비", "와요"],
              cue: "비가 와요?", cueEnglish: "Is it raining?")
          ],
          beats: [
            b("ko-wx-q1", "오늘 날씨가 어때요?", "How's the weather today?", ["맑아요", "추워요", "따뜻해요", "와요"], "오늘 날씨가 아주 맑아요",
              context: "You step out of the snack bar together.",
              nudge: "Describe today's weather.",
              rephrase: "날씨가 맑아요, 추워요, or 비가 와요."),
            b("ko-wx-q2", "밖에 추워요, 따뜻해요?", "Is it cold or warm outside?", ["추워요", "따뜻해요"], "바람이 불어서 추워요",
              context: "Jiyeon zips her coat.",
              nudge: "Say if it's cold or warm.",
              rephrase: "추워요 or 따뜻해요."),
            b("ko-wx-q3", "지금 비가 와요?", "Is it raining now?", ["비", "와요", "맑아요"], "밖에 비가 많이 와요",
              context: "Drops hit the umbrella stand.",
              nudge: "Say it's raining or clear.",
              rephrase: "네, 비가 와요.")
          ]),

        t("ko-way", "Directions", "🧭", unit: .foundation, stage: .survive, scene: "scene_road",
          situation: "Finding the subway station and getting across town",
          tensePlain: "지하철역이 어디예요? 쭉 가세요. 오른쪽이에요. 버스를 타요.",
          phrases: [
            p("ko-way-where", "Where is the subway station?", "지하철역이 어디에 있어요?", ["지하철역", "어디"],
              cue: "어디를 찾고 있어요?", cueEnglish: "What place are you looking for?"),
            p("ko-way-straight", "Go straight ahead", "여기서 쭉 직진하세요", ["직진하세요"],
              cue: "어떻게 가야 해요?", cueEnglish: "How should I go?"),
            p("ko-way-right", "It's on the right side", "오른쪽 모퉁이에 있어요", ["오른쪽"],
              cue: "왼쪽이에요 오른쪽이에요?", cueEnglish: "Left or right?"),
            p("ko-way-bus", "I'll take the bus home", "집에 갈 때 버스를 타요", ["버스", "타요"],
              cue: "어떻게 돌아가요?", cueEnglish: "How are you going back?")
          ],
          beats: [
            b("ko-way-q1", "어디를 찾고 있어요?", "What are you looking for?", ["지하철역", "어디"], "지하철역이 어디에 있어요?",
              context: "Two busy avenues cross ahead.",
              nudge: "Ask where the subway station is.",
              rephrase: "지하철역이 어디에 있어요?"),
            b("ko-way-q2", "왼쪽이에요, 오른쪽이에요?", "Left or right?", ["오른쪽", "직진"], "오른쪽 모퉁이에 있어요",
              context: "Jiyeon checks your orientation.",
              nudge: "Say right or straight ahead.",
              rephrase: "오른쪽이에요 or 직진하세요."),
            b("ko-way-q3", "버스를 탈 거예요?", "Will you take the bus?", ["버스", "타요"], "집에 갈 때 버스를 타요",
              context: "A green city bus approaches the curb.",
              nudge: "Say you take the bus.",
              rephrase: "네, 버스를 타요.")
          ]),

        // MARK: - Stage 2 · 102 Daily life
        t("ko-home", "Home & shelter", "🏠", unit: .foundation, stage: .dailyLife, scene: "home_room",
          situation: "Settling into a small rented room of your own",
          tensePlain: "여기가 제 방이에요. 조용한 곳이 필요해요. 창문이 열려 있어요.",
          phrases: [
            p("ko-home-room", "This is my small room", "여기가 제 작은 방이에요", ["제", "방"],
              cue: "어디에 살고 있어요?", cueEnglish: "Where are you living?"),
            p("ko-home-need", "I need a quiet place", "조용한 공간이 필요해요", ["조용한", "필요해요"],
              cue: "뭐가 필요해요?", cueEnglish: "What do you need?"),
            p("ko-home-win", "The window is wide open", "방 창문이 활짝 열려 있어요", ["창문", "열려"],
              cue: "방 안이 답답하지 않아요?", cueEnglish: "Isn't it stuffy inside?"),
            p("ko-home-peace", "I feel comfortable here", "여기에 있으면 마음이 편해요", ["마음", "편해요"],
              cue: "새 방이 어때요?", cueEnglish: "How do you feel in your new room?")
          ],
          beats: [
            b("ko-home-q1", "새로 구한 방이 어때요?", "How is the new room you found?", ["방", "편해요"], "여기가 제 작은 방이에요",
              context: "Jiyeon brings housewarming rice cakes.",
              nudge: "Show your room or say you feel comfortable.",
              rephrase: "여기가 제 작은 방이에요."),
            b("ko-home-q2", "집에 더 필요한 게 있어요?", "Do you need anything else for home?", ["필요해요", "조용한"], "조용한 공간이 필요해요",
              context: "Suitcases still sit by the wall.",
              nudge: "Say what you need using 필요해요.",
              rephrase: "조용한 공간이 필요해요."),
            b("ko-home-q3", "여기 지내보니까 편해요?", "Is it comfortable living here?", ["마음", "편해요", "창문"], "여기에 있으면 마음이 편해요",
              context: "Evening breeze floats through the window.",
              nudge: "Say your mind feels at ease here.",
              rephrase: "네, 마음이 편해요.")
          ]),

        t("ko-work", "Work and study", "💼", unit: .foundation, stage: .dailyLife, scene: "scene_cafe",
          situation: "Talking about work, study, and daily routines",
          tensePlain: "회사에서 일해요. 한국어를 공부해요. 일하면서 공부해요. 무슨 일 하세요?",
          phrases: [
            p("ko-work-work", "I work at an office", "저는 작은 회사에서 일해요", ["회사", "일해요"],
              cue: "무슨 일을 해요?", cueEnglish: "What work do you do?"),
            p("ko-work-study", "I study Korean every day", "매일 한국어를 열심히 공부해요", ["한국어", "공부해요"],
              cue: "요즘 뭘 공부해요?", cueEnglish: "What do you study lately?"),
            p("ko-work-both", "I work and study together", "낮에 일하고 밤에 공부해요", ["일하고", "공부해요"],
              cue: "일해요, 공부해요?", cueEnglish: "Do you work or study?"),
            p("ko-work-what", "What kind of work do you do?", "지연 씨는 무슨 일 해요?", ["무슨", "일"],
              cueEnglish: "Ask what Jiyeon does.")
          ],
          beats: [
            b("ko-work-q1", "평일에 주로 뭐 해요?", "What do you mostly do on weekdays?", ["일해요", "공부해요", "일하고"], "저는 작은 회사에서 일해요",
              context: "Jiyeon pours iced americano across the table.",
              nudge: "Say you work, study, or both.",
              rephrase: "회사에서 일해요 or 한국어를 공부해요."),
            b("ko-work-q2", "일하고 공부도 같이 해요?", "Do you both work and study?", ["일하고", "공부해요"], "낮에 일하고 밤에 공부해요",
              context: "She glances at your Korean flashcards.",
              nudge: "Mention doing both work and study.",
              rephrase: "네, 낮에 일하고 밤에 공부해요."),
            b("ko-work-q3", "제 직업도 궁금하지 않아요?", "Aren't you curious about my job too?", ["무슨", "일"], "지연 씨는 무슨 일 해요?",
              context: "She leans back smiling.",
              nudge: "Ask what work she does.",
              rephrase: "지연 씨는 무슨 일 해요?")
          ]),

        t("ko-past", "Yesterday", "📖", unit: .foundation, stage: .dailyLife, scene: "scene_terrace",
          situation: "Sharing what you did yesterday using past tense",
          tensePlain: "어제 일을 했어요. 많이 피곤했어요. 공원에 갔어요. 좋은 하루였어요.",
          phrases: [
            p("ko-past-work", "Yesterday I worked all day", "어제 하루 종일 일했어요", ["어제", "일했어요"],
              tip: "Past tense adds -았어요 / -었어요 / 했어요.", cue: "어제 뭐 했어요?", cueEnglish: "What did you do yesterday?"),
            p("ko-past-tired", "I was really tired last night", "어젯밤에 정말 많이 피곤했어요", ["피곤했어요"],
              cue: "어젯밤에 괜찮았어요?", cueEnglish: "Were you okay last night?"),
            p("ko-past-park", "I walked to the park", "산책하러 공원에 갔어요", ["공원", "갔어요"],
              cue: "어디에 갔어요?", cueEnglish: "Where did you go?"),
            p("ko-past-good", "It was a good day", "전체적으로 좋은 하루였어요", ["좋은", "하루"],
              cue: "어제 어땠어요?", cueEnglish: "How was yesterday?")
          ],
          beats: [
            b("ko-past-q1", "어제 하루 뭐 했어요?", "What did you do yesterday?", ["일했어요", "갔어요", "공원"], "어제 하루 종일 일했어요",
              context: "Morning coffee on the terrace.",
              nudge: "Use past tense -었어요 / 갔어요.",
              rephrase: "어제 일했어요 or 공원에 갔어요."),
            b("ko-past-q2", "저녁에는 피곤하지 않았어요?", "Weren't you tired in the evening?", ["피곤했어요"], "어젯밤에 정말 많이 피곤했어요",
              context: "It looked like a busy day.",
              nudge: "Say you were tired using past tense.",
              rephrase: "네, 많이 피곤했어요."),
            b("ko-past-q3", "그래도 어제 하루 좋았어요?", "Still, was yesterday a good day?", ["좋은", "하루"], "전체적으로 좋은 하루였어요",
              context: "She waits to hear the verdict.",
              nudge: "Say it was a good day.",
              rephrase: "네, 좋은 하루였어요.")
          ]),

        t("ko-family", "Family", "🏡", unit: .families, stage: .dailyLife, scene: "scene_cabin",
          situation: "Showing family photos and talking about home",
          tensePlain: "동생이 둘 있어요. 부모님은 멀리 사세요. 가족이 많이 보고 싶어요.",
          phrases: [
            p("ko-fam-sib", "I have two siblings", "저는 형제가 두 명 있어요", ["형제", "있어요"],
              cue: "형제나 자매가 있어요?", cueEnglish: "Do you have siblings?"),
            p("ko-fam-par", "My parents live far away", "부모님은 아주 멀리 사세요", ["부모님", "멀리"],
              cue: "부모님은 어디 사세요?", cueEnglish: "Where do your parents live?"),
            p("ko-fam-mom", "I call my mom often", "어머니께 자주 전화해요", ["어머니", "전화해요"],
              cue: "어머니랑 자주 연락해요?", cueEnglish: "Do you contact mom often?"),
            p("ko-fam-miss", "I miss my family a lot", "가족이 정말 많이 보고 싶어요", ["가족", "보고"],
              cue: "가족이 보고 싶어요?", cueEnglish: "Do you miss your family?")
          ],
          beats: [
            b("ko-fam-q1", "가족 중에 형제나 자매 있어요?", "Do you have brothers or sisters?", ["형제", "있어요"], "저는 형제가 두 명 있어요",
              context: "Looking through family photos together.",
              nudge: "Say how many siblings you have.",
              rephrase: "저는 형제가 두 명 있어요."),
            b("ko-fam-q2", "부모님은 어디에 사세요?", "Where do your parents live?", ["부모님", "멀리"], "부모님은 아주 멀리 사세요",
              context: "Jiyeon nods softly.",
              nudge: "Say your parents live far away.",
              rephrase: "부모님은 멀리 사세요."),
            b("ko-fam-q3", "요즘 가족이 많이 보고 싶겠어요", "You must miss your family lately", ["가족", "보고", "어머니"], "가족이 정말 많이 보고 싶어요",
              context: "The café turns quiet for a beat.",
              nudge: "Say you miss your family.",
              rephrase: "네, 가족이 많이 보고 싶어요.")
          ]),

        t("ko-friends", "Friends and plans", "🎉", unit: .contemporary, stage: .dailyLife, scene: "scene_plaza",
          situation: "Making weekend plans with new friends",
          tensePlain: "여기에 좋은 친구들이 있어요. 요리하는 걸 좋아해요. 오늘 저녁에 만나요.",
          phrases: [
            p("ko-fr-friends", "I have good friends here", "여기에 좋은 친구들이 있어요", ["좋은", "친구"],
              cue: "여기 친구 사귀었어요?", cueEnglish: "Have you made friends here?"),
            p("ko-fr-like", "I love reading and cooking", "책 읽고 요리하는 걸 좋아해요", ["요리", "좋아해요"],
              cue: "취미가 뭐예요?", cueEnglish: "What are your hobbies?"),
            p("ko-fr-wknd", "On weekends I rest calmly", "주말에는 집에서 푹 쉬어요", ["주말", "쉬어요"],
              cue: "주말에 보통 뭐 해요?", cueEnglish: "What do you usually do weekends?"),
            p("ko-fr-tonight", "Let's meet up tonight", "오늘 밤에 같이 나가서 놀아요", ["오늘", "놀아요"],
              cue: "오늘 저녁에 시간 돼요?", cueEnglish: "Are you free tonight?")
          ],
          beats: [
            b("ko-fr-q1", "여기에서 좋은 친구 만났어요?", "Have you met good friends here?", ["친구"], "여기에 좋은 친구들이 있어요",
              context: "Friday evening lights glow along the street.",
              nudge: "Mention good friends here.",
              rephrase: "네, 좋은 친구들이 있어요."),
            b("ko-fr-q2", "주말에 주로 뭘 하면서 보내요?", "What do you mainly do on weekends?", ["요리", "좋아해요", "주말", "쉬어요"], "주말에는 집에서 푹 쉬어요",
              context: "Jiyeon asks what you enjoy.",
              nudge: "Say you cook/read or rest on weekends.",
              rephrase: "주말에는 푹 쉬어요 or 요리하는 걸 좋아해요."),
            b("ko-fr-q3", "오늘 밤에 다 같이 만날래요?", "Want to meet up together tonight?", ["오늘", "놀아요"], "오늘 밤에 같이 나가서 놀아요",
              context: "Friends wave from the corner restaurant.",
              nudge: "Agree to go out tonight.",
              rephrase: "좋아요, 오늘 밤에 같이 나가요.")
          ]),

        // MARK: - Stage 3 · 201 Community & Identity
        t("ko-city", "Town or city", "🏙️", unit: .families, stage: .community, scene: "scene_plaza",
          situation: "Comparing fast city rhythm with a quiet neighborhood",
          tensePlain: "대도시는 바쁘고 시끄러워요. 우리 동네는 조용해요. 이웃끼리 다 알아요.",
          phrases: [
            p("ko-city-big", "Big cities feel noisy", "큰 도시는 항상 바쁘고 시끄러워요", ["도시", "시끄러워요"],
              cue: "대도시 생활 어때요?", cueEnglish: "How's life in big cities?"),
            p("ko-city-quiet", "My hometown is peaceful", "제 고향 마을은 아주 조용해요", ["고향", "조용해요"],
              cue: "고향은 어떤 곳이에요?", cueEnglish: "What's your hometown like?"),
            p("ko-city-know", "Neighbors all know each other", "여기 이웃들이 서로 다 알아요", ["이웃", "알아요"],
              cue: "동네 분위기가 어때요?", cueEnglish: "What's the neighborhood vibe?"),
            p("ko-city-sub", "The subway is fast and clean", "지하철이 빠르고 정말 편리해요", ["지하철", "편리해요"],
              cue: "교통은 어때요?", cueEnglish: "How's transit?")
          ],
          beats: [
            b("ko-city-q1", "큰 도시하고 고향 중에 뭐가 달라요?", "What differs between big city and hometown?", ["조용해요", "도시", "시끄러워요"], "제 고향 마을은 아주 조용해요",
              context: "Neon signs hum above a narrow alley.",
              nudge: "Contrast noisy big city and quiet hometown.",
              rephrase: "제 고향은 아주 조용해요."),
            b("ko-city-q2", "이 동네 사람들이 서로 잘 알아요?", "Do neighbors know each other here?", ["이웃", "알아요"], "여기 이웃들이 서로 다 알아요",
              context: "The fruit vendor waves as you walk by.",
              nudge: "Say neighbors know each other.",
              rephrase: "네, 이웃들이 서로 다 알아요."),
            b("ko-city-q3", "출퇴근할 때 교통은 어때요?", "How is transit during commute?", ["지하철", "편리해요"], "지하철이 빠르고 정말 편리해요",
              context: "Subway stairs lead down at the corner.",
              nudge: "Say the subway is convenient.",
              rephrase: "지하철이 빠르고 편리해요.")
          ]),

        t("ko-childhood", "Growing up", "🧸", unit: .families, stage: .community, scene: "scene_cabin",
          situation: "Childhood memories, grandma's cooking, and summer days",
          tensePlain: "어렸을 때 밖에서 놀았어요. 할머니가 국을 끓여 주셨어요. 정말 행복했어요.",
          phrases: [
            p("ko-ch-young", "When young I played outside", "어렸을 때 매일 밖에서 놀았어요", ["어렸을", "놀았어요"],
              cue: "어렸을 때 뭐 하고 놀았어요?", cueEnglish: "What did you play as a kid?"),
            p("ko-ch-grandma", "Grandma always made warm soup", "할머니가 늘 따뜻한 국을 끓여 주셨어요", ["할머니", "국"],
              cue: "어릴 때 누가 요리해 줬어요?", cueEnglish: "Who cooked for you growing up?"),
            p("ko-ch-summer", "Every summer we rode bikes", "여름마다 친구들과 자전거를 탔어요", ["여름", "자전거"],
              cue: "여름 방학엔 뭐 했어요?", cueEnglish: "What did you do in summer?"),
            p("ko-ch-happy", "We were happy back then", "작은 것에도 정말 행복했어요", ["정말", "행복했어요"],
              cue: "어린 시절이 어땠어요?", cueEnglish: "How was childhood?")
          ],
          beats: [
            b("ko-ch-q1", "어렸을 때 보통 어디서 놀았어요?", "Where did you usually play as a kid?", ["어렸을", "놀았어요", "자전거"], "어렸을 때 매일 밖에서 놀았어요",
              context: "Warm soup steams on the stove.",
              nudge: "Say you played outside when young.",
              rephrase: "어렸을 때 밖에서 놀았어요."),
            b("ko-ch-q2", "어릴 때 누가 음식을 해 주셨어요?", "Who cooked food when you were young?", ["할머니", "국"], "할머니가 늘 따뜻한 국을 끓여 주셨어요",
              context: "Jiyeon ladles broth into two bowls.",
              nudge: "Mention grandma making soup.",
              rephrase: "할머니가 국을 끓여 주셨어요."),
            b("ko-ch-q3", "그 시절을 생각하면 어때요?", "How does thinking of back then feel?", ["행복했어요"], "작은 것에도 정말 행복했어요",
              context: "Evening light fills the small kitchen.",
              nudge: "Say you were really happy.",
              rephrase: "정말 행복했어요.")
          ]),

        t("ko-community", "Helping out", "🤝", unit: .families, stage: .community, scene: "scene_stall",
          situation: "Volunteering in the neighborhood and teaching kids",
          tensePlain: "동네 봉사를 해요. 함께 공원을 청소해요. 같이 하면 더 힘이나요.",
          phrases: [
            p("ko-com-help", "I volunteer in our neighborhood", "주말마다 동네 봉사활동을 해요", ["동네", "봉사활동"],
              cue: "동네에서 어떤 일을 해요?", cueEnglish: "How do you pitch in?"),
            p("ko-com-park", "We clean the park together", "이웃들과 함께 공원을 청소해요", ["공원", "청소해요"],
              cue: "토요일 아침에 뭐 해요?", cueEnglish: "What do you do Saturday morning?"),
            p("ko-com-kids", "I read books to local kids", "아이들에게 동화책을 읽어 줘요", ["아이들", "읽어"],
              cue: "도서관에서 뭘 도와줘요?", cueEnglish: "How do you help at the library?"),
            p("ko-com-tog", "Together we grow stronger", "서로 도우면 우리 동네가 따뜻해져요", ["도우면", "따뜻해져요"],
              cue: "봉사가 왜 중요해요?", cueEnglish: "Why does volunteering matter?")
          ],
          beats: [
            b("ko-com-q1", "이번 토요일에 동네에서 뭘 도와요?", "What are you helping with Saturday?", ["봉사", "공원", "청소해요"], "이웃들과 함께 공원을 청소해요",
              context: "Volunteers gather at the neighborhood center.",
              nudge: "Mention volunteering or cleaning the park.",
              rephrase: "동네 봉사활동을 해요 or 공원을 청소해요."),
            b("ko-com-q2", "어린이 도서관에서는 뭐 해요?", "What do you do at the kids' library?", ["아이들", "읽어"], "아이들에게 동화책을 읽어 줘요",
              context: "Children wave from the reading corner.",
              nudge: "Say you read stories to kids.",
              rephrase: "아이들에게 동화책을 읽어 줘요."),
            b("ko-com-q3", "힘들지 않아요? 왜 계속해요?", "Isn't it tiring? Why keep doing it?", ["도우면", "따뜻해져요"], "서로 도우면 우리 동네가 따뜻해져요",
              context: "Neighbors share warm rice tea afterwards.",
              nudge: "Say helping each other warms the neighborhood.",
              rephrase: "서로 도우면 동네가 따뜻해져요.")
          ]),

        t("ko-roots", "Where you're from", "🕊️", unit: .identities, stage: .community, scene: "loc_church",
          situation: "Home languages, roots, and building bridges",
          tensePlain: "집에서 두 언어를 써요. 제 뿌리가 자랑스러워요. 언어가 우리를 이어 줘요.",
          phrases: [
            p("ko-roots-lang", "At home we speak two languages", "집에서는 두 가지 언어를 함께 써요", ["언어", "써요"],
              cue: "집에서 어떤 말 써요?", cueEnglish: "What language do you use at home?"),
            p("ko-roots-proud", "I am proud of my roots", "저는 제 뿌리와 가족이 자랑스러워요", ["뿌리", "자랑스러워요"],
              cue: "고향 문화를 어떻게 생각해요?", cueEnglish: "How do you feel about your heritage?"),
            p("ko-roots-two", "My identity holds two worlds", "제 정체성에는 두 문화가 담겨 있어요", ["정체성", "문화"],
              cue: "두 문화 사이에서 어떤 느낌이에요?", cueEnglish: "How does living between two cultures feel?"),
            p("ko-roots-link", "This language brings us closer", "한국어가 사람과 사람을 이어 줘요", ["이어", "줘요"],
              cue: "왜 한국어를 배워요?", cueEnglish: "Why learn Korean?")
          ],
          beats: [
            b("ko-roots-q1", "어릴 때 집에서 무슨 언어를 썼어요?", "What languages did your family speak at home?", ["언어", "써요"], "집에서는 두 가지 언어를 함께 써요",
              context: "Quiet stone courtyard at dusk.",
              nudge: "Say you use two languages at home.",
              rephrase: "집에서는 두 가지 언어를 써요."),
            b("ko-roots-q2", "본인의 뿌리에 대해 어떻게 생각해요?", "How do you feel about your roots?", ["뿌리", "자랑스러워요", "정체성"], "저는 제 뿌리와 가족이 자랑스러워요",
              context: "Jiyeon listens intently.",
              nudge: "Say you're proud of your roots.",
              rephrase: "제 뿌리가 자랑스러워요."),
            b("ko-roots-q3", "한국어가 삶에 어떤 의미예요?", "What does Korean mean in your life?", ["이어", "줘요"], "한국어가 사람과 사람을 이어 줘요",
              context: "You sit together sharing tea.",
              nudge: "Say Korean connects people.",
              rephrase: "한국어가 사람들을 이어 줘요.")
          ]),

        t("ko-holidays", "Holidays & customs", "🏮", unit: .identities, stage: .community, scene: "scene_sunset",
          situation: "Holiday gatherings, special food, and family stories",
          tensePlain: "온 가족이 다 모여요. 특별한 음식을 만들어요. 전통을 소중히 지켜요.",
          phrases: [
            p("ko-hol-gather", "The whole family gathers together", "명절에는 온 가족이 한자리에 모여요", ["가족", "모여요"],
              cue: "명절을 어떻게 보내요?", cueEnglish: "How do you spend holidays?"),
            p("ko-hol-food", "We cook a special holiday meal", "다 같이 특별한 명절 음식을 만들어요", ["특별한", "음식"],
              cue: "무슨 음식을 준비해요?", cueEnglish: "What food do you prepare?"),
            p("ko-hol-trad", "We keep family traditions alive", "오래된 가족 전통을 소중히 지켜요", ["전통", "지켜요"],
              cue: "왜 전통을 계속 이어가요?", cueEnglish: "Why keep traditions going?"),
            p("ko-hol-story", "Elders share old memories", "어른들이 재미있는 옛날 이야기를 해 주세요", ["옛날", "이야기"],
              cue: "식사 후엔 뭘 해요?", cueEnglish: "What do you do after eating?")
          ],
          beats: [
            b("ko-hol-q1", "큰 명절에 가족들이 다 만나요?", "Does your whole family meet on big holidays?", ["가족", "모여요"], "명절에는 온 가족이 한자리에 모여요",
              context: "Paper lanterns glow along the riverwalk.",
              nudge: "Say the whole family gathers.",
              rephrase: "네, 온 가족이 한자리에 모여요."),
            b("ko-hol-q2", "그날 무슨 음식을 같이 만들어요?", "What food do you make together that day?", ["특별한", "음식"], "다 같이 특별한 명절 음식을 만들어요",
              context: "Savory pancakes sizzle at a street stall.",
              nudge: "Mention making special holiday food.",
              rephrase: "특별한 음식을 만들어요."),
            b("ko-hol-q3", "전통을 지키는 게 왜 중요할까요?", "Why is keeping traditions important?", ["전통", "지켜요", "이야기"], "오래된 가족 전통을 소중히 지켜요",
              context: "Sunset shines across the water.",
              nudge: "Say you treasure and keep traditions.",
              rephrase: "가족 전통을 소중히 지켜요.")
          ]),

        t("ko-register", "Polite vs casual", "🎩", unit: .identities, stage: .community, scene: "scene_cafe",
          situation: "Honoring elders with 존댓말 vs relaxing into 반말 with close friends",
          tensePlain: "실례지만 여쭤봐도 될까요? 편하게 말 놓으세요. 예의는 마음을 열어요.",
          phrases: [
            p("ko-reg-ask", "Excuse me, may I ask something?", "실례지만 하나만 여쭤봐도 될까요?", ["실례지만", "여쭤"],
              tip: "여쭤보다 is the honorific verb for asking an elder.", cue: "어른께 어떻게 물어봐요?", cueEnglish: "How do you ask an elder?"),
            p("ko-reg-wait", "Excuse me, just one moment", "죄송한데 잠시만 기다려 주세요", ["잠시만", "주세요"],
              cue: "정중하게 부탁할 때 뭐라고 해요?", cueEnglish: "How do you ask politely?"),
            p("ko-reg-cas", "With close friends we speak casually", "친한 친구 사이에는 편하게 반말을 써요", ["친구", "반말"],
              cue: "친구들끼리는 무슨 말을 써요?", cueEnglish: "What speech do close friends use?"),
            p("ko-reg-warm", "Respectful words build trust", "정중한 말투가 서로의 믿음을 쌓아요", ["정중한", "믿음"],
              cue: "높임말이 왜 중요해요?", cueEnglish: "Why does polite speech matter?")
          ],
          beats: [
            b("ko-reg-q1", "처음 뵙는 어르신께 길을 어떻게 물어요?", "How do you ask an unfamiliar elder for directions?", ["실례지만", "여쭤", "주세요"], "실례지만 하나만 여쭤봐도 될까요?",
              context: "An older bookseller stands by the doorway.",
              nudge: "Use honorific 실례지만… 여쭤봐도 될까요?",
              rephrase: "실례지만 여쭤봐도 될까요?"),
            b("ko-reg-q2", "가까운 친구한테도 존댓말을 써요?", "Do you use formal speech with close friends too?", ["친구", "반말"], "친한 친구 사이에는 편하게 반말을 써요",
              context: "Jiyeon laughs over iced tea.",
              nudge: "Say friends use casual 반말.",
              rephrase: "친한 친구끼리는 반말을 써요."),
            b("ko-reg-q3", "왜 상황에 맞게 말투를 바꿔요?", "Why adjust speech level to the situation?", ["정중한", "믿음"], "정중한 말투가 서로의 믿음을 쌓아요",
              context: "The bookseller smiles warmly after your greeting.",
              nudge: "Say respectful tone builds trust.",
              rephrase: "정중한 말투가 믿음을 쌓아요.")
          ]),

        // MARK: - Stage 4 · 301 Ideas & Culture
        t("ko-art", "Art & music", "🎨", unit: .beauty, stage: .culture, scene: "scene_plaza",
          situation: "Street murals, moving songs, and art in daily life",
          tensePlain: "이 노래가 마음을 울려요. 예술은 이야기를 담아요. 음악이 세대를 이어 줘요.",
          phrases: [
            p("ko-art-song", "This song really moves me", "이 노래를 들으면 마음이 뭉클해요", ["노래", "마음"],
              cue: "이 음악 들으니까 어때요?", cueEnglish: "How does this song make you feel?"),
            p("ko-art-story", "Art captures real human stories", "좋은 예술에는 살아 있는 이야기가 있어요", ["예술", "이야기"],
              cue: "저 벽화가 뭘 말해요?", cueEnglish: "What does that mural say?"),
            p("ko-art-gal", "I enjoy visiting quiet galleries", "작고 조용한 전시회를 자주 구경해요", ["전시회", "구경해요"],
              cue: "미술관에 자주 가요?", cueEnglish: "Do you visit galleries often?"),
            p("ko-art-gen", "Music connects every generation", "좋은 음악은 세대와 세대를 이어 줘요", ["음악", "세대"],
              cue: "음악의 힘이 뭐예요?", cueEnglish: "What's the power of music?")
          ],
          beats: [
            b("ko-art-q1", "이 벽화에서 뭐가 가장 인상 깊어요?", "What strikes you most in this mural?", ["예술", "이야기", "전시회"], "좋은 예술에는 살아 있는 이야기가 있어요",
              context: "Painted alley walls tell neighborhood history.",
              nudge: "Say good art holds living stories.",
              rephrase: "예술에는 이야기가 있어요."),
            b("ko-art-q2", "방금 들린 노래 어땠어요?", "How was that song just now?", ["노래", "마음"], "이 노래를 들으면 마음이 뭉클해요",
              context: "Acoustic strings echo in the courtyard.",
              nudge: "Say the song touches your heart.",
              rephrase: "이 노래를 들으면 마음이 뭉클해요."),
            b("ko-art-q3", "예술과 음악이 왜 필요하다고 봐요?", "Why do we need art and music?", ["음악", "세대"], "좋은 음악은 세대와 세대를 이어 줘요",
              context: "Grandparents and students clap along.",
              nudge: "Say music connects generations.",
              rephrase: "음악은 세대를 이어 줘요.")
          ]),

        t("ko-design", "Buildings & style", "🏛️", unit: .beauty, stage: .culture, scene: "loc_church",
          situation: "Traditional hanok roofs beside glass skyscrapers",
          tensePlain: "옛 건물은 깊은 멋이 있어요. 현대 디자인은 실용적이에요. 옛것과 새것이 어울려요.",
          phrases: [
            p("ko-des-old", "Old wooden houses have quiet beauty", "오래된 한옥에는 고요한 멋이 있어요", ["한옥", "멋"],
              cue: "전통 건물이 좋아요?", cueEnglish: "Do you like traditional buildings?"),
            p("ko-des-mod", "Modern buildings save energy", "현대 건축은 공간과 에너지를 아껴 줘요", ["건축", "에너지"],
              cue: "현대 건물의 장점이 뭐예요?", cueEnglish: "What's good about modern buildings?"),
            p("ko-des-style", "Personal style reflects who we are", "옷차림에는 그 사람의 개성이 드러나요", ["옷차림", "개성"],
              cue: "패션이 성격을 보여 주나요?", cueEnglish: "Does clothing show personality?"),
            p("ko-des-mix", "Old and new blend naturally", "옛날과 현대가 자연스럽게 잘 어울려요", ["현대", "어울려요"],
              cue: "두 모습이 어울려 보여요?", cueEnglish: "Do the two styles fit?")
          ],
          beats: [
            b("ko-des-q1", "전통 한옥 거리를 걸으면 어때요?", "How is walking past traditional hanok houses?", ["한옥", "멋"], "오래된 한옥에는 고요한 멋이 있어요",
              context: "Curved tiled roofs sit below glass towers.",
              nudge: "Mention traditional beauty or character.",
              rephrase: "오래된 한옥에는 멋이 있어요."),
            b("ko-des-q2", "빌딩하고 한옥이 나란히 있으면 어때요?", "How do towers and hanok look side by side?", ["현대", "어울려요", "건축"], "옛날과 현대가 자연스럽게 잘 어울려요",
              context: "Jiyeon points toward the skyline.",
              nudge: "Say old and modern fit naturally together.",
              rephrase: "옛날과 현대가 잘 어울려요."),
            b("ko-des-q3", "평소 스타일도 그런 생각을 담나요?", "Does everyday style reflect who we are too?", ["옷차림", "개성"], "옷차림에는 그 사람의 개성이 드러나요",
              context: "Passing design boutiques along the lane.",
              nudge: "Say clothing reveals individuality.",
              rephrase: "옷차림에는 개성이 드러나요.")
          ]),

        t("ko-tech", "Phones & technology", "📱", unit: .science, stage: .culture, scene: "scene_cafe",
          situation: "Appreciating convenience while protecting real presence",
          tensePlain: "스마트폰은 정말 편리해요. 하지만 알림이 집중을 깨요. 직접 만나는 게 좋아요.",
          phrases: [
            p("ko-tech-use", "Smartphones make daily tasks easy", "스마트폰 덕분에 일상생활이 아주 편해요", ["스마트폰", "편해요"],
              cue: "휴대폰이 많이 편해요?", cueEnglish: "Is your phone convenient?"),
            p("ko-tech-dist", "Too many notifications break focus", "계속 울리는 알림이 집중력을 깨뜨려요", ["알림", "집중력"],
              cue: "단점은 뭐라고 생각해요?", cueEnglish: "What's the downside?"),
            p("ko-tech-meal", "I put my phone away at meals", "밥 먹을 때는 휴대폰을 가방에 넣어요", ["밥", "휴대폰"],
              cue: "식사할 때는 어떻게 해요?", cueEnglish: "What do you do at mealtime?"),
            p("ko-tech-talk", "Face-to-face talk feels real", "역시 얼굴을 보고 대화하는 게 최고예요", ["얼굴", "대화"],
              cue: "메시지가 나아요, 만남이 나아요?", cueEnglish: "Texts or meeting up?")
          ],
          beats: [
            b("ko-tech-q1", "생활할 때 스마트폰이 큰 도움이 돼요?", "Does your smartphone help much day to day?", ["스마트폰", "편해요"], "스마트폰 덕분에 일상생활이 아주 편해요",
              context: "Jiyeon checks a transit app, then locks her screen.",
              nudge: "Say it makes daily life convenient.",
              rephrase: "스마트폰 덕분에 아주 편해요."),
            b("ko-tech-q2", "그런데 언제 휴대폰이 방해돼요?", "When does the phone get in the way?", ["알림", "집중력", "휴대폰"], "계속 울리는 알림이 집중력을 깨뜨려요",
              context: "Notifications buzz across the café.",
              nudge: "Mention constant alerts breaking focus.",
              rephrase: "알림이 집중력을 깨뜨려요."),
            b("ko-tech-q3", "문자하고 직접 만나는 게 많이 달라요?", "Is texting very different from meeting?", ["얼굴", "대화"], "역시 얼굴을 보고 대화하는 게 최고예요",
              context: "She pours another cup of tea.",
              nudge: "Say talking face to face is best.",
              rephrase: "얼굴을 보고 대화하는 게 최고예요.")
          ]),

        t("ko-science", "Science & health", "🔬", unit: .science, stage: .culture, scene: "loc_classroom",
          situation: "Reading health findings and checking sources critically",
          tensePlain: "연구자들이 새 사실을 찾았어요. 충분한 수면이 건강을 지켜요. 출처를 확인해요.",
          phrases: [
            p("ko-sci-found", "Researchers found clear results", "연구자들이 아주 흥미로운 결과를 찾았어요", ["연구자", "결과"],
              cue: "기사에서 뭘 읽었어요?", cueEnglish: "What did you read in the article?"),
            p("ko-sci-sleep", "Good sleep protects our health", "충분한 수면이 우리 건강을 지켜 줘요", ["수면", "건강"],
              cue: "건강을 지키려면 뭐가 중요해요?", cueEnglish: "What keeps us healthy?"),
            p("ko-sci-check", "We need to check reliable sources", "정보를 믿기 전에 출처를 꼭 확인해요", ["출처", "확인해요"],
              cue: "뉴스를 다 그대로 믿어요?", cueEnglish: "Do you trust every news clip?"),
            p("ko-sci-tool", "Science helps when used wisely", "과학 기술은 잘 쓰면 훌륭한 도구예요", ["과학", "도구"],
              cue: "과학 발전이 도움이 되나요?", cueEnglish: "Does scientific progress help?")
          ],
          beats: [
            b("ko-sci-q1", "오늘 아침 기사에서 어떤 연구를 봤어요?", "What study did you see in today's article?", ["연구자", "결과"], "연구자들이 아주 흥미로운 결과를 찾았어요",
              context: "Newspaper open beside morning coffee.",
              nudge: "Say researchers found interesting results.",
              rephrase: "연구자들이 흥미로운 결과를 찾았어요."),
            b("ko-sci-q2", "바쁜 중에 건강은 어떻게 챙겨요?", "How do you take care of health when busy?", ["수면", "건강"], "충분한 수면이 우리 건강을 지켜 줘요",
              context: "Both of you had late shifts this week.",
              nudge: "Say enough sleep protects health.",
              rephrase: "충분한 수면이 건강을 지켜 줘요."),
            b("ko-sci-q3", "인터넷 건강 정보를 바로 믿어도 될까요?", "Should we trust online health posts right away?", ["출처", "확인해요"], "정보를 믿기 전에 출처를 꼭 확인해요",
              context: "Jiyeon raises a skeptical eyebrow.",
              nudge: "Say always check the source first.",
              rephrase: "출처를 꼭 확인해야 해요.")
          ]),

        t("ko-change", "Daily life & change", "⏳", unit: .contemporary, stage: .culture, scene: "loc_overlook",
          situation: "How pace, routines, and balance changed over time",
          tensePlain: "예전에는 삶이 더 여유로웠어요. 요즘은 모든 게 빨라요. 균형을 선택해요.",
          phrases: [
            p("ko-chg-old", "Before smartphones life moved slower", "예전에는 하루가 훨씬 더 천천히 갔어요", ["예전", "천천히"],
              cue: "예전 일상은 어땠어요?", cueEnglish: "How was daily life back then?"),
            p("ko-chg-fast", "Today everything changes fast", "요즘은 세상이 정말 빠르게 변해요", ["빠르게", "변해요"],
              cue: "요즘 뭐가 가장 달라졌어요?", cueEnglish: "What changed most today?"),
            p("ko-chg-habit", "Small daily habits shape a year", "작은 매일의 습관이 일 년을 만들어요", ["습관", "년"],
              cue: "왜 작은 습관이 중요해요?", cueEnglish: "Why do tiny habits matter?"),
            p("ko-chg-bal", "Keeping balance takes clear choices", "삶의 균형은 의식적인 선택에서 와요", ["균형", "선택"],
              cue: "어떻게 평온을 찾아요?", cueEnglish: "How do you find balance?")
          ],
          beats: [
            b("ko-chg-q1", "십 년 전쯤 일상 속도는 어땠어요?", "What was daily pace like ten years ago?", ["예전", "천천히"], "예전에는 하루가 훨씬 더 천천히 갔어요",
              context: "City lights sparkle below the hill overlook.",
              nudge: "Say days moved more slowly back then.",
              rephrase: "예전에는 하루가 천천히 갔어요."),
            b("ko-chg-q2", "요즘은 왜 이렇게 바쁘게 느껴질까요?", "Why does today feel so fast?", ["빠르게", "변해요"], "요즘은 세상이 정말 빠르게 변해요",
              context: "Headlights stream along the riverside road.",
              nudge: "Say everything changes fast these days.",
              rephrase: "요즘은 세상이 빠르게 변해요."),
            b("ko-chg-q3", "그 속에서 중심을 어떻게 잡아요?", "How do you stay grounded in all that?", ["균형", "선택", "습관"], "삶의 균형은 의식적인 선택에서 와요",
              context: "Jiyeon turns toward you in the cool air.",
              nudge: "Mention conscious choices or daily habits.",
              rephrase: "균형은 의식적인 선택에서 와요.")
          ]),

        // MARK: - Stage 5 · 401 Nuance & Argument
        t("ko-planet", "City & planet", "🌍", unit: .global, stage: .debate, scene: "scene_road",
          situation: "Public transit policy, clean water, and shared future",
          tensePlain: "제가 시장이라면 대중교통에 투자할 거예요. 깨끗한 물을 지켜야 해요.",
          phrases: [
            p("ko-pl-mayor", "If I were mayor, I'd invest in trains", "제가 시장이라면 대중교통에 투자할 거예요", ["시장", "투자할"],
              tip: "-(이)라면 = if I were…", cue: "시장이라면 뭘 바꿀 거예요?", cueEnglish: "What would you change as mayor?"),
            p("ko-pl-water", "We must protect clean water", "우리는 깨끗한 물을 반드시 지켜야 해요", ["물", "지켜야"],
              cue: "환경에서 뭐가 제일 급해요?", cueEnglish: "What's urgent for the environment?"),
            p("ko-pl-city", "Recycling works when cities act", "개인과 도시가 함께 움직여야 효과가 있어요", ["도시", "움직여야"],
              cue: "개인 노력만으로 충분해요?", cueEnglish: "Are personal efforts enough?"),
            p("ko-pl-kids", "Future generations depend on us", "미래 세대가 지금 우리의 선택에 달려 있어요", ["미래", "세대"],
              cue: "왜 지금 행동해야 해요?", cueEnglish: "Why act right now?")
          ],
          beats: [
            b("ko-pl-q1", "만약 시장이 된다면 제일 먼저 뭐 할 거예요?", "If you became mayor, what would you do first?", ["시장", "투자할", "대중교통"], "제가 시장이라면 대중교통에 투자할 거예요",
              context: "Subway construction signs line the boulevard.",
              nudge: "Use 제가 시장이라면… 투자할 거예요.",
              rephrase: "제가 시장이라면 대중교통에 투자할 거예요."),
            b("ko-pl-q2", "환경 보호에서 가장 먼저 지킬 건 뭐예요?", "What comes first in protecting the environment?", ["물", "지켜야", "도시"], "우리는 깨끗한 물을 반드시 지켜야 해요",
              context: "Walking alongside the river park.",
              nudge: "Say we must protect clean water.",
              rephrase: "깨끗한 물을 반드시 지켜야 해요."),
            b("ko-pl-q3", "왜 미루지 말고 지금 바꿔야 할까요?", "Why change now rather than waiting?", ["미래", "세대"], "미래 세대가 지금 우리의 선택에 달려 있어요",
              context: "Students bike past along the river path.",
              nudge: "Say future generations depend on our choices.",
              rephrase: "미래 세대가 우리 선택에 달려 있어요.")
          ]),

        t("ko-argue", "Making your case", "⚖️", unit: .global, stage: .debate, scene: "loc_harbor",
          situation: "Structuring a thoughtful, balanced argument",
          tensePlain: "첫째로… 한편으로는… 반면에… 예를 들어… 결론적으로…",
          phrases: [
            p("ko-arg-first", "First of all, costs matter", "첫째로, 현실적인 비용이 중요해요", ["첫째", "비용"],
              cue: "주장을 어떻게 시작할 거예요?", cueEnglish: "How will you start your case?"),
            p("ko-arg-sides", "On one hand yes, on the other no", "한편으로는 맞지만 반면에 아쉬워요", ["한편", "반면"],
              cue: "두 가지 면이 다 있나요?", cueEnglish: "Are there two sides?"),
            p("ko-arg-ex", "For example, look at public transit", "예를 들어 대중교통 지원이 좋은 사례예요", ["예를", "사례"],
              cue: "구체적인 예가 있어요?", cueEnglish: "Do you have a concrete example?"),
            p("ko-arg-end", "In conclusion, balance wins", "결론적으로 두 가치의 균형이 중요해요", ["결론", "균형"],
              cue: "마지막 결론이 뭐예요?", cueEnglish: "What is your conclusion?")
          ],
          beats: [
            b("ko-arg-q1", "이 주제에 대해 첫 번째 근거가 뭐예요?", "What's your first point on this topic?", ["첫째", "비용"], "첫째로, 현실적인 비용이 중요해요",
              context: "A lively conversation over harbor dinner.",
              nudge: "Start with 첫째로…",
              rephrase: "첫째로, 비용이 중요해요."),
            b("ko-arg-q2", "반대편 입장과 예시도 들어 줄래요?", "Can you weigh the other side and give an example?", ["한편", "반면", "예를", "사례"], "예를 들어 대중교통 지원이 좋은 사례예요",
              context: "Jiyeon asks you to back it up cleanly.",
              nudge: "Use 한편/반면 or 예를 들어…",
              rephrase: "예를 들어 대중교통 지원이 좋은 사례예요."),
            b("ko-arg-q3", "그럼 최종 결론을 정리해 주세요", "Then sum up your final conclusion", ["결론", "균형"], "결론적으로 두 가치의 균형이 중요해요",
              context: "Everyone leans in for your takeaway.",
              nudge: "Close with 결론적으로…",
              rephrase: "결론적으로 균형이 중요해요.")
          ])
    ]

    // MARK: - Korean Rules & Time Machine

    private static let particles: Set<String> = [
        "은", "는", "이", "가", "을", "를", "에", "에서", "에도", "에는", "에서도", "에게", "에게서", "한테",
        "도", "만", "과", "와", "랑", "이랑", "으로", "로", "으로는", "로는", "의", "께", "마다", "부터", "까지",
        "요", "어요", "아요", "해요", "했어요", "이에요", "예요", "입니다", "이었어요", "였어요",
        "하는", "한", "할", "하고", "해서", "봐도", "이라면", "라면", "적으로", "들", "들이", "들의"
    ]

    static let rules = LanguageRules(
        optionalWords: ["저는", "나는", "너는", "우리", "네", "예", "아니요", "아주", "정말", "너무", "조금", "오늘", "지금"],
        polarityWords: ["안", "못", "아니", "아니에요", "없어요", "않아요"],
        polite: .init(
            hello: ["안녕하세요", "안녕", "반가워요", "좋은 아침"],
            please: ["부탁해요", "실례지만", "죄송한데", "잠시만요"],
            thanks: ["감사합니다", "고마워요", "고맙습니다"],
            goodbye: ["안녕히 가세요", "안녕히 계세요", "잘 가요", "내일 봐요", "조심히 가요"]
        ),
        tenseItems: [
            TenseItem(id: 1, sentence: "어제 하루 종일 ___.", cue: "Yesterday (past)", options: ["일했어요", "일해요", "일할 거예요", "일하고 있어요"], answer: "일했어요", tense: "past tense (-했어요)"),
            TenseItem(id: 2, sentence: "지금 카페에서 커피를 ___.", cue: "Right now (present)", options: ["마셔요", "마셨어요", "마실 거예요", "마셨습니다"], answer: "마셔요", tense: "present polite (-아요/어요)"),
            TenseItem(id: 3, sentence: "내일 부산으로 기차를 타고 ___.", cue: "Tomorrow (future)", options: ["갈 거예요", "갔어요", "가요", "갔습니다"], answer: "갈 거예요", tense: "future (-(으)ㄹ 거예요)"),
            TenseItem(id: 4, sentence: "어렸을 때 매일 밖에서 ___.", cue: "When I was young (past)", options: ["놀았어요", "놀아요", "놀 거예요", "놀고 있어요"], answer: "놀았어요", tense: "past tense (-았어요)"),
            TenseItem(id: 5, sentence: "오늘 날씨가 아주 ___.", cue: "Right now (adjective state)", options: ["맑아요", "맑았어요", "맑을 거예요", "맑았습니다"], answer: "맑아요", tense: "present descriptive"),
            TenseItem(id: 6, sentence: "주말에 친구와 영화를 ___.", cue: "This coming weekend", options: ["볼 거예요", "봤어요", "봐요", "봤습니다"], answer: "볼 거예요", tense: "future (-(으)ㄹ 거예요)"),
            TenseItem(id: 7, sentence: "어젯밤에 정말 많이 ___.", cue: "Last night (past)", options: ["피곤했어요", "피곤해요", "피곤할 거예요", "피곤합니다"], answer: "피곤했어요", tense: "past tense (-했어요)"),
            TenseItem(id: 8, sentence: "매일 아침 7시에 ___.", cue: "Every morning (habit)", options: ["일어나요", "일어났어요", "일어날 거예요", "일어났습니다"], answer: "일어나요", tense: "present habit"),
            TenseItem(id: 9, sentence: "지난주에 서울 공원에 ___.", cue: "Last week (past)", options: ["갔어요", "가요", "갈 거예요", "가고 있어요"], answer: "갔어요", tense: "past tense (-았어요)"),
            TenseItem(id: 10, sentence: "내년에는 한국어를 더 잘 ___.", cue: "Next year (future)", options: ["말할 거예요", "말했어요", "말해요", "말하고 있어요"], answer: "말할 거예요", tense: "future (-(으)ㄹ 거예요)")
        ],
        wordSuffixAccepts: { word, token in
            guard token.count >= 1 else { return false }
            if word.hasPrefix(token) {
                let rest = String(word.dropFirst(token.count))
                return particles.contains(rest)
            }
            if token.hasPrefix(word) {
                let rest = String(token.dropFirst(word.count))
                return particles.contains(rest)
            }
            return false
        }
    )
}
