# HyroxPace

Plan a Hyrox race on your iPhone, then follow it on your Apple Watch.

An independent personal project. Not affiliated with or endorsed by HYROX.

## iPhone

1. **Which race.** Singles or doubles, women, men or mixed, open or pro. Shows the weights for each.
2. **Who's racing.** Names, and how good each person is at running and each station.
3. **Goal time.** Down to the fastest finish recorded in that division.

The app builds a full plan that adds up to the goal exactly. Then change anything:

- **Stations:** the time, how much each partner does, how many times you switch, who starts, and the size of every turn. Solo, the same bar breaks the work into sets.
- **Runs:** all eight together, or one at a time.
- **Getting in and out:** the time between runs and stations.

If your changes miss the goal, "Adjust the rest" moves everything you haven't set by hand.

## Watch

The plan arrives from the phone on its own, and the watch keeps a copy, so the phone can stay in your bag. A plan sent mid-race waits for the next one.

The screen fills with color as the station goes by: yellow for the first athlete, blue for the second, grey when both run. In a break it drains. It flashes red when you're over time.

| Position | Content |
|----------|---------|
| Top | Estimated finish time |
| Above center | Who's working and the station (Sam · Ski) |
| Center | Progress, or the break countdown |
| Bottom | Who's next |

Double-tap or hold to start, then again at the end of each station. After the finish, the same thing resets it.

The watch paces by time against the plan. It does not measure distance.

## How a plan is suggested

- **Times** start from the average splits of people who finished near your goal in the 2025/26 season ([singles](https://userivo.app/guides/hyrox-splits), [doubles](https://userivo.app/guides/hyrox-doubles)). A strong station gets a bit less time and a weak one a bit more.
- **Pro doubles splits aren't published.** Those are an estimate: open doubles, shifted by how pro singles differ from open singles.
- **Splits** are my own rule of thumb: even if you're equal, 60/40 if one of you is a level stronger, about 70/30 for two levels. In mixed, he starts as the stronger one on sleds, farmers and lunges. Change it if that's wrong.
- **Runs** are level, with a slower last one. In doubles you have to run together, so the slower runner sets the pace.
- **Lower limits** are the [fastest recorded splits](https://hybridracedata.com/hyrox-world-records) for each division.
- **Weights and rules** are from the [2026/27 rulebook](https://maintain.hyrox.com/rulebooks/HYROX_RulebookDoubles_EN.pdf).

## Code

- `Shared/` is used by both apps: `Division` (weights and limits), `RacePlan` (the plan), `PlanBuilder` (suggestions).
- `HyroxPaceiOS/` is the phone app, `HyroxPace/` is the watch app, `HyroxPaceTests/` checks that every division adds up at every goal.

## Install

```bash
cd HyroxPace && xcodegen generate
```

Open `HyroxPace.xcodeproj`, pick the `HyroxPace` scheme and your iPhone, run. Then install the watch app from the iPhone's Watch app, under Available Apps. Requires iOS 17 and watchOS 9.

Debug builds can open anywhere. Watch: `HYROX_STATION=1 HYROX_AT=0.4`, or `HYROX_AT=break`. Phone: `HYROX_NEW=1 HYROX_STEP=2`, or `HYROX_OPEN=row`. `HYROX_EXAMPLE=1` loads the example plan on either.
