# Mottle

Mottle is a picture puzzle for iPhone. The picture starts full. You tap a pen and its animals walk out to the picture. They carry matching cubes back one at a time, but only cubes that share a side with open space connected to the outside. A corner touch does not count. A color in the middle stays stuck until the cubes around it are gone. The count on the pen drops as each cube comes home. A pen with nothing its animals can take stays in its slot. If every slot is stuck, the picture is lost. Clear every cube to open the next picture.

Each level is built from its picture, so a solution exists. Early pictures leave several paths. Later pictures stack the pens, tie two pens together, and lock a column until a key cube is taken. The last chapter keeps the board tight, with stacked pens, tied pairs, and a lock.

The game works offline. It has no accounts, ads, or tracking. Progress stays on the phone.

## Run

Open `Mottle.xcodeproj`, choose an iPhone simulator, and run. The rules are in `Mottle/Game/Rules.swift`.

```bash
xcodebuild test -project Mottle.xcodeproj -scheme Mottle -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```
