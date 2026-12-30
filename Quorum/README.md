# Masknight

Masknight is a party game for 5 to 10 people sharing one phone. Most players are Wardens. A smaller group are Shadows, and one Shadow is the Mask. Each round the table votes yes or no on a president and a clerk. If the vote passes, those two play one card.

An Open card helps the Wardens. A Closed card helps the Shadows. Wardens win with five Open cards, or by removing the Mask. Shadows win with six Closed cards, or if the Mask is elected clerk after three Closed cards have been played.

## How it works

- The app is written in SwiftUI and runs on iOS 17 and later.
- `Rules.swift` holds the teams, the vote, the cards, and the special actions.
- The phone is passed for every secret: a team, a vote, the cards, and a special action.
- Names stay on the phone for the current game. The app collects no data.

## Build and run

1. Install Xcode 16 or later.
2. Open `Quorum.xcodeproj`.
3. Choose an iPhone simulator and press Run.

The Xcode project is generated from `project.yml`. After changing that file, run `xcodegen generate`.

## Test

```sh
xcodebuild test -project Quorum.xcodeproj -scheme Quorum \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro Max'
```
