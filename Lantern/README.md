# Wicknight

Wicknight is a party game for 5 to 10 people sharing one phone. Most players are Villagers. One or two are Hunters. One is the Seer, and one is the Guardian. At night the phone goes around and each role takes a secret action. In the morning the table talks and votes someone out.

The village wins when no Hunters remain. The Hunters win when they are at least as many as everyone else.

## How it works

- The app is written in SwiftUI and runs on iOS 17 and later.
- `Rules.swift` holds the night actions, the vote, and the win checks.
- Each person sees only their own night turn.
- Names stay on the phone for the current game. The app collects no data.

## Build and run

1. Install Xcode 16 or later.
2. Open `Lantern.xcodeproj`.
3. Choose an iPhone simulator and press Run.

The Xcode project is generated from `project.yml`. After changing that file, run `xcodegen generate`.

## Test

```sh
xcodebuild test -project Lantern.xcodeproj -scheme Lantern \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro Max'
```
