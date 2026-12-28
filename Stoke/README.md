# Stoke

Stoke is an iPhone and Apple Watch fitness app that turns heart-rate minutes from Apple Health into weekly points. Those points rebuild a 3D island village around a fortress. It is designed for people starting from low activity or returning after a break.

<img src="docs/home.png" alt="Stoke home screen" width="320">

## Highlights

- **Adaptive weekly goals.** The starting goal comes from age, activity level, and up to 14 days of Health history. It then follows what the person actually does.
- **Heart-rate scoring.** Minutes earn 1, 2, or 3 points depending on effort, with smoothed zone edges and credit for recorded workouts when readings are sparse.
- **Live sessions.** The Watch app and Bluetooth heart-rate bands stream readings so points climb every second.
- **A generated 3D island.** Buildings, villagers, animals, terrain, and seasons are built in code with RealityKit.
- **On-device privacy.** No accounts, servers, analytics, or ads.

## Tech stack

Swift, SwiftUI, SwiftData, HealthKit, WatchConnectivity, Core Bluetooth, RealityKit, XCTest, and XcodeGen.

## How it works

| Area | Behavior |
|---|---|
| Points | A walk earns 1 point a minute once heart rate rises. Easy effort also earns 1, tempo 2, and brisk or harder 3. Zones use heart-rate reserve when a resting heart rate is available. |
| Workouts | Recorded strength and cardio workouts get a minimum credit when heart rate is low or missing. |
| Weeks | Sunday to Saturday. A short first week is prorated, but never below half a full week. |
| Goals | Goals rise gradually after met weeks and ease after missed ones, settling near 90% of a typical recent week. Weeks with no Health data are paused. |
| Island | New players start shipwrecked. Points build a camp, repair 11 ruins, and then open 12 new districts. Each met week raises a landmark. |
| Rewards | Chests for time in heart-rate zones, optional side quests, and an animal for each active day. Nothing is for sale. |
| Reminders | At most one local notification a day, between 9 am and 8 pm, when behind pace. |

See [docs/STOKE_DESIGN.md](docs/STOKE_DESIGN.md) for the island economy and design rules.

## Architecture

- `Shared/` holds scoring, zones, and Watch messages used by both apps.
- `Stoke/Services/ProgramStore.swift` owns the week, scoring, persistence, and the island state.
- `HealthDataSource` abstracts HealthKit, and the clock and storage are injectable, so the whole app can be simulated in tests.
- `Stoke/Models/Harbor*.swift` derives the island from week history. Only player choices are stored.
- `Stoke/Views/Harbor/Island/` builds the 3D scene procedurally.
- `StokeWatch/` runs a workout session, scores it on the wrist, and streams readings to the iPhone.

## Reliability

- Saved points appear immediately on launch, and an empty Health read never overwrites a scored day.
- Weeks close only when Health can be read. Closing saves history before marking the week done, so an interruption can't double count.
- Workouts that sync late reopen weeks from the last 14 days.
- Live sessions survive dropouts of up to 10 minutes and a force-quit.
- `SaveVault` keeps recovery copies on the device, and `IslandAnchor` keeps anything an earlier build had already shown.

## Getting started

Requires Xcode and an iPhone on iOS 17 or later. The Watch app requires watchOS 10 or later.

```sh
xcodegen generate   # optional; Stoke.xcodeproj is checked in
open Stoke.xcodeproj
```

Set your signing team and run the `Stoke` scheme on a device to use real Health data.

## Testing

```sh
xcodebuild test -project Stoke.xcodeproj -scheme Stoke \
  -destination 'platform=iOS Simulator,name=iPhone 17' CODE_SIGNING_ALLOWED=NO
```

The suite has 448 tests. `StokeTests/Support/SimulatedWorld.swift` runs the real `ProgramStore` and SwiftData code against a fake Apple Health and a controllable clock, so months of use take minutes to test. The suite covers scoring, goal changes, late syncs, persistence and recovery, live-session dropouts, Bluetooth band behavior, island growth, and a seeded chaos simulation.

## Demo mode

Debug builds accept launch arguments for previewing the app without a Watch, such as `-stokeDemo -demoWeeks 8 -demoFounder fisher -demoScreen harbor`. See `Stoke/Debug/DemoMode.swift` for the full list.

## Privacy and terms

- [Privacy Policy](docs/PRIVACY_POLICY.md)
- [Terms of Service](docs/TERMS_OF_SERVICE.md)

Stoke is a fitness app and is not medical advice. Heart-rate zones are estimates. The Lilita One and Rubik typefaces are used under the SIL Open Font License 1.1 (`Stoke/Resources/Fonts/LilitaOne-OFL.txt` and `Stoke/Resources/Fonts/Rubik-OFL.txt`).
