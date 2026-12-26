# Stoke

Weekly heart-rate goal for building a cardio base. Stoke reads heart rate from Apple Health (usually an Apple Watch), turns minutes in each effort zone into points, and gives you one goal to meet per week. Every point also helps bring an abandoned island back to life. Built for people starting from low activity.

## How it works

| Piece | Behavior |
|-------|----------|
| Points | Per-minute points from heart-rate zones: ~1 pt/min easy aerobic, ~2 pt/min tempo, ~3 pt/min brisk and very hard (readings above ~110% of estimated max are treated as sensor glitches and earn nothing). A recorded strength workout of 10+ minutes counts for at least 1 pt/min (up to 45 min), topping up whatever its heart rate earned, so lifting is never worth nothing. Zones use heart-rate reserve (Karvonen) when Apple Health has a resting heart rate, otherwise % of max. |
| Weeks | Sunday to Saturday. The first week is prorated through Saturday. |
| Goal | Set at onboarding from age, activity level, and up to 14 days of Health history. Rises 1.5–5% after a met week (once by about 12% if the first week's goal was clearly too low), and eases 8% after two missed weeks in a row. Weeks when Health sent nothing are paused, not missed. You can also set it by hand in Settings. |
| Pace | A marker on the week's ruler shows where you'd be on pace, plus a one-line status ("About 6 pts to match today's pace"). |
| Today | Points so far plus minutes by zone ("12 min easy · 8 min tempo"). |
| Recap | When a week closes, Home shows last week's result and next week's goal for a few days. |
| Rewards | Week streak, badge tiles for met weeks, milestones. |
| Harbor | The island starts broken and abandoned. Points lay planks, and the first 11 builds each repair a ruin: the pier, boats, workshops and three homes. The ground greens around every repair, and two people move in with each home. After that, new homes go up on new land that joins the island, and older homes are upgraded in place. A met week raises a landmark. A missed week brings a shark that takes fish. Buildings are never taken away. |
| Island life | Points send crewed boats out for fish. Everyone eats first; with a week of food stored, a trader swaps the spare for extra planks. Planks become homes and boats, homes bring people, and people crew the next boat. You can see them work. It runs itself. |
| First week | A new player starts shipwrecked: campfire, salvage, lean-to, fishing spot, then a raft when the first goal is met. |
| Chests | One for every 30 zone minutes (up to 12 a week). 44 collectibles. Duplicates become planks. Nothing is for sale. |
| Side quests | Optional each week: intervals, one long easy session, two strength sessions. Each adds a building. |
| Live | The Watch app, or a Bluetooth heart-rate band, sends heart rate during a session. A reading shows as it arrives and points climb every second. Warm-up shows how far heart rate is from the easy zone, and a recap shows what the session came to. |
| Reminders | At most one gentle notification a day, 9am–8pm, only when you're behind pace. Asked for at the end of onboarding. |

## Reliability

- Points are cached per day, so Home still shows numbers if Health is briefly unreadable.
- Weeks are only closed when Health can be read (not while the phone is locked during a background update). If Health returns errors, closing waits for a good read (up to 30 days). If Health has nothing at all for the week, it waits 3 days in case a Watch is late to sync.
- Health background delivery refreshes the week when new heart-rate samples arrive. Observers are registered at app launch, and iOS is told the work is done only after the refresh finishes.
- A saved day is never overwritten with 0 when Health returns an empty result (revoked access, a mid-sync Watch, a read glitch).
- Saved points show immediately on launch, before Health answers. Refreshes asked for mid-refresh run again instead of being dropped.
- Live readings are scored in memory on top of the last Health read, so points never wait for Health. Today's number only goes up.
- A session survives dropouts of up to 10 minutes and a force-quit. Watch messages are judged by when they were sent, so a late "ended" can't stop a newer session. The two copies of each Watch reading are kept once.
- Live progress is written every 15 seconds and when the app leaves the screen.
- Closing a week saves history, then profile, then the "closed" marker, and skips a week already in history, so an interrupted close can't double count a streak.

## The harbor

- `HarborState` works the whole harbor out from week history each time. Only the founder, the start type, which landmarks were already shown, and a display cache are saved, so the harbor can't drift from the week log.
- Founder (fisher, builder or ranger) changes what gets built and how raids behave. It never changes how fast effort lays planks.
- Rules: `Harbor.swift`, `HarborShipwreck.swift` (first week), `HarborCollection.swift` (chests, founders), `HarborActivity.swift` (side quests). The 3D island is drawn in code under `Views/Harbor/Island`.
- `HarborLand.swift` is the shape of the land: the ragged first island and the districts that join it. Buildings, walkers and the terrain all read ground height from it, so nothing floats. `HarborLayout` decides what stands where, including the ruins (`IslandRuins.swift`).
- The older wood-and-stone camp is in `Archive/Settlement` and isn't built.

## Watch app

`StokeWatch` runs a workout session, sends heart rate to the phone, and saves the workout to Apple Health. It scores the session itself with the same code (`Shared/`), so zone, points and progress show on the wrist even away from the phone, with a tap for each point and each zone reached. Age, resting heart rate and the week's numbers come from the iPhone after Stoke has been opened there once. watchOS 10+. It is embedded in the iPhone app, so it installs with it.

## Keeping data across updates

- Profile, goal, streaks and badges live in UserDefaults (`ProgramStore.Keys`). Never rename a key. Add a step to `runDataMigrations()` and bump `currentDataVersion` when a value's meaning changes.
- Week history, recaps and the per-day point cache live in SwiftData, versioned in `StokePersistence.swift` (`StokeSchemaV1` + `StokeMigrationPlan`). Before changing a model, freeze the old shape as a new schema version and add a migration stage. New properties need a default value.
- If the store can't be opened, the files are copied to `Application Support/StoreBackups/<timestamp>` and the app starts on a fresh store instead of crashing. Day points rebuild from Health.

## Install

Requires an iPhone with Apple Health (iOS 17+). Heart-rate data normally comes from an Apple Watch.

```bash
cd Stoke && xcodegen generate   # optional, the .xcodeproj is checked in
```

Open `Stoke.xcodeproj`, set your signing team (HealthKit capability + background delivery are in `Stoke.entitlements`), run on a device.

Wellness app only, not medical advice. Heart-rate zones are estimates.

## Testing

The suite simulates months of use in a few minutes, with no phone, Watch, or waiting.

```sh
xcodegen generate
xcodebuild test -project Stoke.xcodeproj -scheme Stoke \
  -destination 'platform=iOS Simulator,name=iPhone 17' CODE_SIGNING_ALLOWED=NO
```

How it works: the app reads heart rate through `HealthDataSource`, tells time through an injectable clock, and saves
through an injectable `UserDefaults` and SwiftData store. Tests plug in a fake Apple Health (`FakeHealth`) and a controllable
calendar, then run the real `ProgramStore` and SwiftData code against them (`StokeTests/Support/SimulatedWorld.swift`).

- `JourneyTests`: hand-calculated multi-week stories (first-week proration, goal changes, misses, streaks, weeks the app was never opened, New Year and daylight saving).
- `ResilienceTests`: Health errors, empty reads, locked phone, permission failures, app killed mid-close, simultaneous refreshes.
- `PersistenceTests`: force-quit and relaunch, an install from before versioning (pins every saved key name), corrupt history file, delete-all.
- `ChaosSimulationTests`: a perfect user versus a chaotic one (skipped days and weeks, force-quits, locked phone, Health errors) living the same workouts. Both must end with identical history, streaks, goals, and harbor. A failure prints the seed to replay.
- `HarborTests`, `HarborRewardsTests`, `ShipwreckTests`: ruins and repairs, new land, home upgrades, landmarks, sharks, chests, and the first week.
- `ScoringTests`, `StrengthAndIntensityTests`, `CalendarTests`: the points math, lifting credit, and the calendar.
- `LiveSessionRobustnessTests`: dropouts, late and repeated Watch messages, force-quits, midnight, and Health being slow mid-session.
- `LivePerformanceTests`: a year of history and a week of dense readings must not slow down a live session.
- `LiveHeartRateTests`, `WatchSyncTests`: live sessions, and warning when a Watch stops syncing without scaring anyone on a rest day.

Before shipping an update that touches saved data, run the suite, and add a test that loads a store in the *previous* shape.
