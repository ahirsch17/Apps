# Stoke Design

Stoke turns heart-rate minutes from Apple Health into weekly points that rebuild an island village around a fortress. It is built for people starting from low activity or coming back after a break.

## Principles

- **One clear goal.** Meet this week's points target. Rest days are fine.
- **Visible progress.** Effort shows up on the island within minutes, and something small lands every 15 points.
- **Encouraging, not punishing.** A missed week brings sharks that take fish. Buildings are never taken away.
- **Honest Health data.** Points come from heart rate and recorded workouts. Steps never earn points.
- **Explain missing data.** When heart rate stops arriving, Home says why and how to fix it.
- **Permissions up front.** Every Health type Stoke reads is requested once during onboarding.
- **Progress survives updates.** Saved keys are never renamed or reset.

## Health data

Stoke reads heart rate, resting heart rate, workouts, and the time of the latest Apple Watch step sample. Steps are used only to tell whether the Watch is still syncing.

| Situation | What Stoke does |
|---|---|
| Watch heart rate paused while steps still arrive | Explains the likely Watch setting and offers a live session |
| Health returns nothing for a day already scored | Keeps the saved points |
| A recorded workout has sparse heart rate | Estimates effort from the readings it has, or credits the workout's duration |
| A strength workout has low heart rate between sets | Tops it up to at least 1 point a minute |
| A band syncs after its week closed | Reopens weeks from the last 14 days; goals already shown stay |
| Two apps log the same workout | Counts only the larger credit |

## Devices

| Source | How it reaches Stoke |
|---|---|
| Apple Watch | Live through the Stoke Watch app, or through Apple Health |
| Bluetooth heart-rate bands and chest straps | Live over the standard Bluetooth heart-rate service |
| Other wearables, such as Garmin, Whoop, and Hume | Through Apple Health once their own app syncs |

Device names describe compatibility only. Stoke is not affiliated with their makers.

## The island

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
- Every point the island earns raises it. 40 points for the first level, 8,000 for the last. Each climb is longer than the one before. At an ordinary week the stone walls come around week six, and the crown near a year.
- A new level waits until the player is there. The camera flies in, the old one shakes apart, the new one slams down, then a card says what it is and what's next.
- Only the last level watched is saved (`harbor.fortressRevealed`), and it's a floor: a correction to the points never takes a level back.
- With Reduce Motion on, it changes in place.

### One workout never stops building
- The first week's camp costs at most 40 points. Every point after it builds the village, the same day.
- Something small lands every 15 points (`HarborKeepsakes.swift`), between the bigger builds. When every spot is full, they come back in new colors.
- The weekly goal fits the person (`WeekProgression`). Raises stop at 90% of the middle of the last four full weeks. Two weeks in a row beaten by 30% raise it 15% a week until it catches up. After a miss it eases toward the same 90%, by at most 15% a week, once there are three full weeks to go by. Weeks with no points don't count as usual.
- Misses never ease a goal below 75, the vigorous minutes health guidelines ask for, unless it started lower.
- The starting goal leans on real Health data, rest days included (`OnboardingCalibrator`).
- A walk earns a point a minute once heart rate is clearly up: from 20% of heart rate reserve when the resting heart rate is known, and from about 52% of estimated max when it is not. Ten minutes brings the day's animal. A continuous stream counts the time between readings. A background check several minutes later counts for one minute at most, even if the next check is also up. A recorded walk with thin heart rate is credited from the workout.
- A quarter, half and three quarters of the goal each get a small moment, on the phone and the Watch. No chests for these: a goal raised midweek would take them back.
- The stretch goal is one and a half times the weekly goal. Past the weekly goal there's a bonus chest every half goal (`GoalMarks`), up to ten.
- The first week's goal is never less than half a full week, however late in the week someone signs up.
- The live card and the Watch name the next thing coming and the minutes to go. The camera goes to each thing as it lands.
- A goal reveal during a workout goes away by itself. Nobody has a hand free.
- Changing the goal after meeting it starts next week, so nothing is taken back.

### Something new for months (`HarborChapters.swift`)
- **Every day:** a new animal waits at the shore. Ten points or a lift that day and it moves in for good. A rest day costs nothing; it waits. 24 kinds, three coats, then six things to wear: 216 before one repeats.
- **The first weeks:** the pier and the next repair stay cheap, so the first workouts finish something. The other repairs climb in cost, and mending the village lasts several weeks. The lighthouse and the harbor wall wait until then.
- **Every few weeks:** after the 11 repairs, a new place with four buildings of its own and its own roofs. 12 places. At the usual goal that's about a year; at 300 points a week, about nine months.
- **Every four weekly goals:** one part at a time, a wonder goes up. 12 of them, after the ordinary landmarks.
- **Every season:** snow, blossom, high summer, turning leaves, by the date and the hemisphere.
- After the last place the island starts over with second ones of each. Build names never repeat.
- Only `harbor.animalDays` is saved, and days are only ever added. The rest is worked out from week history.
- The animals' pictures are drawn from the models by `Scripts/animal_pictures.py`. Run it after changing one.

### Story (`HarborStory.swift`)
- Villagers have names, and the first castaway tells the island's story on Home.
- The story is worked out from what stands on the island, so nothing extra is saved.

## Voice and visuals

- Short, concrete, respectful copy. No shame and no medical claims.
- The interface is styled like the island: a warm sand page, cream panels with ink outlines and hard shadows, chunky pressable buttons, and outlined progress bars. Shared components live in `Stoke/Views/Logbook/Logbook.swift`.
- Lilita One sets headings and big numbers, and Rubik sets body text. Both are used under the SIL Open Font License 1.1.
- The 3D island is generated in code with RealityKit under `Stoke/Views/Harbor/Island`.

## Save safety
- `SaveVault` keeps copies of the whole save beside the database, plus the last one from before each update. An empty database is refilled from them.
- `IslandAnchor` remembers what each build showed. If a new build would show less, the difference is kept as a credit (`IslandKeep`). Chest contents and standing builds from earlier builds stay as they were.
- Every new `ProgramStore.Keys` entry goes in `Keys.all`, so the recovery copies carry it. Saved JSON types decode missing fields with defaults.
- Traveling to another time zone moves saved days and weeks onto the same calendar dates.
- Bump `CURRENT_PROJECT_VERSION` with every release: that's how an update is noticed.
- Delete all Stoke data removes the recovery copies, live readings, and the Watch profile.
