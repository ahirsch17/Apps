# Ayes

Ayes is a party game for 5 to 10 people sharing one phone. Most players are Wardens. A smaller group are Shadows, and one Shadow is the Mask. The council elects a president and a clerk, then those two enact an open card or a closed card.

Wardens win with five open cards, or by removing the Mask. Shadows win with six closed cards, or if the Mask is elected clerk after three closed cards have been enacted.

## How it works

- The app is written in SwiftUI and runs on iOS 17 and later.
- `Rules.swift` holds the seats, the vote, the cards, and the powers.
- The phone is passed for every secret: a seat, a vote, the cards, and a power.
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
