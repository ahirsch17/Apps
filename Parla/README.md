# Parla

Parla is a native iPhone app for learning to speak a new language through short, illustrated conversations. Learners meet a guide in a new town, answer out loud, and earn in-game money to furnish their room.

It teaches Spanish, German, Italian, Brazilian Portuguese, Korean, Hindi, Mandarin and Russian.

<p>
  <img src="docs/screenshots/conversation.jpg" width="200" alt="A spoken conversation scene">
  <img src="docs/screenshots/home.jpg" width="200" alt="The home screen">
  <img src="docs/screenshots/study.jpg" width="200" alt="Studying a lesson line">
  <img src="docs/screenshots/room.jpg" width="200" alt="The learner's room">
</p>

## Highlights

- **On-device speech grading.** iOS speech recognition turns speech into text, and a rule-based grader in `Parla/Learn/SpeechGrade.swift` checks it. The grader handles Latin, Cyrillic, Hangul, Devanagari and Chinese scripts, spoken numbers, and grammatical gender.
- **Neural voices on the phone.** sherpa-onnx and ONNX Runtime synthesize character voices locally with Supertonic 3, and a Piper voice for Mandarin. Voice packs download on Wi-Fi, are verified with SHA-256, and fall back to the iOS system voice.
- **A shared curriculum engine.** Every language uses one lesson schema with a hint ladder, placement check, spaced review and warm-up games.
- **A light game layer.** Each language has its own town, story choices, economy and home upgrades.
- **Privacy by default.** No accounts, analytics or ads. Optional AI conversations use the learner's own OpenAI key, stored in the Keychain, and only run after explicit consent.

## Tech stack

Swift, SwiftUI, AVFoundation, Speech, CryptoKit, Keychain Services, sherpa-onnx, ONNX Runtime, XCTest and XCUITest. Requires iOS 17 or later.

## Project layout

| Folder | Contents |
| --- | --- |
| `Parla/Learn` | Curriculum for every language, speech grading and lesson flow |
| `Parla/Voice` | Neural voice engine, downloads and archive extraction |
| `Parla/Services` | Persistence, speech, AI client and legal text |
| `Parla/Story` | Chapters, towns, economy and home upgrades |
| `Parla/Characters` | Illustrated cast and scene staging |
| `Parla/Views` | SwiftUI screens |
| `ParlaTests`, `ParlaUITests` | Unit and UI tests |
| `docs` | Policies, licenses, screenshots and design material |

## Getting started

1. Download the voice engine frameworks:

   ```sh
   scripts/fetch-voice-engine.sh
   ```

2. Open `Parla.xcodeproj` in Xcode, choose your signing team, and run the `Parla` scheme.

## Tests

Run the tests with Product > Test in Xcode, or from the command line:

```sh
xcodebuild test -project Parla.xcodeproj -scheme Parla -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

The unit tests cover speech grading, lesson content in every language, persistence and migration, privacy controls and the in-game economy. `docs/tools/gradecheck.sh` runs the grading checks on their own.

## Legal and licenses

The privacy policy and terms live in `Parla/Services/LegalInfo.swift`. Run `python3 docs/generate_legal.py` to refresh the Markdown copies in `docs/`. Third-party notices are listed in [docs/LICENSES.md](docs/LICENSES.md).

© 2026 Hirsch Engineering, LLC.
