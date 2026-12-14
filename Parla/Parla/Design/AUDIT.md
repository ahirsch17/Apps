# Parla: Five-Lens Audit

**Product:** Parla (renamed from SpeakFlow)  
**Date:** 2026-11-25  
**Code:** `/Users/alexhirsch/Projects/Apps/Parla`

---

## 1) Instagram passive scroller (ad)

**Who they are:** Half-watching Reels. Might want Spanish “someday.” Not shopping for apps.

| Attracts | Repels | Fix |
|----------|--------|-----|
| Sofía + café scene = romance/escapism hook | “Learn Spanish” text ads feel like homework | Ad creative: underdog arriving somewhere new; one spoken line; world unlocks |
| Photo-forward Mediterranean look | 7 flat chapters feels thin if copy lists “units” | Show *visible growth* (friendship meter / place unlock) in the ad |
| “Talk to a real person” vibe | No character choice → low self-insert | Ad CTA: “Pick who you are. Meet who finds you.” |
| Short spoken loop | Looks like Duolingo clone if framed as lessons | Never show phrase cards in ads, only scene + character + progress |

**Verdict:** Concept can stop the scroll; current store listing / first open still risks feeling like “pretty Duolingo.” Ads must sell *attachment + visible change*, not curriculum.

---

## 2) App Store comparison shopper

**Who they are:** Comparing Parla vs Duolingo, Speak, Babbel, ELSA.

| Gap vs competitors | Fix |
|--------------------|-----|
| Screenshots would look sparse without story framing | Screenshot set: Welcome → Journey map → Speak scene → Unlock → Relationship |
| No social proof / streak theater (Duolingo strength) | Keep calm, but show “days on the road” + places unlocked as the brag |
| Free Talk gated + needs user’s OpenAI key (friction) | Be honest in listing: core Speak is free offline; AI free-talk optional |
| Depth: 7 chapters vs Duolingo’s endless tree | Don’t race Duolingo on volume, race on *hook density*: sub-beats, character choice, visible world growth |
| Brand still has SpeakFlow residue in bundle id (OK) | Display name Parla is correct; keep screenshots on-brand |

**Verdict:** Win on “story you can see,” lose if we look thinner without showing intra-chapter progress and character identity.

---

## 3) Actual user walkthrough (enticing? hooked?)

Stepped as a curious beginner:

1. **Welcome**: Stronger now (scene + Parla). Still no “who am I?” → weak self-insert.
2. **Journey**: Map is good. Story beats are short; chapters feel like renamed topics. No sub-stages → payoff is sparse.
3. **Speak**: Scene + mic loop is the product. Risk: drill still *feels* like flashcards under glass. Miss copy is warmer. Keyword scene shifts help when they fire.
4. **Chapter clear**: Unlock overlay is the Adventure Capitalist / GTA moment, but too rare (only 7 times). Need micro-unlocks *inside* chapters (phrase mastery changes portrait warmth / café lighting).
5. **You / Chat-Talk**: Free talk ignores the story chapter. Relationship meter advances, but Talk UI is still clinical. Key friction for AI modes.
6. **Emotional holes**: No underdog backstory chosen by user; Sofía’s arc is told *about* you, not *with* you; Hallmark “easy to romanticize” needs more interpersonal stakes between chapters.

**Hook model to steal (without becoming Duolingo):**
- Adventure Capitalist → number that always goes up (relationship XP, places, “confidence”)
- GTA gym → *see* change (portrait stage, scene detail, unlocked wardrobe of places)
- Hallmark / Episode → underdog + romance/friendship + choice

---

## 4) Senior software engineer

See punch list (implemented subset marked ✅):

| Pri | Issue | Status |
|-----|-------|--------|
| P0 | Hang-up/Blanked can strand TTS continuations | ✅ fix |
| P0 | Call TTS flips audio session → mic flaky | ✅ fix |
| P0 | User turns duplicated in OpenAI history | ✅ fix |
| P1 | Phrase constraint prompt-only | ✅ soft harden + chapter context |
| P1 | Keychain save errors swallowed | ✅ surface |
| P1 | Speech restart race / generation | deferred |
| P2 | Celebration uses count as index | ✅ fix |
| P2 | Dual audio stacks Practice vs Call | deferred |

---

## 5) Senior AI software engineer

| Area | Finding | Fix |
|------|---------|-----|
| Key storage | Keychain + in-memory `@Published` | Keep Keychain; surface save errors; don’t log key |
| When used | Talk/Chat every turn; report; optional practice coach | Correct structure; add max_tokens; dedupe history |
| Context | System rebuilds each turn with known phrases + level | ✅ inject story chapter + relationship |
| JSON mode | `response_format: json_object` + decode | ✅ max_tokens; keep JSON |
| Constraint | Soft only | ✅ add chapter beat to prompt; note allowlist intent |
| Product gap | Free talk ≠ story | ✅ wire current chapter into prompt |

---

## Implementation priorities (this pass)

1. Rename folder/project → Parla ✅  
2. Character selection at onboarding + visible confidence/relationship growth  
3. Intra-chapter beats (micro-progress) on Journey + Speak  
4. Engineering P0/P1 AI + hang-up fixes  
5. FigJam storyboards + Figma wireframes for the five lenses  

Storyboards live in this folder + Figma/FigJam links in `LINKS.md`.
