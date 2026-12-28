# Stoke — Design & Criteria

**Status:** living product bible  
**Last updated:** 2026-12-09  
**Rule:** App updates must never wipe camp, week history, or Health-linked progress. Add keys; never rename or reset.

---

## 1. Why this exists

Progress is not always visible in the mirror. Stoke exists so people who are rebuilding strength, cutting body fat, or coming back from a slump can **see consistency land somewhere real** — a Mediterranean coastal cove that develops when they show up.

**We reward consistency with anything that raises heart rate**, not a heroic one-day stunt and not vanity stats.

The settlement develops **automatically**. No placing buildings, assigning workers, or managing inventories. Open the app, notice what changed, want to continue.

If the week ring is slow while Health is broken, the person should still feel the village move. The week goal stays honest; the village can still thank them for walking and climbing.

### Three progression speeds
1. **Micro** — during/after workouts: smoke, sparks, plants, dock repairs, villagers.  
2. **Weekly** — hitting the week goal upgrades a structure and dresses the cove.  
3. **Long-term (~52 weeks)** — consecutive weeks unlock districts: Ruined Cove → Campfire Shore → Fishing Hamlet → Harbor Village → Seaside Town.

---

## 2. North-star criteria (pass/fail)

| Criterion | Pass looks like | Fail looks like |
|-----------|-----------------|-----------------|
| **One clear goal** | “Hit this week’s effort target.” | Competing meters, cryptic W2/Pool labels |
| **Motivational, not punishing** | Missed week → Wilds take **stock**, buildings stay; goal can ease after silence | Streak shame, wiped camp, silent zero with no explanation |
| **Progress you can see** | Opening camp shows what’s broken / next to fix | Pretty emptiness, floating props, no “job” |
| **Mirror ≠ only scoreboard** | Shore + week ring move on consistent days | Only HR number; no world |
| **Health trust** | Same data Health has (when allowed) within seconds of opening Home | “0 points” while Watch is working hard |
| **Secondary tracks ≠ streak** | Steps / stairs fill **village** faster | Steps required to keep streak |
| **No progress wipe on update** | Saves survive every ship | Reset on reinstall of same bundle / migration |
| **Clash clarity, single-player stakes** | Open camp → obvious damage / next build / raid pressure | Busy HUD, no reason to care |
| **Brand owns the screen** | STOKE + water village feel like one product | Generic cards, Inter-on-cream, white boxes on lake |
| **Simple first screen** | Brand, shore preview, week score, next action, week strip | Spacer gaps, stacked alerts shoving the hero |
| **First session win** | Short real movement → Shore Fire lights + people arrive | Empty camp, “come back tomorrow,” permissions mid-run |
| **Permissions upfront** | One Health sheet: Turn On All for every type Stoke reads | Surprise Health prompts during a live workout |
| **Missed live ≠ missed workout** | Health backfill awards points for recorded effort | Live HR gap permanently zeros a real session |

---

## 3. Fitness psychology (research → product)

