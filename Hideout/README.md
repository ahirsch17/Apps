# Hideout

Hideout is a native iOS party game for 3 to 8 players in the same room. Everyone is dealt the same secret place and a role there, except one player, the spy. Players ask each other yes-or-no questions and try to agree on who the spy is, while the spy tries to work out where everyone is.

## Rules

- **Places.** 30 places, listed in How to play and from the map button in the lobby so everyone can learn them before the first round.
- **Roles.** Each player who knows the place gets a different role there. The host can turn roles off.
- **Questions.** The player whose turn it is picks someone and asks one yes-or-no question. That person answers yes or no, then asks someone else, but can't ask straight back. Last round's spy asks first.
- **Accusations.** Each player, including the spy, may stop the clock once a round to name a suspect. Everyone else votes. One no restarts the clock; agreement from everyone reveals the suspect.
- **Time up.** Players each get a turn, in order around the table, to name a suspect. If none is agreed on, the spy wins.
- **The spy.** While the clock is running, the spy may step forward and make one guess at the place.
- **Scoring.** A table win gives each agent 1 point, or 2 for the player who accused the spy. A spy win is worth 2 points for going uncaught and 4 for a wrong accusation or a right guess. Games run 1 to 10 rounds, 5 by default.

The game runs entirely on the players' iPhones. There is no backend, no account, and no internet connection required.

## Highlights

- **Serverless multiplayer.** The host's iPhone runs the authoritative game. Nearby iPhones find it with a six-character code and connect over encrypted Multipeer Connectivity sessions.
- **Secrets stay secret.** Each player receives only what they are allowed to see. The spy never receives the place, and other players learn the spy's identity only when the round ends.
- **Resilient connections.** Players who drop out mid-round keep their seat and role, reconnect automatically, and receive the result if the round ended while they were away.
- **Solo practice.** A practice mode seats three computer players. Every question is answered yes or no, each answer fits several places, and the computer players reason only from what they know.
- **Accessible layout.** Screens adapt to small iPhones and large Dynamic Type sizes.

## Architecture

```
SwiftUI views ──► HideoutStore ──► GameLink
                                     │
                                 NearbyLink
                          ┌──────────┴──────────┐
                      HostRoom             PeerTransport
                   (game rules)        Multipeer / Loopback
```

| Component | Responsibility |
| --- | --- |
| `HostRoom` | Authoritative state machine: seating, roles, question turns, accusations, votes, guesses, scoring, timers, and host-only controls. |
| `NearbyLink` | Implements `GameLink` for both host and guest, with heartbeats and automatic reconnection. |
| `PeerTransport` | Star-topology transport. `MultipeerTransport` is used in the app; `LoopbackTransport` in tests and practice. |
| `Room` | The client's view of the game, built only from events sent by the host. |
| `HideoutStore` | Connects the views to the link and turns failures into readable messages. |

Players are identified by their connection rather than by a name in the message, and a per-session token lets a returning player reclaim their seat.

## Getting started

Requirements: Xcode 16 or later, iOS 17+, and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
xcodegen generate
open Hideout.xcodeproj
```

Run the tests:

```sh
xcodebuild test -project Hideout.xcodeproj -scheme Hideout \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

Debug builds accept `-hideoutDemo <scene>` (`menu`, `lobby`, `card`, `agent`, `spy`, `spyGuess`, `vote`, `finale`, `play`, `practice`, `result`, `final`, `rules`, `privacy`) to open a staged screen.

Rounds start at 8 minutes. The host can change that from 3 to 15 in the lobby, and again on the results screen before playing again. The spy’s places all fit on one screen. Locking the host phone does not end the game. Closing Hideout on the host phone does, because that phone is running the game.

## Testing

Unit tests cover the room rules, secret roles, question turns, unanimous votes, the final round of accusations, scoring, practice content, the clock, and name checks. Integration tests play complete multiplayer games between several app instances on an in-memory network, covering 3 and 8 players, votes, spy guesses, timeouts, scoring across rounds, disconnects, rejoining, player removal, playing again with the same people, changing the round length, locking the host phone, practice games, and the host leaving. A separate test runs the same flow over the real Multipeer Connectivity transport. UI tests play through questions, accusations, votes, the spy’s reveal and the practice conversation, and check that every place is visible without scrolling.

## Privacy

Hideout collects no data. Player names are shared only with the other iPhones in the same nearby game. The full policy is available in the app and at [hirschengineering.dev/apps/hideout/privacy.html](https://hirschengineering.dev/apps/hideout/privacy.html).
