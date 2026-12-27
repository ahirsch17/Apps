# HyroxPace

Apple Watch app that paces two athletes through a Hyrox race. One screen, one tap.

## Watch

The screen fills with color as the station goes by: yellow when Alex is working, blue when Ty is, grey when both run. In a break it drains. It flashes red when you're over time.

| Position | Content |
|----------|---------|
| Top | Estimated finish time |
| Above center | Who's working and the station (Alex · Ski) |
| Center | Progress, or the break countdown |
| Bottom | Who's next |

- Double-tap or hold to start, then again at the end of each station.
- No menus or other screens.

## iPhone

The whole race on one page: finish time, all 16 stations, and a bar for who does which part. The button for installing the watch app goes away once it's installed.

## Buffers

- 20s after runs
- 15s after stations
- No buffer before the opening run

## Behavior

- Pacing: `progress = elapsed * (target_work / target_duration)`
- An early double-tap stops pacing and starts the next buffer immediately
- If pacing finishes before you tap, the screen flashes red until the next double-tap
- Finish estimate updates after each station: `estimate += actual - planned`

## Default pace plan

- Runs: 8:30/mi (5:17 per 1K)
- Row: 4:30
- Wall balls: 4:00 (100 reps)
- Sled push: 2:50 / pull: 4:00
- Plan target: about 1:19:31 including buffers

## Install

```bash
cd HyroxPace && xcodegen generate
```

Open `HyroxPace.xcodeproj`, pick the `HyroxPace` scheme and your iPhone, run. The watch app is embedded in the iPhone app; install it from the iPhone Watch app under Available Apps. The `HyroxPaceWatch` scheme runs directly on a watch or watch simulator.

Requires iOS 17+ / watchOS 10+. The watch app runs independently once installed.

Debug builds can open at any point in the race: `HYROX_STATION=1 HYROX_AT=0.4`, or `HYROX_AT=break`.