Most people **do** abandon fitness apps. A 2024 scoping review across lifestyle/mHealth apps found a **median ~70% discontinuation within ~100 days**, with a sharp drop right after download ([PMC11694054](https://pmc.ncbi.nlm.nih.gov/articles/PMC11694054/)). Physical-activity apps last a bit longer than some domains — but early abandonment is still the default.

### 3.1 Why they quit (map to Stoke)

| Research reason | Stoke response |
|-----------------|----------------|
| Confusing / hard UX | One composition Home; one next quest; Clash-clear camp job |
| Not engaging / feels ineffective | Visible shore change from real minutes — not badges alone |
| Fading motivation / boredom | Variable shore events (fire, arrivals, Wilds pressure), not identical daily stamps |
| Annoying notifications | Quiet by default; Health/Watch problems explained once, not nagged |
| Data loss / technical issues | Never wipe saves; Health trust + backfill when live fails |
| Negative feedback when goals miss | Wilds skim **stock**; buildings stay; comeback eases the week |
| Download ≠ habit | First session must include **physical start + visible reward** |

Continuance research keeps pointing at **satisfaction + attitude + habit** — habit especially ([Retail Consumer Services 2024](https://ideas.repec.org/a/eee/joreco/v81y2024ics0969698924003412.html); MFA SLR). Features that keep people engaged: **goal visualization, motivation, accountability, tracking** — and apps that punish missed goals lose people ([PMC11198044](https://pmc.ncbi.nlm.nih.gov/articles/PMC11198044/)).

Self-Determination Theory (autonomy, competence, relatedness): long-term adherence tracks **autonomous** motivation more than guilt/control. Stoke’s shore is a **competence mirror** and a soft **relatedness** fantasy (people move in), not a shame streak.

Immediate reinforcement beats delayed praise: adaptive goals + **immediate** reinforcement increased activity vs static goals in a factorial trial ([PMC8820277](https://pmc.ncbi.nlm.nih.gov/articles/PMC8820277/)). Dopamine tracks **prediction error** — unexpected “fire lit / people arrived” beats another identical progress bar tick.

### 3.2 The 3 a.m. Instagram download

**Scene:** Someone scrolls late, feels behind on their body or life, downloads a fitness app hoping **the install itself** will fix it. Morning comes; the app asks for a 45-minute plan, a paywall, or “set your goals.” Nothing moved. They never open it again.

**Stoke’s contract for that moment:**
1. Short onboarding (who you are + **Turn On All** Health once).
2. One clear, tiny physical ask: walk, stairs, or start a Watch/Garmin/Whoop workout — **minutes, not heroics**.
3. Within those first real minutes: **Shore Fire lights**, then **people arrive**. Competence + relatedness in one sitting.
4. Leave with a reason to return tomorrow (cold roofs still unfinished; fire is lit; village noticed).

Downloading is hope. **Moving once and seeing the shore answer** is the product.

### 3.3 Simplicity vs complexity

| Surface | Complexity allowed |
|---------|-------------------|
| First viewport (Home) | Low — brand, ring, one quest, week strip |
| Camp map | Medium — readable stakes, one active project |
| Health / Watch diagnosis | High detail **only when broken** — named cause + fix |
| Economy math | Hidden — player sees timber/ore and roofs, not formulas |

People notice **what got easier** (fire, roofs, neighbors) and abandon **what stayed opaque** (mystery meters, silent zeros, permission popups mid-run).

### 3.4 Consistency psychology (without streak shame)

- Consistency = showing up across days, scored honestly by effort.
- Missed weeks hurt **stock**, not identity.
- Comeback after silence: camp kept; goal can ease so the next week is winnable.
- Village extras (steps/stairs) make quiet days still **feel** productive without faking the week ring.

---

## 4. End-to-end user experience

### 4.1 First open
1. Short onboarding (age / goal / **full** Health permission — Turn On All).  
2. Camp starts **broken** (dry bed / cracked dam / cold ash) — no free empire.  
3. First real movement sparks the **Shore Fire**; neighbors walk in (ceremony — not a toast).  
4. Home shows: **STOKE → shore in the week ring → one next quest → week strip**.

### 4.2 Every return
1. Home refreshes Health immediately (and keeps polling while open).  
2. If Watch HR is paused but steps flow → say that clearly; don’t pretend Stoke “lost” Health.  
3. Week ring = effort consistency.  
4. Tap shore → full camp: **see what’s unfinished, what’s under threat, what’s ready**.

### 4.3 Emotional contract
- Bad day in the mirror ≠ failed week if they showed up.  
- Quiet Watch / Low Power Mode is explained with **Watch fix steps**, not guilt.  
- Comeback after silence: camp and streak protected; goal can ease so the week is winnable.  
- Live sync failure ≠ discarded workout: Health backfill still awards effort.

---

## 5. Dual progress model

### A. Week goal (streak / consistency) — **primary**
**Sources:** heart-rate effort zones + recorded strength / cardio floors when Health has the session.  
**Pays:** week ring, mid-week unlocks, “you showed up” story.  
**Does not:** require steps or stairs.

### B. Village extras — **secondary, faster feedback**
**Sources (examples):**
| Signal | Village effect |
|--------|----------------|
| Steps | Driftwood / timber drip |
| Flights climbed (stairs) | Stone / dam repair drip |
| Exercise minutes | Small mixed haul |

**Pays:** storehouse stock, visible roofs rising, repair jobs.  
**Does not:** gate streak, replace HR week target, or inflate the ring into meaninglessness.

Caps stay hard so walking all day can’t fake a hard week — it can only **feed the shore**.

---

## 6. Health reliability & multi-device matrix

Wearables reach Stoke two ways. **Live over Bluetooth:** any band that broadcasts the standard heart-rate service (Garmin's Broadcast Heart Rate, Whoop's HR Broadcast, Polar, chest straps) streams straight to the iPhone. **Through Apple Health:** everything else, once the brand's own app has synced and the user has granted Stoke read access. Our job: request every type we need **once**, observe broadly, score any source, and **never** require the Heart Rate app to be open for normal credit.

### 6.1 Permission contract
- Onboarding (and a one-shot catch-up for existing installs) requests **all** read types Stoke uses: heart rate, resting HR, HRV, walking HR average, steps, flights, exercise time, active energy, workouts, distance walking/running, cycling distance.  
- Copy says **Turn On All** — not “just heart rate.”  
- Never introduce a new Health type mid-session without that catch-up path (new types = new iOS sheet; that’s the surprise the user hates).  
- Mid-run Health prompts are a **ship bug**.

### 6.2 Live path
1. Background delivery + observers on tracked types.  
2. Home open → poll every few seconds so a live run moves the ring ~10s after samples land.  
3. Refresh coalescing must not drop samples that arrive mid-pass.  
4. Multi-device HR in the same second is **deduped** (~2s window) so Watch + Whoop don’t double-count.

### 6.3 Fallback path (live failed — workout still happened)
| Scenario | What Stoke does |
|----------|-----------------|
| Watch Low Power / wrist detection paused HR; steps still flow | Diagnose **Watch HR paused**; steps still feed village; lifts/cardio floors from workouts still count |
| Live stream missed; Health later has HR for the window | Next refresh scores HR normally — never wipe a prior scored day |
| Garmin wrote a workout with only its highest and lowest HR | Effort is **estimated** from the two (two thirds of the way up), at most 2 points a minute for 2 hours. With no HR at all, the duration floor |
| A band synced after its week closed | Weeks from the last 14 days are closed again as if it had been on time. Goals already shown stay, streaks and builds only grow |
| One workout logged by two apps, or as two types | Only the larger credit counts |
| Lift with low between-set HR | Strength floor tops up only the gap (no double count) |
| User deletes a workout later | Never lower an already-earned day’s haul/points |
| Workouts permission off | Banner: turn on Workouts in Health → Apps → Stoke; HR-only path still works if allowed |

### 6.4 Device matrix (via Apple Health)
| Source | Expected in Health | Stoke behavior |
|--------|--------------------|----------------|
| Apple Watch | HR, workouts, steps, exercise | Full live + floor |
| iPhone only | Steps, some workouts | Village + any logged workouts; explain missing continuous HR |
| Garmin | Workouts with only the highest and lowest HR, all-day HR, steps. Syncs only while Garmin Connect is open, up to two weeks back | Live over Bluetooth, or an estimate from Health |
| Whoop | Workouts, HR during workouts and sleep, resting HR | Live over Bluetooth, or full HR from Health |
| Hume Band | HR and steps, no workouts. No broadcast | Health only. Readings up to 15 minutes apart are joined when both are at effort |
| Huawei / other bands | Varies by Health bridge | Same rule: if Health has it, Stoke counts it |

If a brand never writes to Health, Stoke cannot invent samples — copy should say “enable Health sync in that app,” not pretend.

### 6.5 Health reliability criteria (engineering)
1. Never wipe day scores when Health returns empty after a scored day.  
2. Refresh coalescing must not drop Watch samples that arrive mid-pass.  
3. While Home is open, poll often enough that a live run moves the ring within ~10s of samples landing.  
4. Diagnose: steps fresh + HR stale ⇒ **Watch heart rate paused**, not “Stoke can’t read Health.”  
5. Opening Heart Rate app must never be framed as the normal loop.  
6. All Health types requested before first live session.  
7. Recorded workouts backfill effort when live HR was missing.

---

## 7. First-session reward (Shore Fire + people)

**Trigger:** First real haul or effort minutes on a cold camp (`hearthLit` flips false → true).

**Ceremony (full-screen, not a snackbar):**
1. Cold ash / dark shore.  
2. Flame catches — visible, animated, slightly surprising.  
3. Copy: the Shore Fire is lit.  
4. Silhouettes walk in from the edges — **people noticed**.  
5. CTA opens camp so they see neighbors around the fire.

**Art bar:** flame, glow, arrivals, and camp map villagers must look intentional — no placeholder circles or half-finished pads. Snapshot-reject anything that feels like a toast with SF Symbols.

**Aftercare:** cold roofs remain as the next job; fire stays lit across launches.

---

## 8. Camp / economy fantasy (Clash clarity, single player)

**Fantasy:** A ruined water village. Effort fills the lake and funds roofs. Neglect invites the **Wilds** (bots / pressure), not other players.

### Immediate “what’s broken?”
On camp open the player should see within ~2 seconds:
1. Shore stage (dry → trickle → filling → lake → harbor).  
2. One **active project** bar (what’s rising now).  
3. Raid / pressure if stock is exposed.  
4. Next build or repair that unlocks from this week.

### Stakes without PvP
- Miss week → Wilds skim **timber/ore**; buildings remain.  
- Boundary, wardens, storehouse reduce loss.  
- Winning weeks ease pressure.  
- Visual: damaged pier / low water / raid note — never a silent ledger.

### Economy readability
- Wood / stone / catch as three clear glyphs.  
- Hauls from Health minutes + village extras.  
- Auto-progress spends stock so spectator play still moves roofs (no Build/Train/Move chore UI).

### The working economy (`HarborEconomy.swift`)
Effort → crewed boats → fish → food first, spare traded for planks → homes and boats → people → crew.
- One point always lays at least one plank. Trade is extra, and capped so effort builds most of the island.
- Every founder lays the same planks for the same effort. Perks only change the larder.
- No trade while there's less than a week of food, so a new island doesn't trade right away.
- Planks, people and buildings shown are never taken back, including while a finished week waits to close.
- Newcomers may wait for food; meeting the weekly goal always lets them in. Nobody leaves or starves.
- Worked out from week history every time. Only `harbor.openDoorsThrough` and `harbor.oldStoresThrough` are saved, so older islands keep everyone and every plank.

**Push and pull**
- The stores fill as you move and drain every week. They hold 2 weeks of food at first and 6 at the last fortress level.
- The village needs about 70% of the player's own weekly goal, whatever that goal is. Meeting it always gets ahead.
- Each goal week in a row makes the trader pay 10% more, up to 50%. A miss drops two steps, not all of them.
- Miss a goal with the stores empty and workshops board up: half, then three quarters. The newest shut first. Meeting the goal keeps every door open.
- They reopen one by one with each point, oldest first, well before the goal. Nothing built is ever lost.
- From full stores, stopping altogether takes about three or four weeks to board anything up. One miss in four closes nothing.
- A week with no heart rate at all is paused, so illness or a flat Watch doesn't drain the stores.
- The Stores row always says how many points the village needs this week.

**What each building does (`HarborWork.swift`)**
- Every workshop has one job, and says what it is wherever it's named. Growing food: once the week's goal is met, 2% more from every point after that, up to 24%. Storing it: 2% more room, up to 12%. Keeping watch: sharks take 3% less, up to 24%. Good times: 3% fewer workshops close, up to 45%.
- These only touch the player's own stores, never planks. Whatever they pick, the same effort lays the same planks.
- They make a week that met its goal go further. Half a goal for a few months still runs the stores dry.
- Nobody works at a boarded-up building.
- Eight defenses go up on their own as points come in: lookout, nets, signal tower, harpoon, catapult, cannon, storm bell, sea dragon. The trader's sums stop at three, so older islands keep their planks.

### People (`Walker` in `HarborSceneView.swift`)
- Legs and arms move with the ground covered, so feet never slide. People turn, slow down, look round and wave.
- Everyone ashore is seen doing something the economy says is happening: building, trading, carrying what a workshop makes to the square, or minding it with the right tool. About a third stroll, and a third of those are children.
- The stores are stacked on the square, in five steps, by how full they are.

### Choosing what to build (`HarborBuildOrder.swift`)
- The player picks what goes up next: a building of the place they're in, a home, a boat or a house upgrade. At the start of a new place they pick which of three it is.
- Never a chore. Someone who never picks gets the usual order, and nothing waits for a choice.
- A choice changes what's built, never how much. Costs go by position, and planks already laid count toward whatever is picked.
- What's finished can't change, and nothing standing moves. The pier always comes first. Each repair rises on its own ruin.
- Every place still gets all twelve of its builds. A place that's passed over is offered again next time.
- Only the picks are saved (`harbor.buildPicks`, `harbor.placePicks`). One that isn't possible is skipped. Never renumber the slot codes.
- Each choice shows the real model. `Scripts/build_pictures.py` makes the pictures. Run it after changing a building.
- Every building has one oversized thing that says what it is: an anvil, a teapot, an open book. A different roof isn't enough. Test a new one with its picture shrunk to 50 pixels, no name, shown to someone who hasn't seen it.
- Tapping anything on the island says its name and what it's for.
- A friend's visit still shows the usual order, because the link only carries counts.

### The street plan (`HarborPlan.swift`)
- One island. The fortress is in the middle, two avenues cross at it, and square rings of plots go around it, each with a wall and gates. Everything lines up and faces the sea.
- A building never moves once it's up. Empty plots are pegged out, so what's coming is visible.
- Walls go up with the fortress: timber, stone, then white and gold.
- From the third ring, plots are handed out a place at a time. Each place has its own ground, roofs and buildings, so no two look alike.
- The first homes are the founder's: hut, tall timbered house, stone manor, or treehouses for the ranger. After that every place has a house of its own shape (`IslandHomes.swift`): apples, barns, toy blocks, pagodas, mushrooms. Each level is taller on the same plot, and the third has gold and a flag.
- Each ring's wall towers have their own kind of top. The four big defenses stand on the corners of the second wall.
- Decorations only stand in set spots. Nothing is scattered.
- Players with an older island see the move to the new plan once.

### The fortress (`HarborFortress.swift`)
- It stands in the middle of the island and it's the player's own: one building, eight levels, wood to stone to towers to gold. Each level is a different building, taller than the last, never the old one with a new roof.
- Every point the island earns raises it. 30 points for the first level, 5,000 for the last. Each climb is longer than the one before.
- A new level waits until the player is there. The camera flies in, the old one shakes apart, the new one slams down, then a card says what it is and what's next.
- Only the last level watched is saved (`harbor.fortressRevealed`), and it's a floor: a correction to the points never takes a level back.
- With Reduce Motion on, it changes in place.

### One workout never stops building
- The first week's camp costs at most 40 points. Every point after it builds the village, the same day.
- Something small lands every 15 points (`HarborKeepsakes.swift`), between the bigger builds. When every spot is full, they come back in new colors.
- The weekly goal fits the person (`WeekProgression`). Raises stop at 90% of the middle of the last four full weeks. Two weeks in a row beaten by 30% raise it 15% a week until it catches up. After a miss it eases toward the same 90%, by at most 15% a week, once there are three full weeks to go by. Weeks with no points don't count as usual.
- Misses never ease a goal below 75, the vigorous minutes health guidelines ask for, unless it started lower.
- The starting goal leans on real Health data, rest days included (`OnboardingCalibrator`).
- A brisk walk earns half a point a minute, from 40% of heart rate reserve, when the resting heart rate is known. Outside a workout each reading counts for a minute at most.
- A quarter, half and three quarters of the goal each get a small moment, on the phone and the Watch. No chests for these: a goal raised midweek would take them back.
- The stretch goal is one and a half times the weekly goal. Past the weekly goal there's a bonus chest every half goal (`GoalMarks`), up to ten.
- The first week's goal is never less than half a full week, however late in the week someone signs up.
- The live card and the Watch name the next thing coming and the minutes to go. The camera goes to each thing as it lands.
- A goal reveal during a workout goes away by itself. Nobody has a hand free.
- Changing the goal after meeting it starts next week, so nothing is taken back.

### Something new for months (`HarborChapters.swift`)
- **Every day:** a new animal waits at the shore. Ten points or a lift that day and it moves in for good. A rest day costs nothing; it waits. 24 kinds, three coats, then six things to wear: 216 before one repeats.
- **Every few weeks:** after the 11 repairs, a new place with four buildings of its own and its own roofs. 12 places. At the usual goal that's about a year; at 300 points a week, about nine months.
- **Every four weekly goals:** one part at a time, a wonder goes up. 12 of them, after the ordinary landmarks.
- **Every season:** snow, blossom, high summer, turning leaves, by the date and the hemisphere.
- After the last place the island starts over with second ones of each. Build names never repeat.
- Only `harbor.animalDays` is saved, and days are only ever added. The rest is worked out from week history.
- The animals' pictures are drawn from the models by `Scripts/animal_pictures.py`. Run it after changing one.

### Art bar (non-negotiable for “not slop”)
- Pier = packed planks under buildings that belong on it.  
- No free-floating pads for dock buildings.  
- No mystery ellipses / gray tubes.  
- Dam fully on-canvas.  
- Walkers stay on wood/sand.  
- Home porthole = same world, quieter (no badge clutter).  
- First-spark ceremony and lit hearth must pass the same visual bar.

---

## 9. Main screen (Home) composition

**One composition, first viewport:**
1. Thin chrome (stock + week score + You)  
2. Optional single alert strip (Health / welcome back) — **only its own height**  
3. **STOKE** (brand hero) + one short line  
4. Week ring with shore porthole + white score on water  
5. One next-quest chip  
6. Week day strip  

**Do not:** flexible Spacers above the hero; stacked white document cards; cryptic stage codes without words.

---

## 10. Brand & visual kit (“mine,” not low-budget)

### Voice
Short, shore-concrete, respectful. No gym-bro shame. No fake science.

### Type
- Display: existing Stoke display face for **STOKE** and big numerals only.  
- UI: Stoke UI fonts — never default to Inter/system for marketing surfaces.  
- Avoid cream+terracotta “AI brochure” look on Home; Home is **lake**.

### Color
Lake deep → mid water → shore sand. Ember only for effort/week fire. Terracotta for alerts, not chrome.

### Cards / chrome
- On water: glass / dark translucent chips, light type.  
- On parchment sheets (Profile, legal): cream + ink, restrained.  
- Radius continuous, 1pt strokes, no multi-shadow stacks, no purple glow.

### Icon / mark (direction)
Simple shore mark: flame on water, or pier + spark. Must read at small size. Prefer one mark used as app icon, Home wordmark spacing, and empty-state glyph — not three unrelated logos.

### Professional bar
- Align columns; one accent per surface.  
- Empty states explain the next human action.  
- Health problems name the **Watch** cause when steps prove sync works.

---

## 11. Snapshot / review checklist (before every ship)

Capture Home + Camp + First Spark (if shipping ceremony) and reject the build if any fail:

- [ ] No large empty band between chrome and STOKE  
- [ ] Week score readable on water  
- [ ] Porthole shows recognizable shore (not floating badges)  
- [ ] Camp: pier continuous; Landing Dock on wood  
- [ ] Camp: obvious next fix / project  
- [ ] Stock numbers match pre-update save (spot-check wood/stone/buildings)  
- [ ] Health banner absent ⇒ layout still tight  
- [ ] Health banner present ⇒ one strip, not a layout earthquake  
- [ ] First spark: fire reads as fire; people read as people; no SF-Symbol toast substitute  
- [ ] Cold start: Health permission asked once for **all** types before live use  

**Progress safety check:** wood, stone, built list, week points, hearthLit unchanged across the install.

---

## 12. Near-term build order

1. ~~Dual track: steps/stairs → village haul only~~  
2. ~~Home live poll tightened for in-session runs~~  
3. Full Health auth up front + existing-user catch-up  
4. Workout Health backfill (cardio/strength floors when live HR missed)  
5. First-spark ceremony (fire + people) — art bar green  
6. Camp “broken checklist” HUD  
7. Brand pass: icon mark + Home wordmark lockup  
8. Art pass until snapshot checklist is green  

---

## 13. What we will not do

- Multiplayer theft / social pressure as the core loop  
- Resetting camps to “fix” art  
- Making steps the streak  
- Hiding Health failures behind a quiet zero  
- Shipping Home that only works when an alert fills the gap  
- Treating a missed live HR stream as “that workout didn’t happen” when Health still has it  
- Asking for new Health types mid-workout  

---

*This document wins arguments. If a feature fights §2, §3, or §5, cut the feature.*
