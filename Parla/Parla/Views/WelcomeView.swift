import SwiftUI
import UIKit

/// First-time setup: who you are, which languages you want, and how much of each you know.
/// It always opens on the first step with anything already entered filled in, so a half-finished setup keeps its context.
struct WelcomeView: View {
    @EnvironmentObject private var settings: SettingsStore
    var onFinish: () -> Void = {}

    private enum Step { case about, languages, level }

    @State private var step: Step = .about
    @State private var picked: [Language] = []
    @State private var levels: [Language] = []
    @State private var levelIndex = 0

    var body: some View {
        ZStack {
            Parla.canvas.ignoresSafeArea()
            switch step {
            case .about:
                PlayerDetailsView(header: OnboardingHeader(step: 1, total: 4), onDone: { go(.languages) })
                    .transition(.opacity)
            case .languages:
                languageStep
                    .transition(.opacity)
            case .level:
                PlacementView(
                    header: OnboardingHeader(step: 4, total: 4),
                    onBack: previousLanguage,
                    onDone: nextLanguage
                )
                .id(settings.language)
                .transition(.opacity)
            }
        }
        .onAppear(perform: load)
    }

    private func go(_ next: Step) {
        withAnimation(.easeOut(duration: 0.2)) { step = next }
    }

    private func load() {
        // A half-finished setup remembers what was picked.
        picked = settings.studyLanguages.filter { $0.canListen || settings.placedLanguages.contains($0.rawValue) }
        #if DEBUG
        switch ProcessInfo.processInfo.environment["PARLA_STEP"] {
        case "language", "languages":
            if picked.isEmpty { picked = [.spanish, .german] }
            step = .languages
        case "level":
            if picked.isEmpty { picked = [.spanish] }
            beginLevels()
        default: break
        }
        #endif
    }

    // MARK: Languages

    private var languageStep: some View {
        OnboardingPage(
            header: OnboardingHeader(step: 3, total: 4, onBack: { go(.about) }),
            title: settings.playerName.isEmpty ? "What do you want to speak?" : "What do you want to speak, \(settings.playerName)?",
            subtitle: "Pick one or more. Switch any time."
        ) {
            VStack(alignment: .leading, spacing: 16) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(Language.offered) { languageTile($0) }
                }
                if picked.count > 1, let first = picked.first {
                    Text("\(first.displayName) starts first.")
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                }
                if picked.contains(where: \.needsCloudSpeech) {
                    Label("Tagalog speech is heard by OpenAI, so it needs your own OpenAI key.", systemImage: "key.fill")
                        .font(Parla.ui(14))
                        .foregroundStyle(Parla.muted)
                }
            }
        } footer: {
            Button(action: chooseLanguages) {
                Text(picked.count > 1 ? "Continue with \(picked.count) languages" : "Continue")
            }
            .buttonStyle(PrimaryButton())
            .disabled(picked.isEmpty)
        }
    }

    private func languageTile(_ option: Language) -> some View {
        let order = picked.firstIndex(of: option)
        let on = order != nil
        let open = option.canListen
        return Button {
            if let order { picked.remove(at: order) } else { picked.append(option) }
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center) {
                    Text(option.flag).font(.system(size: 28))
                    Spacer(minLength: 0)
                    if on {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Parla.accent)
                    }
                }
                Text(option.displayName)
                    .font(Parla.display(20))
                    .foregroundStyle(on ? Parla.accentDeep : Parla.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .choice(on)
            .opacity(open ? 1 : 0.45)
        }
        .buttonStyle(.plain)
        .disabled(!open && !on)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(option.displayName)
        .accessibilityValue(open ? "" : "Unavailable")
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    private func chooseLanguages() {
        guard !picked.isEmpty else { return }
        settings.chooseStudyLanguages(picked)
        VoiceLibrary.shared.prepare(settings.language)
        beginLevels()
    }

    // MARK: Levels

    private func beginLevels() {
        settings.chooseStudyLanguages(picked)
        levels = picked.filter { language in
            !settings.placedLanguages.contains(language.rawValue) && settings.summary(for: language).placesDone == 0
        }
        levelIndex = 0
        guard let first = levels.first else { return finish() }
        if settings.language != first { settings.language = first }
        go(.level)
    }

    private func nextLanguage() {
        levelIndex += 1
        guard levels.indices.contains(levelIndex) else { return finish() }
        settings.language = levels[levelIndex]
    }

    private func previousLanguage() {
        go(.languages)
    }

    private func finish() {
        if let first = picked.first, settings.language != first { settings.language = first }
        settings.hasBuiltLook = true
        settings.hasSeenWelcome = true
        onFinish()
    }
}

struct OnboardingHeader {
    var step: Int
    var total: Int
    var detail: String?
    var onBack: (() -> Void)?
}

/// The shared frame of every setup step: progress on top, a scrolling body, and one action below.
struct OnboardingPage<Content: View, Footer: View>: View {
    var header: OnboardingHeader?
    let title: String
    var subtitle: String?
    @ViewBuilder var content: Content
    @ViewBuilder var footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            if let header {
                HStack(spacing: 14) {
                    if let back = header.onBack {
                        Button(action: back) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(Parla.ink)
                        }
                        .buttonStyle(QuietButton(alignment: .leading))
                        .accessibilityLabel("Back")
                    }
                    ProgressMeter(done: header.step, total: header.total)
                        .accessibilityLabel("Step \(header.step) of \(header.total)")
                    if let detail = header.detail {
                        Text(detail).font(Parla.caption(13)).foregroundStyle(Parla.muted).fixedSize()
                    }
                }
                .frame(height: 44)
                .padding(.horizontal, Parla.gutter)
                .padding(.top, 4)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(title)
                            .font(Parla.display(32))
                            .foregroundStyle(Parla.ink)
                            .accessibilityAddTraits(.isHeader)
                        if let subtitle {
                            Text(subtitle)
                                .font(Parla.ui(16))
                                .foregroundStyle(Parla.muted)
                                .lineSpacing(2)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    content
                }
                .padding(.horizontal, Parla.gutter)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 4) { footer }
                .padding(.horizontal, Parla.gutter)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .background(Parla.canvas)
        }
        .background(Parla.canvas.ignoresSafeArea())
    }
}
