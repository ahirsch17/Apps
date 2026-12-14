import Foundation

/// One idea to talk through in depth. The learner reads the English prompt. The tutor works from the angles in the target language.
struct DeepTopic: Identifiable, Hashable {
    let id: String
    let title: String
    /// Shown to the learner in English.
    let prompt: String
    /// Points the tutor can raise. Written in English for the tutor, never read aloud.
    let angles: [String]
}

/// Open-ended library. Deep talk never runs out: after a rating, the next topic is picked from here.
enum DeepLibrary {
    static let topics: [DeepTopic] = [
        DeepTopic(
            id: "deep-happiness",
            title: "Is happiness a choice?",
            prompt: "Can you decide to be happy, or is it mostly luck and circumstance?",
            angles: [
                "Chance and circumstance versus effort and attitude",
                "Individual happiness versus family and community wellbeing",
                "Different words and nuances for happiness, joy, and wellbeing in the language"
            ]
        ),
        DeepTopic(
            id: "deep-truth-media",
            title: "Can we trust the news?",
            prompt: "How do you decide what to believe in the news and on social media?",
            angles: [
                "Media bias, owners, and who pays for reporting",
                "Algorithms that show people what they already agree with",
                "Whether a free press still matters if nobody reads it"
            ]
        ),
        DeepTopic(
            id: "deep-ai-work",
            title: "Will machines take our work?",
            prompt: "Will AI take most jobs, and what happens to people if it does?",
            angles: [
                "Automation past and present, and what replaced farm and factory work",
                "Work as identity and dignity, not only income",
                "Ideas like a basic income and who would decide them"
            ]
        ),
        DeepTopic(
            id: "deep-language-identity",
            title: "Does language shape who you are?",
            prompt: "Do you think differently in another language? Does it change who you are?",
            angles: [
                "Switching between languages and feeling like a different person",
                "Mixed speech and dual identities, and who gets to decide what counts as real language",
                "Losing a language across generations"
            ]
        ),
        DeepTopic(
            id: "deep-immigration",
            title: "Should borders be more open?",
            prompt: "Should countries let in more immigrants, and on what conditions?",
            angles: [
                "Economic benefits and strain on public services",
                "Obligations to people who are already inside versus people outside",
                "Families separated by borders, and what a fair process looks like"
            ]
        ),
        DeepTopic(
            id: "deep-faith-doubt",
            title: "Can faith and doubt live together?",
            prompt: "Can someone have faith and still have real doubts? Is doubt a weakness?",
            angles: [
                "Faith as trust or as a set of claims",
                "Doubt as honesty versus doubt as drifting away",
                "Secular meaning and whether it can replace religious meaning"
            ]
        ),
        DeepTopic(
            id: "deep-meaning-life",
            title: "What makes a life meaningful?",
            prompt: "What gives your life meaning, and how would you know if you had it?",
            angles: [
                "Family, work, love, service, and creation as sources of meaning",
                "Meaning found in suffering or in small everyday things",
                "Legacy: who remembers us and whether that matters"
            ]
        ),
        DeepTopic(
            id: "deep-free-will",
            title: "Do we really choose?",
            prompt: "Are your choices really your own, or are they shaped by upbringing and biology?",
            angles: [
                "Habits, upbringing, and social pressure as limits on choice",
                "If nobody is responsible, what happens to blame and praise",
                "Responsibility even when conditions were hard"
            ]
        ),
        DeepTopic(
            id: "deep-punishment",
            title: "What is fair punishment?",
            prompt: "What should happen to someone who commits a serious crime?",
            angles: [
                "Punishment as revenge, deterrence, protection, or rehabilitation",
                "What victims need and whether the system gives it to them",
                "Whether prison changes people for better or worse"
            ]
        ),
        DeepTopic(
            id: "deep-painful-history",
            title: "Should we remember painful history?",
            prompt: "Should a country keep monuments and stories about its painful past, or move on?",
            angles: [
                "Colonial or imperial history in places where this language is spoken",
                "Who decides which memory is official",
                "Reconciliation, apology, and what it means to be responsible for the past"
            ]
        ),
        DeepTopic(
            id: "deep-planet-duty",
            title: "Do we owe the planet anything?",
            prompt: "Do we have duties to the planet and to people who will live here later?",
            angles: [
                "Future generations and whether we can owe them anything",
                "Individual lifestyle choices versus government and company responsibility",
                "Growth, consumption, and what enough would look like"
            ]
        ),
        DeepTopic(
            id: "deep-loyalty",
            title: "How far does loyalty go?",
            prompt: "If a close friend does something wrong, do you still stand with them?",
            angles: [
                "Loyalty versus honesty when a friend is wrong",
                "Family loyalty and cultural expectations",
                "What loyalty means when trust is broken"
            ]
        ),
        DeepTopic(
            id: "deep-commitment",
            title: "Is lifelong commitment still worth it?",
            prompt: "Is marriage or long-term commitment still worth it when people can leave so easily?",
            angles: [
                "Love as a feeling versus love as a daily choice",
                "Freedom and security in long relationships",
                "Changing expectations about marriage and family"
            ]
        ),
        DeepTopic(
            id: "deep-elder-care",
            title: "Who should care for the elderly?",
            prompt: "When parents get old, who should take care of them: family, the state, or professionals?",
            angles: [
                "Family duty versus the cost and stress on the people who care",
                "Nursing homes and loneliness",
                "Different expectations in traditional families versus modern individualist ones"
            ]
        ),
        DeepTopic(
            id: "deep-school-purpose",
            title: "What is school for?",
            prompt: "Is school mainly for getting a job, or for becoming a certain kind of person?",
            angles: [
                "Knowledge for its own sake versus skills for work",
                "Grades and tests versus curiosity and critical thinking",
                "Who gets a good education and who does not"
            ]
        ),
        DeepTopic(
            id: "deep-phones-lonely",
            title: "Are phones making us lonely?",
            prompt: "Do phones and social media bring people closer or push them apart?",
            angles: [
                "Connection versus the appearance of connection",
                "Attention economy: who profits from our time",
                "How to change habits without giving up everything"
            ]
        ),
        DeepTopic(
            id: "deep-gentrification",
            title: "Who does a city belong to?",
            prompt: "When tourists and new residents change a neighborhood, who has the right to decide what happens to it?",
            angles: [
                "Displacement of long-time residents and rising rent",
                "Tourism as income versus loss of local life",
                "Culture and identity of a neighborhood"
            ]
        ),
        DeepTopic(
            id: "deep-art-value",
            title: "Is art worth paying for with public money?",
            prompt: "Should governments fund art, or should only the market decide what survives?",
            angles: [
                "Public funding and political control of culture",
                "Art as commerce versus art as truth or beauty",
                "Who art is for, and who gets left out"
            ]
        ),
        DeepTopic(
            id: "deep-science-limits",
            title: "Can science answer every question?",
            prompt: "Can science explain everything that matters, or are some questions outside its reach?",
            angles: [
                "Science and ethics: what should be done versus what can be done",
                "Meaning, beauty, and moral values as questions science cannot settle",
                "Scientism: treating science as the only valid knowledge"
            ]
        ),
        DeepTopic(
            id: "deep-merit",
            title: "Is merit fair?",
            prompt: "Do people get what they deserve from hard work, or does family and luck matter more?",
            angles: [
                "Privilege, networks, and starting points",
                "Effort as something people did not choose either",
                "Competition versus cooperation in a society"
            ]
        ),
        DeepTopic(
            id: "deep-traditions",
            title: "Should traditions change?",
            prompt: "Should families and communities keep their old traditions, or adapt them to modern life?",
            angles: [
                "Coming-of-age and family milestones and what they mean now",
                "Continuity and identity versus freedom to choose",
                "Who decides which parts of a tradition matter"
            ]
        ),
        DeepTopic(
            id: "deep-privacy",
            title: "Is privacy still possible?",
            prompt: "Is it realistic to keep your personal life private today, and does it still matter?",
            angles: [
                "Data collection and consent nobody reads",
                "Government surveillance versus corporate tracking",
                "Privacy as a condition for freedom and for trust"
            ]
        ),
        DeepTopic(
            id: "deep-success",
            title: "What does success mean?",
            prompt: "If you had enough money, what would you still want, and what would success be?",
            angles: [
                "Money, time, freedom, and relationships as competing definitions",
                "Cultural differences in what a good life looks like",
                "The gap between what people chase and what makes them content"
            ]
        ),
        DeepTopic(
            id: "deep-algorithm-decisions",
            title: "Should machines decide who gets a loan?",
            prompt: "Would you trust a computer to decide who gets a loan or a job? Why or why not?",
            angles: [
                "Fairness when algorithms learn from biased past data",
                "Who is accountable when a machine makes a mistake",
                "Transparency versus trade secrets"
            ]
        ),
        DeepTopic(
            id: "deep-moral-luck",
            title: "Can you be blamed for bad luck?",
            prompt: "If two drivers make the same mistake and only one hurts someone, is one more to blame?",
            angles: [
                "Outcomes versus intentions in judging people",
                "Moral luck and how much control we really have",
                "Practical consequences: why laws still punish outcomes"
            ]
        ),
        DeepTopic(
            id: "deep-utopia",
            title: "Is a perfect society possible?",
            prompt: "Could people ever build a perfect society? Would you want to live in one?",
            angles: [
                "Plato's ideal city and what it would cost",
                "Freedom versus equality and the trade-offs",
                "Small improvements versus total change"
            ]
        ),
        DeepTopic(
            id: "deep-immortality",
            title: "Would you want to live forever?",
            prompt: "If you could live forever in good health, would you accept it?",
            angles: [
                "Boredom, identity, and whether a long life stays meaningful",
                "Death as the reason things matter",
                "Who would get access and who would be left out"
            ]
        ),
        DeepTopic(
            id: "deep-home",
            title: "Where is home?",
            prompt: "Where do you feel most at home, and what makes a place home?",
            angles: [
                "Roots, language, family, and a place you return to",
                "Exile and living between two countries",
                "Home as people rather than places"
            ]
        ),
        DeepTopic(
            id: "deep-white-lies",
            title: "Is it ever right to lie?",
            prompt: "Is it okay to lie to protect someone's feelings?",
            angles: [
                "White lies in daily life and whether they damage trust",
                "Honesty versus kindness when the truth hurts",
                "Who has the right to hear the truth"
            ]
        ),
        DeepTopic(
            id: "deep-forgiveness",
            title: "Can forgiveness be expected?",
            prompt: "Should people forgive those who hurt them, even when the wrongdoer does not apologize?",
            angles: [
                "Forgiveness for the victim's own healing versus for the offender",
                "Justice and accountability before forgiveness",
                "Forgiveness in public conflicts, not only private ones"
            ]
        )
    ]

    static func topic(_ id: String) -> DeepTopic? {
        topics.first { $0.id == id }
    }

    /// The next topic the learner hasn't rated yet. Wraps around once the library is finished.
    static func next(after rated: Set<String>) -> DeepTopic? {
        topics.first { !rated.contains($0.id) } ?? topics.first
    }
}
