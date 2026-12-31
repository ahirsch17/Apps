# Mottle

Mottle is a picture puzzle for iPhone. A faint drawing is already on the cloth. You place colored threads on a bench of five. A thread fills matching squares, but only squares that touch the edge of the finished picture. A thread with nowhere left to land stays on the bench. If every bench is stuck, the picture is lost. Finish the drawing to open the next one.

Each level is built from its picture, so a solution exists. Early pictures leave several paths. Later pictures stack the threads, tie two threads together, and lock a column until a key square is filled. The last chapter keeps the board tight, with stacked threads, tied pairs, and a lock.

The game works offline. It has no accounts, ads, or tracking. Progress stays on the phone.

## Run

Open `Mottle.xcodeproj`, choose an iPhone simulator, and run. The rules are in `Mottle/Game/Rules.swift`.

```bash
xcodebuild test -project Mottle.xcodeproj -scheme Mottle -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```
