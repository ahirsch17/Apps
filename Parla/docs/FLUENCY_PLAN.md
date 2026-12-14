# Parla: path to speaking fluency

Audit of the current curriculum, what learners say goes wrong after courses, and a plan to close the gap.
Written 2026-11-29. Numbers come from the code in `Parla/Learn/`.

## 1. Where Parla stands

| | Spanish | Each of the other 7 |
|---|---|---|
| Topics | 55 | 23 |
| Phrases to say | 218 | 88 |
| Beats (questions answered) | 165 | 66 |
| Stage 401 "Nuance & argument" | 3 topics | 2 topics |

The 7 other languages (German, Italian, Hindi, Korean, Mandarin, Russian, Tagalog) are one 22-scene template translated seven times. 88 phrases is a short phrasebook. It is far below A2, let alone the 401 label.

### Findings

1. **Real-world functions are missing, even in Spanish.** There is no topic for shopping, asking a price, ordering food, hotels, phone calls, or complaints. A search of the Spanish content finds no "¿cuánto cuesta?", no "no entiendo", no "más despacio" as a request, no "¿cómo se dice…?", and nothing for "I don't know, ask someone else". The Spanish path follows the AP exam themes (murals, policy, argument), which suits an essay exam better than a grocery store.
2. **Listening is not trained.** Every question the other person asks is shown as text while it plays (`PracticeView` sets `stageText = beat.ask`), so you read it. Each cue is one fixed line, in one voice, at or below the default speech rate (0.88 to 0.98). The free-talk prompt says "STAY INSIDE THESE lines", so the learner never hears anything they don't already know. Real speakers don't do that.
3. **Nothing goes off-script.** Each beat is one question and one remembered answer. The grocery clerk who says "we're out, try the other store" never happens.
4. **Repetition stops at three.** `notePhraseRep` caps at 3, then the phrase is permanently checked off. Nothing comes back later, and new topics don't reuse old lines.
5. **Bug (fixed this session):** the AI partner received `.prefix(24)` of the lines you know, in curriculum order. It only ever saw your first lessons. It now gets your 16 most recent lines plus 8 random older ones.
6. **Tenses get 3 to 4 phrases each.** That is too few to pick up a tense. In the other languages the "Time machine" game is multiple choice, which is recognition and not speaking.
7. **The voice is robotic and the same for everyone.** One system voice per language, for every character. It doesn't use the gender, age, or the Enhanced/Premium voice setting, and it is never faster than the default.

## 2. What learners say goes wrong

