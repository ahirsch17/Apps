import SwiftUI
import UIKit

/// First launch: the guide says hello, you pick a language, and you say hello back out loud.
/// The natural voice downloads in the background meanwhile. Your name, look and level come after this.
struct WelcomeView: View {
    @EnvironmentObject private var settings: SettingsStore

    private enum Step { case hello, language, say }
    private enum SayState: Equatable { case ready, starting, listening, missed(String), blocked, done }

    @StateObject private var speech = SpeechRecognitionService()
    @StateObject private var tts = SpeechSynthesisService()
    @State private var step: Step = .hello
    @State private var language: Language = .spanish
    @State private var native: NativeLanguage = .deviceDefault
    @State private var sayState: SayState = .ready
    /// The guide's opening lines in the chosen language. Read once per language, since the course is long.
    @State private var hello: PathPhrase?
    @State private var nameQuestion: PathPhrase?

    private var guideName: String { TutorCharacter.forLanguage(language).name }

    var body: some View {
        VStack(spacing: 0) {
            stage
                .frame(minHeight: 150)
            panel
                .layoutPriority(1)
        }
        .background { backdrop }
        .overlay(alignment: .topLeading) {
            if step != .hello {
                Button(action: retreat) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Parla.ink)
                        .frame(width: 44, height: 44)
                        .background(Parla.surface, in: Circle())
                        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
                .padding(.leading, 16)
                .padding(.top, 8)
            }
        }
        .onAppear(perform: load)
        .onChange(of: language) { _, _ in readLines() }
        .onDisappear {
            speech.stopListening(cancel: true)
            tts.stop(invokeFinish: false)
        }
    }

    // MARK: - The guide

    /// Drawn without a dark wash: the people and the town are what the app is about.
    private var backdrop: some View {
        let key = Locations.towns[language]?.work ?? "scene_cafe"
        return GeometryReader { geo in
            Image(key)
                .resizable()
                .scaledToFill()
                .frame(width: geo.size.width, height: geo.size.height)
                .clipped()
                .id(key)
                .transition(.opacity)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var stage: some View {
        GeometryReader { geo in
            let w = geo.size.width
            VStack(spacing: 10) {
                SpeechBubble(
                    speaker: guideName,
                    text: bubbleText,
                    translation: bubbleEnglish,
                    onReplay: step == .say ? { greet() } : nil,
                    language: language
                )
                .padding(.leading, w * 0.28)
                .padding(.trailing, 16)

                GeometryReader { floor in
                    // Taller than its space, so the panel crops it to a friendly half-body shot.
                    let h = max(floor.size.height * 1.45, 230)
                    TalkingCharacter(
                        spec: Cast.guide(for: language, stage: .stranger),
                        pose: .wave,
                        expression: sayState == .done ? .laugh : .happy,
                        speaking: tts.isSpeaking
                    )
                    .frame(width: h * 200 / 440, height: h)
                    .position(x: w * 0.42, y: h / 2)
                    .id(language)
                    .transition(.opacity)
                }
            }
            .padding(.top, 12)
        }
        .clipped()
    }

    private var bubbleText: String {
        let hi = hello?.cue ?? "¡Hola!"
        guard step == .hello, let ask = nameQuestion?.cue, !ask.isEmpty else { return hi }
        return "\(hi) \(ask)"
    }

    private var bubbleEnglish: String {
        let hi = hello?.cueEnglish ?? "Hello!"
        guard step == .hello, let ask = nameQuestion?.cueEnglish, !ask.isEmpty else { return hi }
        return "\(hi) \(ask)"
    }

    // MARK: - The panel

    private var panel: some View {
        // Scrolls only when large text makes it taller than the screen.
        ViewThatFits(in: .vertical) {
            panelContent
            ScrollView { panelContent }
        }
        .background(
            Parla.surface
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.12), radius: 12, y: -2)
                .ignoresSafeArea(edges: .bottom)
        )
    }

    private var panelContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            switch step {
            case .hello: helloPanel
            case .language: languagePanel
            case .say: sayPanel
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 14)
    }

    @ViewBuilder
    private var helloPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image("Wordmark")
                .resizable()
                .scaledToFit()
                .frame(height: 44)
                .padding(.bottom, 6)
                .accessibilityLabel("Parla")
            Text("Learn a language by talking to people")
                .font(Parla.display(30))
                .foregroundStyle(Parla.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("They talk to you. You answer out loud. Start with one word.")
                .font(Parla.ui(17))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        Button("Start talking") { withAnimation(.easeInOut(duration: 0.3)) { step = .language } }
            .buttonStyle(PrimaryButton())
    }

    @ViewBuilder
    private var languagePanel: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("I want to speak")
                .font(Parla.display(24))
                .foregroundStyle(Parla.ink)
            Spacer(minLength: 8)
            nativeMenu
        }
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
            ForEach(targets) { option in languageTile(option) }
        }
        if language.needsCloudSpeech {
            Label("Tagalog speech is heard by OpenAI, so it needs your own OpenAI key. We'll ask just before your first lesson.", systemImage: "key.fill")
                .font(Parla.ui(13))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        Button("Meet \(guideName)", action: chooseLanguage)
            .buttonStyle(PrimaryButton())
    }

    @ViewBuilder
    private var sayPanel: some View {
        let line = hello?.line ?? "Hola"
        VStack(alignment: .leading, spacing: 4) {
            Text(sayState == .done ? "You just spoke \(language.displayName)" : "Say hello back")
                .font(Parla.uiBold(17))
                .foregroundStyle(sayState == .done ? Parla.success : Parla.muted)
            Text(line)
                .font(Parla.display(40))
                .foregroundStyle(Parla.ink)
                .fixedSize(horizontal: false, vertical: true)
            ReadingText(line: line, language: language, onPhoto: false)
            Text(sayNote)
                .font(Parla.ui(16))
                .foregroundStyle(Parla.muted)
                .fixedSize(horizontal: false, vertical: true)
        }

        if sayState == .done || sayState == .blocked || !canHear {
            Button("Continue", action: finish)
                .buttonStyle(PrimaryButton())
        } else {
            Button {
                if sayState == .listening { speech.commitUtterance() } else { listen() }
            } label: {
                Label(sayState == .listening ? "Listening…" : "Tap and say it",
                      systemImage: sayState == .listening ? "waveform" : "mic.fill")
            }
            .buttonStyle(PrimaryButton(tint: sayState == .listening ? Parla.turn : Parla.accent))
            .disabled(sayState == .starting)
            Button("I can't talk right now", action: finish)
                .font(Parla.uiBold(15))
                .foregroundStyle(Parla.muted)
                .buttonStyle(QuietButton())
                .frame(maxWidth: .infinity)
        }
    }

    private var sayNote: String {
        switch sayState {
        case .done: return "That's how every lesson works: listen, then answer."
        case .missed(let why): return why
        case .blocked: return "The microphone is off. You can turn it on for Parla in iOS Settings, or type your answers."
        case .ready, .starting, .listening:
            return hello?.english ?? "Hello"
        }
    }

    /// Tagalog is heard by OpenAI, which isn't set up yet on a first launch.
    private var canHear: Bool { !language.needsCloudSpeech || CloudSpeech.isReady }

    // MARK: - Flow

    private func load() {
        native = settings.nativeLanguage
        language = settings.language
        if language == native.learnable { language = targets.first ?? .spanish }
        readLines()
        #if DEBUG
        switch ProcessInfo.processInfo.environment["PARLA_STEP"] {
        case "language": step = .language
        case "say": step = .say
        case "said": step = .say; sayState = .done
        default: break
        }
        #endif
    }

    private func readLines() {
        let phrases = SpeakPath.topics(for: language).first?.phrases ?? []
        hello = phrases.first { $0.id.hasSuffix("-you-hello") }
        nameQuestion = phrases.first { $0.id.hasSuffix("-you-name") }
    }

    private func chooseLanguage() {
        if language != settings.language { settings.language = language }
        // Start fetching this language's voice now, so it's ready by the first lesson.
        VoiceLibrary.shared.prepare(language)
        sayState = .ready
        withAnimation(.easeInOut(duration: 0.3)) { step = .say }
        greet()
    }

    private func retreat() {
        speech.stopListening(cancel: true)
        tts.stop(invokeFinish: false)
        sayState = .ready
        withAnimation(.easeInOut(duration: 0.3)) { step = step == .say ? .language : .hello }
    }

    private func greet() {
        // Talking over an open mic would be heard as the learner's answer.
        guard sayState != .listening, sayState != .starting else { return }
        tts.speak(hello?.cue ?? "¡Hola!", language: language)
    }

    private func listen() {
        tts.stop(invokeFinish: false)
        sayState = .starting
        speech.onUtteranceComplete = { text in Task { @MainActor in grade(text) } }
        speech.onListenFailed = { _ in Task { @MainActor in missed("I didn't hear anything. Try once more.") } }
        Task {
            await speech.requestPermissions(for: language)
            guard step == .say, sayState == .starting else { return }
            guard speech.isAuthorized else { sayState = .blocked; return }
            do {
                try await speech.startListening(hints: [hello?.line ?? "Hola"])
                // Back may have been tapped while the mic was opening.
                guard step == .say, sayState == .starting else {
                    speech.stopListening(cancel: true)
                    return
                }
                sayState = .listening
            } catch {
                missed("The mic didn't start. Try once more.")
            }
        }
    }

    private func grade(_ text: String) {
        guard step == .say else { return }
        guard let hello else { return missed("Try once more.") }
        if text.trimmingCharacters(in: .whitespaces).isEmpty {
            missed("I didn't hear anything. Try once more.")
        } else if SpeechGrade.matches(text, mustHear: hello.mustHear, language: language)
                    || SpeechGrade.credits(text, line: hello.line, stems: hello.mustHear, language: language) {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) { sayState = .done }
        } else {
            missed("Almost. I heard “\(text)”. Try once more.")
        }
    }

    private func missed(_ why: String) {
        guard step == .say, sayState != .done else { return }
        sayState = .missed(why)
    }

    private func finish() {
        speech.stopListening(cancel: true)
        tts.stop(invokeFinish: false)
        settings.nativeLanguage = native
        if language != settings.language { settings.language = language }
        settings.hasSeenWelcome = true
    }

    // MARK: - Pieces

    /// Everything you can learn except the language you already speak.
    private var targets: [Language] {
        Language.allCases.filter { $0 != native.learnable }
    }

    /// Defaults to the phone's language, so most people never touch it.
    private var nativeMenu: some View {
        Menu {
            ForEach(NativeLanguage.allCases) { option in
                Button("\(option.flag) \(option.name)") {
                    native = option
                    if language == option.learnable { language = targets.first ?? .spanish }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text("I speak \(native.name)")
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .bold))
            }
            .font(Parla.uiBold(14))
            .foregroundStyle(Parla.accent)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("The language you speak: \(native.name)")
    }

    private func languageTile(_ option: Language) -> some View {
        let on = language == option
        let open = option.canListen
        return Button {
            withAnimation(.easeOut(duration: 0.2)) { language = option }
        } label: {
            VStack(spacing: 4) {
                Text(option.flag)
                    .font(.system(size: 26))
                Text(option.displayName)
                    .font(Parla.uiBold(15))
                    .foregroundStyle(Parla.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if !open {
                    Text("Coming soon")
                        .font(Parla.ui(12))
                        .foregroundStyle(Parla.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .opacity(open ? 1 : 0.5)
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(on ? Parla.accentSoft : Parla.canvas, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(on ? Parla.accent : Color.clear, lineWidth: 2)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!open)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
