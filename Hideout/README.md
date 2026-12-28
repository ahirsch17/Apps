# Hideout

Hideout is a native iOS party game for 3 to 8 players in the same room. Everyone is dealt the same secret place except one player, the spy. Players question each other out loud, then vote on who the spy is, while the spy tries to work out where everyone is.

The game runs entirely on the players' iPhones. There is no backend, no account, and no internet connection required.

## Highlights

- **Serverless multiplayer.** The host's iPhone runs the authoritative game. Nearby iPhones find it with a six-character code and connect over encrypted Multipeer Connectivity sessions.
- **Secrets stay secret.** Each player receives only what they are allowed to see. The spy never receives the place, and other players learn the spy's identity only when the round ends.
- **Resilient connections.** Players who drop out mid-round keep their seat and role, reconnect automatically, and receive the result if the round ended while they were away.
- **Solo practice.** A practice mode seats three computer players who share clues and vote, so one person can learn both roles.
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
| `HostRoom` | Authoritative state machine: seating, roles, voting, guesses, timers, and host-only controls. |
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

Debug builds accept `-hideoutDemo <scene>` (`menu`, `lobby`, `card`, `agent`, `spy`, `result`, `rules`, `privacy`) to open a staged screen.

Rounds start at 8 minutes. The host can change that from 3 to 15 in the lobby, and again on the results screen before playing again. The spy’s places all fit on one screen. Locking the host phone does not end the game. Closing Hideout on the host phone does, because that phone is running the game.

## Testing

Unit tests cover the room rules, secret roles, votes, the clock, and name checks. Integration tests play complete multiplayer games between several app instances on an in-memory network, covering voting, ties, spy guesses, timeouts, disconnects, rejoining, player removal, playing again with the same people, changing the round length, locking the host phone, and the host leaving. A separate test runs the same flow over the real Multipeer Connectivity transport. UI tests open the lobby, the spy’s place list, and the results screen, and check that every place is visible without scrolling.

## Privacy

Hideout collects no data. Player names are shared only with the other iPhones in the same nearby game. The full policy is available in the app and at [alexis-hirsch.onrender.com/apps/hideout/privacy.html](https://alexis-hirsch.onrender.com/apps/hideout/privacy.html).