- A 500-day Duolingo streak, then frozen at "for here or to go?" ([r/duolingospanish](https://www.reddit.com/r/duolingospanish/comments/1sooeu1/my_500day_streak_didnt_prepare_me_for_a_30second/)).
- In a study, an executive with a 503-day streak stopped after "Quiero un café" and couldn't follow the waiter's reply ([Waves study](https://gowavesapp.com/i-tested-duolingo-babbel-and-rosetta-stone-with-100-students/)).
- Caught about 30% of a fast group lunch after a year of study ([r/languagelearning](https://www.reddit.com/r/languagelearning/comments/1tb8787/i_used_duolingo_for_a_year_it_didnt_go_the_way_i/)).
- Froze at a cashier who talked fast, and at hotel check-in ("a name and a card on file?") ([r/ENGLISH](https://www.reddit.com/r/ENGLISH/comments/1szkkrh/help_me/)).
- Repair phrases ("say that again", "slower", "what does X mean") are "the group beginners need most and learn last" ([getfluently](https://getfluently.app/blog/english-conversation-for-beginners)).

The standard (CEFR) agrees. At A2 a learner can shop, ask prices, ask for and follow directions, and ask for repetition. At B1 they repeat back details to confirm them ([CEFR descriptors](https://rm.coe.int/chapter-3-communicative-language-activities-and-strategies/1680a084b4)).

On repetition, there is no magic number. Retrieval beats re-reading. Spaced retrievals work better than massed ones, and reviewing every 3 to 4 weeks helps long-term retention ([Lexis](https://journals.openedition.org/lexis/5652), [British Council](https://www.teachingenglish.org.uk/professional-development/teachers/knowing-subject/revising-lexis-quality-or-quantity)).

## 3. Plan

Order is by value for effort. Each phase ships on its own.

### Phase 0: quick wins (small code)
- [x] AI partner sees recent plus older lines (done).
- Listen-first mode: hide the written cue until the learner answers or taps to reveal.
- Voice profile per character (gender, age band) picks a matching installed voice and pitch. Prompt the learner to download Enhanced/Premium voices.
- Speed levels for the other speaker: slow and clear, natural, fast with reduced speech.

### Phase 1: the survival layer (content, Spanish first)
Put these before the AP-style topics. Each topic gets 10 to 14 phrases, not 4.
1. **Repair kit, first.** I don't understand, say it again, slower, what does X mean, how do you say X, I don't know the word, do you mean…, repeat-back to confirm, spell it.
2. **Numbers, prices, time**, said and heard.
3. **Shopping and grocery.** Finding an item, "where is…", "do you have…", out of stock, "ask at the counter", sizes, paying, bags.
4. **Food and restaurants.** Ordering, changes, allergies, the bill, "for here or to go".
5. **Directions both ways.** Ask, understand (left, right, straight, blocks, landmarks), give them, confirm by repeating back, "I'm lost".
6. Transport and tickets, hotel check-in, phone calls and appointments, health and pharmacy, problems and complaints.
7. **Describing things, as a ladder.** A1: size, colour, shape. A2: material, use, position ("the big red one on the left"). B1: comparisons, "it looks like…", describing a lost item so someone can find it.

### Phase 2: listening and off-script
- Each question gets 3 to 5 variants: different wording, short answers like "no sé", "pregúntale a otro", "no tenemos", and faster reduced speech. The beat picks one at random.
- Tiers: clear and slow, natural, fast, noisy or interrupted.
- Short comprehension checks answered by speaking (a price, a direction, a time).
- Role-play scenes with curveballs: out of stock, wrong order, an employee who doesn't know.
- Change the free-talk rule from "stay inside these lines" to comprehensible input: the partner may use unknown words when the context makes them guessable, and must rephrase when asked. Using a repair phrase earns credit.

### Phase 3: recycling
- Replace "3 reps and done" with a schedule: after passing, a phrase is due again in about 1, 4, 10, 21, and 45 days, and reviews are spoken.
- Every topic lists `revisits` (older phrase IDs). They are woven into its beats and warm-ups, so old lines come back in new conversations.
- Tense ladders: each tense appears in 3 or more different topics, with 12 or more spoken tries over weeks. Track accuracy per tense from the grader and feed weak tenses back into warm-ups.
- Content budgets by stage (words met and said): 101 about 500, 102 about 1,000, 201 about 1,800, 301 about 2,500, 401 about 3,500.

### Phase 4: the other 7 languages
- Make the curriculum data-driven: one function spec (function, level, slots) rendered per language.
- Drafts can be AI-assisted, but they need review by a native speaker. Wrong Hindi or Korean teaches the wrong thing confidently.
- Language-specific rules: Mandarin tones, Russian cases, Korean politeness levels, Hindi gender, Tagalog focus.
- Until a language has the depth, don't label stages 301 or 401 for it.

### Phase 5: voices
- **Now:** better use of system voices (matching gender, pitch for age, Enhanced/Premium prompt).
- **Don't build on OpenAI's current text-to-speech endpoint.** `tts-1`, `tts-1-hd`, and `gpt-4o-mini-tts` shut down on 6 January 2027 ([OpenAI deprecations](https://developers.openai.com/api/docs/deprecations)).
- **Options for natural voices:**
  - (a) Pre-render the fixed lines once, with the developer's key and not the learner's, in 2 to 3 voices at slow, natural, and fast speeds, and download them per language on demand.
  - (b) Use OpenAI's Realtime voices for live Call mode.
  - (c) Use another TTS vendor, which adds an SDK and a privacy review.
- AI voices must be disclosed to the learner as AI-generated, so update the privacy page if any of these ship.

### Phase 6: measure fluency, not lessons
- Can-do checklist per level ("ask a price and understand the answer").
- A stage gate: pass an unscripted role-play with 3 curveballs before moving up.
- Track how fast the learner starts answering, how often they use repair phrases, and words per minute.

## 4. Open decisions
- Voice engine (Phase 5 options a, b, or c).
- Spanish first, or spread across all languages.
- Who reviews non-Spanish content.
