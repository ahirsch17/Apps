import SwiftUI
import UIKit

/// First launch: language, story start, who you are. The natural voice downloads in the background meanwhile.
/// Nothing is saved until the last step. Then the opening story, the look builder, and learning.
struct WelcomeView: View {
    @EnvironmentObject private var settings: SettingsStore

    private enum Step: Int, CaseIterable { case brand, language, path, gender }

    @State private var step: Step = .brand
    @State private var language: Language = .spanish
    @State private var native: NativeLanguage = .deviceDefault
    @State private var path: Backstory = .freshStart
    @State private var gender: PlayerGender = .girl
    /// The starting point whose storyline is open in the sheet.
    @State private var openInfo: Backstory?
    @State private var brandIn = false

    var body: some View {
        Group {
            if step == .brand {
                brandHero
            } else {
                welcomeSteps
            }
        }
        .sheet(item: $openInfo) { story in
            StorylineSheet(story: story, language: language) { openInfo = nil }
        }
    }

    /// First viewport: brand is the product. One line, one CTA — nothing else.
    private var brandHero: some View {
        ZStack {
            SceneBackdrop(sceneKey: "scene_cafe")
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .scaleEffect(brandIn ? 1.04 : 1.0)
                .animation(.easeOut(duration: 4.5), value: brandIn)

            LinearGradient(
                colors: [.black.opacity(0.15), .black.opacity(0.45), .black.opacity(0.72)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer(minLength: 0)

                VStack(alignment: .leading, spacing: 14) {
                    Text("Parla")
                        .font(Parla.display(72))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.35), radius: 12, y: 4)
                        .opacity(brandIn ? 1 : 0)
                        .offset(y: brandIn ? 0 : 18)

                    Text("Speak your way into a new life.")
                        .font(Parla.ui(18))
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                        .opacity(brandIn ? 1 : 0)
                        .offset(y: brandIn ? 0 : 12)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)

                Spacer(minLength: 0)

                Button {
                    withAnimation(.easeInOut(duration: 0.35)) { step = .language }
                } label: {
                    Text("Start")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PrimaryButton(tint: Parla.accent))
                .padding(.horizontal, 28)
                .padding(.bottom, 36)
                .opacity(brandIn ? 1 : 0)
                .offset(y: brandIn ? 0 : 10)
            }
        }
        .onAppear {
            brandIn = false
            withAnimation(.easeOut(duration: 0.7)) { brandIn = true }
            native = settings.nativeLanguage
            language = settings.language
            if language == native.learnable { language = targets.first ?? .spanish }
            path = settings.life.backstory ?? .freshStart
            gender = settings.playerAvatar.gender
        }
    }

    private var welcomeSteps: some View {
        ZStack {
            SceneBackdrop(sceneKey: scene)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .animation(.easeInOut(duration: 0.5), value: step)

            VStack(spacing: 0) {
                Text("Parla")
                    .font(Parla.display(40))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 28)
                    .padding(.top, 14)

                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title)
                            .font(Parla.display(26))
                            .foregroundStyle(.white.opacity(0.95))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(subtitle)
                            .font(Parla.ui(15))
                            .foregroundStyle(.white.opacity(0.9))
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .photoCard(cornerRadius: 14)
                    content
                        .padding(.top, 4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)
                .padding(.top, 12)
                .frame(maxHeight: .infinity, alignment: .top)

                HStack(spacing: 8) {
                    ForEach(setupSteps, id: \.rawValue) { s in
                        Capsule()
                            .fill(s == step ? Color.white : Color.white.opacity(0.35))
                            .frame(width: s == step ? 22 : 8, height: 8)
                    }
                }
                .padding(.vertical, 12)

                Button("Next", action: advance)
                    .buttonStyle(PrimaryButton(tint: Parla.accent))
                    .padding(.horizontal, 28)

                Button("Back") { retreat() }
                    .font(Parla.ui(16))
                    .foregroundStyle(.white.opacity(0.9))
                    .buttonStyle(QuietButton())
                    .padding(.vertical, 2)
            }
        }
        .onAppear {
            native = settings.nativeLanguage
            language = settings.language
            if language == native.learnable { language = targets.first ?? .spanish }
            path = settings.life.backstory ?? .freshStart
            gender = settings.playerAvatar.gender
        }
    }

    /// Dots skip the brand splash — that screen stands alone.
    private var setupSteps: [Step] {
        [.language, .path, .gender]
    }

    // MARK: - Steps

    private var scene: String {
        switch step {
        case .brand, .language: return "scene_cafe"
        case .path: return "scene_plaza"
        case .gender: return "scene_sunset"
        }
    }

    private var title: String {
        switch step {
        case .brand: return "Parla"
        case .language: return "Which language?"
        case .path: return "Where does your story start?"
        case .gender: return "Who are you?"
        }
    }

    private var subtitle: String {
        switch step {
        case .brand: return "Speak your way into a new life."
        case .language: return "You can add more later."
        case .path: return "This sets your opening scene."
        case .gender: return "Your lines match who you pick. You choose your look next."
        }
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .brand:
            EmptyView()
        case .language:
            VStack(alignment: .leading, spacing: 10) {
                nativeRow
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    ForEach(targets) { option in languageRow(option) }
                }
                if language.needsCloudSpeech {
                    Label("Tagalog speech is heard by OpenAI, so it needs your own OpenAI key. We'll ask just before your first lesson.", systemImage: "key.fill")
                        .font(Parla.ui(13))
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        case .path:
            VStack(spacing: 12) {
                ForEach(Backstory.onboardingChoices) { story in pathCard(story) }
            }
        case .gender:
            avatarPicker
        }
    }

    private func advance() {
        withAnimation(.easeInOut(duration: 0.3)) {
            switch step {
            case .brand:
                step = .language
            case .language:
                // Start fetching this language's voice now, so it's ready by the first lesson.
                if language != settings.language { settings.language = language }
                VoiceLibrary.shared.prepare(language)
                step = .path
            case .path: step = .gender
            case .gender: finish()
            }
        }
    }

    private func retreat() {
        withAnimation(.easeInOut(duration: 0.3)) {
            switch step {
            case .brand: break
            case .language: step = .brand
            case .path: step = .language
            case .gender: step = .path
            }
        }
    }

    /// Everything is saved here at once, so backing out of onboarding changes nothing.
    private func finish() {
        settings.nativeLanguage = native
        if language != settings.language { settings.language = language }
        settings.setGender(gender)
        settings.chooseBackstory(path)
        settings.hasSeenWelcome = true
    }

    // MARK: - Pieces

    /// Everything you can learn except the language you already speak.
    private var targets: [Language] {
        Language.allCases.filter { $0 != native.learnable }
    }

    /// One compact row, so the step stays as short as before. It defaults to the phone's language.
    private var nativeRow: some View {
        Menu {
            ForEach(NativeLanguage.allCases) { option in
                Button {
                    native = option
                    if language == option.learnable { language = targets.first ?? .spanish }
                } label: {
                    Text("\(option.flag) \(option.name)")
                }
            }
        } label: {
            HStack(spacing: 8) {
                Text("I speak")
                    .font(Parla.ui(15))
                    .foregroundStyle(.white.opacity(0.85))
                Text("\(native.flag) \(native.name)")
                    .font(Parla.uiBold(15))
                    .foregroundStyle(.white)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .frame(minHeight: 44)
            .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.24), lineWidth: 1))
        }
        .accessibilityLabel("The language you speak: \(native.name)")
    }

    private func languageRow(_ option: Language) -> some View {
        let on = language == option
        let open = option.canListen
        return Button {
            withAnimation(.easeOut(duration: 0.15)) { language = option }
        } label: {
            HStack(spacing: 10) {
                Text(option.flag)
                    .font(.system(size: 22))
                VStack(alignment: .leading, spacing: 0) {
                    Text(option.displayName)
                        .font(Parla.uiBold(16))
                        .foregroundStyle(on ? Parla.ink : .white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    if !open {
                        Text("Coming soon")
                            .font(Parla.ui(13))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                Spacer(minLength: 0)
                if on {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Parla.accent)
                }
            }
            .opacity(open ? 1 : 0.5)
            .padding(.horizontal, 14)
            .padding(.vertical, 15)
            .background(
                on ? Color.white : Color.black.opacity(0.45),
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(on ? Color.white : Color.white.opacity(0.24), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(!open)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    /// Two sibling buttons share the top row: one picks the start, one opens its storyline.
    /// Plain buttons only, the same kind the language rows use, which take taps reliably.
    private func pathCard(_ story: Backstory) -> some View {
        let selected = path == story
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 6) {
                Button {
                    withAnimation(.easeOut(duration: 0.15)) { path = story }
                } label: {
                    HStack(alignment: .center, spacing: 14) {
                        Image(systemName: story.symbol)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(Parla.accent.opacity(0.85), in: Circle())
                        VStack(alignment: .leading, spacing: 3) {
                            Text(story.title)
                                .font(Parla.uiBold(17))
                                .foregroundStyle(.white)
                            Text(story.teaser)
                                .font(Parla.ui(14))
                                .foregroundStyle(.white.opacity(0.75))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])

                Button {
                    openInfo = story
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Read this story")
            }

        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .photoCard(cornerRadius: 14)
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(selected ? Color.white : Color.white.opacity(0.2), lineWidth: selected ? 2 : 1)
                .allowsHitTesting(false)
        )
    }

    /// The storyline behind one starting point, shown when its info button is tapped.
    private struct StorylineSheet: View {
        let story: Backstory
        let language: Language
        let onClose: () -> Void

        var body: some View {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 14) {
                    Image(systemName: story.symbol)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Parla.accent, in: Circle())
                    Text(story.title)
                        .font(Parla.uiBold(20))
                        .foregroundStyle(Parla.ink)
                }
                Text(story.summary(for: language))
                    .font(Parla.ui(16))
                    .foregroundStyle(Parla.ink.opacity(0.85))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Button("Got it", action: onClose)
                    .buttonStyle(PrimaryButton(tint: Parla.accent))
            }
            .padding(24)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }

    private var avatarPicker: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                ForEach(PlayerGender.allCases) { option in
                    let on = gender == option
                    Button {
                        withAnimation(.easeOut(duration: 0.15)) {
                            gender = option
                            settings.setGender(option)
                        }
                    } label: {
                        Text(option.label)
                            .font(Parla.uiBold(14))
                            .foregroundStyle(on ? Parla.ink : .white.opacity(0.85))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(
                                Capsule().fill(on ? Color.white : Color.white.opacity(0.16))
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }

            CharacterView(spec: settings.playerLook, pose: .wave, expression: .happy, alive: true)
                .frame(height: 190)
                .frame(maxWidth: .infinity)
        }
    }
}
