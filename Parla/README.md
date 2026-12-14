# Parla

Story-first spoken practice. Meet a guide, unlock places, and learn by speaking out loud.

## Build

1. Run `scripts/fetch-voice-engine.sh` once after cloning. It downloads the sherpa-onnx and ONNX Runtime frameworks into `Vendor/` (gitignored, about 190 MB).
2. Open `Parla.xcodeproj`, set your signing team, run on an iPhone (iOS 17+).

Display name: **Parla**. Bundle id: `com.alexishirsch.SpeakFlow` (kept for install continuity).

## How it works

- **Answers are checked on the phone.** Speech is turned into text by iOS and compared with the expected line by rules in `SpeechGrade.swift`. No AI is involved.
- **Voices are natural and on-device.** The first time a language is picked, Parla downloads a voice pack in the background (Supertonic 3 for most languages, about 129 MB; a Piper voice for Mandarin, about 60 MB) and speaks with it from then on. Until it is ready, the iPhone's built-in voice fills in. See `Parla/Voice/`.
- **Free talk is optional.** Chat, Talk and Deep talk use an OpenAI key the user adds in Settings. Lessons never need it.

The voice packs are fetched from the k2-fsa `tts-models` GitHub releases. Mirror them to your own hosting before shipping and update `VoicePack.archiveURL`.

## License

MIT. Voice models have their own licenses, listed in Settings → Terms → Voice credits.
