# Encrypted

Encrypted is a party word game for iPhone. Two teams, Green and Purple, race to find their hidden agents on a board of 25 words. Each team's handler gives one-word clues, and teammates guess which words belong to them. Opening the mole loses the game.

The board has nine agents for the starting team, eight for the other, seven civilians and one mole. Each clue allows its number of guesses plus one, and a team must guess at least once before ending its turn. The app rejects clues that reuse or share a root with a word still showing. Earlier clues can be looked up during the game. Optional expert rules add 0 and unlimited clues and a penalty for unfair clues.

You can put the board on a TV and keep the secret colors on one phone, or pass a single phone around the table.

## How it works

- The app is written in SwiftUI and runs on iOS 17 and later.
- `GameLogic.swift` holds the rules: dealing, clues, turns, the timer and winning.
- `GameStore.swift` keeps the current game and saves it on the device, so a game can be continued later.
- When the phone is mirrored to a TV, iOS gives the app a second screen. `TVScene` draws the public board there, and `TVKeyView` shows the secret colors only on the phone.
- `TVLink` hides those colors whenever the TV disconnects or the app leaves the foreground.
- The optional team split keeps typed names in memory only. The app collects no data.

## Build and run

1. Install Xcode 16 or later.
2. Open `Encrypted.xcodeproj`.
3. Choose an iPhone simulator and press Run.

The Xcode project is generated from `project.yml`. After changing that file or adding files, run:

```sh
xcodegen generate
```

## Test

Press Command-U in Xcode, or run:

```sh
xcodebuild test -project Encrypted.xcodeproj -scheme Encrypted \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

Unit tests cover the rules, saving and the TV connection. UI tests play full games in both modes. In debug builds, the UI tests can stand in for a TV, so no external display is needed.

## Credits

The Barlow Condensed font is used under the SIL Open Font License. See `Encrypted/Fonts/OFL.txt`.

The sound effects were synthesized for this game. The character art was made with an AI image generator.
